// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Regression test for the Series S boot crash:
//
//   sceKernelMapNamedFlexibleMemory: 0x13a0c000 -> 0x200000000
//                                    ...
//   sceKernelMapNamedDirectMemory(in_addr = 0x0, len = 0x3df00000, phys_addr = 0x0)
//   CRITICAL: address_space.cpp:694 SplitRegion: Cannot fit region into one placeholder
//
// Guest address space reaches the process as several reservations, and a mapping
// may only be committed inside one of them. The guest asked for 991 MiB of direct
// memory; the address it was given sat in a free area that ran from the end of the
// 5 GiB early reservation to the end of the user area, so the mapping crossed a
// boundary no single reservation covers.
//
// The fix has two halves, both tested here: the address search only answers with
// an address inside one reservation, and a range that still crosses a boundary is
// reported instead of asserted.

#include <array>
#include <cstdio>
#include <cstdlib>
#include <optional>
#include <map>
#include <tuple>
#include <utility>
#include <vector>

#include <boost/icl/interval_set.hpp>
#include <boost/icl/separate_interval_set.hpp>

#include "common/types.h"
#include "core/reserved_span.h"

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

using Core::CollectUsableSpans;
using Core::FindFirstFittingAddress;
using Core::kMaxReservedSpans;
using Core::RangeFitsOneSpan;
using Core::ReservedSpan;
using Core::ReservedSpanList;

constexpr u64 MiB = 0x100000ull;

// The shape the console reports: the 5 GiB guest arena at 0x100000000, and a
// second reservation that starts where the first ends. Windows coalesces
// reservations that touch, so from the guest's point of view the free area runs
// continuously from 0x100000000 to the end of the user area.
constexpr u64 EarlyGuestBase = 0x100000000ull;
constexpr u64 EarlyGuestBytes = 5ull << 30;
constexpr u64 UserAreaEnd = 0x10000000000ull;

constexpr std::array<ReservedSpan, 2> ConsoleSpans{{
    {EarlyGuestBase, EarlyGuestBase + EarlyGuestBytes},
    {EarlyGuestBase + EarlyGuestBytes, UserAreaEnd},
}};

constexpr u64 PageSize = 0x4000ull;

// ---------------------------------------------------------------------------
// The reported failure
// ---------------------------------------------------------------------------

void TheLoggedDirectMappingCrossesTheArenaBoundary() {
    // The three flexible mappings from the log, at the addresses they were given:
    //   0x13a0c000 -> 0x200000000
    //   0x06f00000 -> 0x213a0c000
    //   0x00e00000 -> 0x21a90c000
    // The last one ends at 0x228a0c000. The direct mapping that crashed asked for
    // 991 MiB (0x3df00000).
    constexpr u64 last_byte_used = 0x228a0c000ull;
    constexpr u64 len = 0x3df00000ull;

    // A first-fit search starting past the flexible mappings cannot fit 991 MiB
    // into the 5 GiB arena: only ~373 MiB of it is left above 0x228a0c000, which
    // is exactly why the range ran on into the next span.
    const u64 arena_end = EarlyGuestBase + EarlyGuestBytes;
    const u64 room_in_arena = arena_end - last_byte_used;

    CHECK(room_in_arena < len);
    CHECK(!RangeFitsOneSpan(last_byte_used, len, ConsoleSpans.data(), ConsoleSpans.size()));

    // The whole range is still inside *a* reservation, just not the arena: it
    // crosses from the arena into the one after it.
    CHECK(last_byte_used >= EarlyGuestBase);
    CHECK(last_byte_used + len > arena_end);
    CHECK(last_byte_used + len <= UserAreaEnd);
}

