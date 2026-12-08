// SPDX-FileCopyrightText: Copyright 2024-2026 shadPS4 Emulator Project
// SPDX-FileCopyrightText: Copyright 2026 GR2port
// SPDX-License-Identifier: GPL-2.0-or-later

#include <atomic>
#include <map>
#include <span>
#include <vector>
#include <fmt/format.h>
#include "common/alignment.h"
#include "common/arch.h"
#include "common/assert.h"
#include "common/elf_info.h"
#include "common/error.h"
#include "core/address_space.h"
#include "core/emulator_settings.h"
#include "core/libraries/kernel/memory.h"
#include "core/memory.h"
#include "core/uwp_wx.h"
#include "core/uwp_memory.h"
#include "core/uwp_guest_memory.h"
#if defined(GR2_XBOX_UWP)
#include "core/uwp_demand_commit.h"
#include "core/uwp_guest_arena.h"
#endif
#include "core/uwp_win_compat.h"
#include "libraries/error_codes.h"

#ifdef _WIN32
#include <windows.h>
#else
#include <fcntl.h>
#include <sys/mman.h>
#endif

#if defined(__APPLE__) && defined(ARCH_X86_64)
// Reserve space for the system address space using a zerofill section.
asm(".zerofill SYSTEM_MANAGED,SYSTEM_MANAGED,__SYSTEM_MANAGED,0x7FFBFC000");
asm(".zerofill SYSTEM_RESERVED,SYSTEM_RESERVED,__SYSTEM_RESERVED,0x7C0004000");
asm(".zerofill USER_AREA,USER_AREA,__USER_AREA,0x5F9000000000");
#endif

namespace Core {

// Floors a region's address range to the host allocation granularity.
//
// Two rules in this file rest on it. A region is the in-place bookkeeping for
// one host reservation, and only the *first* region of a run may be committed
// (`MapRegion` commits from the region's own base), so the start of every region
// must lie on a granularity boundary. The other is `SearchFree`: the free VMA
// map it searches is seeded from `GetUsableRegions()`, which reports these same
// regions, and `CreateArea` in memory.cpp trusts that anything inside a free VMA
// is address space the process can map. A region that started one page past a
// granularity boundary -- the 64 KiB guard kept below `EarlyGuestBase` can
// produce exactly that -- would let a VMA search hand out an address inside a
// host allocation that already exists. Flooring here keeps both true.
constexpr VAddr REGION_GRANULARITY = 0x10000ULL;

[[nodiscard]] constexpr VAddr FloorToGranularity(VAddr addr) {
    return addr & ~(REGION_GRANULARITY - 1);
}

// Constants used for mapping address space.
constexpr VAddr SYSTEM_MANAGED_MIN = 0x400000ULL;
constexpr VAddr SYSTEM_MANAGED_MAX = 0x7FFFFBFFFULL;
constexpr VAddr SYSTEM_RESERVED_MIN = 0x7FFFFC000ULL;
#if defined(__APPLE__) && defined(ARCH_X86_64)
// Commpage ranges from 0xFC0000000 - 0xFFFFFFFFF, so decrease the system reserved maximum.
constexpr VAddr SYSTEM_RESERVED_MAX = 0xFBFFFFFFFULL;
// GPU-reserved memory ranges from 0x1000000000 - 0x6FFFFFFFFF, so increase the user minimum.
constexpr VAddr USER_MIN = 0x7000000000ULL;
#else
constexpr VAddr SYSTEM_RESERVED_MAX = 0xFFFFFFFFFULL;
constexpr VAddr USER_MIN = 0x1000000000ULL;
#endif
#if defined(__linux__)
// Linux maps the GR2port executable around here, so limit the user maximum
constexpr VAddr USER_MAX = 0x54FFFFFFFFFFULL;
#elif defined(__FreeBSD__)
// FreeBSD address space is extremely volatile, keep this lower for safety.
constexpr VAddr USER_MAX = 0xFFFFFFFFFFFULL;
#else
constexpr VAddr USER_MAX = 0x5FFFFFFFFFFFULL;
#endif

// Constants for the sizes of the ranges in address space.
static constexpr u64 SystemManagedSize = SYSTEM_MANAGED_MAX - SYSTEM_MANAGED_MIN + 1;
static constexpr u64 SystemReservedSize = SYSTEM_RESERVED_MAX - SYSTEM_RESERVED_MIN + 1;
static constexpr u64 UserSize = USER_MAX - USER_MIN + 1;

// Required backing file size for mapping physical address space.
//
// On desktop this is the PS4 Pro devkit total (7,936 MiB direct + 512 MiB
// flexible). On Xbox the UWP pool is 5,120 MiB in Game mode, so the backing
// file is sized from the console ceiling instead; committing the desktop total
// inside an AppContainer fails with ERROR_COMMITMENT_LIMIT before the game's
// first frame.
static u64 BackingSize = [] {
    if (Core::Xbox::IsXboxUwpBuild()) {
        // The base figure the clamp in MemoryManager::SetupMemoryRegions()
        // produces at most: guest direct memory plus the flexible pool.
        // ORBIS_KERNEL_FLEXIBLE_MEMORY_BASE is a global constant in
        // core/libraries/kernel/memory.h, not a member of Libraries::Kernel.
        return Core::Xbox::GuestMemoryCeilingBytes + ORBIS_KERNEL_FLEXIBLE_MEMORY_BASE;
    }
    return ORBIS_KERNEL_TOTAL_MEM_DEV_PRO + ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE;
}();

#ifdef _WIN32

[[nodiscard]] constexpr u64 ToWindowsProt(Core::MemoryProt prot) {
    const bool read =
        True(prot & Core::MemoryProt::CpuRead) || True(prot & Core::MemoryProt::GpuRead);
    const bool write =
        True(prot & Core::MemoryProt::CpuWrite) || True(prot & Core::MemoryProt::GpuWrite);
    const bool execute = True(prot & Core::MemoryProt::CpuExec);

    if (write && !read) {
        // While write-only CPU mappings aren't possible, write-only GPU mappings are.
        LOG_WARNING(Core, "Converting write-only mapping to read-write");
    }

    // All cases involving execute permissions have separate permissions.
    if (execute) {
        if (write) {
            // Strict W^X: a page is never writable and executable at once. The
            // Xbox AppContainer forbids PAGE_EXECUTE_READWRITE outright -- the
            // request would fail with ERROR_INVALID_PARAMETER and take the
            // mapping down with it -- and the desktop build follows the same
            // lifecycle so that its CI exercises it. Hand back a writable,
            // non-executable mapping instead; the caller seals it to
            // PAGE_EXECUTE_READ once it has finished writing code into it.
            return PAGE_READWRITE;
        } else if (read && !write) {
            return PAGE_EXECUTE_READ;
        } else {
            return PAGE_EXECUTE;
        }
    } else {
        if (write) {
            return PAGE_READWRITE;
        } else if (read && !write) {
            return PAGE_READONLY;
        } else {
            return PAGE_NOACCESS;
        }
    }
}

struct MemoryRegion {
    VAddr base;
    PAddr phys_base;
    u64 size;
    u32 prot;
    s32 fd;
    bool is_mapped;
    bool exec_capable{};
};

struct AddressSpace::Impl {
    Impl() : process{GetCurrentProcess()} {
        // Determine the system's page alignment
        SYSTEM_INFO sys_info{};
        GetSystemInfo(&sys_info);
        u64 alignment = sys_info.dwAllocationGranularity;

        // Older Windows builds have a severe performance issue with VirtualAlloc2.
        // We need to get the host's Windows version, then determine if it needs a workaround.
        // The PS4 firmware version matters on every platform: a guest compiled
        // for firmware 3.00+ only ever sees the reduced user area, and reserving
        // more than that is wasted address space. It is read here, before the
        // #if, because both branches need it and it does not depend on the host.
        const s32 sdk_ver = Common::ElfInfo::Instance().CompiledSdkVer();

#if defined(GR2_XBOX_UWP)
        // An AppContainer gets no ntdll handle, and the Windows-11-22H2
        // VirtualAlloc2 performance workaround this probe exists for is a
        // desktop concern. The console keeps the conservative user area
        // (0x10000000000): the larger speculative reservations that fail inside
        // the 5,120 MiB pool are exactly what this limit avoids.
        u64 supported_user_max = 0x10000000000ULL;
        LOG_INFO(Core, "Xbox: guest user area limited to {:#x} (firmware SDK {})",
                 supported_user_max, sdk_ver);
#else
        auto ntdll_handle = GetModuleHandleW(L"ntdll.dll");
        ASSERT_MSG(ntdll_handle, "Failed to retrieve ntdll handle");

        // Get the RtlGetVersion function
        s64(WINAPI * RtlGetVersion)(LPOSVERSIONINFOW);
        *(FARPROC*)&RtlGetVersion = GetProcAddress(ntdll_handle, "RtlGetVersion");
        ASSERT_MSG(RtlGetVersion, "failed to retrieve function pointer for RtlGetVersion");

        // Call RtlGetVersion
        RTL_OSVERSIONINFOW os_version_info{};
        RtlGetVersion(&os_version_info);

        u64 supported_user_max = USER_MAX;
        // This is the build number for Windows 11 22H2
        static constexpr s32 AffectedBuildNumber = 22621;

        // Higher PS4 firmware versions prevent higher address mappings too.
        if (os_version_info.dwBuildNumber <= AffectedBuildNumber ||
            sdk_ver >= Common::ElfInfo::FW_300) {
            supported_user_max = 0x10000000000ULL;
            // Only log the message if we're restricting the user max due to operating system.
            // Since higher compiled SDK versions also get reduced max, we don't need to log there.
            if (sdk_ver < Common::ElfInfo::FW_300) {
                LOG_WARNING(
                    Core,
                    "Older Windows version detected, reducing user max to {:#x} to avoid problems",
                    supported_user_max);
            }
        }
#endif // GR2_XBOX_UWP

#if defined(GR2_XBOX_UWP)
        // Adopt the early fixed 5 GiB reservation in-place. Releasing it here
        // would let a concurrent system allocation steal guest addresses.
        void* const early = Core::Xbox::TakeEarlyGuestArena();
        if (early) {
            const auto base = reinterpret_cast<VAddr>(early);
            regions.emplace(base, MemoryRegion{base, PAddr(-1), Core::Xbox::EarlyGuestBytes,
                                               PAGE_NOACCESS, -1, false});
            reserved_allocations.push_back(early);
        }
#endif
        // Determine the free address ranges we can access.
        VAddr next_addr = SYSTEM_MANAGED_MIN;
        MEMORY_BASIC_INFORMATION info{};
        while (next_addr <= supported_user_max) {
            ASSERT_MSG(VirtualQuery(reinterpret_cast<PVOID>(next_addr), &info, sizeof(info)),
                       "Failed to query memory information for address {:#x}", next_addr);

            // Ensure logic uses values aligned to bage boundaries.
            next_addr = reinterpret_cast<VAddr>(info.BaseAddress) + info.RegionSize;
            next_addr = Common::AlignUp(next_addr, alignment);

            // Prevent size from going past supported_user_max
            u64 size = info.RegionSize;
            if (next_addr > supported_user_max) {
                size -= (next_addr - supported_user_max);
            }
            size = Common::AlignDown(size, alignment);

            // Check for free memory areas
            // Restrict region size to avoid overly fragmenting the virtual memory space.
            if (info.State == MEM_FREE && info.RegionSize > 0x1000000) {
                VAddr addr = FloorToGranularity(
                    Common::AlignUp(reinterpret_cast<VAddr>(info.BaseAddress), alignment));
#if defined(GR2_XBOX_UWP)
                // Keep a whole granularity between this range and
                // EarlyGuestBase -- do not merely stop at it.
                //
                // EarlyGuestBase is reserved separately, before WinRT, SDL and
                // D3D12 start, and the guest arena is adopted in place. If the
                // queried range below it ends exactly at EarlyGuestBase the two
                // reservations touch, Windows merges their free extents, and the
                // range this loop reports then runs from the bottom of the low
                // area straight through the arena to the top of the user area. A
                // guest mapping placed in that range is free in the VMA map and
                // still cannot be committed, because a commit cannot cross from
                // one reservation into another. That is the shape that produced
                // `Cannot fit region into one placeholder`.
                //
                // Ending one granularity early keeps the two reservations
                // disjoint whatever VirtualQuery reported, so the span list has a
                // boundary exactly where the commit limit is.
                if (early && addr < Core::Xbox::EarlyGuestBase) {
                    const VAddr guard = Core::Xbox::EarlyGuestBase - REGION_GRANULARITY;
                    if (addr + size > guard) {
                        size = guard > addr ? guard - addr : 0;
                    }
                }
                if (size <= 0x1000000) {
                    continue;
                }
#endif
                regions.emplace(addr,
                                MemoryRegion{addr, PAddr(-1), size, PAGE_NOACCESS, -1, false});
            }
        }

        // Reserve all detected free regions.
        for (auto region : regions) {
#if defined(GR2_XBOX_UWP)
            if (early && region.second.base == Core::Xbox::EarlyGuestBase) continue;
            // Placeholder-free reservation: 0 bytes committed at startup, sub-ranges
            // committed/decommitted directly via VirtualAllocFromApp / VirtualFree.
            auto addr = static_cast<u8*>(WinCompat::VirtualAllocCompat(
                reinterpret_cast<PVOID>(region.second.base), region.second.size,
                MEM_RESERVE, PAGE_NOACCESS));
            ASSERT_MSG(addr, "Unable to reserve virtual address space: {}",
                       Common::GetLastErrorMsg());
            reserved_allocations.push_back(addr);
#else
            auto addr = static_cast<u8*>(WinCompat::VirtualAlloc2Compat(
                process, reinterpret_cast<PVOID>(region.second.base), region.second.size,
                MEM_RESERVE | MEM_RESERVE_PLACEHOLDER, PAGE_NOACCESS, NULL, 0));
            // All marked regions should reserve fine since they're free.
            ASSERT_MSG(addr, "Unable to reserve virtual address space: {}",
                       Common::GetLastErrorMsg());
#endif
        }

        // Set these constants to ensure code relying on them works.
        // These do not fully encapsulate the state of the address space.
        system_managed_base = reinterpret_cast<u8*>(regions.begin()->first);
        system_managed_size = SystemManagedSize - (regions.begin()->first - SYSTEM_MANAGED_MIN);
        system_reserved_base = reinterpret_cast<u8*>(SYSTEM_RESERVED_MIN);
        system_reserved_size = SystemReservedSize;
        user_base = reinterpret_cast<u8*>(USER_MIN);
        user_size = supported_user_max - USER_MIN - 1;

#if defined(GR2_XBOX_UWP)
        // Placeholder-free Xbox UWP architecture:
        // Do NOT create or map a 3.2 GiB backing section view at startup (which
        // would eagerly consume the 5,120 MiB Game Mode pool and force dual-view
        // placeholder splitting). Guest pages are committed on demand directly at
        // their guest virtual addresses (0 MiB initial commit) and decommitted on
        // unmap. Unmapped Direct slices are preserved in a 0-byte sparse file.
        backing_handle = nullptr;
        backing_base = nullptr;

        direct_backing_file = reinterpret_cast<HANDLE>(
            Core::Xbox::CreateGuestSwapFile(L"gr2-guest-dmem-swap.bin"));
        const HANDLE pager_swap_file = reinterpret_cast<HANDLE>(
            Core::Xbox::CreateGuestSwapFile(L"gr2-guest-swap.bin"));
        ASSERT_MSG(pager_swap_file && pager_swap_file != INVALID_HANDLE_VALUE,
                   "Unable to create the sparse LocalState guest swap file: {}",
                   Common::GetLastErrorMsg());
        guest_page_pager = Core::Xbox::CreateUwpGuestPagePager(
            0, nullptr, reinterpret_cast<std::uintptr_t>(pager_swap_file),
            {this, &Impl::PagerUnmapPage, &Impl::PagerProtectPage, &Impl::PagerCommitPage});
        ASSERT_MSG(guest_page_pager,
                   "Unable to initialize the UWP guest pager with real backing and host operations");

        // Resolve AddVectoredExceptionHandler / RemoveVectoredExceptionHandler
        // from KernelBase.dll using only official WindowsApp.lib APIs
        // (VirtualQuery + GetProcAddress via api-ms-win-core-libraryloader).
        // The errorhandling api-set is not statically importable in Xbox UWP
        // AppContainer, but KernelBase exports both symbols at runtime.
        MEMORY_BASIC_INFORMATION kb_mbi{};
        if (WinCompat::VirtualQueryCompat(process, reinterpret_cast<const void*>(&VirtualQuery),
                                          &kb_mbi, sizeof(kb_mbi)) != 0 &&
            kb_mbi.AllocationBase != nullptr) {
            auto* const kernelbase = static_cast<HMODULE>(kb_mbi.AllocationBase);
            const auto add_veh = reinterpret_cast<PFN_AddVectoredExceptionHandler>(
                GetProcAddress(kernelbase, "AddVectoredExceptionHandler"));
            pfn_remove_veh = reinterpret_cast<PFN_RemoveVectoredExceptionHandler>(
                GetProcAddress(kernelbase, "RemoveVectoredExceptionHandler"));
            if (add_veh != nullptr) {
                ActiveDemandCommitImpl().store(this, std::memory_order_release);
                veh_handle = add_veh(1, &Impl::DemandCommitVectoredHandler);
                if (veh_handle == nullptr) {
                    ActiveDemandCommitImpl().store(nullptr, std::memory_order_release);
                }
            }
        }
        LOG_INFO(Core, "Xbox demand-commit VEH: {} (chunk={} KiB, eager_threshold={} MiB)",
                 veh_handle ? "active" : "unavailable (falling back to eager commit)",
                 Core::Xbox::DemandCommitChunkSize / 1024,
                 Core::Xbox::DemandCommitEagerThreshold / 1_MB);
#else
        BackingSize += EmulatorSettings.GetExtraDmemInMBytes() * 1_MB +
                       EmulatorSettings.GetExtraFmemInMBytes() * 1_MB;

        backing_handle = WinCompat::CreateFileMapping2Compat(INVALID_HANDLE_VALUE, nullptr,
                                                              FILE_MAP_ALL_ACCESS,
                                                              PAGE_READWRITE, SEC_COMMIT,
                                                              BackingSize);
        ASSERT_MSG(backing_handle,
                   "Unable to create guest backing section ({}): {}",
                   BackingSize, Common::GetLastErrorMsg());
        // Allocate a virtual memory for the backing file map as placeholder
        backing_base = static_cast<u8*>(WinCompat::VirtualAlloc2Compat(process, nullptr, BackingSize,
                                                      MEM_RESERVE | MEM_RESERVE_PLACEHOLDER,
                                                      PAGE_NOACCESS, nullptr, 0));
        ASSERT_MSG(backing_base, "{}", Common::GetLastErrorMsg());

        // Map backing placeholder. This will commit the pages
        void* const ret =
            WinCompat::MapViewOfFile3Compat(backing_handle, process, backing_base, 0, BackingSize,
                                  MEM_REPLACE_PLACEHOLDER, PAGE_READWRITE, nullptr, 0);
        ASSERT_MSG(ret == backing_base, "{}", Common::GetLastErrorMsg());
#endif
    }

#if defined(GR2_XBOX_UWP)
    static bool PagerUnmapPage(void* user, std::uint64_t address) {
        auto& self = *static_cast<Impl*>(user);
        const bool ok = WinCompat::VirtualFreeCompat(
            self.process, reinterpret_cast<void*>(address), Core::Xbox::GuestPagerPageSize,
            MEM_DECOMMIT);
        if (ok) {
            LOG_INFO(Core, "Guest pager unmap hook at {:#x}: MEM_DECOMMIT succeeded", address);
        } else {
            LOG_ERROR(Core, "Guest pager unmap hook at {:#x}: MEM_DECOMMIT failed ({})",
                      address, Common::GetLastErrorMsg());
        }
        return ok;
    }

