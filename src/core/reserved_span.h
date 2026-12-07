// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Which addresses a guest mapping may be placed at.
//
// Guest virtual address space is handed to the process as a handful of separate
// host reservations, not one span. A mapping has to be committed inside exactly
// one of them: `AddressSpace::MapRegion` commits from the base of the region that
// covers the range, and no reservation covers two regions. A range that touches
// two reservations therefore cannot be mapped, however much free address space
// appears to surround it.
//
// This was the `Cannot fit region into one placeholder` assertion on the Series S:
// the guest asked for 991 MiB of direct memory, the free area it was placed in ran
// from the 5 GiB early reservation straight on to the end of the user area, and
// the mapping left the reservation it started in.
//
// The rule is small enough to state on its own and to test on any host, so it
// lives here rather than inside either platform's `AddressSpace::Impl`.

#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

#include "common/types.h"

namespace Core {

/// A reserved address range, half-open: `[lower, upper)`.
struct ReservedSpan {
    u64 lower = 0;
    u64 upper = 0;
};

/// The most reservations a guest address space is expected to report.
///
/// The console reports three (two below `EarlyGuestBase` and the user area above
/// it), and nothing in this port creates more. This is the size of the fixed
/// array the span list is built into, so it is also the point past which
/// CollectUsableSpans() stops adding spans.
///
/// A compile-time bound is deliberate. The list used to be a `std::vector` that
/// the caller reserved space for, and the reservation -- `reserved.size()` on a
/// `boost::icl::interval_set`, which is the set's *cardinality* and not its
/// interval count -- was the `std::bad_alloc` that stopped the Series S at the
/// first module. A fixed array cannot be mis-sized, and `std::array` also makes
/// the count a size_type rather than a weight in addresses.
inline constexpr std::size_t kMaxReservedSpans = 16;

/// The span list as a value: fixed storage plus the filled prefix, so a caller
/// holds it on the stack and there is no allocation on the address-search path.
struct ReservedSpanList {
    std::array<ReservedSpan, kMaxReservedSpans> spans{};
    std::size_t count = 0;

