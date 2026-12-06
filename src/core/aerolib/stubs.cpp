// SPDX-FileCopyrightText: Copyright 2024-2026 shadPS4 Emulator Project
// SPDX-License-Identifier: GPL-2.0-or-later

#include <array>
#include <mutex>
#include <string>
#include <vector>

#include <xbyak/xbyak.h>

#include "common/logging/log.h"
#include "core/aerolib/aerolib.h"
#include "core/aerolib/stubs.h"
#include "core/uwp_wx.h"

namespace Core::AeroLib {

// Helper to provide stub implementations for missing functions
//
// This works by constructing a minimal trampoline for each new stub which then jumps to a common
// handler with its index provided as a parameter so nid info can be found

struct StubEntry {
    const NidEntry* nid = nullptr;
    std::string nid_unknown;
    // Where the stub lives once it is published: sealed execute-read memory.
    const u8* code = nullptr;
};

// A stub is `mov rdi, index; mov rax, CommonStub; jmp rax`, which is 22 bytes. The
// slots are 64 bytes so that every stub is 16-byte aligned.
constexpr size_t StubBytes = 64;
constexpr size_t MaxStubs = 512;

static std::vector<StubEntry> g_stub_entries;
static std::mutex g_stub_mutex;

// The arena every stub is published into. It is committed writable and never
// executable: each stub is written through Core::Wx::WriteCode, which opens the page,
// stores the bytes, flushes the instruction cache and seals the page again. No stub is
// ever writable and executable at once, and the allocator's own executable memory --
// which an AppContainer refuses -- is not used.
static u8* g_stub_arena = nullptr;

static u64 PS4_SYSV_ABI CommonStub(u64 index) {
    const auto& e = g_stub_entries[index];
    if (e.nid) {
        LOG_ERROR(Core, "Stub: {} (nid: {}) called, returning zero to {}", e.nid->name, e.nid->nid,
                  __builtin_return_address(0));
    } else {
        LOG_ERROR(Core, "Stub: Unknown (nid: {}) called, returning zero to {}", e.nid_unknown,
                  __builtin_return_address(0));
    }
    return 0;
}

u64 GetStub(const char* nid) {
    std::scoped_lock lock{g_stub_mutex};

    if (g_stub_entries.empty()) {
        g_stub_entries.reserve(500);
    }

    const u64 index = g_stub_entries.size();

    StubEntry e;
    if (const auto* entry = FindByNid(nid)) {
        if (auto const& it = std::ranges::find_if(
                g_stub_entries, [entry](StubEntry const& en) { return en.nid && en.nid == entry; });
            it != g_stub_entries.end()) {
            return reinterpret_cast<u64>(it->code);
        }
        e.nid = entry;
    } else {
        e.nid_unknown = nid;
    }

    if (index >= MaxStubs) {
        LOG_ERROR(Core, "Stub: no room for the stub of {} ({} stubs already published)", nid,
                  MaxStubs);
        return 0;
    }
    if (g_stub_arena == nullptr) {
        g_stub_arena =
            static_cast<u8*>(Core::Wx::AllocateWritableCode(StubBytes * MaxStubs));
    }
    if (g_stub_arena == nullptr) {
        LOG_ERROR(Core, "Stub: no memory for the stub of {}", nid);
        return 0;
    }

    // Generated into a buffer on the stack, then published through the W^X
    // transition: the arena's page is writable only while the bytes are stored.
    std::array<u8, StubBytes> bytes{};
    Xbyak::CodeGenerator code(StubBytes, bytes.data());
    code.mov(code.rdi, index);
    code.mov(code.rax, reinterpret_cast<u64>(&CommonStub));
    code.jmp(code.rax);
    code.ready();

    u8* const slot = g_stub_arena + index * StubBytes;
    if (!Core::Wx::WriteCode(slot, bytes.data(), code.getSize())) {
        LOG_ERROR(Core, "Stub: the host refused to publish the stub of {}", nid);
        return 0;
    }
    e.code = slot;

    g_stub_entries.push_back(std::move(e));
    return reinterpret_cast<u64>(g_stub_entries.back().code);
}

} // namespace Core::AeroLib
