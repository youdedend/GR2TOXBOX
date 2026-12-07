// SPDX-FileCopyrightText: Copyright 2025 shadPS4 Emulator Project
// SPDX-FileCopyrightText: Copyright 2026 GR2port
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <iterator>
#include <map>
#include <mutex>
#include <string>
#include <string_view>
#include <utility>
#include "common/enum.h"
#include "common/logging/log.h"
#include "common/shared_first_mutex.h"
#include "common/singleton.h"
#include "common/types.h"
#include "core/address_space.h"
#include "core/libraries/kernel/memory.h"
#include "core/uwp_memory.h"

namespace Libraries::Kernel {
struct OrbisQueryInfo;
}

namespace Core::Devtools::Widget {
class MemoryMapViewer;
}

namespace Core {

constexpr u64 DEFAULT_MAPPING_BASE = 0x200000000;
constexpr u64 GUEST_PAGE_BITS = 14;
constexpr u64 GUEST_PAGE_SIZE = 1ULL << GUEST_PAGE_BITS;

enum class MemoryProt : u32 {
    NoAccess = 0,
    CpuRead = 1,
    CpuWrite = 2,
    CpuReadWrite = 3,
    CpuExec = 4,
    GpuRead = 16,
    GpuWrite = 32,
    GpuReadWrite = 48,
};
DECLARE_ENUM_FLAG_OPERATORS(MemoryProt)

enum class MemoryMapFlags : u32 {
    NoFlags = 0,
    Shared = 1,
    Private = 2,
    Fixed = 0x10,
    NoOverwrite = 0x80,
    Void = 0x100,
    Stack = 0x400,
    NoSync = 0x800,
    Anon = 0x1000,
    System = 0x2000,
    NoCore = 0x20000,
    NoCoalesce = 0x400000,
};
DECLARE_ENUM_FLAG_OPERATORS(MemoryMapFlags)

enum class PhysicalMemoryType : u32 {
    Free = 0,
    Allocated = 1,
    Mapped = 2,
    Pooled = 3,
    Committed = 4,
    Flexible = 5,
};

struct PhysicalMemoryArea {
    PAddr base = 0;
    u64 size = 0;
    s32 memory_type = 0;
    PhysicalMemoryType dma_type = PhysicalMemoryType::Free;

    PAddr GetEnd() const {
        return base + size;
    }

    bool CanMergeWith(const PhysicalMemoryArea& next) const {
        if (base + size != next.base) {
            return false;
        }
        if (memory_type != next.memory_type) {
            return false;
        }
        if (dma_type != next.dma_type) {
            return false;
        }
        return true;
    }
};

enum class VMAType : u32 {
    Free = 0,
    Reserved = 1,
    Direct = 2,
    Flexible = 3,
    Pooled = 4,
    PoolReserved = 5,
    Stack = 6,
    Code = 7,
    File = 8,
    System = 9,
};

struct VirtualMemoryArea {
    VAddr base = 0;
    u64 size = 0;
    std::map<uintptr_t, PhysicalMemoryArea> phys_areas;
    VMAType type = VMAType::Free;
    MemoryProt prot = MemoryProt::NoAccess;
    std::string name = "";
    s32 fd = 0;
    bool disallow_merge = false;

    bool Contains(VAddr addr, u64 size) const {
        return addr >= base && (addr + size) <= (base + this->size);
    }

    bool Overlaps(VAddr addr, u64 size) const {
        return addr < (base + this->size) && (addr + size) > base;
    }

    bool IsFree() const noexcept {
        return type == VMAType::Free;
    }

    bool IsMapped() const noexcept {
        return type != VMAType::Free && type != VMAType::Reserved && type != VMAType::PoolReserved;
    }

