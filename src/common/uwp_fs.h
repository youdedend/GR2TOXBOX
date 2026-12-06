// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <cstdio>
#include <filesystem>
#include <string>
#include <vector>

#include "common/types.h"

namespace Common::UwpFs {

struct DirItem {
    std::string name;
    bool is_directory = false;
    u64 size = 0;
};

[[nodiscard]] bool Exists(const std::filesystem::path& path) noexcept;
[[nodiscard]] bool IsDirectory(const std::filesystem::path& path) noexcept;
[[nodiscard]] bool IsRegularFile(const std::filesystem::path& path) noexcept;
[[nodiscard]] u64 FileSize(const std::filesystem::path& path) noexcept;

bool CreateDirectoryPath(const std::filesystem::path& path) noexcept;
bool CreateDirectories(const std::filesystem::path& path) noexcept;
bool RemoveFile(const std::filesystem::path& path) noexcept;
bool RemoveDirRecursively(const std::filesystem::path& path) noexcept;
bool CopyFileOverwrite(const std::filesystem::path& from, const std::filesystem::path& to) noexcept;

/// Lists direct children of `dir` (excluding `.` and `..`).
/// On Xbox UWP this uses `FindFirstFileExFromAppW` + `FindNextFileW` rather than
/// `std::filesystem::directory_iterator` (which calls desktop `FindFirstFileExW`
/// and fails with `ERROR_ACCESS_DENIED` on USB drives under AppContainer).
bool ListDirectory(const std::filesystem::path& dir, std::vector<DirItem>& out) noexcept;

/// Opens a C `FILE*` stream. On Xbox UWP this opens a Win32 `HANDLE` through
/// `CreateFile2FromAppW` (`broadFileSystemAccess` + `removableStorage` brokered)
/// and bridges it via `_open_osfhandle` + `_fdopen` so arbitrary USB paths work
/// with standard `fread`/`fwrite`/`fseek`/`fclose`.
[[nodiscard]] std::FILE* OpenCFile(const std::filesystem::path& path, const char* mode,
                                   bool share_read = true, bool share_write = true) noexcept;

/// Probes whether `dir` is actually writable at runtime by creating and deleting
/// a tiny temporary file inside `dir`. Used to fall back cleanly to `LocalFolder`
/// when a removable volume is read-only or broker-restricted.
[[nodiscard]] bool IsWritableDirectory(const std::filesystem::path& dir) noexcept;

/// Selects the first existing, writable directory in `candidates` (creating leaf
/// directories if needed), falling back to `local_fallback`.
[[nodiscard]] std::filesystem::path SelectWritableRoot(
    const std::vector<std::filesystem::path>& candidates,
    const std::filesystem::path& local_fallback) noexcept;

} // namespace Common::UwpFs