    static bool PagerCommitPage(void* user, std::uint64_t address) {
        (void)user;
        void* const committed = WinCompat::VirtualAllocCompat(
            reinterpret_cast<void*>(address), Core::Xbox::GuestPagerPageSize, MEM_COMMIT,
            PAGE_READWRITE);
        return committed != nullptr;
    }

    static bool PagerProtectPage(void* user, std::uint64_t address, std::uint32_t mode) {
        auto& self = *static_cast<Impl*>(user);
        DWORD protection = PAGE_NOACCESS;
        if ((mode & Core::Xbox::GuestPageExecute) != 0) {
            if ((mode & Core::Xbox::GuestPageWrite) != 0) {
                LOG_ERROR(Core, "Guest pager protect hook refused W+X at {:#x}", address);
                return false;
            }
            protection = (mode & Core::Xbox::GuestPageRead) ? PAGE_EXECUTE_READ : PAGE_EXECUTE;
        } else if ((mode & Core::Xbox::GuestPageWrite) != 0) {
            protection = PAGE_READWRITE;
        } else if ((mode & Core::Xbox::GuestPageRead) != 0) {
            protection = PAGE_READONLY;
        }
        DWORD old_protection{};
        const bool ok = WinCompat::VirtualProtectCompat(reinterpret_cast<void*>(address),
                                                         Core::Xbox::GuestPagerPageSize,
                                                         protection, &old_protection);
        if (ok) {
            LOG_INFO(Core, "Guest pager protect hook at {:#x}: protection {:#x} succeeded",
                     address, protection);
        } else {
            LOG_ERROR(Core, "Guest pager protect hook at {:#x}: protection {:#x} failed ({})",
                      address, protection, Common::GetLastErrorMsg());
        }
        (void)self;
        return ok;
    }