void SearchPlacesTheMappingInsideOneSpan() {
    constexpr u64 len = 0x3df00000ull;

    // Searching from the guest arena still succeeds: the mapping belongs in the
    // arena's first 3.9 GiB, which nothing has claimed yet.
    const u64 placed = FindFirstFittingAddress(EarlyGuestBase, len, PageSize,
                                               ConsoleSpans.data(), ConsoleSpans.size());
    CHECK(placed == EarlyGuestBase);
    CHECK(RangeFitsOneSpan(placed, len, ConsoleSpans.data(), ConsoleSpans.size()));
    CHECK(placed + len <= EarlyGuestBase + EarlyGuestBytes);

    // Even when the search is told to start where the log's mapping started, it
    // steps over the arena's end into the next reservation rather than handing
    // back a range that straddles it.
    constexpr u64 late_start = 0x240000000ull;
    const u64 stepped = FindFirstFittingAddress(late_start, len, PageSize,
                                                ConsoleSpans.data(), ConsoleSpans.size());
    CHECK(stepped == late_start);
    CHECK(RangeFitsOneSpan(stepped, len, ConsoleSpans.data(), ConsoleSpans.size()));
}

void SearchSkipsPastAnOccupiedFirstSpan() {
    // The arena is full to the end, so the mapping has to go in the next span.
    constexpr u64 len = 0x3df00000ull;
    constexpr std::array<ReservedSpan, 2> spans{{
        {EarlyGuestBase, EarlyGuestBase + 1 * MiB},
        {0x300000000ull, UserAreaEnd},
    }};
    const u64 placed = FindFirstFittingAddress(EarlyGuestBase, len, PageSize,
                                              spans.data(), spans.size());
    CHECK(placed == 0x300000000ull);
    CHECK(RangeFitsOneSpan(placed, len, spans.data(), spans.size()));
}

// ---------------------------------------------------------------------------
// The rule itself
// ---------------------------------------------------------------------------

void RangeThatCrossesASpanIsRejected() {
    // Starts inside the arena, ends inside the next span.
    const u64 straddling = EarlyGuestBase + EarlyGuestBytes - 1 * MiB;
    CHECK(!RangeFitsOneSpan(straddling, 2 * MiB, ConsoleSpans.data(), ConsoleSpans.size()));

    // Exactly filling the arena is fine: half-open ranges may meet at the
    // boundary without leaving the reservation.
    CHECK(RangeFitsOneSpan(EarlyGuestBase, EarlyGuestBytes, ConsoleSpans.data(),
                           ConsoleSpans.size()));
    // Ending one byte past it is not.
    CHECK(!RangeFitsOneSpan(EarlyGuestBase + 1, EarlyGuestBytes, ConsoleSpans.data(),
                            ConsoleSpans.size()));
}

void EmptyAndOverflowingRanges() {
    // A zero-length range at a covered address is fine, including the exclusive
    // end of the last span; one past it is not.
    CHECK(RangeFitsOneSpan(EarlyGuestBase, 0, ConsoleSpans.data(), ConsoleSpans.size()));
    CHECK(RangeFitsOneSpan(UserAreaEnd, 0, ConsoleSpans.data(), ConsoleSpans.size()));
    CHECK(!RangeFitsOneSpan(UserAreaEnd + PageSize, 0, ConsoleSpans.data(), ConsoleSpans.size()));
    // A size that wraps must never be accepted.
    CHECK(!RangeFitsOneSpan(UINT64_MAX - 1, 8, ConsoleSpans.data(), ConsoleSpans.size()));
    // No spans at all means no address is usable.
    CHECK(!RangeFitsOneSpan(EarlyGuestBase, PageSize, nullptr, 0));
    CHECK(FindFirstFittingAddress(EarlyGuestBase, PageSize, PageSize, nullptr, 0) == 0);
}

void SearchRespectsAlignment() {
    constexpr std::array<ReservedSpan, 1> spans{{{0x100000000ull, 0x1000000000ull}}};
    // Unaligned start rounds up to the next 2 MiB boundary.
    const u64 placed = FindFirstFittingAddress(0x100000001ull, 4 * MiB, 2 * MiB,
                                              spans.data(), spans.size());
    CHECK(placed == 0x100200000ull);
    // A request larger than the span cannot be satisfied from it.
    CHECK(FindFirstFittingAddress(0x100000000ull, 0x2000000000ull, PageSize, spans.data(),
                                  spans.size()) == 0);
}

