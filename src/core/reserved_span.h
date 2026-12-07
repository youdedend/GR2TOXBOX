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

#include <cstddef>
#include <cstdint>

#include "common/types.h"

namespace Core {

/// A reserved address range, half-open: `[lower, upper)`.
struct ReservedSpan {
    u64 lower = 0;
    u64 upper = 0;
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

} // namespace Core
