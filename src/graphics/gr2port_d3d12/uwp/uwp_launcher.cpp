// SPDX-License-Identifier: GPL-2.0-or-later
#if defined(GR2_XBOX_UWP)
#include "graphics/gr2port_d3d12/uwp/uwp_main.h"
#include "graphics/gr2port_d3d12/uwp/console_boot.h"
#include "graphics/gr2port_d3d12/presenter.h"
#include "graphics/gr2port_d3d12/imgui_snapshot.h"
#include "graphics/gr2port/backend.h"
#include "core/game_check/game_check.h"
#include "uwp/sdl3_shim/pad_state.h"
#include "uwp/blackbox_log.h"
#include "uwp/xbox_atomic_save.h"
#include "uwp/xbox_session.h"
#include "uwp/xbox_ui_theme.h"
#include "uwp/xbox_wifi_log_server.h"
#include "common/logging/log.h"
#include "common/uwp_fs.h"
#include "imgui/imgui_texture.h"
#include "imgui/renderer/font_stack.h"
#include "graphics/gr2port_d3d12/scene_attach.h"
#include <SDL3/SDL_events.h>
#include <SDL3/SDL_gamepad.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Storage.h>
#include <winrt/Windows.Storage.AccessCache.h>
#include <winrt/Windows.Storage.Pickers.h>
#include <winrt/Windows.UI.Core.h>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <functional>
#include <thread>
#include <optional>
#include <string>
#include <utility>
#include <vector>

namespace Gr2Port::Uwp {
using namespace winrt::Windows::Storage;
using Gr2Port::Uwp::Theme::Hex;
using Gr2Port::Uwp::Theme::WithAlpha;
using winrt::Windows::Foundation::AsyncStatus;
namespace {
constexpr wchar_t Token[] = L"gr2-dump";
using FolderOperation = winrt::Windows::Foundation::IAsyncOperation<StorageFolder>;

struct LauncherContext {
    ImGuiContext* context = ImGui::CreateContext();
    ~LauncherContext() { ImGui::DestroyContext(context); }
};

/// The launcher's three type sizes, in pixels on the 1920x1080 canvas. Each is
/// rasterised at the size it is drawn at, so nothing is scaled and blurred.
struct LauncherFonts {
    ImFont* body = nullptr;
    ImFont* title = nullptr;
    ImFont* hint = nullptr;
    /// The hero title: rasterised at its drawn size (60 px) rather than scaled up
    /// from the 48 px title, so the largest text on screen is also the sharpest.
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
    fonts.hero = ImGui::FontStack::AddPrimaryUiFont(io.Fonts, 60.0f, 0, cfg, false);
    fonts.hint = ImGui::FontStack::AddPrimaryUiFont(io.Fonts, Theme::kHintTextPx, 0, cfg, false);
    io.FontDefault = fonts.body;
    io.FontGlobalScale = 1.0f;
    return fonts;
}

// --- Key art --------------------------------------------------------------
//
// Gravity Rush 2's own key art, if the dump has it: sce_sys/pic1.png sits beside
// param.sfo in every retail dump and is the same image the console's own home
// screen shows. Using it is the difference between a launcher that looks like it
// belongs to the game and one that looks like a test harness.
//
// Decoded once, into a texture the ImGui texture cache holds for the launcher's
// lifetime. A missing or unreadable file is not an error: the backdrop falls back
// to the painted gradient below, which is why every draw path here works with
// `art == nullptr`.

struct KeyArt {
    ImGui::RefCountedTexture texture;
    int width = 0;
    int height = 0;

