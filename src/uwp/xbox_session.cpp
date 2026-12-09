// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include "uwp/xbox_session.h"

#include "common/thread.h"
#include "core/debug_state.h"
#include "core/emulator_state.h"
#include "core/uwp_memory.h"
#include "graphics/gr2port_d3d12/presenter.h"
#include "imgui/imgui_layer.h"
#include "uwp/blackbox_log.h"
#include "uwp/sdl3_shim/audio_output.h"
#include "uwp/sdl3_shim/pad_state.h"
#include "uwp/xbox_guardrails.h"
#include "uwp/xbox_hardware_tier.h"
#include "uwp/xbox_safe_mode.h"
#include "uwp/xbox_ui_theme.h"

#include <atomic>
#include <chrono>
#include <cstdio>
#include <memory>
#include <mutex>

// HeapCompact/GetProcessHeap for the 5,120 MiB relief path. NOMINMAX first: the
// file uses std::min-style code nowhere yet, but a later std::min here would break
// with the min() macro unreadable, and this is the include that would bring it in.
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>

namespace Gr2Port::Uwp::Session {

namespace {

enum class PauseReason : int {
    None = 0,
    Disconnected,
    AwaitResumeAfterDisconnect,
    AwaitResumeAfterSuspend,
};

std::mutex g_mutex;
std::unique_ptr<xbox::recovery::BootGuard> g_guard;

/// Written by the CoreWindow thread and by the app model's Suspending handler,
/// read by the present thread while it draws the overlay.
std::atomic<PauseReason> g_reason{PauseReason::None};
/// Whether the pad was there on the last CoreWindow-thread frame. The overlay
/// says "press A" only when there is a pad to press it with.
std::atomic<bool> g_pad_connected{true};
std::atomic<xbox::hw::ConsoleTier> g_tier{xbox::hw::ConsoleTier::DesktopOrUnknown};

/// CoreWindow thread only.
bool g_layer_added = false;
bool g_previous_a = false;
/// When the player's A release was seen. The guest is resumed a moment later,
/// not on the edge: the shim queues the release as an event that the frame loop
/// has not dispatched yet, and resuming first would let the guest see A held.
std::chrono::steady_clock::time_point g_release_seen{};
bool g_release_pending = false;
constexpr auto kResumeDelay = std::chrono::milliseconds(250);

/// How often the process commit is probed against the console's pool.
///
/// The probe is a WinRT call (`Linux`-side: a `GetProcessMemoryInfo`), not a
/// counter read, so it is throttled well below the frame rate: memory pressure
/// changes over seconds, and the response (`HeapCompact`) is a full heap walk.
constexpr std::uint64_t kMemoryProbePeriodMs = 1000;

/// The last band seen, so a transition is logged once instead of every frame.
std::atomic<Guard::MemoryPressure> g_last_pressure{Guard::MemoryPressure::None};

/// Landmines #24/#31/#32: keep the process inside the 5,120 MiB Game-mode pool.
///
/// The D3D12 allocator already trims its own heap against its 1,200 MiB budget
/// (`Allocator::BeginFrame`), so what is left for this function is the *process*
/// commit: the guest, the host allocator and whatever the driver holds resident.
/// Under `Critical` -- past 4,800 MiB -- the process heap is compacted, which is
/// the only lever this layer has that returns memory without a frame cost the
/// player would notice, and it is why the compaction is not attempted at
/// `Elevated`.
void PollMemoryPressure() {
    static std::uint64_t last_probe = 0;
    const std::uint64_t now = GetTickCount64();
    if (last_probe != 0 && now - last_probe < kMemoryProbePeriodMs) {
        return;
    }
    last_probe = now;

    const std::uint64_t limit = Core::Xbox::AppMemoryUsageLimit();
    const std::uint64_t commit = Core::Xbox::AppMemoryUsage();
    const Guard::MemoryPressure pressure = Guard::ClassifyPressure(commit, limit);
    if (pressure == g_last_pressure) {
        if (Guard::ShouldCompactHeap(pressure)) {
            // Still critical: compact once per probe rather than once per
            // transition, because the first compaction may not have been enough.
            ::HeapCompact(::GetProcessHeap(), 0);
        }
        return;
    }
    g_last_pressure = pressure;

    char line[160];
    std::snprintf(line, sizeof(line), "memory pressure -> %s (commit=%llu MiB limit=%llu MiB)",
                  pressure == Guard::MemoryPressure::Critical
                      ? "critical"
                      : pressure == Guard::MemoryPressure::Elevated ? "elevated" : "none",
                  static_cast<unsigned long long>(commit / (1024ull * 1024ull)),
                  static_cast<unsigned long long>(limit / (1024ull * 1024ull)));
    Blackbox::Milestone(line);

    if (Guard::ShouldCompactHeap(pressure)) {
        ::HeapCompact(::GetProcessHeap(), 0);
        Blackbox::Milestone("memory pressure critical: HeapCompact(process heap) issued");
    }
}

const char* TierName(xbox::hw::ConsoleTier tier) {
    switch (tier) {
    case xbox::hw::ConsoleTier::SeriesS:
        return "Xbox Series S";
    case xbox::hw::ConsoleTier::SeriesX:
        return "Xbox Series X";
    case xbox::hw::ConsoleTier::XboxOne:
        return "Xbox One";
    case xbox::hw::ConsoleTier::DesktopOrUnknown:
    default:
        return "Xbox (model not reported)";
    }
}

/// The in-game half of the lifecycle: a dimmed screen and a card that says why
/// the guest is stopped. It is an ImGui layer so the present thread draws it
/// over the last frame while the guest's own threads are paused.
class LifecycleOverlay final : public ImGui::Layer {
public:
    void Draw() override {
        const PauseReason reason = g_reason.load(std::memory_order_acquire);
        if (reason == PauseReason::None) {
            return;
        }

        const ImGuiIO& io = ImGui::GetIO();
        const Theme::ThemeTokens& t = Theme::GravityRush;
        // The game's canvas is 1280x720 and the launcher's is 1920x1080, so every
        // size here is the launcher's, scaled to the canvas the overlay draws on.
        const float scale = io.DisplaySize.y / Theme::kCanvasHeight;
        const ImGuiStyle& style = ImGui::GetStyle();
        // PushFont takes the size before the global factors; the game's context
        // scales its 32 px fonts by 0.5, and the window may add a DPI factor.
        const float global = io.FontGlobalScale * style.FontScaleMain * style.FontScaleDpi;

        const char* title = "Controller disconnected";
        const char* body = "Reconnect the controller to continue.";
        if (g_pad_connected.load(std::memory_order_acquire)) {
            if (reason == PauseReason::AwaitResumeAfterDisconnect) {
                title = "Controller connected";
                body = "Press A to resume.";
            } else if (reason == PauseReason::AwaitResumeAfterSuspend) {
                title = "Paused";
                body = "The console resumed from suspend. Press A to continue.";
            }
        }

        ImGui::PushStyleColor(ImGuiCol_WindowBg, t.bg);
        ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
        ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0f);
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(0.0f, 0.0f));
        ImGui::SetNextWindowPos(ImVec2(0.0f, 0.0f), ImGuiCond_Always);
        ImGui::SetNextWindowSize(io.DisplaySize, ImGuiCond_Always);
        ImGui::SetNextWindowBgAlpha(0.80f);
        const ImGuiWindowFlags flags =
            ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoResize |
            ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoBringToFrontOnFocus |
            ImGuiWindowFlags_NoNavFocus | ImGuiWindowFlags_NoInputs | ImGuiWindowFlags_NoDocking;
        if (ImGui::Begin("##gr2_console_lifecycle", nullptr, flags)) {
            ImDrawList* draw = ImGui::GetWindowDrawList();
            const ImVec2 center = ImVec2(io.DisplaySize.x * 0.5f, io.DisplaySize.y * 0.5f);
            const ImVec2 card_size =
                ImVec2(Theme::kCanvasWidth * 0.55f * scale, Theme::kCanvasHeight * 0.34f * scale);
            const ImVec2 card_min =
                ImVec2(center.x - card_size.x * 0.5f, center.y - card_size.y * 0.5f);
            const ImVec2 card_max = ImVec2(card_min.x + card_size.x, card_min.y + card_size.y);
            draw->AddRectFilled(card_min, card_max, ImGui::ColorConvertFloat4ToU32(t.surface),
                                20.0f * scale);
            draw->AddRect(card_min, card_max, ImGui::ColorConvertFloat4ToU32(t.focus_ring),
                          20.0f * scale, 0, 3.0f);

            const float pad = 40.0f * scale;
            const float title_px = Theme::kTitleTextPx * scale;
            // The title lands on the game's 32 px raster exactly, so it is sharp.
            ImGui::PushFont(io.FontDefault, title_px / global);
            ImGui::SetCursorScreenPos(ImVec2(card_min.x + pad, card_min.y + pad));
            ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
            ImGui::TextUnformatted(title);
            ImGui::PopStyleColor();
            ImGui::PopFont();

            ImGui::PushFont(io.FontDefault, Theme::kBodyTextPx * scale / global);
            ImGui::SetCursorScreenPos(
                ImVec2(card_min.x + pad, card_min.y + pad + title_px * 1.6f));
            ImGui::PushTextWrapPos(card_max.x - pad);
            ImGui::TextUnformatted(body);
            ImGui::PopTextWrapPos();
            ImGui::PopFont();
        }
        ImGui::End();
        ImGui::PopStyleVar(2);
        ImGui::PopStyleColor(2);
    }

