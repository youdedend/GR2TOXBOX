// SPDX-FileCopyrightText: Copyright 2026 shadPS4 Emulator Project
// SPDX-License-Identifier: GPL-2.0-or-later

#include <fstream>
#include <system_error>

#include "common/string_util.h"
#include "core/file_sys/backends/host_fs.h"
#include "core/file_sys/fs.h"

namespace Core::FileSys {

namespace {

FileStat MakeFileStat(const Common::FS::FileInfo& info, u32 inode) {
    return {
        .size = info.size,
        .inode = inode,
        .mtime_sec = info.mtime_sec,
        .mtime_nsec = info.mtime_nsec,
        .atime_sec = info.atime_sec,
        .atime_nsec = info.atime_nsec,
        .ctime_sec = info.ctime_sec,
        .ctime_nsec = info.ctime_nsec,
        .is_directory = info.is_directory,
    };
}

} // namespace

// Guest code expects POSIX sharing: opening a file already open for writing must not fail.
HostFile::HostFile(std::filesystem::path host_path, Common::FS::FileAccessMode mode, bool read_only)
    : m_path(std::move(host_path)), m_file(m_path, mode, Common::FS::FileType::BinaryFile,
                                           Common::FS::FileShareFlag::ShareReadWrite),
      m_read_only(read_only) {
    if (const auto info = m_file.GetInfo()) {
        m_inode = GetGuestInode(FileIdentity{.host = info->identity}).value_or(0);
    }
}

s64 HostFile::Read(void* dst, u64 size) {
    if (!m_file.IsOpen()) {
        return -1;
    }
    return static_cast<s64>(m_file.ReadRaw<u8>(dst, size));
}

s64 HostFile::Write(const void* src, u64 size) {
    if (!m_file.IsOpen() || m_read_only) {
        return -1;
    }
    return static_cast<s64>(m_file.WriteRaw<u8>(src, size));
}

bool HostFile::Seek(s64 offset, Common::FS::SeekOrigin origin) {
    if (!m_file.IsOpen()) {
        return false;
    }
    return m_file.Seek(offset, origin);
}

u64 HostFile::Tell() const {
    if (!m_file.IsOpen()) {
        return 0;
    }
    return static_cast<u64>(m_file.Tell());
}

u64 HostFile::Size() const {
    if (!m_file.IsOpen()) {
        return 0;
    }
    return m_file.GetSize();
}

bool HostFile::Flush() {
    if (!m_file.IsOpen()) {
        return false;
    }
    if (m_read_only) {
        return true;
    }
    return m_file.Commit();
}

bool HostFile::IsOpen() const {
    return m_file.IsOpen();
}

void HostFile::Stat(FileStat& out) {
    m_file.Flush();
    const auto info = m_file.GetInfo();
    out = info ? MakeFileStat(*info, m_inode) : FileStat{};
}

bool HostFile::Map(u8* addr, u64 size, u64 offset, u32 raw_prot, const FileMapContext& ctx) {
#if defined(GR2_XBOX_UWP)
    if (!m_file.IsOpen()) {
        return false;
    }
    ctx.map_anonymous(addr, size);
    const s64 saved_pos = m_file.Tell();
    u64 remaining = size;
    u8* dst = addr;
    if (m_file.Seek(static_cast<s64>(offset), Common::FS::SeekOrigin::SetOrigin)) {
        while (remaining > 0) {
            const size_t got = m_file.ReadRaw<u8>(dst, remaining);
            if (got == 0) {
                break;
            }
            dst += got;
            remaining -= got;
        }
    }
    if (remaining > 0) {
        std::memset(dst, 0, remaining);
    }
    if (saved_pos >= 0) {
        m_file.Seek(saved_pos, Common::FS::SeekOrigin::SetOrigin);
    }
    ctx.protect(addr, size, raw_prot);
    return true;
#else
    return IFile::Map(addr, size, offset, raw_prot, ctx);
#endif
}

HostDirectory::HostDirectory(const std::filesystem::path& root) : m_root(root) {
    Common::UwpFs::ListDirectory(m_root, m_entries);
}

bool HostDirectory::Next(DirEntry& out) {
    if (m_index >= m_entries.size()) {
        return false;
    }
    const auto& entry = m_entries[m_index++];
    out.name = entry.name;
    out.is_directory = entry.is_directory;
    out.size = entry.size;
    return true;
}

void HostDirectory::Rewind() {
    m_index = 0;
}

HostFsBackend::HostFsBackend(std::filesystem::path root, bool read_only)
    : m_root(std::move(root)), m_read_only(read_only) {}

std::filesystem::path HostFsBackend::Resolve(std::string_view rel_path) const {
    if (rel_path.empty()) {
        return m_root;
    }
    std::filesystem::path direct = m_root;
    direct /= rel_path;
    if constexpr (!NeedsCaseInsensitiveSearch) {
        return direct;
    } else {
        if (Common::UwpFs::Exists(direct)) {
            return direct;
        }
        return ResolveCaseInsensitive(rel_path).value_or(std::move(direct));
    }
}

std::optional<std::filesystem::path> HostFsBackend::ResolveCaseInsensitive(
    std::string_view rel_path) const {
    std::scoped_lock lk{m_case_cache_mutex};

    std::filesystem::path current = m_root;
    std::string prefix;

    for (const auto& part : std::filesystem::path(rel_path)) {
        const std::string part_str = part.string();
        if (part_str.empty() || part_str == ".") {
            continue;
        }
        if (!prefix.empty()) {
            prefix += '/';
        }
        prefix += Common::ToLower(part_str);

        if (const auto it = m_case_cache.find(prefix); it != m_case_cache.end()) {
            current = it->second;
            continue;
        }

        if (std::filesystem::path candidate = current / part_str;
            Common::UwpFs::Exists(candidate)) {
            current = std::move(candidate);
            m_case_cache.emplace(prefix, current);
            continue;
        }

        const std::string part_low = Common::ToLower(part_str);
        bool found = false;
        std::vector<Common::UwpFs::DirItem> items;
        if (Common::UwpFs::ListDirectory(current, items)) {
            for (const auto& item : items) {
                if (Common::ToLower(item.name) != part_low) {
                    continue;
                }
                current /= std::filesystem::u8path(item.name);
                m_case_cache.emplace(prefix, current);
                found = true;
                break;
            }
        }
        if (!found) {
            return std::nullopt;
        }
    }
    return current;
}

bool HostFsBackend::Exists(std::string_view rel_path) {
    return Common::UwpFs::Exists(Resolve(rel_path));
}

bool HostFsBackend::IsDirectory(std::string_view rel_path) {
    return Common::UwpFs::IsDirectory(Resolve(rel_path));
}

bool HostFsBackend::Stat(std::string_view rel_path, FileStat& out) {
    const auto info = Common::FS::GetFileInfo(Resolve(rel_path));
    if (!info) {
        return false;
    }
    const auto inode = GetGuestInode(FileIdentity{.host = info->identity});
    if (!inode) {
        return false;
    }
    out = MakeFileStat(*info, *inode);
    return true;
}

std::unique_ptr<IFile> HostFsBackend::Open(std::string_view rel_path,
                                           Common::FS::FileAccessMode mode) {
    const bool writable = mode != Common::FS::FileAccessMode::Read;
    if (writable && m_read_only) {
        return nullptr;
    }
    const auto path = Resolve(rel_path);
    if (mode != Common::FS::FileAccessMode::Create && !Common::UwpFs::IsRegularFile(path)) {
        return nullptr;
    }
    auto handle = std::make_unique<HostFile>(path, mode, m_read_only || !writable);
    if (!handle->IsOpen()) {
        return nullptr;
    }
    return handle;
}

std::unique_ptr<IDirectory> HostFsBackend::OpenDir(std::string_view rel_path) {
    const auto path = Resolve(rel_path);
    if (!Common::UwpFs::IsDirectory(path)) {
        return nullptr;
    }
    return std::make_unique<HostDirectory>(path);
}

std::optional<std::vector<u8>> HostFsBackend::ReadFile(std::string_view rel_path) const {
    const std::filesystem::path full_path = Resolve(rel_path);
    if (!Common::UwpFs::IsRegularFile(full_path)) {
        return std::nullopt;
    }

    Common::FS::IOFile in(full_path, Common::FS::FileAccessMode::Read,
                          Common::FS::FileType::BinaryFile,
                          Common::FS::FileShareFlag::ShareReadWrite);
    if (!in.IsOpen()) {
        return std::nullopt;
    }
    const u64 size = in.GetSize();
    std::vector<u8> data(static_cast<size_t>(size));
    if (size > 0 && in.ReadRaw<u8>(data.data(), size) != size) {
        return std::nullopt;
    }
    return data;
}

} // namespace Core::FileSys