    using PFN_AddVectoredExceptionHandler =
        PVOID(WINAPI*)(ULONG First, PVECTORED_EXCEPTION_HANDLER Handler);
    using PFN_RemoveVectoredExceptionHandler = ULONG(WINAPI*)(PVOID Handle);

    static std::atomic<Impl*>& ActiveDemandCommitImpl() noexcept {
        static std::atomic<Impl*> active{nullptr};
        return active;
    }

    void LockDemandCommit() noexcept {
        while (demand_commit_lock.test_and_set(std::memory_order_acquire)) {
            YieldProcessor();
        }
    }

    void UnlockDemandCommit() noexcept {
        demand_commit_lock.clear(std::memory_order_release);
    }

    static LONG CALLBACK DemandCommitVectoredHandler(PEXCEPTION_POINTERS ep) {
        if (ep == nullptr || ep->ExceptionRecord == nullptr ||
            ep->ExceptionRecord->ExceptionCode != EXCEPTION_ACCESS_VIOLATION ||
            ep->ExceptionRecord->NumberParameters < 2) {
            return EXCEPTION_CONTINUE_SEARCH;
        }
        Impl* const self = ActiveDemandCommitImpl().load(std::memory_order_acquire);
        if (self == nullptr) {
            return EXCEPTION_CONTINUE_SEARCH;
        }
        const bool is_write = ep->ExceptionRecord->ExceptionInformation[0] == 1;
        const bool is_exec = ep->ExceptionRecord->ExceptionInformation[0] == 8;
        if (is_exec) {
            return EXCEPTION_CONTINUE_SEARCH;
        }
        const VAddr fault_addr =
            static_cast<VAddr>(ep->ExceptionRecord->ExceptionInformation[1]);

        std::uint64_t chunk_base = 0;
        std::uint64_t chunk_size = 0;
        std::uint32_t desired_prot = PAGE_NOACCESS;
        self->LockDemandCommit();
        const bool tracked =
            self->demand_commit_table.LookupChunk(fault_addr, chunk_base, chunk_size, desired_prot);
        self->UnlockDemandCommit();
        if (!tracked || desired_prot == PAGE_NOACCESS) {
            return EXCEPTION_CONTINUE_SEARCH;
        }
        if (is_write && desired_prot != PAGE_READWRITE && desired_prot != PAGE_WRITECOPY) {
            return EXCEPTION_CONTINUE_SEARCH;
        }

        MEMORY_BASIC_INFORMATION mbi{};
        if (WinCompat::VirtualQueryCompat(self->process, reinterpret_cast<const void*>(fault_addr),
                                          &mbi, sizeof(mbi)) == 0) {
            return EXCEPTION_CONTINUE_SEARCH;
        }
        if (mbi.State == MEM_COMMIT) {
            const DWORD p = mbi.Protect & 0xFF;
            if (is_write) {
                return (p == PAGE_READWRITE || p == PAGE_WRITECOPY) ? EXCEPTION_CONTINUE_EXECUTION
                                                                    : EXCEPTION_CONTINUE_SEARCH;
            }
            return (p != PAGE_NOACCESS) ? EXCEPTION_CONTINUE_EXECUTION : EXCEPTION_CONTINUE_SEARCH;
        }
        if (mbi.State != MEM_RESERVE) {
            return EXCEPTION_CONTINUE_SEARCH;
        }

        const VAddr mbi_begin = reinterpret_cast<VAddr>(mbi.BaseAddress);
        const VAddr mbi_end = mbi_begin + mbi.RegionSize;
        const VAddr commit_begin = std::max<VAddr>(chunk_base, mbi_begin);
        const VAddr commit_end = std::min<VAddr>(chunk_base + chunk_size, mbi_end);
        if (commit_end <= commit_begin) {
            return EXCEPTION_CONTINUE_SEARCH;
        }

        void* const committed = WinCompat::VirtualAllocCompat(
            reinterpret_cast<void*>(commit_begin), commit_end - commit_begin, MEM_COMMIT,
            desired_prot);
        if (committed != nullptr) {
            self->demand_commit_faults.fetch_add(1, std::memory_order_relaxed);
            self->demand_commit_bytes.fetch_add(commit_end - commit_begin,
                                                std::memory_order_relaxed);
            return EXCEPTION_CONTINUE_EXECUTION;
        }
        self->demand_commit_failures.fetch_add(1, std::memory_order_relaxed);
        return EXCEPTION_CONTINUE_SEARCH;
    }
#endif

    ~Impl() {
#if defined(GR2_XBOX_UWP)
        ActiveDemandCommitImpl().store(nullptr, std::memory_order_release);
        if (veh_handle != nullptr && pfn_remove_veh != nullptr) {
            pfn_remove_veh(veh_handle);
            veh_handle = nullptr;
        }
        LOG_INFO(Core, "Xbox demand-commit summary: faults={}, committed={} MiB, failures={}",
                 demand_commit_faults.load(std::memory_order_relaxed),
                 demand_commit_bytes.load(std::memory_order_relaxed) / 1_MB,
                 demand_commit_failures.load(std::memory_order_relaxed));
        for (void* alloc_base : reserved_allocations) {
            if (alloc_base != nullptr) {
                WinCompat::VirtualFreeCompat(process, alloc_base, 0, MEM_RELEASE);
            }
        }
        if (direct_backing_file && direct_backing_file != INVALID_HANDLE_VALUE) {
            CloseHandle(direct_backing_file);
        }
#else
        if (virtual_base) {
            if (!VirtualFree(virtual_base, 0, MEM_RELEASE)) {
                LOG_CRITICAL(Core, "Failed to free virtual memory");
            }
        }
        if (backing_base) {
            if (!UnmapViewOfFile2(process, backing_base, MEM_PRESERVE_PLACEHOLDER)) {
                LOG_CRITICAL(Core, "Failed to unmap backing memory placeholder");
            }
            if (!VirtualFreeEx(process, backing_base, 0, MEM_RELEASE)) {
                LOG_CRITICAL(Core, "Failed to free backing memory");
            }
        }
        if (backing_handle && !CloseHandle(backing_handle)) {
            LOG_CRITICAL(Core, "Failed to free backing memory file handle");
        }
#endif
    }

    bool ProtectCodeBackingAlias(const MemoryRegion& region, VAddr guest_addr, u64 size,
                                 bool executable) {
#if defined(GR2_XBOX_UWP)
        if (backing_base != nullptr && region.exec_capable && region.phys_base != -1 && size != 0) {
            const u64 physical = region.phys_base + (guest_addr - region.base);
            DWORD old_protect{};
            const ULONG alias_protect = executable ? PAGE_READONLY : PAGE_READWRITE;
            if (!WinCompat::VirtualProtectCompat(backing_base + physical, size, alias_protect,
                                                  &old_protect)) {
                UNREACHABLE_MSG("Failed to protect guest writable alias for address {:#x}, "
                                "physical offset {:#x}: {}",
                                guest_addr, physical, Common::GetLastErrorMsg());
            }
        }
#else
        (void)region;
        (void)guest_addr;
        (void)size;
        (void)executable;
#endif
        return true;
    }

#if defined(GR2_XBOX_UWP)
    void SaveDirectSliceLocked(PAddr phys_addr, VAddr virtual_addr, u64 size, ULONG cur_prot) {
        (void)cur_prot;
        const u64 direct_limit = DirectMemoryEnd();
        if (!preserve_direct_on_unmap.load(std::memory_order_acquire) ||
            direct_backing_file == nullptr || direct_backing_file == INVALID_HANDLE_VALUE ||
            phys_addr >= direct_limit || size == 0) {
            return;
        }
        const u64 clamped_end = std::min<u64>(phys_addr + size, direct_limit);
        const u64 total_len = clamped_end - phys_addr;
        // Walk with VirtualQuery and only save MEM_COMMIT sub-ranges so
        // demand-committed MEM_RESERVE holes are never faulted/committed right
        // before MEM_DECOMMIT.
        u64 offset_in_slice = 0;
        while (offset_in_slice < total_len) {
            const VAddr cur_va = virtual_addr + offset_in_slice;
            MEMORY_BASIC_INFORMATION mbi{};
            if (WinCompat::VirtualQueryCompat(process, reinterpret_cast<const void*>(cur_va), &mbi,
                                              sizeof(mbi)) == 0) {
                break;
            }
            const VAddr mbi_end = reinterpret_cast<VAddr>(mbi.BaseAddress) + mbi.RegionSize;
            const u64 step = std::min<u64>(mbi_end - cur_va, total_len - offset_in_slice);
            if (step == 0) {
                break;
            }
            if (mbi.State == MEM_COMMIT) {
                if ((mbi.Protect & 0xFF) == PAGE_NOACCESS) {
                    DWORD old_prot{};
                    WinCompat::VirtualProtectCompat(reinterpret_cast<PVOID>(cur_va), step,
                                                    PAGE_READONLY, &old_prot);
                }
                const PAddr seg_phys = phys_addr + offset_in_slice;
                LARGE_INTEGER file_offset{};
                file_offset.QuadPart = static_cast<LONGLONG>(seg_phys);
                if (SetFilePointerEx(direct_backing_file, file_offset, nullptr, FILE_BEGIN)) {
                    const auto* src = reinterpret_cast<const u8*>(cur_va);
                    u64 rem = step;
                    bool ok = true;
                    while (rem > 0) {
                        const DWORD chunk = static_cast<DWORD>(std::min<u64>(rem, 64_MB));
                        DWORD written = 0;
                        if (!WriteFile(direct_backing_file, src, chunk, &written, nullptr) ||
                            written != chunk) {
                            ok = false;
                            break;
                        }
                        src += chunk;
                        rem -= chunk;
                    }
                    if (ok) {
                        saved_direct_extents.insert(
                            boost::icl::interval<PAddr>::right_open(seg_phys, seg_phys + step));
                    }
                }
            }
            offset_in_slice += step;
        }
    }

