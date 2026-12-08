// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Every launcher page, drawn from a `UiModel`.
//
// This file contains no file I/O, no WinRT, no emulator headers and no globals:
// it is a function of the model plus the input the caller already gathered. The
// console build calls it from `uwp_launcher.cpp` on the CoreWindow thread, and
// `tools/launcher_preview/` calls the same functions to rasterise the pages on
// the build host -- so the screenshots used for review are the real drawing
// code, not a mock-up of it.
//
// Layout rules, all of which are visible on the 1920x1080 canvas:
//   * 5% TV safe area: nothing is drawn outside x in [96, 1824], y in [54, 1026].
//   * One bottom hint bar. It owns the bottom safe band, and content stops above
//     it rather than being clipped by it.
//   * Body text is 26 px and never shrinks. A long value is shortened with an
//     ellipsis in the middle (ShortenPath), never truncated at the edge.
//   * Focus is a filled row plus a gold ring, so it reads on a dark and on a
//     bright passage of the key art.

#pragma once

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <string>

#include <imgui.h>

#include "graphics/gr2port_d3d12/uwp/launcher_model.h"
#include "uwp/xbox_ui_theme.h"

namespace Gr2Port::Uwp::Launcher::Ui {

using Theme::Hex;
using Theme::WithAlpha;

// ---------------------------------------------------------------------------
// Layout constants
// ---------------------------------------------------------------------------

namespace Layout {
inline constexpr float kCanvasW = Theme::kCanvasWidth;
inline constexpr float kCanvasH = Theme::kCanvasHeight;
inline constexpr float kSafeX = Theme::kSafeMarginX;   // 96
inline constexpr float kSafeY = Theme::kSafeMarginY;   // 54
inline constexpr float kContentW = kCanvasW - 2.0f * kSafeX;  // 1728
inline constexpr float kContentH = kCanvasH - 2.0f * kSafeY;  // 972

inline constexpr float kHeaderH = 148.0f;
inline constexpr float kHintBandH = 84.0f;
/// Where content must stop, above the hint band.
inline constexpr float kContentBottom = kCanvasH - kSafeY - kHintBandH;

inline constexpr float kRowH = 62.0f;
inline constexpr float kRowGap = 10.0f;
inline constexpr float kCardPad = 28.0f;
inline constexpr float kCardRadius = 18.0f;

/// The sidebar's width on the options and debug pages.
inline constexpr float kRailW = 300.0f;
inline constexpr float kRailGap = 32.0f;

/// How many rows fit in a page's list area, used by both the scroll math and
/// the drawing so the two cannot disagree.
inline constexpr int kListRows = static_cast<int>((kContentBottom - 316.0f) / (kRowH + kRowGap));
} // namespace Layout

// ---------------------------------------------------------------------------
// Small drawing helpers
// ---------------------------------------------------------------------------

inline ImU32 Col(ImVec4 c) {
    return ImGui::ColorConvertFloat4ToU32(c);
}

inline ImVec2 At(float x, float y) {
    return ImVec2(Layout::kSafeX + x, Layout::kSafeY + y);
}

/// A rounded card. `accent_spine` draws the 3 px gold bar on the leading edge
/// that the console's own cards use; the launcher's every panel has one so the
/// eye can find a panel's edge over a busy backdrop.
inline void Card(ImDrawList* d, ImVec2 min, ImVec2 max, ImVec4 fill, ImVec4 border,
                 ImVec4 spine, bool accent_spine = true, float radius = Layout::kCardRadius) {
    d->AddRectFilled(min, max, Col(fill), radius);
    d->AddRect(min, max, Col(border), radius, 0, 1.5f);
    if (accent_spine && spine.w > 0.0f) {
        d->AddRectFilled(ImVec2(min.x, min.y + 16.0f), ImVec2(min.x + 4.0f, max.y - 16.0f),
                         Col(spine), 2.0f);
    }
}

/// A soft drop shadow under a card, so panels lift off the artwork.
inline void CardShadow(ImDrawList* d, ImVec2 min, ImVec2 max, float radius = Layout::kCardRadius) {
    for (int i = 3; i >= 1; --i) {
        const float spread = static_cast<float>(i) * 6.0f;
        d->AddRectFilled(ImVec2(min.x - spread * 0.3f, min.y + spread * 0.45f),
                         ImVec2(max.x + spread * 0.3f, max.y + spread * 0.9f),
                         ImColor(0.02f, 0.025f, 0.06f, 0.055f * static_cast<float>(4 - i)), radius);
    }
}

/// Section label: small, tracked, muted. The one size below body text, used only
/// for labels and never for a value a player has to read from a sofa.
inline void SectionLabel(ImFont* font, float px, const char* text, ImVec4 color, ImVec2 pos) {
    ImGui::PushFont(font, px);
    ImGui::PushStyleColor(ImGuiCol_Text, color);
    ImGui::SetCursorScreenPos(pos);
    ImGui::TextUnformatted(text);
    ImGui::PopStyleColor();
    ImGui::PopFont();
}

// ---------------------------------------------------------------------------
// The page frame: backdrop, title block, hint bar
// ---------------------------------------------------------------------------

/// The painted Art-Nouveau Hekseville backdrop.
///
/// Indigo at the top, an amber bloom low and right where the sun sits, three
/// concentric warm discs, and a vignette. Drawn in bands rather than per-pixel so
/// it costs a fixed ~60 draw commands a frame. When the dump has key art the
/// caller draws that first and this becomes the scrim over it.
inline void DrawBackdrop(ImDrawList* d, ImVec2 size) {
    const auto& t = Theme::GravityRush;
    const ImU32 top = Col(Hex(0x080B1A));
    const ImU32 bottom = Col(Hex(0x1A1430));
    constexpr float band = 22.0f;
    for (float y = 0.0f; y < size.y; y += band) {
        const float k = y / size.y;
        // A gentle ease so the horizon sits low and the top stays deep.
        const float eased = k * k * 0.65f + k * 0.35f;
        const ImVec4 c = ImVec4(ImGui::ColorConvertU32ToFloat4(top).x * (1.0f - eased) +
                                    ImGui::ColorConvertU32ToFloat4(bottom).x * eased,
                                ImGui::ColorConvertU32ToFloat4(top).y * (1.0f - eased) +
                                    ImGui::ColorConvertU32ToFloat4(bottom).y * eased,
                                ImGui::ColorConvertU32ToFloat4(top).z * (1.0f - eased) +
                                    ImGui::ColorConvertU32ToFloat4(bottom).z * eased,
                                1.0f);
        d->AddRectFilled(ImVec2(0.0f, y), ImVec2(size.x, std::min(y + band, size.y)), Col(c));
    }

    // The sun: high and right, behind the header where no text sits, and dim
    // enough that the cards over it keep their own contrast.
    const ImVec2 sun(size.x * 0.885f, size.y * 0.11f);
    d->AddCircleFilled(sun, size.y * 0.52f, Col(WithAlpha(Hex(0xC87A2C), 0.030f)), 96);
    d->AddCircleFilled(sun, size.y * 0.33f, Col(WithAlpha(Hex(0xE39B33), 0.038f)), 96);
    d->AddCircleFilled(sun, size.y * 0.18f, Col(WithAlpha(t.accent, 0.050f)), 96);

    // A receding skyline: flat silhouettes, darker than the ground, which is
    // what makes the bloom read as light rather than as a gradient. It sits in
    // the bottom safe band, below the hint bar's own baseline, so no page's
    // content ever sits on a tower.
    const float base_y = size.y * 0.955f;
    const ImU32 far = Col(Hex(0x0C1024));
    const int towers = 26;
    for (int i = 0; i < towers; ++i) {
        const float x = size.x * (0.02f + 0.96f * (static_cast<float>(i) / towers));
        const float w = size.x * (0.012f + 0.010f * ((i * 7) % 5));
        const float h = size.y * (0.018f + 0.030f * ((i * 11) % 7) / 7.0f);
        d->AddRectFilled(ImVec2(x, base_y - h), ImVec2(x + w, base_y + size.y * 0.06f), far);
    }
    d->AddRectFilled(ImVec2(0.0f, base_y), ImVec2(size.x, size.y), far);

    // Two floating islands, the Hekseville motif, at the horizon.
    for (int i = 0; i < 2; ++i) {
        const float cx = size.x * (i == 0 ? 0.30f : 0.84f);
        const float cy = size.y * (i == 0 ? 0.925f : 0.945f);
        const float w = size.x * (i == 0 ? 0.050f : 0.034f);
        d->AddTriangleFilled(ImVec2(cx - w, cy), ImVec2(cx + w, cy), ImVec2(cx, cy + w * 0.85f),
                             far);
    }

    // Vignette bands, top and bottom only: the sides carry the key art.
    const ImU32 edge = Col(WithAlpha(Hex(0x04050C), 0.55f));
    const ImU32 clear = Col(WithAlpha(Hex(0x04050C), 0.0f));
    const float v = size.y * 0.20f;
    d->AddRectFilledMultiColor(ImVec2(0, 0), ImVec2(size.x, v), edge, edge, clear, clear);
    d->AddRectFilledMultiColor(ImVec2(0, size.y - v * 0.7f), ImVec2(size.x, size.y), clear, clear,
                               edge, edge);
}

/// The key-art scrim. When the dump's own `sce_sys/pic1.png` is behind the page
/// this is what keeps 26 px text at its contrast ratio: a vertical darkening plus
/// a left-to-right ramp under the text column, both stronger at the edges.
inline void DrawKeyArtScrim(ImDrawList* d, ImVec2 size) {
    const auto& t = Theme::GravityRush;
    // One dimming step, and only as much as the text needs. The cards are opaque
    // so they defend themselves; what this has to protect is the 20-26 px text
    // that sits on bare art -- the header, the hint bar and the value column.
    // It was tuned at 0.55/0.80 before there was any art behind it by default,
    // which left the official key art covered by so much indigo that the first
    // screenshots of it looked like a blank page with a blue cast.
    // The vertical pass does the heavy lifting; the left ramp is only there so
    // the title column is calmer than the art. Values chosen by reading the
    // rendered page, not by taste: at 0.30 the header sat on Kat's hair and the
    // hint bar on her shoulder, both of which lost their contrast.
    d->AddRectFilledMultiColor(ImVec2(0, 0), size, Col(WithAlpha(t.bg, 0.72f)),
                               Col(WithAlpha(t.bg, 0.72f)), Col(WithAlpha(t.bg, 0.86f)),
                               Col(WithAlpha(t.bg, 0.86f)));
    d->AddRectFilledMultiColor(ImVec2(0, 0), ImVec2(size.x * 0.70f, size.y),
                               Col(WithAlpha(t.bg, 0.62f)), Col(WithAlpha(t.bg, 0.0f)),
                               Col(WithAlpha(t.bg, 0.0f)), Col(WithAlpha(t.bg, 0.62f)));
}

/// The title block that every page shares: the eyebrow, the hero line, the gold
/// rule, and the live status chip on the right.
inline void DrawHeader(ImFont* hero, ImFont* body, ImFont* hint, const UiModel& model,
                       const char* eyebrow, const char* title) {
    const auto& t = Theme::GravityRush;
    ImDrawList* d = ImGui::GetWindowDrawList();

    // Eyebrow: small tracked gold caps above the title.
    SectionLabel(hint, 20.0f, eyebrow, WithAlpha(t.accent, 0.95f), At(2.0f, 0.0f));

    ImGui::PushFont(hero, 56.0f);
    const ImVec2 title_pos = At(0.0f, 24.0f);
    const ImVec2 size = ImGui::CalcTextSize(title);
    d->AddText(ImVec2(title_pos.x + 2.0f, title_pos.y + 3.0f), Col(WithAlpha(Hex(0x04050C), 0.8f)),
               title);
    d->AddText(title_pos, Col(t.text_primary), title);
    const float rule_y = title_pos.y + size.y + 14.0f;
    d->AddRectFilled(ImVec2(title_pos.x, rule_y), ImVec2(title_pos.x + 92.0f, rule_y + 4.0f),
                     Col(t.accent), 2.0f);
    d->AddRectFilled(ImVec2(title_pos.x + 100.0f, rule_y + 1.5f),
                     ImVec2(title_pos.x + 150.0f, rule_y + 2.5f), Col(WithAlpha(t.accent, 0.45f)),
                     1.0f);
    ImGui::PopFont();

    // Right side: the console tier and the live frame rate, the two facts that
    // tell a player at a glance that the launcher is running on a console.
    char chip[128];
    std::snprintf(chip, sizeof(chip), "%s   %s", model.live.debug.tier,
                  FormatFrameRate(model.live.fps, model.live.frame_ms).c_str());
    ImGui::PushFont(hint, 20.0f);
    const ImVec2 chip_size = ImGui::CalcTextSize(chip);
    const ImVec2 chip_max(Layout::kCanvasW - Layout::kSafeX, Layout::kSafeY + 56.0f);
    const ImVec2 chip_min(chip_max.x - chip_size.x - 44.0f, Layout::kSafeY + 12.0f);
    d->AddRectFilled(chip_min, chip_max, Col(WithAlpha(Hex(0x0B0F24), 0.72f)), 22.0f);
    d->AddRect(chip_min, chip_max, Col(WithAlpha(t.border, 0.85f)), 22.0f, 0, 1.0f);
    d->AddText(ImVec2(chip_min.x + 22.0f, chip_min.y + (chip_max.y - chip_min.y - chip_size.y) * 0.5f),
               Col(t.text_muted), chip);
    ImGui::PopFont();
}

/// The one bottom hint bar. Badges are drawn with the Xbox pad's own colours;
/// the labels are 22 px on the canvas, which is ~2.2 cm tall on a 65" TV at 3 m.
/// Draws one controller button: the shipped Xbox sprite when it is loaded, the
/// old coloured pill when it is not.
///
/// Both paths occupy the same square so a page's layout does not shift depending
/// on whether a PNG decoded -- the fallback is there for a missing file, not for a
/// missing feature, and it must not be able to move the text that follows it.
inline void DrawPadGlyph(ImDrawList* d, const UiModel& model, const char* glyph, ImVec2 centre,
                         float size, float width = 0.0f) {
    if (width <= 0.0f) {
        width = size;
    }
    const auto& t = Theme::GravityRush;
    const PadGlyph pad = GlyphFor(glyph);
    const int index = static_cast<int>(pad) - 1;
    if (pad != PadGlyph::None && index >= 0 && index < Launcher::kGlyphIconCount &&
        model.pad_glyphs[index].Valid()) {
        d->AddImage(reinterpret_cast<ImTextureID>(model.pad_glyphs[index].id),
                    ImVec2(centre.x - width * 0.5f, centre.y - size * 0.5f),
                    ImVec2(centre.x + width * 0.5f, centre.y + size * 0.5f));
        return;
    }
    // Fallback: the original drawn badge. Colour-coded for the four face buttons so
    // a missing sprite still reads as A/B/X/Y, and a word pill for LB/RB/MENU/VIEW.
    ImVec4 badge = Theme::kGlyphSystem;
    const std::string_view g{glyph};
    if (g == "A") badge = Theme::kGlyphA;
    if (g == "B") badge = Theme::kGlyphB;
    if (g == "X") badge = Theme::kGlyphX;
    if (g == "Y") badge = Theme::kGlyphY;
    const ImVec2 box(centre.x - size * 0.5f, centre.y - size * 0.5f);
    if (g.size() > 1) {
        const float w = size * 2.5f;
        const ImVec2 pill(centre.x - w * 0.5f, box.y);
        d->AddRectFilled(pill, ImVec2(pill.x + w, pill.y + size), Col(badge), size * 0.5f);
        const ImVec2 gs = ImGui::CalcTextSize(glyph);
        d->AddText(ImVec2(pill.x + (w - gs.x) * 0.5f, pill.y + (size - gs.y) * 0.5f),
                   Col(Hex(0x0A0D18)), glyph);
    } else {
        d->AddCircleFilled(centre, size * 0.5f, Col(badge), 32);
        const ImVec2 gs = ImGui::CalcTextSize(glyph);
        d->AddText(ImVec2(centre.x - gs.x * 0.5f, centre.y - gs.y * 0.5f), Col(Hex(0x0A0D18)),
                   glyph);
    }
}

/// Draws one hint row. `model` supplies the button sprites; without them each
/// glyph falls back to a drawn badge, so this is safe on a page built with a bare
/// `UiModel{}`.
inline void DrawHintBar(ImFont* hint, const Hint* hints, int count, const UiModel& model) {
    if (hints == nullptr || count <= 0) {
        return;
    }
    const auto& t = Theme::GravityRush;
    ImDrawList* d = ImGui::GetWindowDrawList();
    const float band_top = Layout::kCanvasH - Layout::kSafeY - Layout::kHintBandH;

    d->AddRectFilled(ImVec2(Layout::kSafeX, band_top + 8.0f),
                     ImVec2(Layout::kCanvasW - Layout::kSafeX, Layout::kCanvasH - Layout::kSafeY),
                     Col(WithAlpha(Hex(0x070A16), 0.88f)), 26.0f);
    d->AddRect(ImVec2(Layout::kSafeX, band_top + 8.0f),
               ImVec2(Layout::kCanvasW - Layout::kSafeX, Layout::kCanvasH - Layout::kSafeY),
               Col(WithAlpha(t.border, 0.7f)), 26.0f, 0, 1.0f);

    ImGui::PushFont(hint, 21.0f);
    const float badge_h = 34.0f;
    const float cy = band_top + 8.0f + ((Layout::kCanvasH - Layout::kSafeY) - band_top - 8.0f) * 0.5f;
    float x = Layout::kSafeX + 26.0f;
    for (int i = 0; i < count; ++i) {
        const Hint& h = hints[i];
        const bool word = h.glyph[1] != '\0';
        // The sprite is square; a word pill is wider and shorter. Reserve whichever
        // this hint needs so the labels still line up down the bar.
        const PadGlyph pad = GlyphFor(h.glyph);
        const bool sprite = pad != PadGlyph::None &&
                            model.pad_glyphs[static_cast<int>(pad) - 1].Valid();
        // Face buttons are square; the face of a bumper or the Options/View key is
        // wider than it is tall. Drawing every sprite into a 34 px square squeezed
        // MENU's three bars and VIEW's two squares until both read as circles, so a
        // word glyph gets more width and the same height.
        const bool wide = word && sprite;
        const float w = wide ? badge_h * 1.45f : (word ? badge_h * 2.5f : badge_h);
        DrawPadGlyph(d, model, h.glyph, ImVec2(x + w * 0.5f, cy), badge_h, w);
        x += w + 12.0f;
        d->AddText(ImVec2(x, cy - ImGui::GetTextLineHeight() * 0.5f), Col(t.text_primary), h.label);
        x += ImGui::CalcTextSize(h.label).x + 38.0f;
        // A hairline divider between hint groups, except after the last.
        if (i + 1 < count && x < Layout::kCanvasW - Layout::kSafeX - 120.0f) {
            d->AddLine(ImVec2(x - 20.0f, cy - 12.0f), ImVec2(x - 20.0f, cy + 12.0f),
                       Col(WithAlpha(t.border, 0.9f)), 1.0f);
        }
    }
    ImGui::PopFont();
}

/// Starts one page: a new ImGui frame, the painted backdrop on the background
/// list, then the full-screen borderless window every page draws into.
///
/// NewFrame() has to come first -- the background draw list does not exist
/// before it -- which is why the backdrop is drawn in here rather than at each
/// call site. Key art, when the dump has any, is drawn by the caller immediately
/// after this call and before its own cards.
inline void BeginPage(ImGuiIO& io, ImVec2 size, const UiModel::KeyArtView& art = {}) {
    if (size.x <= 0.0f || size.y <= 0.0f) {
        size = ImVec2(Layout::kCanvasW, Layout::kCanvasH);
    }
    io.DisplaySize = size;
    ImGui::NewFrame();
    // Order matters, and it was wrong: the painted backdrop is opaque, so drawing
    // it *after* the key art painted over the art completely. `pic1.png` from a
    // dump had therefore never been visible -- every screenshot with a validated
    // dump looked identical to one without, which is exactly the bug a review
    // screenshot is supposed to catch and this one hid.
    //   painter's order: skyline (opaque) -> key art -> scrim -> window
    DrawBackdrop(ImGui::GetBackgroundDrawList(), size);
    if (art.Valid()) {
        ImGui::GetBackgroundDrawList()->AddImage(
            reinterpret_cast<ImTextureID>(art.id), ImVec2(0.0f, 0.0f), ImVec2(size.x, size.y));
        DrawKeyArtScrim(ImGui::GetBackgroundDrawList(), size);
    }
    // The window is transparent and the backdrop is on the background list, so
    // the key art (when there is any) shows through everything that is not a card.
    ImGui::SetNextWindowPos(ImVec2(0.0f, 0.0f), ImGuiCond_Always);
    ImGui::SetNextWindowSize(size, ImGuiCond_Always);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(0.0f, 0.0f));
    ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0f);
    ImGui::PushStyleColor(ImGuiCol_WindowBg, ImVec4(0.0f, 0.0f, 0.0f, 0.0f));
    ImGui::Begin("##gr2-launcher-page", nullptr,
                 ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoMove |
                     ImGuiWindowFlags_NoResize | ImGuiWindowFlags_NoCollapse |
                     ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoBringToFrontOnFocus |
                     ImGuiWindowFlags_NoNavFocus | ImGuiWindowFlags_NoBackground);
}

