// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

/// Host regression test for the post-seal W^X write path.
///
/// The crash this pins down: the executable's code is sealed PAGE_EXECUTE_READ
/// when the module finishes loading, and the first hook then stored a five-byte
/// jump straight into it -- an access violation on a write to 0x0142ec00, the
/// frame graph's entry. Every writer of sealed code now goes through
/// Core::Wx, and this test proves it on the host with the real, unmodified
/// production files:
///
///   * a sealed page is r-x, and a direct store into it faults;
///   * Core::Wx::WriteCode and Gr2Port::Hooks install a hook into a sealed page
///     by flipping it RX -> RW -> write -> flush -> RX, never RWX;
///   * the patched function runs and reaches the observer;
///   * a data page written through WriteGuest stays writable -- it is not
///     turned into code.
///
/// The protections are read back from /proc/self/maps at every step, so the
/// "never writable and executable" claim is checked rather than asserted.

#include <array>
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <string>
#include <string_view>
#include <thread>

#include <signal.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>

#include <xbyak/xbyak.h>

#include "common/memory_patcher.h"
#include "core/uwp_wx.h"
#include "graphics/gr2port/hooks.h"

// The real definition lives in memory_patcher.cpp, which would drag the whole
// patcher and its XML/JSON dependencies into a test of the hook installer.
namespace MemoryPatcher {
uint64_t g_eboot_image_size = 0x10000;
}