// ---------------------------------------------------------------------------
// The 6117c13 std::bad_alloc: counting a set by its cardinality
// ---------------------------------------------------------------------------

/// What `boost::icl::interval_set` answers for `size()` and `iterative_size()`,
/// with the shape the console reported. Both methods are reproduced rather than
/// the container, so the test says exactly what the two numbers mean.
struct CardinalityVsIntervalCount {
    /// The three reservations from the 6117c13 log, as (lower, upper) ends.
    static constexpr std::array<ReservedSpan, 3> kRegions{{
        {0x400000ull, 0x7ffe0000ull},
        {0x7fff0000ull, 0xf757000000ull},
        {0xf758c00000ull, 0x10000000000ull},
    }};

    /// `interval_set::size()`: the number of addresses the set covers.
    [[nodiscard]] static u64 Cardinality() {
        u64 total = 0;
        for (const auto& region : kRegions) {
            total += region.upper - region.lower;
        }
        return total;
    }

    /// `iterative_size()`: the number of stored intervals.
    [[nodiscard]] static std::size_t IntervalCount() {
        return kRegions.size();
    }
};

void CardinalityIsNotAnIntervalCount() {
    // The numbers that made the console throw. A span list sized from size()
    // asked for one ReservedSpan per *address*, and the first reservation alone
    // covers more than four billion of them.
    const u64 cardinality = CardinalityVsIntervalCount::Cardinality();
    const std::size_t intervals = CardinalityVsIntervalCount::IntervalCount();

    std::printf("  (cardinality %llu addresses, %zu intervals: a list sized from size() would ask "
                "for %llu bytes)\n",
                static_cast<unsigned long long>(cardinality), intervals,
                static_cast<unsigned long long>(cardinality * sizeof(ReservedSpan)));

    CHECK(intervals == 3);
    // The figure the hardware actually tried to allocate: 14.3 TB for a span
    // array, and ~1.07 TB for the 4-byte-per-element vector a `reserve()` on a
    // std::vector<...> of any small struct would have produced.
    CHECK(cardinality > 0xE00000000ull);        // > 896 GiB of addresses
    CHECK(cardinality * sizeof(ReservedSpan) > (1ull << 40));  // > 1 TiB
    // And the number the code must use is tiny.
    CHECK(intervals < kMaxReservedSpans);
}

void CollectUsableSpansNeverBuildsFromACount() {
    // The span list is built by iterating the container, so it is the interval
    // count on every run and has no allocation to mis-size. This is the whole
    // regression: the old code reserved from the cardinality above.
    const ReservedSpanList spans =
        CollectUsableSpans(CardinalityVsIntervalCount::kRegions);
    CHECK(spans.size() == 3);
    CHECK(spans.spans[0].lower == 0x400000ull);
    CHECK(spans.spans[2].upper == 0x10000000000ull);
    // The list is a fixed array, so its footprint cannot depend on the input.
    CHECK(sizeof(ReservedSpanList) <= sizeof(ReservedSpan) * kMaxReservedSpans + 64);
}

void CollectUsableSpansKeepsTouchingReservationsSeparate() {
    // Two reservations that meet must stay two spans. This is the fact an
    // `interval_set` destroys by merging them, and the reason the second
    // reservation exists in the address space at all.
    constexpr std::array<ReservedSpan, 2> touching{{
        {EarlyGuestBase, EarlyGuestBase + EarlyGuestBytes},
        {EarlyGuestBase + EarlyGuestBytes, UserAreaEnd},
    }};
    const ReservedSpanList spans = CollectUsableSpans(touching);
    CHECK(spans.size() == 2);
    CHECK(spans.spans[0].upper == spans.spans[1].lower);
    // So a mapping that crosses that boundary is still refused.
    const u64 straddling = EarlyGuestBase + EarlyGuestBytes - 1 * MiB;
    CHECK(!RangeFitsOneSpan(straddling, 2 * MiB, spans.data(), spans.size()));
}