    bool CanMergeWith(VirtualMemoryArea& next) {
        if (disallow_merge || next.disallow_merge) {
            return false;
        }
        if (base + size != next.base) {
            return false;
        }
        if (type == VMAType::Direct && next.type == VMAType::Direct) {
            auto& last_phys = std::prev(phys_areas.end())->second;
            auto& first_next_phys = next.phys_areas.begin()->second;
            if (last_phys.base + last_phys.size != first_next_phys.base ||
                last_phys.memory_type != first_next_phys.memory_type) {
                return false;
            }
        }
        if (prot != next.prot || type != next.type) {
            return false;
        }
        if (name.compare(next.name) != 0) {
            return false;
        }

        return true;
    }

    void ForEachPhysArea(u64 offset, u64 size, auto&& func) {
        if (size == 0) {
            return;
        }
        const u64 end = offset + size;
        auto it = std::prev(phys_areas.upper_bound(offset));
        for (; it != phys_areas.end() && it->first < end; ++it) {
            const auto& pma = it->second;
            const u64 clip_start = std::max<u64>(it->first, offset);
            const u64 clip_end = std::min<u64>(it->first + pma.size, end);
            func(pma.base + (clip_start - it->first), clip_end - clip_start);
        }
    }
};

class MemoryManager {
    using PhysMap = std::map<PAddr, PhysicalMemoryArea>;
    using PhysHandle = PhysMap::iterator;

    using VMAMap = std::map<VAddr, VirtualMemoryArea>;
    using VMAHandle = VMAMap::iterator;

public:
    explicit MemoryManager();
    ~MemoryManager();

    AddressSpace& GetAddressSpace() {
        return impl;
    }

    u64 GetTotalDirectSize() const {
        return total_direct_size;
    }

    u64 GetTotalFlexibleSize() const {
        return total_flexible_size;
    }

    u64 GetAvailableFlexibleSize() const {
        return total_flexible_size - flexible_usage;
    }

    VAddr SystemReservedVirtualBase() noexcept {
        return impl.SystemReservedVirtualBase();
    }

    bool IsValidGpuMapping(VAddr virtual_addr, u64 size) {
        // The PS4's GPU can only handle 40 bit addresses.
        const VAddr max_gpu_address{0x10000000000};
        return virtual_addr + size < max_gpu_address;
    }

    bool IsValidMapping(const VAddr virtual_addr, const u64 size = 0) {
        // vma_span_{begin,end} mirror vma_map's extent; RefreshVmaBounds updates them at every
        // site that changes the map, so this per-copy boundary test needs no tree walk.
        if (virtual_addr < vma_span_begin || virtual_addr >= vma_span_end) {
            return false;
        }

        // If size is zero and boundary checks succeed, then skip more robust checking
        if (size == 0) {
            return true;
        }

        // Now make sure the full address range is contained in vma_map.
        auto vma_handle = FindVMA(virtual_addr);
        auto addr_to_check = virtual_addr;
        u64 size_to_validate = size;
        while (vma_handle != vma_map.end() && size_to_validate > 0) {
            const auto offset_in_vma = addr_to_check - vma_handle->second.base;
            const auto size_in_vma =
                std::min<u64>(vma_handle->second.size - offset_in_vma, size_to_validate);
            size_to_validate -= size_in_vma;
            addr_to_check += size_in_vma;
            vma_handle++;

            // Make sure there isn't any gap here
            if (size_to_validate > 0 && vma_handle != vma_map.end() &&
                addr_to_check != vma_handle->second.base) {
                return false;
            }
        }

        // If we reach this point and size to validate is not positive, then this mapping is valid.
        return size_to_validate <= 0;
    }

    /// Small ranges (the per-binding common case) skip the map lookup and
    /// its shared-lock pair entirely; the clamp only matters past 1 GiB.
    u64 ClampRangeSize(VAddr virtual_addr, u64 size) {
        if (size < 1_GB) [[likely]] {
            return size;
        }
        return ClampRangeSizeSlow(virtual_addr, size);
    }
    u64 ClampRangeSizeSlow(VAddr virtual_addr, u64 size);