namespace {

int passed = 0;
int failed = 0;

void Check(bool condition, const char* name) {
    if (!condition) {
        std::fprintf(stderr, "FAIL: %s\n", name);
        ++failed;
    } else {
        ++passed;
    }
}

constexpr std::size_t Page = 4096;

/// The permissions of the mapping that holds `address`, as /proc/self/maps
/// spells them: "r-xp" for sealed code, "rw-p" for writable memory.
std::string ProtectionOf(const void* address) {
    const auto target = reinterpret_cast<std::uintptr_t>(address);
    std::ifstream maps("/proc/self/maps");
    std::string line;
    while (std::getline(maps, line)) {
        const auto dash = line.find('-');
        const auto space = line.find(' ');
        if (dash == std::string::npos || space == std::string::npos) {
            continue;
        }
        const auto begin = std::strtoull(line.substr(0, dash).c_str(), nullptr, 16);
        const auto end = std::strtoull(line.substr(dash + 1, space - dash - 1).c_str(), nullptr, 16);
        if (target >= begin && target < end) {
            return line.substr(space + 1, 4);
        }
    }
    return {};
}

bool IsExecuteRead(const std::string& protection) {
    return protection.size() == 4 && protection[0] == 'r' && protection[1] == '-' &&
           protection[2] == 'x';
}

bool IsReadWrite(const std::string& protection) {
    return protection.size() == 4 && protection[0] == 'r' && protection[1] == 'w' &&
           protection[2] == '-';
}

bool IsWritableAndExecutable(const std::string& protection) {
    return protection.size() == 4 && protection[1] == 'w' && protection[2] == 'x';
}

/// True when a store to `address` faults. The store happens in a child process
/// whose own SIGSEGV handler reports the fault and exits, so neither the test
/// nor a sanitizer's handler is involved.
bool StoreFaults(void* address) {
    std::fflush(stdout);
    std::fflush(stderr);
    const pid_t child = fork();
    if (child < 0) {
        return false;
    }
    if (child == 0) {
        struct sigaction action {};
        action.sa_handler = [](int) { _exit(0); };
        sigemptyset(&action.sa_mask);
        sigaction(SIGSEGV, &action, nullptr);
        sigaction(SIGBUS, &action, nullptr);
        *static_cast<volatile unsigned char*>(address) = 0xcc;
        _exit(1);
    }
    int status = 0;
    if (waitpid(child, &status, 0) != child) {
        return false;
    }
    return WIFEXITED(status) && WEXITSTATUS(status) == 0;
}

void* MapWritable(std::size_t bytes) {
    void* memory = mmap(nullptr, bytes, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    return memory == MAP_FAILED ? nullptr : memory;
}

// A function whose first six bytes are the prologue every hook expects:
// push rbp; mov rbp, rsp; push r15 -- then the epilogue and a return.
constexpr std::array<unsigned char, 10> GuestFunction{
    0x55, 0x48, 0x89, 0xe5, 0x41, 0x57, // push rbp; mov rbp, rsp; push r15
    0x41, 0x5f,                         // pop r15
    0x5d,                               // pop rbp
    0xc3,                               // ret
};

std::atomic<int> g_observer_calls{0};
std::atomic<unsigned> g_observer_id{0};
std::atomic<unsigned long long> g_observer_rdi{0};

void PS4_SYSV_ABI OnEntry(u32 id, const Gr2Port::Hooks::Registers* registers, u64 frame_pointer) {
    (void)frame_pointer;
    g_observer_id.store(id);
    g_observer_rdi.store(registers->rdi);
    g_observer_calls.fetch_add(1);
}

/// Calls a guest function with a known rdi, the way the game calls it.
void CallWithRdi(void (*function)(), u64 rdi) {
    asm volatile("call *%0" : : "r"(function), "D"(rdi) : "rax", "rcx", "rdx", "rsi", "r8", "r9",
                 "r10", "r11", "memory");
}

struct Fixture {
    unsigned char* code{};  // A sealed guest code page.
    unsigned char* stub{};  // The host page the hook stubs are written to.
    VAddr module_base{};

    bool Setup() {
        code = static_cast<unsigned char*>(MapWritable(Page));
        stub = static_cast<unsigned char*>(Core::Wx::AllocateWritableCode(Page));
        if (code == nullptr || stub == nullptr) {
            return false;
        }
        std::memset(code, 0x90, Page);
        std::memcpy(code, GuestFunction.data(), GuestFunction.size());
        module_base = reinterpret_cast<VAddr>(code);
        return Core::Wx::SealExecutable(code, Page);
    }

    void TearDown() {
        if (code != nullptr) {
            munmap(code, Page);
        }
        if (stub != nullptr) {
            munmap(stub, Page);
        }
    }
};

void SealedPageRefusesADirectStore() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");
    Check(IsExecuteRead(ProtectionOf(fixture.code)), "the sealed page is execute-read");
    Check(StoreFaults(fixture.code), "a direct store into the sealed page faults");
    Check(Core::Wx::IsSealedCode(reinterpret_cast<u64>(fixture.code), Page),
          "the sealed page is recorded as sealed code");
    Check(!Core::Wx::IsSealedCode(reinterpret_cast<u64>(fixture.code) + Page, Page),
          "the page after it is not recorded as sealed code");
    fixture.TearDown();
}

void WriteCodeGoesThroughTheTransition() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");
    const std::array<unsigned char, 6> bytes{0x48, 0x31, 0xc0, 0x90, 0x90, 0x90};
    const auto before = Core::Wx::GetStats().write_code_count;
    Check(Core::Wx::WriteCode(fixture.code, bytes.data(), bytes.size()),
          "WriteCode into the sealed page succeeds");
    Check(std::memcmp(fixture.code, bytes.data(), bytes.size()) == 0,
          "WriteCode wrote the bytes");
    Check(IsExecuteRead(ProtectionOf(fixture.code)), "WriteCode sealed the page again");
    Check(Core::Wx::GetStats().write_code_count == before + 1, "WriteCode is counted");

    // The window itself: read-write while it is open, execute-read once closed,
    // and never both.
    Check(Core::Wx::OpenForPatch(fixture.code, 16), "the sealed page opens for patching");
    const std::string open_protection = ProtectionOf(fixture.code);
    Check(IsReadWrite(open_protection), "an open page is writable and not executable");
    Check(!IsWritableAndExecutable(open_protection), "an open page is never writable and executable");
    Check(Core::Wx::IsInPatchWindow(reinterpret_cast<u64>(fixture.code)),
          "an open page is inside a patch window");
    Check(Core::Wx::CloseAfterPatch(fixture.code, 16), "the open page closes");
    Check(IsExecuteRead(ProtectionOf(fixture.code)), "a closed page is execute-read again");
    Check(!Core::Wx::IsInPatchWindow(reinterpret_cast<u64>(fixture.code)),
          "a closed page is outside every patch window");
    fixture.TearDown();
}