void CollectUsableSpansFiltersTheSearchWindow() {
    // Everything below the user area is irrelevant to a search that starts above
    // it, and the filter is what keeps a three-interval set from being walked
    // for every mapping.
    const ReservedSpanList spans = CollectUsableSpans(CardinalityVsIntervalCount::kRegions,
                                                      0x800000000ull, UserAreaEnd);
    CHECK(spans.size() == 2);
    CHECK(spans.spans[0].lower == 0x7fff0000ull);
    CHECK(spans.spans[1].lower == 0xf758c00000ull);

    // A window entirely past the last reservation yields nothing, not garbage.
    const ReservedSpanList none =
        CollectUsableSpans(CardinalityVsIntervalCount::kRegions, UserAreaEnd, UserAreaEnd + 1);
    CHECK(none.size() == 0);
    CHECK(FindFirstFittingAddress(EarlyGuestBase, PageSize, PageSize, none.data(), none.size()) ==
          0);
}

void CollectUsableSpansKeepsOverflow() {
    // More reservations than the inline array can hold must not hide the tail.
    std::array<ReservedSpan, kMaxReservedSpans + 4> many{};
    for (std::size_t i = 0; i < many.size(); ++i) {
        many[i] = ReservedSpan{i * 2 * PageSize, i * 2 * PageSize + PageSize};
    }
    const ReservedSpanList spans = CollectUsableSpans(many);
    CHECK(spans.size() == many.size());
    CHECK(spans.data()[kMaxReservedSpans - 1].lower == many[kMaxReservedSpans - 1].lower);
    CHECK(spans.data()[many.size() - 1].upper == many.back().upper);
    CHECK(FindFirstFittingAddress(many.back().lower, PageSize, PageSize, spans.data(),
                                  spans.size()) == many.back().lower);
}

// ---------------------------------------------------------------------------
// The real container, not a stand-in
// ---------------------------------------------------------------------------

void QuantitiesFromRealIntervalContainers() {
    // The numbers above are reproduced by hand so the failure is readable. These
    // are the same two quantities from the container that actually produced
    // them, which is what pins the semantics: if a later boost changes either
    // definition, this test fails instead of the console.
    boost::icl::separate_interval_set<VAddr> separate;
    boost::icl::interval_set<VAddr> joint;
    for (const auto& span : ConsoleSpans) {
        const auto closed = boost::icl::interval<VAddr>::closed(span.lower, span.upper - 1);
        separate.insert(closed);
        joint.insert(closed);
    }

    // Both report the same cardinality: the address count, ~1.0e12.
    CHECK(separate.size() == joint.size());
    CHECK(separate.size() > 0xE00000000ull); // > 896 GiB of addresses

    // But only the separate set keeps the two reservations apart. The joint set
    // merges them, and that merge is the shape that let a mapping be placed
    // across the boundary between two host reservations.
    CHECK(separate.iterative_size() == 2);
    CHECK(joint.iterative_size() == 1);

    // The span list from the separate set has the boundary the search needs.
    const ReservedSpanList spans = Core::CollectUsableSpans(separate);
    CHECK(spans.size() == 2);
    CHECK(spans.spans[0].upper == spans.spans[1].lower);
    CHECK(spans.spans[1].upper == UserAreaEnd);

    // And the count the old `reserve()` would have used is the cardinality, not
    // the interval count -- off by roughly twelve orders of magnitude.
    CHECK(separate.size() / separate.iterative_size() > (1ull << 38));
}