    void SetPrtArea(u32 id, VAddr address, u64 size);

    /// Holds the memory map's shared lock open for a batch of guest copies: while
    /// tls_in_guest_copy_scope is set, ResolveBackingSpans and TryWriteBacking skip their own
    /// acquisition. The mutex is recursive-shared, so nesting is safe and only the
    /// outermost scope takes ownership.
    class GuestCopyScope {
    public:
        explicit GuestCopyScope(MemoryManager* mm) : mm_{mm}, owner_{!tls_in_guest_copy_scope} {
            if (owner_) {
                mm_->mutex.lock_shared();
                tls_in_guest_copy_scope = true;
            }
        }
        ~GuestCopyScope() {
            if (owner_) {
                tls_in_guest_copy_scope = false;
                mm_->mutex.unlock_shared();
            }
        }
        GuestCopyScope(const GuestCopyScope&) = delete;
        GuestCopyScope& operator=(const GuestCopyScope&) = delete;

    private:
        MemoryManager* mm_;
        bool owner_;
    };

    static inline thread_local bool tls_in_guest_copy_scope = false;

    void CopySparseMemory(VAddr source, u8* dest, u64 size);

    /// A contiguous run of the never-protected physical backing view.
    struct BackingSpan {
        u8* ptr;
        u64 size;
    };
    /// Resolves [virtual_addr, virtual_addr + size) to backing spans for the
    /// stream copy lane. Returns the span count, or 0 when any part of the
    /// range lacks physical backing (the caller copies inline instead).
    u32 ResolveBackingSpans(VAddr virtual_addr, u64 size, BackingSpan* out, u32 max_spans,
                            bool open_push_window);

    /// Called (if registered) before an unmap edits the address space, so the
    /// stream copy lane can drain jobs whose backing pointers would dangle.
    static void RegisterUnmapDrain(void (*drain)());

    /// Ends the push window ResolveBackingSpans opened: spans resolved under
    /// the shared lock stay unmap-safe until the caller queued its jobs, and
    /// the unmap drain waits the window out before snapshotting the queue.
    static void EndBackingPush();

    bool TryWriteBacking(void* address, const void* data, u64 size);
    struct BackingWriteStats {
        u64 calls;
        u64 hits;
        u64 hit_bytes;
        u64 miss_bytes;
        u64 multi;
    };
    /// Returns and resets the calling thread's backing write memo counters.
    static BackingWriteStats DrainBackingWriteStats();

    void SetupMemoryRegions(u64 flexible_size, bool use_extended_mem1, bool use_extended_mem2);

    /// What the game and the launcher's presets ask for, as
    /// `SetupMemoryRegions()` reads it from the emulator.
    struct MemoryRegionsRequest {
        bool is_neo{};
        bool is_devkit{};
        s32 extra_dmem_mb{};
        s32 extra_fmem_mb{};
        /// The flexible pool as the game's proc_param states it.
        u64 flexible_size{};
        bool use_extended_mem1{};
        bool use_extended_mem2{};
    };

    /// Why sizing the direct and flexible memory regions failed.
    enum class MemoryRegionsResult {
        Ok,
        /// Flexible memory already in use does not fit the new flexible size.
        FlexibleInUse,
        /// The new direct size is larger than the map the manager was built with.
        DirectWouldGrow,
        /// Direct memory at or above the new boundary is still allocated.
        DirectTailInUse,
        /// The flexible pool does not start where direct memory ends.
        FlexiblePoolMisplaced,
    };

    /// Computes the direct and flexible memory totals for `request`, applying the
    /// console clamp. Both sizes are committed bytes, without the flexible base.
    /// False when the result is not a valid budget.
    ///
    /// This is the first half of `SetupMemoryRegions()`, and it is a pure function
    /// of the request so that the console's arithmetic can be exercised on a host.
    static bool ComputeMemoryRegions(const MemoryRegionsRequest& request, u64& direct_size,
                                     u64& flexible_size);

