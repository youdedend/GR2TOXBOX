// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include "common/uwp_fs.h"

#include <cstring>
#include <system_error>

#if defined(GR2_XBOX_UWP)
#include <windows.h>
#include <fileapifromapp.h>
#include <fcntl.h>
#include <io.h>
#elif defined(_WIN32)
#include <windows.h>
#include <share.h>
#endif

namespace Common::UwpFs {

#if defined(GR2_XBOX_UWP)

namespace {

bool QueryAttributes(const std::filesystem::path& path, WIN32_FILE_ATTRIBUTE_DATA& out) noexcept {
    if (path.empty()) {
        return false;
    }
    const std::wstring wide = path.wstring();
    return GetFileAttributesExFromAppW(wide.c_str(), GetFileExInfoStandard, &out) != FALSE;
}

std::string WideToUtf8(const wchar_t* wide) noexcept {
    if (wide == nullptr || wide[0] == L'\0') {
        return {};
    }
    const int needed = WideCharToMultiByte(CP_UTF8, 0, wide, -1, nullptr, 0, nullptr, nullptr);
    if (needed <= 1) {
        return {};
    }
    std::string utf8(static_cast<size_t>(needed - 1), '\0');
    WideCharToMultiByte(CP_UTF8, 0, wide, -1, utf8.data(), needed, nullptr, nullptr);
    return utf8;
}

} // namespace

bool Exists(const std::filesystem::path& path) noexcept {
    WIN32_FILE_ATTRIBUTE_DATA fad{};
    return QueryAttributes(path, fad);
}

bool IsDirectory(const std::filesystem::path& path) noexcept {
    WIN32_FILE_ATTRIBUTE_DATA fad{};
    return QueryAttributes(path, fad) && (fad.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) != 0;
}

bool IsRegularFile(const std::filesystem::path& path) noexcept {
    WIN32_FILE_ATTRIBUTE_DATA fad{};
    return QueryAttributes(path, fad) && (fad.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) == 0;
}

u64 FileSize(const std::filesystem::path& path) noexcept {
    WIN32_FILE_ATTRIBUTE_DATA fad{};
    if (!QueryAttributes(path, fad) || (fad.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) != 0) {
        return 0;
    }
    return (static_cast<u64>(fad.nFileSizeHigh) << 32) | static_cast<u64>(fad.nFileSizeLow);
}

bool CreateDirectoryPath(const std::filesystem::path& path) noexcept {
    if (path.empty()) {
        return false;
    }
    if (IsDirectory(path)) {
        return true;
    }
    const std::wstring wide = path.wstring();
    if (CreateDirectoryFromAppW(wide.c_str(), nullptr) != FALSE) {
        return true;
    }
    return GetLastError() == ERROR_ALREADY_EXISTS && IsDirectory(path);
}

bool CreateDirectories(const std::filesystem::path& path) noexcept {
    if (path.empty()) {
        return false;
    }
    const std::filesystem::path normal = path.lexically_normal();
    if (IsDirectory(normal)) {
        return true;
    }
    // Try the leaf first. Walking from the drive root instead probes ancestors
    // above the package's LocalState (C:\Users, ...\Packages), which the UWP file
    // broker refuses with ERROR_ACCESS_DENIED even though LocalState itself is
    // writable -- so LocalState\userdata was never created and every child path
    // paid nine broker round-trips at boot. When the parent already exists, one
    // CreateDirectoryFromAppW creates the leaf without touching those ancestors.
    if (CreateDirectoryPath(normal)) {
        return true;
    }
    if (GetLastError() != ERROR_PATH_NOT_FOUND) {
        return false;
    }
    const std::filesystem::path parent = normal.parent_path();
    if (parent.empty() || parent == normal) {
        return false;
    }
    return CreateDirectories(parent) && CreateDirectoryPath(normal);
}

bool RemoveFile(const std::filesystem::path& path) noexcept {
    if (path.empty()) {
        return false;
    }
    const std::wstring wide = path.wstring();
    return DeleteFileFromAppW(wide.c_str()) != FALSE;
}

bool RemoveDirRecursively(const std::filesystem::path& path) noexcept {
    if (!Exists(path)) {
        return true;
    }
    if (!IsDirectory(path)) {
        return RemoveFile(path);
    }
    std::vector<DirItem> items;
    if (!ListDirectory(path, items)) {
        return false;
    }
    for (const auto& item : items) {
        const auto child = path / std::filesystem::u8path(item.name);
        if (item.is_directory) {
            if (!RemoveDirRecursively(child)) {
                return false;
            }
        } else if (!RemoveFile(child)) {
            return false;
        }
    }
    const std::wstring wide = path.wstring();
    return RemoveDirectoryFromAppW(wide.c_str()) != FALSE;
}

bool CopyFileOverwrite(const std::filesystem::path& from, const std::filesystem::path& to) noexcept {
    if (from.empty() || to.empty()) {
        return false;
    }
    const std::wstring wfrom = from.wstring();
    const std::wstring wto = to.wstring();
    return CopyFileFromAppW(wfrom.c_str(), wto.c_str(), FALSE) != FALSE;
}

bool ListDirectory(const std::filesystem::path& dir, std::vector<DirItem>& out) noexcept {
    out.clear();
    if (dir.empty()) {
        return false;
    }
    std::filesystem::path pattern = dir / L"*";
    const std::wstring wpattern = pattern.wstring();
    WIN32_FIND_DATAW ffd{};
    const HANDLE find = FindFirstFileExFromAppW(wpattern.c_str(), FindExInfoBasic, &ffd,
                                                FindExSearchNameMatch, nullptr, 0);
    if (find == INVALID_HANDLE_VALUE) {
        return GetLastError() == ERROR_FILE_NOT_FOUND && IsDirectory(dir);
    }
    do {
        if (std::wcscmp(ffd.cFileName, L".") == 0 || std::wcscmp(ffd.cFileName, L"..") == 0) {
            continue;
        }
        DirItem item{};
        item.name = WideToUtf8(ffd.cFileName);
        item.is_directory = (ffd.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) != 0;
        item.size = item.is_directory
                        ? 0
                        : ((static_cast<u64>(ffd.nFileSizeHigh) << 32) |
                           static_cast<u64>(ffd.nFileSizeLow));
        if (!item.name.empty()) {
            out.push_back(std::move(item));
        }
    } while (FindNextFileW(find, &ffd) != FALSE);
    FindClose(find);
    return true;
}

std::FILE* OpenCFile(const std::filesystem::path& path, const char* mode, bool share_read,
                     bool share_write) noexcept {
    if (path.empty() || mode == nullptr || mode[0] == '\0') {
        return nullptr;
    }
    const bool plus = std::strchr(mode, '+') != nullptr;
    const bool binary = std::strchr(mode, 'b') != nullptr;
    DWORD access = 0;
    DWORD disposition = OPEN_EXISTING;
    int osf_flags = binary ? 0 : _O_TEXT;

    switch (mode[0]) {
    case 'r':
        access = plus ? (GENERIC_READ | GENERIC_WRITE) : GENERIC_READ;
        disposition = OPEN_EXISTING;
        if (!plus) {
            osf_flags |= _O_RDONLY;
        }
        break;
    case 'w':
        access = plus ? (GENERIC_READ | GENERIC_WRITE) : GENERIC_WRITE;
        disposition = CREATE_ALWAYS;
        break;
    case 'a':
        access = plus ? (GENERIC_READ | GENERIC_WRITE) : GENERIC_WRITE;
        disposition = OPEN_ALWAYS;
        osf_flags |= _O_APPEND;
        break;
    default:
        return nullptr;
    }

    DWORD share = FILE_SHARE_DELETE;
    if (share_read) {
        share |= FILE_SHARE_READ;
    }
    if (share_write) {
        share |= FILE_SHARE_WRITE;
    }

    CREATEFILE2_EXTENDED_PARAMETERS extended{};
    extended.dwSize = sizeof(extended);
    extended.dwFileAttributes = FILE_ATTRIBUTE_NORMAL;
    extended.dwFileFlags = FILE_FLAG_SEQUENTIAL_SCAN;

    const std::wstring wide = path.wstring();
    const HANDLE handle = CreateFile2FromAppW(wide.c_str(), access, share, disposition, &extended);
    if (handle == INVALID_HANDLE_VALUE) {
        return nullptr;
    }
    if (mode[0] == 'a') {
        LARGE_INTEGER zero{};
        SetFilePointerEx(handle, zero, nullptr, FILE_END);
    }

    const int fd = _open_osfhandle(reinterpret_cast<intptr_t>(handle), osf_flags);
    if (fd == -1) {
        CloseHandle(handle);
        return nullptr;
    }
    std::FILE* stream = _fdopen(fd, mode);
    if (stream == nullptr) {
        _close(fd);
        return nullptr;
    }
    return stream;
}

bool IsWritableDirectory(const std::filesystem::path& dir) noexcept {
    if (!IsDirectory(dir) && !CreateDirectories(dir)) {
        return false;
    }
    const std::filesystem::path probe =
        dir / (L".gr2_write_probe_" + std::to_wstring(GetCurrentThreadId()));
    CREATEFILE2_EXTENDED_PARAMETERS extended{};
    extended.dwSize = sizeof(extended);
    extended.dwFileAttributes = FILE_ATTRIBUTE_TEMPORARY;
    const std::wstring wprobe = probe.wstring();
    const HANDLE handle = CreateFile2FromAppW(
        wprobe.c_str(), GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
        CREATE_ALWAYS, &extended);
    if (handle == INVALID_HANDLE_VALUE) {
        return false;
    }
    CloseHandle(handle);
    DeleteFileFromAppW(wprobe.c_str());
    return true;
}

#else // !defined(GR2_XBOX_UWP)

bool Exists(const std::filesystem::path& path) noexcept {
    std::error_code ec;
    return !path.empty() && std::filesystem::exists(path, ec) && !ec;
}

bool IsDirectory(const std::filesystem::path& path) noexcept {
    std::error_code ec;
    return !path.empty() && std::filesystem::is_directory(path, ec) && !ec;
}

bool IsRegularFile(const std::filesystem::path& path) noexcept {
    std::error_code ec;
    return !path.empty() && std::filesystem::is_regular_file(path, ec) && !ec;
}

u64 FileSize(const std::filesystem::path& path) noexcept {
    std::error_code ec;
    const auto sz = std::filesystem::file_size(path, ec);
    return ec ? 0 : static_cast<u64>(sz);
}

bool CreateDirectoryPath(const std::filesystem::path& path) noexcept {
    if (path.empty()) {
        return false;
    }
    std::error_code ec;
    if (std::filesystem::is_directory(path, ec)) {
        return true;
    }
    return std::filesystem::create_directory(path, ec) || std::filesystem::is_directory(path, ec);
}

bool CreateDirectories(const std::filesystem::path& path) noexcept {
    if (path.empty()) {
        return false;
    }
    std::error_code ec;
    if (std::filesystem::is_directory(path, ec)) {
        return true;
    }
    return std::filesystem::create_directories(path, ec) || std::filesystem::is_directory(path, ec);
}

bool RemoveFile(const std::filesystem::path& path) noexcept {
    std::error_code ec;
    return !path.empty() && std::filesystem::remove(path, ec);
}

bool RemoveDirRecursively(const std::filesystem::path& path) noexcept {
    std::error_code ec;
    std::filesystem::remove_all(path, ec);
    return !ec;
}

bool CopyFileOverwrite(const std::filesystem::path& from, const std::filesystem::path& to) noexcept {
    std::error_code ec;
    return std::filesystem::copy_file(from, to, std::filesystem::copy_options::overwrite_existing,
                                      ec) &&
           !ec;
}

bool ListDirectory(const std::filesystem::path& dir, std::vector<DirItem>& out) noexcept {
    out.clear();
    std::error_code ec;
    if (dir.empty() || !std::filesystem::is_directory(dir, ec)) {
        return false;
    }
    for (const auto& entry : std::filesystem::directory_iterator(dir, ec)) {
        if (ec) {
            return false;
        }
        std::error_code item_ec;
        DirItem item{};
        const auto u8name = entry.path().filename().u8string();
        item.name.assign(reinterpret_cast<const char*>(u8name.data()), u8name.size());
        item.is_directory = entry.is_directory(item_ec);
        item.size = item.is_directory ? 0 : static_cast<u64>(entry.file_size(item_ec));
        if (!item.name.empty()) {
            out.push_back(std::move(item));
        }
    }
    return true;
}

std::FILE* OpenCFile(const std::filesystem::path& path, const char* mode, bool share_read,
                     bool share_write) noexcept {
    if (path.empty() || mode == nullptr) {
        return nullptr;
    }
#if defined(_WIN32)
    std::wstring wmode;
    for (const char* p = mode; *p != '\0'; ++p) {
        wmode.push_back(static_cast<wchar_t>(*p));
    }
    int shflag = _SH_DENYNO;
    if (!share_read && !share_write) {
        shflag = _SH_DENYRW;
    } else if (!share_write) {
        shflag = _SH_DENYWR;
    } else if (!share_read) {
        shflag = _SH_DENYRD;
    }
    return _wfsopen(path.c_str(), wmode.c_str(), shflag);
#else
    (void)share_read;
    (void)share_write;
    return std::fopen(path.c_str(), mode);
#endif
}

bool IsWritableDirectory(const std::filesystem::path& dir) noexcept {
    if (!IsDirectory(dir) && !CreateDirectories(dir)) {
        return false;
    }
    const auto probe = dir / ".gr2_write_probe";
    std::FILE* f = OpenCFile(probe, "wb");
    if (f == nullptr) {
        return false;
    }
    std::fclose(f);
    RemoveFile(probe);
    return true;
}

#endif // defined(GR2_XBOX_UWP)

std::uint64_t DiskFreeSpace(const std::wstring& root) noexcept {
#if defined(GR2_XBOX_UWP) || defined(_WIN32)
    ULARGE_INTEGER free_bytes{};
    ULARGE_INTEGER total_bytes{};
    ULARGE_INTEGER total_free{};
    if (!GetDiskFreeSpaceExW(root.c_str(), &free_bytes, &total_bytes, &total_free)) {
        return 0;
    }
    return static_cast<std::uint64_t>(free_bytes.QuadPart);
#else
    (void)root;
    return 0;
#endif
}

std::uint64_t DiskTotalSpace(const std::wstring& root) noexcept {
#if defined(GR2_XBOX_UWP) || defined(_WIN32)
    ULARGE_INTEGER free_bytes{};
    ULARGE_INTEGER total_bytes{};
    ULARGE_INTEGER total_free{};
    if (!GetDiskFreeSpaceExW(root.c_str(), &free_bytes, &total_bytes, &total_free)) {
        return 0;
    }
    return static_cast<std::uint64_t>(total_bytes.QuadPart);
#else
    (void)root;
    return 0;
#endif
}

std::filesystem::path SelectWritableRoot(
    const std::vector<std::filesystem::path>& candidates,
    const std::filesystem::path& local_fallback) noexcept {
    for (const auto& candidate : candidates) {
        if (!candidate.empty() && IsWritableDirectory(candidate)) {
            return candidate;
        }
    }
    if (!local_fallback.empty()) {
        CreateDirectories(local_fallback);
    }
    return local_fallback;
}

} // namespace Common::UwpFs
