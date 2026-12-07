// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include "uwp/xbox_session.h"

#include "core/debug_state.h"
#include "core/emulator_state.h"
#include "imgui/imgui_layer.h"
#include "uwp/blackbox_log.h"
#include "uwp/sdl3_shim/audio_output.h"
#include "uwp/sdl3_shim/pad_state.h"
#include "uwp/xbox_hardware_tier.h"
#include "uwp/xbox_safe_mode.h"
#include "uwp/xbox_ui_theme.h"

#include <atomic>
#include <chrono>
#include <cstdio>
#include <memory>
#include <mutex>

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
        g_guard->TickHealthyFrame();
    }
}

void NotifySuspending() {
    // The pad may be the thing that is about to disappear, so it is told to stop
    // before anything else.
    Gr2Sdl::Pad::Rumble(0.0f, 0.0f);
    Gr2Sdl::Audio::Suspend();
    if (EmulatorState::GetInstance()->IsGameRunning()) {
        // Pausing records the guest clock now; ResumeGuestThreads adds the whole
        // frozen interval back to the process time counter, which is what keeps
        // the game from seeing the console's time away as one enormous frame.
        DebugState.PauseGuestThreads();
        g_reason.store(PauseReason::AwaitResumeAfterSuspend);
    }
    Blackbox::Milestone(
        "app model suspend: rumble zeroed, audio engine stopped, guest paused");
}

void NotifyResuming() {
    Gr2Sdl::Audio::Resume();
    Blackbox::Milestone(
        "app model resume: audio engine restarted; the guest stays paused until A");
}

void Update() {
    if (!EmulatorState::GetInstance()->IsGameRunning()) {
        return;
    }
    if (!g_layer_added) {
        ImGui::Layer::AddLayer(&g_overlay);
        g_layer_added = true;
    }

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
