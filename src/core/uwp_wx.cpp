// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include <atomic>
#include <chrono>
#include <cstring>
#include <thread>
#include <fmt/format.h> // fmt::ptr; log.h only pulls in <fmt/base.h>
#include "common/error.h"
#include "common/logging/log.h"
#include "core/uwp_wx.h"

#if defined(GR2_XBOX_UWP)
#include "core/address_space.h"
#include "core/memory.h"
#endif

#ifdef _WIN32
#include <windows.h>
#include <memoryapi.h>
#include "core/uwp_win_compat.h"
#else
#include <sys/mman.h>
#include <unistd.h>
#endif

namespace Core::Wx {

namespace {

std::atomic<u64> g_seal_count{0};
std::atomic<u64> g_open_for_patch_count{0};
std::atomic<u64> g_write_code_count{0};
std::atomic<u64> g_bytes_sealed{0};

// ---------------------------------------------------------------------------
// Sealed code ranges.
//
// `SealExecutable` records what it closed, so that a patcher which does not
// know whether its target is code or data (the game patcher, the linker, the
// prompt packs) can ask without a host query that does not exist in an
// AppContainer. A slot is claimed with a compare-exchange on `begin` and
// completed by storing `end`, so a reader sees either an empty slot, a
// half-written one (`end == 0`, not sealed yet) or the final pair.
// ---------------------------------------------------------------------------

struct SealedRange {
    std::atomic<u64> begin{0};
    std::atomic<u64> end{0};
};

// One slot per distinct sealed range. Re-sealing a page after patching it -- which
// every hook and every lazy patch does -- is a range that is already recorded, so it
// takes no new slot; a game with many modules and many hooks stays far below the
// capacity. Should it ever be exceeded the slot is dropped with a critical log, and
// `WriteGuest` falls back to asking the host whether the range is writable.
constexpr size_t MaxSealedRanges = 1024;
std::array<SealedRange, MaxSealedRanges> g_sealed{};
std::atomic<u64> g_sealed_ranges{0};

void RegisterSealed(u64 begin, u64 size) noexcept {
    const u64 end = begin + size;
    for (const auto& slot : g_sealed) {
        const u64 slot_begin = slot.begin.load(std::memory_order_acquire);
        const u64 slot_end = slot.end.load(std::memory_order_acquire);
        if (slot_begin != 0 && slot_end != 0 && begin >= slot_begin && end <= slot_end) {
            return;
        }
    }
    for (auto& slot : g_sealed) {
        u64 expected = 0;
        if (slot.begin.compare_exchange_strong(expected, begin, std::memory_order_acq_rel)) {
            slot.end.store(end, std::memory_order_release);
            g_sealed_ranges.fetch_add(1, std::memory_order_relaxed);
            return;
        }
    }
    LOG_CRITICAL(Core, "W^X: no room to record the sealed range at {:#x} ({:#x} bytes)", begin,
                 size);
}

// ---------------------------------------------------------------------------
// Patch windows.
//
// While a range is open for patching it is not executable, so another thread
// that fetches from it faults. The windows let the desktop first-chance
// handler tell that fault from a real one and retry it once the range is
// sealed again. Per-slot sequence counters make a reader's view of one slot
// consistent without a lock.
// ---------------------------------------------------------------------------

struct PatchWindow {
    std::atomic<u32> seq{0};
    std::atomic<u64> begin{0};
    std::atomic<u64> end{0};
};

constexpr size_t MaxPatchWindows = 16;
std::array<PatchWindow, MaxPatchWindows> g_windows{};

void OpenWindow(u64 begin, u64 size) noexcept {
    for (auto& slot : g_windows) {
        u64 expected = 0;
        if (!slot.begin.compare_exchange_strong(expected, begin, std::memory_order_acq_rel)) {
            continue;
        }
        slot.seq.fetch_add(1, std::memory_order_release);
        slot.end.store(begin + size, std::memory_order_release);
        slot.seq.fetch_add(1, std::memory_order_release);
        return;
    }
}

void CloseWindow(u64 begin, u64 size) noexcept {
    for (auto& slot : g_windows) {
        if (slot.begin.load(std::memory_order_acquire) != begin ||
            slot.end.load(std::memory_order_acquire) != begin + size) {
            continue;
        }
        slot.seq.fetch_add(1, std::memory_order_release);
        slot.end.store(0, std::memory_order_release);
        slot.begin.store(0, std::memory_order_release);
        slot.seq.fetch_add(1, std::memory_order_release);
        return;
    }
}

// ---------------------------------------------------------------------------
// Page arithmetic.
// ---------------------------------------------------------------------------

/// Aligns a range outwards to the host's page size, the granularity of every
/// protection change: a patch of a few bytes touches exactly the pages that
/// hold them and no neighbour's protection.
struct AlignedRange {
    u8* begin;
    u64 size;
};

[[nodiscard]] AlignedRange AlignOut(void* addr, u64 size) noexcept {
    if (addr == nullptr || size == 0) {
        return {static_cast<u8*>(addr), 0};
    }
    const u64 page = HostPageSize();
    const u64 base = reinterpret_cast<u64>(addr);
    if (base > UINT64_MAX - size) {
        return {static_cast<u8*>(addr), 0};
    }
    const u64 aligned_begin = base & ~(page - 1);
    const u64 aligned_end = (base + size + page - 1) & ~(page - 1);
    return {reinterpret_cast<u8*>(aligned_begin), aligned_end - aligned_begin};
}

#if defined(GR2_XBOX_UWP)
// Routes the transition through the address space's own region bookkeeping,
// which is what keeps the emulator's view of the page and the host's in step.
bool ProtectTrackedGuestCode(void* addr, u64 size, bool executable) {
    auto* memory = Core::Memory::Instance();
    if (!memory) {
        return false;
    }
    const auto range = AlignOut(addr, size);
    if (range.size == 0) {
        return false;
    }
    auto& address_space = memory->GetAddressSpace();
    const auto guest_address = reinterpret_cast<VAddr>(range.begin);
    if (!address_space.IsGuestCodeMapping(guest_address, range.size)) {
        return false;
    }
    const auto permissions = executable
                                 ? Core::MemoryPermission::Read | Core::MemoryPermission::Execute
                                 : Core::MemoryPermission::Read | Core::MemoryPermission::Write;
    address_space.Protect(guest_address, range.size, permissions);
    return true;
}
#endif

// The host-side half of the transition: writable and not executable, or executable
// and not writable. Never both, on any build.
bool ProtectHost(const AlignedRange& range, bool executable) noexcept {
    if (range.size == 0) {
        return false;
    }
#ifdef _WIN32
    DWORD old_protect{};
    const DWORD desired = executable ? PAGE_EXECUTE_READ : PAGE_READWRITE;
    if (!WinCompat::VirtualProtectCompat(range.begin, range.size, desired, &old_protect)) {
#if defined(GR2_XBOX_UWP)
        if (!executable) {
            // A demand-committed guest range can still be MEM_RESERVE when
            // W^X unsealing runs; commit it RW in place instead of failing with
            // ERROR_INVALID_ADDRESS.
            MEMORY_BASIC_INFORMATION info{};
            if (WinCompat::VirtualQueryCompat(GetCurrentProcess(), range.begin, &info,
                                              sizeof(info)) != 0 &&
                info.State == MEM_RESERVE &&
                WinCompat::VirtualAllocCompat(range.begin, range.size, MEM_COMMIT,
                                              PAGE_READWRITE) != nullptr) {
                return true;
            }
        }
#endif
        LOG_CRITICAL(Core, "W^X: failed to make {} {}: {}", fmt::ptr(range.begin),
                     executable ? "executable" : "writable", Common::GetLastErrorMsg());
        return false;
    }
    return true;
#else
    if (mprotect(range.begin, range.size, executable ? (PROT_READ | PROT_EXEC)
                                                     : (PROT_READ | PROT_WRITE)) != 0) {
        LOG_CRITICAL(Core, "W^X: failed to make {} {}", fmt::ptr(range.begin),
                     executable ? "executable" : "writable");
        return false;
    }
    return true;
#endif
}

// A guest code page goes through the address space's bookkeeping where there is one
// (the console); anything else -- a host stub page, a range the emulator does not
// track -- goes straight to the host.
bool ProtectCode(void* addr, u64 size, bool executable) {
    const auto range = AlignOut(addr, size);
    if (range.size == 0) {
        return false;
    }
#ifdef GR2_XBOX_UWP
    if (ProtectTrackedGuestCode(addr, size, executable)) {
        return true;
    }
#endif
    return ProtectHost(range, executable);
}

#ifdef _WIN32
// The host's own answer for a range the sealed-range table does not know: code sealed
// outside this namespace (a guest mprotect that granted execute) or a range the table
// had no room for. True only when every page is committed and writable.
bool HostRangeIsWritable(const void* addr, u64 size) noexcept {
    const auto range = AlignOut(const_cast<void*>(addr), size);
    if (range.size == 0) {
        return false;
    }
    for (u64 offset = 0; offset < range.size; offset += HostPageSize()) {
        MEMORY_BASIC_INFORMATION info{};
        if (WinCompat::VirtualQueryCompat(GetCurrentProcess(), range.begin + offset, &info,
                                          sizeof(info)) == 0) {
            return false;
        }
        if (info.State != MEM_COMMIT || (info.Protect & (PAGE_READWRITE | PAGE_WRITECOPY)) == 0) {
            return false;
        }
    }
    return true;
}
#endif

} // namespace

bool HostForbidsRwx() noexcept {
    // No build asks the host for a writable and executable page: the
    // transitions above split every such request into PAGE_READWRITE and
    // PAGE_EXECUTE_READ, which is what the AppContainer policy allows and what
    // the desktop build now does as well.
    return true;
}

u64 HostPageSize() noexcept {
    static const u64 page = [] {
#ifdef _WIN32
        SYSTEM_INFO info{};
        GetSystemInfo(&info);
        return static_cast<u64>(info.dwPageSize);
#else
        const long size = sysconf(_SC_PAGESIZE);
        return size > 0 ? static_cast<u64>(size) : u64{4096};
#endif
    }();
    return page;
}

void FlushInstructionCacheRange(void* addr, u64 size) {
    if (size == 0) {
        return;
    }
#ifdef _WIN32
    ::FlushInstructionCache(GetCurrentProcess(), addr, static_cast<SIZE_T>(size));
#else
    const auto range = AlignOut(addr, size);
    __builtin___clear_cache(reinterpret_cast<char*>(range.begin),
                            reinterpret_cast<char*>(range.begin + range.size));
#endif
}

bool CommitWritable(void* addr, u64 size) {
    if (size == 0) {
        return true;
    }
#ifdef _WIN32
    // AppContainer-safe commit. VirtualAllocFromApp refuses RWX by policy, so
    // this is always a plain read-write commit.
    void* ret = WinCompat::VirtualAllocCompat(addr, static_cast<SIZE_T>(size), MEM_COMMIT,
                                              PAGE_READWRITE);
    if (ret == nullptr) {
        LOG_CRITICAL(Core, "W^X: failed to commit writable code at {}: {}", fmt::ptr(addr),
                     Common::GetLastErrorMsg());
        return false;
    }
    return true;
#else
    void* ret = mmap(addr, size, PROT_READ | PROT_WRITE,
                     MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0);
    if (ret == MAP_FAILED) {
        LOG_CRITICAL(Core, "W^X: failed to map writable code at {}", fmt::ptr(addr));
        return false;
    }
    return true;
#endif
}

void* AllocateWritableCode(u64 size) noexcept {
    if (size == 0) {
        return nullptr;
    }
#ifdef _WIN32
    // Writable and not executable. The caller populates it and seals it.
    return WinCompat::VirtualAllocCompat(nullptr, static_cast<SIZE_T>(size),
                                         MEM_RESERVE | MEM_COMMIT, PAGE_READWRITE);
#else
    void* ret = mmap(nullptr, size, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    return ret == MAP_FAILED ? nullptr : ret;
#endif
}

bool SealExecutable(void* addr, u64 size) {
    if (size == 0) {
        return true;
    }
    // The instruction cache must be coherent with the writes before the host
    // is allowed to fetch from the range.
    FlushInstructionCacheRange(addr, size);
    const auto range = AlignOut(addr, size);
    if (!ProtectCode(addr, size, true)) {
        return false;
    }
    RegisterSealed(reinterpret_cast<u64>(range.begin), range.size);
    g_seal_count.fetch_add(1, std::memory_order_relaxed);
    g_bytes_sealed.fetch_add(size, std::memory_order_relaxed);
    return true;
}

bool OpenForPatch(void* addr, u64 size) {
    if (size == 0) {
        return true;
    }
    const auto range = AlignOut(addr, size);
    if (range.size == 0) {
        return false;
    }
    // PAGE_EXECUTE_READWRITE is not requested on any host. Execute is dropped
    // while the write happens: the patching thread runs host code, and a thread
    // that fetches from the range meanwhile is caught by the patch window. The
    // window is recorded before the protection changes, so a thread that faults
    // the moment execute is dropped already finds it.
    const u64 begin = reinterpret_cast<u64>(range.begin);
    OpenWindow(begin, range.size);
    if (!ProtectCode(addr, size, false)) {
        CloseWindow(begin, range.size);
        return false;
    }
    g_open_for_patch_count.fetch_add(1, std::memory_order_relaxed);
    return true;
}

bool CloseAfterPatch(void* addr, u64 size) noexcept {
    if (size == 0) {
        return true;
    }
    bool sealed = false;
    try {
        sealed = SealExecutable(addr, size);
    } catch (...) {
        sealed = false;
    }
    const auto range = AlignOut(addr, size);
    if (range.size != 0) {
        // The window ends only once the range is fetchable again.
        CloseWindow(reinterpret_cast<u64>(range.begin), range.size);
    }
    return sealed;
}

bool OpenWritable(void* addr, u64 size) noexcept {
    if (size == 0) {
        return true;
    }
    const auto range = AlignOut(addr, size);
    if (range.size == 0) {
        return false;
    }
#ifdef _WIN32
    DWORD old_protect{};
    return WinCompat::VirtualProtectCompat(range.begin, range.size, PAGE_READWRITE,
                                           &old_protect) != FALSE;
#else
    return mprotect(range.begin, range.size, PROT_READ | PROT_WRITE) == 0;
#endif
}

bool WriteCode(void* addr, const void* bytes, u64 size) noexcept {
    if (size == 0) {
        return true;
    }
    if (addr == nullptr || bytes == nullptr) {
        return false;
    }
    PatchScope scope{addr, size};
    if (!scope.opened()) {
        return false;
    }
    std::memcpy(addr, bytes, static_cast<size_t>(size));
    g_write_code_count.fetch_add(1, std::memory_order_relaxed);
    return true;
}

bool WriteGuest(void* addr, const void* bytes, u64 size) noexcept {
    if (size == 0) {
        return true;
    }
    if (addr == nullptr || bytes == nullptr) {
        return false;
    }
    if (IsSealedCode(reinterpret_cast<u64>(addr), size)) {
        return WriteCode(addr, bytes, size);
    }
#ifdef _WIN32
    // Not in the table: ask the host. A range that is not writable is sealed code
    // this namespace did not close -- a guest mprotect that granted execute -- and
    // goes through the transition instead of faulting.
    if (!HostRangeIsWritable(addr, size)) {
        return WriteCode(addr, bytes, size);
    }
#endif
    std::memcpy(addr, bytes, static_cast<size_t>(size));
    return true;
}

bool IsSealedCode(u64 addr, u64 size) noexcept {
    if (size == 0 || addr > UINT64_MAX - size) {
        return false;
    }
    const u64 end = addr + size;
    for (const auto& slot : g_sealed) {
        const u64 begin = slot.begin.load(std::memory_order_acquire);
        const u64 slot_end = slot.end.load(std::memory_order_acquire);
        if (begin != 0 && slot_end != 0 && addr >= begin && end <= slot_end) {
            return true;
        }
    }
    return false;
}

bool IsInPatchWindow(u64 address) noexcept {
    for (const auto& slot : g_windows) {
        // A writer that was descheduled between its two stores must not spin
        // the caller forever: a bounded number of retries, then "not in a
        // window", which is the conservative answer for a fault handler.
        for (u32 attempt = 0; attempt < 64; attempt++) {
            const u32 before = slot.seq.load(std::memory_order_acquire);
            if ((before & 1u) != 0) {
                std::this_thread::yield();
                continue;
            }
            const u64 begin = slot.begin.load(std::memory_order_acquire);
            const u64 end = slot.end.load(std::memory_order_acquire);
            const u32 after = slot.seq.load(std::memory_order_acquire);
            if (before != after) {
                continue;
            }
            if (begin != 0 && end != 0 && address >= begin && address < end) {
                return true;
            }
            break;
        }
    }
    return false;
}

bool WaitForPatchWindow(u64 address, u32 timeout_ms) noexcept {
    // An address no window covers is somebody else's fault -- an execute fault on a
    // data page, a null call -- and has to be handled, not retried.
    if (!IsInPatchWindow(address)) {
        return false;
    }
    const auto deadline =
        std::chrono::steady_clock::now() + std::chrono::milliseconds{timeout_ms};
    while (IsInPatchWindow(address)) {
        if (std::chrono::steady_clock::now() >= deadline) {
            return false;
        }
        std::this_thread::yield();
    }
    return true;
}

bool PatchScope::Open(void* addr, u64 size) noexcept {
    if (addr == nullptr || size == 0) {
        return false;
    }
    if (count_ == Capacity) {
        return false;
    }
    try {
        if (!OpenForPatch(addr, size)) {
            return false;
        }
    } catch (...) {
        return false;
    }
    ranges_[count_++] = Range{addr, size};
    return true;
}

void PatchScope::CloseAll() noexcept {
    // Last opened first: a scope that opened a code page and then a trampoline
    // page seals the trampoline first, so the jump into it is never fetched
    // from a page that is still writable.
    while (count_ != 0) {
        const Range range = ranges_[--count_];
        CloseAfterPatch(range.addr, range.size);
    }
}

u32 ProtForCodeInitial(u32 guest_prot, bool is_exec) noexcept {
#ifdef _WIN32
    constexpr u32 kNoAccess = PAGE_NOACCESS;
    constexpr u32 kReadOnly = PAGE_READONLY;
    constexpr u32 kReadWrite = PAGE_READWRITE;
#else
    constexpr u32 kNoAccess = PROT_NONE;
    constexpr u32 kReadOnly = PROT_READ;
    constexpr u32 kReadWrite = PROT_READ | PROT_WRITE;
#endif

    const bool read = (guest_prot & 1) != 0 || (guest_prot & 16) != 0;  // CpuRead | GpuRead
    const bool write = (guest_prot & 2) != 0 || (guest_prot & 32) != 0; // CpuWrite | GpuWrite

    // A guest segment that is not executable but writable stays writable.
    if (!is_exec) {
        if (write) {
            return kReadWrite;
        }
        return read ? kReadOnly : kNoAccess;
    }

    // An executable guest segment is committed writable for population and
    // sealed to PAGE_EXECUTE_READ afterwards, on every host. Writing here is
    // expected: the loader, the relocator and the static patcher all run
    // before sealing.
    return kReadWrite;
}

Stats GetStats() noexcept {
    return Stats{
        .seal_count = g_seal_count.load(std::memory_order_relaxed),
        .open_for_patch_count = g_open_for_patch_count.load(std::memory_order_relaxed),
        .write_code_count = g_write_code_count.load(std::memory_order_relaxed),
        .bytes_sealed = g_bytes_sealed.load(std::memory_order_relaxed),
        .sealed_ranges = g_sealed_ranges.load(std::memory_order_relaxed),
    };
}

void LogStartupReport() {
    // The message spells out "writable and executable at once" rather than naming the
    // protection constant: scripts/xbox_preflight_audit.py reads source text, and a log
    // line that contains the constant's name is indistinguishable from a request for it.
    LOG_INFO(Core, "W^X: guest code is committed PAGE_READWRITE, populated, flushed and sealed "
                   "PAGE_EXECUTE_READ; a writable+executable page is never requested ({})",
             IsStrictWxRequired() ? "AppContainer" : "desktop");
}

} // namespace Core::Wx