    void RestoreDirectSlicesLocked(PAddr phys_addr, void* dst_ptr, u64 size,
                                   bool commit_each_slice = false,
                                   ULONG restore_prot = PAGE_READWRITE) {
        if (direct_backing_file == nullptr || direct_backing_file == INVALID_HANDLE_VALUE ||
            phys_addr >= DirectMemoryEnd() || size == 0 || saved_direct_extents.empty()) {
            return;
        }
        const u64 clamped_end = std::min<u64>(phys_addr + size, DirectMemoryEnd());
        const auto query = boost::icl::interval<PAddr>::right_open(phys_addr, clamped_end);
        const auto overlap = saved_direct_extents & query;
        auto* dst_base = static_cast<u8*>(dst_ptr);
        for (const auto& seg : overlap) {
            const PAddr seg_begin = seg.lower();
            const u64 seg_size = seg.upper() - seg_begin;
            u64 remaining = seg_size;
            u8* dst = dst_base + (seg_begin - phys_addr);
            if (commit_each_slice) {
                void* const committed =
                    WinCompat::VirtualAllocCompat(dst, seg_size, MEM_COMMIT, PAGE_READWRITE);
                if (committed == nullptr) {
                    GuestMappingFailure(reinterpret_cast<VAddr>(dst), seg_size);
                }
            }
            LARGE_INTEGER offset{};
            offset.QuadPart = static_cast<LONGLONG>(seg_begin);
            if (!SetFilePointerEx(direct_backing_file, offset, nullptr, FILE_BEGIN)) {
                continue;
            }
            u8* cursor = dst;
            while (remaining > 0) {
                const DWORD chunk = static_cast<DWORD>(std::min<u64>(remaining, 64_MB));
                DWORD got = 0;
                if (!ReadFile(direct_backing_file, cursor, chunk, &got, nullptr) || got == 0) {
                    break;
                }
                cursor += got;
                remaining -= got;
            }
            if (commit_each_slice && restore_prot != PAGE_READWRITE) {
                DWORD old_flags{};
                WinCompat::VirtualProtectCompat(dst, seg_size, restore_prot, &old_flags);
            }
        }
    }

    void DiscardDirectBacking(PAddr phys_addr, u64 size) {
        if (size == 0) {
            return;
        }
        std::scoped_lock lk{mutex};
        saved_direct_extents.erase(
            boost::icl::interval<PAddr>::right_open(phys_addr, phys_addr + size));
    }
#endif

    [[noreturn]] void GuestMappingFailure(VAddr address, u64 size) {
        const DWORD error = GetLastError();
#if defined(GR2_XBOX_UWP)
        if (error == ERROR_COMMITMENT_LIMIT) {
            UNREACHABLE_MSG("Xbox guest memory hard stop: a {:#x}-byte mapping at {:#x} exceeded "
                            "the configured {} MiB guest ceiling under the 5,120 MiB pool. "
                            "Reduce guest memory or graphics load.",
                            size, address, Core::Xbox::EffectiveGuestMemoryCeiling() / 1_MB);
        }
#endif
        UNREACHABLE_MSG("Guest mapping at {:#x}, size {:#x} failed: {}", address, size,
                        Common::GetLastErrorMsg());
    }

    void* MapRegion(MemoryRegion* region,
                    std::span<const MEMORY_BASIC_INFORMATION> protections = {}) {
        VAddr virtual_addr = region->base;
        PAddr phys_addr = region->phys_base;
        u64 size = region->size;
        ULONG prot = region->prot;
        s32 fd = region->fd;

#if defined(GR2_XBOX_UWP)
        (void)protections;
        // Demand-commit large (> 4 MiB) anonymous non-executable guest mappings
        // in USER_AREA (>= USER_MIN) via VEH so upfront multi-GiB PS4 direct/
        // flexible reservations only charge Xbox's 5,120 MiB commit pool for
        // pages the game actually touches. Low SYSTEM_MANAGED ELF/PRX module
        // segments (< USER_MIN) stay eagerly committed for linker relocations
        // and W^X patching.
        const bool can_demand_commit =
            veh_handle != nullptr && fd == -1 && !region->exec_capable &&
            prot != PAGE_EXECUTE && prot != PAGE_EXECUTE_READ &&
            virtual_addr >= USER_MIN &&
            size > Core::Xbox::DemandCommitEagerThreshold;
        if (can_demand_commit) {
            LockDemandCommit();
            const bool registered = demand_commit_table.Register(virtual_addr, size, prot);
            UnlockDemandCommit();
            if (registered) {
                void* const ptr = reinterpret_cast<void*>(virtual_addr);
                if (phys_addr != -1 && phys_addr < DirectMemoryEnd()) {
                    RestoreDirectSlicesLocked(phys_addr, ptr, size, true, prot);
                }
                return ptr;
            }
        }

        // Eager commit path (small mappings <= 4 MiB, file-backed, executable,
        // or fallback when VEH / demand-commit table is unavailable).
        void* ptr = WinCompat::VirtualAllocCompat(reinterpret_cast<PVOID>(virtual_addr), size,
                                                  MEM_COMMIT, PAGE_READWRITE);
        if (!ptr) {
            GuestMappingFailure(virtual_addr, size);
        }
        if (fd != -1 && phys_addr != -1) {
            HANDLE file_handle = reinterpret_cast<HANDLE>(static_cast<intptr_t>(fd));
            u64 remaining = size;
            u64 cur_off = phys_addr;
            auto* dst = static_cast<u8*>(ptr);
            while (remaining > 0) {
                OVERLAPPED ov{};
                ov.Offset = static_cast<DWORD>(cur_off & 0xffffffffull);
                ov.OffsetHigh = static_cast<DWORD>((cur_off >> 32) & 0xffffffffull);
                const DWORD chunk = static_cast<DWORD>(std::min<u64>(remaining, 64_MB));
                DWORD got = 0;
                if (!ReadFile(file_handle, dst, chunk, &got, &ov) || got == 0) {
                    break;
                }
                dst += got;
                cur_off += got;
                remaining -= got;
            }
        } else if (fd == -1 && phys_addr != -1 && phys_addr < DirectMemoryEnd()) {
            RestoreDirectSlicesLocked(phys_addr, ptr, size);
        }
        if (prot != PAGE_READWRITE) {
            DWORD old_flags{};
            const bool ret = WinCompat::VirtualProtectCompat(ptr, size, prot, &old_flags);
            ASSERT_MSG(ret, "VirtualProtectFromApp failed at {:#x}, size {:#x}: {}", virtual_addr,
                       size, Common::GetLastErrorMsg());
        }
        return ptr;
#else
        void* ptr = nullptr;
        if (phys_addr != -1) {
            HANDLE backing = fd != -1 ? reinterpret_cast<HANDLE>(fd) : backing_handle;
            if (fd != -1 && prot == PAGE_READONLY) {
                // Allocate the memory for the mapping
                DWORD resultvar;
                ptr = WinCompat::VirtualAlloc2Compat(process, reinterpret_cast<PVOID>(virtual_addr), size,
                                    MEM_RESERVE | MEM_COMMIT | MEM_REPLACE_PLACEHOLDER,
                                    PAGE_READWRITE, nullptr, 0);
                if (!ptr) GuestMappingFailure(virtual_addr, size);

                // Use ReadFile to read file contents into the memory area.
                // Create an OVERLAPPED with the file offset, then supply that to ReadFile
                OVERLAPPED param{};
                // Offset is the least-significant 32 bits, OffsetHigh is the most-significant.
                param.Offset = phys_addr & 0xffffffffull;
                param.OffsetHigh = (phys_addr & 0xffffffff00000000ull) >> 32;
                bool ret = ReadFile(backing, ptr, size, &resultvar, &param);
                ASSERT_MSG(ret, "ReadFile failed. {}", Common::GetLastErrorMsg());

                // ReadFile moves the file pointer, restore it with SetFilePointer
                s64 size_to_move = -size;
                LONG size_low = size_to_move & 0xffffffffull;
                LONG size_high = (size_to_move & 0xffffffff00000000ull) >> 32;
                ret = SetFilePointer(backing, size_low, &size_high, FILE_CURRENT);

                // Protect the memory area appropriately
                ret = WinCompat::VirtualProtectCompat(ptr, size, prot, &resultvar);
                ASSERT_MSG(ret, "VirtualProtect failed. {}", Common::GetLastErrorMsg());
            } else {
                if (prot == PAGE_NOACCESS) {
                    DWORD resultvar;
                    ptr = WinCompat::MapViewOfFile3Compat(backing, process, reinterpret_cast<PVOID>(virtual_addr),
                                         phys_addr, size, MEM_REPLACE_PLACEHOLDER, PAGE_READWRITE,
                                         nullptr, 0);
                    if (!ptr) GuestMappingFailure(virtual_addr, size);
                    bool ret = WinCompat::VirtualProtectCompat(ptr, size, prot, &resultvar);
                    ASSERT_MSG(ret, "VirtualProtect failed. {}", Common::GetLastErrorMsg());
                } else {
                    ptr =
                        WinCompat::MapViewOfFile3Compat(backing, process,
                                                        reinterpret_cast<PVOID>(virtual_addr),
                                       phys_addr, size, MEM_REPLACE_PLACEHOLDER, prot, nullptr, 0);
                    if (!ptr) GuestMappingFailure(virtual_addr, size);
                }
            }
        } else {
            ptr =
                WinCompat::VirtualAlloc2Compat(process, reinterpret_cast<PVOID>(virtual_addr), size,
                              MEM_RESERVE | MEM_COMMIT | MEM_REPLACE_PLACEHOLDER, prot, nullptr, 0);
        }
        if (!ptr) GuestMappingFailure(virtual_addr, size);

        for (const auto& info : protections) {
            const VAddr info_base = reinterpret_cast<VAddr>(info.BaseAddress);
            const VAddr begin = std::max(info_base, virtual_addr);
            const VAddr end = std::min(info_base + info.RegionSize, virtual_addr + size);
            if (begin >= end) {
                continue;
            }
            DWORD old_flags{};
            const bool ret =
                WinCompat::VirtualProtectCompat(LPVOID(begin), end - begin, info.Protect, &old_flags);
            ASSERT_MSG(ret, "VirtualProtectEx failed. {}", Common::GetLastErrorMsg());
        }
        return ptr;
#endif
    }

    std::vector<MEMORY_BASIC_INFORMATION> QueryProtections(const MemoryRegion& region,
                                                           VAddr skip_addr, u64 skip_size) {
        std::vector<MEMORY_BASIC_INFORMATION> protections;
        const VAddr end = region.base + region.size;
        for (VAddr addr = region.base; addr < end;) {
            if (addr >= skip_addr && addr < skip_addr + skip_size) {
                addr = skip_addr + skip_size;
                continue;
            }
            MEMORY_BASIC_INFORMATION info{};
            const bool ret = WinCompat::VirtualQueryCompat(process, LPCVOID(addr), &info,
                                                          sizeof(info)) != 0;
            ASSERT_MSG(ret, "VirtualQuery failed. {}", Common::GetLastErrorMsg());
            if (info.Protect != region.prot) {
                protections.push_back(info);
            }
            addr = reinterpret_cast<VAddr>(info.BaseAddress) + info.RegionSize;
        }
        return protections;
    }