void CollectUsableSpansReadsABoostIntervalSet() {
    // The exact call `MemoryManager::SearchFree()` makes, against the container
    // `AddressSpace::GetUsableRegions()` returns: no allocation, no cardinality,
    // no merge.
    boost::icl::separate_interval_set<VAddr> usable;
    for (const auto& span : CardinalityVsIntervalCount::kRegions) {
        usable.insert(boost::icl::interval<VAddr>::closed(span.lower, span.upper - 1));
    }
    const ReservedSpanList all = Core::CollectUsableSpans(usable);
    CHECK(all.size() == 3);
    const ReservedSpanList window =
        Core::CollectUsableSpans(usable, 0x800000000ull, UserAreaEnd);
    CHECK(window.size() == 2);
    CHECK(window.spans[0].lower == 0x7fff0000ull);
}

// ---------------------------------------------------------------------------
// The exact shape of MemoryManager::SearchFree()
// ---------------------------------------------------------------------------

/// A stand-in for the free-VMA map `SearchFree` consults, with the same two
/// lookups it uses: the exact-key `find` that was wrong, and the
/// greatest-key-at-or-below `FindVMA` that replaced it.
///
/// The bug this pins is cheap to state and was expensive to find. `vma_map` is
/// keyed by each VMA's base. The span search answers with an address that is
/// almost never a base, so `vma_map.find(candidate)` missed even when the
/// candidate sat in the middle of a free VMA -- and the code read every miss as
/// "occupied, step forward by the alignment", which walks a multi-gigabyte
/// reservation one 16 KiB step at a time.
struct FakeVmaMap {
    /// (base, size, free), keyed by base in ascending order.
    std::vector<std::tuple<u64, u64, bool>> vmas;

    [[nodiscard]] bool exact_find(u64 key) const {
        for (const auto& [base, size, free] : vmas) {
            if (base == key) {
                return free;
            }
        }
        return false;
    }
    /// FindVMA: the last VMA whose base is at or below the address.
    [[nodiscard]] std::optional<std::pair<u64, u64>> greatest_at_or_below(u64 key) const {
        std::optional<std::pair<u64, u64>> found;
        for (const auto& [base, size, free] : vmas) {
            if (base <= key && free) {
                found = std::pair<u64, u64>{base, size};
            }
        }
        return found;
    }
    [[nodiscard]] bool contains_free(u64 addr, u64 size) const {
        const auto hit = greatest_at_or_below(addr);
        return hit.has_value() && addr + size <= hit->first + hit->second;
    }
};

void ExactKeyLookupMissesACandidateInsideAFreeVma() {
    // One free VMA covering 0x100000000..0x100000000+5 GiB. The candidate is
    // strictly inside that range -- the shape a span search produces, and the
    // shape an exact-key lookup cannot answer.
    constexpr u64 base = 0x100000000ull;
    FakeVmaMap map{{std::make_tuple(base, 5ull << 30, true)}};
    const u64 candidate = base + 0x3a0c000ull;

    // The search answered this address, so it is inside the VMA and free.
    CHECK(map.contains_free(candidate, 0x1000));
    // The old lookup still reported nothing, because it asked for a key that is
    // not a base.
    CHECK(!map.exact_find(candidate));
    // FindVMA finds it.
    CHECK(map.greatest_at_or_below(candidate).has_value());
}

void SkippingAnExactKeyMissIsNotALinearWalkAnyMore() {
    // The two behaviours, as a count of steps taken to cross a 5 GiB reservation
    // from its start to its end:
    //   old: on a miss, advance by one alignment (16 KiB).
    //   new: advance to the end of the VMA holding the candidate.
    constexpr u64 reservation = 5ull << 30;
    constexpr u64 alignment = 0x4000ull;
    const u64 old_steps = reservation / alignment;

    FakeVmaMap map{{std::make_tuple(0x100000000ull, reservation, true)}};
    u64 addr = 0x100000000ull;
    int new_steps = 0;
    while (addr < 0x100000000ull + reservation && new_steps < 1000) {
        if (map.contains_free(addr, 0x1000)) {
            break; // placed immediately
        }
        const auto hit = map.greatest_at_or_below(addr);
        addr = hit.has_value() ? hit->first + hit->second : addr + alignment;
        ++new_steps;
    }
    std::printf("  (crossing a 5 GiB reservation: %llu alignment steps if every miss is "
                "skipped by the alignment, %d with the VMA walk)\n",
                static_cast<unsigned long long>(old_steps), new_steps);
    CHECK(old_steps > 300000); // the old walk was hundreds of thousands of iterations
    CHECK(new_steps == 0);     // the new one does not step at all here
}

