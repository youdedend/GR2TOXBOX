// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The console guard arithmetic (playbook landmines #18, #23, #24, #30, #31, #32,
// #39, #40), driven directly.
//
// Each block is a failure that shipped somewhere and cost a hardware run: a fence
// wait that returned at UINT64_MAX, a crash handler that walked a corrupt stack, a
// shader pool sized by hardware_concurrency on a 4-core dev kit, and a Safe Mode
// flag that never cleared because the console never exits cleanly.

#include <cstdio>
#include <limits>

#include "uwp/xbox_guardrails.h"

namespace {

#define EXPECT(cond, msg)                                                                          \
    do {                                                                                           \
        if (!(cond)) {                                                                             \
            std::fprintf(stderr, "FAIL [%s:%d]: %s\n", __FILE__, __LINE__, msg);                   \
            return 1;                                                                              \
        }                                                                                          \
    } while (0)

using namespace Gr2Port::Uwp::Guard;

constexpr std::uint64_t MiB(std::uint64_t n) {
    return n * kMebibyte;
}

} // namespace

int main() {
    // --- #23: UINT64_MAX is a removed device, not a finished GPU ----------
    EXPECT(FenceRetired(0, 0), "nothing submitted is trivially retired");
    EXPECT(FenceRetired(7, 7), "the fence reached the value");
    EXPECT(FenceRetired(9, 7), "a fence past the value has retired it");
    EXPECT(FenceRetired(6, 7) == false, "a fence behind the value has not retired it");
    EXPECT(FenceRetired(kFenceNeverCompleted, 7) == false,
           "UINT64_MAX must never be read as 'completed'");
    EXPECT(FenceRetired(kFenceNeverCompleted, 1) == false,
           "and that holds for the smallest submitted value too");
    EXPECT(FenceReportsRemovedDevice(kFenceNeverCompleted), "UINT64_MAX means the device is gone");
    EXPECT(FenceReportsRemovedDevice(0) == false, "zero does not");

    // --- #39: the stack scan only trusts an RSP inside the TEB's range ----
    constexpr std::uint64_t base = 0x0000007A00000000ull;
    constexpr std::uint64_t limit = 0x00000079FFF00000ull;
    EXPECT(StackPointerInBounds(base - 0x100, base, limit), "a frame pointer inside the stack");
    EXPECT(StackPointerInBounds(limit, base, limit), "the lowest usable address is in bounds");
    EXPECT(StackPointerInBounds(base, base, limit) == false,
           "StackBase is one past the top, so it is out of bounds");
    EXPECT(StackPointerInBounds(limit - 1, base, limit) == false,
           "below StackLimit is the guard page, not the stack");
    EXPECT(StackPointerInBounds(0x1234, base, limit) == false,
           "a wild pointer far below the stack is rejected");
    EXPECT(StackPointerInBounds(limit + 1, 0, 0) == false,
           "a failed TEB query (zero bounds) rejects every frame");
    EXPECT(StackPointerInBounds(limit + 1, limit, base) == false,
           "an inverted range is a lying TEB and is rejected");

    // --- #30 / #40: two warm-up workers, one while the guest is running --
    EXPECT(ShaderWorkerCap(true, 8, false) == 2, "a Series S dev kit gets two start-up workers");
    EXPECT(ShaderWorkerCap(true, 8, true) == 1, "and one at idle priority during gameplay");
    EXPECT(ShaderWorkerCap(true, 4, false) == kConsoleShaderWorkersMax,
           "the cap is a cap, not a fraction of the core count");
    EXPECT(ShaderWorkerCap(false, 32, true) <= kDesktopShaderWorkersMax,
           "desktop workers are bounded as well");
    EXPECT(ShaderWorkerCap(false, 0, false) == 1, "a host reporting no threads still gets one");
    EXPECT(ShaderWorkerCap(false, 4, false) == 3, "desktop leaves one core for input");

    // --- #18: the OS/UI core, and the guest's own cap ---------------------
    EXPECT(ReservedUiCoreCount(8) == kReservedCoreLogicalCpus,
           "a dev kit's 4c/8t reserves one physical core's worth of siblings");
    EXPECT(ReservedUiCoreCount(4) == 0, "4c/4t has nothing to spare");
    EXPECT(ReservedUiCoreCount(0) == 0, "an unknown host reserves nothing");
    EXPECT(GuestThreadCap(true) == 6, "Series X may use six guest threads");
    EXPECT(GuestThreadCap(false) == 4, "Series S is clamped to four");

    // --- #24 / #31 / #32: the 5,120 MiB pool in three bands ---------------
    EXPECT(ClassifyPressure(MiB(3200), kPlatformPoolBytes) == MemoryPressure::None,
           "the port's own guest budget is comfortable");
    EXPECT(ClassifyPressure(MiB(4399), kPlatformPoolBytes) == MemoryPressure::None,
           "just under 4,400 MiB is still comfortable");
    EXPECT(ClassifyPressure(MiB(4400), kPlatformPoolBytes) == MemoryPressure::Elevated,
           "4,400 MiB is where eviction starts");
    EXPECT(ClassifyPressure(MiB(4700), kPlatformPoolBytes) == MemoryPressure::Elevated,
           "4,700 MiB is elevated, not yet critical");
    EXPECT(ClassifyPressure(MiB(4800), kPlatformPoolBytes) == MemoryPressure::Critical,
           "4,800 MiB stops heap growth");
    EXPECT(ClassifyPressure(MiB(5100), kPlatformPoolBytes) == MemoryPressure::Critical,
           "5,100 MiB of a 5,120 MiB pool is critical");
    EXPECT(ClassifyPressure(MiB(5200), kPlatformPoolBytes) == MemoryPressure::Critical,
           "a commit past the pool is critical, never 'none'");
    EXPECT(ClassifyPressure(0, kPlatformPoolBytes) == MemoryPressure::None,
           "an unaccounted commit is not evidence of pressure");
    EXPECT(ClassifyPressure(MiB(5000), 0) == MemoryPressure::None,
           "no known pool means no console policy");

    EXPECT(ShouldEvictColdCaches(MemoryPressure::None) == false,
           "an idle process does not throw its textures away");
    EXPECT(ShouldEvictColdCaches(MemoryPressure::Elevated), "eviction starts when elevated");
    EXPECT(ShouldCollectRetiredHeaps(MemoryPressure::Elevated),
           "retired heaps are collected before growing one");
    EXPECT(ShouldCompactHeap(MemoryPressure::Elevated) == false,
           "HeapCompact walks the heap and waits for critical");
    EXPECT(ShouldCompactHeap(MemoryPressure::Critical), "critical compacts");
    EXPECT(ShouldBlockHeapGrowth(MemoryPressure::Critical), "critical blocks growth");
    EXPECT(ShouldBlockHeapGrowth(MemoryPressure::Elevated) == false,
           "elevated still allows a heap to be reserved");

    // --- Safe Mode clears itself after thirty healthy seconds -------------
    EXPECT(kSafeModeHealthyWindowMs >= 30000 && kSafeModeHealthyWindowMs <= 60000,
           "the healthy window is the 30-60 s the playbook asks for");
    EXPECT(SafeModeWindowElapsed(1000, 1000 + 29999, 0) == false,
           "29.999 s is not yet healthy");
    EXPECT(SafeModeWindowElapsed(1000, 1000 + 30000, 0), "30 s is");
    EXPECT(SafeModeWindowElapsed(0, 50000, 0) == false,
           "a guard that was never armed does not clear");
    EXPECT(SafeModeWindowElapsed(0, 40000, 30000), "an unarmed guard with a healthy tally clears");
    EXPECT(SafeModeWindowElapsed(5000, 4000, 0) == false,
           "a clock that went backwards is not 30 s of health");

    // --- Landmine #22: DRED off by default, and the ring wraps --------------
    EXPECT(DredEnabled(false) == false, "DRED is off unless a developer opts in");
    EXPECT(DredEnabled(true), "dred=1 turns it on");
    EXPECT(kCpuSubmitRingEntries == 128, "the CPU submit ring holds 128 submissions");
    EXPECT(SubmitRingIndex(0) == 0, "serial 0 lands in slot 0");
    EXPECT(SubmitRingIndex(127) == 127, "the last slot before the wrap");
    EXPECT(SubmitRingIndex(128) == 0, "serial 128 reuses slot 0");
    EXPECT(SubmitRingIndex(1000) == 1000 % 128, "serials wrap modulo the ring size");
    EXPECT(SubmitRingIndex(std::numeric_limits<std::uint64_t>::max()) < kCpuSubmitRingEntries,
           "even a saturated serial lands inside the ring");
    EXPECT(SubmitRingOldest(0) == 0, "an empty ring starts at 0");
    EXPECT(SubmitRingOldest(50) == 0, "a partly-filled ring still starts at 0");
    EXPECT(SubmitRingOldest(128) == 0, "exactly full: the oldest entry is still serial 0");
    EXPECT(SubmitRingOldest(200) == 72, "past full: the dump starts 128 submissions back");
    EXPECT(SubmitRingOldest(1000) == 872, "the window stays 128 wide however long the run is");

    std::printf("guardrails: fence, stack-bounds, worker-cap, pressure, DRED and safe-mode tests passed\n");
    return 0;
}