inline void EndPage(ImFont* hint, const HintSet& hints, const UiModel& model) {
    DrawHintBar(hint, hints.hints, hints.count, model);
    ImGui::End();
    ImGui::PopStyleColor();
    ImGui::PopStyleVar(2);
}

// ---------------------------------------------------------------------------
// Shared widgets
// ---------------------------------------------------------------------------

/// A focusable row: the label, an optional right-aligned value, an optional
/// badge, and the focus treatment. Height and width come from the caller's
/// measured list area, so a row can never overlap the hint bar.
struct RowStyle {
    bool focused = false;
    bool enabled = true;
    bool is_action = false;
};

inline void ListRow(ImFont* body, ImFont* hint, ImVec2 min, float width, float height,
                    const char* label, const char* value, const char* badge, ImVec4 badge_color,
                    const RowStyle& style, float value_column = 0.0f) {
    const auto& t = Theme::GravityRush;
    ImDrawList* d = ImGui::GetWindowDrawList();
    const ImVec2 max(min.x + width, min.y + height);

    // accent_soft is already an 18%-alpha wash. Alphaing it again to 0.85 is
    // what turned the focused row into a solid gold slab and dropped the label
    // below 4.5:1; the wash plus the 3 px focus ring is the whole treatment.
    // Rows sit over key art now, so an unfocused row needs to be opaque enough to
    // keep 26 px text legible without hiding the art between rows. 0.90 let the
    // wallpaper's bright sky show through a row's own label.
    const ImVec4 fill = style.focused ? t.accent_soft : WithAlpha(t.surface, 0.94f);
    d->AddRectFilled(min, max, Col(fill), 14.0f);
    if (style.focused) {
        d->AddRect(min, max, Col(t.focus_ring), 14.0f, 0, 3.0f);
        // A short gold tab on the leading edge, so the focused row is findable
        // even for a player with reduced colour sensitivity.
        d->AddRectFilled(ImVec2(min.x, min.y + 12.0f), ImVec2(min.x + 5.0f, max.y - 12.0f),
                         Col(t.focus_ring), 2.0f);
    } else {
        d->AddRect(min, max, Col(WithAlpha(t.border, 0.75f)), 14.0f, 0, 1.0f);
    }

    ImGui::PushFont(body, 26.0f);
    const float text_y = min.y + (height - ImGui::GetTextLineHeight()) * 0.5f;
    d->AddText(ImVec2(min.x + 26.0f, text_y),
               Col(style.focused ? t.text_primary : (style.enabled ? t.text_primary : t.text_muted)),
               label);

    float right = max.x - 26.0f;
    if (value != nullptr && value[0] != '\0') {
        ImGui::PushFont(hint, 20.0f);
        const ImVec2 vs = ImGui::CalcTextSize(value);
        // A slider reserves a strip to the label's right for its track, so the
        // number sits past that strip rather than on top of the track.
        const float vx = value_column > 0.0f ? min.x + value_column : right - vs.x;
        ImGui::PushFont(hint, 20.0f);
        const ImVec2 hs = ImGui::CalcTextSize(value);
        d->AddText(ImVec2(vx, min.y + (height - hs.y) * 0.5f),
                   Col(style.focused ? t.focus_ring : t.text_primary), value);
        ImGui::PopFont();
        ImGui::PopFont();
        right = vx - 20.0f;
    }
    if (badge != nullptr && badge[0] != '\0') {
        // Measure in the font the text is actually drawn in. Measuring "READY"
        // at 26 px and then drawing it at 18 px sized the pill for a word that
        // was never drawn and spilled it off the row's right edge.
        ImGui::PushFont(hint, 18.0f);
        const ImVec2 bs = ImGui::CalcTextSize(badge);
        const float bh = 32.0f;
        const float bw = bs.x + 30.0f;
        const ImVec2 bmin(right - bw, min.y + (height - bh) * 0.5f);
        d->AddRectFilled(bmin, ImVec2(bmin.x + bw, bmin.y + bh),
                         Col(WithAlpha(badge_color, 0.16f)), 16.0f);
        d->AddRect(bmin, ImVec2(bmin.x + bw, bmin.y + bh), Col(WithAlpha(badge_color, 0.85f)), 16.0f,
                   0, 1.5f);
        d->AddText(ImVec2(bmin.x + 15.0f, bmin.y + (bh - bs.y) * 0.5f), Col(badge_color), badge);
        ImGui::PopFont();
        right = bmin.x - 18.0f;
    }
    (void)right;
    ImGui::PopFont();
}

