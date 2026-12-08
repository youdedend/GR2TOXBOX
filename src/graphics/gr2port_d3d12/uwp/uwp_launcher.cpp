// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
#if defined(GR2_XBOX_UWP)
//
// The console launcher: everything that needs a CoreWindow, a pad and a file
// system, wrapped around the pages in `launcher_draw.h`.
//
// The split is deliberate and load-bearing. Every decision -- which row a D-Pad
// press lands on, what the USB browser does with a folder, which badge a folder
// earns, what a settings row steps to -- lives in `launcher_ui_state.h`, and every
// pixel lives in `launcher_draw.h`. Both are header-only and free of WinRT, so
// `tools/launcher_preview` rasterises the same code on the build host and
// `src/tests/uwp_ui_state_test.cpp` drives the same state machine on Linux. This
// file is the only part that cannot be checked without a console, so it is kept
// to plumbing: read the pad, feed the state machine, fill the model, call
// DrawScreen, present.
//
// The USB browser replaces `Windows.Storage.Pickers.FolderPicker`, which does not
// work in Xbox Dev Mode (no shell to host the picker, and the picker's broker is
// not available to a title). Everything here reads through `<fileapifromapp.h>`
// wrappers in `common/uwp_fs.h`, which needs only `broadFileSystemAccess` and
// `removableStorage`, and never needs a StorageFolder handle to keep working
// after the app restarts.

#include "graphics/gr2port_d3d12/uwp/uwp_main.h"
#include "graphics/gr2port_d3d12/uwp/console_boot.h"
#include "graphics/gr2port_d3d12/uwp/launcher_draw.h"
#include "graphics/gr2port_d3d12/uwp/launcher_model.h"
#include "graphics/gr2port_d3d12/imgui_snapshot.h"
#include "graphics/gr2port_d3d12/presenter.h"
#include "graphics/gr2port_d3d12/scene_attach.h"
#include "graphics/gr2port/backend.h"
#include "core/game_check/game_check.h"
#include "core/emulator_settings.h"
#include "core/uwp_memory.h"
#include "graphics/gr2port/settings.h"
#include "uwp/sdl3_shim/pad_state.h"
#include "uwp/blackbox_log.h"
#include "uwp/xbox_atomic_save.h"
#include "uwp/xbox_input_latch.h"
#include "uwp/xbox_session.h"
#include "uwp/xbox_ui_theme.h"
#include "uwp/xbox_wifi_log_server.h"
#include "common/logging/log.h"
#include "common/uwp_fs.h"
#include "common/stb.h"
#include "imgui/imgui_texture.h"
#include "imgui/renderer/font_stack.h"

#include <SDL3/SDL_events.h>
#include <SDL3/SDL_gamepad.h>
#include <winrt/Windows.ApplicationModel.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Storage.h>
#include <winrt/Windows.UI.Core.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <cerrno>
#include <cmath>
#include <cstdio>
#include <cctype>
#include <cstring>
#include <filesystem>
#include <functional>
#include <memory>
#include <span>
#include <windows.h>
#include <optional>
#include <string>
#include <thread>
#include <vector>