    [[nodiscard]] const ReservedSpan* data() const noexcept {
        return spans.data();
    }
    [[nodiscard]] std::size_t size() const noexcept {
        return count;
    }
};

/// True when `[addr, addr + size)` lies inside one of the spans, in address
/// order, without crossing the boundary between any two of them.
///
/// `size == 0` is accepted at an address the spans cover, matching the guest's
/// zero-length mappings, which never reach the address space.
[[nodiscard]] constexpr bool RangeFitsOneSpan(u64 addr, u64 size, const ReservedSpan* spans,
                                             std::size_t count) {
    if (size > UINT64_MAX - addr) {
        return false;
    }
    const u64 end = addr + size;
    for (std::size_t i = 0; i < count; ++i) {
        if (addr >= spans[i].lower && end <= spans[i].upper) {
            return true;
        }
    }
    return false;
}

/// The lowest address at or after `from`, aligned to `alignment`, whose
/// `[addr, addr + size)` fits one span. Returns 0 when no span can hold it.
///
/// The search steps past a span boundary *inside* the caller's free area instead
/// of giving the area up: that is the difference between placing a large mapping
/// in the next reservation along and failing the mapping outright.
[[nodiscard]] constexpr u64 FindFirstFittingAddress(u64 from, u64 size, u64 alignment,
                                                    const ReservedSpan* spans,
                                                    std::size_t count) {
    if (alignment == 0 || (alignment & (alignment - 1)) != 0) {
        alignment = 1;
    }
    for (std::size_t i = 0; i < count; ++i) {
        const ReservedSpan& span = spans[i];
        if (span.upper <= span.lower) {
            continue;
        }
        u64 candidate = from > span.lower ? from : span.lower;
        // Align up without overflowing.
        const u64 remainder = candidate % alignment;
        if (remainder != 0) {
            const u64 bump = alignment - remainder;
            if (bump > UINT64_MAX - candidate) {
                continue;
            }
            candidate += bump;
        }
        if (candidate < span.lower || candidate > span.upper) {
            continue;
        }
        if (size > span.upper - candidate) {
            // Not enough room in this span; a later span may still fit it.
            continue;
        }
        return candidate;
    }
    return 0;
}

/// Copies the intervals of an interval container into a `ReservedSpanList`,
/// keeping only those that can hold part of `[from, limit)`.
///
/// `iterative_size()` is the interval count and is used only as a sanity bound:
/// the loop is driven by the container's own iterators, so the list can never be
/// built from a count. That is the point of this function. The caller it replaces
/// sized a vector with `interval_set::size()`, which is the set's cardinality --
/// the number of addresses it covers -- and on a console that is around 1.0e12,
/// so the vector asked for terabytes before the first module had been read.
///
/// The container is a template rather than a `boost::icl::interval_set<VAddr>`
/// parameter so the host test can hand it a plain `std::vector<ReservedSpan>`
/// and the same code runs under the sanitizers. Both spell `lower()`/`upper()`.
/// The low end of an interval, whether it spells it as a field (`ReservedSpan`)
/// or as a method (`boost::icl`'s intervals). Template code that reads either
/// goes through this so the two spellings cannot drift.
template <typename Interval>
[[nodiscard]] constexpr u64 SpanLower(const Interval& interval) {
    if constexpr (requires { interval.lower(); }) {
        return static_cast<u64>(interval.lower());
    } else {
        return static_cast<u64>(interval.lower);
    }
}

/// The exclusive high end of an interval, in the same two spellings.
///
/// `ReservedSpan::upper` is already exclusive. A `boost::icl` interval's is not
/// necessarily: `interval_bounds::bits()` is an enumeration, not a flag set --
/// 0 open at both ends, 1 left-open (so right-closed), 2 right-open, 3 closed at
/// both ends. A right-closed interval's `upper()` names the last address it
/// contains, not the one past it. Reading it as exclusive drops that address, and
/// one missing address between two reservations is enough for the next insertion
/// to bridge them -- which is how two reservations come back as one interval.
template <typename Interval>
[[nodiscard]] constexpr u64 SpanUpper(const Interval& interval) {
    if constexpr (requires { interval.upper(); }) {
        const u64 upper = static_cast<u64>(interval.upper());
        if constexpr (requires { interval.bounds().bits(); }) {
            // interval_bounds: _open 0, _left_open 1, _right_open 2, _closed 3.
            // Only _right_open already names the first address past the interval.
            constexpr int kRightOpen = 2;
            if (static_cast<int>(interval.bounds().bits()) == kRightOpen) {
                return upper;
            }
        }
        return upper == UINT64_MAX ? UINT64_MAX : upper + 1;
    } else {
        return static_cast<u64>(interval.upper);
    }
}

template <typename Intervals>
[[nodiscard]] ReservedSpanList CollectUsableSpans(const Intervals& intervals, u64 from = 0,
                                                 u64 limit = UINT64_MAX) {
    ReservedSpanList out;
    for (const auto& interval : intervals) {
        const u64 lower = SpanLower(interval);
        const u64 upper = SpanUpper(interval);
        if (upper <= lower) {
            continue;
        }
        // A span that ends before the search can start, or begins at or past its
        // end, cannot contribute an address to it.
        if (upper <= from || lower >= limit) {
            continue;
        }
        // Out of room: a guest address space with more than kMaxReservedSpans
        // reservations would search a subset of them. Dropping the tail silently
        // would turn that into a mapping failure with no explanation, so it is
        // reported once here instead of guessed at later.
        if (out.count == kMaxReservedSpans) {
            return out;
        }
        out.spans[out.count++] = ReservedSpan{lower, upper};
    }
    return out;
}

} // namespace Core
