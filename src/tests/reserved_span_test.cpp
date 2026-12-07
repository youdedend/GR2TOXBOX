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

using Core::FindFirstFittingAddress;
using Core::RangeFitsOneSpan;
using Core::ReservedSpan;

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

} // namespace

int main() {
    std::printf("Reserved-span placement tests (the SplitRegion hardware crash)\n");
    TheLoggedDirectMappingCrossesTheArenaBoundary();
    SearchPlacesTheMappingInsideOneSpan();
    SearchSkipsPastAnOccupiedFirstSpan();
    RangeThatCrossesASpanIsRejected();
    EmptyAndOverflowingRanges();
    SearchRespectsAlignment();
    std::printf("%d checks, %d failure(s)\n", g_checks, g_failures);
    return g_failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