void ResalingAPatchedPageTakesNoNewRange() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");
    const auto before = Core::Wx::GetStats().sealed_ranges;
    // Every hook and every lazy patch seals its page again afterwards.
    for (int i = 0; i < 8; i++) {
        const unsigned char nop = 0x90;
        Check(Core::Wx::WriteCode(fixture.code + i, &nop, 1), "a byte of the sealed page is patched");
    }
    const auto after = Core::Wx::GetStats().sealed_ranges;
    Check(after == before, "re-sealing a patched page records no new range");
    Check(Core::Wx::GetStats().seal_count >= before + 8, "each seal is still counted");
    fixture.TearDown();
}

void AFaultOutsideEveryWindowIsNotRetried() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");
    // A fetch from a data page, a null call: no window covers it, so the handler must
    // go on to handle the fault instead of retrying it for ever.
    Check(!Core::Wx::WaitForPatchWindow(reinterpret_cast<u64>(fixture.code), 100),
          "a fault outside every patch window is not retried");
    Check(!Core::Wx::WaitForPatchWindow(0, 100), "a fault at null is not retried");
    fixture.TearDown();
}

void AFaultInsideAWindowIsRetriedOnceItCloses() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");
    const auto address = reinterpret_cast<u64>(fixture.code);

    // A window that stays open past the timeout is not waited for.
    Check(Core::Wx::OpenForPatch(fixture.code, 16), "the sealed page opens for patching");
    Check(!Core::Wx::WaitForPatchWindow(address, 20),
          "a window that does not close in time is not retried");
    Check(Core::Wx::CloseAfterPatch(fixture.code, 16), "the open page closes");

    // A window that closes while another thread waits on it is.
    std::atomic<bool> waited{false};
    std::thread faulting{[&] { waited.store(Core::Wx::WaitForPatchWindow(address, 5000)); }};
    Check(Core::Wx::OpenForPatch(fixture.code, 16), "the sealed page opens again");
    std::this_thread::sleep_for(std::chrono::milliseconds{20});
    Check(Core::Wx::CloseAfterPatch(fixture.code, 16), "the page closes while a thread waits");
    faulting.join();
    Check(waited.load(), "a fault inside a closing window is retried");
    Check(IsExecuteRead(ProtectionOf(fixture.code)), "the page is execute-read once the window closed");
    fixture.TearDown();
}

void PatchScopeSealsWhenTheWriterThrows() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");
    bool threw = false;
    try {
        Core::Wx::PatchScope scope{fixture.code, 16};
        if (!scope.opened()) {
            Check(false, "the scope opens the sealed page");
            return;
        }
        throw 1;
    } catch (int) {
        threw = true;
    }
    Check(threw, "the writer threw inside the scope");
    Check(IsExecuteRead(ProtectionOf(fixture.code)), "the scope sealed the page on the way out");
    Check(!Core::Wx::IsInPatchWindow(reinterpret_cast<u64>(fixture.code)),
          "the scope closed its patch window");
    fixture.TearDown();
}

void WriteGuestKeepsDataWritable() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");
    // Sealed code goes through the transition.
    const unsigned char patch = 0x90;
    Check(Core::Wx::WriteGuest(fixture.code, &patch, 1), "WriteGuest writes sealed code");
    Check(fixture.code[0] == 0x90, "WriteGuest wrote the byte");
    Check(IsExecuteRead(ProtectionOf(fixture.code)), "WriteGuest kept the code sealed");

    // Writable data is written in place and stays writable: turning a data
    // page into execute-read would break every later store to it.
    unsigned char* data = static_cast<unsigned char*>(MapWritable(Page));
    Check(data != nullptr, "a data page is mapped");
    const unsigned char value = 0x5a;
    Check(Core::Wx::WriteGuest(data, &value, 1), "WriteGuest writes data");
    Check(data[0] == 0x5a, "WriteGuest wrote the data byte");
    Check(IsReadWrite(ProtectionOf(data)), "a data page stays writable after WriteGuest");
    Check(!Core::Wx::IsSealedCode(reinterpret_cast<u64>(data), Page),
          "a data page is not recorded as sealed code");
    munmap(data, Page);
    fixture.TearDown();
}