    bool ShouldKeepDrawing() override {
        // Without this the present thread stops redrawing once the guest is
        // paused, and the card would freeze on whatever frame it first appeared.
        return g_reason.load(std::memory_order_acquire) != PauseReason::None;
    }
};

LifecycleOverlay g_overlay;

} // namespace

void SetLocalState(const std::wstring& local_state) {
    {
        const std::scoped_lock lock{g_mutex};
        g_guard = std::make_unique<xbox::recovery::BootGuard>(local_state);
    }
    g_tier.store(xbox::hw::DetectConsoleTier());

    // Landmine #18, second half: `DecideReservedCores()` only does anything once
    // the reservation is switched on, and nothing in the console build ever
    // switched it on -- the guest was free to take every logical CPU, which is how
    // the watchdog and DWM end up starved on a 4c/8t dev kit. One physical core
    // (both SMT siblings) stays out of the guest's reach; the periodic re-walk is
    // what keeps it that way, because a Windows thread does not inherit its
    // creator's affinity.
    if (Core::Xbox::IsRunningOnConsole()) {
        Common::SetCoreReservationEnabled(true);
        const std::uint64_t reserved = Common::GetReservedCoreMask();
        char line[128];
        std::snprintf(line, sizeof(line),
                      "OS/UI core reservation enabled (mask=%#llx); guest and workers stay off it",
                      static_cast<unsigned long long>(reserved));
        Blackbox::Milestone(line);
        Common::StartPeriodicAffinityRewalk();
    } else {
        Blackbox::Milestone("core reservation left off: not running on a console");
    }
    std::string note = "console tier: ";
    note += ConsoleTierName();
    note += "; recommended preset: ";
    note += RecommendedPresetLine();
    Blackbox::Milestone(note.c_str());
}