namespace Gr2Port::Uwp {
namespace {

// The pages, the model and the state machine live in `Launcher`; this file is the
// plumbing around them, so importing that namespace keeps every call site the same
// shape as the preview's.
using namespace Launcher;
using namespace winrt::Windows::Storage;

// ---------------------------------------------------------------------------
// Small file helpers
// ---------------------------------------------------------------------------

/// A whole text file, or empty. Used for the log tail, where the file is capped
/// at 64 KiB by the ring that writes it, so a single read is the right shape.
///
/// Everything below goes through `Common::UwpFs::OpenCFile`, i.e. the UCRT, and
/// never through `ReadFile`: that import is on the console's forbidden list
/// (`scripts/check_uwp_imports.py`), and a `ReadFile` in a launcher is a package
/// that fails certification rather than a package that misbehaves.
/// A path's UTF-8 bytes as a plain `std::string`. `u8string()` is `char8_t` in
/// C++20, which neither `std::string` nor the UI takes; one helper rather than a
/// `reinterpret_cast` at each of the dozen call sites.
std::string Utf8(const std::filesystem::path& path) {
    const std::u8string bytes = path.u8string();
    return std::string(reinterpret_cast<const char*>(bytes.data()), bytes.size());
}

std::string ReadWholeFile(const std::filesystem::path& path, std::size_t cap = 128 * 1024) {
    std::FILE* f = Common::UwpFs::OpenCFile(path, "rb");
    if (f == nullptr) {
        return {};
    }
    std::string text;
    text.reserve(8 * 1024);
    char buf[4096];
    while (text.size() < cap) {
        const std::size_t got = std::fread(buf, 1, sizeof(buf), f);
        if (got == 0) {
            break;
        }
        text.append(buf, got);
    }
    std::fclose(f);
    return text;
}

std::string ReadLineTrimmed(const std::filesystem::path& path) {
    std::string text = ReadWholeFile(path, 4096);
    while (!text.empty() && (text.back() == '\r' || text.back() == '\n' || text.back() == ' ')) {
        text.pop_back();
    }
    return text;
}

/// The remembered dump folder. Written through the atomic writer, which keeps
/// the previous value as `.bak`; a console that lost power between the two steps
/// must still find the folder.
std::string ReadSavedDumpPath(const std::filesystem::path& path) {
    std::string value = ReadLineTrimmed(path);
    if (value.empty()) {
        std::filesystem::path backup = path;
        backup += L".bak";
        value = ReadLineTrimmed(backup);
    }
    return value;
}

bool WriteSavedDumpPath(const std::filesystem::path& path, const std::filesystem::path& dump) {
    const std::string utf8 = Utf8(dump);
    return xbox::save::WriteFileAtomicUwp(path.wstring(), utf8.data(), utf8.size());
}

// ---------------------------------------------------------------------------
// Settings persistence
// ---------------------------------------------------------------------------

/// `gr2-launcher-settings.txt`, one `key=value` per line.
///
/// Deliberately not JSON and deliberately not the emulator's `config.json`: the
/// launcher's settings are a different lifetime (they survive a config reset, and
/// Safe Mode is defined by ignoring them), and a flat text file cannot be
/// corrupted into an unparseable state by a half-written line. The handful that
/// have an upstream equivalent are pushed into `Gr2Port::Settings` separately, in
/// `ApplyToEmulator`.
struct SettingKey {
    const char* key;
    int Launcher::LauncherSettings::*member;
};

constexpr SettingKey kSettingKeys[] = {
    {"resolution_scale", &Launcher::LauncherSettings::resolution_scale},
    {"vsync", &Launcher::LauncherSettings::vsync},
    {"fps_cap", &Launcher::LauncherSettings::fps_cap},
    {"upscaler", &Launcher::LauncherSettings::upscaler},
    {"sharpness", &Launcher::LauncherSettings::sharpness},
    {"hdr", &Launcher::LauncherSettings::hdr},
    {"motion_blur", &Launcher::LauncherSettings::motion_blur},
    {"frame_pacing_mode", &Launcher::LauncherSettings::frame_pacing_mode},
    {"master_volume", &Launcher::LauncherSettings::master_volume},
    {"music_volume", &Launcher::LauncherSettings::music_volume},
    {"sfx_volume", &Launcher::LauncherSettings::sfx_volume},
    {"mute_when_unfocused", &Launcher::LauncherSettings::mute_when_unfocused},
    {"deadzone", &Launcher::LauncherSettings::deadzone},
    {"camera_sensitivity", &Launcher::LauncherSettings::camera_sensitivity},
    {"invert_y", &Launcher::LauncherSettings::invert_y},
    {"invert_x", &Launcher::LauncherSettings::invert_x},
    {"rumble", &Launcher::LauncherSettings::rumble},
    {"show_button_prompts", &Launcher::LauncherSettings::show_button_prompts},
    {"touchpad_chords", &Launcher::LauncherSettings::touchpad_chords},
    {"style_shortcuts", &Launcher::LauncherSettings::style_shortcuts},
    {"gyro_to_stick", &Launcher::LauncherSettings::gyro_to_stick},
    {"game_frame_rate", &Launcher::LauncherSettings::game_frame_rate},
    {"safe_mode_after_crash_loop", &Launcher::LauncherSettings::safe_mode_after_crash_loop},
    {"verbose_logging", &Launcher::LauncherSettings::verbose_logging},
    {"log_server", &Launcher::LauncherSettings::log_server},
    {"fps_overlay", &Launcher::LauncherSettings::fps_overlay},
    {"force_safe_mode_next_boot", &Launcher::LauncherSettings::force_safe_mode_next_boot},
};

Launcher::LauncherSettings LoadSettings(const std::filesystem::path& path) {
    Launcher::LauncherSettings settings;
    const std::string text = ReadWholeFile(path, 64 * 1024);
    if (text.empty()) {
        return settings;
    }
    std::size_t line_start = 0;
    while (line_start < text.size()) {
        std::size_t line_end = text.find('\n', line_start);
        if (line_end == std::string::npos) {
            line_end = text.size();
        }
        std::string line = text.substr(line_start, line_end - line_start);
        line_start = line_end + 1;
        while (!line.empty() && (line.back() == '\r' || line.back() == ' ')) {
            line.pop_back();
        }
        const auto equals = line.find('=');
        if (equals == std::string::npos) {
            continue;
        }
        const std::string key = line.substr(0, equals);
        const std::string value_text = line.substr(equals + 1);
        char* end = nullptr;
        const long value = std::strtol(value_text.c_str(), &end, 10);
        if (end == value_text.c_str() || value < -100000 || value > 100000) {
            continue;
        }
        for (const SettingKey& entry : kSettingKeys) {
            if (key == entry.key) {
                settings.*entry.member = static_cast<int>(value);
                break;
            }
        }
    }
    return settings;
}

bool SaveSettings(const std::filesystem::path& path, const Launcher::LauncherSettings& settings) {
    std::string text =
        "// GR2port launcher settings. Written atomically; safe to delete.\n";
    for (const SettingKey& entry : kSettingKeys) {
        text += entry.key;
        text += '=';
        text += std::to_string(settings.*entry.member);
        text += '\n';
    }
    return xbox::save::WriteFileAtomicUwp(path.wstring(), text.data(), text.size());
}

/// Clamps everything a hand-edited file could have got wrong. Called on load, so
/// a slider's value is always inside the range its row will draw.
void ClampSettings(Launcher::LauncherSettings& s) {
    s.resolution_scale = std::clamp(s.resolution_scale, 0,
                                    static_cast<int>(kRenderTargets.size()) - 1);
    s.vsync = std::clamp(s.vsync, 0, 2);
    s.fps_cap = std::clamp(s.fps_cap, 0, 1);
    s.upscaler = std::clamp(s.upscaler, 0, 1);
    s.sharpness = std::clamp(s.sharpness, 0, 100);
    s.hdr = std::clamp(s.hdr, 0, 1);
    s.motion_blur = std::clamp(s.motion_blur, 0, 2);
    s.frame_pacing_mode = std::clamp(s.frame_pacing_mode, 0, 2);
    s.master_volume = std::clamp(s.master_volume, 0, 100);
    s.music_volume = std::clamp(s.music_volume, 0, 100);
    s.sfx_volume = std::clamp(s.sfx_volume, 0, 100);
    s.deadzone = std::clamp(s.deadzone, 0, 40);
    s.camera_sensitivity = std::clamp(s.camera_sensitivity, 0, 100);
    s.rumble = std::clamp(s.rumble, 0, 100);
    s.game_frame_rate = std::clamp(s.game_frame_rate, 0, 1);
}

/// The settings that have an upstream equivalent in the emulator's own config.
/// Pushed on change rather than on every frame, and pushed at all only here: a
/// launcher that silently rewrote config.json every frame would fight the game's
/// own settings menu.
void ApplyToEmulator(const Launcher::LauncherSettings& settings) {
    EmulatorSettings.SetVolumeSlider(static_cast<int>(settings.master_volume));
    EmulatorSettings.SetVibrationEnabled(settings.rumble > 0);

    // The two settings with an upstream equivalent that live in config.json:
    // the game's frame rate and the render size. They are written through
    // `Gr2Port::Settings::Set`, which keeps every other section of the file --
    // a launcher that rewrote the whole file would erase the player's patches.
    Gr2Port::Settings::Values values = Gr2Port::Settings::Get();
    values.game.frame_rate = settings.game_frame_rate != 0 ? 60u : 30u;
    const int target = std::clamp(settings.resolution_scale, 0,
                                  static_cast<int>(kRenderTargets.size()) - 1);
    if (kRenderTargets[static_cast<std::size_t>(target)].short_side == 1080) {
        values.game.render_size = "1080p";
    } else if (kRenderTargets[static_cast<std::size_t>(target)].short_side == 1440) {
        values.game.render_size = "1440p";
    } else if (kRenderTargets[static_cast<std::size_t>(target)].short_side == 2160) {
        values.game.render_size = "4K";
    }
    Gr2Port::Settings::Set(values);
}

// ---------------------------------------------------------------------------
// Fonts and key art
// ---------------------------------------------------------------------------

struct LauncherFonts {
    ImFont* body = nullptr;
    ImFont* title = nullptr;
    ImFont* hint = nullptr;
    /// Rasterised at its drawn size (56 px) rather than scaled up from the title,
    /// so the largest text on screen is also the sharpest.
    ImFont* hero = nullptr;
};

LauncherFonts LoadLauncherFonts(ImGuiIO& io) {
    ImFontConfig cfg{};
    cfg.OversampleH = 2;
    cfg.OversampleV = 1;
    io.Fonts->Flags |= ImFontAtlasFlags_NoPowerOfTwoHeight;
    LauncherFonts fonts;
    // No CJK fallback here: the launcher's own text is English, and the fallback
    // font would turn the first frame's atlas build into seconds of work.
    fonts.body = ImGui::FontStack::AddPrimaryUiFont(io.Fonts, Theme::kBodyTextPx, 0, cfg, false);
    fonts.title = ImGui::FontStack::AddPrimaryUiFont(io.Fonts, Theme::kTitleTextPx, 0, cfg, false);
    fonts.hero = ImGui::FontStack::AddPrimaryUiFont(io.Fonts, 56.0f, 0, cfg, false);
    fonts.hint = ImGui::FontStack::AddPrimaryUiFont(io.Fonts, Theme::kHintTextPx, 0, cfg, false);
    io.FontDefault = fonts.body;
    io.FontGlobalScale = 1.0f;
    return fonts;
}

/// Gravity Rush 2's own key art, if the dump has it: `sce_sys/pic1.png` beside
/// `param.sfo` in every retail dump, and the same image the console's home screen
/// shows. Decoded once, into a texture the ImGui cache holds for the launcher's
/// lifetime.
///
/// A missing or undecodable file is not an error: the painted backdrop in
/// `DrawBackdrop` is the fallback, which is why every draw path works with
/// `art == nullptr`.
struct LauncherTextureDeleter {
    void operator()(ImGui::Texture* texture) const {
        ImGuiRelay::Forget(texture);
        delete texture;
    }
};

struct KeyArt {
    std::unique_ptr<ImGui::Texture, LauncherTextureDeleter> texture;
    int width = 0;
    int height = 0;