    /// Installs the totals `ComputeMemoryRegions()` produced into the physical maps.
    ///
    /// `dmem_map` covers `[0, old_direct_size)` and the flexible pool starts where
    /// direct memory ends. `new_direct_size` is never larger than `old_direct_size`:
    /// when it is equal the maps are already right and nothing is touched, and when
    /// it is smaller direct memory is released from the top down -- everything at or
    /// above the new boundary has to be free -- and, when `flexible_follows_direct`
    /// is set, what was released joins the flexible pool so that the pool still
    /// starts at the end of direct memory and its capacity equals
    /// `new_flexible_size`. On a failure both maps are left exactly as they were.
    ///
    /// This is the second half of `SetupMemoryRegions()`.
    static MemoryRegionsResult InstallMemoryRegions(PhysMap& dmem_map, PhysMap& fmem_map,
                                                    u64 old_direct_size, u64 new_direct_size,
                                                    u64 new_flexible_size, u64 flexible_usage,
                                                    bool flexible_follows_direct);

    PAddr PoolExpand(PAddr search_start, PAddr search_end, u64 size, u64 alignment);

    PAddr Allocate(PAddr search_start, PAddr search_end, u64 size, u64 alignment, s32 memory_type);

    s32 Free(PAddr phys_addr, u64 size, bool is_checked);

    s32 PoolCommit(VAddr virtual_addr, u64 size, MemoryProt prot, s32 mtype);

    s32 MapMemory(void** out_addr, VAddr virtual_addr, u64 size, MemoryProt prot,
                  MemoryMapFlags flags, VMAType type, std::string_view name = "anon",
                  bool validate_dmem = false, PAddr phys_addr = -1, u64 alignment = 0);

    s32 MapFile(void** out_addr, VAddr virtual_addr, u64 size, MemoryProt prot,
                MemoryMapFlags flags, s32 fd, s64 phys_addr);

    s32 PoolDecommit(VAddr virtual_addr, u64 size);

    s32 UnmapMemory(VAddr virtual_addr, u64 size);

    s32 QueryProtection(VAddr addr, void** start, void** end, u32* prot);

    s32 Protect(VAddr addr, u64 size, MemoryProt prot);

    s64 ProtectBytes(VAddr addr, VirtualMemoryArea& vma_base, u64 size, MemoryProt prot);

    s32 VirtualQuery(VAddr addr, s32 flags, ::Libraries::Kernel::OrbisVirtualQueryInfo* info);

    s32 DirectMemoryQuery(PAddr addr, bool find_next,
                          ::Libraries::Kernel::OrbisQueryInfo* out_info);

    s32 DirectQueryAvailable(PAddr search_start, PAddr search_end, u64 alignment,
                             PAddr* phys_addr_out, u64* size_out);

    s32 GetDirectMemoryType(PAddr addr, s32* directMemoryTypeOut, void** directMemoryStartOut,
                            void** directMemoryEndOut);

    s32 IsStack(VAddr addr, void** start, void** end);

    s32 SetDirectMemoryType(VAddr addr, u64 size, s32 memory_type);

    void NameVirtualRange(VAddr virtual_addr, u64 size, std::string_view name);

    s32 GetMemoryPoolStats(::Libraries::Kernel::OrbisKernelMemoryPoolBlockStats* stats);

private:
    VMAHandle FindVMA(VAddr target) {
        return std::prev(vma_map.upper_bound(target));
    }

    PhysHandle FindDmemArea(PAddr target) {
        return std::prev(dmem_map.upper_bound(target));
    }

    PhysHandle FindFmemArea(PAddr target) {
        return std::prev(fmem_map.upper_bound(target));
    }

    static bool HasPhysicalBacking(const VirtualMemoryArea& vma) noexcept {
        return vma.type == VMAType::Direct || vma.type == VMAType::Flexible ||
               vma.type == VMAType::Pooled;
    }

