// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The launcher's data model for the console: settings, the file-system probes,
// and the small amount of state the pages share.
//
// Nothing here includes WinRT, ImGui or the emulator. The launcher fills a
// `UiModel` from the console, the drawing code reads it, and the host preview
// renderer (`tools/launcher_preview/`) fills the same struct with fixture data
// so a screenshot of every page can be produced without a console. That is what
// makes "the preview is the real drawing code" true rather than aspirational.

#pragma once

#include <array>
#include <cstdint>
#include <string>
#include <vector>

#include "graphics/gr2port_d3d12/uwp/launcher_ui_state.h"

namespace Gr2Port::Uwp::Launcher {

// ---------------------------------------------------------------------------
// LauncherSettings values, as the Options menu edits them
// ---------------------------------------------------------------------------

/// Every setting the Options menu owns, in one struct.
///
/// These are the launcher's *own* settings, persisted in LocalState's
/// `gr2-launcher-settings.txt`; the emulator's own config.json is written
/// through `ApplyToEmulator()` for the handful that have an upstream equivalent
/// (frame rate, resolution, volume, vibration, gyro). Keeping the two apart
/// means a launcher change can never corrupt a config.json the game still needs.
struct LauncherSettings {
    // Display & Graphics
    int resolution_scale = 1;   // index into kRenderTargets (1080p)
    int vsync = 1;              // FramePacing: V-Sync
    int fps_cap = 1;            // 0 = 30, 1 = 60
    int upscaler = 1;           // 0 = Off, 1 = FSR 3
    int sharpness = 20;         // 0..100, percent
    int hdr = 0;                // only offered when the panel reports HDR
    int motion_blur = 0;        // Quality: Original
    int frame_pacing_mode = 1;  // FramePacing as an int, kept beside `vsync`

    // Audio
    int master_volume = 85;     // percent
    int music_volume = 100;
    int sfx_volume = 100;
    int mute_when_unfocused = 1;

    // Controller
    int deadzone = 14;          // percent, the shim's inner radial deadzone
    int camera_sensitivity = 50;
    int invert_y = 0;
    int invert_x = 0;
    int rumble = 70;
    // 0 = Xbox, 1 = PlayStation, 2 = Keyboard. Xbox is the default because this
    // launcher only runs on an Xbox; starting on PlayStation glyphs meant every
    // new player's first act was correcting it. Not overwritten if the settings
    // file already holds a value, so a deliberate choice survives.
    int show_button_prompts = 0;
    int touchpad_chords = 1;    // View + D-Pad / R3 -> flick attacks, Panther
    int style_shortcuts = 1;    // LB/RB + Y -> Lunar / Jupiter / Normal
    int gyro_to_stick = 1;      // tilt drives the right stick

    // Game
    int game_frame_rate = 1;    // 0 = 30 fps, 1 = 60 fps patch

    // Storage & System
    int safe_mode_after_crash_loop = 1;
    int verbose_logging = 0;
    int log_server = 0;         // remembered, but never auto-started

    // Diagnostics
    int fps_overlay = 0;
    int force_safe_mode_next_boot = 0;

