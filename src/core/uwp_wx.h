// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <array>
#include <cstddef>
#include <span>
#include <string_view>
#include "common/types.h"

/// Strict W^X for native x86-64 guest execution.
///
/// Xbox Series X|S Retail Dev Mode runs the title in an AppContainer. The
/// container's security policy forbids `PAGE_EXECUTE_READWRITE`, and Windows
/// will refuse the allocation even when the package declares the
/// `codeGeneration` restricted capability. Guest code therefore goes through
/// the following lifecycle on every build -- the Xbox UWP one and the desktop
/// one alike, so the desktop D3D12 job exercises the same transitions:
///
///   1. Reserve        : MEM_RESERVE, PAGE_NOACCESS (never readable).
///   2. Commit writable: PAGE_READWRITE through `VirtualAllocFromApp`.
///   3. Populate       : ELF segments copied, relocations applied, static CPU
///                       patches and red-zone rewrites written in place.
///   4. Seal           : `FlushInstructionCache`, then `VirtualProtectFromApp`
///                       to PAGE_EXECUTE_READ. There is no writable+executable
///                       state, and a sealed page is never writable again
///                       until explicitly opened for patching.
///   5. Patching       : `WriteCode` / `PatchScope` reopen a sealed range as
///                       PAGE_READWRITE (never PAGE_EXECUTE_READWRITE), write,
///                       flush the instruction cache and seal it again.
///
/// Every writer of guest code goes through this namespace: the hook installer
/// (`Gr2Port::Hooks`), the linker (text relocations), the game patcher, the
/// prompt packs, the online patches and the lazy CPU patcher. A writer that
/// stores into sealed code without going through it faults, which is what the
/// post-seal crash at `0x0142ec00` was.
///
/// The guard is deliberately a thin, allocation-free layer: it is called from
/// module loading, from the region mappers and from a first-chance exception
/// handler, where taking a lock or allocating would be unsafe.
namespace Core::Wx {

/// Whether the build enforces AppContainer-strict W^X (Xbox UWP builds).
[[nodiscard]] constexpr bool IsStrictWxRequired() noexcept {
#if defined(GR2_XBOX_UWP)
    return true;
#else
    return false;
#endif
}

/// Whether the host refuses `PAGE_EXECUTE_READWRITE`. No build asks for it any
/// more: every execute+writable request is split into a writable phase and a
/// seal, on every host.
[[nodiscard]] bool HostForbidsRwx() noexcept;

/// The host's page size, the granularity of every protection change here.
[[nodiscard]] u64 HostPageSize() noexcept;

/// Commits `size` bytes at `addr` (inside a region previously reserved by
/// `ReserveCodeArena`) as writable, non-executable memory. Guest code and
/// trampolines are written here.
bool CommitWritable(void* addr, u64 size);

/// Allocates `size` bytes of fresh, writable, non-executable memory for host
/// code (hook stubs). The caller seals it with `SealExecutable` once it is
/// populated. Returns nullptr when the host refused.
[[nodiscard]] void* AllocateWritableCode(u64 size) noexcept;

/// Makes a populated, writable code range executable and read-only. Flushes
/// the instruction cache for the host CPU before dropping the write right, and
/// records the range as sealed code for `IsSealedCode`.
bool SealExecutable(void* addr, u64 size);

/// Reopens a sealed code range for in-place instruction rewriting. The range
/// becomes writable and non-executable on every host -- `PAGE_READWRITE`,
/// never `PAGE_EXECUTE_READWRITE`. Returns false if the protection request
/// was rejected, in which case the caller must leave the code alone.
bool OpenForPatch(void* addr, u64 size);

/// Closes a range opened by `OpenForPatch`: flushes the instruction cache and
/// restores `PAGE_EXECUTE_READ`.
bool CloseAfterPatch(void* addr, u64 size) noexcept;

/// Flushes the host instruction cache over `[addr, addr + size)`.
void FlushInstructionCacheRange(void* addr, u64 size);

/// Makes a mapped range writable and leaves it so. For guest *data* that may
/// be read-only (an import slot, a table); nothing here is executable, so the
/// range is not sealed afterwards. Returns false when the host refused.
bool OpenWritable(void* addr, u64 size) noexcept;

/// Writes `size` bytes into guest code, sealed or not: the range is opened
/// PAGE_READWRITE, written, flushed and sealed PAGE_EXECUTE_READ again. This
/// is the only way a post-load hook, detour or relocation reaches code that
/// `SealExecutable` has closed. Returns false, having written nothing, when
/// the host refused the transition.
bool WriteCode(void* addr, const void* bytes, u64 size) noexcept;

/// Writes into guest memory whose kind is not known to the caller: sealed code
/// goes through `WriteCode`, anything else is written in place. A range the
/// sealed-range table does not know is asked of the host on Windows, so code
/// that was made executable outside this namespace is written through the
/// transition as well.
bool WriteGuest(void* addr, const void* bytes, u64 size) noexcept;

/// True when `[addr, addr + size)` lies inside one range that
/// `SealExecutable` has closed. Lets a patcher tell a sealed code page from a
/// data page without asking the host.
[[nodiscard]] bool IsSealedCode(u64 addr, u64 size) noexcept;

/// True while `address` is inside a range opened by `OpenForPatch` and not
/// closed yet. A host thread that takes an execute fault there is waiting for
/// the patching thread, not for a patch of its own.
[[nodiscard]] bool IsInPatchWindow(u64 address) noexcept;

/// Waits, for at most `timeout_ms`, for the patch window over `address` to close.
/// Returns true only when a window covered the address and it is fetchable again;
/// an address no window covers is not this function's business and returns false
/// at once, so a real execute fault is never retried. Called from the first-chance
/// handler: dropping execute while a page is rewritten makes another thread that
/// fetches from it fault, and that fault has to be retried once the page is sealed.
[[nodiscard]] bool WaitForPatchWindow(u64 address, u32 timeout_ms) noexcept;

/// Holds one or more code ranges open for patching. Every range is sealed
/// again when the scope ends, including when the writer throws.
///
///   Core::Wx::PatchScope scope{site, bytes};
///   if (!scope.opened()) return;
///   std::memcpy(site, bytes, length);
///
/// Allocation-free and lock-free, so it is safe in a first-chance handler.
class PatchScope {
public:
    PatchScope() noexcept = default;
    PatchScope(void* addr, u64 size) noexcept {
        Open(addr, size);
    }
    ~PatchScope() noexcept {
        CloseAll();
    }
    PatchScope(const PatchScope&) = delete;
    PatchScope& operator=(const PatchScope&) = delete;