    VMAHandle CreateArea(VAddr virtual_addr, u64 size, MemoryProt prot, MemoryMapFlags flags,
                         VMAType type, std::string_view name, u64 alignment);

    VAddr SearchFree(VAddr virtual_addr, u64 size, u32 alignment);

    /// True when [virtual_addr, virtual_addr + size) lies inside one reserved
    /// range, and can therefore be committed as a single mapping.
    [[nodiscard]] bool FitsOneReservedRegion(VAddr virtual_addr, u64 size);

    /// Recompute the cached address span covered by vma_map. Called from every
    /// site that can change the map's structure.
    void RefreshVmaBounds();

    VMAHandle MergeAdjacent(VMAMap& map, VMAHandle iter);

    PhysHandle MergeAdjacent(PhysMap& map, PhysHandle iter);

    VMAHandle CarveVMA(VAddr virtual_addr, u64 size);

    PhysHandle CarvePhysArea(PhysMap& map, PAddr addr, u64 size);

    VMAHandle Split(VMAHandle vma_handle, u64 offset_in_vma);

    PhysHandle Split(PhysMap& map, PhysHandle dmem_handle, u64 offset_in_area);

    u64 UnmapBytesFromEntry(VAddr virtual_addr, VirtualMemoryArea vma_base, u64 size);

    s32 UnmapMemoryImpl(VAddr virtual_addr, u64 size);

private:
    AddressSpace impl;
    PhysMap dmem_map;
    PhysMap fmem_map;
    VMAMap vma_map;
    VAddr vma_span_begin{};
    VAddr vma_span_end{};
    /// Incremented on every structural change to vma_map. Readers holding the
    /// shared lock may cache lookups against it; see TryWriteBacking.
    u64 vma_generation{1};
    bool backing_write_memo_{};
    Common::SharedFirstMutex mutex{};
    std::mutex unmap_mutex{};
    u64 total_direct_size{};
    u64 total_flexible_size{};
    u64 flexible_usage{};
    u64 pool_budget{};
    s32 sdk_version{};

    struct PrtArea {
        VAddr start;
        VAddr end;
        bool mapped;

        bool Overlaps(VAddr test_address, u64 test_size) const {
            const VAddr overlap_end = test_address + test_size;
            return start < overlap_end && test_address < end;
        }
    };
    std::array<PrtArea, 3> prt_areas{};