    // Releases the first `size` bytes of `region` back to the host. A partial
    // release only happens when the region is wider than the unmapped range,
    // which is the case where the range crossed a reservation boundary and so
    // could not be split in the bookkeeping; releasing the whole region there
    // would decommit memory outside the request.
    void UnmapRegion(MemoryRegion* region, u64 size = 0) {
        VAddr virtual_addr = region->base;
        PAddr phys_base = region->phys_base;
        if (size == 0 || size > region->size) {
            size = region->size;
        }
        ULONG prot = region->prot;
        s32 fd = region->fd;

#if defined(GR2_XBOX_UWP)
        LockDemandCommit();
        demand_commit_table.Unregister(virtual_addr, size);
        UnlockDemandCommit();
        if (fd == -1 && phys_base != -1 && phys_base < DirectMemoryEnd()) {
            SaveDirectSliceLocked(phys_base, virtual_addr, size, prot);
        }
        const bool ret = WinCompat::VirtualFreeCompat(process, reinterpret_cast<PVOID>(virtual_addr),
                                                      size, MEM_DECOMMIT);
        ASSERT_MSG(ret, "MEM_DECOMMIT on virtual_addr {:#x}, size {:#x} failed: {}", virtual_addr,
                   size, Common::GetLastErrorMsg());
#else
        bool ret = false;
        if ((fd != -1 && prot != PAGE_READONLY) || (fd == -1 && phys_base != -1)) {
            ret = UnmapViewOfFile2(process, reinterpret_cast<PVOID>(virtual_addr),
                                   MEM_PRESERVE_PLACEHOLDER);
        } else {
            ret = VirtualFreeEx(process, reinterpret_cast<PVOID>(virtual_addr), size,
                                MEM_RELEASE | MEM_PRESERVE_PLACEHOLDER);
        }
        ASSERT_MSG(ret, "Unmap on virtual_addr {:#x}, size {:#x} failed: {}", virtual_addr, size,
                   Common::GetLastErrorMsg());
#endif
    }

    void SplitRegion(VAddr virtual_addr, u64 size) {
        // First, get the region this range covers
        auto it = std::prev(regions.upper_bound(virtual_addr));

        // A region is the bookkeeping for exactly one host reservation, and the
        // range has to lie inside it. Running past its end means the request
        // straddles the boundary between two reservations, which no single
        // placeholder can cover; the caller has to be told, so that it fails the
        // guest's mapping instead of splitting bookkeeping across a boundary no
        // reservation spans.
        //
        // This was the `Cannot fit region into one placeholder` assertion in the
        // hardware log: the guest asked to map 991 MiB of direct memory at an
        // address picked by `SearchFree`, the free VMA there was the whole
        // 0x100000000..0x10000000000 user span, and the 991 MiB crossed from the
        // 5 GiB early reservation into the next one. `SearchFree` now only hands
        // out addresses inside one region, and this check turns any remaining
        // case into a reported error rather than a crash.
        //
        // Every caller runs under the address-space lock and releases it on
        // return.
        if (it == regions.end() || it->second.base > virtual_addr ||
            it->second.base + it->second.size < virtual_addr + size) {
            LOG_ERROR(Core,
                      "Range {:#x}-{:#x} does not fit inside one reserved region "
                      "({:#x}-{:#x}); refusing to split across a placeholder boundary",
                      virtual_addr, virtual_addr + size, it->second.base,
                      it->second.base + it->second.size);
            return;
        }

#if defined(GR2_XBOX_UWP)
        // Placeholder-free Xbox UWP: MEM_RESERVE ranges allow committing,
        // protecting, and decommitting arbitrary page-aligned sub-ranges in
        // place without unmapping or splitting OS placeholders.
        if (it->second.base != virtual_addr) {
            auto& region = it->second;
            const u64 base_offset = virtual_addr - region.base;
            const u64 next_region_size = region.size - base_offset;
            const PAddr next_region_phys_base =
                (region.is_mapped && region.phys_base != -1) ? (region.phys_base + base_offset)
                                                             : PAddr(-1);
            region.size = base_offset;
            it = regions.emplace_hint(std::next(it), virtual_addr,
                                      MemoryRegion{virtual_addr, next_region_phys_base,
                                                   next_region_size, region.prot, region.fd,
                                                   region.is_mapped, region.exec_capable});
        }
        if (it->second.size != size) {
            auto& region = it->second;
            const VAddr next_region_addr = region.base + size;
            const u64 next_region_size = region.size - size;
            const PAddr next_region_phys_base =
                (region.is_mapped && region.phys_base != -1) ? (region.phys_base + size)
                                                             : PAddr(-1);
            region.size = size;
            regions.emplace_hint(std::next(it), next_region_addr,
                                 MemoryRegion{next_region_addr, next_region_phys_base,
                                              next_region_size, region.prot, region.fd,
                                              region.is_mapped, region.exec_capable});
        }
#else
        // If the region is mapped, we need to unmap first before we can modify the placeholders.
        std::vector<MEMORY_BASIC_INFORMATION> protections;
        if (it->second.is_mapped) {
            ASSERT_MSG(it->second.phys_base != -1 || !it->second.is_mapped,
                       "Cannot split unbacked mapping");
            protections = QueryProtections(it->second, virtual_addr, size);
            UnmapRegion(&it->second);
        }

        // We need to split this region to create a matching placeholder.
        if (it->second.base != virtual_addr) {
            // Requested address is not the start of the containing region,
            // create a new region to represent the memory before the requested range.
            auto& region = it->second;
            u64 base_offset = virtual_addr - region.base;
            u64 next_region_size = region.size - base_offset;
            PAddr next_region_phys_base = -1;
            if (region.is_mapped) {
                next_region_phys_base = region.phys_base + base_offset;
            }
            region.size = base_offset;

            // Use VirtualFreeEx to create the split.
            if (!VirtualFreeEx(process, LPVOID(region.base), region.size,
                               MEM_RELEASE | MEM_PRESERVE_PLACEHOLDER)) {
                UNREACHABLE_MSG("Region splitting failed: {}", Common::GetLastErrorMsg());
            }

            // If the mapping was mapped, remap the region.
            if (region.is_mapped) {
                MapRegion(&region, protections);
            }

            // Store a new region matching the removed area.
            it = regions.emplace_hint(std::next(it), virtual_addr,
                                      MemoryRegion{virtual_addr, next_region_phys_base,
                                                   next_region_size, region.prot, region.fd,
                                                   region.is_mapped, region.exec_capable});
        }

        // At this point, the region's base will match virtual_addr.
        // Now check for a size difference.
        if (it->second.size != size) {
            // The requested size is smaller than the current region placeholder.
            // Update region to match the requested region,
            // then make a new region to represent the remaining space.
            auto& region = it->second;
            VAddr next_region_addr = region.base + size;
            u64 next_region_size = region.size - size;
            PAddr next_region_phys_base = -1;
            if (region.is_mapped) {
                next_region_phys_base = region.phys_base + size;
            }
            region.size = size;

            // Store the new region matching the remaining space
            regions.emplace_hint(std::next(it), next_region_addr,
                                 MemoryRegion{next_region_addr, next_region_phys_base,
                                              next_region_size, region.prot, region.fd,
                                              region.is_mapped, region.exec_capable});

            // Use VirtualFreeEx to create the split.
            if (!VirtualFreeEx(process, LPVOID(region.base), region.size,
                               MEM_RELEASE | MEM_PRESERVE_PLACEHOLDER)) {
                UNREACHABLE_MSG("Region splitting failed: {}", Common::GetLastErrorMsg());
            }

            // If these regions were mapped, then map the unmapped area beyond the requested range.
            if (region.is_mapped) {
                MapRegion(&std::next(it)->second, protections);
            }
        }

        // If the requested region was mapped, remap it.
        if (it->second.is_mapped) {
            MapRegion(&it->second);
        }
#endif
    }

    void* Map(VAddr virtual_addr, PAddr phys_addr, u64 size, ULONG prot, s32 fd = -1,
              bool exec_capable = false) {
        std::scoped_lock lk{mutex};
        // Get a pointer to the region containing virtual_addr
        auto it = std::prev(regions.upper_bound(virtual_addr));

        // If needed, split surrounding regions to create a placeholder
        if (it->first != virtual_addr || it->second.size != size) {
            SplitRegion(virtual_addr, size);
            it = std::prev(regions.upper_bound(virtual_addr));
            // SplitRegion rejects a range that crosses a reservation boundary.
            // Committing it anyway would commit inside a neighbouring host
            // allocation, so the mapping fails instead.
            if (it->second.base != virtual_addr || it->second.size != size) {
                return nullptr;
            }
        }

        // Get the address and region for this range.
        auto& [base, region] = *it;
        ASSERT_MSG(!region.is_mapped, "Cannot overwrite mapped region");

        // Now we have a region matching the requested region, perform the actual mapping.
        region.is_mapped = true;
        region.phys_base = phys_addr;
        region.prot = prot;
        region.fd = fd;
        region.exec_capable = exec_capable;
        return MapRegion(&region);
    }

    void CoalesceFreeRegions(VAddr virtual_addr) {
        // First, get the region to update
        auto it = std::prev(regions.upper_bound(virtual_addr));
        ASSERT_MSG(!it->second.is_mapped, "Cannot coalesce mapped regions");

        // Check if there are adjacent free placeholders before this area.
        bool can_coalesce = false;
        auto it_prev = it != regions.begin() ? std::prev(it) : regions.end();
        while (it_prev != regions.end() && !it_prev->second.is_mapped &&
               it_prev->first + it_prev->second.size == it->first) {
            // If there is an earlier region, move our iterator to that and increase size.
            it_prev->second.size = it_prev->second.size + it->second.size;
            regions.erase(it);
            it = it_prev;

            // Mark this region as coalesce-able.
            can_coalesce = true;

            // Get the next previous region.
            it_prev = it != regions.begin() ? std::prev(it) : regions.end();
        }

        // Check if there are adjacent free placeholders after this area.
        auto it_next = std::next(it);
        while (it_next != regions.end() && !it_next->second.is_mapped &&
               it->first + it->second.size == it_next->first) {
            // If there is a later region, increase our current region's size
            it->second.size = it->second.size + it_next->second.size;
            regions.erase(it_next);

            // Mark this region as coalesce-able.
            can_coalesce = true;

            // Get the next region
            it_next = std::next(it);
        }

        // If there are placeholders to coalesce, then coalesce them.
#if !defined(GR2_XBOX_UWP)
        if (can_coalesce) {
            if (!VirtualFreeEx(process, LPVOID(it->first), it->second.size,
                               MEM_RELEASE | MEM_COALESCE_PLACEHOLDERS)) {
                UNREACHABLE_MSG("Region coalescing failed: {}", Common::GetLastErrorMsg());
            }
        }
#else
        (void)can_coalesce;
        // Placeholder-free Xbox UWP: avoid crossing initial MEM_RESERVE boundaries
        // during coalescing so every region remains within one VirtualAllocFromApp
        // reservation.
#endif
    }