    /// Opens one more range. Returns false when the host refused; the ranges
    /// already open stay open.
    bool Open(void* addr, u64 size) noexcept;

    /// Seals every open range, the last opened first: a scope that opened a code
    /// page and then a trampoline page seals the trampoline first.
    void CloseAll() noexcept;

    /// True when at least one range is open.
    [[nodiscard]] bool opened() const noexcept {
        return count_ != 0;
    }
    [[nodiscard]] size_t count() const noexcept {
        return count_;
    }

private:
    static constexpr size_t Capacity = 4;
    struct Range {
        void* addr;
        u64 size;
    };
    std::array<Range, Capacity> ranges_{};
    size_t count_{};
};

/// Translates a guest protection into the host protection for a *code* page.
///
/// Unlike the memory backend's generic translation, this never yields
/// `PAGE_EXECUTE_READWRITE`: an execute+writable request is split into its
/// writeable phase (`PAGE_READWRITE`), and the caller must call
/// `SealExecutable` once the range is populated.
[[nodiscard]] u32 ProtForCodeInitial(u32 guest_prot, bool is_exec) noexcept;

/// Diagnostics, logged once at startup and available to the launcher.
struct Stats {
    u64 seal_count;
    u64 open_for_patch_count;
    u64 write_code_count;
    u64 bytes_sealed;
    // Distinct ranges recorded as sealed code; re-sealing a patched page does not
    // add one.
    u64 sealed_ranges;
};
[[nodiscard]] Stats GetStats() noexcept;
void LogStartupReport();

} // namespace Core::Wx