    friend class ::Core::Devtools::Widget::MemoryMapViewer;
};

inline bool MemoryManager::ComputeMemoryRegions(const MemoryRegionsRequest& request,
                                                u64& direct_size, u64& flexible_size) {
    // Calculate actual direct and flexible memory sizes
    auto total_size = request.is_neo ? ORBIS_KERNEL_TOTAL_MEM_PRO : ORBIS_KERNEL_TOTAL_MEM;
    if (request.is_devkit) {
        total_size = request.is_neo ? ORBIS_KERNEL_TOTAL_MEM_DEV_PRO : ORBIS_KERNEL_TOTAL_MEM_DEV;
    }
    u64 flexible = request.flexible_size;
    if (request.extra_dmem_mb != 0) {
        LOG_WARNING(Kernel_Vmm,
                    "extraDmemInMbytes is {} MB! Old Direct Size: {:#x} -> New Direct Size: {:#x}",
                    request.extra_dmem_mb, total_size, total_size + request.extra_dmem_mb * 1_MB);
        total_size += request.extra_dmem_mb * 1_MB;
    }
    if (request.extra_fmem_mb != 0) {
        LOG_WARNING(Kernel_Vmm, "extraFmemInMbytes is {} MB! Old Size: {:#x} -> New Size: {:#x}",
                    request.extra_fmem_mb, ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE,
                    ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + request.extra_fmem_mb * 1_MB);
        total_size += request.extra_fmem_mb * 1_MB;
        flexible += request.extra_fmem_mb * 1_MB;
    }
    if (!request.use_extended_mem1 && request.is_neo) {
        total_size -= 256_MB;
    }
    if (!request.use_extended_mem2 && !request.is_neo) {
        total_size -= 128_MB;
    }

    // Xbox Series X|S: the UWP memory pool is 5,120 MiB in Game mode, shared by
    // the CPU and the GPU, and the D3D12 backend reserves 1,200 MiB of it. The
    // PS4 Pro devkit totals above (8+ GiB) would fail the very first commit
    // with ERROR_COMMITMENT_LIMIT. Clamp before the maps are sized so that the
    // physical maps, the backing file and the direct-memory view all agree.
    Core::Xbox::ClampGuestMemoryRegions(total_size, flexible, ORBIS_KERNEL_FLEXIBLE_MEMORY_BASE);
    if (total_size < flexible || flexible < ORBIS_KERNEL_FLEXIBLE_MEMORY_BASE) {
        return false;
    }
    direct_size = total_size - flexible;
    flexible_size = flexible - ORBIS_KERNEL_FLEXIBLE_MEMORY_BASE;
    return true;
}

inline MemoryManager::MemoryRegionsResult MemoryManager::InstallMemoryRegions(
    PhysMap& dmem_map, PhysMap& fmem_map, u64 old_direct_size, u64 new_direct_size,
    u64 new_flexible_size, u64 flexible_usage, bool flexible_follows_direct) {
    if (new_direct_size > old_direct_size) {
        return MemoryRegionsResult::DirectWouldGrow;
    }
    if (new_flexible_size < flexible_usage) {
        return MemoryRegionsResult::FlexibleInUse;
    }
    if (flexible_follows_direct &&
        (fmem_map.empty() || fmem_map.begin()->second.base < old_direct_size)) {
        // The flexible pool has to start where direct memory ends (or later,
        // once the modules the linker loaded have taken its first pages).
        return MemoryRegionsResult::FlexiblePoolMisplaced;
    }
    if (new_direct_size == old_direct_size) {
        // The map already ends where direct memory ends: nothing to release.
        return MemoryRegionsResult::Ok;
    }

    // Work on copies: a map that cannot be resized is left exactly as it was.
    PhysMap dmem = dmem_map;
    PhysMap fmem = fmem_map;

    // Release direct memory from the top down. An area that straddles the new
    // boundary is cut there; one that lies entirely above it is dropped.
    auto it = dmem.end();
    while (it != dmem.begin()) {
        --it;
        PhysicalMemoryArea& area = it->second;
        if (area.GetEnd() <= new_direct_size) {
            break;
        }
        if (area.dma_type != PhysicalMemoryType::Free) {
            return MemoryRegionsResult::DirectTailInUse;
        }
        if (area.base >= new_direct_size) {
            it = dmem.erase(it);
            continue;
        }
        area.size = new_direct_size - area.base;
        break;
    }

    if (flexible_follows_direct) {
        // The flexible pool gains what direct memory released, so that it still
        // starts where direct memory ends and its capacity equals the new
        // flexible size.
        const auto [released, inserted] = fmem.emplace(
            new_direct_size,
            PhysicalMemoryArea{new_direct_size, old_direct_size - new_direct_size});
        if (!inserted) {
            return MemoryRegionsResult::FlexiblePoolMisplaced;
        }
        const auto next = std::next(released);
        if (next != fmem.end() && released->second.CanMergeWith(next->second)) {
            released->second.size += next->second.size;
            fmem.erase(next);
        }
    }

    dmem_map = std::move(dmem);
    fmem_map = std::move(fmem);
    return MemoryRegionsResult::Ok;
}

using Memory = Common::Singleton<MemoryManager>;

/// Observes direct writes to guest memory through its physical backing, which
/// bypass page protection and therefore every write watcher.
using BackingWriteObserver = void (*)(void* user, VAddr virtual_addr, u64 size);
void SetBackingWriteObserver(BackingWriteObserver observer, void* user);

} // namespace Core