    VAddr Unmap(VAddr virtual_addr, u64* size) {
        std::scoped_lock lk{mutex};
        // Loop through all regions in the requested range
        u64 remaining_size = *size;
        VAddr current_addr = virtual_addr;
        while (remaining_size > 0) {
            // Get a pointer to the region containing virtual_addr
            auto it = std::prev(regions.upper_bound(current_addr));

            // If necessary, split regions to ensure a valid unmap.
            // To prevent complication, ensure size is within the bounds of the current region.
            u64 base_offset = current_addr - it->second.base;
            u64 size_to_unmap = std::min<u64>(it->second.size - base_offset, remaining_size);
            if (current_addr != it->second.base || size_to_unmap != it->second.size) {
                SplitRegion(current_addr, size_to_unmap);
                it = std::prev(regions.upper_bound(current_addr));
            }

            // SplitRegion refuses a range that straddles two reservations, so the
            // bookkeeping may still describe a wider span than the one being
            // unmapped. Only the part of this region that lies under the request
            // is decommitted; the walk then continues in the next one.
            const u64 region_offset = current_addr >= it->second.base
                                          ? current_addr - it->second.base
                                          : 0;
            const u64 region_available =
                it->second.size > region_offset ? it->second.size - region_offset : 0;
            const u64 region_size = std::min<u64>(size_to_unmap, region_available);
            if (region_size == 0) {
                LOG_ERROR(Core, "Unmap {:#x}: no reserved region covers this address",
                          current_addr);
                break;
            }

            // Get the address and region corresponding to this range.
            auto& [base, region] = *it;

            // Unmap the region if it was previously mapped
            if (region.is_mapped) {
                UnmapRegion(&region, region_size);
            }

            // Update region data
            region.is_mapped = false;
            region.fd = -1;
            region.phys_base = -1;
            region.prot = PAGE_NOACCESS;

            // Update loop variables
            remaining_size -= region_size;
            current_addr += region_size;
        }

        // Coalesce any free space produced from these unmaps.
        CoalesceFreeRegions(virtual_addr);

        return virtual_addr;
    }

    bool IsGuestCodeMapping(VAddr virtual_addr, u64 size) {
        std::scoped_lock lk{mutex};
        if (size == 0 || virtual_addr > UINT64_MAX - size) return false;
        const VAddr end = virtual_addr + size;
        auto it = regions.upper_bound(virtual_addr);
        if (it == regions.begin()) return false;
        --it;
        VAddr current = virtual_addr;
        while (current < end) {
            if (it == regions.end() || it->second.base > current || !it->second.is_mapped ||
                !it->second.exec_capable) return false;
            current = std::min(end, it->second.base + it->second.size);
            ++it;
        }
        return true;
    }

    void Protect(VAddr virtual_addr, u64 size, bool read, bool write, bool execute) {
        std::scoped_lock lk{mutex};
        DWORD new_flags{};

        if (write && !read) {
            // While write-only CPU protection isn't possible, write-only GPU protection is.
            LOG_WARNING(Core, "Converting write-only protection to read-write");
        }

        // All cases involving execute permissions have separate permissions.
        if (execute) {
            // If there's some form of write protection requested, provide read-write permissions.
            if (write) {
                // Strict W^X: the range is made writable and non-executable only
                // for the duration of the write, then sealed back to execute-read by the
                // caller through Core::Wx::SealExecutable().
                new_flags = PAGE_READWRITE;
            } else if (read && !write) {
                new_flags = PAGE_EXECUTE_READ;
            } else {
                new_flags = PAGE_EXECUTE;
            }
        } else {
            if (write) {
                new_flags = PAGE_READWRITE;
            } else if (read && !write) {
                new_flags = PAGE_READONLY;
            } else {
                new_flags = PAGE_NOACCESS;
            }
        }

        // If no flags are assigned, then something's gone wrong.
        if (new_flags == 0) {
            LOG_CRITICAL(Core,
                         "Unsupported protection flag combination for address {:#x}, size {}, "
                         "read={}, write={}, execute={}",
                         virtual_addr, size, read, write, execute);
            return;
        }

        const VAddr virtual_end = virtual_addr + size;
        auto it = --regions.upper_bound(virtual_addr);
        ASSERT_MSG(it != regions.end(), "addr {:#x} out of bounds", virtual_addr);
        for (; it != regions.end() && it->first < virtual_end; it++) {
            if (!it->second.is_mapped) {
                continue;
            }
            auto& region = it->second;
            const u64 range_addr = std::max(region.base, virtual_addr);
            const u64 range_size = std::min(region.base + region.size, virtual_end) - range_addr;
            DWORD old_flags{};
#if defined(GR2_XBOX_UWP)
            if (backing_base != nullptr && region.exec_capable && region.phys_base != -1) {
                if (!WinCompat::VirtualProtectCompat(LPVOID(range_addr), range_size,
                                                      PAGE_READONLY, &old_flags)) {
                    UNREACHABLE_MSG("Failed to quiesce executable guest view at {:#x}: {}",
                                    range_addr, Common::GetLastErrorMsg());
                }
                ProtectCodeBackingAlias(region, range_addr, range_size,
                                        new_flags == PAGE_EXECUTE || new_flags == PAGE_EXECUTE_READ);
            }
            LockDemandCommit();
            demand_commit_table.UpdateProtection(range_addr, range_size, new_flags);
            UnlockDemandCommit();
            // Walk with VirtualQuery so VirtualProtectFromApp is only called on
            // MEM_COMMIT sub-ranges; MEM_RESERVE pages receive `new_flags` when
            // demand-committed on first touch.
            u64 prot_offset = 0;
            while (prot_offset < range_size) {
                const VAddr sub_addr = range_addr + prot_offset;
                MEMORY_BASIC_INFORMATION mbi{};
                if (WinCompat::VirtualQueryCompat(process, reinterpret_cast<const void*>(sub_addr),
                                                  &mbi, sizeof(mbi)) == 0) {
                    UNREACHABLE_MSG("VirtualQuery failed during Protect at {:#x}: {}", sub_addr,
                                    Common::GetLastErrorMsg());
                }
                const VAddr mbi_end = reinterpret_cast<VAddr>(mbi.BaseAddress) + mbi.RegionSize;
                const u64 sub_size = std::min<u64>(mbi_end - sub_addr, range_size - prot_offset);
                if (sub_size == 0) {
                    break;
                }
                if (mbi.State == MEM_COMMIT) {
                    if (!WinCompat::VirtualProtectCompat(LPVOID(sub_addr), sub_size, new_flags,
                                                         &old_flags)) {
                        UNREACHABLE_MSG(
                            "Failed to change virtual memory protection for address {:#x}, size "
                            "{:#x}, error {}",
                            sub_addr, sub_size, Common::GetLastErrorMsg());
                    }
                }
                prot_offset += sub_size;
            }
#else
            if (!WinCompat::VirtualProtectCompat(LPVOID(range_addr), range_size, new_flags, &old_flags)) {
                UNREACHABLE_MSG(
                    "Failed to change virtual memory protection for address {:#x}, size "
                    "{:#x}, error {}",
                    virtual_addr, size, Common::GetLastErrorMsg());
            }
#endif
            if (range_addr == region.base && range_size == region.size) {
                region.prot = new_flags;
            }
        }
    }

    bool WriteGuestBytes(VAddr virtual_addr, const void* data, u64 size) {
        if (size == 0) {
            return true;
        }
        if (data == nullptr || virtual_addr > UINT64_MAX - size) {
            return false;
        }
        std::scoped_lock lk{mutex};
        const VAddr end = virtual_addr + size;
        auto it = regions.upper_bound(virtual_addr);
        if (it == regions.begin()) {
            return false;
        }
        --it;
        const auto* src = static_cast<const u8*>(data);
        VAddr cur = virtual_addr;
        while (cur < end) {
            if (it == regions.end() || !it->second.is_mapped || it->second.base > cur) {
                return false;
            }
            MEMORY_BASIC_INFORMATION mbi{};
            if (!WinCompat::VirtualQueryCompat(process, reinterpret_cast<LPCVOID>(cur), &mbi,
                                               sizeof(mbi))) {
                return false;
            }
            const VAddr mbi_end = reinterpret_cast<VAddr>(mbi.BaseAddress) + mbi.RegionSize;
            const VAddr chunk_end =
                std::min({end, it->second.base + it->second.size, mbi_end});
            const u64 chunk_len = chunk_end - cur;
            if (chunk_len == 0) {
                return false;
            }
#if defined(GR2_XBOX_UWP)
            if (mbi.State == MEM_RESERVE) {
                const VAddr page_begin = Common::AlignDown(cur, 4_KB);
                const VAddr page_end = Common::AlignUp(chunk_end, 4_KB);
                if (!WinCompat::VirtualAllocCompat(reinterpret_cast<PVOID>(page_begin),
                                                   page_end - page_begin, MEM_COMMIT,
                                                   PAGE_READWRITE)) {
                    return false;
                }
                std::memcpy(reinterpret_cast<void*>(cur), src, chunk_len);
                if (it->second.prot != PAGE_READWRITE) {
                    DWORD dummy{};
                    if (!WinCompat::VirtualProtectCompat(reinterpret_cast<PVOID>(page_begin),
                                                         page_end - page_begin, it->second.prot,
                                                         &dummy)) {
                        return false;
                    }
                }
                src += chunk_len;
                cur = chunk_end;
                if (cur >= it->second.base + it->second.size) {
                    ++it;
                }
                continue;
            }
#endif
            // No mapping of this process is writable and executable at once, so the
            // writable protections are the two plain ones.
            const bool writable =
                mbi.Protect == PAGE_READWRITE || mbi.Protect == PAGE_WRITECOPY;
            if (writable) {
                std::memcpy(reinterpret_cast<void*>(cur), src, chunk_len);
            } else {
                const VAddr page_begin = Common::AlignDown(cur, 4_KB);
                const VAddr page_end = Common::AlignUp(chunk_end, 4_KB);
                DWORD old_prot{};
                if (!WinCompat::VirtualProtectCompat(reinterpret_cast<PVOID>(page_begin),
                                                     page_end - page_begin, PAGE_READWRITE,
                                                     &old_prot)) {
                    return false;
                }
                std::memcpy(reinterpret_cast<void*>(cur), src, chunk_len);
                DWORD dummy{};
                if (!WinCompat::VirtualProtectCompat(reinterpret_cast<PVOID>(page_begin),
                                                     page_end - page_begin, old_prot, &dummy)) {
                    return false;
                }
                if (old_prot == PAGE_EXECUTE || old_prot == PAGE_EXECUTE_READ) {
                    Core::Wx::FlushInstructionCacheRange(reinterpret_cast<void*>(page_begin),
                                                         page_end - page_begin);
                }
            }
            src += chunk_len;
            cur = chunk_end;
            if (cur >= it->second.base + it->second.size) {
                ++it;
            }
        }
        return true;
    }

#if defined(GR2_XBOX_UWP)
    /// Where direct physical memory ends. Guest physical memory is one contiguous
    /// pool -- direct memory first, the flexible pool after it -- so a direct
    /// slice keeps its contents across an unmap only below this boundary.
    /// `MemoryManager::SetupMemoryRegions()` lowers it when it shrinks direct
    /// memory; it is only ever lowered, so a slice can never be saved past it.
    void SetDirectMemoryEnd(PAddr end) noexcept {
        if (end < direct_end.load(std::memory_order_relaxed)) {
            direct_end.store(end, std::memory_order_release);
        }
    }
    [[nodiscard]] PAddr DirectMemoryEnd() const noexcept {
        return direct_end.load(std::memory_order_acquire);
    }
#endif

