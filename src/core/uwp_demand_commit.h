// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>

#include "core/uwp_guest_arena.h"

namespace Core::Xbox {

/// Commit granularity for demand-committed guest regions (64 KiB).
/// Matches Windows allocation granularity and keeps fault traffic ~16x lower
/// than 4 KiB page commits while touching only the working set the game uses.
inline constexpr std::uint64_t DemandCommitChunkSize = 64ull * 1024ull;

/// Mappings at or below this threshold (4 MiB) commit eagerly so guest stacks,
/// TLS blocks, and small control buffers never take demand-commit faults.
inline constexpr std::uint64_t DemandCommitEagerThreshold = 4ull * 1024ull * 1024ull;

/// Xbox's large guest pools can be below the generic PS4 USER_MIN (64 GiB).
/// Keep low ELF/PRX mappings eager; file/execute/VEH checks are separate.
[[nodiscard]] constexpr bool IsDemandCommitRange(std::uint64_t base,
                                                  std::uint64_t size) noexcept {
    return base >= EarlyGuestBase && size > DemandCommitEagerThreshold;
}

/// Fixed-capacity, allocation-free table of demand-committed guest virtual
/// ranges. Designed to be queried from a Vectored Exception Handler under a
/// short spinlock (no heap allocations, no OS calls while locked).
class DemandCommitTable {
public:
    static constexpr std::size_t MaxEntries = 256;

    struct Entry {
        std::uint64_t base{};
        std::uint64_t size{};
        std::uint32_t prot{};

        [[nodiscard]] constexpr std::uint64_t End() const noexcept { return base + size; }
    };

    /// Registers [base, base + size) with target Win32 protection `prot`.
    /// Replaces any overlapping entries. Returns false if the table is full.
    bool Register(std::uint64_t base, std::uint64_t size, std::uint32_t prot) noexcept {
        if (size == 0 || base > UINT64_MAX - size) {
            return false;
        }
        Unregister(base, size);
        if (count_ >= MaxEntries) {
            return false;
        }
        std::size_t pos = LowerBound(base);
        // Shift right to insert at `pos`.
        for (std::size_t i = count_; i > pos; --i) {
            entries_[i] = entries_[i - 1];
        }
        entries_[pos] = Entry{base, size, prot};
        ++count_;
        CoalesceAround(pos);
        return true;
    }

    /// Removes [base, base + size) from the table, splitting any entry that
    /// strictly contains the removed range.
    void Unregister(std::uint64_t base, std::uint64_t size) noexcept {
        if (size == 0 || count_ == 0) {
            return;
        }
        const std::uint64_t end = (base > UINT64_MAX - size) ? UINT64_MAX : (base + size);
        std::size_t i = 0;
        while (i < count_) {
            Entry& e = entries_[i];
            if (e.End() <= base) {
                ++i;
                continue;
            }
            if (e.base >= end) {
                break;
            }
            if (e.base >= base && e.End() <= end) {
                // Fully covered: erase.
                EraseAt(i);
                continue;
            }
            if (e.base < base && e.End() > end) {
                // Split into left [e.base, base) and right [end, e.End()).
                const Entry right{end, e.End() - end, e.prot};
                e.size = base - e.base;
                if (count_ < MaxEntries) {
                    InsertAt(i + 1, right);
                }
                break;
            }
            if (e.base < base) {
                // Trim tail.
                e.size = base - e.base;
                ++i;
            } else {
                // Trim head.
                const std::uint64_t new_size = e.End() - end;
                e.base = end;
                e.size = new_size;
                ++i;
            }
        }
    }

