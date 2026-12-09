// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once

#include <algorithm>
#include <cstdint>
#include <cstring>
#include <span>

namespace Core::FileSys {

// A kernel-backed read cannot rely on the guest's user-mode demand-commit
// handler. Read into committed host storage, then copy in user mode so only
// pages actually written are faulted in. Preserve EOF and partial progress.
template <typename Reader>
std::int64_t ReadViaHostBuffer(void* destination, std::uint64_t size,
                               std::span<std::uint8_t> scratch, Reader read) {
    if (scratch.empty()) {
        return size == 0 ? 0 : -1;
    }
    auto* dst = static_cast<std::uint8_t*>(destination);
    std::uint64_t done = 0;
    while (done < size) {
        const auto request = std::min<std::uint64_t>(size - done, scratch.size());
        const auto got = read(scratch.data(), request);
        if (got < 0 || static_cast<std::uint64_t>(got) > request) {
            return done == 0 ? -1 : static_cast<std::int64_t>(done);
        }
        std::memcpy(dst + done, scratch.data(), static_cast<std::size_t>(got));
        done += static_cast<std::uint64_t>(got);
        if (static_cast<std::uint64_t>(got) < request) {
            break;
        }
    }
    return static_cast<std::int64_t>(done);
}

} // namespace Core::FileSys
