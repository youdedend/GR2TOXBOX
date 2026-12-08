// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Host unit tests for Core::Xbox::DemandCommitTable (src/core/uwp_demand_commit.h).

#include <cstdint>
#include <cstdio>

#include "core/uwp_demand_commit.h"

namespace {

int g_checks = 0;
int g_failures = 0;

void Check(bool cond, const char* expr, int line) {
    ++g_checks;
    if (!cond) {
        std::fprintf(stderr, "FAIL line %d: %s\n", line, expr);
        ++g_failures;
    }
}

#define CHECK(expr) Check((expr), #expr, __LINE__)

constexpr std::uint32_t kNoAccess = 0x01;
constexpr std::uint32_t kReadOnly = 0x02;
constexpr std::uint32_t kReadWrite = 0x04;
constexpr std::uint64_t kChunk = Core::Xbox::DemandCommitChunkSize;

void TestBasicLookupAndClamping() {
    Core::Xbox::DemandCommitTable t;
    // Register a 2,984 MiB direct-memory region (Gravity Rush 2's 0xba8d0000 allocation).
    constexpr std::uint64_t base = 0x400000000ull;
    constexpr std::uint64_t size = 0xba8d0000ull;
    CHECK(t.Register(base, size, kReadWrite));
    CHECK(t.Count() == 1);

    std::uint64_t cb = 0, cs = 0;
    std::uint32_t prot = 0;

    // Below base: miss.
    CHECK(!t.LookupChunk(base - 1, cb, cs, prot));
    // At end: miss.
    CHECK(!t.LookupChunk(base + size, cb, cs, prot));

    // Inside middle: 64 KiB aligned chunk.
    CHECK(t.LookupChunk(base + 0x12345, cb, cs, prot));
    CHECK(cb == base + kChunk);
    CHECK(cs == kChunk);
    CHECK(prot == kReadWrite);

    // Non-64KiB-aligned region clamps chunk start and end strictly inside the region.
    constexpr std::uint64_t unaligned_base = 0x200001000ull;
    constexpr std::uint64_t unaligned_size = 0x22000ull;
    CHECK(t.Register(unaligned_base, unaligned_size, kReadOnly));
    CHECK(t.LookupChunk(unaligned_base + 0x500, cb, cs, prot));
    CHECK(cb == unaligned_base);
    CHECK(cb + cs == 0x200010000ull);
    CHECK(prot == kReadOnly);

    CHECK(t.LookupChunk(unaligned_base + unaligned_size - 1, cb, cs, prot));
    CHECK(cb == 0x200020000ull);
    CHECK(cb + cs == unaligned_base + unaligned_size);
    CHECK(prot == kReadOnly);
}

void TestSeriesSMappingPolicy() {
    using Core::Xbox::IsDemandCommitRange;
    CHECK(!IsDemandCommitRange(0x1b08000ull, 0x800000ull));
    CHECK(!IsDemandCommitRange(Core::Xbox::EarlyGuestBase - 1, 0x800000ull));
    CHECK(IsDemandCommitRange(Core::Xbox::EarlyGuestBase, 0x800000ull));
    CHECK(!IsDemandCommitRange(0x500000000ull, Core::Xbox::DemandCommitEagerThreshold));

    // Base and size pairs from the e21a7ae Series S boot, all below USER_MIN.
    struct Mapping { std::uint64_t base, size; };
    constexpr Mapping pools[] = {{0x200000000ull, 0x13a0c000ull},
                                 {0x240000000ull, 0x3df00000ull},
                                 {0x400000000ull, 0x03f00000ull},
                                 {0x500000000ull, 0xba8d0000ull}};
    Core::Xbox::DemandCommitTable table;
    for (const auto [base, size] : pools) {
        if (IsDemandCommitRange(base, size)) {
            CHECK(table.Register(base, size, kReadWrite));
        }
        std::uint64_t chunk_base = 0, chunk_size = 0;
        std::uint32_t prot = 0;
        CHECK(table.LookupChunk(base + 0x12345, chunk_base, chunk_size, prot));
        CHECK(chunk_base == base + kChunk && chunk_size == kChunk && prot == kReadWrite);
        CHECK(table.LookupChunk(base + size - 1, chunk_base, chunk_size, prot));
        CHECK(chunk_base + chunk_size == base + size);
        CHECK(!table.LookupChunk(base + size, chunk_base, chunk_size, prot));
    }
    CHECK(table.Count() == std::size(pools));
}

void TestSplitOnUnregister() {
    Core::Xbox::DemandCommitTable t;
    constexpr std::uint64_t base = 0x200000000ull;
    constexpr std::uint64_t size = 0x1000000ull; // 16 MiB
    CHECK(t.Register(base, size, kReadWrite));

    // Punch a 4 MiB hole in the middle.
    t.Unregister(base + 0x400000, 0x400000);
    CHECK(t.Count() == 2);

    std::uint64_t cb = 0, cs = 0;
    std::uint32_t prot = 0;
    CHECK(t.LookupChunk(base + 0x3fffff, cb, cs, prot));
    CHECK(!t.LookupChunk(base + 0x400000, cb, cs, prot));
    CHECK(!t.LookupChunk(base + 0x7fffff, cb, cs, prot));
    CHECK(t.LookupChunk(base + 0x800000, cb, cs, prot));

    // Trim head and tail across both remaining segments.
    t.Unregister(base, 0x200000);
    t.Unregister(base + 0xe00000, 0x200000);
    CHECK(!t.LookupChunk(base + 0x1fffff, cb, cs, prot));
    CHECK(t.LookupChunk(base + 0x200000, cb, cs, prot));
    CHECK(t.LookupChunk(base + 0xdfffff, cb, cs, prot));
    CHECK(!t.LookupChunk(base + 0xe00000, cb, cs, prot));

    // Remove everything.
    t.Unregister(base, size);
    CHECK(t.Count() == 0);
}

void TestUpdateProtectionAndCoalesce() {
    Core::Xbox::DemandCommitTable t;
    constexpr std::uint64_t base = 0x300000000ull;
    constexpr std::uint64_t size = 0x600000ull; // 6 MiB
    CHECK(t.Register(base, size, kReadWrite));

    // Protect middle 2 MiB to ReadOnly.
    t.UpdateProtection(base + 0x200000, 0x200000, kReadOnly);
    CHECK(t.Count() == 3);

    std::uint64_t cb = 0, cs = 0;
    std::uint32_t prot = 0;
    CHECK(t.LookupChunk(base + 0x100000, cb, cs, prot) && prot == kReadWrite);
    CHECK(t.LookupChunk(base + 0x300000, cb, cs, prot) && prot == kReadOnly);
    CHECK(t.LookupChunk(base + 0x500000, cb, cs, prot) && prot == kReadWrite);

    // Protect middle back to ReadWrite -> should coalesce back to 1 entry.
    t.UpdateProtection(base + 0x200000, 0x200000, kReadWrite);
    CHECK(t.Count() == 1);
    CHECK(t.LookupChunk(base + 0x300000, cb, cs, prot) && prot == kReadWrite);

    // Protect a slice to PAGE_NOACCESS -> lookup reports kNoAccess so VEH rejects it.
    t.UpdateProtection(base, 0x100000, kNoAccess);
    CHECK(t.LookupChunk(base + 0x1000, cb, cs, prot) && prot == kNoAccess);
}

void TestTableCapacityAndOverflow() {
    Core::Xbox::DemandCommitTable t;
    CHECK(!t.Register(0x100000, 0, kReadWrite));
    CHECK(!t.Register(UINT64_MAX - 0x100, 0x200, kReadWrite));

    for (std::size_t i = 0; i < Core::Xbox::DemandCommitTable::MaxEntries; ++i) {
        // Leave gaps so entries cannot coalesce.
        CHECK(t.Register(0x100000000ull + i * 0x200000ull, 0x100000ull, kReadWrite));
    }
    CHECK(t.Count() == Core::Xbox::DemandCommitTable::MaxEntries);
    // One more disjoint entry returns false cleanly without corrupting state.
    CHECK(!t.Register(0x500000000ull, 0x100000ull, kReadWrite));
    CHECK(t.Count() == Core::Xbox::DemandCommitTable::MaxEntries);
}

} // namespace

int main() {
    TestBasicLookupAndClamping();
    TestSeriesSMappingPolicy();
    TestSplitOnUnregister();
    TestUpdateProtectionAndCoalesce();
    TestTableCapacityAndOverflow();
    if (g_failures != 0) {
        std::fprintf(stderr, "%d / %d checks failed\n", g_failures, g_checks);
        return 1;
    }
    std::printf("xbox_demand_commit_test: %d / %d checks passed\n", g_checks, g_checks);
    return 0;
}
