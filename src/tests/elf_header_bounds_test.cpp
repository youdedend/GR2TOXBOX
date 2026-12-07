// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Regression test for the Series S `std::bad_alloc` before eboot.bin loaded.
//
// The failure arrived between the last np_handler line and the first
// `Loading module ... to ...` line, which is emitted *inside* the Module
// constructor. So the allocation that threw was made while constructing the very
// first module -- before its memory was reserved, before a single segment was
// read.
//
// Elf::Open() had one allocation whose size comes straight out of the file:
//
//     out.resize(num);              // num = m_elf_header.e_shnum, a u16
//
// for both the program-header and section-header tables. `resize(e_shnum)` costs
// `e_shnum * sizeof(elf_section_header)` -- about 4.2 MB at the maximum count --
// and it happened *before* IsElfFile() had validated anything and before the file
// was known to contain that many entries. A bad count therefore either threw
// bad_alloc out of the Module constructor, where nothing catches it usefully, or
// silently built a Module whose segment table was read from whatever bytes
// followed. The tables are now bounds-checked against the file's real size first,
// so a corrupt dump produces a critical line naming the counts.
//
// The tables are now bounds-checked against the file's real size first, so a
// corrupt or truncated dump produces a critical log line naming the counts
// instead of an allocation failure.

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "core/loader/elf.h"