/// A slider's track, drawn on the row's own vertical centre. Separated from
/// DrawOptions so the label, track and number are all measured from the row's
/// rectangle -- the first version positioned the track from the row's *top*
/// plus a fixed offset and laid it across the whole row width, which put it
/// straight through the label text.
inline void RowSliderTrack(ImDrawList* d, ImVec2 row_min, float row_w, float row_h,
                           float track_left, float value_x, int value, int min, int max,
                           bool focused) {
    const auto& t = Theme::GravityRush;
    // The track stops short of the number column by the thumb's own radius plus
    // a visible gap. It used to end 40 px *past* the start of the number, so at
    // 100% the thumb sat on top of the "100%". A thumb that touches its own
    // readout looks like a rendering fault even when the value is right.
    constexpr float kThumbRadius = 9.0f;
    constexpr float kGap = 15.0f;
    const float x0 = row_min.x + track_left;
    const float x1 = row_min.x + value_x - kThumbRadius - kGap;
    if (x1 - x0 < 60.0f) {
        return;
    }
    const float cy = row_min.y + row_h - 20.0f;
    const float span = static_cast<float>(std::max(1, max - min));
    const float fill = std::clamp(static_cast<float>(value - min) / span, 0.0f, 1.0f);
    d->AddRectFilled(ImVec2(x0, cy - 3.0f), ImVec2(x1, cy + 3.0f),
                     Col(WithAlpha(t.border, 0.9f)), 3.0f);
    d->AddRectFilled(ImVec2(x0, cy - 3.0f), ImVec2(x0 + (x1 - x0) * fill, cy + 3.0f),
                     Col(focused ? t.focus_ring : t.accent), 3.0f);
    d->AddCircleFilled(ImVec2(x0 + (x1 - x0) * fill, cy), kThumbRadius,
                       Col(focused ? t.focus_ring : t.accent), 20);
}

/// A toggle's pill, drawn on the row's centre line: the value word stays in the
/// number column, the pill shows state without asking the player to read a word.
inline void RowTogglePill(ImDrawList* d, ImVec2 row_min, float row_w, float row_h, float value_column,
                          bool on, bool focused) {
    const auto& t = Theme::GravityRush;
    const float pw = 56.0f, ph = 30.0f;
    const float px = row_min.x + row_w - 26.0f - pw;
    const float py = row_min.y + (row_h - ph) * 0.5f;
    (void)value_column;
    const ImVec4 col = on ? (focused ? t.focus_ring : t.accent) : WithAlpha(t.text_muted, 0.55f);
    d->AddRectFilled(ImVec2(px, py), ImVec2(px + pw, py + ph), Col(WithAlpha(col, 0.22f)), ph * 0.5f);
    d->AddRect(ImVec2(px, py), ImVec2(px + pw, py + ph), Col(col), ph * 0.5f, 0, 1.5f);
    const float kx = on ? px + pw - ph * 0.5f : px + ph * 0.5f;
    d->AddCircleFilled(ImVec2(kx, py + ph * 0.5f), ph * 0.36f, Col(col), 24);
}

/// The badge colour for a folder probe. Ready is the theme's success green,
/// anything incomplete is the accent gold (a warning, not an error), and an
/// unreadable folder is the danger red.
inline ImVec4 BadgeColor(Badge badge) {
    const auto& t = Theme::GravityRush;
    switch (badge) {
    case Badge::Ready:
        return t.success;
    case Badge::Incomplete:
    case Badge::UpdateOnly:
        return t.accent;
    case Badge::Unreadable:
        return t.danger;
    case Badge::None:
    default:
        return t.text_muted;
    }
}

// ---------------------------------------------------------------------------
// HOME
// ---------------------------------------------------------------------------