bool PreviousLaunchCrashed() {
    const std::scoped_lock lock{g_mutex};
    return g_guard && g_guard->PreviousLaunchCrashed();
}

void ArmBootGuard(const char* stage) {
    const std::scoped_lock lock{g_mutex};
    if (g_guard) {
        g_guard->Arm(stage);
    }
    Blackbox::Milestone("crash-loop guard armed before guest start-up");
}

void DisarmBootGuard() {
    const std::scoped_lock lock{g_mutex};
    if (g_guard) {
        g_guard->Clear();
    }
}

void TickHealthyFrame() {
    if (!EmulatorState::GetInstance()->IsGameRunning()) {
        return;
    }
    const std::scoped_lock lock{g_mutex};
    if (g_guard) {
        // Landmine: a crash-loop flag that only clears on a clean exit never
        // clears on a console -- the player leaves through the guide, the process
        // is suspended and later terminated, and the next launch is in Safe Mode
        // for no reason. `Guard::kSafeModeHealthyWindowMs` (30 s) is past the
        // shader attach, the first scene and the first audio buffer, which is
        // evidence enough that the configuration works.
        g_guard->TickHealthyFrame(Guard::kSafeModeHealthyWindowMs);
    }
}

void NotifySuspending() {
    // The order matters, and it is the order the playbook records (landmine #41):
    //
    //   1. stop the pad, because it may be the thing that is about to disappear;
    //   2. stop the guest, so no new command lists are recorded against a device
    //      that is about to have its residency working set dropped;
    //   3. `IDXGIDevice3::Trim()`, while the GPU is quiescent;
    //   4. stop the audio engine, which is what prevents the post-Guide glitch.
    //
    // All four happen *before* the caller completes the deferral. The console
    // freezes the process the moment it does, and work left until after that is
    // work that never runs -- which is how a title gets terminated instead of
    // suspended.
    Blackbox::Milestone("suspend: rumble stop begin");
    Gr2Sdl::Pad::Rumble(0.0f, 0.0f);
    Blackbox::Milestone("suspend: rumble stop end");
    if (EmulatorState::GetInstance()->IsGameRunning()) {
        // Pausing records the guest clock now; ResumeGuestThreads adds the whole
        // frozen interval back to the process time counter, which is what keeps
        // the game from seeing the console's time away as one enormous frame.
        Blackbox::Milestone("suspend: guest pause begin");
        DebugState.PauseGuestThreads();
        Blackbox::Milestone("suspend: guest pause end");
        g_reason.store(PauseReason::AwaitResumeAfterSuspend);
    }
    // Never fatal: a host-test build, or a suspend that arrives before the first
    // swapchain, has no device to trim.
    try {
        Blackbox::Milestone("suspend: GPU trim begin");
        Renderer::TrimForSuspend();
        Blackbox::Milestone("suspend: GPU trim end");
    } catch (...) {
        Blackbox::Milestone("suspend trim threw; continuing to complete the deferral");
    }
    Blackbox::Milestone("suspend: audio stop begin");
    Gr2Sdl::Audio::Suspend();
    Blackbox::Milestone("suspend: audio stop end");
    Blackbox::Milestone(
        "app model suspend: rumble zeroed, guest paused, device trimmed, audio stopped");
}

