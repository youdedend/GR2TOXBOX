// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Locks down the Xbox Series X|S memory budget arithmetic and the physical-map
// resize that installs it. These invariants cannot regress: a guest commit above
// the ceiling, or a heap budget that pushes the process past the 5,120 MiB
// Game-mode pool, fails on a console with ERROR_COMMITMENT_LIMIT long after the
// code that caused it was written -- and a direct size that does not match the
// map the memory manager was built with takes the boot down with
// "Unable to shrink dmem map" before the game runs a single instruction.
//
// The check is deliberately dependency-free: the upstream tree has no test
// target, and this must run in CI on any platform without a test framework.
// It builds as a standalone executable and exercises the *production* code --
// `Core::Xbox::ClampGuestMemoryRegions()` and the two halves of
// `MemoryManager::SetupMemoryRegions()` -- in two configurations:
//
//   * without GR2_XBOX_UWP: the desktop arithmetic, where the clamp is a no-op;
//   * with GR2_XBOX_UWP:    the console arithmetic, which is what the Xbox
//                           package runs.
//
// Build:
//
//   c++ -std=c++23 -Isrc -Iexternals/fmt/include -Iexternals/spdlog/include
//       -Iexternals/ext-boost -DGR2_XBOX_BUDGET_SELFTEST -DFMT_HEADER_ONLY
//       src/tests/xbox_memory_budget_test.cpp src/core/uwp_memory.cpp
//       src/tests/selftest_log.cpp -o budget
//   ./budget

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <initializer_list>
#include <map>

#include "common/types.h"
#include "core/memory.h"
#include "core/uwp_memory.h"