    /// The address ranges a guest mapping may be placed in.
    ///
    /// One interval per host reservation, and a `separate_interval_set` so that
    /// two reservations which touch stay two intervals. `interval_set` merges
    /// them, which destroys the one fact `SearchFree` needs: a commit cannot
    /// cross from one reservation into the next, however free the address space
    /// looks on both sides of the boundary.
    ///
    /// The container type is the answer to two separate problems, so it is worth
    /// naming both. The merge above is the correctness one. The other is size:
    /// `interval_set::size()` is the set's *cardinality* -- 3,200 MiB of
    /// reservations made it ~1.0e12 -- so any caller that counted with it asked
    /// for terabytes. `iterative_size()` is the interval count, which is what a
    /// count of ranges must use, and it is what `CollectUsableSpans()` takes.
    boost::icl::separate_interval_set<VAddr> GetUsableRegions() {
        // Closed intervals: the set is a set of addresses, so a reservation of
        // [base, base + size) is [base, base + size - 1]. Building it half-open
        // would leave the last address of every reservation out of the union,
        // and one address is enough for a later insertion to bridge two
        // reservations.
        boost::icl::separate_interval_set<VAddr> reserved_regions;
        for (const auto& [base, region] : regions) {
            if (region.size == 0) {
                continue;
            }
            reserved_regions.insert(
                boost::icl::interval<VAddr>::closed(base, base + region.size - 1));
        }
        return reserved_regions;
    }

    bool IsSingleRegion(VAddr virtual_addr, u64 size) {
        std::scoped_lock lk{mutex};
        if (regions.empty() || size > UINT64_MAX - virtual_addr) {
            return false;
        }
        const auto it = std::prev(regions.upper_bound(virtual_addr));
        if (it == regions.end() || it->second.base > virtual_addr) {
            return false;
        }
        return virtual_addr + size <= it->second.base + it->second.size;
    }

    std::mutex mutex;
    HANDLE process{};
    HANDLE backing_handle{};
#if defined(GR2_XBOX_UWP)
    std::vector<void*> reserved_allocations;
    HANDLE direct_backing_file{INVALID_HANDLE_VALUE};
    boost::icl::interval_set<PAddr> saved_direct_extents;
    std::atomic<PAddr> direct_end{Core::Xbox::GuestDirectCeilingBytes};
    std::atomic<bool> preserve_direct_on_unmap{true};
    std::unique_ptr<Core::Xbox::GuestPagePager> guest_page_pager;
    std::atomic_flag demand_commit_lock = ATOMIC_FLAG_INIT;
    Core::Xbox::DemandCommitTable demand_commit_table{};
    PVOID veh_handle{nullptr};
    PFN_RemoveVectoredExceptionHandler pfn_remove_veh{nullptr};
    std::atomic<u64> demand_commit_faults{0};
    std::atomic<u64> demand_commit_bytes{0};
    std::atomic<u64> demand_commit_failures{0};
#endif
    u8* backing_base{};
    u8* virtual_base{};
    u8* system_managed_base{};
    u64 system_managed_size{};
    u8* system_reserved_base{};
    u64 system_reserved_size{};
    u8* user_base{};
    u64 user_size{};
    std::map<VAddr, MemoryRegion> regions;
};
#else

enum PosixPageProtection {
    PAGE_NOACCESS = 0,
    PAGE_READONLY = PROT_READ,
    PAGE_READWRITE = PROT_READ | PROT_WRITE,
    PAGE_EXECUTE = PROT_EXEC,
    PAGE_EXECUTE_READ = PROT_EXEC | PROT_READ
};

[[nodiscard]] constexpr PosixPageProtection ToPosixProt(Core::MemoryProt prot) {
    const bool read =
        True(prot & Core::MemoryProt::CpuRead) || True(prot & Core::MemoryProt::GpuRead);
    const bool write =
        True(prot & Core::MemoryProt::CpuWrite) || True(prot & Core::MemoryProt::GpuWrite);
    const bool execute = True(prot & Core::MemoryProt::CpuExec);

    if (write && !read) {
        // While write-only CPU mappings aren't possible, write-only GPU mappings are.
        LOG_WARNING(Core, "Converting write-only mapping to read-write");
    }

    // All cases involving execute permissions have separate permissions. An
    // execute+writable request is split into its writable phase here: strict W^X holds on
    // every host, and the caller seals the range to execute-read once it is populated.
    if (execute) {
        if (write) {
            return PAGE_READWRITE;
        } else if (read && !write) {
            return PAGE_EXECUTE_READ;
        } else {
            return PAGE_EXECUTE;
        }
    } else {
        if (write) {
            return PAGE_READWRITE;
        } else if (read && !write) {
            return PAGE_READONLY;
        } else {
            return PAGE_NOACCESS;
        }
    }
}

struct AddressSpace::Impl {
    Impl() {
        BackingSize += EmulatorSettings.GetExtraDmemInMBytes() * 1_MB +
                       EmulatorSettings.GetExtraFmemInMBytes() * 1_MB;
        // Allocate virtual address placeholder for our address space.
        system_managed_size = SystemManagedSize;
        system_reserved_size = SystemReservedSize;
        user_size = UserSize;

        constexpr int protection_flags = PROT_READ | PROT_WRITE;
        int map_flags = MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED; // compiler knows its constexpr
#if !defined(__FreeBSD__)
        map_flags |= MAP_NORESERVE;
#endif

#if defined(__APPLE__) && defined(ARCH_X86_64)
        // On ARM64 Macs, we run into limitations due to the commpage from 0xFC0000000 - 0xFFFFFFFFF
        // and the GPU carveout region from 0x1000000000 - 0x6FFFFFFFFF. Because this creates gaps
        // in the available virtual memory region, we map memory space using three distinct parts.
        system_managed_base =
            reinterpret_cast<u8*>(mmap(reinterpret_cast<void*>(SYSTEM_MANAGED_MIN),
                                       system_managed_size, protection_flags, map_flags, -1, 0));
        system_reserved_base =
            reinterpret_cast<u8*>(mmap(reinterpret_cast<void*>(SYSTEM_RESERVED_MIN),
                                       system_reserved_size, protection_flags, map_flags, -1, 0));
        user_base = reinterpret_cast<u8*>(
            mmap(reinterpret_cast<void*>(USER_MIN), user_size, protection_flags, map_flags, -1, 0));
#else
        const auto virtual_size = system_managed_size + system_reserved_size + user_size;
#if defined(ARCH_X86_64) && !defined(__FreeBSD__)
        const auto virtual_base =
            reinterpret_cast<u8*>(mmap(reinterpret_cast<void*>(SYSTEM_MANAGED_MIN), virtual_size,
                                       protection_flags, map_flags, -1, 0));
        system_managed_base = virtual_base;
        system_reserved_base = reinterpret_cast<u8*>(SYSTEM_RESERVED_MIN);
        user_base = reinterpret_cast<u8*>(USER_MIN);
#else
        // FreeBSD can't stand MAP_FIXED or it may overwrite mmap() itself!
        // Map memory wherever possible and instruction translation can handle offsetting to the
        // base.
        map_flags &= ~MAP_FIXED;
        const auto virtual_base =
            reinterpret_cast<u8*>(mmap(nullptr, virtual_size, protection_flags, map_flags, -1, 0));
        system_managed_base = virtual_base;
        system_reserved_base = virtual_base + SYSTEM_RESERVED_MIN - SYSTEM_MANAGED_MIN;
        user_base = virtual_base + USER_MIN - SYSTEM_MANAGED_MIN;
#endif
#endif
        if (system_managed_base == MAP_FAILED || system_reserved_base == MAP_FAILED ||
            user_base == MAP_FAILED) {
            LOG_CRITICAL(Kernel_Vmm, "mmap failed: {}", strerror(errno));
            throw std::bad_alloc{};
        }

        LOG_INFO(Kernel_Vmm, "System managed virtual memory region: {} - {}",
                 fmt::ptr(system_managed_base),
                 fmt::ptr(system_managed_base + system_managed_size - 1));
        LOG_INFO(Kernel_Vmm, "System reserved virtual memory region: {} - {}",
                 fmt::ptr(system_reserved_base),
                 fmt::ptr(system_reserved_base + system_reserved_size - 1));
        LOG_INFO(Kernel_Vmm, "User virtual memory region: {} - {}", fmt::ptr(user_base),
                 fmt::ptr(user_base + user_size - 1));

#ifdef __APPLE__
        const auto shm_path = fmt::format("/BackingDmem{}", getpid());
        backing_fd = shm_open(shm_path.c_str(), O_RDWR | O_CREAT | O_EXCL, 0600);
        if (backing_fd < 0) {
            LOG_CRITICAL(Kernel_Vmm, "shm_open failed: {}", strerror(errno));
            throw std::bad_alloc{};
        }
        shm_unlink(shm_path.c_str());
#else
#ifndef __FreeBSD__
        madvise(virtual_base, virtual_size, MADV_HUGEPAGE);
#endif
        // NOTE: If you add MFD_HUGETLB or whatever, remember that FBSD will break (libc bug)
        // so please, do not, add MFD_* whatever unless you ifdef it away (must be 0 for FBSD)
        // using sized pages as well causes incessant vm_reclaim calls in kernel, do not use on FBSD
        // under any circumstances.
        backing_fd = memfd_create("BackingDmem", 0);
        if (backing_fd < 0) {
            LOG_CRITICAL(Kernel_Vmm, "memfd_create failed: {}", strerror(errno));
            throw std::bad_alloc{};
        }
#endif

        // Defined to extend the file with zeros
        int ret = ftruncate(backing_fd, BackingSize);
        if (ret != 0) {
            LOG_CRITICAL(Kernel_Vmm, "ftruncate failed with {}, are you out-of-memory?",
                         strerror(errno));
            throw std::bad_alloc{};
        }

        // Map backing dmem handle.
        backing_base = static_cast<u8*>(
            mmap(nullptr, BackingSize, PROT_READ | PROT_WRITE, MAP_SHARED, backing_fd, 0));
        if (backing_base == MAP_FAILED) {
            LOG_CRITICAL(Kernel_Vmm, "mmap failed: {}", strerror(errno));
            throw std::bad_alloc{};
        }
    }

    void* Map(VAddr virtual_addr, PAddr phys_addr, u64 size, PosixPageProtection prot,
              int fd = -1) {
#ifdef __APPLE__
        if ((prot & PROT_EXEC) != 0) {
            ASSERT_MSG(fd == -1, "Requested execute permissions for file mapping");
            phys_addr = -1;
        }
#endif
        const int handle = phys_addr != -1 ? (fd == -1 ? backing_fd : fd) : -1;
        const off_t host_offset = phys_addr != -1 ? phys_addr : 0;
        const int flag = phys_addr != -1 ? MAP_SHARED : (MAP_ANONYMOUS | MAP_PRIVATE);
        void* ret = mmap(reinterpret_cast<void*>(virtual_addr), size, prot, MAP_FIXED | flag,
                         handle, host_offset);
        ASSERT_MSG(ret != MAP_FAILED, "mmap failed: {}", strerror(errno));
        return ret;
    }