void NotifyResuming() {
    Gr2Sdl::Audio::Resume();
    Blackbox::Milestone(
        "app model resume: audio engine restarted; the guest stays paused until A");
}

bool UnderMemoryPressure() {
    return Guard::ShouldEvictColdCaches(g_last_pressure.load(std::memory_order_relaxed));
}

void Update() {
    if (!EmulatorState::GetInstance()->IsGameRunning()) {
        return;
    }
    if (!g_layer_added) {
        ImGui::Layer::AddLayer(&g_overlay);
        g_layer_added = true;
    }

    PollMemoryPressure();

    const Gr2Sdl::Pad::State pad = Gr2Sdl::Pad::Read();
    g_pad_connected.store(pad.connected, std::memory_order_release);
    const bool a =
        pad.connected && pad.buttons[static_cast<int>(Gr2Sdl::Pad::Button::South)];
    const bool a_released = !a && g_previous_a;
    g_previous_a = a;

    PauseReason reason = g_reason.load();
    if (reason == PauseReason::None) {
        if (!pad.connected) {
            DebugState.PauseGuestThreads();
            g_reason.store(PauseReason::Disconnected);
            g_release_pending = false;
            Blackbox::Milestone(
                "controller disconnected: the guest is paused until it comes back");
        }
        return;
    }

    if (reason == PauseReason::Disconnected && pad.connected) {
        reason = PauseReason::AwaitResumeAfterDisconnect;
        g_reason.store(reason);
        Blackbox::Milestone("controller reconnected: waiting for A before resuming");
    }

    if (reason == PauseReason::Disconnected) {
        return;
    }

    if (a_released) {
        g_release_pending = true;
        g_release_seen = std::chrono::steady_clock::now();
    }
    if (g_release_pending &&
        std::chrono::steady_clock::now() - g_release_seen >= kResumeDelay) {
        g_release_pending = false;
        DebugState.ResumeGuestThreads();
        g_reason.store(PauseReason::None);
        Blackbox::Milestone("player resumed the guest with A");
    }
}

const char* ConsoleTierName() {
    return TierName(g_tier.load());
}

std::string RecommendedPresetLine() {
    const auto preset =
        xbox::hw::GetDefaultPreset(g_tier.load(), xbox::hw::QualityPreset::Balanced);
    char line[96];
    std::snprintf(line, sizeof(line), "%ux%u @ %u fps%s", preset.internalWidth,
                  preset.internalHeight, preset.targetFps,
                  preset.lighterTextures ? ", lighter textures" : "");
    return line;
}

} // namespace Gr2Port::Uwp::Session