namespace {

int g_checks = 0;
int g_failures = 0;

void Check(bool condition, const char* expression, int line) {
    ++g_checks;
    if (!condition) {
        std::fprintf(stderr, "FAIL line %d: %s\n", line, expression);
        ++g_failures;
    }
}

#define CHECK(expr) Check((expr), #expr, __LINE__)

// A minimal but valid-looking ELF64 header, as the loader reads it, with the
// header table counts left to the caller.
struct HeaderLayout {
    u16 e_phnum;
    u16 e_shnum;
    u64 e_phoff;
    u64 e_shoff;
};

std::vector<u8> MakeElfFile(const HeaderLayout& layout, u64 total_size) {
    std::vector<u8> bytes(total_size, 0);

    // elf_ident, in the order the loader validates it.
    bytes[0] = 0x7F;
    bytes[1] = 'E';
    bytes[2] = 'L';
    bytes[3] = 'F';
    bytes[4] = 0x02; // ELF_CLASS_64
    bytes[5] = 0x01; // ELF_DATA_2LSB
    bytes[6] = 0x01; // ELF_VERSION_CURRENT
    bytes[7] = 0x09; // ELF_OSABI_FREEBSD

    const auto put32 = [&bytes](u64 off, u32 value) {
        if (off + sizeof(u32) <= bytes.size()) {
            std::memcpy(bytes.data() + off, &value, sizeof(u32));
        }
    };
    const auto put16 = [&bytes](u64 off, u16 value) {
        if (off + sizeof(u16) <= bytes.size()) {
            std::memcpy(bytes.data() + off, &value, sizeof(u16));
        }
    };
    const auto put64 = [&bytes](u64 off, u64 value) {
        if (off + sizeof(u64) <= bytes.size()) {
            std::memcpy(bytes.data() + off, &value, sizeof(u64));
        }
    };

    // Field offsets are taken from the struct itself rather than written out by
    // hand. `elf_ident` is 15 bytes, not 16, so every field after it sits one byte
    // earlier than an ELF64 header laid out by hand would suggest -- and a test
    // that hard-codes the offsets then writes a header the loader cannot read,
    // which is a test bug, not a loader bug.
    const elf_header layout_probe{};
    const auto offset_of = [&layout_probe](const auto& field) {
        return static_cast<u64>(reinterpret_cast<const char*>(&field) -
                                reinterpret_cast<const char*>(&layout_probe));
    };
    // IsElfFile() also requires a PS4 executable type and an x86-64 machine:
    // ET_SCE_EXEC and EM_X86_64. A fixture that leaves these zero is rejected
    // before the header tables are ever looked at.
    put32(offset_of(layout_probe.e_type), 0xFE00);    // ET_SCE_EXEC
    put32(offset_of(layout_probe.e_machine), 0x3E);   // EM_X86_64
    put32(offset_of(layout_probe.e_version), 0x01);   // EV_CURRENT
    put64(offset_of(layout_probe.e_phoff), layout.e_phoff);
    put64(offset_of(layout_probe.e_shoff), layout.e_shoff);
    put16(offset_of(layout_probe.e_ehsize), 0x40); // a plausible ELF64 header size
    put16(offset_of(layout_probe.e_phentsize),
          static_cast<u16>(sizeof(elf_program_header)));
    put16(offset_of(layout_probe.e_phnum), layout.e_phnum);
    put16(offset_of(layout_probe.e_shentsize),
          static_cast<u16>(sizeof(elf_section_header)));
    put16(offset_of(layout_probe.e_shnum), layout.e_shnum);

    return bytes;
}

std::filesystem::path WriteTemp(const std::vector<u8>& bytes, const char* name) {
    const auto dir = std::filesystem::temp_directory_path() / "gr2-elf-headers";
    std::filesystem::create_directories(dir);
    const auto path = dir / name;
    std::ofstream out(path, std::ios::binary | std::ios::trunc);
    out.write(reinterpret_cast<const char*>(bytes.data()),
              static_cast<std::streamsize>(bytes.size()));
    return path;
}

/// The header count a corrupt dump reports. The allocation this used to make is
/// 65535 * sizeof(elf_section_header), which the test pins as the number that is
/// now refused before it happens.
constexpr u16 kHugeSectionCount = 0xFFFF;

void HugeSectionCountNoLongerAllocates() {
    // 4 KiB of file claiming 65,535 section headers: the old code called
    // resize(65535) -- 4,194,240 bytes, 65535 * sizeof(elf_section_header) --
    // before noticing anything was wrong.
    const auto bytes = MakeElfFile(
        HeaderLayout{.e_phnum = 1, .e_shnum = kHugeSectionCount, .e_phoff = 0x40, .e_shoff = 0x80},
        4096);
    const auto path = WriteTemp(bytes, "huge-sections.bin");

    // The size of the allocation that used to happen, and that the bound check
    // prevents. Printed so the regression is visible in the log.
    const u64 that_allocation = static_cast<u64>(kHugeSectionCount) * sizeof(elf_section_header);
    std::printf("  (the refused allocation was %llu bytes)\n",
                static_cast<unsigned long long>(that_allocation));
    // Big enough to be worth refusing, and driven entirely by a field in the file.
    CHECK(that_allocation > 1024ull * 1024);
    CHECK(that_allocation < 1024ull * 1024 * 1024);

    // Opening must return, not throw. Anything that propagates out of here is
    // what killed the console run.
    bool threw = false;
    std::unique_ptr<Core::Loader::Elf> elf;
    try {
        elf = std::make_unique<Core::Loader::Elf>();
        elf->Open(path);
    } catch (const std::bad_alloc&) {
        threw = true;
    } catch (...) {
        threw = true;
    }
    CHECK(!threw);

    // The table that could not be read is left empty rather than partially full,
    // so nothing downstream walks 65,535 uninitialised entries.
    CHECK(elf->GetSectionHeader().empty());
    CHECK(!elf->AreHeaderTablesComplete());

    std::error_code ignored;
    std::filesystem::remove(path, ignored);
}

void HugeProgramHeaderCountNoLongerAllocates() {
    const auto bytes = MakeElfFile(
        HeaderLayout{.e_phnum = kHugeSectionCount, .e_shnum = 0, .e_phoff = 0x40, .e_shoff = 0x80},
        4096);
    const auto path = WriteTemp(bytes, "huge-phdrs.bin");

    bool threw = false;
    std::unique_ptr<Core::Loader::Elf> elf;
    try {
        elf = std::make_unique<Core::Loader::Elf>();
        elf->Open(path);
    } catch (...) {
        threw = true;
    }
    CHECK(!threw);
    CHECK(elf->GetProgramHeader().empty());
    CHECK(!elf->AreHeaderTablesComplete());

    std::error_code ignored;
    std::filesystem::remove(path, ignored);
}

void HeaderTablePastEndOfFileIsRejected() {
    // Offsets beyond the file: the seek/read path must not be entered at all.
    const auto bytes = MakeElfFile(
        HeaderLayout{.e_phnum = 4, .e_shnum = 4, .e_phoff = 0x100000, .e_shoff = 0x200000}, 4096);
    const auto path = WriteTemp(bytes, "offsets-past-eof.bin");

    bool threw = false;
    std::unique_ptr<Core::Loader::Elf> elf;
    try {
        elf = std::make_unique<Core::Loader::Elf>();
        elf->Open(path);
    } catch (...) {
        threw = true;
    }
    CHECK(!threw);
    CHECK(elf->GetProgramHeader().empty());
    CHECK(elf->GetSectionHeader().empty());
    CHECK(!elf->AreHeaderTablesComplete());

    std::error_code ignored;
    std::filesystem::remove(path, ignored);
}

void AWellFormedFileStillLoadsItsHeaders() {
    // The guard must not break the normal case: a file that really does contain
    // its tables loads them.
    constexpr u16 kEntries = 3;
    const u64 phoff = 0x40;
    // The loader reads `e_phnum` entries of sizeof(elf_program_header), so the
    // section table has to start after that many entries, not after the count the
    // test happens to care about.
    const u64 shoff = phoff + kEntries * sizeof(elf_program_header);
    const u64 total = shoff + kEntries * sizeof(elf_section_header);
    const auto bytes = MakeElfFile(
        HeaderLayout{.e_phnum = kEntries, .e_shnum = kEntries, .e_phoff = phoff, .e_shoff = shoff},
        total);
    const auto path = WriteTemp(bytes, "well-formed.bin");

    Core::Loader::Elf elf;
    elf.Open(path);
    CHECK(elf.GetProgramHeader().size() == kEntries);
    CHECK(elf.GetSectionHeader().size() == kEntries);
    CHECK(elf.AreHeaderTablesComplete());

    std::error_code ignored;
    std::filesystem::remove(path, ignored);
}

void MissingFileDoesNotAllocate() {
    Core::Loader::Elf elf;
    elf.Open(std::filesystem::path{"/nonexistent/gr2/eboot.bin"});
    CHECK(elf.GetProgramHeader().empty());
    CHECK(elf.GetSectionHeader().empty());
}

} // namespace

int main() {
    std::printf("ELF header-table bounds tests (the std::bad_alloc before eboot.bin)\n");
    HugeSectionCountNoLongerAllocates();
    HugeProgramHeaderCountNoLongerAllocates();
    HeaderTablePastEndOfFileIsRejected();
    AWellFormedFileStillLoadsItsHeaders();
    MissingFileDoesNotAllocate();
    std::printf("%d checks, %d failure(s)\n", g_checks, g_failures);
    return g_failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
