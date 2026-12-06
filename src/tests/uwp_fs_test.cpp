// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include <cstdio>
#include <cstring>
#include <filesystem>
#include <string>
#include <vector>

#include "common/uwp_fs.h"

namespace {

#define EXPECT(cond, msg)                                                                          \
    do {                                                                                           \
        if (!(cond)) {                                                                             \
            std::fprintf(stderr, "FAIL [%s:%d]: %s\n", __FILE__, __LINE__, msg);                   \
            return 1;                                                                              \
        }                                                                                          \
    } while (0)

} // namespace

int main() {
    namespace UwpFs = Common::UwpFs;
    const auto base = std::filesystem::temp_directory_path() / "gr2_uwp_fs_test_dir";
    UwpFs::RemoveDirRecursively(base);

    const auto nested = base / "CUSA03694" / "sce_sys";
    EXPECT(UwpFs::CreateDirectories(nested), "CreateDirectories should create nested tree");
    EXPECT(UwpFs::IsDirectory(nested), "nested path should report IsDirectory");
    EXPECT(!UwpFs::IsRegularFile(nested), "directory should not report IsRegularFile");

    const auto sfo = nested / "param.sfo";
    std::FILE* out = UwpFs::OpenCFile(sfo, "wb");
    EXPECT(out != nullptr, "OpenCFile wb should succeed");
    const char payload[] = "GR2_PARAM_SFO_PAYLOAD";
    EXPECT(std::fwrite(payload, 1, sizeof(payload), out) == sizeof(payload), "fwrite payload");
    std::fclose(out);

    EXPECT(UwpFs::Exists(sfo), "param.sfo should exist");
    EXPECT(UwpFs::IsRegularFile(sfo), "param.sfo should report IsRegularFile");
    EXPECT(UwpFs::FileSize(sfo) == sizeof(payload), "FileSize should match written bytes");

    const auto copy_path = nested / "param_copy.sfo";
    EXPECT(UwpFs::CopyFileOverwrite(sfo, copy_path), "CopyFileOverwrite should succeed");
    EXPECT(UwpFs::FileSize(copy_path) == sizeof(payload), "copied file size should match");

    std::vector<UwpFs::DirItem> items;
    EXPECT(UwpFs::ListDirectory(nested, items), "ListDirectory should succeed");
    EXPECT(items.size() == 2, "ListDirectory should list both files");

    EXPECT(UwpFs::IsWritableDirectory(base), "base directory should be writable");
    const auto chosen = UwpFs::SelectWritableRoot({base / "userdata"}, base / "fallback");
    EXPECT(chosen == (base / "userdata"), "SelectWritableRoot should pick writable candidate");
    EXPECT(UwpFs::IsDirectory(chosen), "chosen writable root should exist");

    EXPECT(UwpFs::RemoveFile(copy_path), "RemoveFile should delete copy_path");
    EXPECT(!UwpFs::Exists(copy_path), "copy_path should no longer exist");
    EXPECT(UwpFs::RemoveDirRecursively(base), "RemoveDirRecursively should clean tree");
    EXPECT(!UwpFs::Exists(base), "base tree should be removed");

    std::printf("PASS: uwp_fs_test\n");
    return 0;
}
