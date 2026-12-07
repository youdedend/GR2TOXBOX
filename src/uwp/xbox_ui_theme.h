// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The console's look: one set of colour tokens, and the few ImGui helpers the
// 10-foot UI draws with. The launcher and the in-game lifecycle overlay share
// this file so a colour is decided in exactly one place.
//
// The rules it exists to enforce (playbook references/xbox-console-ui-design.md
// and references/aaa-console-craft.md):
//   * no default ImGui chrome -- every colour comes from a token;
//   * 5% TV safe margins on the 1920x1080 canvas (96 px / 54 px);
//   * body text of at least 26 px on that canvas, hint bar 20-22 px;
//   * one bottom button-hint bar, drawn in the pad's own glyph colours;
//   * at least 4.5:1 contrast between text and what it sits on.
//
// Gravity Rush 2's palette is a night sky over a gold-lit city, so the tokens
// are an indigo ground with a warm gold accent; DESIGN.md records the values
// and the contrast figures.
#pragma once

#include <imgui.h>

#include <cstdint>

namespace Gr2Port::Uwp::Theme {

/// The launcher's logical canvas. The relay scales it to whatever the console's
/// RTV is, so every position in the launcher is in these units.
inline constexpr float kCanvasWidth = 1920.0f;
inline constexpr float kCanvasHeight = 1080.0f;
/// 5% of each axis: the area a TV is not guaranteed to show.
inline constexpr float kSafeMarginX = kCanvasWidth * 0.05f;
inline constexpr float kSafeMarginY = kCanvasHeight * 0.05f;
inline constexpr float kBodyTextPx = 26.0f;
// The hero title, in pixels on the 1920x1080 canvas. The 10-foot design reference
// asks for 56-64 px: at 48 the title was only twice the body size and the layout
// did not read as a hierarchy from a sofa. 60 is the middle of that range and sits
// between the body (26) and nothing above it.
inline constexpr float kTitleTextPx = 60.0f;
inline constexpr float kHintTextPx = 22.0f;

struct ThemeTokens {
    ImVec4 bg;
    ImVec4 surface;
    ImVec4 surface_elevated;
    ImVec4 border;
    ImVec4 accent;
    /// The accent at low alpha, for the fill behind a focused row.
    ImVec4 accent_soft;
    ImVec4 text_primary;
    ImVec4 text_muted;
    ImVec4 danger;
    ImVec4 success;
    ImVec4 focus_ring;
};

/// 0xRRGGBB to ImGui's float colour. ImGui draws in the display's own space, so
/// this is a straight conversion and not a gamma decode.
inline ImVec4 Hex(std::uint32_t rgb, float alpha = 1.0f) noexcept {
    return ImVec4(static_cast<float>((rgb >> 16) & 0xFFu) / 255.0f,
                  static_cast<float>((rgb >> 8) & 0xFFu) / 255.0f,
                  static_cast<float>(rgb & 0xFFu) / 255.0f, alpha);
}

inline ImVec4 WithAlpha(ImVec4 color, float alpha) noexcept {
    color.w = alpha;
    return color;
}

/// Gravity Rush 2: indigo night, gold light.
inline const ThemeTokens GravityRush{
    .bg = Hex(0x111428),
    .surface = Hex(0x1B203D),
    .surface_elevated = Hex(0x252B52),
    .border = Hex(0x343C6E),
    .accent = Hex(0xF2B63D),
    .accent_soft = Hex(0xF2B63D, 0.18f),
    .text_primary = Hex(0xF5F2EB),
    .text_muted = Hex(0xA7B0D0),
    .danger = Hex(0xE5484D),
    .success = Hex(0x3DDC84),
    .focus_ring = Hex(0xFFD166),
};

/// The Xbox pad's face-button colours. They are the console's own, not the
/// theme's, so a hint reads the same way it does everywhere else on the system.
inline const ImVec4 kGlyphA = Hex(0x3DDC84);
inline const ImVec4 kGlyphB = Hex(0xE5484D);
inline const ImVec4 kGlyphX = Hex(0x4C8DFF);
inline const ImVec4 kGlyphY = Hex(0xF2B63D);
inline const ImVec4 kGlyphSystem = Hex(0xD7DBEA);

/// Replaces ImGui's default style. Call once per context, before the first frame.
/// The launcher draws one borderless full-screen window, so the window colours
/// are the page's and the child colours are the cards'.
inline void ApplyImGuiStyle(const ThemeTokens& t) {
    ImGuiStyle& s = ImGui::GetStyle();
    s.WindowBorderSize = 0.0f;
    s.WindowRounding = 0.0f;
    s.WindowPadding = ImVec2(kSafeMarginX, kSafeMarginY);
    s.ChildBorderSize = 1.0f;
    s.ChildRounding = 20.0f;
    s.FrameRounding = 12.0f;
    s.FrameBorderSize = 0.0f;
    s.PopupRounding = 16.0f;
    s.PopupBorderSize = 1.0f;
    s.ItemSpacing = ImVec2(16.0f, 16.0f);
    s.ItemInnerSpacing = ImVec2(12.0f, 8.0f);
    s.ScrollbarSize = 0.0f;
    s.GrabRounding = 12.0f;
    s.Colors[ImGuiCol_WindowBg] = t.bg;
    s.Colors[ImGuiCol_ChildBg] = t.surface;
    s.Colors[ImGuiCol_PopupBg] = t.surface_elevated;
    s.Colors[ImGuiCol_Border] = t.border;
    s.Colors[ImGuiCol_Text] = t.text_primary;
    s.Colors[ImGuiCol_TextDisabled] = t.text_muted;
    s.Colors[ImGuiCol_FrameBg] = t.surface_elevated;
    s.Colors[ImGuiCol_FrameBgHovered] = t.surface_elevated;
    s.Colors[ImGuiCol_FrameBgActive] = t.surface_elevated;
    s.Colors[ImGuiCol_Button] = t.surface_elevated;
    s.Colors[ImGuiCol_ButtonHovered] = t.accent_soft;
    s.Colors[ImGuiCol_ButtonActive] = t.accent_soft;
    s.Colors[ImGuiCol_Header] = t.accent_soft;
    s.Colors[ImGuiCol_HeaderHovered] = t.accent_soft;
    s.Colors[ImGuiCol_HeaderActive] = t.accent_soft;
    s.Colors[ImGuiCol_Separator] = t.border;
    s.Colors[ImGuiCol_NavHighlight] = t.focus_ring;
    s.Colors[ImGuiCol_NavWindowingHighlight] = t.focus_ring;
    s.Colors[ImGuiCol_ModalWindowDimBg] = WithAlpha(t.bg, 0.72f);
    s.Colors[ImGuiCol_ScrollbarBg] = WithAlpha(t.surface, 0.0f);
    s.Colors[ImGuiCol_ScrollbarGrab] = t.border;
}

/// One entry of the bottom button-hint bar.
struct Hint {
    /// The letter (A, B, X, Y) or the short word (MENU, VIEW) on the badge.
    const char* glyph;
    ImVec4 badge;
    const char* label;
};

inline void DrawGlyphBadge(ImDrawList* draw, ImVec2 origin, float height, const Hint& hint,
                           ImVec4 text_color) {
    const float radius = height * 0.5f;
    const float width = hint.glyph[1] == '\0' ? height : height * 2.1f;
    const ImU32 badge = ImGui::ColorConvertFloat4ToU32(hint.badge);
    if (hint.glyph[1] == '\0') {
        draw->AddCircleFilled(ImVec2(origin.x + radius, origin.y + radius), radius, badge, 32);
    } else {
        draw->AddRectFilled(origin, ImVec2(origin.x + width, origin.y + height), badge, radius);
    }
    // The glyph is centred by measuring it rather than by a fixed offset, so a
    // wide "MENU" and a narrow "Y" both sit in the middle of their badge.
    const ImVec2 text_size = ImGui::CalcTextSize(hint.glyph);
    draw->AddText(ImVec2(origin.x + (width - text_size.x) * 0.5f,
                         origin.y + (height - text_size.y) * 0.5f),
                  ImGui::ColorConvertFloat4ToU32(text_color), hint.glyph);
}

/// The single hint bar, bottom-left inside the safe area. `font_px` is the
/// unscaled size the caller pushed with PushFont; the bar is laid out from the
/// current font's metrics so it stays aligned if that changes.
inline void DrawHintBar(const ThemeTokens& t, const Hint* hints, int count) {
    if (hints == nullptr || count <= 0) {
        return;
    }
    const float badge_height = ImGui::GetFontSize() * 1.55f;
    const float y = kCanvasHeight - kSafeMarginY - badge_height;
    float x = kSafeMarginX;
    ImDrawList* draw = ImGui::GetWindowDrawList();
    const ImU32 label = ImGui::ColorConvertFloat4ToU32(t.text_primary);
    for (int i = 0; i < count; ++i) {
        const Hint& hint = hints[i];
        DrawGlyphBadge(draw, ImVec2(x, y), badge_height, hint, t.bg);
        x += (hint.glyph[1] == '\0' ? badge_height : badge_height * 2.1f) + 12.0f;
        const ImVec2 text_size = ImGui::CalcTextSize(hint.label);
        draw->AddText(ImVec2(x, y + (badge_height - text_size.y) * 0.5f), label, hint.label);
        x += text_size.x + 40.0f;
    }
}

/// A row of the launcher's action list: the label, and a focus ring when the
/// D-Pad is on it. The caller moves the cursor itself, so the row takes the
/// width it is given and leaves the cursor below it.
inline void DrawActionRow(const ThemeTokens& t, const char* label, bool focused, bool enabled,
                          float width, float height) {
    const ImVec2 pos = ImGui::GetCursorScreenPos();
    ImDrawList* draw = ImGui::GetWindowDrawList();
    if (focused) {
        draw->AddRectFilled(pos, ImVec2(pos.x + width, pos.y + height),
                            ImGui::ColorConvertFloat4ToU32(t.accent_soft), 12.0f);
        draw->AddRect(pos, ImVec2(pos.x + width, pos.y + height),
                      ImGui::ColorConvertFloat4ToU32(t.focus_ring), 12.0f, 0, 3.0f);
    }
    ImGui::PushStyleColor(ImGuiCol_Text, enabled ? t.text_primary : t.text_muted);
    ImGui::SetCursorScreenPos(
        ImVec2(pos.x + 24.0f, pos.y + (height - ImGui::GetTextLineHeight()) * 0.5f));
    ImGui::TextUnformatted(label);
    ImGui::PopStyleColor();
    ImGui::SetCursorScreenPos(ImVec2(pos.x, pos.y + height));
}

} // namespace Gr2Port::Uwp::Theme
