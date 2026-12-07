// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Link-only stand-ins for the parts of the process the ELF header-bounds test
// never reaches.
//
// The test opens real host files through HostFile and parses their headers. It
// never enters the zarchive backend, never registers a signal handler, and never
// touches the emulator core -- but `host_fs.cpp` and `io_file.cpp` reference them,
// and pulling the whole of those in just to parse a header would drag in SDL, the
// GPU backends and the settings singleton. Each definition here stands for code
// that is unreachable from the test, and none of them is a behavioural stand-in:
// if the test ever did reach one, the values it returns would make the test fail
// rather than pass.

#include <cctype>
#include <cstdlib>
#include <filesystem>
#include <optional>
#include <string>
#include <string_view>

#include "common/path_util.h"
#include "core/file_sys/ifile.h"
#include "core/signals.h"

namespace Core::FileSys {

/// host_fs.cpp asks for a guest inode when it opens a file. The test never cares
/// about inode identity, and a nullopt is the "no guest inode" answer.
std::optional<u32> GetGuestInode(const FileIdentity&) {
    return std::nullopt;
}

/// ifile.cpp dispatches through the game root; the test only uses HostFile.
std::optional<std::filesystem::path> ResolveGameRoot(const std::filesystem::path&) {
    return std::nullopt;
}

} // namespace Core::FileSys

namespace Common {

/// host_fs.cpp lowercases names for case-insensitive lookups. The test paths are
/// already lowercase, so this only has to be correct, not clever.
std::string ToLower(std::string_view text) {
    std::string lowered(text);
    for (auto& c : lowered) {
        c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    }
    return lowered;
}

} // namespace Common

namespace Common::FS {

/// io_file.cpp formats paths in its log messages.
std::string PathToUTF8String(const std::filesystem::path& path) {
    return path.string();
}

/// Never used by the test: it opens files by absolute host path.
const std::filesystem::path& GetUserPath(PathType) {
    static const std::filesystem::path empty{};
    return empty;
}

std::string GetUserPathString(PathType) {
    return {};
}

} // namespace Common::FS

namespace Core {

/// assert.cpp's failure path. Reaching it would mean the test already failed.
void SignalDispatch::RemoveHandlers() {}
SignalDispatch::SignalDispatch() = default;
SignalDispatch::~SignalDispatch() = default;

} // namespace Core

/// Referenced by the assert machinery in headers; only called when an assertion
/// fires, which for this test means a failure worth stopping on anyway.
[[noreturn]] void unreachable_impl() {
    std::abort();
}

/// assert.cpp's own body is not linked here -- it reaches the emulator
/// singleton and the signal handlers, neither of which exists in this test.
/// This is the same stopping point assert.cpp uses, without the teardown.
void assert_fail_impl() {
    std::abort();
}