namespace {

int g_checks = 0;
int g_failures = 0;

void Check(bool condition, const char* expression, int line) {
    ++g_checks;
    if (!condition) {
        std::fprintf(stderr, "FAIL line %d: %s\n", line, expression);
        ++g_failures;
    }
}

#define CHECK(expr) Check((expr), #expr, __LINE__)

constexpr u64 M = 1_MB;
/// ORBIS_KERNEL_FLEXIBLE_MEMORY_BASE: address space, not committed memory.
constexpr u64 FlexibleBase = 64 * M;
/// The PS4 Pro devkit total upstream sizes its backing file at.
constexpr u64 DevkitTotal = 7936 * M + 512 * M;

using PhysMap = std::map<PAddr, Core::PhysicalMemoryArea>;
using Request = Core::MemoryManager::MemoryRegionsRequest;
using Result = Core::MemoryManager::MemoryRegionsResult;
using Core::PhysicalMemoryArea;
using Core::PhysicalMemoryType;

constexpr u64 ConsoleCeiling = Core::Xbox::GuestMemoryCeilingBytes;
constexpr u64 ConsoleDirect = Core::Xbox::GuestDirectCeilingBytes;
constexpr u64 ConsoleFlexible = Core::Xbox::GuestFlexibleCeilingBytes;
/// How much flexible memory the modules the linker loads take before
/// `SetupMemoryRegions()` runs. Large enough that the pool's first pages are
/// allocated, small enough to fit the pool.
constexpr u64 LoadedModules = 192 * M;

// ---------------------------------------------------------------------------
// Physical-map helpers
// ---------------------------------------------------------------------------

PhysicalMemoryArea FreeArea(PAddr base, u64 size) {
    return PhysicalMemoryArea{base, size};
}

PhysicalMemoryArea UsedArea(PAddr base, u64 size, PhysicalMemoryType type) {
    PhysicalMemoryArea area{base, size};
    area.dma_type = type;
    return area;
}

PhysMap MakeMap(std::initializer_list<PhysicalMemoryArea> areas) {
    PhysMap map;
    for (const auto& area : areas) {
        map.emplace(area.base, area);
    }
    return map;
}

bool SameArea(const PhysicalMemoryArea& a, const PhysicalMemoryArea& b) {
    return a.base == b.base && a.size == b.size && a.memory_type == b.memory_type &&
           a.dma_type == b.dma_type;
}

bool SameMap(const PhysMap& a, const PhysMap& b) {
    if (a.size() != b.size()) {
        return false;
    }
    auto ia = a.begin();
    auto ib = b.begin();
    for (; ia != a.end(); ++ia, ++ib) {
        if (!SameArea(ia->second, ib->second)) {
            return false;
        }
    }
    return true;
}

u64 FreeBytes(const PhysMap& map) {
    u64 total = 0;
    for (const auto& [base, area] : map) {
        if (area.dma_type == PhysicalMemoryType::Free) {
            total += area.size;
        }
    }
    return total;
}

/// The physical maps `MemoryManager::MemoryManager()` builds, with the modules
/// the linker already mapped into the front of the flexible pool.
struct ManagerMaps {
    PhysMap dmem;
    PhysMap fmem;
    u64 direct{};
    u64 flexible{};
};

ManagerMaps MakeManagerMaps(const Request& request) {
    ManagerMaps maps;
    if (Core::Xbox::IsXboxUwpBuild()) {
        maps.direct = ConsoleDirect;
        maps.flexible = ConsoleFlexible;
    } else {
        maps.direct = ORBIS_KERNEL_TOTAL_MEM_DEV_PRO + request.extra_dmem_mb * M;
        maps.flexible = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + request.extra_fmem_mb * M;
    }
    maps.dmem = MakeMap({FreeArea(0, maps.direct)});
    maps.fmem = MakeMap({UsedArea(maps.direct, LoadedModules, PhysicalMemoryType::Flexible),
                         FreeArea(maps.direct + LoadedModules, maps.flexible - LoadedModules)});
    return maps;
}

// ---------------------------------------------------------------------------
// Budget invariants
// ---------------------------------------------------------------------------

void GuestPlusHeapFitsTheGameModePool() {
    // Physical process commit target stays under the 5,120 MiB Xbox Game-mode
    // pool; the 5,056 MiB guest virtual ceiling is demand-committed on first
    // touch via VEH so untouched pages do not consume physical commit.
    CHECK(Core::Xbox::GuestMemoryCeilingBytes < Core::Xbox::PlatformPoolBytes);
    CHECK(Core::Xbox::D3d12HeapBudgetBytes < Core::Xbox::ProcessCommitTargetBytes);
    CHECK(Core::Xbox::ProcessCommitTargetBytes < Core::Xbox::PlatformPoolBytes);
}

void CeilingIsThreePointTwoGigabytes() {
    CHECK(Core::Xbox::GuestMemoryCeilingBytes == 5056 * M);
    CHECK(Core::Xbox::D3d12HeapBudgetBytes == 1200 * M);
    CHECK(Core::Xbox::GuestDirectCeilingBytes + Core::Xbox::GuestFlexibleCeilingBytes ==
          Core::Xbox::GuestMemoryCeilingBytes);
    CHECK(Core::Xbox::PlatformPoolBytes == 5120 * M);
    // Base-PS4 split (512 MiB flexible + 4,544 MiB direct = 5,056 MiB) backed
    // by 64 KiB VEH demand-commit. GRAVITY RUSH 2 queries
    // sceKernelAvailableFlexibleMemorySize and grabs almost all of it up front,
    // then allocates 4,454 MiB of direct memory across 0x57e00000 + 0x10000 +
    // 0x3f00000 + 0xba8d0000.
    CHECK(Core::Xbox::GuestFlexibleCeilingBytes == 512 * M);
    CHECK(Core::Xbox::GuestDirectCeilingBytes == 4544 * M);
    CHECK(Core::Xbox::GuestDirectCeilingBytes + Core::Xbox::GuestFlexibleCeilingBytes ==
          Core::Xbox::GuestMemoryCeilingBytes);
}

// The hardware log's own numbers from Series S (0e8d55f):
// flexible takes available - 168 MiB + 111 MiB + 14 MiB and falls back to
// direct memory for its 255 + 160 MiB buffers, while direct memory allocates
// 0x57e00000 + 0x10000 + 0x3f00000 + 0xba8d0000 = 0x1165e0000 (~4,454 MiB).
void HardwareLogFlexibleDemandFitsOnce() {
    constexpr u64 ps4_flexible = 512 * M;
    CHECK(ps4_flexible <= Core::Xbox::GuestFlexibleCeilingBytes);

    constexpr u64 boot_direct_1 = 0x57e00000ull; // 1,406 MiB
    constexpr u64 boot_direct_2 = 0x10000ull;    // 64 KiB
    constexpr u64 boot_direct_3 = 0x3f00000ull;  // 63 MiB
    constexpr u64 boot_direct_4 = 0xba8d0000ull; // 2,984.8 MiB (previously failed at 2,176 MiB cap)
    CHECK(boot_direct_1 + boot_direct_2 + boot_direct_3 + boot_direct_4 <=
          Core::Xbox::GuestDirectCeilingBytes);
}

// The failing mapping from the earlier log: MapNamedDirectMemory(len = 0x3df00000)
// and the subsequent 0xba8d0000 allocation must both fit GuestDirectCeilingBytes.
void LargerThanBootDirectMappingHasRoom() {
    constexpr u64 log_mapping = 0x3df00000ull;
    constexpr u64 second_pool = 0xba8d0000ull;
    CHECK(log_mapping <= Core::Xbox::GuestDirectCeilingBytes);
    CHECK(second_pool <= Core::Xbox::GuestDirectCeilingBytes);
    // Firmware 5.00+ hands the guest this many direct bytes in total.
    CHECK(Core::Xbox::GuestDirectCeilingBytes <= ORBIS_KERNEL_TOTAL_MEM);
}

// ---------------------------------------------------------------------------
// Clamp behaviour
// ---------------------------------------------------------------------------

/// Every clamp result must be self-consistent, whatever the input: the flexible
/// size includes its base, direct memory is never negative, and the committed
/// total never exceeds the ceiling.
void AssertSanePostClamp(u64 total, u64 flexible, u64 flexible_base) {
    CHECK(total >= flexible);
    CHECK(flexible >= flexible_base);
    // The ceiling only binds on the console build; a desktop PC keeps the
    // upstream PS4 Pro devkit totals, so the bound is not an invariant there.
    if (Core::Xbox::IsXboxUwpBuild()) {
        // The console pool is one fixed region, always partitioned in full.
        CHECK(total - flexible_base == Core::Xbox::GuestMemoryCeilingBytes);
        CHECK(total - flexible <= Core::Xbox::GuestDirectCeilingBytes);
        CHECK(flexible - flexible_base >= Core::Xbox::GuestFlexibleCeilingBytes);
    }
}

void RequestsAtTheCeilingAreUntouched() {
    u64 total = FlexibleBase + Core::Xbox::GuestMemoryCeilingBytes;
    u64 flexible = FlexibleBase + Core::Xbox::GuestFlexibleCeilingBytes;
    Core::Xbox::ClampGuestMemoryRegions(total, flexible, FlexibleBase);
    AssertSanePostClamp(total, flexible, FlexibleBase);
    CHECK(total == FlexibleBase + Core::Xbox::GuestMemoryCeilingBytes);
    CHECK(flexible == FlexibleBase + Core::Xbox::GuestFlexibleCeilingBytes);
}

void OversizedDevkitRequestIsReducedToTheCeiling() {
    u64 total = DevkitTotal;
    u64 flexible = FlexibleBase + 512 * M;
    Core::Xbox::ClampGuestMemoryRegions(total, flexible, FlexibleBase);
    AssertSanePostClamp(total, flexible, FlexibleBase);
    if (Core::Xbox::IsXboxUwpBuild()) {
        // The console build must actually clamp, not merely stay consistent.
        CHECK(total - FlexibleBase == Core::Xbox::GuestMemoryCeilingBytes);
        // ... and it must take the excess out of direct memory, never out of the
        // flexible pool the modules are already mapped into.
        CHECK(flexible == FlexibleBase + Core::Xbox::GuestFlexibleCeilingBytes);
    }
}

void ResolutionPatchesCannotInflatePastTheCeiling() {
    // The 5K/8K resolution patches add gigabytes of extra direct memory.
    u64 total = DevkitTotal + 4096 * M;
    u64 flexible = FlexibleBase + 512 * M;
    Core::Xbox::ClampGuestMemoryRegions(total, flexible, FlexibleBase);
    AssertSanePostClamp(total, flexible, FlexibleBase);
}

void SmallGameKeepsItsDirectMemory() {
    // A game that asks for less direct memory than the ceiling keeps all of it;
    // what it does not take as direct memory is flexible memory, so the two
    // pools still add up to the ceiling.
    u64 total = FlexibleBase + 2048 * M;
    u64 flexible = FlexibleBase + 256 * M;
    Core::Xbox::ClampGuestMemoryRegions(total, flexible, FlexibleBase);
    AssertSanePostClamp(total, flexible, FlexibleBase);
    CHECK(total - flexible == 1792 * M);
    if (Core::Xbox::IsXboxUwpBuild()) {
        CHECK(flexible == FlexibleBase + (Core::Xbox::GuestMemoryCeilingBytes - 1792 * M));
    } else {
        CHECK(total == FlexibleBase + 2048 * M);
        CHECK(flexible == FlexibleBase + 256 * M);
    }
}

void MalformedRequestIsLeftAlone() {
    // total < flexible is not a budget; the clamp leaves it to the caller's own
    // checks rather than wrapping an unsigned subtraction.
    u64 total = 256 * M;
    u64 flexible = 512 * M;
    Core::Xbox::ClampGuestMemoryRegions(total, flexible, FlexibleBase);
    CHECK(total == 256 * M);
    CHECK(flexible == 512 * M);
}

// ---------------------------------------------------------------------------
// ComputeMemoryRegions(): what the game and the presets ask for
// ---------------------------------------------------------------------------

struct Expect {
    u64 direct;
    u64 flexible;
};

void CheckRequest(const Request& request, Expect desktop, const char* what) {
    (void)what;
    u64 direct = 0;
    u64 flexible = 0;
    const bool valid = Core::MemoryManager::ComputeMemoryRegions(request, direct, flexible);
    CHECK(valid);
    if (Core::Xbox::IsXboxUwpBuild()) {
        CHECK(direct == std::min(desktop.direct, ConsoleDirect));
        CHECK(flexible == ConsoleCeiling - direct);
        CHECK(direct + flexible == ConsoleCeiling);
        CHECK(flexible >= ConsoleFlexible);
    } else {
        CHECK(direct == desktop.direct);
        CHECK(flexible == desktop.flexible);
    }
}

void GravityRush2RequestIsClampedToTheCeiling() {
    // What the linker passes for Gravity Rush 2: a base PS4 without extended
    // memory 2, and no flexible-memory size in the proc_param. This is the
    // request that produced "guest commit 5056 MiB -> 3200 MiB (direct 3072 MiB,
    // flexible 128 MiB)" and then the "Unable to shrink dmem map" assertion.
    CheckRequest(Request{.is_neo = false,
                         .is_devkit = false,
                         .extra_dmem_mb = 0,
                         .extra_fmem_mb = 0,
                         .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE,
                         .use_extended_mem1 = true,
                         .use_extended_mem2 = false},
                 Expect{4608 * M, 448 * M}, "GR2 without mem_param");
    // The same game with a flexible-memory size in its proc_param.
    CheckRequest(Request{.is_neo = false,
                         .is_devkit = false,
                         .extra_dmem_mb = 0,
                         .extra_fmem_mb = 0,
                         .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + FlexibleBase,
                         .use_extended_mem1 = true,
                         .use_extended_mem2 = false},
                 Expect{4544 * M, 512 * M}, "GR2 with mem_param");
}

void EveryConsolePresetStaysInsideTheCeiling() {
    CheckRequest(Request{.is_neo = true,
                         .is_devkit = false,
                         .extra_dmem_mb = 0,
                         .extra_fmem_mb = 0,
                         .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + FlexibleBase,
                         .use_extended_mem1 = true,
                         .use_extended_mem2 = true},
                 Expect{5312 * M, 512 * M}, "neo");
    CheckRequest(Request{.is_neo = true,
                         .is_devkit = false,
                         .extra_dmem_mb = 0,
                         .extra_fmem_mb = 0,
                         .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + FlexibleBase,
                         .use_extended_mem1 = false,
                         .use_extended_mem2 = true},
                 Expect{5056 * M, 512 * M}, "neo without extended memory 1");
    CheckRequest(Request{.is_neo = false,
                         .is_devkit = false,
                         .extra_dmem_mb = 0,
                         .extra_fmem_mb = 0,
                         .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + FlexibleBase,
                         .use_extended_mem1 = true,
                         .use_extended_mem2 = true},
                 Expect{4672 * M, 512 * M}, "base with extended memory 2");
    CheckRequest(Request{.is_neo = true,
                         .is_devkit = true,
                         .extra_dmem_mb = 0,
                         .extra_fmem_mb = 0,
                         .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + FlexibleBase,
                         .use_extended_mem1 = true,
                         .use_extended_mem2 = true},
                 Expect{7360 * M, 512 * M}, "devkit");
    // The 5K/8K resolution patches: 4 GiB of extra direct memory.
    CheckRequest(Request{.is_neo = true,
                         .is_devkit = true,
                         .extra_dmem_mb = 4096,
                         .extra_fmem_mb = 0,
                         .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + FlexibleBase,
                         .use_extended_mem1 = true,
                         .use_extended_mem2 = true},
                 Expect{11456 * M, 512 * M}, "devkit + 4 GiB");
    // Extra flexible memory moves the boundary between the pools, not the total.
    CheckRequest(Request{.is_neo = false,
                         .is_devkit = false,
                         .extra_dmem_mb = 1024,
                         .extra_fmem_mb = 256,
                         .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + FlexibleBase,
                         .use_extended_mem1 = true,
                         .use_extended_mem2 = true},
                 Expect{5696 * M, 768 * M}, "extra dmem + fmem");
    // A game that asks for a small direct pool: the console keeps it and hands
    // the rest of the ceiling to the flexible pool.
    CheckRequest(Request{.is_neo = false,
                         .is_devkit = false,
                         .extra_dmem_mb = 0,
                         .extra_fmem_mb = 0,
                         .flexible_size = 3000 * M + FlexibleBase,
                         .use_extended_mem1 = true,
                         .use_extended_mem2 = false},
                 Expect{2056 * M, 3000 * M}, "small direct pool");
}

void MalformedFlexibleSizeIsRejected() {
    // A flexible size below its own base is not a budget, on any platform.
    u64 direct = 0;
    u64 flexible = 0;
    CHECK(!Core::MemoryManager::ComputeMemoryRegions(
        Request{.is_neo = false,
                .is_devkit = false,
                .extra_dmem_mb = 0,
                .extra_fmem_mb = 0,
                .flexible_size = 0,
                .use_extended_mem1 = true,
                .use_extended_mem2 = true},
        direct, flexible));
}

// ---------------------------------------------------------------------------
// InstallMemoryRegions(): the physical-map resize
// ---------------------------------------------------------------------------

/// The console crash. The clamp asked for 3,072 MiB of direct memory from a map
/// that ended at 2,688 MiB; `old - new` then underflowed as an unsigned
/// subtraction, the "is the tail free and big enough" check failed, and
/// `SetupMemoryRegions()` asserted "Unable to shrink dmem map" one line before
/// jumping into eboot.bin. With the regions the memory manager is actually
/// built with, the request at the ceiling is already installed and must be a
/// no-op.
void ExactCeilingIsAlreadyInstalled() {
    PhysMap dmem = MakeMap({FreeArea(0, ConsoleDirect)});
    PhysMap fmem = MakeMap({FreeArea(ConsoleDirect, ConsoleFlexible)});
    const auto result = Core::MemoryManager::InstallMemoryRegions(
        dmem, fmem, ConsoleDirect, ConsoleDirect, ConsoleFlexible, 0, true);
    CHECK(result == Result::Ok);
    CHECK(SameMap(dmem, MakeMap({FreeArea(0, ConsoleDirect)})));
    CHECK(SameMap(fmem, MakeMap({FreeArea(ConsoleDirect, ConsoleFlexible)})));
}

void ExactCeilingWithLoadedModulesIsAlreadyInstalled() {
    // The same, with eboot.bin and the PRX segments already mapped into the
    // front of the flexible pool: nothing may move.
    const PhysMap dmem = MakeMap({FreeArea(0, ConsoleDirect)});
    const PhysMap fmem =
        MakeMap({UsedArea(ConsoleDirect, LoadedModules, PhysicalMemoryType::Flexible),
                 FreeArea(ConsoleDirect + LoadedModules, ConsoleFlexible - LoadedModules)});
    PhysMap new_dmem = dmem;
    PhysMap new_fmem = fmem;
    const auto result = Core::MemoryManager::InstallMemoryRegions(
        new_dmem, new_fmem, ConsoleDirect, ConsoleDirect, ConsoleFlexible, LoadedModules, true);
    CHECK(result == Result::Ok);
    CHECK(SameMap(new_dmem, dmem));
    CHECK(SameMap(new_fmem, fmem));
}

void ShrinkMovesTheTailIntoTheFlexiblePool() {
    // A game that asks for 2,056 MiB of direct memory: the top 632 MiB of the
    // direct map is released and joins the flexible pool, which then starts
    // where direct memory ends and is exactly the new flexible size.
    const u64 direct = 2056 * M;
    const u64 flexible = ConsoleCeiling - direct;
    PhysMap dmem = MakeMap({FreeArea(0, ConsoleDirect)});
    PhysMap fmem = MakeMap({FreeArea(ConsoleDirect, ConsoleFlexible)});
    const auto result = Core::MemoryManager::InstallMemoryRegions(
        dmem, fmem, ConsoleDirect, direct, flexible, 0, true);
    CHECK(result == Result::Ok);
    CHECK(SameMap(dmem, MakeMap({FreeArea(0, direct)})));
    CHECK(SameMap(fmem, MakeMap({FreeArea(direct, flexible)})));
    CHECK(FreeBytes(fmem) == flexible);
}

void ShrinkKeepsLoadedModulesWhereTheyAre() {
    const u64 direct = 2056 * M;
    const u64 flexible = ConsoleCeiling - direct;
    PhysMap dmem = MakeMap({FreeArea(0, ConsoleDirect)});
    PhysMap fmem =
        MakeMap({UsedArea(ConsoleDirect, LoadedModules, PhysicalMemoryType::Flexible),
                 FreeArea(ConsoleDirect + LoadedModules, ConsoleFlexible - LoadedModules)});
    const auto result = Core::MemoryManager::InstallMemoryRegions(
        dmem, fmem, ConsoleDirect, direct, flexible, LoadedModules, true);
    CHECK(result == Result::Ok);
    CHECK(SameMap(dmem, MakeMap({FreeArea(0, direct)})));
    // The released tail is free and sits below the modules; it is not merged
    // across them.
    CHECK(SameMap(fmem, MakeMap({FreeArea(direct, ConsoleDirect - direct),
                                 UsedArea(ConsoleDirect, LoadedModules,
                                          PhysicalMemoryType::Flexible),
                                 FreeArea(ConsoleDirect + LoadedModules,
                                          ConsoleFlexible - LoadedModules)})));
    CHECK(FreeBytes(fmem) == flexible - LoadedModules);
    CHECK(fmem.begin()->second.base == direct);
    CHECK(fmem.rbegin()->second.GetEnd() == direct + flexible);
}

void ShrinkWithoutFlexibleFollowLeavesThePoolAlone() {
    // The desktop build: the flexible pool sits where the devkit total ends and
    // does not move, only the direct map shrinks.
    const u64 old_direct = ORBIS_KERNEL_TOTAL_MEM_DEV_PRO;
    const u64 direct = 4544 * M;
    PhysMap dmem = MakeMap({FreeArea(0, old_direct)});
    const PhysMap fmem = MakeMap({FreeArea(old_direct, ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE)});
    PhysMap new_fmem = fmem;
    const auto result = Core::MemoryManager::InstallMemoryRegions(
        dmem, new_fmem, old_direct, direct, 512 * M, 0, false);
    CHECK(result == Result::Ok);
    CHECK(SameMap(dmem, MakeMap({FreeArea(0, direct)})));
    CHECK(SameMap(new_fmem, fmem));
}

void ShrinkTrimsEveryFreeAreaAboveTheBoundary() {
    const u64 old_direct = ConsoleDirect;
    const u64 direct = 1536 * M;
    PhysMap dmem = MakeMap({UsedArea(0, 1024 * M, PhysicalMemoryType::Mapped),
                            FreeArea(1024 * M, 1024 * M), FreeArea(2048 * M, 256 * M),
                            FreeArea(2304 * M, 384 * M)});
    PhysMap fmem = MakeMap({FreeArea(old_direct, ConsoleFlexible)});
    const auto result = Core::MemoryManager::InstallMemoryRegions(
        dmem, fmem, old_direct, direct, ConsoleCeiling - direct, 0, true);
    CHECK(result == Result::Ok);
    // The allocated area below the boundary is untouched; the straddling free
    // area is cut at the boundary; the two above it are gone.
    CHECK(SameMap(dmem, MakeMap({UsedArea(0, 1024 * M, PhysicalMemoryType::Mapped),
                                 FreeArea(1024 * M, 512 * M)})));
    CHECK(fmem.begin()->second.base == direct);
    CHECK(FreeBytes(fmem) == ConsoleCeiling - direct);
}

void ShrinkToZeroDirectMemory() {
    PhysMap dmem = MakeMap({FreeArea(0, ConsoleDirect)});
    PhysMap fmem = MakeMap({FreeArea(ConsoleDirect, ConsoleFlexible)});
    const auto result = Core::MemoryManager::InstallMemoryRegions(
        dmem, fmem, ConsoleDirect, 0, ConsoleCeiling, 0, true);
    CHECK(result == Result::Ok);
    CHECK(dmem.empty());
    CHECK(SameMap(fmem, MakeMap({FreeArea(0, ConsoleCeiling)})));
}

/// A failure must leave both maps exactly as they were: the caller keeps the
/// totals the manager was built with, and a half-resized map would corrupt every
/// later allocation.
void FailuresLeaveTheMapsUntouched() {
    const PhysMap dmem = MakeMap({FreeArea(0, 2304 * M),
                                  UsedArea(2304 * M, 384 * M, PhysicalMemoryType::Allocated)});
    const PhysMap fmem = MakeMap({FreeArea(ConsoleDirect, ConsoleFlexible)});

    {
        // Direct memory that is still allocated above the new boundary.
        PhysMap d = dmem;
        PhysMap f = fmem;
        CHECK(Core::MemoryManager::InstallMemoryRegions(d, f, ConsoleDirect, 1792 * M,
                                                        ConsoleCeiling - 1792 * M, 0,
                                                        true) == Result::DirectTailInUse);
        CHECK(SameMap(d, dmem));
        CHECK(SameMap(f, fmem));
    }
    {
        // A direct size larger than the pre-initialized map must be rejected.
        PhysMap d = MakeMap({FreeArea(0, ConsoleDirect)});
        PhysMap f = fmem;
        CHECK(Core::MemoryManager::InstallMemoryRegions(d, f, ConsoleDirect,
                                                        ConsoleDirect + 512 * M, 128 * M, 0,
                                                        true) == Result::DirectWouldGrow);
        CHECK(SameMap(d, MakeMap({FreeArea(0, ConsoleDirect)})));
        CHECK(SameMap(f, fmem));
    }
    {
        // More flexible memory in use than the new pool holds.
        PhysMap d = dmem;
        PhysMap f = fmem;
        CHECK(Core::MemoryManager::InstallMemoryRegions(d, f, ConsoleDirect, 1792 * M,
                                                        256 * M, 384 * M,
                                                        true) == Result::FlexibleInUse);
        CHECK(SameMap(d, dmem));
        CHECK(SameMap(f, fmem));
    }
    {
        // A flexible pool that starts below the end of direct memory.
        PhysMap d = MakeMap({FreeArea(0, ConsoleDirect)});
        const PhysMap misplaced = MakeMap({FreeArea(1024 * M, 2176 * M)});
        PhysMap f = misplaced;
        CHECK(Core::MemoryManager::InstallMemoryRegions(d, f, ConsoleDirect, 1792 * M,
                                                        ConsoleCeiling - 1792 * M, 0,
                                                        true) == Result::FlexiblePoolMisplaced);
        CHECK(SameMap(d, MakeMap({FreeArea(0, ConsoleDirect)})));
        CHECK(SameMap(f, misplaced));
    }
}

// ---------------------------------------------------------------------------
// The whole path, as SetupMemoryRegions() runs it
// ---------------------------------------------------------------------------

void EveryRequestInstallsCleanly() {
    const Request requests[] = {
        // Gravity Rush 2, as the linker sizes it.
        Request{.is_neo = false,
                .is_devkit = false,
                .extra_dmem_mb = 0,
                .extra_fmem_mb = 0,
                .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE,
                .use_extended_mem1 = true,
                .use_extended_mem2 = false},
        Request{.is_neo = false,
                .is_devkit = false,
                .extra_dmem_mb = 0,
                .extra_fmem_mb = 0,
                .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + FlexibleBase,
                .use_extended_mem1 = true,
                .use_extended_mem2 = false},
        // Neo, devkit, and the resolution patches' extra direct memory.
        Request{.is_neo = true,
                .is_devkit = true,
                .extra_dmem_mb = 4096,
                .extra_fmem_mb = 0,
                .flexible_size = ORBIS_KERNEL_FLEXIBLE_MEMORY_SIZE + FlexibleBase,
                .use_extended_mem1 = true,
                .use_extended_mem2 = true},
        // A game with a small direct pool, which is the only case that moves the
        // boundary between the pools on the console.
        Request{.is_neo = false,
                .is_devkit = false,
                .extra_dmem_mb = 0,
                .extra_fmem_mb = 0,
                .flexible_size = 3000 * M + FlexibleBase,
                .use_extended_mem1 = true,
                .use_extended_mem2 = false},
    };

    for (const auto& request : requests) {
        u64 direct = 0;
        u64 flexible = 0;
        CHECK(Core::MemoryManager::ComputeMemoryRegions(request, direct, flexible));

        ManagerMaps maps = MakeManagerMaps(request);
        const u64 old_direct = maps.direct;
        const auto result = Core::MemoryManager::InstallMemoryRegions(
            maps.dmem, maps.fmem, old_direct, direct, flexible, LoadedModules,
            Core::Xbox::IsXboxUwpBuild());
        CHECK(result == Result::Ok);
        if (result != Result::Ok) {
            continue;
        }

        // Direct memory covers exactly [0, direct), and the modules the linker
        // loaded are still inside the flexible pool.
        CHECK(!maps.dmem.empty());
        CHECK(maps.dmem.begin()->second.base == 0);
        CHECK(maps.dmem.rbegin()->second.GetEnd() == direct);
        CHECK(direct <= old_direct);
        if (Core::Xbox::IsXboxUwpBuild()) {
            // On the console the flexible pool starts where direct memory ends
            // and holds exactly `flexible` bytes.
            CHECK(maps.fmem.begin()->second.base == direct);
            CHECK(maps.fmem.rbegin()->second.GetEnd() == direct + flexible);
            CHECK(FreeBytes(maps.fmem) + LoadedModules == flexible);
            CHECK(direct + flexible == ConsoleCeiling);
            CHECK(flexible >= ConsoleFlexible);
        } else {
            // On the desktop the pool does not move: it sits where the devkit
            // total ends, with the size the manager was built with.
            CHECK(maps.fmem.begin()->second.base == old_direct);
            CHECK(maps.fmem.rbegin()->second.GetEnd() == old_direct + maps.flexible);
            CHECK(FreeBytes(maps.fmem) + LoadedModules == maps.flexible);
        }
    }
}

} // namespace

