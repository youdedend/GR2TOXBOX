// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include <cstdint>
namespace Core::Xbox {
inline constexpr std::uintptr_t EarlyGuestBase = 0x100000000ull;
inline constexpr std::uint64_t EarlyGuestBytes = 5ull << 30;
// Reserve an uncommitted, placeholder-free VA span before WinRT/SDL/D3D12 startup.
// AddressSpace adopts ownership in-place and commits/decommits sub-ranges via
// VirtualAllocFromApp(MEM_COMMIT) / VirtualFree(MEM_DECOMMIT).
bool ReserveEarlyGuestArena() noexcept;
void* TakeEarlyGuestArena() noexcept;
}
