// SPDX-License-Identifier: GPL-2.0-or-later
#include <array>
#include <cassert>
#include <cstddef>
#include <vector>

#include "core/file_sys/staged_read.h"

int main() {
    using Core::FileSys::ReadViaHostBuffer;
    std::array<std::uint8_t, 16 * 1024> scratch;
    // Exact request from the Series S boot trace, followed by short/failed reads.
    constexpr std::size_t request = 1673344;
    std::vector<std::uint8_t> dest(request + 1, 0xff);
    std::size_t done = 0;
    auto source = [&](void* buffer, std::uint64_t count) -> std::int64_t {
        assert(buffer == scratch.data() && count <= scratch.size());
        auto* out = static_cast<std::uint8_t*>(buffer);
        for (std::size_t i = 0; i < count; ++i) {
            out[i] = static_cast<std::uint8_t>((done + i) % 251);
        }
        done += count;
        return static_cast<std::int64_t>(count);
    };
    assert(ReadViaHostBuffer(dest.data(), request, scratch, source) == request);
    for (std::size_t i = 0; i < request; ++i) {
        assert(dest[i] == i % 251);
    }
    assert(dest.back() == 0xff);
    assert(ReadViaHostBuffer(dest.data(), request, scratch, [](auto, auto) { return 0; }) == 0);
    assert(ReadViaHostBuffer(dest.data(), request, scratch, [](auto, auto) { return -1; }) == -1);
    bool first = true;
    auto partial = [&](void* buffer, std::uint64_t count) -> std::int64_t {
        if (!first) {
            return -1;
        }
        first = false;
        return source(buffer, count);
    };
    assert(ReadViaHostBuffer(dest.data(), request, scratch, partial) == static_cast<std::int64_t>(scratch.size()));
}