    /// The choice labels the Display tab draws. Kept beside the values so a row
    /// and its setting cannot drift.
    static constexpr const char* kOnOff[] = {"Off", "On"};
    static constexpr const char* kFpsCaps[] = {"30", "60"};
    static constexpr const char* kUpscalers[] = {"Off", "FSR 3"};
    static constexpr const char* kMotionBlur[] = {"Original", "Low", "Off"};
    static constexpr const char* kVerbosity[] = {"Normal", "Verbose"};
    static constexpr const char* kPacing[] = {"V-Sync", "VRR", "Uncapped"};
    static constexpr const char* kAudioBackends[] = {"XAudio2"};
    static constexpr const char* kPromptStyles[] = {"Xbox", "PlayStation", "Keyboard"};
};

// ---------------------------------------------------------------------------
// The model every page draws from
// ---------------------------------------------------------------------------

/// Live numbers, filled each frame by the launcher from the backend.
struct LiveStats {
    DebugStats debug{};
    float fps = 58.6f;
    float frame_ms = 17.06f;
    int shader_created = 0;
    int shader_total = 0;
};

/// What the home page reports about the game.
struct GameStatus {
    /// Empty until a dump validates.
    std::string folder;
    /// The validated title id, e.g. "CUSA03694".
    std::string title_id;
    bool validated = false;
    /// One sentence, the page's STATUS panel body.
    std::string status =
        "Scanning the development drive, USB drives and LocalState for a Gravity Rush 2 v1.11 "
        "dump...";
    /// The extra panel under STATUS, when the launcher has something to say
    /// about the dump it found ("v1.11 game + v1.11 update").
    std::string detail;
};

/// Everything the pages draw. One struct, passed by const reference to every
/// draw function, so no page can read state another page updates.
struct UiModel {
    bool starting = false; // Frame 1, before settings, storage or artwork load
    LauncherSettings settings{};
    LiveStats live{};
    GameStatus game{};
    BrowserState browser{};
    /// The volumes the browser lists at its root.
    std::vector<BrowserEntry> volumes{};
    /// The options pages, filled from LauncherSettings by `BuildOptionsPages()`.
    std::array<OptionPage, TabCount> options{};
    /// The last lines of gr2toxbox_boot.log, tail-first.
    std::vector<std::string> log_lines{};
    int log_scroll = 0;
    /// Set while the Wi-Fi log server is listening.
    bool log_server_running = false;
    std::string log_url;
    /// Why a row is disabled, when it is.
    bool hdr_supported = false;
    /// The panel's own mode, for the Display tab's "Panel" detail.
    int panel_width = 3840;
    int panel_height = 2160;
    /// Frames drawn, for the debug panel's uptime line.
    std::uint64_t frames = 0;
    /// The dump's own key art, `sce_sys/pic1.png`, decoded into an ImGui texture.
    /// Null is the normal case for a dump without art, and every page falls back
    /// to the painted backdrop. Held here rather than passed beside the model so
    /// `DrawScreen` has one argument list and the preview can supply its own.
    struct KeyArtView {
        /// An `ImTextureID`, kept opaque here so this header stays free of ImGui:
        /// it is the pure-logic layer, and `launcher_draw.h` is what casts it.
        void* id = nullptr;
        int width = 0;
        int height = 0;
        [[nodiscard]] bool Valid() const noexcept { return id != nullptr && width > 0; }
    } key_art{};