    [[nodiscard]] bool Valid() const {
        const auto image = texture.GetTexture();
        return image.im_id != nullptr && image.width > 0;
    }
    [[nodiscard]] ImTextureID Id() const { return texture.GetTexture().im_id; }
};

/// Where the art lives: `sce_sys/pic1.png` beside `param.sfo`, the same file the
/// console's own home screen shows. Read through GameCheck::Files(), which is the
/// one code path that knows about the dump's folders, archives and the update's
/// override order.
///
/// A missing or undecodable file is not an error. Every draw path below works
/// with an empty KeyArt and falls back to the painted backdrop, so a dump without
/// art still gets the full launcher.
KeyArt LoadKeyArt() {
    KeyArt art;
    for (auto& bytes : GameCheck::Files("sce_sys/pic1.png")) {
        if (bytes.empty()) {
            continue;
        }
        auto texture = ImGui::RefCountedTexture::DecodePngTexture(std::move(bytes));
        const auto image = texture.GetTexture();
        if (image.im_id == nullptr || image.width == 0 || image.height == 0) {
            continue;
        }
        art.texture = std::move(texture);
        art.width = static_cast<int>(image.width);
        art.height = static_cast<int>(image.height);
        Blackbox::Milestone("launcher key art: sce_sys/pic1.png decoded");
        return art;
    }
    Blackbox::Milestone("launcher key art: no sce_sys/pic1.png in the dump; using the painted "
                        "backdrop");
    return art;
}

// --- The 10-foot background ------------------------------------------------
//
// Gravity Rush 2 is a sunlit Art-Nouveau city hanging under an indigo sky, so the
// backdrop is that: deep indigo at the top, a warm amber bloom low and to the
// right where the sun sits, and a vignette at the edges so the eye stays in the
// middle. Drawn with the window draw list, so it costs no assets and is identical
// on every launch -- the key art, when present, replaces it and gets the same
// scrim so the text contrast does not depend on the picture.
void DrawBackdrop(ImDrawList* draw, ImVec2 size, const KeyArt& art) {
    const auto& t = Theme::GravityRush;
    const ImU32 top = ImGui::ColorConvertFloat4ToU32(Hex(0x0A0D20));
    const ImU32 bottom = ImGui::ColorConvertFloat4ToU32(Hex(0x1A1430));
    // Vertical gradient, in ~24 px bands: a per-pixel ramp would be prettier and
    // would also be 1080 draw commands a frame.
    constexpr float band = 24.0f;
    for (float y = 0.0f; y < size.y; y += band) {
        const float k = y / size.y;
        const ImU32 color = ImGui::ColorConvertFloat4ToU32(
            ImVec4(ImGui::ColorConvertU32ToFloat4(top).x * (1.0f - k) +
                       ImGui::ColorConvertU32ToFloat4(bottom).x * k,
                   ImGui::ColorConvertU32ToFloat4(top).y * (1.0f - k) +
                       ImGui::ColorConvertU32ToFloat4(bottom).y * k,
                   ImGui::ColorConvertU32ToFloat4(top).z * (1.0f - k) +
                       ImGui::ColorConvertU32ToFloat4(bottom).z * k,
                   1.0f));
        draw->AddRectFilled(ImVec2(0.0f, y), ImVec2(size.x, std::min(y + band, size.y)), color);
    }

    // The sun: three concentric warm discs, low and right, behind everything.
    const ImVec2 sun(size.x * 0.74f, size.y * 0.62f);
    draw->AddCircleFilled(sun, size.y * 0.34f,
                          ImGui::ColorConvertFloat4ToU32(WithAlpha(t.accent, 0.055f)), 64);
    draw->AddCircleFilled(sun, size.y * 0.20f,
                          ImGui::ColorConvertFloat4ToU32(WithAlpha(t.accent, 0.07f)), 64);
    draw->AddCircleFilled(sun, size.y * 0.10f,
                          ImGui::ColorConvertFloat4ToU32(WithAlpha(t.accent, 0.10f)), 64);

    if (art.Valid()) {
        // Full-bleed, aspect-preserved, anchored so the picture's own composition
        // stays centred rather than stretched to the panel.
        const float scale = std::max(size.x / static_cast<float>(art.width),
                                     size.y / static_cast<float>(art.height));
        const ImVec2 drawn(size.x * scale * 0.0f + art.width * scale,
                           art.height * scale);
        const ImVec2 origin((size.x - drawn.x) * 0.5f, (size.y - drawn.y) * 0.5f);
        draw->AddImage(art.Id(), origin, ImVec2(origin.x + drawn.x, origin.y + drawn.y));
        // The scrim. Without it a bright passage of the art sits directly under
        // 26 px body text and the contrast guarantee is gone.
        draw->AddRectFilledMultiColor(
            ImVec2(0.0f, 0.0f), size, ImGui::ColorConvertFloat4ToU32(WithAlpha(t.bg, 0.62f)),
            ImGui::ColorConvertFloat4ToU32(WithAlpha(t.bg, 0.62f)),
            ImGui::ColorConvertFloat4ToU32(WithAlpha(t.bg, 0.86f)),
            ImGui::ColorConvertFloat4ToU32(WithAlpha(t.bg, 0.86f)));
        // And the left-to-right ramp that keeps the first column readable.
        draw->AddRectFilledMultiColor(
            ImVec2(0.0f, 0.0f), ImVec2(size.x * 0.62f, size.y),
            ImGui::ColorConvertFloat4ToU32(WithAlpha(t.bg, 0.80f)),
            ImGui::ColorConvertFloat4ToU32(WithAlpha(t.bg, 0.0f)),
            ImGui::ColorConvertFloat4ToU32(WithAlpha(t.bg, 0.0f)),
            ImGui::ColorConvertFloat4ToU32(WithAlpha(t.bg, 0.80f)));
    }

    // Vignette: four soft bands rather than a shader.
    const ImU32 edge = ImGui::ColorConvertFloat4ToU32(WithAlpha(Hex(0x05060F), 0.55f));
    const ImU32 clear = ImGui::ColorConvertFloat4ToU32(WithAlpha(Hex(0x05060F), 0.0f));
    const float v = size.y * 0.16f;
    draw->AddRectFilledMultiColor(ImVec2(0, 0), ImVec2(size.x, v), edge, edge, clear, clear);
    draw->AddRectFilledMultiColor(ImVec2(0, size.y - v), ImVec2(size.x, size.y), clear, clear,
                                  edge, edge);
}

std::string ReadTextFile(const std::filesystem::path& file_path) {
    std::FILE* f = Common::UwpFs::OpenCFile(file_path, "rb");
    if (f == nullptr) {
        return {};
    }
    char buf[2048]{};
    const size_t got = std::fread(buf, 1, sizeof(buf) - 1, f);
    std::fclose(f);
    std::string out(buf, got);
    while (!out.empty() && (out.back() == '\r' || out.back() == '\n' || out.back() == ' ')) {
        out.pop_back();
    }
    return out;
}

/// The remembered dump folder. It is written through the atomic writer, which
/// keeps the previous value as `.bak`; a console that lost power between the two
/// steps must still find the folder.
std::string ReadSavedDumpPath(const std::filesystem::path& file_path) {
    std::string path = ReadTextFile(file_path);
    if (path.empty()) {
        std::filesystem::path backup = file_path;
        backup += L".bak";
        path = ReadTextFile(backup);
    }
    return path;
}

bool WriteSavedDumpPath(const std::filesystem::path& file_path,
                        const std::filesystem::path& dump_path) {
    const auto utf8 = dump_path.u8string();
    return xbox::save::WriteFileAtomicUwp(file_path.wstring(), utf8.data(), utf8.size());
}

enum class RowId { Launch, Browse, Rescan, Logs };

struct ActionRow {
    RowId id;
    const char* label;
};

// --- Drawing ---------------------------------------------------------------
//
// One full-bleed page: the backdrop, then a left-hand column inside the 5% TV safe
// margins holding the hero title, the status panel, the action list and the
// progress meter, and one hint bar along the bottom safe margin.
//
// The column is left-weighted on purpose. A 10-foot layout puts what the player
// is reading on the left and lets the art breathe on the right, and every line of
// text here is inside the safe area rather than near an edge.

/// The launcher's type sizes on the 1920x1080 canvas. The title is 60 px because
/// the design reference's hero range is 56-64: large enough to read from a sofa
/// across a room, and still one line at this width.
struct Layout {
    static constexpr float kHeroPx = 60.0f;
    static constexpr float kSubPx = 26.0f;
    static constexpr float kSectionPx = 30.0f;
    static constexpr float kColumnX = Theme::kSafeMarginX;
    static constexpr float kColumnW = Theme::kCanvasWidth * 0.46f;
    static constexpr float kPanelW = kColumnW;
    static constexpr float kHintRowY = Theme::kCanvasHeight - Theme::kSafeMarginY - 56.0f;
};

void BeginPage(const ImVec2 size, const KeyArt& art) {
    ImDrawList* background = ImGui::GetBackgroundDrawList();
    DrawBackdrop(background, size, art);
    ImGui::SetNextWindowPos(ImVec2(0.0f, 0.0f), ImGuiCond_Always);
    ImGui::SetNextWindowSize(size, ImGuiCond_Always);
    ImGui::SetNextWindowBgAlpha(0.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowRounding, 0.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(0.0f, 0.0f));
    ImGui::PushStyleColor(ImGuiCol_WindowBg, ImVec4(0, 0, 0, 0));
    ImGui::Begin("Gravity Rush 2 - Xbox Dev Mode", nullptr,
                 ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoMove |
                     ImGuiWindowFlags_NoResize | ImGuiWindowFlags_NoCollapse |
                     ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoBringToFrontOnFocus |
                     ImGuiWindowFlags_NoNavFocus | ImGuiWindowFlags_NoBackground);
    // Everything below positions itself from these margins.
    ImGui::SetCursorPos(ImVec2(Layout::kColumnX, Theme::kSafeMarginY));
}

void EndPage() {
    ImGui::End();
    ImGui::PopStyleColor();
    ImGui::PopStyleVar(3);
}

/// The hero title and the one-line subtitle under it. Drawn with the draw list
/// rather than as widgets so the tracking and the drop shadow are ours: white
/// text over a photograph needs a shadow to hold its contrast.
void DrawHero(const LauncherFonts& fonts, ImVec2 origin, float width) {
    const auto& t = Theme::GravityRush;
    ImDrawList* draw = ImGui::GetWindowDrawList();
    ImGui::PushFont(fonts.hero, Layout::kHeroPx);
    const char* title = "GRAVITY RUSH 2";
    const ImVec2 size = ImGui::CalcTextSize(title);
    // A soft shadow, then the text. The accent rule under it is the Art-Nouveau
    // gesture the game's own menus use.
    draw->AddText(ImVec2(origin.x + 3.0f, origin.y + 4.0f),
                  ImGui::ColorConvertFloat4ToU32(WithAlpha(Hex(0x05060F), 0.75f)), title);
    draw->AddText(origin, ImGui::ColorConvertFloat4ToU32(t.text_primary), title);
    const float rule_y = origin.y + size.y + 18.0f;
    draw->AddRectFilled(ImVec2(origin.x, rule_y), ImVec2(origin.x + std::min(width, 220.0f),
                                                          rule_y + 4.0f),
                        ImGui::ColorConvertFloat4ToU32(t.accent), 2.0f);
    ImGui::PopFont();

    ImGui::PushFont(fonts.body, Layout::kSubPx);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
    ImGui::SetCursorScreenPos(ImVec2(origin.x, rule_y + 20.0f));
    ImGui::TextUnformatted("GR2port  -  Xbox Dev Mode");
    ImGui::PopStyleColor();
    ImGui::PopFont();
    ImGui::SetCursorScreenPos(ImVec2(origin.x, rule_y + 20.0f + 44.0f));
}

/// A left-column panel with a heading and body text.
///
/// `heading` is a label the panel owns ("STATUS", "FOLDER"); the body is never
/// truncated. The old banner passed its progress line into the "Folder:" slot,
/// which is what produced "Folder: Preparing shad" on the TV: the field was sized
/// for a path and the text was a sentence. Nothing here shares a field between
/// two meanings.
void DrawPanel(ImVec2 origin, float width, const char* heading, const std::string& body,
               bool is_error) {
    const auto& t = Theme::GravityRush;
    ImDrawList* draw = ImGui::GetWindowDrawList();
    // Measure first: the panel is as tall as its text, so a long status wraps
    // instead of clipping.
    ImGui::PushFont(ImGui::GetIO().FontDefault, Layout::kSubPx);
    const float wrap = width - 56.0f;
    const float text_h = ImGui::CalcTextSize(body.c_str(), nullptr, false, wrap).y;
    const float heading_h = 22.0f;
    const float height = 28.0f + heading_h + 10.0f + text_h + 28.0f;
    ImGui::PopFont();

    draw->AddRectFilled(origin, ImVec2(origin.x + width, origin.y + height),
                        ImGui::ColorConvertFloat4ToU32(WithAlpha(t.surface, 0.86f)), 18.0f);
    draw->AddRect(origin, ImVec2(origin.x + width, origin.y + height),
                  ImGui::ColorConvertFloat4ToU32(WithAlpha(is_error ? t.danger : t.border, 0.9f)),
                  18.0f, 0, 1.5f);
    // A 3 px accent spine on the leading edge, the console's own card motif.
    draw->AddRectFilled(ImVec2(origin.x, origin.y + 14.0f),
                        ImVec2(origin.x + 3.0f, origin.y + height - 14.0f),
                        ImGui::ColorConvertFloat4ToU32(is_error ? t.danger : t.accent), 2.0f);

    ImGui::PushFont(ImGui::GetIO().FontDefault, Layout::kSubPx);
    ImGui::PushStyleColor(ImGuiCol_Text, is_error ? t.danger : t.accent);
    ImGui::SetCursorScreenPos(ImVec2(origin.x + 28.0f, origin.y + 28.0f));
    ImGui::TextUnformatted(heading);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
    ImGui::SetCursorScreenPos(ImVec2(origin.x + 28.0f, origin.y + 28.0f + heading_h + 10.0f));
    ImGui::PushTextWrapPos(origin.x + 28.0f + wrap);
    ImGui::TextUnformatted(body.c_str());
    ImGui::PopTextWrapPos();
    ImGui::PopStyleColor(2);
    ImGui::PopFont();
    ImGui::SetCursorScreenPos(ImVec2(origin.x, origin.y + height + 24.0f));
}

/// The shader-preparation meter: a real progress bar with the live count beside
/// it, drawn from the same numbers the bar fills from.
void DrawProgressPanel(ImVec2 origin, float width, const Attach::ShaderProgress& progress) {
    const auto& t = Theme::GravityRush;
    ImDrawList* draw = ImGui::GetWindowDrawList();
    constexpr float height = 152.0f;
    draw->AddRectFilled(origin, ImVec2(origin.x + width, origin.y + height),
                        ImGui::ColorConvertFloat4ToU32(WithAlpha(t.surface, 0.86f)), 18.0f);
    draw->AddRect(origin, ImVec2(origin.x + width, origin.y + height),
                  ImGui::ColorConvertFloat4ToU32(WithAlpha(t.border, 0.9f)), 18.0f, 0, 1.5f);

    ImGui::PushFont(ImGui::GetIO().FontDefault, Layout::kSubPx);
    ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
    ImGui::SetCursorScreenPos(ImVec2(origin.x + 28.0f, origin.y + 24.0f));
    ImGui::TextUnformatted("PREPARING SHADERS");
    ImGui::PopStyleColor();

    // The count on the right of the same line, tabular: a right-aligned block that
    // does not reflow as the digits change. This is the live number the reference
    // asks for -- "42 / 185 (23%)" -- and it is the one the player watches.
    char counted[64];
    const int percent = progress.Percent();
    if (percent >= 0) {
        std::snprintf(counted, sizeof(counted), "%d / %d   (%d%%)", progress.ClampedCompleted(),
                      progress.total, percent);
    } else {
        std::snprintf(counted, sizeof(counted), "%d", progress.ClampedCompleted());
    }
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
    const ImVec2 counted_size = ImGui::CalcTextSize(counted);
    ImGui::SetCursorScreenPos(
        ImVec2(origin.x + width - 28.0f - counted_size.x, origin.y + 24.0f));
    ImGui::TextUnformatted(counted);
    ImGui::PopStyleColor();
    ImGui::PopFont();

    // The bar itself.
    const ImVec2 bar(origin.x + 28.0f, origin.y + 78.0f);
    const float bar_w = width - 56.0f;
    constexpr float bar_h = 12.0f;
    draw->AddRectFilled(bar, ImVec2(bar.x + bar_w, bar.y + bar_h),
                        ImGui::ColorConvertFloat4ToU32(WithAlpha(Hex(0x0A0D20), 0.85f)), bar_h * 0.5f);
    float filled = 0.0f;
    if (percent >= 0) {
        filled = bar_w * static_cast<float>(percent) / 100.0f;
    }
    if (filled > 0.0f) {
        draw->AddRectFilled(bar, ImVec2(bar.x + filled, bar.y + bar_h),
                            ImGui::ColorConvertFloat4ToU32(t.accent), bar_h * 0.5f);
        // A bright cap on the leading edge, so the eye has somewhere to land.
        if (filled >= bar_h) {
            draw->AddCircleFilled(ImVec2(bar.x + filled - bar_h * 0.5f, bar.y + bar_h * 0.5f),
                                  bar_h * 0.75f,
                                  ImGui::ColorConvertFloat4ToU32(Hex(0xFFE3A3)), 24);
        }
    } else {
        // No total to divide by: a pulse, so the meter still reads as "working"
        // rather than as a stalled bar.
        const float phase = static_cast<float>(ImGui::GetTime()) * 0.6f;
        const float sweep = std::fmod(phase, 1.0f);
        const float pulse_w = bar_w * 0.22f;
        const float x = bar.x + (bar_w - pulse_w) * sweep;
        draw->AddRectFilled(ImVec2(x, bar.y), ImVec2(x + pulse_w, bar.y + bar_h),
                            ImGui::ColorConvertFloat4ToU32(WithAlpha(t.accent, 0.85f)),
                            bar_h * 0.5f);
    }

    ImGui::PushFont(ImGui::GetIO().FontDefault, Theme::kHintTextPx);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
    ImGui::SetCursorScreenPos(ImVec2(origin.x + 28.0f, origin.y + 106.0f));
    ImGui::TextUnformatted(
        "The launcher stays responsive. Each pipeline is compiled once and cached for this "
        "session.");
    ImGui::PopStyleColor();
    ImGui::PopFont();
    ImGui::SetCursorScreenPos(ImVec2(origin.x, origin.y + height + 24.0f));
}

void DrawActionList(const LauncherFonts& fonts, const ActionRow* rows, int count, int focus,
                    float width) {
    if (rows == nullptr || count <= 0) {
        return;
    }
    // The list is the last thing in the column, and the hint bar owns the bottom
    // safe margin. Work out how much room is actually left rather than assuming
    // there is enough: with three panels above it the four rows would otherwise
    // run under the hint bar, which is the same class of mistake as the "Folder:
    // Preparing shad" clipping -- content drawn into space that belongs to
    // something else.
    constexpr float kSpacing = 12.0f;
    constexpr float kPreferred = 72.0f;
    constexpr float kMinimum = 44.0f;
    const float top = ImGui::GetCursorScreenPos().y;
    const float available = Layout::kHintRowY - top;
    float height = (available - kSpacing * (count - 1)) / static_cast<float>(count);
    if (height > kPreferred) {
        height = kPreferred;
    }
    if (height < kMinimum) {
        // Not enough room for even a legible row set: draw what fits and let the
        // caller's own clipping handle the rest. No row is drawn overlapping the
        // hint bar.
        return;
    }
    ImGui::PushFont(fonts.body, Layout::kSubPx);
    for (int i = 0; i < count; ++i) {
        Theme::DrawActionRow(Theme::GravityRush, rows[i].label, i == focus, true, width, height);
        ImGui::Dummy(ImVec2(0.0f, kSpacing));
    }
    ImGui::PopFont();
}

/// The single bottom button-hint bar, inside the bottom safe margin.
void DrawHints(const LauncherFonts& fonts, const Theme::Hint* hints, int count) {
    ImGui::PushFont(fonts.hint, Theme::kHintTextPx);
    Theme::DrawHintBar(Theme::GravityRush, hints, count);
    ImGui::PopFont();
}

/// The frame every non-interactive launcher state draws: the backdrop, the hero
/// title, one panel of body text, and the hint bar. Used for the first frame, the
/// shader meter, and the failure notice, so no state can drift into its own
/// layout and no state can pass text through a field meant for something else.
/// Starts a page: backdrop, full-bleed transparent window, hero title. Every
/// frame the launcher draws begins here, so the title, the safe margins and the
/// background cannot differ between states.
void BeginFrame(ImGuiIO& io, const LauncherFonts& fonts, const KeyArt& art) {
    io.DisplaySize = ImVec2(Theme::kCanvasWidth, Theme::kCanvasHeight);
    io.DeltaTime = 1.f / 60.f;
    ImGui::NewFrame();
    BeginPage(io.DisplaySize, art);
    DrawHero(fonts, ImVec2(Layout::kColumnX, Theme::kSafeMarginY), Layout::kPanelW);
}

void FinishFrame(const LauncherFonts& fonts, const Theme::Hint* hints, int hint_count) {
    DrawHints(fonts, hints, hint_count);
    EndPage();
    ImGui::Render();
    ImGuiRelay::Capture(*ImGui::GetDrawData());
}

/// The launcher's interactive page: status panel, folder, the action list and the
/// one hint bar.
void RenderLauncherFrame(ImGuiIO& io, const LauncherFonts& fonts, const KeyArt& art,
                         const std::string& status, const std::string& folder,
                         const std::string& log_url, const ActionRow* rows, int row_count,
                         int focus, const Theme::Hint* hints, int hint_count) {
    BeginFrame(io, fonts, art);
    ImVec2 cursor = ImGui::GetCursorScreenPos();
    // The status card leads with what the player must read, then the two facts
    // that help when something is wrong: which folder, and where the logs are.
    // Each has its own panel and its own heading; none shares a field.
    DrawPanel(cursor, Layout::kPanelW, "STATUS", status, /*is_error=*/false);
    if (!folder.empty()) {
        DrawPanel(ImGui::GetCursorScreenPos(), Layout::kPanelW, "FOLDER", folder, false);
    }
    if (!log_url.empty()) {
        DrawPanel(ImGui::GetCursorScreenPos(), Layout::kPanelW, "LOGS OVER WI-FI", log_url,
                  false);
    }
    cursor = ImGui::GetCursorScreenPos();
    ImGui::SetCursorScreenPos(ImVec2(cursor.x, cursor.y));
    if (row_count > 0) {
        DrawActionList(fonts, rows, row_count, focus, Layout::kPanelW);
    }
    FinishFrame(fonts, hints, hint_count);
}

/// A non-interactive page: a heading, one body line, and the hint bar. Used for
/// the first frame and for a launch that failed. `headline` names the state; the
/// body is never truncated and never shares the heading's line.
void RenderNoticeFrame(ImGuiIO& io, const LauncherFonts& fonts, const KeyArt& art,
                       const char* headline, const std::string& body, bool is_error) {
    BeginFrame(io, fonts, art);
    DrawPanel(ImGui::GetCursorScreenPos(), Layout::kPanelW, headline, body, is_error);
    const Theme::Hint hints[] = {
        {"B", Theme::kGlyphB, "Back"},
    };
    FinishFrame(fonts, hints, 1);
}

/// The shader-preparation page: the live meter, and nothing that looks like it
/// has stopped. This is the frame the player watches for a minute, so it is a
/// real page rather than a banner with a line of text in the folder slot.
void RenderShaderPrepFrame(ImGuiIO& io, const LauncherFonts& fonts, const KeyArt& art,
                           const Attach::ShaderProgress& progress) {
    BeginFrame(io, fonts, art);
    DrawProgressPanel(ImGui::GetCursorScreenPos(), Layout::kPanelW, progress);
    const Theme::Hint hints[] = {
        {"B", Theme::kGlyphB, "Cancel and return"},
    };
    FinishFrame(fonts, hints, 1);
}

// --- Finding the game ------------------------------------------------------

/// Walks D:\DevelopmentFiles, three levels deep, and offers every folder that
/// holds a game to `visit`. Returns true when at least one did.
///
/// The development drive is where the Xbox dev workflow puts loose content, and
/// it is not a USB volume, so it is scanned in its own right rather than as one
/// of the removable drives. `visit` returns true to stop the walk.
bool ScanDevelopmentFiles(const std::function<bool(const std::filesystem::path&)>& visit) {
    const std::filesystem::path root{L"D:\\DevelopmentFiles"};
    if (!Common::UwpFs::IsDirectory(root)) {
        return false;
    }
    bool found = false;
    std::vector<std::pair<std::filesystem::path, int>> pending{{root, 0}};
    while (!pending.empty()) {
        const auto [dir, depth] = pending.back();
        pending.pop_back();
        if (GameCheck::HoldsGame(dir)) {
            found = true;
            if (visit(dir)) {
                return true;
            }
        }
        if (depth >= 3) {
            continue;
        }
        std::vector<Common::UwpFs::DirItem> items;
        if (!Common::UwpFs::ListDirectory(dir, items)) {
            continue;
        }
        for (const auto& item : items) {
            if (item.is_directory) {
                pending.emplace_back(dir / std::filesystem::u8path(item.name), depth + 1);
            }
        }
    }
    return found;
}

} // namespace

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
    // BEFORE touching USB drives, FutureAccessList, or heavy scene allocations.
    if (!Renderer::Initialize(CoreWindowHandle())) {
        Blackbox::ProbeUsb();
        Blackbox::Milestone("CoreWindow renderer initialization failed before first present");
        return false;
    }
    Blackbox::Milestone("ConsoleSession swapchain ready; presenting Frame 1 before storage I/O");