void HookInstallsIntoSealedCode() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");

    Xbyak::CodeGenerator generator(Page, fixture.stub);
    const Gr2Port::Hooks::Entry entry{0x400000, 6, Gr2Port::Hooks::FramePrologue};
    const auto result =
        Gr2Port::Hooks::ObserveEntry(fixture.module_base, entry, generator, Page, &OnEntry, 7);
    Check(result == Gr2Port::Hooks::Result::Hooked,
          "the entry hook installs into the sealed page");
    Check(fixture.code[0] == 0xe9, "the entry now starts with a near jump");
    Check(fixture.code[5] == 0xcc, "the covered byte past the jump is filled");
    Check(IsExecuteRead(ProtectionOf(fixture.code)),
          "the hooked entry is sealed again after the write");
    Check(IsReadWrite(ProtectionOf(fixture.stub)),
          "the stub page is still writable while the stubs are written");

    // The game fetches from the stubs as soon as it runs, so the stub page is
    // sealed before anything jumps into it.
    Check(Core::Wx::SealExecutable(fixture.stub, Page), "the stub page is sealed");
    Check(IsExecuteRead(ProtectionOf(fixture.stub)), "the stub page is execute-read");

    // The hooked function runs: the stub calls the observer with the caller's
    // registers, replays the covered prologue and returns.
    g_observer_calls.store(0);
    g_observer_id.store(0);
    g_observer_rdi.store(0);
    using GuestFunctionPointer = void (*)();
    CallWithRdi(reinterpret_cast<GuestFunctionPointer>(fixture.code), 0x1234);
    Check(g_observer_calls.load() == 1, "the hooked function reached the observer once");
    Check(g_observer_id.load() == 7, "the observer received the hook's id");
    Check(g_observer_rdi.load() == 0x1234, "the observer saw the caller's rdi");
    fixture.TearDown();
}

void ReturnAndSetReturningWriteThroughTheTransition() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");
    // The page is sealed, so even the test's own setup goes through the helper.
    const unsigned char prologue = 0x55;
    Check(Core::Wx::WriteCode(fixture.code + 0x100, &prologue, 1),
          "the entry to patch is written into the sealed page");
    const Gr2Port::Hooks::Entry entry{0x400100, 1, {0x55}};
    Check(Gr2Port::Hooks::Return(fixture.module_base, entry) == Gr2Port::Hooks::Result::Hooked,
          "Return patches a sealed entry");
    Check(fixture.code[0x100] == 0xc3, "Return wrote the return opcode");
    Check(IsExecuteRead(ProtectionOf(fixture.code)), "Return sealed the page again");
    Check(Gr2Port::Hooks::SetReturning(fixture.module_base, entry, false) ==
              Gr2Port::Hooks::Result::Hooked,
          "SetReturning patches the sealed entry back");
    Check(fixture.code[0x100] == 0x55, "SetReturning restored the entry's first byte");
    Check(IsExecuteRead(ProtectionOf(fixture.code)), "SetReturning sealed the page again");
    fixture.TearDown();
}

void MismatchLeavesSealedCodeAlone() {
    Fixture fixture;
    Check(fixture.Setup(), "a guest code page is sealed");
    Xbyak::CodeGenerator generator(Page, fixture.stub);
    // The entry expects a different prologue than the page holds.
    const Gr2Port::Hooks::Entry entry{0x400000, 6, Gr2Port::Hooks::FramePrologueR14};
    const auto result =
        Gr2Port::Hooks::ObserveEntry(fixture.module_base, entry, generator, Page, &OnEntry, 0);
    Check(result == Gr2Port::Hooks::Result::Mismatch, "a mismatching entry is refused");
    Check(std::memcmp(fixture.code, GuestFunction.data(), GuestFunction.size()) == 0,
          "a mismatching entry is left as it was");
    fixture.TearDown();
}

} // namespace

int main() {
    SealedPageRefusesADirectStore();
    WriteCodeGoesThroughTheTransition();
    ResalingAPatchedPageTakesNoNewRange();
    AFaultOutsideEveryWindowIsNotRetried();
    AFaultInsideAWindowIsRetriedOnceItCloses();
    PatchScopeSealsWhenTheWriterThrows();
    WriteGuestKeepsDataWritable();
    HookInstallsIntoSealedCode();
    ReturnAndSetReturningWriteThroughTheTransition();
    MismatchLeavesSealedCodeAlone();
    std::printf("W^X patch tests: %d passed, %d failed\n", passed, failed);
    return failed == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