    /// The real Xbox button icons, in `Launcher::kGlyphIconFiles` order.
    ///
    /// The hint bar used to draw a coloured circle with a letter typed in it. That
    /// reads as "a button" but not as *this* controller: it cannot show LB, RB or
    /// the D-pad at all, and it invented its own colours instead of the controller's
    /// green A / red B / blue X / amber Y. These are the actual sprites.
    ///
    /// An entry stays null when the package's icon is missing, and every draw site
    /// falls back to the circle rather than leaving a gap -- a missing PNG must not
    /// turn the hint bar into a row of blank space.
    struct PadGlyphView {
        void* id = nullptr;
        [[nodiscard]] bool Valid() const noexcept { return id != nullptr; }
    };
    PadGlyphView pad_glyphs[Launcher::kGlyphIconCount]{};
};

// ---------------------------------------------------------------------------
// Building the Options pages
// ---------------------------------------------------------------------------

// The row ids. Strings rather than an enum because they are persisted in the
// settings file's keys and a rename is then a visible diff.
inline constexpr const char* kIdResolution = "resolution_scale";
inline constexpr const char* kIdVsync = "vsync";
inline constexpr const char* kIdFpsCap = "fps_cap";
inline constexpr const char* kIdUpscaler = "upscaler";
inline constexpr const char* kIdSharpness = "sharpness";
inline constexpr const char* kIdHdr = "hdr";
inline constexpr const char* kIdMotionBlur = "motion_blur";
inline constexpr const char* kIdMasterVolume = "master_volume";
inline constexpr const char* kIdMusicVolume = "music_volume";
inline constexpr const char* kIdSfxVolume = "sfx_volume";
inline constexpr const char* kIdDeadzone = "deadzone";
inline constexpr const char* kIdSensitivity = "camera_sensitivity";
inline constexpr const char* kIdInvertY = "invert_y";
inline constexpr const char* kIdInvertX = "invert_x";
inline constexpr const char* kIdRumble = "rumble";
inline constexpr const char* kIdPrompts = "show_button_prompts";
inline constexpr const char* kIdTouchpad = "touchpad_chords";
inline constexpr const char* kIdStyleShortcuts = "style_shortcuts";
inline constexpr const char* kIdGyro = "gyro_to_stick";
inline constexpr const char* kIdGameFolder = "game_folder";
inline constexpr const char* kIdIntegrity = "dump_integrity";
inline constexpr const char* kIdShaderCache = "shader_cache";
inline constexpr const char* kIdSafeMode = "safe_mode";
inline constexpr const char* kIdVerbose = "verbose_logging";
inline constexpr const char* kIdLogServer = "log_server";

/// The render-target labels, exposed so the Display tab builds a Choice row.
inline constexpr const char* kResolutionChoices[] = {"1080p", "1440p", "4K", "Panel (native)"};

/// Builds every tab's rows from `model`. Pure: the same model always produces
/// the same rows, which is what lets the host preview render a page and a test
/// assert on the same data.
inline void BuildOptionsPages(UiModel& model) {
    const LauncherSettings& s = model.settings;

    auto& display = model.options[static_cast<std::size_t>(OptionsTab::Display)];
    display.tab = OptionsTab::Display;
    display.rows = {
        {kIdResolution, "Render Resolution", RowKind::Choice, kResolutionChoices, 4,
         s.resolution_scale, 0, 3, 1, "backbuffer"},
        {kIdFpsCap, "Frame Rate", RowKind::Choice, LauncherSettings::kFpsCaps, 2, s.fps_cap, 0, 1, 1,
         "cap"},
        {kIdVsync, "Frame Pacing", RowKind::Choice, LauncherSettings::kPacing, 3, s.vsync, 0, 2, 1,
         "present"},
        {kIdUpscaler, "Upscaler", RowKind::Choice, LauncherSettings::kUpscalers, 2, s.upscaler, 0, 1, 1,
         "spatial"},
        {kIdSharpness, "Sharpness", RowKind::Slider, nullptr, 0, s.sharpness, 0, 100, 5, nullptr},
        {kIdMotionBlur, "Gravity-Slide Motion Blur", RowKind::Choice, LauncherSettings::kMotionBlur, 3,
         s.motion_blur, 0, 2, 1, "post pass"},
        {kIdHdr, "HDR10 Output", RowKind::Toggle, LauncherSettings::kOnOff, 2, s.hdr, 0, 1, 1,
         model.hdr_supported ? "panel supports HDR" : "panel reports no HDR",
         !model.hdr_supported},
    };

    auto& audio = model.options[static_cast<std::size_t>(OptionsTab::Audio)];
    audio.tab = OptionsTab::Audio;
    audio.rows = {
        {kIdMasterVolume, "Master Volume", RowKind::Slider, nullptr, 0, s.master_volume, 0, 100, 5,
         nullptr},
        {kIdMusicVolume, "Music", RowKind::Slider, nullptr, 0, s.music_volume, 0, 100, 5, nullptr},
        {kIdSfxVolume, "Effects", RowKind::Slider, nullptr, 0, s.sfx_volume, 0, 100, 5, nullptr},
        {"audio_backend", "Audio Backend", RowKind::ReadOnly, nullptr, 0, 0, 0, 0, 0,
         "XAudio2  -  48 kHz stereo"},
    };

    auto& controller = model.options[static_cast<std::size_t>(OptionsTab::Controller)];
    controller.tab = OptionsTab::Controller;
    controller.rows = {
        {kIdDeadzone, "Stick Deadzone", RowKind::Slider, nullptr, 0, s.deadzone, 0, 40, 2, nullptr},
        {kIdSensitivity, "Camera Sensitivity", RowKind::Slider, nullptr, 0, s.camera_sensitivity, 0,
         100, 5, nullptr},
        {kIdRumble, "Rumble", RowKind::Slider, nullptr, 0, s.rumble, 0, 100, 5, nullptr},
        {kIdInvertY, "Invert Y", RowKind::Toggle, LauncherSettings::kOnOff, 2, s.invert_y, 0, 1, 1,
         nullptr},
        {kIdInvertX, "Invert X", RowKind::Toggle, LauncherSettings::kOnOff, 2, s.invert_x, 0, 1, 1,
         nullptr},
        {kIdPrompts, "Button Prompts", RowKind::Choice, LauncherSettings::kPromptStyles, 3,
         s.show_button_prompts, 0, 2, 1, nullptr},
    };

    auto& game = model.options[static_cast<std::size_t>(OptionsTab::Game)];
    game.tab = OptionsTab::Game;
    game.rows = {
        {kIdTouchpad, "Touchpad Chords (Flicks, Panther)", RowKind::Toggle, LauncherSettings::kOnOff, 2,
         s.touchpad_chords, 0, 1, 1, "View + D-Pad / View + R3"},
        {kIdStyleShortcuts, "Style Shortcuts", RowKind::Toggle, LauncherSettings::kOnOff, 2,
         s.style_shortcuts, 0, 1, 1, "Lunar / Jupiter / Normal"},
        {kIdGyro, "Gyro Tilt to Right Stick", RowKind::Toggle, LauncherSettings::kOnOff, 2, s.gyro_to_stick,
         0, 1, 1, nullptr},
        {kIdGameFolder, "Game Folder", RowKind::Action, nullptr, 0, 0, 0, 0, 0, nullptr, false,
         "open the USB browser"},
        {kIdIntegrity, "Check Dump Integrity", RowKind::Action, nullptr, 0, 0, 0, 0, 0, nullptr,
         false, "re-hash eboot.bin and the update"},
    };

    auto& storage = model.options[static_cast<std::size_t>(OptionsTab::Storage)];
    storage.tab = OptionsTab::Storage;
    storage.rows = {
        {kIdGameFolder, "Current Game Folder", RowKind::Action, nullptr, 0, 0, 0, 0, 0,
         model.game.folder.empty() ? "not chosen yet" : model.game.folder.c_str(), false,
         "press A to browse"},
        {kIdShaderCache, "Shader Cache", RowKind::Action, nullptr, 0, 0, 0, 0, 0,
         "185 pipelines  -  clear", false},
        {kIdSafeMode, "Safe Mode After Two Crash Loops", RowKind::Toggle, LauncherSettings::kOnOff, 2,
         s.safe_mode_after_crash_loop, 0, 1, 1, nullptr},
        // A Choice with no names drew an empty value: the drawer formats
        // `row.choices[row.value]`, so `choices == nullptr` is not "just a label",
        // it is a blank right-hand column. Verbosity has two names.
        {kIdVerbose, "Boot Log Verbosity", RowKind::Choice, LauncherSettings::kVerbosity, 2, s.verbose_logging,
         0, 1, 1, nullptr},
        {kIdLogServer, "Wi-Fi Log Server", RowKind::Toggle, LauncherSettings::kOnOff, 2, s.log_server, 0, 1,
         1, model.log_url.empty() ? nullptr : model.log_url.c_str()},
    };

    auto& system = model.options[static_cast<std::size_t>(OptionsTab::System)];
    system.tab = OptionsTab::System;
    system.rows = {
        {"fps_overlay", "Performance Overlay", RowKind::Toggle, LauncherSettings::kOnOff, 2, s.fps_overlay,
         0, 1, 1, nullptr},
        {"force_safe_mode", "Force Safe Mode Next Boot", RowKind::Toggle, LauncherSettings::kOnOff, 2,
         s.force_safe_mode_next_boot, 0, 1, 1, nullptr},
        {"hardware", "Console", RowKind::ReadOnly, nullptr, 0, 0, 0, 0, 0, model.live.debug.tier},
        {"adapter", "D3D12 Adapter", RowKind::ReadOnly, nullptr, 0, 0, 0, 0, 0,
         model.live.debug.adapter},
    };
}

/// Formats the `detail` column of the rows whose value is live state. Called
/// once per frame before drawing, and deliberately separate from
/// `BuildOptionsPages` so the pure builder stays allocation-light and testable.
inline void RefreshOptionDetails(UiModel& model, std::string& scratch_resolution,
                                 std::string& scratch_pacing, std::string& scratch_volume) {
    const LauncherSettings& s = model.settings;
    const int target = s.resolution_scale;
    std::uint32_t w = 0, h = 0;
    const auto& rt = kRenderTargets[static_cast<std::size_t>(target)];
    ResolveRenderTarget(rt, static_cast<std::uint32_t>(model.panel_width),
                        static_cast<std::uint32_t>(model.panel_height), w, h);
    scratch_resolution = std::to_string(w) + " x " + std::to_string(h);
    const auto pacing = static_cast<FramePacing>(s.vsync);
    scratch_pacing = FramePacingName(pacing);
    scratch_volume = std::to_string(s.master_volume) + "%";

    auto& display = model.options[static_cast<std::size_t>(OptionsTab::Display)];
    display.rows[0].detail = scratch_resolution.c_str();
    display.rows[2].detail = scratch_pacing.c_str();
    auto& audio = model.options[static_cast<std::size_t>(OptionsTab::Audio)];
    audio.rows[0].detail = scratch_volume.c_str();
}

} // namespace Gr2Port::Uwp::Launcher