    std::optional<GameCheck::Game> launch;
    {
        LauncherContext gui;
        auto& io = ImGui::GetIO();
        io.IniFilename = nullptr;
        io.LogFilename = nullptr;
        io.BackendRendererName = "GR2port D3D12 launcher";
        io.BackendFlags |=
            ImGuiBackendFlags_RendererHasVtxOffset | ImGuiBackendFlags_RendererHasTextures;
        Theme::ApplyImGuiStyle(Theme::GravityRush);
        const LauncherFonts fonts = LoadLauncherFonts(io);
        // The dump's own key art, decoded once. Empty is a supported state: the
        // painted backdrop draws instead.
        const KeyArt key_art = LoadKeyArt();

        RenderNoticeFrame(io, fonts, key_art, "STARTING",
                          "Presenting the first frame before probing USB storage and user "
                          "settings.",
                          /*is_error=*/false);
        if (!PumpConsoleEvents()) {
            return true;
        }
        Blackbox::Milestone("Frame 1 presented; probing USB diagnostics and console settings");

        // Safe post-present initialization: USB blackbox attach + LocalState settings.
        Blackbox::ProbeUsb();
        const auto state =
            std::filesystem::path{ApplicationData::Current().LocalFolder().Path().c_str()};
        InitializeConsoleSettings(state);
        Session::SetLocalState(state.wstring());
        Blackbox::Milestone("file logging initialized; console settings loaded from LocalState");

        // The logs the phone fetches: LocalState's own files, and the game's log
        // under userdata\log.
        xbox::net::WifiLogServer log_server;
        bool log_server_running = false;
        std::string log_url;
        const auto toggle_logs = [&] {
            if (log_server_running) {
                log_server.Stop();
                log_server_running = false;
                log_url.clear();
                Blackbox::Milestone("Wi-Fi log server stopped");
                return;
            }
            if (log_server.Start(state.wstring(), 8080)) {
                log_server_running = true;
                log_url = log_server.Url();
                Blackbox::Milestone("Wi-Fi log server listening on port 8080; index at /logs");
            } else {
                Blackbox::Milestone("Wi-Fi log server could not listen on port 8080");
            }
        };

        // Safe Mode. The crash-loop guard's flag is still on disk, so the previous
        // launch never reached 15 seconds of presented frames: offer the choices
        // that do not need a PC, and otherwise get out of the way.
        bool reset_settings = false;
        if (Session::PreviousLaunchCrashed()) {
            Blackbox::Milestone(
                "crash-loop guard: the previous launch did not finish; offering Safe Mode");
            const std::string safe_status =
                "The last launch stopped before the game was running steadily. Reset the "
                "settings to their defaults, export the logs, or continue as you are.";
            int safe_focus = 0;
            bool previous_a = false, previous_b = false, previous_y = false;
            bool previous_up = false, previous_down = false;
            bool decided = false;
            while (SessionRunning() && !decided) {
                const auto pad = Gr2Sdl::Pad::Read();
                const bool a = pad.buttons[int(Gr2Sdl::Pad::Button::South)];
                const bool b = pad.buttons[int(Gr2Sdl::Pad::Button::East)];
                const bool y = pad.buttons[int(Gr2Sdl::Pad::Button::North)];
                const bool up = pad.buttons[int(Gr2Sdl::Pad::Button::DpadUp)];
                const bool down = pad.buttons[int(Gr2Sdl::Pad::Button::DpadDown)];
                const bool a_pressed = a && !previous_a, b_pressed = b && !previous_b;
                const bool y_pressed = y && !previous_y;
                const bool up_pressed = up && !previous_up, down_pressed = down && !previous_down;
                previous_a = a;
                previous_b = b;
                previous_y = y;
                previous_up = up;
                previous_down = down;

                const ActionRow safe_rows[] = {
                    {RowId::Launch, "Reset settings to defaults and continue"},
                    {RowId::Logs, log_server_running ? "Stop log server"
                                                     : "Export logs over Wi-Fi"},
                    {RowId::Browse, "Continue without changes"},
                };
                constexpr int safe_row_count = 3;
                if (up_pressed) {
                    safe_focus = (safe_focus + safe_row_count - 1) % safe_row_count;
                }
                if (down_pressed) {
                    safe_focus = (safe_focus + 1) % safe_row_count;
                }
                if (y_pressed) {
                    toggle_logs();
                }
                if (b_pressed || (a_pressed && safe_focus == 2)) {
                    decided = true;
                } else if (a_pressed && safe_focus == 0) {
                    reset_settings = true;
                    decided = true;
                } else if (a_pressed && safe_focus == 1) {
                    toggle_logs();
                }

                const Theme::Hint safe_hints[] = {
                    {"A", Theme::kGlyphA, "Select"},
                    {"Y", Theme::kGlyphY, "Export logs"},
                    {"B", Theme::kGlyphB, "Continue"},
                };
                RenderLauncherFrame(io, fonts, key_art, safe_status, "", log_url, safe_rows,
                                    safe_row_count, safe_focus, safe_hints, 3);
                if (!PumpConsoleEvents()) {
                    break;
                }
            }
            if (reset_settings) {
                ResetConsoleSettingsToDefaults();
            }
        }

        auto access = AccessCache::StorageApplicationPermissions::FutureAccessList();
        FolderOperation pending{nullptr};
        bool restoring = false;
        std::optional<GameCheck::Game> game;
        std::filesystem::path selected;
        std::string status =
            "ConsoleSession ready. Scanning the development drive, USB drives and LocalState for "
            "a decrypted Gravity Rush 2 v1.11 dump...";
        const std::filesystem::path saved_path_file = state / "gr2-dump-path.txt";

        int focus = 0;
        auto validate = [&](const std::filesystem::path& candidate) {
            std::string error;
            auto checked = GameCheck::ValidateFolder(candidate, error);
            if (!checked) {
                game.reset();
                status = error;
                Blackbox::Milestone(
                    "selected folder refused: no valid Gravity Rush 2 v1.11 game and update pair");
                return false;
            }
            game = std::move(checked);
            selected = candidate;
            focus = 0;
            WriteSavedDumpPath(saved_path_file, selected);
            Blackbox::SetGameRoot(game->root.wstring().c_str());
            Blackbox::Milestone("selected dump passed console-only validation");
            status = "Gravity Rush 2 v1.11 validated. Press A to launch.";
            return true;
        };

        // 1. Fast path: validate saved path directly through <fileapifromapp.h>
        // (broadFileSystemAccess + removableStorage need no WinRT StorageFolder broker).
        const std::string saved_path = ReadSavedDumpPath(saved_path_file);
        if (!saved_path.empty()) {
            if (!validate(std::filesystem::u8path(saved_path))) {
                Blackbox::Milestone(
                    "saved folder path is no longer a valid dump; checking USB roots");
            }
        }

        // 2. Secondary fallback: if no direct path validated, check FutureAccessList token.
        if (!game) {
            try {
                if (access.ContainsItem(Token)) {
                    pending = access.GetFolderAsync(Token);
                    restoring = true;
                    status = "Restoring saved folder permission...";
                    Blackbox::Milestone(
                        "restoring the saved folder permission from the FutureAccessList");
                }
            } catch (const winrt::hresult_error&) {
                Blackbox::Milestone(
                    "saved folder permission could not be restored; scanning USB roots");
            }
        }

        bool previous_a = false, previous_b = false, previous_x = false, previous_y = false;
        bool previous_start = false, previous_up = false, previous_down = false;
        bool previous_view = false;
        bool picker_cancel_requested = false;
        bool pad_disconnected_reported = false;
        bool launching = false;
        bool scan_candidates = !game;

        while (SessionRunning() && !launching) {
            if (pending && pending.Status() != AsyncStatus::Started) {
                try {
                    if (pending.Status() == AsyncStatus::Completed) {
                        const auto folder = pending.GetResults();
                        if (folder) {
                            const std::filesystem::path path{folder.Path().c_str()};
                            if (validate(path)) {
                                access.AddOrReplace(Token, folder);
                            } else if (restoring) {
                                access.Remove(Token);
                                Blackbox::Milestone(
                                    "saved folder token no longer identifies a valid dump; token "
                                    "removed");
                            }
                        } else {
                            status = "Folder selection returned no folder. Press Y to rescan or "
                                     "A to browse.";
                            Blackbox::Milestone("system folder picker returned no folder");
                        }
                    } else if (pending.Status() == AsyncStatus::Canceled) {
                        status = "Folder picker canceled. Press Y to rescan or A to browse.";
                        if (restoring) {
                            access.Remove(Token);
                            Blackbox::Milestone(
                                "saved folder permission restore was canceled; scanning USB roots");
                        } else if (!picker_cancel_requested) {
                            Blackbox::Milestone(
                                "system folder picker canceled without a folder selection");
                        }
                    } else {
                        status = "Folder picker failed. Press Y to rescan or A to browse.";
                        Blackbox::Milestone("USB folder permission or picker operation failed");
                        if (restoring) {
                            access.Remove(Token);
                        }
                    }
                } catch (const winrt::hresult_error&) {
                    status = "USB folder unavailable. Press Y to rescan or A to browse.";
                    Blackbox::Milestone("saved USB folder capability is no longer available");
                    if (restoring) {
                        access.Remove(Token);
                    }
                }
                pending = nullptr;
                restoring = false;
                picker_cancel_requested = false;
            }

            if (scan_candidates && !pending && !game) {
                scan_candidates = false;

                // The development drive first: it is where a dev's own content is.
                bool found_candidate = ScanDevelopmentFiles(validate);

                static constexpr std::array<wchar_t, 23> kDriveOrder = {
                    L'E', L'D', L'F', L'G', L'H', L'I', L'J', L'K', L'L', L'M', L'N', L'O',
                    L'P', L'Q', L'R', L'S', L'T', L'U', L'V', L'W', L'X', L'Y', L'Z'};
                static constexpr std::array<const wchar_t*, 7> kSubfolders = {
                    L"GR2",
                    L"GR2port",
                    L"Gravity Rush 2",
                    L"Games\\GR2",
                    L"Games\\Gravity Rush 2",
                    L"Games",
                    L""};

                for (const wchar_t letter : kDriveOrder) {
                    const wchar_t root_str[4] = {letter, L':', L'\\', L'\0'};
                    const std::filesystem::path drive_root{root_str};
                    if (!Common::UwpFs::IsDirectory(drive_root)) {
                        continue;
                    }
                    for (const wchar_t* sub : kSubfolders) {
                        const std::filesystem::path candidate =
                            sub[0] != L'\0' ? (drive_root / sub) : drive_root;
                        if (Common::UwpFs::IsDirectory(candidate) &&
                            GameCheck::HoldsGame(candidate)) {
                            found_candidate = true;
                            if (validate(candidate)) {
                                break;
                            }
                        }
                    }
                    if (game) {
                        break;
                    }
                }

                // Also check LocalState\Games in case the dump was copied to internal storage.
                if (!game) {
                    const std::filesystem::path local_games = state / "Games";
                    if (Common::UwpFs::IsDirectory(local_games) &&
                        GameCheck::HoldsGame(local_games)) {
                        found_candidate = true;
                        validate(local_games);
                    }
                }

                if (!game && !found_candidate) {
                    status =
                        "No Gravity Rush 2 v1.11 dump found on D:\\DevelopmentFiles, on USB "
                        "(E:\\..Z:\\ under GR2, GR2port, Games\\GR2, or the drive root) or in "
                        "LocalState\\Games. Connect USB and press Y to rescan, or press A to "
                        "browse.";
                    Blackbox::Milestone(
                        "no valid dump was found on the development drive or mounted USB drives; "
                        "waiting for Y rescan or folder picker");
                }
            }

            const auto pad = Gr2Sdl::Pad::Read();
            if (!pad.connected && !pad_disconnected_reported) {
                Blackbox::Milestone(
                    "no Xbox controller is connected; launcher button input is unavailable");
                pad_disconnected_reported = true;
            }
            const bool a = pad.buttons[int(Gr2Sdl::Pad::Button::South)];
            const bool b = pad.buttons[int(Gr2Sdl::Pad::Button::East)];
            const bool x = pad.buttons[int(Gr2Sdl::Pad::Button::West)];
            const bool y = pad.buttons[int(Gr2Sdl::Pad::Button::North)];
            const bool start = pad.buttons[int(Gr2Sdl::Pad::Button::Start)];
            const bool view = pad.buttons[int(Gr2Sdl::Pad::Button::Back)];
            const bool up = pad.buttons[int(Gr2Sdl::Pad::Button::DpadUp)];
            const bool down = pad.buttons[int(Gr2Sdl::Pad::Button::DpadDown)];
            const bool a_pressed = a && !previous_a, b_pressed = b && !previous_b;
            const bool x_pressed = x && !previous_x, y_pressed = y && !previous_y;
            const bool start_pressed = start && !previous_start;
            const bool view_pressed = view && !previous_view;
            const bool up_pressed = up && !previous_up, down_pressed = down && !previous_down;

            std::array<ActionRow, 4> rows{};
            int row_count = 0;
            if (game) {
                rows[row_count++] = {RowId::Launch, "Launch Gravity Rush 2"};
                rows[row_count++] = {RowId::Browse, "Choose another folder"};
            } else {
                rows[row_count++] = {RowId::Browse, "Browse for a folder"};
            }
            rows[row_count++] = {RowId::Rescan, "Rescan drives"};
            rows[row_count++] = {RowId::Logs, log_server_running ? "Stop log server"
                                                                 : "Export logs over Wi-Fi"};
            if (focus >= row_count) {
                focus = row_count - 1;
            }
            if (up_pressed) {
                focus = (focus + row_count - 1) % row_count;
            }
            if (down_pressed) {
                focus = (focus + 1) % row_count;
            }

            if (pending && pending.Status() == AsyncStatus::Started && b_pressed) {
                pending.Cancel();
                picker_cancel_requested = true;
                status = "Folder picker canceled. Press Y to rescan or A to choose again.";
                Blackbox::Milestone("player canceled the system folder picker with B");
            } else if (!pending && b_pressed && log_server_running) {
                toggle_logs();
            } else if (!pending) {
                // A activates the focused row; the face buttons and Menu stay
                // direct shortcuts, which is what the hint bar shows.
                const RowId focused = rows[focus].id;
                const bool activate = a_pressed;
                if (activate || x_pressed || y_pressed || view_pressed || start_pressed) {
                    const RowId action = activate        ? focused
                                         : x_pressed     ? RowId::Browse
                                         : y_pressed     ? RowId::Rescan
                                         : view_pressed  ? RowId::Logs
                                                         : RowId::Launch;
                    switch (action) {
                    case RowId::Launch:
                        if (game) {
                            if (GameCheck::HoldUserFolder()) {
                                Blackbox::Milestone(
                                    "user data folder lock acquired; attaching D3D12 scene "
                                    "before boot");
                                launch = *game;
                                RenderNoticeFrame(
                                    io, fonts, key_art, "LAUNCHING",
                                    "Allocating the D3D12 scene arenas, then creating the "
                                    "pipelines.",
                                    /*is_error=*/false);
                                PumpConsoleEvents();

                                // The scene is attached here, not after this loop, for two
                                // reasons. The pipelines take about a minute on the Series S,
                                // and this thread is the one that presents -- so the work goes
                                // to a worker and this loop keeps presenting a progress frame
                                // while it runs. And it has to happen inside this block either
                                // way, because the ImGui context and fonts the banner needs
                                // live here and are gone once the block is left.
                                if (!Renderer::BeginSceneAttachment()) {
                                    status = "The D3D12 scene could not be initialized.";
                                    Blackbox::Milestone(
                                        "scene storage attachment failed before guest startup");
                                    break;
                                }
                                // The exit test is ClassifyAttachState(), not an
                                // inline comparison. The version this replaces
                                // tested `state != Working && state != Ready` and
                                // so treated Ready -- the worker having finished --
                                // as a reason to keep waiting: the banner spun for
                                // five minutes on a scene that was ready after 75
                                // seconds. See scene_attach.h.
                                bool reported = false;
                                Attach::AttachStep step = Attach::AttachStep::KeepPresenting;
                                while (SessionRunning()) {
                                    int created = 0, total = 0;
                                    const auto state =
                                        Renderer::SceneAttachmentProgress(&created, &total);
                                    step = Attach::ClassifyAttachState(state);
                                    if (step != Attach::AttachStep::KeepPresenting) {
                                        break;
                                    }
                                    const Attach::ShaderProgress progress{created, total};
                                    RenderShaderPrepFrame(io, fonts, key_art, progress);
                                    if (!reported) {
                                        reported = true;
                                        Blackbox::Milestone(
                                            "launcher presenting the shader-preparation banner "
                                            "while pipelines are created on a worker");
                                    }
                                    // What keeps the compositor fed and CoreWindow alive. The
                                    // sleep is a frame's worth, so this loop presents at the
                                    // display rate instead of spinning the ASTA thread.
                                    if (!PumpConsoleEvents()) {
                                        break;
                                    }
                                    std::this_thread::sleep_for(
                                        std::chrono::milliseconds(Attach::kAttachFramePeriodMs));
                                }
                                Blackbox::Milestone("banner loop exited");
                                if (step != Attach::AttachStep::Finish ||
                                    !Renderer::FinishSceneAttachment()) {
                                    status = "The D3D12 scene could not be initialized.";
                                    Blackbox::Milestone(
                                        "D3D12 scene initialization failed before guest startup");
                                    launch.reset();
                                    RenderNoticeFrame(io, fonts, key_art, "LAUNCH FAILED",
                                                      status, /*is_error=*/true);
                                    PumpConsoleEvents();
                                    break;
                                }
                                Blackbox::Milestone(
                                    "D3D12 scene initialized while the launcher stayed live");
                                launching = true;
                            } else {
                                status = "Another instance holds the user folder.";
                                Blackbox::Milestone(
                                    "launch refused because another process holds the user data "
                                    "folder");
                            }
                        }
                        break;
                    case RowId::Browse:
                        try {
                            Pickers::FolderPicker picker;
                            picker.SuggestedStartLocation(
                                Pickers::PickerLocationId::ComputerFolder);
                            picker.FileTypeFilter().Append(L"*");
                            pending = picker.PickSingleFolderAsync();
                            restoring = false;
                            status = "Choose the folder holding the game and update. Press B to "
                                     "cancel the system picker.";
                            Blackbox::Milestone(
                                "system folder picker opened for an explicit user selection");
                        } catch (const winrt::hresult_error&) {
                            status = "Folder picker unavailable. Connect USB and press Y to scan "
                                     "drives directly.";
                            Blackbox::Milestone(
                                "system folder picker refused to open; falling back to direct USB "
                                "scan");
                        }
                        break;
                    case RowId::Rescan:
                        game.reset();
                        scan_candidates = true;
                        focus = 0;
                        status = "Rescanning the development drive and mounted USB drives...";
                        Blackbox::Milestone("player requested a drive rescan with Y");
                        break;
                    case RowId::Logs:
                        toggle_logs();
                        break;
                    }
                }
            }

            previous_a = a;
            previous_b = b;
            previous_x = x;
            previous_y = y;
            previous_start = start;
            previous_view = view;
            previous_up = up;
            previous_down = down;

            const Theme::Hint game_hints[] = {
                {"A", Theme::kGlyphA, "Select"},
                {"X", Theme::kGlyphX, "Browse"},
                {"Y", Theme::kGlyphY, "Rescan"},
                {"MENU", Theme::kGlyphSystem, "Launch"},
                {"VIEW", Theme::kGlyphSystem, "Logs"},
            };
            const Theme::Hint browse_hints[] = {
                {"A", Theme::kGlyphA, "Select"},
                {"X", Theme::kGlyphX, "Browse"},
                {"Y", Theme::kGlyphY, "Rescan"},
                {"VIEW", Theme::kGlyphSystem, "Logs"},
            };
            const Theme::Hint* hints = game ? game_hints : browse_hints;
            const int hint_count = game ? 5 : 4;
            // A fixed logical launcher canvas is scaled to the actual RTV by the relay.
            RenderLauncherFrame(io, fonts, key_art, status, selected.string(), log_url,
                                rows.data(), row_count, focus, hints, hint_count);

            if (!PumpConsoleEvents()) {
                break;
            }
        }
        if (pending && pending.Status() == AsyncStatus::Started) {
            pending.Cancel();
        }
        // Nothing may keep listening on the network once the game is starting.
        log_server.Stop();
    }
    ImGuiRelay::ResetSnapshots();
    if (launch && SessionRunning()) {
        // The scene was attached inside the launch handler, while the launcher was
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
#endif