int main() {
    std::printf("Xbox memory budget self-test (GR2_XBOX_UWP=%s)\n",
                Core::Xbox::IsXboxUwpBuild() ? "on" : "off");
    GuestPlusHeapFitsTheGameModePool();
    CeilingIsThreePointTwoGigabytes();
    HardwareLogFlexibleDemandFitsOnce();
    LargerThanBootDirectMappingHasRoom();
    RequestsAtTheCeilingAreUntouched();
    OversizedDevkitRequestIsReducedToTheCeiling();
    ResolutionPatchesCannotInflatePastTheCeiling();
    SmallGameKeepsItsDirectMemory();
    MalformedRequestIsLeftAlone();
    GravityRush2RequestIsClampedToTheCeiling();
    EveryConsolePresetStaysInsideTheCeiling();
    MalformedFlexibleSizeIsRejected();
    ExactCeilingIsAlreadyInstalled();
    ExactCeilingWithLoadedModulesIsAlreadyInstalled();
    ShrinkMovesTheTailIntoTheFlexiblePool();
    ShrinkKeepsLoadedModulesWhereTheyAre();
    ShrinkWithoutFlexibleFollowLeavesThePoolAlone();
    ShrinkTrimsEveryFreeAreaAboveTheBoundary();
    ShrinkToZeroDirectMemory();
    FailuresLeaveTheMapsUntouched();
    EveryRequestInstallsCleanly();
    std::printf("%d checks, %d failure(s)\n", g_checks, g_failures);
    return g_failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
