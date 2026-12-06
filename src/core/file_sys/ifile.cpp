// SPDX-FileCopyrightText: Copyright 2026 shadPS4 Emulator Project
// SPDX-License-Identifier: GPL-2.0-or-later

#include <fstream>
#include <mutex>
#include <system_error>
#include <unordered_map>

#include "common/hash.h"
#include "common/logging/log.h"
#include "common/path_util.h"
#include "common/uwp_fs.h"
#include "core/file_sys/backends/host_fs.h"
#include "core/file_sys/backends/zarchive_fs.h"
#include "core/file_sys/fs.h"
#include "core/file_sys/ifile.h"

namespace Core::FileSys {

namespace {

struct FileIdentityHash {
    size_t operator()(const FileIdentity& id) const noexcept {
        u64 seed = static_cast<u64>(id.kind);
        seed = HashCombine(seed, id.host.device);
        seed = HashCombine(seed, id.host.file_hi);
        seed = HashCombine(seed, id.host.file_lo);
        seed = HashCombine(seed, static_cast<u64>(id.node));
        return static_cast<size_t>(seed);
    }
};

} // namespace

std::optional<u32> GetGuestInode(const FileIdentity& identity) {
    static std::mutex mutex;
    static std::unordered_map<FileIdentity, u32, FileIdentityHash> inodes;
    static u32 next_inode = 1;

    std::scoped_lock lk{mutex};
    if (const auto it = inodes.find(identity); it != inodes.end()) {
        return it->second;
    }
    if (next_inode == 0) {
        LOG_ERROR(Kernel_Fs, "Out of guest inode numbers");
        return std::nullopt;
    }
    const u32 inode = next_inode++;
    inodes.emplace(identity, inode);
    return inode;
}

bool IsZArchiveFile(const std::filesystem::path& path) {
    return path.extension() == ".zar" && Common::UwpFs::IsRegularFile(path);
}

std::filesystem::path StripZArchiveExtension(const std::filesystem::path& path) {
    if (path.extension() == ".zar") {
        std::filesystem::path stripped = path;
        stripped.replace_extension();
        return stripped;
    }
    return path;
}

std::unique_ptr<IBackend> OpenGameBackend(const std::filesystem::path& root) {
    const auto resolved = ResolveGameRoot(root);
    if (!resolved.has_value()) {
        return nullptr;
    }

    if (IsZArchiveFile(*resolved)) {
        auto backend = std::make_unique<ZArchiveBackend>(*resolved);
        if (!backend->IsOpen()) {
            return nullptr;
        }
        return backend;
    }

    return std::make_unique<HostFsBackend>(*resolved, true);
}

std::optional<std::vector<u8>> ReadGameFile(const std::filesystem::path& game_root,
                                            std::string_view rel_path) {
    const auto backend = OpenGameBackend(game_root);
    if (!backend) {
        return std::nullopt;
    }
    return backend->ReadFile(rel_path);
}

std::optional<std::filesystem::path> ResolveGameFilePath(const std::filesystem::path& game_root,
                                                         std::string_view rel_path) {
    const auto backend = OpenGameBackend(game_root);
    if (!backend) {
        return std::nullopt;
    }

    // Directory-backed: just hand back the real path if the file exists.
    if (const auto host_root = backend->RootHostPath()) {
        const std::filesystem::path full_path = *host_root / rel_path;
        if (Common::UwpFs::IsRegularFile(full_path)) {
            return full_path;
        }
        return std::nullopt;
    }

    const std::string archive_key =
        std::to_string(std::hash<std::string>{}(backend->RootPath().lexically_normal().string()));
    const std::filesystem::path cache_dir =
        Common::FS::GetUserPath(Common::FS::PathType::CacheDir) / "zar_meta" / archive_key;
    const std::filesystem::path dest = cache_dir / std::filesystem::path(rel_path);

    if (Common::UwpFs::IsRegularFile(dest)) {
        return dest;
    }

    const auto data = backend->ReadFile(rel_path);
    if (!data.has_value()) {
        return std::nullopt;
    }

    Common::UwpFs::CreateDirectories(dest.parent_path());

    Common::FS::IOFile out(dest, Common::FS::FileAccessMode::Create,
                           Common::FS::FileType::BinaryFile);
    if (!out.IsOpen()) {
        LOG_ERROR(Common_Filesystem, "Failed to open destination for archive extraction: {}",
                  dest.string());
        return std::nullopt;
    }
    if (!data->empty() && out.WriteRaw<u8>(data->data(), data->size()) != data->size()) {
        return std::nullopt;
    }
    return dest;
}

u64 GetGameRootSize(const std::filesystem::path& game_root) {
    if (IsZArchiveFile(game_root)) {
        return Common::UwpFs::FileSize(game_root);
    }

    if (!Common::UwpFs::IsDirectory(game_root)) {
        return 0ull;
    }

    return Common::FS::GetDirectorySize(game_root);
}

} // namespace Core::FileSys