    /// Updates the desired Win32 protection on the portion of [base, base + size)
    /// currently tracked in the table (splitting entries as needed). Does not
    /// register ranges that are not already tracked.
    void UpdateProtection(std::uint64_t base, std::uint64_t size, std::uint32_t new_prot) noexcept {
        if (size == 0 || count_ == 0) {
            return;
        }
        const std::uint64_t end = (base > UINT64_MAX - size) ? UINT64_MAX : (base + size);
        std::size_t i = 0;
        while (i < count_) {
            Entry& e = entries_[i];
            if (e.End() <= base) {
                ++i;
                continue;
            }
            if (e.base >= end) {
                break;
            }
            if (e.prot == new_prot) {
                ++i;
                continue;
            }
            const std::uint64_t ov_begin = std::max(e.base, base);
            const std::uint64_t ov_end = std::min(e.End(), end);
            const bool has_left = e.base < ov_begin;
            const bool has_right = ov_end < e.End();

            if (!has_left && !has_right) {
                e.prot = new_prot;
                CoalesceAround(i);
                ++i;
            } else if (has_left && has_right) {
                if (count_ + 2 > MaxEntries) {
                    // Preserve safety: keep existing entry rather than corrupting.
                    break;
                }
                const Entry mid{ov_begin, ov_end - ov_begin, new_prot};
                const Entry right{ov_end, e.End() - ov_end, e.prot};
                e.size = ov_begin - e.base;
                InsertAt(i + 1, mid);
                InsertAt(i + 2, right);
                i += 3;
            } else if (has_left) {
                if (count_ + 1 > MaxEntries) {
                    break;
                }
                const Entry right{ov_begin, ov_end - ov_begin, new_prot};
                e.size = ov_begin - e.base;
                InsertAt(i + 1, right);
                CoalesceAround(i + 1);
                i += 2;
            } else {
                if (count_ + 1 > MaxEntries) {
                    break;
                }
                const Entry right{ov_end, e.End() - ov_end, e.prot};
                e.size = ov_end - e.base;
                e.prot = new_prot;
                InsertAt(i + 1, right);
                CoalesceAround(i);
                i += 2;
            }
        }
    }

    /// Looks up `fault_addr` and computes the 64 KiB aligned commit chunk
    /// clamped strictly within the matching region.
    [[nodiscard]] bool LookupChunk(std::uint64_t fault_addr, std::uint64_t& chunk_base,
                                   std::uint64_t& chunk_size,
                                   std::uint32_t& out_prot) const noexcept {
        if (count_ == 0) {
            return false;
        }
        std::size_t lo = 0;
        std::size_t hi = count_;
        while (lo < hi) {
            const std::size_t mid = lo + (hi - lo) / 2;
            if (entries_[mid].End() <= fault_addr) {
                lo = mid + 1;
            } else {
                hi = mid;
            }
        }
        if (lo >= count_) {
            return false;
        }
        const Entry& e = entries_[lo];
        if (fault_addr < e.base || fault_addr >= e.End()) {
            return false;
        }
        const std::uint64_t aligned_start = fault_addr & ~(DemandCommitChunkSize - 1);
        const std::uint64_t clamped_start = std::max(aligned_start, e.base);
        const std::uint64_t aligned_end =
            (aligned_start > UINT64_MAX - DemandCommitChunkSize)
                ? UINT64_MAX
                : (aligned_start + DemandCommitChunkSize);
        const std::uint64_t clamped_end = std::min(aligned_end, e.End());
        if (clamped_end <= clamped_start) {
            return false;
        }
        chunk_base = clamped_start;
        chunk_size = clamped_end - clamped_start;
        out_prot = e.prot;
        return true;
    }

    [[nodiscard]] std::size_t Count() const noexcept { return count_; }
    void Clear() noexcept { count_ = 0; }

private:
    [[nodiscard]] std::size_t LowerBound(std::uint64_t base) const noexcept {
        std::size_t lo = 0;
        std::size_t hi = count_;
        while (lo < hi) {
            const std::size_t mid = lo + (hi - lo) / 2;
            if (entries_[mid].base < base) {
                lo = mid + 1;
            } else {
                hi = mid;
            }
        }
        return lo;
    }

    void EraseAt(std::size_t pos) noexcept {
        for (std::size_t i = pos; i + 1 < count_; ++i) {
            entries_[i] = entries_[i + 1];
        }
        --count_;
    }

    void InsertAt(std::size_t pos, const Entry& entry) noexcept {
        for (std::size_t i = count_; i > pos; --i) {
            entries_[i] = entries_[i - 1];
        }
        entries_[pos] = entry;
        ++count_;
    }

    void CoalesceAround(std::size_t pos) noexcept {
        if (pos + 1 < count_ && entries_[pos].End() == entries_[pos + 1].base &&
            entries_[pos].prot == entries_[pos + 1].prot) {
            entries_[pos].size += entries_[pos + 1].size;
            EraseAt(pos + 1);
        }
        if (pos > 0 && entries_[pos - 1].End() == entries_[pos].base &&
            entries_[pos - 1].prot == entries_[pos].prot) {
            entries_[pos - 1].size += entries_[pos].size;
            EraseAt(pos);
        }
    }

    std::array<Entry, MaxEntries> entries_{};
    std::size_t count_{0};
};

} // namespace Core::Xbox
