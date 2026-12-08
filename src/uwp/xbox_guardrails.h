// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The console guardrails that are arithmetic, kept free of D3D12, WinRT and
// Windows headers so the build host can drive them.
//
// Every rule below is a landmine from
// https://github.com/youdedend/xbox-uwp-playbook (synced at 87802ee, see
// `.xbox_playbook_sha` and `docs/XBOX_LANDMINES.md`), reduced to the one decision
// the runtime actually has to make. Living here rather than inline in `device.cpp`
// or `uwp_session.cpp` is what lets `src/tests/xbox_guardrails_test.cpp` pin them:
// the alternative is a rule that is only exercised by a 25-minute Windows job on
// a console someone has to be standing in front of.

#pragma once

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <limits>

namespace Gr2Port::Uwp::Guard {

// ---------------------------------------------------------------------------
// Landmine #23 — a removed device reports UINT64_MAX from GetCompletedValue()
// ---------------------------------------------------------------------------
//
// `ID3D12Fence::GetCompletedValue()` returns `UINT64_MAX` once the device is
// removed. A wait written as `completed >= value` therefore returns *immediately*
// at exactly the moment the GPU never finished anything, and the frame loop
// proceeds to submit against, wait on, and later destroy a dead device -- which
// is the crash inside `umd12ddi_arden.dll+0x30363` the playbook records.
//
// `UINT64_MAX` is not a completed fence. It is the absence of one.

inline constexpr std::uint64_t kFenceNeverCompleted = std::numeric_limits<std::uint64_t>::max();

/// True only when the fence really reached `value`.
///
/// `value == 0` means "nothing was submitted", which is trivially retired and is
/// reported as such so callers do not have to special-case it.
[[nodiscard]] constexpr bool FenceRetired(std::uint64_t completed, std::uint64_t value) noexcept {
    if (value == 0) {
        return true;
    }
    if (completed == kFenceNeverCompleted) {
        return false;
    }
    return completed >= value;
}

/// True when the value the fence reported means "the device is gone" rather than
/// "the GPU is behind".
[[nodiscard]] constexpr bool FenceReportsRemovedDevice(std::uint64_t completed) noexcept {
    return completed == kFenceNeverCompleted;
}

// ---------------------------------------------------------------------------
// Landmine #39 — the crash handler must not scan a stack it cannot trust
// ---------------------------------------------------------------------------
//
// A crash inside the crash logger, or a fault whose `RSP` was already corrupted,
// walks memory that is not a stack and takes the log with it. On x64 the stack
// grows down: the TEB's `StackBase` is the high address (where it starts) and
// `StackLimit` the low one (how far it may grow). A frame's `RSP` is only
// trustworthy when it lies strictly inside that range.

[[nodiscard]] constexpr bool StackPointerInBounds(std::uint64_t rsp, std::uint64_t stack_base,
                                                  std::uint64_t stack_limit) noexcept {
    // A zero TEB entry means the query failed; an inverted range means it lied.
    if (stack_base == 0 || stack_limit == 0 || stack_limit >= stack_base) {
        return false;
    }
    return rsp >= stack_limit && rsp < stack_base;
}

// ---------------------------------------------------------------------------
// Landmines #30 / #40 — background shader work must not starve the game
// ---------------------------------------------------------------------------
//
// Xbox Dev Mode exposes 4 physical cores / 8 threads; a `hardware_concurrency()`
// shader pool (Dolphin's old default) drops a game to 30 FPS on a Series S even
// when every frame is ready. Two workers while the guest is starting, one at idle
// priority while it is running.

inline constexpr unsigned kConsoleShaderWorkersMax = 2;
inline constexpr unsigned kConsoleShaderWorkersGameplay = 1;
inline constexpr unsigned kDesktopShaderWorkersMax = 8;

/// How many background shader/asset workers may run.
///
/// `hardware_threads` is `std::thread::hardware_concurrency()`; `gameplay_active`
/// is true once the guest is presenting frames, which is when a stolen core costs
/// a missed frame rather than a slower load.
[[nodiscard]] constexpr unsigned ShaderWorkerCap(bool on_console, unsigned hardware_threads,
                                                bool gameplay_active) noexcept {
    if (on_console) {
        return gameplay_active ? kConsoleShaderWorkersGameplay : kConsoleShaderWorkersMax;
    }
    // Desktop stays generous but never unbounded: one core is left for input and
    // composition, and a machine reporting 0 threads still gets one worker.
    const unsigned total = hardware_threads == 0 ? 1u : hardware_threads;
    const unsigned leave_one = total > 1 ? total - 1 : 1u;
    return std::min(leave_one, kDesktopShaderWorkersMax);
}

// ---------------------------------------------------------------------------
// Landmine #18 — reserve the OS/UI cores before the guest takes them all
// ---------------------------------------------------------------------------
//
// The guest is told it has 6 CPUs (waiting on `SetThreadAffinityMask` is only
// safe if something is left for DWM, the watchdog and the shell). One *physical*
// core -- both SMT siblings -- is enough for those, and it is only worth taking
// when the machine has at least 6 logical CPUs, which is the same gate
// `Common::DecideReservedCores()` uses.

inline constexpr unsigned kReservedCoreMinimumHardwareThreads = 6;
inline constexpr unsigned kReservedCoreLogicalCpus = 2;

/// Logical CPUs to keep away from the guest and from worker threads, or 0 when
/// the host is too small for the reservation to be worthwhile.
[[nodiscard]] constexpr unsigned ReservedUiCoreCount(unsigned hardware_threads) noexcept {
    if (hardware_threads < kReservedCoreMinimumHardwareThreads) {
        return 0;
    }
    return std::min(hardware_threads - 1, kReservedCoreLogicalCpus);
}

/// The guest's own thread cap. Series S is the smaller machine and the one the
/// package is budgeted for, so the cap is the Series S figure on both consoles.
inline constexpr unsigned kGuestThreadCapSeriesS = 4;
inline constexpr unsigned kGuestThreadCapSeriesX = 6;

[[nodiscard]] constexpr unsigned GuestThreadCap(bool series_x) noexcept {
    return series_x ? kGuestThreadCapSeriesX : kGuestThreadCapSeriesS;
}

// ---------------------------------------------------------------------------
// Landmines #24 / #31 / #32 — 5,120 MiB of pool, 4,400 MiB of comfort
// ---------------------------------------------------------------------------
//
// The pool is 5,120 MiB in Game mode and the port targets 4,600 MiB of process
// commit, so "comfortable" ends well before the platform's ceiling. Pressure is a
// *level* rather than a boolean because the responses differ: evicting a cold
// texture is cheap and worth doing early, `HeapCompact()` walks the whole process
// heap and is not.

inline constexpr std::uint64_t kMebibyte = 1024ull * 1024ull;
inline constexpr std::uint64_t kPlatformPoolBytes = 5120ull * kMebibyte;
inline constexpr std::uint64_t kElevatedPressureBytes = 4400ull * kMebibyte;
inline constexpr std::uint64_t kCriticalPressureBytes = 4800ull * kMebibyte;

enum class MemoryPressure : std::uint8_t {
    /// Headroom is comfortable; the frame loop does nothing extra.
    None = 0,
    /// Past 4,400 MiB: evict cold caches and collect retired heaps.
    Elevated,
    /// Past 4,800 MiB: also compact the process heap, and stop growing heaps
    /// until something has been released.
    Critical,
};

/// Pressure for a process commit of `commit_bytes` against a pool of
/// `limit_bytes`. A zero or unknown limit reports `None`: guessing a ceiling is
/// how a title starts evicting its own working set on a desktop.
[[nodiscard]] constexpr MemoryPressure ClassifyPressure(std::uint64_t commit_bytes,
                                                        std::uint64_t limit_bytes) noexcept {
    if (limit_bytes == 0) {
        return MemoryPressure::None;
    }
    // An unknown commit (some platforms report 0 before the pool is accounted) is
    // not evidence of pressure. A commit above the pool is the platform telling us
    // it has already failed.
    if (commit_bytes == 0) {
        return MemoryPressure::None;
    }
    if (commit_bytes > limit_bytes) {
        return MemoryPressure::Critical;
    }
    if (commit_bytes >= kCriticalPressureBytes) {
        return MemoryPressure::Critical;
    }
    if (commit_bytes >= kElevatedPressureBytes) {
        return MemoryPressure::Elevated;
    }
    return MemoryPressure::None;
}

/// Cold textures and caches go first: reclaiming them costs a re-upload, not a
/// frame.
[[nodiscard]] constexpr bool ShouldEvictColdCaches(MemoryPressure pressure) noexcept {
    return pressure != MemoryPressure::None;
}

/// Collecting retired heaps before growing a new one is always correct, but it
/// only has to be forced under pressure.
[[nodiscard]] constexpr bool ShouldCollectRetiredHeaps(MemoryPressure pressure) noexcept {
    return pressure != MemoryPressure::None;
}

/// `HeapCompact()` walks the process heap, so it is reserved for real pressure.
[[nodiscard]] constexpr bool ShouldCompactHeap(MemoryPressure pressure) noexcept {
    return pressure == MemoryPressure::Critical;
}

/// Growing a new heap while critical is what turns 5,120 MiB into a device-hung.
[[nodiscard]] constexpr bool ShouldBlockHeapGrowth(MemoryPressure pressure) noexcept {
    return pressure == MemoryPressure::Critical;
}

// ---------------------------------------------------------------------------
// Landmine #22 — DRED is off by default, so the breadcrumbs are ours
// ---------------------------------------------------------------------------
//
// DRED (Device Removed Extended Data) has to be configured *before* the device is
// created, and on Xbox it is the wrong thing to turn on for a shipped build: the
// auto-breadcrumb bookkeeping is per-command-list CPU work on the same cores the
// guest is emulating on, and the playbook's measurements put the cost squarely in
// the frame time of the titles that can least afford it. So the console build asks
// for DRED to be *forced off*, and the question "what was the GPU doing when it
// hung" is answered by a ring on our side instead.

/// Auto-breadcrumbs/page-faults on only when a developer opts in (`dred=1`); the
/// default is off, and the default is what the Xbox package builds with.
[[nodiscard]] constexpr bool DredEnabled(bool opt_in) noexcept {
    return opt_in;
}

/// Submissions kept in the CPU submit ring: the last 128 `ExecuteCommandLists`
/// with their frame, fence value, PSO hash, pass and queue. 128 is deliberately
/// small -- two frame's worth at 60 Hz with room to spare -- because the ring is
/// written from the submit thread and must never be the reason a frame misses.
inline constexpr std::size_t kCpuSubmitRingEntries = 128;

/// Where `serial` lands in the ring. Wraps at `kCpuSubmitRingEntries`, oldest
/// record overwritten first; the dump walks it from `serial - 127` to `serial` so
/// the lines read oldest-to-newest.
[[nodiscard]] constexpr std::size_t SubmitRingIndex(std::uint64_t serial) noexcept {
    return static_cast<std::size_t>(serial % kCpuSubmitRingEntries);
}

/// First serial still in the ring after `serial` submissions, i.e. where a dump
/// starts once the ring has wrapped.
[[nodiscard]] constexpr std::uint64_t SubmitRingOldest(std::uint64_t serial) noexcept {
    return serial > kCpuSubmitRingEntries ? serial - kCpuSubmitRingEntries : 0;
}

// ---------------------------------------------------------------------------
// Safe Mode — the crash-loop flag must clear itself
// ---------------------------------------------------------------------------
//
// A flag that only clears on a clean exit never clears on a console: the player
// quits through the guide, the app is suspended and later terminated, and the
// next launch is in Safe Mode for no reason. Thirty seconds of presented frames is
// past the shader attach, the first scene and the first audio buffer, so it is
// evidence the configuration works.

inline constexpr std::uint64_t kSafeModeHealthyWindowMs = 30000;

/// True once `elapsed_ms` of healthy presented frames have gone by. `armed_ms` is
/// the tick when the guard was armed; zero means it never was.
[[nodiscard]] constexpr bool SafeModeWindowElapsed(std::uint64_t armed_ms, std::uint64_t now_ms,
                                                    std::uint64_t elapsed_ms) noexcept {
    if (armed_ms == 0 || now_ms < armed_ms) {
        return elapsed_ms >= kSafeModeHealthyWindowMs;
    }
    return now_ms - armed_ms >= kSafeModeHealthyWindowMs;
}

} // namespace Gr2Port::Uwp::Guard