    VAddr Unmap(VAddr virtual_addr, u64* size) {
        ASSERT_MSG(size != nullptr && *size > 0, "Invalid unmap size");

        int map_flags = MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED;
#if !defined(__FreeBSD__)
        map_flags |= MAP_NORESERVE;
#endif
        void* ret = mmap(reinterpret_cast<void*>(virtual_addr), *size, PROT_NONE, map_flags, -1, 0);
        ASSERT_MSG(ret != MAP_FAILED, "mmap failed: {}", strerror(errno));

        return virtual_addr;
    }

    void Protect(VAddr virtual_addr, u64 size, bool read, bool write, bool execute) {
        int flags = PROT_NONE;
        if (read) {
            flags |= PROT_READ;
        }
        if (write) {
            flags |= PROT_WRITE;
        }
#ifdef ARCH_X86_64
        // Strict W^X: a writable range is not executable. The caller seals it to
        // execute-read once it has finished writing code into it.
        if (execute && !write) {
            flags |= PROT_EXEC;
        }
#endif
        int ret = mprotect(reinterpret_cast<void*>(virtual_addr), size, flags);
        ASSERT_MSG(ret == 0, "mprotect failed: {}", strerror(errno));
    }

    int backing_fd;
    u8* backing_base{};
    u8* system_managed_base{};
    u64 system_managed_size{};
    u8* system_reserved_base{};
    u64 system_reserved_size{};
    u8* user_base{};
    u64 user_size{};
};
#endif

AddressSpace::AddressSpace() : impl{std::make_unique<Impl>()} {
    backing_base = impl->backing_base;
    system_managed_base = impl->system_managed_base;
    system_managed_size = impl->system_managed_size;
    system_reserved_base = impl->system_reserved_base;
    system_reserved_size = impl->system_reserved_size;
    user_base = impl->user_base;
    user_size = impl->user_size;
}

AddressSpace::~AddressSpace() = default;

void* AddressSpace::Map(VAddr virtual_addr, u64 size, PAddr phys_addr, bool is_exec) {
#if defined(GR2_XBOX_UWP)
    ASSERT_MSG(Core::Xbox::IsValidGuestRange(virtual_addr, size),
               "Guest address {:#x} with size {:#x} is outside the 40-bit address space",
               virtual_addr, size);
#endif
    const VAddr end_addr = virtual_addr + size - 1;
    if (phys_addr != -1 && std::bit_width(end_addr) <= Traits::ADDRESS_SPACE_BITS) {
        const u64 base_page = virtual_addr >> Traits::PAGE_BITS;
        for (u64 offset = 0; offset < size; offset += 16_KB) {
            backing_pages[base_page + (offset >> Traits::PAGE_BITS)] =
                backing_base != nullptr ? (backing_base + phys_addr + offset)
                                        : reinterpret_cast<u8*>(virtual_addr + offset);
        }
    }
    // Every mapping is committed writable and non-executable, executable ones included: the
    // loader populates them, and Core::Wx::SealExecutable() makes them execute-read
    // afterwards. No host is asked for a writable and executable page.
    (void)is_exec;
    constexpr auto prot = PAGE_READWRITE;
#ifdef _WIN32
    return impl->Map(virtual_addr, phys_addr, size, prot, -1, is_exec);
#else
    return impl->Map(virtual_addr, phys_addr, size, prot);
#endif
}

void* AddressSpace::MapFile(VAddr virtual_addr, u64 size, u64 offset, u32 prot, uintptr_t fd) {
#if defined(GR2_XBOX_UWP)
    ASSERT_MSG(Core::Xbox::IsValidGuestRange(virtual_addr, size),
               "Guest file-map address {:#x} with size {:#x} is outside the 40-bit address space",
               virtual_addr, size);
#endif
#ifdef _WIN32
    return impl->Map(virtual_addr, offset, size,
                     ToWindowsProt(std::bit_cast<Core::MemoryProt>(prot)), fd);
#else
    return impl->Map(virtual_addr, offset, size, ToPosixProt(std::bit_cast<Core::MemoryProt>(prot)),
                     fd);
#endif
}

VAddr AddressSpace::Unmap(VAddr virtual_addr, u64* size) {
#if defined(GR2_XBOX_UWP)
    ASSERT_MSG(size != nullptr && Core::Xbox::IsValidGuestRange(virtual_addr, size ? *size : 0),
               "Guest unmap address {:#x} with size {:#x} is outside the 40-bit address space",
               virtual_addr, size ? *size : 0);
#endif
    ASSERT_MSG(size != nullptr && *size != 0, "Guest unmap at {:#x} has an empty range", virtual_addr);
    const VAddr end_addr = virtual_addr + *size - 1;
    if (std::bit_width(end_addr) <= Traits::ADDRESS_SPACE_BITS) {
        const u64 base_page = virtual_addr >> Traits::PAGE_BITS;
        for (u64 offset = 0; offset < *size; offset += 16_KB) {
            backing_pages[base_page + (offset >> Traits::PAGE_BITS)] = nullptr;
        }
    }
    return impl->Unmap(virtual_addr, size);
}

static std::atomic<ProtectObserver> g_protect_observer{nullptr};
static std::atomic<void*> g_protect_observer_user{nullptr};
static thread_local bool g_tracker_origin_protect = false;

void SetProtectObserver(ProtectObserver observer, void* user) {
    g_protect_observer_user.store(user, std::memory_order_release);
    g_protect_observer.store(observer, std::memory_order_release);
}

void NotifyProtectObserver(VAddr virtual_addr, u64 size, bool write_granted) {
    if (const auto observer = g_protect_observer.load(std::memory_order_acquire)) {
        observer(g_protect_observer_user.load(std::memory_order_acquire), virtual_addr, size,
                 write_granted, g_tracker_origin_protect);
    }
}

TrackerProtectScope::TrackerProtectScope() {
    g_tracker_origin_protect = true;
}

TrackerProtectScope::~TrackerProtectScope() {
    g_tracker_origin_protect = false;
}

void AddressSpace::Protect(VAddr virtual_addr, u64 size, MemoryPermission perms) {
#if defined(GR2_XBOX_UWP)
    ASSERT_MSG(Core::Xbox::IsValidGuestRange(virtual_addr, size),
               "Guest protection address {:#x} with size {:#x} is outside the 40-bit address space",
               virtual_addr, size);
#endif
    const bool read = True(perms & MemoryPermission::Read);
    const bool write = True(perms & MemoryPermission::Write);
    const bool execute = True(perms & MemoryPermission::Execute);
    NotifyProtectObserver(virtual_addr, size, write);

    if (execute && write) {
        // Strict W^X: the guest asked for a writable code page. Grant the write
        // without execute while it patches, and hand back execute-read when it
        // drops the write. A writable and executable page is never requested, so
        // the AppContainer policy never has a reason to refuse the call.
        impl->Protect(virtual_addr, size, read, true, false);
        Core::Wx::FlushInstructionCacheRange(reinterpret_cast<void*>(virtual_addr), size);
        return;
    }

    impl->Protect(virtual_addr, size, read, write, execute);

    if (execute) {
        // A code range just became executable: make sure the host instruction
        // cache sees the bytes the loader or the patcher wrote.
        Core::Wx::FlushInstructionCacheRange(reinterpret_cast<void*>(virtual_addr), size);
    }
}

#if defined(GR2_XBOX_UWP)
Core::Xbox::GuestPagePager& AddressSpace::GuestPager() noexcept {
    return *impl->guest_page_pager;
}
#endif

void AddressSpace::SetPreserveDirectOnUnmap(bool enable) noexcept {
#if defined(GR2_XBOX_UWP)
    impl->preserve_direct_on_unmap.store(enable, std::memory_order_release);
#else
    (void)enable;
#endif
}

void AddressSpace::SetDirectMemoryEnd(PAddr end) noexcept {
#if defined(GR2_XBOX_UWP)
    impl->SetDirectMemoryEnd(end);
#else
    (void)end;
#endif
}

void AddressSpace::DiscardDirectBacking(PAddr phys_addr, u64 size) {
#if defined(GR2_XBOX_UWP)
    impl->DiscardDirectBacking(phys_addr, size);
#else
    (void)phys_addr;
    (void)size;
#endif
}

bool AddressSpace::WriteGuestBytes(VAddr virtual_addr, const void* data, u64 size) {
#ifdef _WIN32
    return impl->WriteGuestBytes(virtual_addr, data, size);
#else
    if (size == 0) {
        return true;
    }
    if (data == nullptr) {
        return false;
    }
    std::memcpy(reinterpret_cast<void*>(virtual_addr), data, size);
    return true;
#endif
}

bool AddressSpace::IsGuestCodeMapping(VAddr virtual_addr, u64 size) {
#if defined(_WIN32) && defined(GR2_XBOX_UWP)
    return Core::Xbox::IsValidGuestRange(virtual_addr, size) &&
           impl->IsGuestCodeMapping(virtual_addr, size);
#else
    (void)virtual_addr;
    (void)size;
    return false;
#endif
}

bool AddressSpace::IsSingleRegion(VAddr virtual_addr, u64 size) {
#ifdef _WIN32
    return impl->IsSingleRegion(virtual_addr, size);
#else
    // The POSIX backend has no per-reservation split bookkeeping; its usable
    // ranges are three fixed spans that no guest mapping straddles.
    (void)virtual_addr;
    (void)size;
    return true;
#endif
}

boost::icl::separate_interval_set<VAddr> AddressSpace::GetUsableRegions() {
#ifdef _WIN32
    // On Windows, we need to obtain the accessible intervals from the implementation's regions.
    return impl->GetUsableRegions();
#else
    // On Linux and Mac, the memory space is fully represented by the three major regions
    boost::icl::separate_interval_set<VAddr> reserved_regions;
    const VAddr system_managed_addr = reinterpret_cast<VAddr>(system_managed_base);
    const VAddr system_reserved_addr = reinterpret_cast<VAddr>(system_reserved_base);
    const VAddr user_addr = reinterpret_cast<VAddr>(user_base);

    reserved_regions.insert(boost::icl::interval<VAddr>::closed(
        system_managed_addr, system_managed_addr + system_managed_size - 1));
    reserved_regions.insert(boost::icl::interval<VAddr>::closed(
        system_reserved_addr, system_reserved_addr + system_reserved_size - 1));
    reserved_regions.insert(boost::icl::interval<VAddr>::closed(
        user_addr, user_addr + user_size - 1));
    return reserved_regions;
#endif
}

} // namespace Core