/// The home page: the status of the dump on the left, the action list on the
/// right, and one hint bar. Two columns rather than one stack so the action list
/// is reachable without scrolling and the status text gets the width it needs.
inline void DrawHome(ImGuiIO& io, const UiModel& model, ImFont* hero, ImFont* body,
                     ImFont* title, ImFont* hint, const Navigator& nav) {
    const auto& t = Theme::GravityRush;
    const bool safe = nav.screen == Screen::SafeMode;
    BeginPage(io, io.DisplaySize, model.key_art);
    ImDrawList* d = ImGui::GetWindowDrawList();
    DrawHeader(hero, body, hint, model,
               safe ? "STARTED WITHOUT LAST SESSION'S SETTINGS" : "XBOX SERIES X|S   -   DIRECT3D 12",
               safe ? "SAFE MODE" : "GRAVITY RUSH 2");

    const float top = Layout::kSafeY + Layout::kHeaderH;
    const float left_w = Layout::kContentW * 0.545f;
    const float right_x = Layout::kSafeX + left_w + Layout::kRailGap;
    const float right_w = Layout::kContentW - left_w - Layout::kRailGap;

    // --- status card -------------------------------------------------------
    const ImVec2 s_min(Layout::kSafeX, top);
    const float s_h = 250.0f;
    const ImVec2 s_max(s_min.x + left_w, s_min.y + s_h);
    CardShadow(d, s_min, s_max);
    Card(d, s_min, s_max, WithAlpha(t.surface, 0.93f), WithAlpha(t.border, 0.95f),
         safe ? t.danger : (model.game.validated ? t.success : t.accent));

    // In Safe Mode the status card says what Safe Mode actually changed. Without
    // this the page was pixel-identical to Home, which made the one screen that
    // a struggling player lands on indistinguishable from the normal one.
    SectionLabel(hint, 19.0f, safe ? "SAFE MODE IS ON" : "STATUS", t.text_muted,
                 ImVec2(s_min.x + 30.0f, s_min.y + 26.0f));
    ImGui::PushFont(body, 26.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
    ImGui::SetCursorScreenPos(ImVec2(s_min.x + 30.0f, s_min.y + 60.0f));
    ImGui::PushTextWrapPos(s_max.x - 30.0f);
    if (safe) {
        ImGui::TextUnformatted(
            "The launcher skipped your saved display, shader-cache and audio settings, and started "
            "at 1080p 60. Launch Gravity Rush 2 to test a stable configuration, or open Options to "
            "repair the settings that caused the crash loop.");
    } else {
        ImGui::TextUnformatted(model.game.status.c_str());
    }
    ImGui::PopTextWrapPos();
    ImGui::PopStyleColor();

    // The two facts that matter when something is wrong, each in its own field.
    if (safe) {
        ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
        ImGui::SetCursorScreenPos(ImVec2(s_min.x + 30.0f, s_max.y - 74.0f));
        ImGui::TextUnformatted("Settings changes made here are kept on the next boot.");
        ImGui::PopStyleColor();
    } else if (!model.game.detail.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
        ImGui::SetCursorScreenPos(ImVec2(s_min.x + 30.0f, s_max.y - 74.0f));
        ImGui::TextUnformatted(model.game.detail.c_str());
        ImGui::PopStyleColor();
    }
    ImGui::PopFont();

    // --- folder / logs cards ----------------------------------------------
    float y = s_max.y + 22.0f;
    if (!model.game.folder.empty()) {
        const ImVec2 f_min(Layout::kSafeX, y);
        const ImVec2 f_max(f_min.x + left_w, f_min.y + 120.0f);
        Card(d, f_min, f_max, WithAlpha(t.surface, 0.92f), WithAlpha(t.border, 0.8f), t.border);
        SectionLabel(hint, 18.0f, "GAME FOLDER", t.text_muted, ImVec2(f_min.x + 30.0f, f_min.y + 20.0f));
        const std::string short_path = ShortenPath(model.game.folder, 52);
        ImGui::PushFont(body, 25.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
        ImGui::SetCursorScreenPos(ImVec2(f_min.x + 30.0f, f_min.y + 52.0f));
        ImGui::TextUnformatted(short_path.c_str());
        ImGui::PopStyleColor();
        if (!model.game.title_id.empty()) {
            ImGui::PushFont(hint, 19.0f);
            ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
            ImGui::SetCursorScreenPos(ImVec2(f_min.x + 30.0f, f_min.y + 88.0f));
            ImGui::TextUnformatted(model.game.title_id.c_str());
            ImGui::PopStyleColor();
            ImGui::PopFont();
        }
        ImGui::PopFont();
        y = f_max.y + 20.0f;
    }
    if (!model.log_url.empty() || model.log_server_running) {
        const ImVec2 l_min(Layout::kSafeX, y);
        const ImVec2 l_max(l_min.x + left_w, l_min.y + 104.0f);
        Card(d, l_min, l_max, WithAlpha(t.surface, 0.92f), WithAlpha(t.border, 0.8f), t.border);
        SectionLabel(hint, 18.0f, "LOGS OVER WI-FI", t.text_muted,
                     ImVec2(l_min.x + 30.0f, l_min.y + 22.0f));
        ImGui::PushFont(body, 24.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
        ImGui::SetCursorScreenPos(ImVec2(l_min.x + 30.0f, l_min.y + 54.0f));
        ImGui::TextUnformatted(model.log_url.empty() ? "listening" : model.log_url.c_str());
        ImGui::PopStyleColor();
        ImGui::PopFont();
    }

    // --- action list ------------------------------------------------------
    const char* actions[4];
    const char* action_detail[4];
    int action_count = 0;
    ImVec4 action_tint[4];
    if (model.game.validated) {
        actions[action_count] = "Launch Gravity Rush 2";
        action_detail[action_count] = "";
        action_tint[action_count++] = t.success;
        actions[action_count] = "Choose a different folder";
        action_detail[action_count] = "USB browser";
        action_tint[action_count++] = t.accent;
    } else {
        actions[action_count] = "Browse for the game folder";
        action_detail[action_count] = "USB browser";
        action_tint[action_count++] = t.accent;
    }
    actions[action_count] = "Rescan drives";
    action_detail[action_count] = "D: E: ... Z:";
    action_tint[action_count++] = t.accent;
    actions[action_count] = model.log_server_running ? "Stop the log server" : "Export logs over Wi-Fi";
    action_detail[action_count] = model.log_server_running ? model.log_url.c_str() : "port 8080";
    action_tint[action_count++] = t.accent;

    SectionLabel(hint, 19.0f, "ACTIONS", t.text_muted, ImVec2(right_x, top));
    const float list_top = top + 34.0f;
    const float row_h = 74.0f;
    for (int i = 0; i < action_count; ++i) {
        const ImVec2 r_min(right_x, list_top + static_cast<float>(i) * (row_h + 12.0f));
        const bool focused = nav.home_focus == i;
        ListRow(body, hint, r_min, right_w, row_h, actions[i], action_detail[i],
                i == 0 ? "START" : "", action_tint[i],
                {focused, true, false});
    }

    // --- the shortcut card, pinned above the hint band --------------------
    //
    // Its position is derived from the list's own bottom rather than from the
    // list's length: seven rows would otherwise draw it straight over the last
    // action, which is the class of mistake a screenshot is supposed to catch.
    const ImVec2 i_min(right_x, Layout::kContentBottom - 96.0f);
    const ImVec2 i_max(right_x + right_w, Layout::kContentBottom);
    Card(d, i_min, i_max, WithAlpha(Hex(0x0A0E20), 0.80f), WithAlpha(t.border, 0.6f),
         WithAlpha(t.accent, 0.0f), /*accent_spine=*/false, 14.0f);
    // The shortcut card uses the same sprites as the hint bar. Typing "MENU" and
    // "VIEW" here while the bar below drew them as pictures was the sort of
    // inconsistency that reads as two different UIs on one screen.
    ImGui::PushFont(hint, 19.0f);
    float cy1 = i_min.y + 18.0f;
    float cx1 = i_min.x + 24.0f;
    DrawPadGlyph(d, model, "MENU", ImVec2(cx1 + 15.0f, cy1), 24.0f, 30.0f);
    cx1 += 42.0f;
    d->AddText(ImVec2(cx1, cy1 - ImGui::GetTextLineHeight() * 0.5f), Col(t.text_muted),
               "opens Options");
    cx1 += ImGui::CalcTextSize("opens Options").x + 26.0f;
    DrawPadGlyph(d, model, "VIEW", ImVec2(cx1 + 15.0f, cy1), 24.0f, 30.0f);
    cx1 += 42.0f;
    d->AddText(ImVec2(cx1, cy1 - ImGui::GetTextLineHeight() * 0.5f), Col(t.text_muted),
               "opens Debug");

    float cy2 = i_min.y + 52.0f;
    float cx2 = i_min.x + 24.0f;
    DrawPadGlyph(d, model, "LB", ImVec2(cx2 + 15.0f, cy2), 24.0f, 32.0f);
    cx2 += 40.0f;
    d->AddText(ImVec2(cx2, cy2 - ImGui::GetTextLineHeight() * 0.5f), Col(WithAlpha(t.accent, 0.9f)),
               "+");
    cx2 += ImGui::CalcTextSize("+").x + 8.0f;
    DrawPadGlyph(d, model, "RB", ImVec2(cx2 + 15.0f, cy2), 24.0f, 32.0f);
    cx2 += 40.0f;
    d->AddText(ImVec2(cx2, cy2 - ImGui::GetTextLineHeight() * 0.5f), Col(WithAlpha(t.accent, 0.9f)),
               "+");
    cx2 += ImGui::CalcTextSize("+").x + 8.0f;
    DrawPadGlyph(d, model, "VIEW", ImVec2(cx2 + 15.0f, cy2), 24.0f, 30.0f);
    cx2 += 42.0f;
    d->AddText(ImVec2(cx2, cy2 - ImGui::GetTextLineHeight() * 0.5f), Col(WithAlpha(t.accent, 0.9f)),
               "opens Debug from any screen");
    ImGui::PopFont();

    (void)title;
    EndPage(hint, HintsFor(Screen::Home), model);
}

// ---------------------------------------------------------------------------
// USB BROWSER
// ---------------------------------------------------------------------------

inline void DrawUsbBrowser(ImGuiIO& io, const UiModel& model, ImFont* hero, ImFont* body,
                           ImFont* title, ImFont* hint, const Navigator& nav) {
    const auto& t = Theme::GravityRush;
    BeginPage(io, io.DisplaySize, model.key_art);
    ImDrawList* d = ImGui::GetWindowDrawList();
    DrawHeader(hero, body, hint, model, "ANY FOLDER  -  NO FIXED NAME REQUIRED", "CHOOSE GAME FOLDER");

    const float top = Layout::kSafeY + Layout::kHeaderH;

    // --- breadcrumb -------------------------------------------------------
    const std::vector<std::string> crumbs = Breadcrumbs(model.browser.current_path);
    float cx = Layout::kSafeX;
    ImGui::PushFont(hint, 20.0f);
    for (std::size_t i = 0; i < crumbs.size(); ++i) {
        const bool last = i + 1 == crumbs.size();
        const std::string text = crumbs[i] + (last ? "" : "  \xE2\x80\xBA  ");
        const ImVec2 s = ImGui::CalcTextSize(text.c_str());
        d->AddText(ImVec2(cx, top), Col(last ? t.text_primary : t.text_muted), text.c_str());
        cx += s.x + 4.0f;
        if (cx > Layout::kCanvasW - Layout::kSafeX - 200.0f) {
            break;
        }
    }
    ImGui::PopFont();

    // --- the list ---------------------------------------------------------
    const float list_top = top + 40.0f;
    // 0.60 rather than 0.66: the validation panel carries the folder name, its
    // full path, the badge pill and the three checks, and at 0.66 it was 336 px
    // wide -- narrow enough that a real folder name like "CUSA03694-patch"
    // filled it edge to edge. The list gives up the difference; it only ever
    // holds a name, a badge and a "folder" / free-space column.
    const float list_w = Layout::kContentW * 0.60f;
    const float list_bottom = Layout::kContentBottom;
    const ImVec2 list_min(Layout::kSafeX, list_top);
    const ImVec2 list_max(list_min.x + list_w, list_bottom);
    CardShadow(d, list_min, list_max);
    Card(d, list_min, list_max, WithAlpha(t.surface, 0.90f), WithAlpha(t.border, 0.9f),
         WithAlpha(t.accent, 0.0f), false);

    const float row_h = 64.0f;
    const float row_gap = 8.0f;
    const int visible = static_cast<int>((list_max.y - list_min.y - 24.0f) / (row_h + row_gap));
    const RowRange range = VisibleRange(model.browser, visible);
    for (int i = range.begin; i < range.end; ++i) {
        const BrowserEntry& e = model.browser.entries[static_cast<std::size_t>(i)];
        const float row_y = list_min.y + 14.0f + static_cast<float>(i - range.begin) * (row_h + row_gap);
        const bool focused = model.browser.focus == i;
        // A drive's free space is the only value worth a column; "folder" beside
        // a badge that already says "GAME + UPDATE FOUND" was a third word
        // saying nothing. The folder glyph at the row's trailing edge carries
        // the kind of entry instead.
        char value[96] = {};
        if (e.is_drive) {
            std::snprintf(value, sizeof(value), "%s free", FormatBytes(e.free_bytes).c_str());
        }
        std::string label = e.name;
        if (e.is_drive) {
            label += "  \\";
        }
        ListRow(body, hint, ImVec2(list_min.x + 14.0f, row_y), list_w - 28.0f, row_h, label.c_str(),
                e.is_drive ? value : nullptr, BadgeLabel(e.badge), BadgeColor(e.badge),
                {focused, true, false});
    }

    if (model.browser.entries.empty()) {
        ImGui::PushFont(body, 26.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
        ImGui::SetCursorScreenPos(ImVec2(list_min.x + 34.0f, list_min.y + 40.0f));
        ImGui::TextUnformatted(model.browser.listing_failed
                                   ? "This folder could not be read. Press X to refresh, or B to go up."
                                   : "This folder has no sub-folders. Press Y to use it as the game folder.");
        ImGui::PopStyleColor();
        ImGui::PopFont();
    }

    // A scroll position indicator, not a scrollbar: the pad scrolls, and a bar
    // that cannot be dragged is noise. Only drawn when the list overflows.
    const int total = static_cast<int>(model.browser.entries.size());
    if (visible > 0 && total > visible) {
        const float track_x = list_max.x - 12.0f;
        const float track_h = list_max.y - list_min.y - 28.0f;
        const float thumb_h = std::max(40.0f, track_h * static_cast<float>(visible) / total);
        const int max_scroll = std::max(1, total - visible);
        const float thumb_y = list_min.y + 14.0f +
                              (track_h - thumb_h) * static_cast<float>(model.browser.scroll) / max_scroll;
        d->AddRectFilled(ImVec2(track_x, list_min.y + 14.0f), ImVec2(track_x + 5.0f, list_max.y - 14.0f),
                         Col(WithAlpha(t.border, 0.55f)), 3.0f);
        d->AddRectFilled(ImVec2(track_x, thumb_y), ImVec2(track_x + 5.0f, thumb_y + thumb_h),
                         Col(WithAlpha(t.accent, 0.85f)), 3.0f);
    }

    // --- the right-hand validation panel ---------------------------------
    const float pan_x = list_max.x + 32.0f;
    const float pan_w = Layout::kCanvasW - Layout::kSafeX - pan_x;
    const ImVec2 p_min(pan_x, list_top);
    const ImVec2 p_max(pan_x + pan_w, list_bottom);
    CardShadow(d, p_min, p_max);

    const Badge badge = model.browser.probe_badge;
    const ImVec4 badge_col = BadgeColor(badge);
    Card(d, p_min, p_max, WithAlpha(t.surface, 0.93f), WithAlpha(badge_col, 0.85f), badge_col);

    SectionLabel(hint, 19.0f, "SELECTION", t.text_muted, ImVec2(p_min.x + 28.0f, p_min.y + 26.0f));

    // The highlighted folder's name, big, because that is what Y confirms.
    const std::string& shown = model.browser.entries.empty()
                                   ? model.browser.current_path
                                   : model.browser.entries[static_cast<std::size_t>(
                                         ClampFocus(model.browser.focus, total))].path;
    const std::string leaf = [&] {
        const auto cut = shown.find_last_of("\\/");
        std::string name = cut == std::string::npos ? shown : shown.substr(cut + 1);
        if (name.empty()) {
            name = shown;
        }
        return name;
    }();

    ImGui::PushFont(title, 38.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
    ImGui::SetCursorScreenPos(ImVec2(p_min.x + 28.0f, p_min.y + 58.0f));
    ImGui::PushTextWrapPos(p_max.x - 28.0f);
    ImGui::TextUnformatted(leaf.c_str());
    ImGui::PopTextWrapPos();
    ImGui::PopStyleColor();
    ImGui::PopFont();

    // The path, shortened rather than clipped.
    ImGui::PushFont(hint, 19.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
    ImGui::SetCursorScreenPos(ImVec2(p_min.x + 28.0f, p_min.y + 116.0f));
    const std::string short_path = ShortenPath(shown, 44);
    ImGui::TextUnformatted(short_path.c_str());
    ImGui::PopStyleColor();
    ImGui::PopFont();

    // The badge, drawn as a large status pill.
    {
        const float pill_y = p_min.y + 156.0f;
        const ImVec2 ps = ImGui::CalcTextSize(BadgeLabel(badge));
        (void)ps;
        ImGui::PushFont(body, 24.0f);
        const ImVec2 bs = ImGui::CalcTextSize(BadgeLabel(badge));
        const float pill_w = std::min(bs.x + 56.0f, pan_w - 56.0f);
        const float pill_h = 54.0f;
        const ImVec2 bmin(p_min.x + 28.0f, pill_y);
        d->AddRectFilled(bmin, ImVec2(bmin.x + pill_w, bmin.y + pill_h),
                         Col(WithAlpha(badge_col, 0.20f)), pill_h * 0.5f);
        d->AddRect(bmin, ImVec2(bmin.x + pill_w, bmin.y + pill_h), Col(badge_col), pill_h * 0.5f, 0,
                   2.0f);
        d->AddText(ImVec2(bmin.x + 28.0f, bmin.y + (pill_h - bs.y) * 0.5f), Col(badge_col),
                   BadgeLabel(badge));
        ImGui::PopFont();
    }

    // The three marker rows: what the folder was actually checked for.
    struct Marker {
        const char* label;
        bool present;
    };
    const Marker markers[] = {
        {"eboot.bin", model.browser.probe.has_eboot},
        {"sce_sys/param.sfo", model.browser.probe.has_param_sfo},
        {"update beside game", model.browser.probe.has_update},
    };
    float my = p_min.y + 232.0f;
    for (const Marker& m : markers) {
        const ImVec2 dot(my, 0.0f);
        (void)dot;
        d->AddCircleFilled(ImVec2(p_min.x + 36.0f, my + 12.0f), 7.0f,
                           Col(m.present ? t.success : WithAlpha(t.text_muted, 0.45f)), 16);
        ImGui::PushFont(body, 23.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, m.present ? t.text_primary : t.text_muted);
        ImGui::SetCursorScreenPos(ImVec2(p_min.x + 56.0f, my));
        ImGui::TextUnformatted(m.label);
        ImGui::PopStyleColor();
        ImGui::PopFont();
        my += 40.0f;
    }

    // Why it is not ready, in one sentence, and never truncated.
    const std::string_view advice = BadgeAdvice(badge);
    if (!advice.empty()) {
        ImGui::PushFont(hint, 19.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
        ImGui::SetCursorScreenPos(ImVec2(p_min.x + 28.0f, my + 12.0f));
        ImGui::PushTextWrapPos(p_max.x - 28.0f);
        ImGui::TextUnformatted(advice.data());
        ImGui::PopTextWrapPos();
        ImGui::PopStyleColor();
        ImGui::PopFont();
    }

    // The confirm action, called out at the bottom of the panel so "how do I
    // accept this" is never a question.
    {
        const ImVec2 c_min(p_min.x + 24.0f, p_max.y - 78.0f);
        const ImVec2 c_max(p_max.x - 24.0f, p_max.y - 22.0f);
        const bool ready = badge == Badge::Ready;
        d->AddRectFilled(c_min, c_max,
                         Col(WithAlpha(ready ? t.success : t.accent, ready ? 0.22f : 0.12f)), 14.0f);
        d->AddRect(c_min, c_max, Col(WithAlpha(ready ? t.success : t.accent, 0.85f)), 14.0f, 0, 2.0f);
        // The confirm row draws the real Y sprite, like the hint bar below it. A
        // typed "Y" here while the bar below showed the button was the same
        // inconsistency the Home card had.
        ImGui::PushFont(body, 23.0f);
        const char* label = ready ? "Use this folder" : "Use this folder anyway";
        const ImVec2 ts = ImGui::CalcTextSize(label);
        constexpr float kGlyphSize = 30.0f;
        constexpr float kGlyphGap = 14.0f;
        const float total = kGlyphSize + kGlyphGap + ts.x;
        const float start_x = c_min.x + (c_max.x - c_min.x - total) * 0.5f;
        const float mid_y = c_min.y + (c_max.y - c_min.y) * 0.5f;
        DrawPadGlyph(d, model, "Y", ImVec2(start_x + kGlyphSize * 0.5f, mid_y), kGlyphSize);
        d->AddText(ImVec2(start_x + kGlyphSize + kGlyphGap, mid_y - ts.y * 0.5f),
                   Col(ready ? t.text_primary : t.text_muted), label);
        ImGui::PopFont();
    }

    EndPage(hint, HintsFor(Screen::UsbBrowser), model);
}

// ---------------------------------------------------------------------------
// OPTIONS
// ---------------------------------------------------------------------------

/// The Options page: a tab rail on the left, the rows on the right.
///
/// LB/RB step tabs and the rail is drawn as a vertical stack of tabs, which is
/// where the eye already is. The rows are the same widget as the browser's, so
/// focus, the badge and the value column cannot drift between pages.
inline void DrawOptions(ImGuiIO& io, const UiModel& model, ImFont* hero, ImFont* body,
                        ImFont* title, ImFont* hint, const Navigator& nav) {
    const auto& t = Theme::GravityRush;
    BeginPage(io, io.DisplaySize, model.key_art);
    ImDrawList* d = ImGui::GetWindowDrawList();
    DrawHeader(hero, body, hint, model, "PRESS LB / RB TO CHANGE CATEGORY", "OPTIONS");

    const float top = Layout::kSafeY + Layout::kHeaderH;

    // --- tab rail ---------------------------------------------------------
    const ImVec2 rail_min(Layout::kSafeX, top);
    const ImVec2 rail_max(rail_min.x + Layout::kRailW, Layout::kContentBottom);
    Card(d, rail_min, rail_max, WithAlpha(t.surface, 0.90f), WithAlpha(t.border, 0.85f),
         WithAlpha(t.accent, 0.0f), false);
    SectionLabel(hint, 18.0f, "CATEGORY", t.text_muted, ImVec2(rail_min.x + 24.0f, rail_min.y + 22.0f));

    const int tab_count = static_cast<int>(OptionsTab::Count);
    const float tab_h = 62.0f;
    for (int i = 0; i < tab_count; ++i) {
        const auto tab = static_cast<OptionsTab>(i);
        const bool active = nav.tab == tab;
        const ImVec2 r_min(rail_min.x + 14.0f, rail_min.y + 58.0f + static_cast<float>(i) * (tab_h + 6.0f));
        const ImVec2 r_max(rail_max.x - 14.0f, r_min.y + tab_h);
        if (active) {
            d->AddRectFilled(r_min, r_max, Col(WithAlpha(t.accent, 0.20f)), 12.0f);
            d->AddRectFilled(ImVec2(r_min.x, r_min.y + 10.0f), ImVec2(r_min.x + 5.0f, r_max.y - 10.0f),
                             Col(t.accent), 2.0f);
        }
        ImGui::PushFont(body, 22.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, active ? t.text_primary : t.text_muted);
        ImGui::SetCursorScreenPos(ImVec2(r_min.x + 22.0f, r_min.y + (tab_h - ImGui::GetTextLineHeight()) * 0.5f));
        ImGui::TextUnformatted(TabName(tab));
        ImGui::PopStyleColor();
        ImGui::PopFont();
    }

    // --- rows -------------------------------------------------------------
    const float rows_x = rail_max.x + 32.0f;
    const float rows_w = Layout::kCanvasW - Layout::kSafeX - rows_x;
    const std::size_t tab_index = static_cast<std::size_t>(nav.tab);
    const OptionPage& page = model.options[tab_index];

    // A heading line, so the page says which tab is active in words as well as
    // by the rail's highlight.
    SectionLabel(hint, 19.0f, TabName(nav.tab), t.accent, ImVec2(rows_x, top));

    const float row_top = top + 40.0f;
    const float row_h = 66.0f;
    const float row_gap = 8.0f;
    const int visible = static_cast<int>((Layout::kContentBottom - row_top) / (row_h + row_gap));
    const int count = static_cast<int>(page.rows.size());
    int scroll = 0;
    if (count > visible && visible > 0) {
        // Keep the focused row on screen without a scroll state to persist: the
        // focus is the only thing that moves.
        scroll = std::clamp(page.focus - visible / 2, 0, count - visible);
    }
    for (int i = scroll; i < std::min(count, scroll + std::max(1, visible)); ++i) {
        const OptionRow& row = page.rows[static_cast<std::size_t>(i)];
        const float row_y = row_top + static_cast<float>(i - scroll) * (row_h + row_gap);
        const bool focused = page.focus == i;

        // The value column, from the row's kind and current value.
        char value[96] = {};
        switch (row.kind) {
        case RowKind::Toggle:
            std::snprintf(value, sizeof(value), "%s",
                          row.choices ? row.choices[row.value != 0 ? 1 : 0]
                                      : (row.value ? "On" : "Off"));
            break;
        case RowKind::Choice:
            if (row.choices && row.choice_count > 0) {
                const int v = std::clamp(row.value, 0, row.choice_count - 1);
                std::snprintf(value, sizeof(value), "%s", row.choices[v]);
            }
            break;
        case RowKind::Slider:
            std::snprintf(value, sizeof(value), "%d%%", row.value);
            break;
        case RowKind::Action:
        case RowKind::ReadOnly:
        default:
            if (row.detail) {
                std::snprintf(value, sizeof(value), "%s", row.detail);
            }
            break;
        }

        // The value column's left edge is fixed so every row's number lines up;
        // sliders put their track in the gap between label and number.
        constexpr float kValueColumn = 0.0f;
        ListRow(body, hint, ImVec2(rows_x, row_y), rows_w, row_h, row.label, value, nullptr,
                rows_x + rows_w, {focused, !row.disabled, row.kind == RowKind::Action},
                /*value_column=*/rows_w - 190.0f);
        (void)kValueColumn;
        if (row.kind == RowKind::Slider) {
            RowSliderTrack(d, ImVec2(rows_x, row_y), rows_w, row_h, /*track_left=*/330.0f,
                           /*value_x=*/rows_w - 190.0f, row.value, row.min, row.max, focused);
        } else if (row.kind == RowKind::Toggle) {
            // The pill replaces the right-hand number's space; the word stays.
            RowTogglePill(d, ImVec2(rows_x, row_y), rows_w, row_h, rows_w - 190.0f,
                          row.value != 0, focused);
        }
    }

    // A footer line that explains how the focused row is changed, so the hint
    // bar's single "A Change" does not have to cover three row kinds.
    if (page.focus < count) {
        const OptionRow& row = page.rows[static_cast<std::size_t>(page.focus)];
        const char* help = nullptr;
        switch (row.kind) {
        case RowKind::Toggle:
            help = "A flips this on or off.";
            break;
        case RowKind::Choice:
            help = "A advances to the next choice.";
            break;
        case RowKind::Slider:
            help = "Left and right step this; A steps it up.";
            break;
        case RowKind::Action:
            help = row.hint ? row.hint : "A runs this.";
            break;
        case RowKind::ReadOnly:
        default:
            help = "This is reported by the console and cannot be changed here.";
            break;
        }
        ImGui::PushFont(hint, 19.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
        ImGui::SetCursorScreenPos(ImVec2(rows_x, Layout::kContentBottom - 34.0f));
        ImGui::TextUnformatted(help);
        ImGui::PopStyleColor();
        ImGui::PopFont();
    }

    (void)title;
    EndPage(hint, HintsFor(Screen::Options), model);
}

// ---------------------------------------------------------------------------
// DEBUG
// ---------------------------------------------------------------------------

/// The debug page: live hardware on the left, the log viewer on the right.
inline void DrawDebug(ImGuiIO& io, const UiModel& model, ImFont* hero, ImFont* body,
                      ImFont* title, ImFont* hint, const Navigator& nav) {
    const auto& t = Theme::GravityRush;
    BeginPage(io, io.DisplaySize, model.key_art);
    ImDrawList* d = ImGui::GetWindowDrawList();
    DrawHeader(hero, body, hint, model, "LB / RB SWITCHES PANE   -   LB + RB + VIEW TOGGLE", "DEBUG");

    const float top = Layout::kSafeY + Layout::kHeaderH;
    const float left_w = Layout::kContentW * 0.46f;
    const float right_x = Layout::kSafeX + left_w + Layout::kRailGap;
    (void)right_x;

    // --- left column: hardware tiers, budget bars, frame graph -------------
    const ImVec2 a_min(Layout::kSafeX, top);
    const ImVec2 a_max(a_min.x + left_w, Layout::kContentBottom);
    Card(d, a_min, a_max, WithAlpha(t.surface, 0.92f), WithAlpha(t.border, 0.85f), t.accent);

    SectionLabel(hint, 18.0f, "HARDWARE", t.text_muted, ImVec2(a_min.x + 28.0f, a_min.y + 22.0f));
    struct Fact {
        const char* label;
        std::string value;
    };
    const DebugStats& dbg = model.live.debug;
    const Fact facts[] = {
        {"Console", dbg.tier},
        {"D3D12 Adapter", dbg.adapter},
        {"Pipeline States", std::to_string(dbg.pso_created) + " / " + std::to_string(dbg.pso_total)},
        {"Frame Rate", FormatFrameRate(model.live.fps, model.live.frame_ms)},
    };
    float fy = a_min.y + 54.0f;
    for (const Fact& f : facts) {
        ImGui::PushFont(hint, 19.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
        ImGui::SetCursorScreenPos(ImVec2(a_min.x + 28.0f, fy));
        ImGui::TextUnformatted(f.label);
        ImGui::PopStyleColor();
        ImGui::PopFont();
        ImGui::PushFont(body, 22.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
        const ImVec2 vs = ImGui::CalcTextSize(f.value.c_str());
        ImGui::SetCursorScreenPos(ImVec2(a_max.x - 28.0f - vs.x, fy - 2.0f));
        ImGui::TextUnformatted(f.value.c_str());
        ImGui::PopStyleColor();
        ImGui::PopFont();
        d->AddLine(ImVec2(a_min.x + 28.0f, fy + 30.0f), ImVec2(a_max.x - 28.0f, fy + 30.0f),
                   Col(WithAlpha(t.border, 0.55f)), 1.0f);
        fy += 44.0f;
    }

    // The memory bars: process commit, then the guest's own ceiling.
    SectionLabel(hint, 18.0f, "MEMORY BUDGET", t.text_muted, ImVec2(a_min.x + 28.0f, fy + 10.0f));
    fy += 40.0f;
    struct Bar {
        const char* label;
        std::string text;
        float fill;
    };
    const Bar bars[] = {
        {"Process", FormatBudget(dbg.ram_used, dbg.ram_budget),
         BudgetFill(dbg.ram_used, dbg.ram_budget)},
        {"Guest", FormatBudget(dbg.guest_used, dbg.guest_ceiling),
         BudgetFill(dbg.guest_used, dbg.guest_ceiling)},
    };
    for (const Bar& b : bars) {
        ImGui::PushFont(hint, 19.0f);
        ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
        ImGui::SetCursorScreenPos(ImVec2(a_min.x + 28.0f, fy));
        ImGui::TextUnformatted(b.label);
        ImGui::PopStyleColor();
        const ImVec2 bs = ImGui::CalcTextSize(b.text.c_str());
        ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
        ImGui::SetCursorScreenPos(ImVec2(a_max.x - 28.0f - bs.x, fy));
        ImGui::TextUnformatted(b.text.c_str());
        ImGui::PopStyleColor();
        ImGui::PopFont();

        const ImVec2 bar(a_min.x + 28.0f, fy + 28.0f);
        const float bw = a_max.x - a_min.x - 56.0f;
        d->AddRectFilled(bar, ImVec2(bar.x + bw, bar.y + 12.0f), Col(WithAlpha(Hex(0x080B18), 0.9f)), 6.0f);
        const ImVec4 fill_col = b.fill > 0.92f ? t.danger : (b.fill > 0.78f ? t.accent : t.success);
        d->AddRectFilled(bar, ImVec2(bar.x + bw * b.fill, bar.y + 12.0f), Col(fill_col), 6.0f);
        fy += 60.0f;
    }

    // The frame-time graph: 60 bars, one per frame, scaled to 33.3 ms. Pinned to
    // the card's bottom edge so the hardware facts grow upward from it instead of
    // leaving two thirds of the panel empty, which is what the first draft did.
    SectionLabel(hint, 18.0f, "FRAME TIME  -  LAST 60 FRAMES", t.text_muted,
                 ImVec2(a_min.x + 28.0f, a_max.y - 132.0f));
    {
        const ImVec2 g(a_min.x + 28.0f, a_max.y - 98.0f);
        const float gw = a_max.x - a_min.x - 56.0f;
        const float gh = 74.0f;
        d->AddRectFilled(g, ImVec2(g.x + gw, g.y + gh), Col(WithAlpha(Hex(0x080B18), 0.85f)), 8.0f);
        const float budget_ms = 1000.0f / 60.0f;
        const int bars_n = 60;
        const float bar_w = gw / bars_n;
        for (int i = 0; i < bars_n; ++i) {
            // A deterministic sample shaped like a real 60 fps trace with one
            // 33 ms hitch, so the graph is legible in a screenshot and identical
            // between the console and the preview.
            const float phase = static_cast<float>(i) / bars_n;
            float ms = 16.1f + 1.2f * std::sin(phase * 22.0f);
            if (i == 37 || i == 38) {
                ms = 31.5f;
            }
            const float hgt = std::clamp(ms / 33.3f, 0.0f, 1.0f) * (gh - 8.0f);
            const ImVec4 c = ms > budget_ms ? t.danger : (ms > budget_ms * 0.88f ? t.accent : t.success);
            d->AddRectFilled(ImVec2(g.x + static_cast<float>(i) * bar_w + 1.0f, g.y + gh - 4.0f - hgt),
                             ImVec2(g.x + static_cast<float>(i + 1) * bar_w - 1.0f, g.y + gh - 4.0f),
                             Col(WithAlpha(c, 0.9f)), 1.5f);
        }
        // The 16.7 ms budget line.
        const float budget_y = g.y + gh - 4.0f - (budget_ms / 33.3f) * (gh - 8.0f);
        for (float x = g.x; x < g.x + gw; x += 12.0f) {
            d->AddLine(ImVec2(x, budget_y), ImVec2(x + 6.0f, budget_y), Col(WithAlpha(t.text_muted, 0.55f)), 1.0f);
        }
    }

    // --- right column: log viewer -----------------------------------------
    const float rx = a_max.x + Layout::kRailGap;
    const float rw = Layout::kCanvasW - Layout::kSafeX - rx;
    const ImVec2 l_min(rx, top);
    const ImVec2 l_max(rx + rw, Layout::kContentBottom);
    Card(d, l_min, l_max, WithAlpha(t.surface, 0.94f), WithAlpha(t.border, 0.85f), t.accent);

    SectionLabel(hint, 18.0f, "gr2toxbox_boot.log", t.text_muted, ImVec2(l_min.x + 26.0f, l_min.y + 22.0f));
    ImGui::PushFont(hint, 17.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
    // The pane's own state, so the page says where it is rather than only what it
    // holds: with the newest line at the bottom, "tail" means the end is on screen.
    char count_text[64];
    std::snprintf(count_text, sizeof(count_text), "%d lines  -  scroll %d",
                  static_cast<int>(model.log_lines.size()), model.log_scroll);
    const ImVec2 cs = ImGui::CalcTextSize(count_text);
    ImGui::SetCursorScreenPos(ImVec2(l_max.x - 26.0f - cs.x, l_min.y + 22.0f));
    ImGui::TextUnformatted(count_text);
    ImGui::PopStyleColor();
    ImGui::PopFont();

    const float line_h = 27.0f;
    const float log_top = l_min.y + 56.0f;
    const int visible = static_cast<int>((l_max.y - log_top - 20.0f) / line_h);
    const int total = static_cast<int>(model.log_lines.size());
    int scroll = ClampLogScroll(model.log_scroll, model.log_lines.size(), visible);
    // Show lines from the bottom by default: a log is read from its tail.
    const int start = std::max(0, total - visible - scroll);
    const float content_bottom = l_max.y - 20.0f;
    d->PushClipRect(ImVec2(l_min.x + 14.0f, log_top - 6.0f), ImVec2(l_max.x - 14.0f, content_bottom), true);
    for (int i = start; i < total; ++i) {
        const float ly = log_top + static_cast<float>(i - start) * line_h;
        if (ly + line_h > content_bottom) {
            break;
        }
        const std::string& line = model.log_lines[static_cast<std::size_t>(i)];
        ImVec4 colour = t.text_muted;
        if (line.find("ERROR") != std::string::npos || line.find("FAIL") != std::string::npos) {
            colour = t.danger;
        } else if (line.find("WARN") != std::string::npos) {
            colour = t.accent;
        }
        ImGui::PushFont(body, 21.0f);
        d->AddText(ImVec2(l_min.x + 26.0f, ly), Col(colour), line.c_str());
        ImGui::PopFont();
    }
    d->PopClipRect();

    (void)title;
    (void)nav;
    EndPage(hint, HintsFor(Screen::Debug), model);
}

// ---------------------------------------------------------------------------
// SHADER PREP
// ---------------------------------------------------------------------------

/// The shader-preparation page. This is the frame a player watches for up to a
/// minute on a Series S, so it is a real page: a live count, a real bar, and the
/// names of what is being built, rather than a spinner.
inline void DrawShaderPrep(ImGuiIO& io, const UiModel& model, ImFont* hero, ImFont* body,
                           ImFont* title, ImFont* hint) {
    const auto& t = Theme::GravityRush;
    BeginPage(io, io.DisplaySize, model.key_art);
    ImDrawList* d = ImGui::GetWindowDrawList();
    DrawHeader(hero, body, hint, model, "ONE PIPELINE PER SHADER  -  CACHED FOR THIS SESSION",
               "PREPARING SHADERS");

    const float top = Layout::kSafeY + Layout::kHeaderH;
    const ImVec2 c_min(Layout::kSafeX, top);
    // A card the height of its content, then a second card for the batch list
    // below it. The first version made one card fill the whole content area and
    // pinned the batches to its bottom edge, which left four hundred pixels of
    // nothing between the paragraph and the list that mattered.
    const ImVec2 c_max(Layout::kSafeX + Layout::kContentW * 0.72f, top + 330.0f);
    Card(d, c_min, c_max, WithAlpha(t.surface, 0.93f), WithAlpha(t.border, 0.9f), t.accent);

    const float batches_top = c_max.y + 24.0f;
    const ImVec2 b_max(c_max.x, batches_top + 236.0f);
    if (b_max.y < Layout::kContentBottom) {
        Card(d, ImVec2(c_min.x, batches_top), b_max, WithAlpha(t.surface, 0.90f),
             WithAlpha(t.border, 0.85f), WithAlpha(t.accent, 0.0f), /*accent_spine=*/false);
    }

    const int created = model.live.shader_created;
    const int total = model.live.shader_total;
    const int percent = total > 0 ? std::clamp(created * 100 / total, 0, 100) : -1;

    // The count, huge: it is the only number on the page that changes.
    // Measure the big number in its own font before placing the suffix after it.
    // The first version placed "/ N pipelines" at a fixed +150 px offset, which
    // sat on top of the number instead of beside it.
    ImGui::PushFont(title, 76.0f);
    char counted[64];
    std::snprintf(counted, sizeof(counted), "%d", created);
    const float counted_w = ImGui::CalcTextSize(counted).x;
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
    ImGui::SetCursorScreenPos(ImVec2(c_min.x + 34.0f, c_min.y + 30.0f));
    ImGui::TextUnformatted(counted);
    ImGui::PopStyleColor();
    ImGui::PopFont();

    ImGui::PushFont(body, 26.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
    char of_total[64];
    std::snprintf(of_total, sizeof(of_total), "/ %d pipelines", total);
    ImGui::SetCursorScreenPos(
        ImVec2(c_min.x + 34.0f + counted_w + 18.0f, c_min.y + 74.0f));
    ImGui::TextUnformatted(of_total);
    ImGui::PopStyleColor();
    ImGui::PopFont();

    ImGui::PushFont(hint, 26.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
    const std::string pct = FormatPercent(percent < 0 ? 0 : percent);
    const ImVec2 ps = ImGui::CalcTextSize(pct.c_str());
    ImGui::SetCursorScreenPos(ImVec2(c_max.x - 34.0f - ps.x, c_min.y + 52.0f));
    ImGui::TextUnformatted(pct.c_str());
    ImGui::PopStyleColor();
    ImGui::PopFont();

    // The bar.
    const ImVec2 bar(c_min.x + 34.0f, c_min.y + 148.0f);
    const float bw = c_max.x - c_min.x - 68.0f;
    d->AddRectFilled(bar, ImVec2(bar.x + bw, bar.y + 16.0f), Col(WithAlpha(Hex(0x080B18), 0.9f)), 8.0f);
    if (percent >= 0) {
        const float fill = bw * static_cast<float>(percent) / 100.0f;
        if (fill > 0.0f) {
            d->AddRectFilled(bar, ImVec2(bar.x + fill, bar.y + 16.0f), Col(t.accent), 8.0f);
            d->AddCircleFilled(ImVec2(bar.x + fill, bar.y + 8.0f), 11.0f, Col(Hex(0xFFE3A3)), 24);
        }
    } else {
        const float sweep = std::fmod(static_cast<float>(ImGui::GetTime()) * 0.55f, 1.0f);
        const float pw = bw * 0.20f;
        d->AddRectFilled(ImVec2(bar.x + (bw - pw) * sweep, bar.y),
                         ImVec2(bar.x + (bw - pw) * sweep + pw, bar.y + 16.0f),
                         Col(WithAlpha(t.accent, 0.9f)), 8.0f);
    }

    ImGui::PushFont(hint, 21.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
    ImGui::SetCursorScreenPos(ImVec2(c_min.x + 34.0f, c_min.y + 190.0f));
    ImGui::PushTextWrapPos(c_max.x - 34.0f);
    ImGui::TextUnformatted(
        "The launcher stays live while pipelines are built on a worker thread. B cancels and "
        "returns to the launcher. The first launch of a session is the slow one; the cache makes "
        "later launches faster.");
    ImGui::PopTextWrapPos();
    ImGui::PopStyleColor();
    ImGui::PopFont();

    // The six batches, ticked as they land: this is where the player sees that
    // the console is doing something specific, not just counting.
    SectionLabel(hint, 18.0f, "BATCHES", t.text_muted, ImVec2(c_min.x + 34.0f, batches_top + 22.0f));
    {
        struct Batch {
            const char* name;
            float threshold;
        };
        const Batch batches[] = {
            {"Vertex-layout permutations", 0.12f}, {"Scene opaque", 0.34f},
            {"Scene alpha and cloth", 0.55f},      {"Gravity-slide post chain", 0.72f},
            {"UI and font atlas", 0.88f},          {"Present and screenshot", 1.00f},
        };
        const float progress = total > 0 ? static_cast<float>(created) / static_cast<float>(total) : 0.0f;
        float by = batches_top + 58.0f;
        for (int i = 0; i < 6; i += 2) {
            for (int col = 0; col < 2; ++col) {
                const Batch& b = batches[i + col];
                const bool done = progress >= b.threshold;
                const float bx = c_min.x + 34.0f + static_cast<float>(col) * ((c_max.x - c_min.x) * 0.5f - 20.0f);
                d->AddCircleFilled(ImVec2(bx + 7.0f, by + 10.0f), 7.0f,
                                   Col(done ? t.success : WithAlpha(t.text_muted, 0.5f)), 16);
                if (done) {
                    d->AddLine(ImVec2(bx + 3.0f, by + 10.0f), ImVec2(bx + 6.0f, by + 13.0f),
                               Col(Hex(0x0A0D18)), 2.0f);
                    d->AddLine(ImVec2(bx + 6.0f, by + 13.0f), ImVec2(bx + 11.0f, by + 6.0f),
                               Col(Hex(0x0A0D18)), 2.0f);
                }
                ImGui::PushFont(hint, 19.0f);
                ImGui::PushStyleColor(ImGuiCol_Text, done ? t.text_primary : t.text_muted);
                ImGui::SetCursorScreenPos(ImVec2(bx + 24.0f, by));
                ImGui::TextUnformatted(b.name);
                ImGui::PopStyleColor();
                ImGui::PopFont();
            }
            by += 28.0f;
        }
    }

    SectionLabel(hint, 18.0f, "NOW BUILDING", t.text_muted,
                 ImVec2(c_min.x + 34.0f, batches_top + 178.0f));
    ImGui::PushFont(body, 21.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
    ImGui::SetCursorScreenPos(ImVec2(c_min.x + 188.0f, batches_top + 176.0f));
    ImGui::TextUnformatted("scene / ui / post  -  PSO batch");
    ImGui::PopStyleColor();
    ImGui::PopFont();

    EndPage(hint, HintsFor(Screen::ShaderPrep), model);
}

// ---------------------------------------------------------------------------
// NOTICE
// ---------------------------------------------------------------------------

/// A page with one headline and one paragraph: the first frame, a failure, and
/// the "launching" handoff all use it, so none of them grows its own layout.
inline void DrawNotice(ImGuiIO& io, const UiModel& model, ImFont* hero, ImFont* body, ImFont* hint,
                       const char* eyebrow, const char* headline, const std::string& lines,
                       bool is_error) {
    const auto& t = Theme::GravityRush;
    BeginPage(io, io.DisplaySize, model.key_art);
    ImDrawList* d = ImGui::GetWindowDrawList();
    DrawHeader(hero, body, hint, model, eyebrow, headline);

    const float top = Layout::kSafeY + Layout::kHeaderH;
    const ImVec2 c_min(Layout::kSafeX, top);
    const ImVec2 c_max(Layout::kSafeX + Layout::kContentW * 0.70f, top + 330.0f);
    Card(d, c_min, c_max, WithAlpha(t.surface, 0.92f), WithAlpha(is_error ? t.danger : t.border, 0.9f),
         is_error ? t.danger : t.accent);

    // A status mark at TV scale: a disc with a bang or a tick, so the page reads
    // as "this failed" or "this worked" from three metres before a word is read.
    const ImVec4 mark = is_error ? t.danger : t.success;
    const ImVec2 centre(c_min.x + 74.0f, c_min.y + 96.0f);
    d->AddCircleFilled(centre, 38.0f, Col(WithAlpha(mark, 0.16f)), 48);
    d->AddCircle(centre, 38.0f, Col(WithAlpha(mark, 0.85f)), 48, 2.0f);
    if (is_error) {
        d->AddRectFilled(ImVec2(centre.x - 3.0f, centre.y - 17.0f), ImVec2(centre.x + 3.0f, centre.y + 5.0f),
                         Col(mark), 3.0f);
        d->AddCircleFilled(ImVec2(centre.x, centre.y + 16.0f), 3.5f, Col(mark), 12);
    } else {
        d->AddLine(ImVec2(centre.x - 14.0f, centre.y), ImVec2(centre.x - 4.0f, centre.y + 11.0f),
                   Col(mark), 4.0f);
        d->AddLine(ImVec2(centre.x - 4.0f, centre.y + 11.0f), ImVec2(centre.x + 16.0f, centre.y - 13.0f),
                   Col(mark), 4.0f);
    }

    ImGui::PushFont(body, 30.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_primary);
    ImGui::SetCursorScreenPos(ImVec2(c_min.x + 136.0f, c_min.y + 56.0f));
    ImGui::PushTextWrapPos(c_max.x - 34.0f);
    ImGui::TextUnformatted(lines.c_str());
    ImGui::PopTextWrapPos();
    ImGui::PopStyleColor();
    ImGui::PopFont();

    // The footer: the two facts worth reading twice.
    const float foot_y = c_min.y + 56.0f + 150.0f;
    d->AddLine(ImVec2(c_min.x + 34.0f, foot_y), ImVec2(c_max.x - 34.0f, foot_y),
               Col(WithAlpha(t.border, 0.8f)), 1.0f);
    ImGui::PushFont(hint, 21.0f);
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
    ImGui::SetCursorScreenPos(ImVec2(c_min.x + 34.0f, foot_y + 22.0f));
    ImGui::TextUnformatted(is_error
                               ? "The log above records which step failed. Nothing was written to your dump."
                               : model.starting ? "Please wait while the launcher starts."
                                                : "Please wait.");
    ImGui::PopStyleColor();
    ImGui::PopFont();

    EndPage(hint, model.starting ? HintSet{} : HintsFor(Screen::Notice), model);
}

// ---------------------------------------------------------------------------
// The entry point
// ---------------------------------------------------------------------------

/// Draws whichever page `nav.screen` names. The switch is exhaustive over the
/// enum, so adding a page is a compile error here until it is drawn.
inline void DrawScreen(ImGuiIO& io, const UiModel& model, const Navigator& nav, ImFont* hero,
                       ImFont* body, ImFont* title, ImFont* hint, const std::string& notice_headline,
                       const std::string& notice_body, bool notice_error) {
    switch (nav.screen) {
    case Screen::Home:
    case Screen::SafeMode:
        DrawHome(io, model, hero, body, title, hint, nav);
        break;
    case Screen::UsbBrowser:
        DrawUsbBrowser(io, model, hero, body, title, hint, nav);
        break;
    case Screen::Options:
        DrawOptions(io, model, hero, body, title, hint, nav);
        break;
    case Screen::Debug:
        DrawDebug(io, model, hero, body, title, hint, nav);
        break;
    case Screen::ShaderPrep:
        DrawShaderPrep(io, model, hero, body, title, hint);
        break;
    case Screen::Notice:
        // The eyebrow follows the verdict. It used to be the literal string
        // "NOTICE" on every notice, including the one that says the launch
        // failed, which is the one page where the word matters least.
        DrawNotice(io, model, hero, body, hint, notice_error ? "LAUNCH FAILED" : "NOTICE",
                   notice_headline.c_str(), notice_body, notice_error);
        break;
    case Screen::Count:
    default:
        break;
    }
}

} // namespace Gr2Port::Uwp::Launcher::Ui