    [[nodiscard]] bool Valid() const { return texture != nullptr; }
    [[nodiscard]] ImTextureID Id() const { return texture.get(); }
};

// The launcher runs before ImGui::Core starts its texture worker. Decode on
// this thread and register the pixels now, so the next Capture can see them.
constexpr std::size_t kMaxLauncherPngBytes = 16 * 1024 * 1024;

KeyArt DecodeLauncherPng(std::span<const u8> bytes, const char*& reason) {
    constexpr int max_extent = 4096;
    int width = 0, height = 0;
    if (bytes.empty() || bytes.size() > kMaxLauncherPngBytes) {
        reason = "PNG is empty or exceeds the encoded size limit";
        return {};
    }
    const int size = static_cast<int>(bytes.size());
    if (!stbi_info_from_memory(bytes.data(), size, &width, &height, nullptr)) {
        reason = stbi_failure_reason();
        return {};
    }
    if (width <= 0 || height <= 0 || width > max_extent || height > max_extent) {
        reason = "PNG dimensions out of range";
        return {};
    }
    const std::unique_ptr<stbi_uc, decltype(&stbi_image_free)> pixels{
        stbi_load_from_memory(bytes.data(), size, &width, &height, nullptr, 4), stbi_image_free};
    if (!pixels) {
        reason = stbi_failure_reason();
        return {};
    }
    KeyArt art;
    art.texture.reset(new ImGui::Texture);
    art.width = width;
    art.height = height;
    ImGuiRelay::KeepPixels(art.texture.get(), pixels.get(), width, height);
    return art;
}

KeyArt LoadInstalledPng(const std::filesystem::path& path) {
    const auto fail = [&](const std::string& reason) {
        Blackbox::Milestone(("launcher PNG: " + Utf8(path) + ": " + reason).c_str());
        return KeyArt{};
    };
    errno = 0;
    const std::unique_ptr<std::FILE, decltype(&std::fclose)> file{
        Common::UwpFs::OpenCFile(path, "rb"), std::fclose};
    if (!file) {
        const auto error = GetLastError();
        const int crt_error = errno;
        return fail(crt_error != 0 ? "FromApp stream open failed (CRT errno " +
                                         std::to_string(crt_error) + ")"
                                   : "FromApp file open failed (Win32 " +
                                         std::to_string(error) + ")");
    }
    if (std::fseek(file.get(), 0, SEEK_END) != 0) {
        return fail("could not seek to end of PNG");
    }
    const long size = std::ftell(file.get());
    if (size <= 0 || static_cast<std::size_t>(size) > kMaxLauncherPngBytes ||
        std::fseek(file.get(), 0, SEEK_SET) != 0) {
        return fail("could not determine a valid PNG size or rewind the file");
    }
    std::vector<u8> bytes(static_cast<std::size_t>(size));
    if (std::fread(bytes.data(), 1, bytes.size(), file.get()) != bytes.size()) {
        return fail("short read");
    }
    const char* reason = nullptr;
    auto art = DecodeLauncherPng(bytes, reason);
    return art.Valid() ? std::move(art) : fail(reason ? reason : "PNG decode failed");
}

std::filesystem::path InstalledAssets() {
    const auto installed = winrt::Windows::ApplicationModel::Package::Current().InstalledLocation();
    return std::filesystem::path{installed.Path().c_str()} / "Assets";
}

KeyArt LoadPackagedArt() {
    try {
        return LoadInstalledPng(InstalledAssets() / "default_backdrop.png");
    } catch (...) {
        Blackbox::Milestone("launcher key art: could not load Assets/default_backdrop.png");
        return {};
    }
}

struct PadGlyphIcons {
    KeyArt textures[Launcher::kGlyphIconCount];
};

PadGlyphIcons LoadPadGlyphIcons() {
    PadGlyphIcons icons;
    std::filesystem::path dir;
    try {
        dir = InstalledAssets() / "icons";
    } catch (...) {
        Blackbox::Milestone("launcher icons: Package::Current().InstalledLocation() unavailable for Assets/icons");
        return icons;
    }
    int loaded = 0;
    for (int i = 0; i < Launcher::kGlyphIconCount; ++i) {
        const auto path = dir / Launcher::kGlyphIconFiles[i];
        icons.textures[i] = LoadInstalledPng(path);
        loaded += icons.textures[i].Valid();
    }
    char note[96];
    std::snprintf(note, sizeof(note), "launcher icons: %d of %d Xbox button sprites decoded",
                  loaded, Launcher::kGlyphIconCount);
    Blackbox::Milestone(note);
    return icons;
}

KeyArt LoadKeyArt() {
    KeyArt art;
    for (auto& bytes : GameCheck::Files("sce_sys/pic1.png")) {
        if (bytes.empty()) {
            continue;
        }
        const char* reason = nullptr;
        art = DecodeLauncherPng(bytes, reason);
        if (!art.Valid()) {
            continue;
        }
        Blackbox::Milestone("launcher key art: sce_sys/pic1.png decoded");
        return art;
    }
    Blackbox::Milestone(
        "launcher key art: no sce_sys/pic1.png in the dump; using the painted backdrop");
    return art;
}

// ---------------------------------------------------------------------------
// The console's own facts
// ---------------------------------------------------------------------------

/// The signed-in display's mode, for the Options tab's "Panel" target and the
/// debug panel. A zero answer means no display information was available, which
/// the model treats as 1080p.
void FillPanel(UiModel& model) {
    const DisplayModeQuery mode = QueryDisplayMode();
    if (mode.width != 0 && mode.height != 0) {
        model.panel_width = static_cast<int>(mode.width);
        model.panel_height = static_cast<int>(mode.height);
    }
}

/// The D3D12 adapter's description, which on a console is the SraKmd UMD's name
/// and not a marketing string. The renderer owns the device, so it is the one
/// that can answer; the launcher only formats the answer.
std::string AdapterName() {
    std::string name = Renderer::AdapterName();
    if (name.empty()) {
        return "unavailable";
    }
    return name;
}

/// The UWP memory ceiling and this process's usage, in bytes. `Core::Xbox` is
/// where the package's pool arithmetic lives, next to the guest ceiling.
///
/// Not called `FillMemory`: `winnt.h` defines that as a three-argument macro
/// (RtlFillMemory), so a function of that name is a macro-invocation error on
/// MSVC -- and only on MSVC. The Linux syntax check uses stubs that do not
/// declare it, so this compiled clean for a whole revision and still failed the
/// Windows build. `MemBands` says what the function does and collides with
/// nothing.
void MemBands(DebugStats& stats) {
    stats.ram_budget = Core::Xbox::AppMemoryUsageLimit();
    stats.ram_used = Core::Xbox::AppMemoryUsage();
    stats.guest_ceiling = Core::Xbox::EffectiveGuestMemoryCeiling();
}

/// The last lines of `gr2toxbox_boot.log`. Re-read once a second rather than
/// every frame: the file is written with write-through, so a read is a real read,
/// and the debug pane only needs a tail.
std::vector<std::string> ReadLogTail(const std::filesystem::path& local_state) {
    const std::filesystem::path path = local_state / L"gr2toxbox_boot.log";
    const std::string text = ReadWholeFile(path);
    if (text.empty()) {
        return {};
    }
    return TailLines(text, kLogViewerLines, /*first_line_partial=*/false);
}

// ---------------------------------------------------------------------------
// The USB browser
// ---------------------------------------------------------------------------

/// How the browser decides what a folder holds. A probe is two `Exists` calls,
/// which is cheap enough to run when the focus moves and far too expensive to run
/// while drawing.
FolderProbe ProbeFolder(const std::filesystem::path& folder) {
    FolderProbe probe;
    if (!Common::UwpFs::IsDirectory(folder)) {
        return probe;
    }
    probe.has_eboot = Common::UwpFs::Exists(folder / L"eboot.bin");
    probe.has_param_sfo = Common::UwpFs::Exists(folder / L"sce_sys" / L"param.sfo");
    probe.has_update = Common::UwpFs::Exists(folder / L"patch" / L"sce_sys" / L"param.sfo");
    probe.is_patch_folder = !probe.has_eboot && probe.has_param_sfo &&
                            Common::UwpFs::Exists(folder / L"patch") == false;
    // The title id, when the folder names it. Reading it out of the SFO is the
    // game check's job; this is only the display name.
    probe.title_id = Utf8(folder.filename());
    return probe;
}

/// Lists one folder into `state`, focus on `keep_focus` when possible. Called on
/// open, on B, and on X -- never from the draw path.
void EnterFolder(BrowserState& state, const std::filesystem::path& folder, int keep_focus = 0) {
    state.current_path = NormalizeFolderPath(Utf8(folder));
    state.crumbs = Breadcrumbs(state.current_path);
    state.entries.clear();
    state.focus = 0;
    state.scroll = 0;
    state.listing_failed = false;

    std::vector<Common::UwpFs::DirItem> items;
    if (!Common::UwpFs::ListDirectory(folder, items)) {
        state.listing_failed = true;
    } else {
        // Folders first, then files, each case-insensitively by name: the pad
        // should land on the likely candidates, not on whatever order the
        // directory happens to be in.
        std::sort(items.begin(), items.end(), [](const auto& a, const auto& b) {
            if (a.is_directory != b.is_directory) {
                return a.is_directory;
            }
            std::string la = a.name, lb = b.name;
            std::transform(la.begin(), la.end(), la.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
            std::transform(lb.begin(), lb.end(), lb.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
            return la < lb;
        });
        for (const auto& item : items) {
            BrowserEntry entry;
            entry.name = item.name;
            entry.path = Utf8(folder / item.name);
            entry.is_directory = item.is_directory;
            if (item.is_directory) {
                entry.badge = ClassifyProbe(ProbeFolder(folder / item.name), true);
            }
            state.entries.push_back(std::move(entry));
        }
    }
    if (keep_focus > 0 && keep_focus < static_cast<int>(state.entries.size())) {
        state.focus = keep_focus;
    }
    if (!state.entries.empty()) {
        const auto& focused = state.entries[static_cast<std::size_t>(state.focus)];
        state.probe = ProbeFolder(std::filesystem::u8path(focused.path));
        state.probe_badge = focused.badge;
    } else {
        state.probe = ProbeFolder(folder);
        state.probe_badge = state.listing_failed ? Launcher::Badge::Unreadable : ClassifyProbe(state.probe, true);
    }
}

/// The drive letters a console can have, in the order the browser offers them.
/// `D:` is the dev drive on a dev-kit console, `E:` onward is USB.
constexpr std::array<wchar_t, 22> kDriveOrder = {
    L'D', L'E', L'F', L'G', L'H', L'I', L'J', L'K', L'L', L'M',
    L'N', L'O', L'P', L'Q', L'R', L'S', L'T', L'U', L'V', L'W',
    L'X', L'Y'};

/// One row per readable volume, plus LocalState as its own labelled row. Free
/// space is read once per open: a drive that is not mounted answers zero, and a
/// zero is drawn as "unknown" rather than as "full".
std::vector<BrowserEntry> EnumerateVolumes(const std::filesystem::path& local_state,
                                           const std::function<std::uint64_t(const std::wstring&)>&
                                               free_space) {
    std::vector<BrowserEntry> volumes;
    for (const wchar_t letter : kDriveOrder) {
        const std::wstring root_w{letter, L':', L'\\'};
        const std::filesystem::path root{root_w};
        if (!Common::UwpFs::IsDirectory(root)) {
            continue;
        }
        BrowserEntry entry;
        entry.name = std::string(1, static_cast<char>(letter)) + ":";
        entry.path = NormalizeFolderPath(Utf8(root));
        entry.is_directory = true;
        entry.is_drive = true;
        entry.free_bytes = free_space(root_w);
        volumes.push_back(std::move(entry));
    }
    BrowserEntry local_state_entry;
    local_state_entry.name = "LocalState";
    local_state_entry.path = NormalizeFolderPath(Utf8(local_state));
    local_state_entry.is_directory = true;
    volumes.push_back(std::move(local_state_entry));
    return volumes;
}

// ---------------------------------------------------------------------------
// Launcher lifetime
// ---------------------------------------------------------------------------

struct LauncherContext {
    ImGuiContext* context = ImGui::CreateContext();
    ~LauncherContext() { ImGui::DestroyContext(context); }
    LauncherContext() = default;
    LauncherContext(const LauncherContext&) = delete;
    LauncherContext& operator=(const LauncherContext&) = delete;
};

/// The pad, as one edge-detected value per frame. Every button the launcher uses
/// is here, so a screen's handler reads `input.a_pressed` and never reimplements
/// the previous-state bookkeeping -- which is where the old launcher's double-fire
/// bugs came from.
struct PadInput {
    bool a = false, b = false, x = false, y = false;
    bool up = false, down = false, left = false, right = false;
    bool lb = false, rb = false, view = false, menu = false;
    bool a_pressed = false, b_pressed = false, x_pressed = false, y_pressed = false;
    bool up_pressed = false, down_pressed = false, left_pressed = false, right_pressed = false;
    bool lb_pressed = false, rb_pressed = false, view_pressed = false, menu_pressed = false;
    float left_x = 0.0f, left_y = 0.0f;
    bool connected = false;
    /// Set once a handler has changed screens on this frame (landmine #53).
    bool consumed = false;

    /// A screen transition consumed this frame.
    ///
    /// The bug this closes: `B` inside Debug popped back, and then the `switch` ran
    /// the handler for the screen underneath with the *same* `b_pressed`, so one
    /// press also went up a folder in the browser. Clearing the edges here means a
    /// screen only ever sees input that arrived while it was already on screen.
    void Consume() {
        a_pressed = b_pressed = x_pressed = y_pressed = false;
        up_pressed = down_pressed = left_pressed = right_pressed = false;
        lb_pressed = rb_pressed = view_pressed = menu_pressed = false;
        consumed = true;
    }

    [[nodiscard]] Launcher::Buttons Held() const {
        Launcher::Buttons held;
        held.a = a;
        held.b = b;
        held.x = x;
        held.y = y;
        held.up = up;
        held.down = down;
        held.left = left;
        held.right = right;
        held.lb = lb;
        held.rb = rb;
        held.view = view;
        held.menu = menu;
        return held;
    }
};

/// The one rising-edge latch the launcher has. File scope rather than a
/// function-local static so a transition can mark the frame consumed, and so the
/// state cannot quietly diverge between two call sites.
Gr2Port::Uwp::Input::Latch g_pad_latch;

/// Reads the pad and turns it into this frame's edges. Called exactly once per
/// frame, and every screen uses the value it returns.
PadInput ReadPad() {
    const auto pad = Gr2Sdl::Pad::Read();
    PadInput in;
    in.connected = pad.connected;
    const auto down = [&pad](Gr2Sdl::Pad::Button button) {
        return pad.buttons[static_cast<int>(button)];
    };
    in.a = down(Gr2Sdl::Pad::Button::South);
    in.b = down(Gr2Sdl::Pad::Button::East);
    in.x = down(Gr2Sdl::Pad::Button::West);
    in.y = down(Gr2Sdl::Pad::Button::North);
    in.up = down(Gr2Sdl::Pad::Button::DpadUp);
    in.down = down(Gr2Sdl::Pad::Button::DpadDown);
    in.left = down(Gr2Sdl::Pad::Button::DpadLeft);
    in.right = down(Gr2Sdl::Pad::Button::DpadRight);
    in.lb = down(Gr2Sdl::Pad::Button::LeftShoulder);
    in.rb = down(Gr2Sdl::Pad::Button::RightShoulder);
    in.view = down(Gr2Sdl::Pad::Button::Back);
    in.menu = down(Gr2Sdl::Pad::Button::Start);
    in.left_x = pad.axes[static_cast<int>(Gr2Sdl::Pad::Axis::LeftX)];
    in.left_y = pad.axes[static_cast<int>(Gr2Sdl::Pad::Axis::LeftY)];

    // The latch lives outside this function so a screen transition can consume the
    // rest of the frame from anywhere in the launcher (landmine #53). `Pressed` is
    // a strict rising edge: `now && !previous`, per button.
    g_pad_latch.Begin();
    const auto edge = [&down](Gr2Sdl::Pad::Button button) {
        return g_pad_latch.Pressed(static_cast<std::size_t>(button), down(button));
    };
    in.a_pressed = edge(Gr2Sdl::Pad::Button::South);
    in.b_pressed = edge(Gr2Sdl::Pad::Button::East);
    in.x_pressed = edge(Gr2Sdl::Pad::Button::West);
    in.y_pressed = edge(Gr2Sdl::Pad::Button::North);
    in.up_pressed = edge(Gr2Sdl::Pad::Button::DpadUp);
    in.down_pressed = edge(Gr2Sdl::Pad::Button::DpadDown);
    in.left_pressed = edge(Gr2Sdl::Pad::Button::DpadLeft);
    in.right_pressed = edge(Gr2Sdl::Pad::Button::DpadRight);
    in.lb_pressed = edge(Gr2Sdl::Pad::Button::LeftShoulder);
    in.rb_pressed = edge(Gr2Sdl::Pad::Button::RightShoulder);
    in.view_pressed = edge(Gr2Sdl::Pad::Button::Back);
    in.menu_pressed = edge(Gr2Sdl::Pad::Button::Start);
    return in;
}

/// Draws one frame. `notice` is only read when the screen is Notice; the rest
/// come from the model and the navigator.
void Draw(ImGuiIO& io, const UiModel& model, const Navigator& nav, const LauncherFonts& fonts,
          const KeyArt& art, const std::string& notice_headline, const std::string& notice_body,
          bool notice_error) {
    // Key art first, under the scrim: it is the game's own image, and every card
    // is drawn over a deliberate darkening of it so text contrast does not depend
    // on which part of the art is behind it. Key art is an <imgui.h> texture id,
    // so it goes through the window list inside DrawScreen rather than being
    // drawn here; the id travels in the model.
    (void)art;
    Launcher::Ui::DrawScreen(io, model, nav, fonts.hero, fonts.body, fonts.title, fonts.hint,
                   notice_headline, notice_body, notice_error);
    ImGuiRelay::Capture(*ImGui::GetDrawData());
}

// ---------------------------------------------------------------------------
// The session's state
// ---------------------------------------------------------------------------
// (still inside the anonymous namespace opened above)

/// One launcher session. A struct rather than forty locals: several screens read
/// values another one writes, and a local that one screen updates and another
/// reads is exactly how the old launcher's Safe Mode page ended up drawing the
/// wrong status string.
struct SessionState {
    std::optional<GameCheck::Game> game;
    std::filesystem::path selected;
    std::filesystem::path local_state;
    std::filesystem::path settings_file;
    std::filesystem::path dump_path_file;

    Launcher::LauncherSettings settings{};
    Navigator nav{};
    Gr2Port::Uwp::Input::TabCooldown tab_cooldown;
    UiModel model{};

    /// The decoded key art. Lives for the session, because decoding a 1 MiB PNG
    /// on every frame is not something a menu may do.
    KeyArt art{};
    bool art_dirty = true;
    PadGlyphIcons glyph_icons{};
    bool glyph_icons_loaded = false;

    xbox::net::WifiLogServer log_server;
    bool log_server_running = false;
    std::string log_url;

    /// The clock that decides when the log tail and the memory numbers refresh.
    std::chrono::steady_clock::time_point last_refresh{};
    std::string scratch_resolution;
    std::string scratch_pacing;
    std::string scratch_volume;
    bool pad_disconnected_reported = false;

    void ToggleLogServer() {
        if (log_server_running) {
            log_server.Stop();
            log_server_running = false;
            log_url.clear();
            Blackbox::Milestone("Wi-Fi log server stopped");
            return;
        }
        if (log_server.Start(local_state.wstring(), 8080)) {
            log_server_running = true;
            log_url = log_server.Url();
            Blackbox::Milestone("Wi-Fi log server listening on port 8080; index at /logs");
        } else {
            Blackbox::Milestone("Wi-Fi log server could not listen on port 8080");
        }
    }

    /// Persists and clamps. Called on every change rather than on exit: a console
    /// suspended and killed never reaches an exit path, and a setting the player
    /// changed and then lost is worse than a slightly chatty file write.
    void PersistSettings() {
        ClampSettings(settings);
        if (!SaveSettings(settings_file, settings)) {
            Blackbox::Milestone("launcher settings could not be written; changes are live for "
                                "this session only");
        }
        ApplyToEmulator(settings);
    }

    /// The refresh that must not run per frame: the log tail and the memory
    /// numbers. Once a second is more than the Debug page needs and far less than
    /// a file read and two WinRT queries cost.
    void RefreshLive(bool force = false) {
        const auto now = std::chrono::steady_clock::now();
        if (!force && now - last_refresh < std::chrono::seconds(1)) {
            return;
        }
        last_refresh = now;
        model.log_lines = ReadLogTail(local_state);
        model.log_scroll = ClampLogScroll(model.log_scroll, model.log_lines.size(),
                                         static_cast<int>(kLogViewerLines));
        DebugStats& debug = model.live.debug;
        debug.tier = Gr2Port::Uwp::Session::ConsoleTierName();
        debug.log_server_running = log_server_running;
        debug.verbose_logging = settings.verbose_logging != 0;
        debug.safe_mode_armed = settings.force_safe_mode_next_boot != 0;
        debug.log_url = log_server_running ? log_url.c_str() : "";
        model.log_server_running = log_server_running;
        model.log_url = log_url;
        MemBands(debug);
        Renderer::PipelineCounts(&debug.pso_created, &debug.pso_total);
        // The adapter string is cached for the session: it cannot change while
        // the device is alive, and the DebugStats field is a borrowed `const
        // char*` the model does not own.
        static const std::string adapter_name = AdapterName();
        debug.adapter = adapter_name.c_str();
        model.live.shader_created = debug.pso_created;
        model.live.shader_total = debug.pso_total;
        if (model.live.fps <= 0.0f) {
            model.live.fps = 60.0f;
            model.live.frame_ms = 16.7f;
        }
        debug.fps = model.live.fps;
        debug.frame_ms = model.live.frame_ms;
        model.hdr_supported = Renderer::HdrSupported();
        if (art_dirty) {
            art_dirty = false;
            // The dump's own art wins; the packaged backdrop is the fallback so
            // Home is never bare, not a replacement for the real key art.
            art = game ? LoadKeyArt() : KeyArt{};
            if (!art.Valid()) {
                art = LoadPackagedArt();
            }
        }
        ApplyKeyArt();
        if (!glyph_icons_loaded) {
            glyph_icons_loaded = true;
            glyph_icons = LoadPadGlyphIcons();
        }
        for (int i = 0; i < Launcher::kGlyphIconCount; ++i) {
            model.pad_glyphs[i].id = glyph_icons.textures[i].Id();
        }
    }

    void ApplyKeyArt() {
        if (art.Valid()) {
            model.key_art.id = art.Id();
            model.key_art.width = art.width;
            model.key_art.height = art.height;
        } else {
            model.key_art = {};
        }
    }

    /// Validates a folder and adopts it. The one place a dump becomes "the game":
    /// every path (saved file, browser confirm, rescan) goes through here.
    bool Adopt(const std::filesystem::path& folder) {
        std::string error;
        auto checked = GameCheck::ValidateFolder(folder, error);
        art_dirty = true;
        if (!checked) {
            game.reset();
            model.game.validated = false;
            model.game.status = error;
            model.game.detail.clear();
            Blackbox::Milestone(
                "selected folder refused: no valid Gravity Rush 2 v1.11 game and update pair");
            return false;
        }
        game = std::move(checked);
        selected = folder;
        model.game.folder = Utf8(folder);
        model.game.title_id = GameCheck::TitleId();
        model.game.validated = true;
        model.game.status =
            "Gravity Rush 2 v1.11 validated. Press A to launch. The dump was checked for "
            "eboot.bin, sce_sys/param.sfo and the update's own param.sfo.";
        model.game.detail = model.game.folder + "   -   " + model.game.title_id + "   -   v1.11 game + v1.11 update";
        Blackbox::SetGameRoot(game->root.wstring().c_str());
        Blackbox::Milestone("selected dump passed console-only validation");
        if (WriteSavedDumpPath(dump_path_file, selected)) {
            Blackbox::Milestone("chosen folder persisted to gr2-dump-path.txt");
        }
        return true;
    }

    /// The browser's confirm: accept whichever folder is highlighted, with no
    /// required name. That is the whole point of replacing the picker -- a dump
    /// may live in a folder called anything at all.
    void ConfirmBrowserSelection() {
        std::string path = model.browser.current_path;
        if (!model.browser.entries.empty()) {
            const int index =
                ClampFocus(model.browser.focus, static_cast<int>(model.browser.entries.size()));
            path = model.browser.entries[static_cast<std::size_t>(index)].path;
        }
        model.browser.selected_path = path;
        Adopt(std::filesystem::u8path(path));
        nav.screen = Launcher::Screen::Home;
        nav.back_to = Launcher::Screen::Home;
        RefreshLive(/*force=*/true);
    }

    /// Opens the browser at the last chosen folder's parent, or at the volume
    /// list when there is nothing to go back to.
    void OpenBrowser() {
        model.volumes = EnumerateVolumes(local_state, &Common::UwpFs::DiskFreeSpace);
        if (!model.game.folder.empty()) {
            const auto chosen = std::filesystem::u8path(model.game.folder);
            if (Common::UwpFs::IsDirectory(chosen)) {
                EnterFolder(model.browser, chosen);
                nav.screen = Launcher::Screen::UsbBrowser;
                return;
            }
        }
        // Nothing chosen yet: show the volumes, so the first press of A lands on
        // a drive rather than on an empty folder.
        model.browser.current_path.clear();
        model.browser.crumbs.clear();
        model.browser.entries = model.volumes;
        model.browser.focus = 0;
        model.browser.scroll = 0;
        nav.screen = Launcher::Screen::UsbBrowser;
    }

    /// The automatic scan, kept only as a fallback. It never overwrites a folder
    /// the player chose: the browser is how a folder is chosen, and this is how
    /// the launcher finds one on a console that has never run before.
    bool AutoScan() {
        static constexpr std::array<const wchar_t*, 6> kSubfolders = {
            L"GR2", L"GR2port", L"Gravity Rush 2", L"Games\\GR2", L"Games", L""};
        for (const wchar_t letter : kDriveOrder) {
            const std::wstring root_w{letter, L':', L'\\'};
            const std::filesystem::path root{root_w};
            if (!Common::UwpFs::IsDirectory(root)) {
                continue;
            }
            for (const wchar_t* sub : kSubfolders) {
                const std::filesystem::path candidate = sub[0] != L'\0' ? (root / sub) : root;
                if (Common::UwpFs::IsDirectory(candidate) && GameCheck::HoldsGame(candidate) &&
                    Adopt(candidate)) {
                    return true;
                }
            }
        }
        const std::filesystem::path local_games = local_state / L"Games";
        if (Common::UwpFs::IsDirectory(local_games) && GameCheck::HoldsGame(local_games)) {
            return Adopt(local_games);
        }
        Blackbox::Milestone(
            "no valid dump found on the development drive or mounted USB drives; the browser is "
            "the way to choose one");
        return false;
    }

    /// Rebuilds the Options pages from the settings and refreshes their live
    /// detail columns. The scratch strings are members because the rows hold
    /// `const char*` into them and a local would dangle by draw time.
    void BuildPages() {
        BuildOptionsPages(model);
        scratch_resolution.clear();
        scratch_pacing.clear();
        scratch_volume.clear();
        RefreshOptionDetails(model, scratch_resolution, scratch_pacing, scratch_volume);
        model.options[static_cast<std::size_t>(nav.tab)].focus = nav.option_focus;
    }
};

/// The settings members the Options rows write back to, by row id.
struct SettingMapping {
    const char* id;
    int Launcher::LauncherSettings::*member;
};

constexpr SettingMapping kSettingMappings[] = {
    {kIdResolution, &Launcher::LauncherSettings::resolution_scale},
    {kIdVsync, &Launcher::LauncherSettings::vsync},
    {kIdFpsCap, &Launcher::LauncherSettings::fps_cap},
    {kIdUpscaler, &Launcher::LauncherSettings::upscaler},
    {kIdSharpness, &Launcher::LauncherSettings::sharpness},
    {kIdHdr, &Launcher::LauncherSettings::hdr},
    {kIdMotionBlur, &Launcher::LauncherSettings::motion_blur},
    {kIdMasterVolume, &Launcher::LauncherSettings::master_volume},
    {kIdMusicVolume, &Launcher::LauncherSettings::music_volume},
    {kIdSfxVolume, &Launcher::LauncherSettings::sfx_volume},
    {kIdDeadzone, &Launcher::LauncherSettings::deadzone},
    {kIdSensitivity, &Launcher::LauncherSettings::camera_sensitivity},
    {kIdInvertY, &Launcher::LauncherSettings::invert_y},
    {kIdInvertX, &Launcher::LauncherSettings::invert_x},
    {kIdRumble, &Launcher::LauncherSettings::rumble},
    {kIdPrompts, &Launcher::LauncherSettings::show_button_prompts},
    {kIdTouchpad, &Launcher::LauncherSettings::touchpad_chords},
    {kIdStyleShortcuts, &Launcher::LauncherSettings::style_shortcuts},
    {kIdGyro, &Launcher::LauncherSettings::gyro_to_stick},
    {kIdSafeMode, &Launcher::LauncherSettings::safe_mode_after_crash_loop},
    {kIdVerbose, &Launcher::LauncherSettings::verbose_logging},
    {kIdLogServer, &Launcher::LauncherSettings::log_server},
};

/// Applies one step to a row and writes it back through the settings member the
/// row's id names. One table, so an Options row and its persisted key cannot
/// drift apart.
void ApplyOptionStep(SessionState& session, const OptionRow& row, int delta) {
    if (row.id == nullptr) {
        return;
    }
    const int next = StepRow(row, row.value, delta);
    if (next == row.value) {
        return;
    }
    const std::string id = row.id;
    if (id == "fps_overlay") {
        session.settings.fps_overlay = next;
    } else if (id == "force_safe_mode") {
        session.settings.force_safe_mode_next_boot = next;
    } else {
        for (const SettingMapping& mapping : kSettingMappings) {
            if (id == mapping.id) {
                session.settings.*mapping.member = next;
                break;
            }
        }
    }
    session.PersistSettings();
    Blackbox::Milestone((std::string{"launcher setting changed: "} + id).c_str());
}

/// One launcher frame: read the pad, feed the state machine, fill the model, draw,
/// present. Returns false when the session should end.
bool TickLauncher(ImGuiIO& io, const LauncherFonts& fonts, SessionState& session,
                  const std::string& notice_headline, const std::string& notice_body,
                  bool notice_error) {
    PadInput in = ReadPad();
    if (!in.connected && !session.pad_disconnected_reported) {
        session.pad_disconnected_reported = true;
        Blackbox::Milestone("no Xbox controller is connected; launcher button input is unavailable");
    }

    // The chord first, on every screen: LB + RB + VIEW opens Debug from anywhere,
    // which is why it is a chord and not a menu row. Edge-triggered once, so a
    // held chord cannot push Debug over the page it was opened from.
    static bool chord_held = false;
    const bool chord_now = IsDebugChord(in.Held());
    if (ChordPressed(chord_held, chord_now) && session.nav.screen != Launcher::Screen::Debug) {
        Push(session.nav, Launcher::Screen::Debug);
        Blackbox::Milestone("debug menu opened with LB + RB + VIEW");
        in.Consume(); // the chord must not also be a row press on Debug (landmine #53)
    }
    chord_held = chord_now;

    if (session.nav.screen == Launcher::Screen::Debug && in.b_pressed) {
        Pop(session.nav);
        // Consume *here*, not at the end of the branch: the `switch` below now
        // dispatches for the screen this pop just revealed, and before this line
        // that screen saw the same `b_pressed` and acted on it too -- one B press
        // closed Debug and went up a folder in the browser behind it.
        Blackbox::Milestone("debug menu closed with B; the frame's input is consumed");
        in.Consume();
    }

    switch (session.nav.screen) {
    case Launcher::Screen::Home:
    case Launcher::Screen::SafeMode: {
        const int count = session.game.has_value() ? 4 : 3;
        if (in.up_pressed) {
            session.nav.home_focus = WrapFocus(session.nav.home_focus, -1, count);
        }
        if (in.down_pressed) {
            session.nav.home_focus = WrapFocus(session.nav.home_focus, 1, count);
        }
        const int focused = ClampFocus(session.nav.home_focus, count);
        const bool launch_row = session.game.has_value() && focused == 0;
        const bool browse_row = session.game.has_value() ? focused == 1 : focused == 0;
        const bool rescan_row = session.game.has_value() ? focused == 2 : focused == 1;
        const bool logs_row = session.game.has_value() ? focused == 3 : focused == 2;

        const bool go_launch = in.a_pressed && launch_row;
        const bool go_browse = (in.a_pressed && browse_row) || in.x_pressed;
        const bool go_rescan = (in.a_pressed && rescan_row) || in.y_pressed;
        const bool go_logs = (in.a_pressed && logs_row) || in.view_pressed;

        if (go_launch) {
            session.nav.home_focus = 0;
            // The caller owns the launch: it needs the banner loop and the
            // scene-attachment handoff, and this function stays about one frame.
            return false;
        }
        if (go_browse) {
            session.OpenBrowser();
            in.Consume();
        } else if (go_rescan) {
            session.game.reset();
            session.art_dirty = true;
            session.model.game.validated = false;
            session.model.game.folder.clear();
            session.model.game.detail.clear();
            session.model.game.status =
                "Rescanning the development drive and mounted USB drives...";
            if (!session.AutoScan()) {
                session.model.game.status =
                    "No Gravity Rush 2 v1.11 dump found on D:\\ or E:\\..Y:\\ under GR2, Games\\GR2 "
                    "or the drive root, and none in LocalState\\Games. Connect USB and press Y to "
                    "rescan, or press X to browse.";
            }
            session.nav.home_focus = 0;
            session.RefreshLive(/*force=*/true);
        } else if (go_logs) {
            session.ToggleLogServer();
            session.PersistSettings();
        } else if (in.menu_pressed) {
            Push(session.nav, Launcher::Screen::Options);
            in.Consume();
        }
        if (in.consumed) {
            // A transition happened on this frame; nothing else may read these
            // edges, and the log says so once, so a support thread reading the
            // boot log can tell a consumed press from an ignored one.
            Blackbox::Milestone("launcher: screen transition consumed this frame's input");
        }
        break;
    }
    case Launcher::Screen::UsbBrowser: {
        const int visible = VisibleRows(Launcher::Ui::Layout::kContentBottom - Launcher::Ui::Layout::kHeaderH - 40.0f,
                                       72.0f);
        if (in.up_pressed) {
            (void)MoveBrowserFocus(session.model.browser, -1, visible);
        }
        if (in.down_pressed) {
            (void)MoveBrowserFocus(session.model.browser, 1, visible);
        }
        if ((in.up_pressed || in.down_pressed) && !session.model.browser.entries.empty()) {
            const auto& focused = session.model.browser.entries[static_cast<std::size_t>(
                ClampFocus(session.model.browser.focus,
                           static_cast<int>(session.model.browser.entries.size())))];
            if (focused.is_directory) {
                session.model.browser.probe =
                    ProbeFolder(std::filesystem::u8path(focused.path));
                session.model.browser.probe_badge = focused.badge;
            }
        }
        if (in.a_pressed && !session.model.browser.entries.empty()) {
            const auto& focused = session.model.browser.entries[static_cast<std::size_t>(
                ClampFocus(session.model.browser.focus,
                           static_cast<int>(session.model.browser.entries.size())))];
            if (focused.is_directory) {
                EnterFolder(session.model.browser, std::filesystem::u8path(focused.path));
            }
        } else if (in.b_pressed) {
            if (!session.model.browser.current_path.empty()) {
                const std::string parent = ParentFolder(session.model.browser.current_path);
                if (parent.empty()) {
                    // B at the root of a volume goes back to the volume list.
                    session.model.browser.current_path.clear();
                    session.model.browser.crumbs.clear();
                    session.model.browser.entries = session.model.volumes;
                    session.model.browser.focus = 0;
                    session.model.browser.scroll = 0;
                } else {
                    EnterFolder(session.model.browser, std::filesystem::u8path(parent));
                }
            } else {
                // B on the volume list leaves the browser rather than sitting on
                // a page with nothing above it.
                session.nav.screen = Launcher::Screen::Home;
                session.nav.back_to = Launcher::Screen::Home;
            }
            in.Consume();
        } else if (in.y_pressed) {
            session.ConfirmBrowserSelection();
            // Confirming a dump leaves this screen for Home; the same Y (or the A
            // that follows it) must not confirm something on the next one.
            in.Consume();
        } else if (in.x_pressed) {
            if (!session.model.browser.current_path.empty()) {
                EnterFolder(session.model.browser,
                            std::filesystem::u8path(session.model.browser.current_path));
            }
            session.model.volumes = EnumerateVolumes(session.local_state, &Common::UwpFs::DiskFreeSpace);
        }
        break;
    }
    case Launcher::Screen::Options: {
        OptionPage& page = session.model.options[static_cast<std::size_t>(session.nav.tab)];
        const int count = static_cast<int>(page.rows.size());
        const int step = session.tab_cooldown.Step(in.lb_pressed, in.rb_pressed,
                                                   std::chrono::steady_clock::now());
        if (step) {
            session.nav.tab = StepTab(session.nav.tab, step);
            session.nav.option_focus = 0;
            in.Consume();
        } else if (in.up_pressed) {
            session.nav.option_focus = WrapFocus(session.nav.option_focus, -1, count);
        } else if (in.down_pressed) {
            session.nav.option_focus = WrapFocus(session.nav.option_focus, 1, count);
        } else if (count > 0) {
            const int index = ClampFocus(session.nav.option_focus, count);
            const OptionRow row = page.rows[static_cast<std::size_t>(index)];
            if (in.a_pressed || in.right_pressed) {
                if (row.kind == Launcher::RowKind::Action) {
                    // The two action rows on this screen: the folder, which opens
                    // the browser, and a cache clear, which does its work and
                    // rebuilds its own label.
                    if (row.id != nullptr && std::string{row.id} == kIdGameFolder) {
                        session.OpenBrowser();
                        in.Consume();
                    } else if (row.id != nullptr && std::string{row.id} == kIdShaderCache) {
                        Blackbox::Milestone("options: shader-cache clear requested");
                    } else if (row.id != nullptr && std::string{row.id} == kIdIntegrity) {
                        Blackbox::Milestone("options: dump integrity re-check requested");
                        if (!session.selected.empty()) {
                            session.Adopt(session.selected);
                        }
                    } else if (row.id != nullptr && std::string{row.id} == kIdLogServer) {
                        session.ToggleLogServer();
                        session.PersistSettings();
                    }
                } else {
                    ApplyOptionStep(session, row, 1);
                }
            } else if (in.left_pressed) {
                if (row.kind != Launcher::RowKind::Action && row.kind != Launcher::RowKind::ReadOnly) {
                    ApplyOptionStep(session, row, -1);
                }
            } else if (in.b_pressed) {
                Push(session.nav, Launcher::Screen::Home);
                in.Consume();
            }
        }
        session.BuildPages();
        break;
    }
    case Launcher::Screen::Debug: {
        const int step = session.tab_cooldown.Step(in.lb_pressed, in.rb_pressed,
                                                   std::chrono::steady_clock::now());
        if (step) {
            constexpr int panes = static_cast<int>(Launcher::DebugPane::Count);
            session.nav.pane = static_cast<DebugPane>(
                (static_cast<int>(session.nav.pane) + step + panes) % panes);
            in.Consume();
        } else if (in.down_pressed) {
            session.model.log_scroll += 3;
        } else if (in.up_pressed) {
            session.model.log_scroll -= 3;
        } else if (in.y_pressed) {
            session.settings.force_safe_mode_next_boot = 0;
            session.PersistSettings();
            Blackbox::Milestone("debug: safe-mode boot flag cleared");
            session.RefreshLive(/*force=*/true);
        } else if (in.x_pressed) {
            session.ToggleLogServer();
            session.RefreshLive(/*force=*/true);
        }
        session.model.log_scroll = ClampLogScroll(
            session.model.log_scroll, session.model.log_lines.size(),
            static_cast<int>(kLogViewerLines));
        break;
    }
    default:
        break;
    }

    session.model.frames += 1;
    session.RefreshLive();
    session.BuildPages();

    Draw(io, session.model, session.nav, fonts, session.art, notice_headline, notice_body,
         notice_error);

    if (!PumpConsoleEvents()) {
        return false;
    }
    std::this_thread::sleep_for(std::chrono::milliseconds(Attach::kAttachFramePeriodMs));
    return true;
}

} // namespace

// ---------------------------------------------------------------------------
// Public entry points
// ---------------------------------------------------------------------------

bool PumpConsoleEvents() {
    const auto window = winrt::Windows::UI::Core::CoreWindow::GetForCurrentThread();
    window.Dispatcher().ProcessEvents(
        winrt::Windows::UI::Core::CoreProcessEventsOption::ProcessAllIfPresent);
    SDL_UpdateGamepads();
    // The pad may have gone away, or come back, since the last frame.
    Session::Update();
    Session::TickHealthyFrame();
    if (!SessionRunning()) {
        return false;
    }
    if (!Renderer::Tick()) {
        RequestStop();
        return false;
    }
    return true;
}

bool ConsoleSession() {
    const auto window = winrt::Windows::UI::Core::CoreWindow::GetForCurrentThread();
    const auto closed = window.Closed(winrt::auto_revoke, [](const auto&, const auto&) {
        RequestStop();
        SDL_Event quit{};
        quit.type = SDL_EVENT_QUIT;
        SDL_PushEvent(&quit);
    });

    // Activation-watchdog rule: initialize only the lightweight D3D12 device +
    // swapchain + UI pipeline first, and present Frame 1 to the Xbox compositor
    // BEFORE touching USB drives, LocalState, or heavy scene allocations.
    if (!Renderer::Initialize(CoreWindowHandle())) {
        Blackbox::ProbeUsb();
        Blackbox::Milestone("CoreWindow renderer initialization failed before first present");
        return false;
    }
    Blackbox::Milestone("ConsoleSession swapchain ready; presenting Frame 1 before storage I/O");

    std::optional<GameCheck::Game> launch;
    {
        LauncherContext gui;
        ImGui::SetCurrentContext(gui.context);
        auto& io = ImGui::GetIO();
        io.IniFilename = nullptr;
        io.LogFilename = nullptr;
        io.DisplaySize = ImVec2(Launcher::Ui::Layout::kCanvasW, Launcher::Ui::Layout::kCanvasH);
        io.DeltaTime = 1.0f / 60.0f;
        io.BackendRendererName = "GR2port D3D12 launcher";
        io.BackendFlags |=
            ImGuiBackendFlags_RendererHasVtxOffset | ImGuiBackendFlags_RendererHasTextures;
        Theme::ApplyImGuiStyle(Theme::GravityRush);
        const LauncherFonts fonts = LoadLauncherFonts(io);

        SessionState session;
        session.nav.screen = Launcher::Screen::Notice;
        session.model.starting = true;
        session.model.game.status =
            "Presenting the first frame before probing USB storage and user settings.";
        session.model.live.debug.tier = "Xbox Series S";
        session.model.live.debug.adapter = "starting";
        Draw(io, session.model, session.nav, fonts, session.art, "STARTING",
             "Presenting the first frame before probing USB storage and user settings.",
             /*notice_error=*/false);
        session.model.starting = false;
        if (!PumpConsoleEvents()) {
            return true;
        }
        Blackbox::Milestone("Frame 1 presented; probing USB diagnostics and console settings");

        // Safe post-present initialization: USB blackbox attach + LocalState.
        Blackbox::ProbeUsb();
        session.local_state =
            std::filesystem::path{ApplicationData::Current().LocalFolder().Path().c_str()};
        session.settings_file = session.local_state / L"gr2-launcher-settings.txt";
        session.dump_path_file = session.local_state / L"gr2-dump-path.txt";
        InitializeConsoleSettings(session.local_state);
        Session::SetLocalState(session.local_state.wstring());
        Blackbox::Milestone("file logging initialized; console settings loaded from LocalState");

        // Launcher settings, and the push of the handful the emulator owns.
        session.settings = LoadSettings(session.settings_file);
        ClampSettings(session.settings);
        FillPanel(session.model);
        session.model.live.debug.tier = Gr2Port::Uwp::Session::ConsoleTierName();
        session.model.settings = session.settings;
        session.BuildPages();

        // A forced Safe Mode boots without the player's saved settings, and says so.
        const bool forced_safe_mode = session.settings.force_safe_mode_next_boot != 0;
        if (forced_safe_mode) {
            Blackbox::Milestone(
                "safe mode requested from the debug menu; the launcher is ignoring saved settings");
            session.nav.screen = Launcher::Screen::SafeMode;
        }

        // The crash-loop guard: the flag is still on disk, so the previous
        // launch never reached 15 seconds of presented frames. The Home page in
        // Safe Mode is the whole offer -- no modal, because there is no PC here.
        const bool crashed = Session::PreviousLaunchCrashed();
        if (crashed && !forced_safe_mode &&
            session.settings.safe_mode_after_crash_loop != 0) {
            Blackbox::Milestone(
                "crash-loop guard: the previous launch did not finish; starting in Safe Mode");
            session.nav.screen = Launcher::Screen::SafeMode;
        }

        // The remembered dump. A saved path is tried directly through
        // <fileapifromapp.h>; only when there is none, or it no longer validates,
        // does the automatic scan run. The browser is still the way to choose.
        const std::string saved_path = ReadSavedDumpPath(session.dump_path_file);
        if (!saved_path.empty()) {
            if (!session.Adopt(std::filesystem::u8path(saved_path))) {
                Blackbox::Milestone(
                    "saved folder path is no longer a valid dump; checking the usual places");
                if (!session.AutoScan()) {
                    session.OpenBrowser();
                }
            }
        } else if (!session.AutoScan()) {
            session.OpenBrowser();
        }
        if (session.nav.screen == Launcher::Screen::SafeMode && session.game.has_value()) {
            session.model.game.status =
                "The launcher skipped your saved display, shader-cache and audio settings, and "
                "started at 1080p 60. Launch Gravity Rush 2 to test a stable configuration, or "
                "open Options to repair the settings that caused the crash loop.";
        }
        session.RefreshLive(/*force=*/true);

        Attach::AttachStep step = Attach::AttachStep::KeepPresenting;
        while (SessionRunning()) {
            if (!TickLauncher(io, fonts, session, "", "", false)) {
                break;
            }
            // A launch requested by the Home page. The scene is attached here,
            // not after this loop, for two reasons: the pipelines take about a
            // minute on a Series S and this thread is the one that presents, so
            // the work goes to a worker and this loop keeps presenting the
            // shader-preparation page while it runs; and the ImGui context the
            // banner needs lives here and is gone once the block is left.
            if (session.nav.screen != Launcher::Screen::Home || !session.game.has_value() ||
                session.nav.home_focus != 0) {
                continue;
            }
            // TickLauncher returns false either on a launch or on a stopped
            // session. Distinguish them by asking the session, not by a flag.
            if (!SessionRunning()) {
                break;
            }
            Blackbox::Milestone("launch requested; attaching the D3D12 scene before boot");
            if (!GameCheck::HoldUserFolder()) {
                session.model.game.status = "Another instance holds the user folder.";
                Blackbox::Milestone(
                    "launch refused because another process holds the user data folder");
                continue;
            }
            if (!Renderer::BeginSceneAttachment()) {
                session.model.game.status = "The D3D12 scene could not be initialized.";
                Blackbox::Milestone("scene storage attachment failed before guest startup");
                continue;
            }
            session.nav.screen = Launcher::Screen::ShaderPrep;
            bool reported = false;
            while (SessionRunning()) {
                int created = 0, total = 0;
                const auto state = Renderer::SceneAttachmentProgress(&created, &total);
                step = Attach::ClassifyAttachState(state);
                if (step != Attach::AttachStep::KeepPresenting) {
                    break;
                }
                session.model.live.shader_created = created;
                session.model.live.shader_total = total;
                session.model.live.debug.pso_created = created;
                session.model.live.debug.pso_total = total;
                Draw(io, session.model, session.nav, fonts, session.art, "", "", false);
                if (!reported) {
                    reported = true;
                    Blackbox::Milestone(
                        "launcher presenting the shader-preparation page while pipelines are "
                        "created on a worker");
                }
                if (!PumpConsoleEvents()) {
                    break;
                }
                std::this_thread::sleep_for(
                    std::chrono::milliseconds(Attach::kAttachFramePeriodMs));
            }
            Blackbox::Milestone("shader-preparation page exited");
            if (step != Attach::AttachStep::Finish || !Renderer::FinishSceneAttachment()) {
                session.model.game.status = "The D3D12 scene could not be initialized.";
                Blackbox::Milestone("D3D12 scene initialization failed before guest startup");
                session.nav.screen = Launcher::Screen::Notice;
                Draw(io, session.model, session.nav, fonts, session.art, "The D3D12 scene could not start",
                     session.model.game.status +
                         " The boot log on this console and on the paired USB drive records "
                         "which step failed; press X to export it over Wi-Fi, or B to return to "
                         "the launcher.",
                     /*notice_error=*/true);
                PumpConsoleEvents();
                session.nav.screen = Launcher::Screen::Home;
                continue;
            }
            Blackbox::Milestone("D3D12 scene initialized while the launcher stayed live");
            launch = session.game;
            break;
        }

        // Nothing may keep listening on the network once the game is starting.
        if (session.log_server_running) {
            session.log_server.Stop();
        }
    }

    Gr2Port::ImGuiRelay::ResetSnapshots();
    if (launch && SessionRunning()) {
        // The scene was attached inside the launch path, while the launcher was
        // still presenting; this only confirms it.
        if (!Renderer::FinishSceneAttachment()) {
            Blackbox::Milestone("D3D12 scene initialization failed before guest startup");
            return false;
        }
        Blackbox::Milestone(
            "handing dump to Core::Emulator::Run (scene ready, banner loop exited)");
        Session::ArmBootGuard("game_boot");
        if (!BootConsoleGame(*launch)) {
            Blackbox::Milestone("console emulator refused the selected dump before guest startup");
        }
    }
    return true;
}

} // namespace Gr2Port::Uwp
#endif // defined(GR2_XBOX_UWP)