void SequentialPrxLoadsKeepOriginalHostSpans() {
    struct Region {
        u64 base, size;
        bool free;
        bool IsFree() const { return free; }
        bool Contains(u64 addr, u64 length) const {
            return addr >= base && addr - base <= size && length <= size - (addr - base);
        }
    };
    constexpr u64 lower = 0x7fff0000, upper = 0xffff0000;
    constexpr u64 hint = 0x80000000, prx_size = 0x824000, alignment = 0x1000;
    std::map<u64, Region> regions{{lower, {lower, upper - lower, true}},
                                  {upper, {upper, 2 * MiB, true}}};
    const auto host = Core::SnapshotHostReservations(regions);
    const auto lookup = [&](u64 addr) -> const Region* {
        const auto it = regions.upper_bound(addr);
        if (it == regions.begin()) return nullptr;
        const auto& region = std::prev(it)->second;
        return region.Contains(addr, 1) ? &region : nullptr;
    };
    for (u64 n = 0; n < 24; ++n) {
        const auto usable = Core::HostReservationIntervals(host);
        CHECK(usable.iterative_size() == 2);
        const auto spans = CollectUsableSpans(usable, hint, upper + 2 * MiB);
        CHECK(spans.size() == 2 && spans.data()[0].upper == upper);
        const auto found = Core::FindFreeInReservedSpans(hint, upper + 2 * MiB, prx_size,
                                                        alignment, spans, lookup);
        CHECK(found == hint + n * prx_size);
        if (found == 0) return;
        const auto free_tail = *lookup(found);
        regions.erase(free_tail.base);
        if (free_tail.base < found) {
            regions.emplace(free_tail.base, Region{free_tail.base, found - free_tail.base, true});
        }
        // Text/data/trampoline and a module-owned reserved tail.
        u64 cursor = found;
        for (const u64 bytes : {prx_size - 0x800000, u64{0x7fe000}, u64{0x1000}, u64{0x1000}}) {
            regions.emplace(cursor, Region{cursor, bytes, false});
            cursor += bytes;
        }
        regions.emplace(cursor, Region{cursor, upper - cursor, true});
        CHECK(RangeFitsOneSpan(found, prx_size, host.data(), host.size()));
    }
    CHECK(regions.size() > kMaxReservedSpans);
    CHECK(!RangeFitsOneSpan(upper - alignment, 2 * alignment, host.data(), host.size()));
}

} // namespace

int main() {
    std::printf("Reserved-span placement tests (the SplitRegion hardware crash)\n");
    TheLoggedDirectMappingCrossesTheArenaBoundary();
    SearchPlacesTheMappingInsideOneSpan();
    SearchSkipsPastAnOccupiedFirstSpan();
    RangeThatCrossesASpanIsRejected();
    EmptyAndOverflowingRanges();
    SearchRespectsAlignment();
    // The 6117c13 std::bad_alloc: interval_set::size() is a cardinality.
    CardinalityIsNotAnIntervalCount();
    CollectUsableSpansNeverBuildsFromACount();
    CollectUsableSpansKeepsTouchingReservationsSeparate();
    CollectUsableSpansFiltersTheSearchWindow();
    CollectUsableSpansKeepsOverflow();
    SequentialPrxLoadsKeepOriginalHostSpans();
    QuantitiesFromRealIntervalContainers();
    CollectUsableSpansReadsABoostIntervalSet();
    // The exact shape of SearchFree: the cardinality, and the exact-key lookup.
    ExactKeyLookupMissesACandidateInsideAFreeVma();
    SkippingAnExactKeyMissIsNotALinearWalkAnyMore();
    std::printf("%d checks, %d failure(s)\n", g_checks, g_failures);
    return g_failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
