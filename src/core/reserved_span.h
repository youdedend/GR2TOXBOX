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
#include <vector>

#include <boost/icl/separate_interval_set.hpp>

#include "common/types.h"

namespace Core {

/// A reserved address range, half-open: `[lower, upper)`.
struct ReservedSpan {
    u64 lower = 0;
    u64 upper = 0;
};

/// Capture the original host allocations before the guest can split the map.
template <typename RegionMap>
[[nodiscard]] std::vector<ReservedSpan> SnapshotHostReservations(const RegionMap& regions) {
    std::vector<ReservedSpan> spans;
    spans.reserve(regions.size()); // std::map entry count, not ICL cardinality
    for (const auto& [base, region] : regions) {
        if (region.size != 0) {
            spans.push_back({base, base + region.size});
        }
    }
    return spans;
}

/// Preserve boundaries even when two independent OS allocations touch.
[[nodiscard]] inline boost::icl::separate_interval_set<VAddr>
HostReservationIntervals(const std::vector<ReservedSpan>& spans) {
    boost::icl::separate_interval_set<VAddr> result;
    for (const auto& [lower, upper] : spans) {
        result.insert(boost::icl::interval<VAddr>::closed(lower, upper - 1));
    }
    return result;
}

/// Inline capacity: ordinary Xbox and desktop layouts stay on the stack.
/// Unusual layouts spill to heap storage instead of dropping valid reservations.
inline constexpr std::size_t kMaxReservedSpans = 64;

struct ReservedSpanList {
    std::array<ReservedSpan, kMaxReservedSpans> spans{};
    std::size_t count = 0;
    std::vector<ReservedSpan> overflow;

    void Append(ReservedSpan span) {
        if (count < spans.size()) {
            spans[count] = span;
        } else {
            if (overflow.empty()) {
                overflow.assign(spans.begin(), spans.end());
            }
            overflow.push_back(span);
        }
        ++count;
    }

    [[nodiscard]] const ReservedSpan* data() const noexcept {
        return overflow.empty() ? spans.data() : overflow.data();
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

/// Search candidate host spans, then consult the live guest VMA covering each
/// candidate. Skip occupied VMAs in one step instead of probing every page.
/// `lookup` returns a VMA pointer or nullptr. Zero means no fit.
template <typename Lookup>
[[nodiscard]] u64 FindFreeInReservedSpans(u64 from, u64 limit, u64 size, u64 alignment,
                                          const ReservedSpanList& spans, Lookup lookup) {
    while (true) {
        const u64 candidate = FindFirstFittingAddress(from, size, alignment, spans.data(),
                                                      spans.size());
        if (candidate == 0 || candidate >= limit || size > limit - candidate) {
            return 0;
        }
        const auto* vma = lookup(candidate);
        if (vma && vma->IsFree() && vma->Contains(candidate, size)) {
            return candidate;
        }
        const u64 next = vma ? vma->base + vma->size : candidate + alignment;
        if (next <= from) {
            return 0;
        }
        from = next;
    }
}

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
        out.Append({lower, upper});
    }
    return out;
}

} // namespace Core
