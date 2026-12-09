// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The launcher's decisions, driven directly. Nothing here links ImGui, WinRT or
// the file system: `launcher_ui_state.h` is a header of pure functions precisely
// so this test can exist, and the launcher is only allowed to draw what these
// return.
//
// The cases are grouped the way the screens are, and each one is a bug that was
// either shipped in `uwp_launcher.cpp` before the model/draw split or would have
// been invisible until someone stood three metres from a TV.

#include <cstdio>
#include <string>
#include <vector>

#include "graphics/gr2port_d3d12/uwp/launcher_model.h"
#include "graphics/gr2port_d3d12/uwp/launcher_ui_state.h"

namespace {

#define EXPECT(cond, msg)                                                                          \
    do {                                                                                           \
        if (!(cond)) {                                                                             \
            std::fprintf(stderr, "FAIL [%s:%d]: %s\n", __FILE__, __LINE__, msg);                   \
            return 1;                                                                              \
        }                                                                                          \
    } while (0)

#define EXPECT_EQ(a, b, msg)                                                                       \
    do {                                                                                           \
        const auto va = (a);                                                                       \
        const auto vb = (b);                                                                       \
        if (!(va == vb)) {                                                                         \
            std::fprintf(stderr, "FAIL [%s:%d]: %s\n", __FILE__, __LINE__, msg);                   \
            return 1;                                                                              \
        }                                                                                          \
    } while (0)

} // namespace

int main() {
    using namespace Gr2Port::Uwp::Launcher;

    // --- focus wraps, and never leaves the list ---------------------------
    //
    // The original bug: pressing Up on the first row of the Options list wrapped
    // to the last row of the *previous* tab's row count, because the count was
    // read from a stale index. A wrap that is a function of `count` cannot do it.
    EXPECT_EQ(WrapFocus(0, -1, 4), 3, "Up from the first row wraps to the last");
    EXPECT_EQ(WrapFocus(3, 1, 4), 0, "Down from the last row wraps to the first");
    EXPECT_EQ(WrapFocus(0, -1, 0), 0, "a list with no rows cannot wrap to -1");
    EXPECT_EQ(WrapFocus(2, 5, 4), 3, "a multi-step move is clamped inside the list");
    EXPECT_EQ(ClampFocus(9, 4), 3, "ClampFocus pulls an out-of-range index in");
    EXPECT_EQ(ClampFocus(-2, 4), 0, "ClampFocus cannot produce a negative index");

    // --- the B button: parent folders and roots ---------------------------
    EXPECT_EQ(ParentFolder("E:\\GR2\\CUSA03694"), std::string{"E:\\GR2"},
              "a nested folder's parent is its containing folder");
    EXPECT_EQ(ParentFolder("E:\\GR2"), std::string{"E:\\"}, "a top-level folder's parent is its root");
    EXPECT_EQ(ParentFolder("E:\\"), std::string{}, "a drive root has no parent");
    EXPECT_EQ(ParentFolder("E:"), std::string{}, "a bare letter has no parent");
    EXPECT_EQ(ParentFolder("E:/GR2/CUSA03694"), std::string{"E:/GR2"}, "forward slashes are understood");
    EXPECT_EQ(ParentFolder("E:\\GR2\\"), std::string{"E:\\"}, "a trailing separator is ignored");

    // --- breadcrumbs ------------------------------------------------------
    {
        const auto crumbs = Breadcrumbs("E:\\Games\\GR2");
        EXPECT_EQ(crumbs.size(), std::size_t{3}, "a nested path has three crumbs");
        EXPECT_EQ(crumbs[0], std::string{"E:\\"}, "the first crumb is the drive root");
        EXPECT_EQ(crumbs[1], std::string{"Games"}, "the second crumb is the first folder");
        EXPECT_EQ(crumbs[2], std::string{"GR2"}, "the third crumb is the leaf");
        EXPECT(Breadcrumbs("").empty(), "an empty path has no crumbs");
        EXPECT_EQ(Breadcrumbs("E:\\").size(), std::size_t{1}, "a drive root is one crumb");
    }

    // --- what a selection persists ---------------------------------------
    //
    // A folder must not keep a trailing separator and a root must keep exactly
    // one, because the launcher compares the restored path against the scanned
    // one and two spellings of the same folder read as two folders.
    EXPECT_EQ(NormalizeFolderPath("E:\\GR2\\CUSA03694\\"), std::string{"E:\\GR2\\CUSA03694"},
              "a folder loses its trailing separator");
    EXPECT_EQ(NormalizeFolderPath("E:"), std::string{"E:\\"}, "a bare letter becomes a root");
    EXPECT_EQ(NormalizeFolderPath("E:/"), std::string{"E:\\"}, "a forward-slash root is normalised");
    EXPECT_EQ(NormalizeFolderPath("E:\\GR2/CUSA03694"), std::string{"E:\\GR2\\CUSA03694"},
              "mixed separators are normalised");

    // --- probe -> badge ---------------------------------------------------
    //
    // This is the "live validation" the browser promises: the badge beside a
    // folder says whether it is the game, an update-only folder, or nothing.
    {
        FolderProbe game;
        game.has_eboot = true;
        game.has_param_sfo = true;
        EXPECT(ClassifyProbe(game, true) == Badge::Ready, "eboot + param.sfo is a playable dump");

        FolderProbe update = game;
        update.has_update = true;
        EXPECT(ClassifyProbe(update, true) == Badge::Ready,
               "an update beside the game does not downgrade a ready dump");

        FolderProbe patch_only;
        patch_only.is_patch_folder = true;
        patch_only.has_param_sfo = true;
        EXPECT(ClassifyProbe(patch_only, true) == Badge::UpdateOnly,
               "a folder with only an update is an update, not a game");

        FolderProbe half;
        half.has_eboot = true;
        EXPECT(ClassifyProbe(half, true) == Badge::Incomplete,
               "eboot without sce_sys/param.sfo is an incomplete dump");

        FolderProbe empty;
        EXPECT(ClassifyProbe(empty, true) == Badge::None, "an empty folder gets no badge");
        EXPECT(ClassifyProbe(game, false) == Badge::Unreadable,
               "an unreadable folder outranks whatever it claims to hold");
    }

    // --- the browser's cursor and window ---------------------------------
    {
        BrowserState state;
        for (int i = 0; i < 10; ++i) {
            BrowserEntry e;
            e.name = "row" + std::to_string(i);
            e.path = "E:\\GR2\\row" + std::to_string(i);
            e.is_directory = true;
            state.entries.push_back(std::move(e));
        }
        const int visible = VisibleRows(500.0f, 72.0f);
        EXPECT_EQ(visible, 6, "500 px of 72 px rows fits six rows");

        // Walking down past the window scrolls by one row, never by a page.
        for (int i = 0; i < 8; ++i) {
            EXPECT(MoveBrowserFocus(state, 1, visible) || i == 0, "the focus moves on each step");
        }
        EXPECT_EQ(state.focus, 8, "eight steps from the top lands on row 8");
        EXPECT_EQ(state.scroll, 3, "a window of six scrolled to show row 8 is at row 3");
        const RowRange range = VisibleRange(state, visible);
        EXPECT_EQ(range.begin, 3, "the drawn window starts at the scroll");
        EXPECT_EQ(range.end, 9, "the drawn window is six rows");
        EXPECT(range.Count() == 6, "the window is full");

        // Focus cannot escape the list, however far the stick is pushed.
        for (int i = 0; i < 50; ++i) {
            (void)MoveBrowserFocus(state, 1, visible);
        }
        EXPECT_EQ(state.focus, 9, "the focus stops at the last row");
        EXPECT_EQ(state.scroll, 4, "the last page is full, not short");
        for (int i = 0; i < 50; ++i) {
            (void)MoveBrowserFocus(state, -1, visible);
        }
        EXPECT_EQ(state.focus, 0, "the focus stops at the first row");
        EXPECT_EQ(state.scroll, 0, "the first page starts at the top");
    }

    // A folder with no sub-folders is a normal state, not a hang: the cursor is
    // zeroed rather than left pointing at a row that no longer exists.
    {
        BrowserState empty;
        EXPECT(!MoveBrowserFocus(empty, 1, 6), "moving in an empty folder reports no move");
        EXPECT_EQ(empty.focus, 0, "an empty folder keeps the cursor at zero");
        EXPECT_EQ(VisibleRange(empty, 6).Count(), 0, "an empty folder draws no rows");
    }

    // --- stepping a settings row -----------------------------------------
    //
    // Three things must hold for every row: a choice wraps, a slider stops at its
    // ends, and a disabled row does not move at all.
    {
        OptionRow choice{};
        choice.kind = RowKind::Choice;
        choice.choice_count = 3;
        EXPECT_EQ(StepRow(choice, 0, -1), 2, "a choice wraps backwards");
        EXPECT_EQ(StepRow(choice, 2, 1), 0, "a choice wraps forwards");
        EXPECT_EQ(StepRow(choice, 1, 1), 2, "a choice steps by one");

        OptionRow slider{};
        slider.kind = RowKind::Slider;
        slider.min = 0;
        slider.max = 100;
        slider.step = 5;
        EXPECT_EQ(StepRow(slider, 100, 1), 100, "a slider stops at its maximum");
        EXPECT_EQ(StepRow(slider, 0, -1), 0, "a slider stops at its minimum");
        EXPECT_EQ(StepRow(slider, 40, 1), 45, "a slider steps by its own step");

        OptionRow toggle{};
        toggle.kind = RowKind::Toggle;
        EXPECT_EQ(StepRow(toggle, 0, 1), 1, "a toggle flips on");
        EXPECT_EQ(StepRow(toggle, 1, 1), 0, "a toggle flips off");

        OptionRow disabled{};
        disabled.kind = RowKind::Choice;
        disabled.choice_count = 3;
        disabled.disabled = true;
        EXPECT_EQ(StepRow(disabled, 1, 1), 1, "a disabled row does not move");

        OptionRow action{};
        action.kind = RowKind::Action;
        EXPECT_EQ(StepRow(action, 0, 1), 0, "an action row has no value to step");
    }

    // --- tabs -------------------------------------------------------------
    EXPECT(StepTab(OptionsTab::Display, -1) == OptionsTab::System, "RB wraps off the last tab");
    EXPECT(StepTab(OptionsTab::System, 1) == OptionsTab::Display, "LB wraps onto the first tab");
    for (std::size_t i = 0; i < TabCount; ++i) {
        EXPECT(TabName(static_cast<OptionsTab>(i))[0] != '\0', "every tab has a name");
    }

    // --- the model builds every tab, and every row can be stepped ---------
    //
    // The launcher indexes `model.options[tab]` directly, so a tab with no page
    // is an out-of-bounds read on the console. Building the model here is the
    // cheapest place to prove all six exist and none is empty.
    {
        UiModel model;
        BuildOptionsPages(model);
        EXPECT_EQ(model.options.size(), TabCount, "the model has one page per tab");
        for (std::size_t i = 0; i < model.options.size(); ++i) {
            const OptionPage& page = model.options[i];
            EXPECT(!page.rows.empty(), "no tab is empty");
            for (const OptionRow& row : page.rows) {
                EXPECT(row.label != nullptr && row.label[0] != '\0', "every row has a label");
                // A Choice row without names draws a blank value column, which
                // is exactly the bug this case was written to catch: the Storage
                // tab's verbosity row shipped with `choices = nullptr`.
                if (row.kind == RowKind::Choice) {
                    EXPECT(row.choices != nullptr, "a choice row has choice names");
                    EXPECT(row.choice_count >= 2, "a choice row has at least two choices");
                    for (int c = 0; c < row.choice_count; ++c) {
                        EXPECT(row.choices[c] != nullptr && row.choices[c][0] != '\0',
                               "every choice has a name");
                    }
                    EXPECT(row.value >= 0 && row.value < row.choice_count,
                           "a choice row's value is one of its choices");
                }
                // Stepping any row from either end must stay in range.
                const int next = StepRow(row, row.value, 1);
                const int prev = StepRow(row, row.value, -1);
                if (row.kind == RowKind::Slider) {
                    EXPECT(next >= row.min && next <= row.max, "a slider step stays in range");
                    EXPECT(prev >= row.min && prev <= row.max, "a backwards slider step stays in range");
                } else if (row.kind == RowKind::Choice) {
                    EXPECT(next >= 0 && next < row.choice_count, "a choice step stays in range");
                    EXPECT(prev >= 0 && prev < row.choice_count, "a backwards choice step stays in range");
                }
            }
            EXPECT(page.focus >= 0 && page.focus < static_cast<int>(page.rows.size()),
                   "every page starts with a valid focus");
        }
    }

    // --- the two facts the Display tab must not get wrong ----------------
    {
        UiModel model;
        BuildOptionsPages(model);
        bool saw_hdr = false;
        bool saw_pacing = false;
        bool saw_motion_blur = false;
        // The row *identifiers* are stable strings, so the test looks rows up by
        // id rather than by their display label: a label is copy and may change.
        const auto& display = model.options[static_cast<std::size_t>(OptionsTab::Display)];
        for (const OptionRow& row : display.rows) {
            const std::string id = row.id != nullptr ? row.id : "";
            if (id == kIdHdr) {
                saw_hdr = true;
            }
            if (id == kIdVsync) {
                saw_pacing = true;
            }
            if (id == kIdMotionBlur) {
                saw_motion_blur = true;
            }
        }
        // The HDR row is gated: a panel without HDR must not offer it, and the
        // row must say why rather than just refuse to move.
        model.hdr_supported = false;
        BuildOptionsPages(model);
        for (const OptionRow& row : model.options[static_cast<std::size_t>(OptionsTab::Display)].rows) {
            if (row.id != nullptr && std::string{row.id} == kIdHdr) {
                EXPECT(row.disabled, "a panel without HDR disables the HDR row");
                EXPECT(row.detail != nullptr && row.detail[0] != '\0',
                       "a disabled HDR row says why it is disabled");
            }
        }
        model.hdr_supported = true;
        BuildOptionsPages(model);
        for (const OptionRow& row : model.options[static_cast<std::size_t>(OptionsTab::Display)].rows) {
            if (row.id != nullptr && std::string{row.id} == kIdHdr) {
                EXPECT(!row.disabled, "a panel with HDR offers the HDR row");
            }
        }
        EXPECT(saw_hdr, "the Display tab offers HDR");
        EXPECT(saw_pacing, "the Display tab offers frame pacing");
        EXPECT(saw_motion_blur, "the Display tab offers Gravity-Slide motion blur");
    }

    // --- frame pacing maps onto the swap chain ---------------------------
    //
    // VRR and uncapped both present without a hard vsync, which is what lets
    // FreeSync run; only V-Sync asks D3D12 for Present(1).
    EXPECT(WantsVSync(FramePacing::VSync), "V-Sync presents with sync interval 1");
    EXPECT(!WantsVSync(FramePacing::Vrr), "VRR must not be capped by a sync interval");
    EXPECT(!WantsVSync(FramePacing::Uncapped), "uncapped must not be capped by a sync interval");
    EXPECT(WantsTearing(FramePacing::Uncapped), "uncapped asks for tearing when the panel allows it");
    EXPECT(!WantsTearing(FramePacing::VSync), "V-Sync never asks for tearing");
    EXPECT(FramePacingName(FramePacing::Vrr)[0] != '\0', "every pacing has a name");

    // --- render targets ---------------------------------------------------
    //
    // The panel can be 1080p, 1440p, 4K or whatever it says it is; the render
    // size must never exceed the panel, or the swap chain is created larger than
    // the display and D3D12 refuses it on the console.
    // Four targets: the three fixed sizes and the panel's native mode, which is
    // the right default on a VRR panel whose mode is not one of the fixed ones.
    EXPECT_EQ(kRenderTargets.size(), std::size_t{4}, "three fixed sizes and the panel's own");
    for (const RenderTarget& target : kRenderTargets) {
        std::uint32_t w = 0, h = 0;
        ResolveRenderTarget(target, 3840, 2160, w, h);
        EXPECT(w <= 3840 && h <= 2160, "a render target never exceeds the panel");
        EXPECT(w > 0 && h > 0, "a render target is never empty");
        // A 1080p panel must not be handed a 4K back buffer.
        ResolveRenderTarget(target, 1920, 1080, w, h);
        EXPECT(w == 1920 && h == 1080, "a 1080p panel renders at 1080p whatever the setting");
    }

    // --- the debug chord --------------------------------------------------
    {
        Buttons held;
        held.lb = true;
        held.rb = true;
        held.view = true;
        EXPECT(IsDebugChord(held), "LB + RB + VIEW is the debug chord");
        held.view = false;
        EXPECT(!IsDebugChord(held), "the chord needs VIEW as well");
        held.view = true;
        held.a = true;
        EXPECT(IsDebugChord(held), "A held alongside does not break the chord");
        held.lb = false;
        EXPECT(!IsDebugChord(held), "the chord needs LB");

        // Fires once per press: holding it must not push Debug over and over.
        EXPECT(ChordPressed(false, true), "a rising edge is a press");
        EXPECT(!ChordPressed(true, true), "a held chord is not a second press");
        EXPECT(!ChordPressed(false, false), "nothing held is not a press");
    }

    // --- navigation ------------------------------------------------------
    {
        Navigator nav;
        for (const auto page : {Screen::Home, Screen::SafeMode}) {
            Navigator launch_nav;
            launch_nav.screen = page;
            EXPECT(HomeLaunchIntent(launch_nav, true, true) == TickResult::LaunchRequested,
                   "A on the validated launch row hands off instead of stopping");
            EXPECT(HomeLaunchIntent(launch_nav, false, true) == TickResult::Continue,
                   "no validated dump cannot launch");
            EXPECT(HomeLaunchIntent(launch_nav, true, false) == TickResult::Continue,
                   "no A edge cannot launch");
            launch_nav.home_focus = 1;
            EXPECT(HomeLaunchIntent(launch_nav, true, true) == TickResult::Continue,
                   "A on another row is not a launch");
        }
        Push(nav, Screen::Options);
        EXPECT(nav.screen == Screen::Options, "pushing moves to the screen");
        EXPECT(nav.back_to == Screen::Home, "pushing remembers where to come back to");
        Push(nav, Screen::UsbBrowser);
        Pop(nav);
        EXPECT(nav.screen == Screen::Options, "popping returns to the previous screen");
        Pop(nav);
        EXPECT(nav.screen == Screen::Home, "popping from the first page returns Home");

        // Pushing the same screen twice must not lose the way back: the chord is
        // edge-triggered but a slow frame can still deliver it twice.
        Navigator again;
        Push(again, Screen::Options);
        Push(again, Screen::Options);
        Pop(again);
        EXPECT(again.screen == Screen::Home, "a repeated push does not nest");
    }

    // --- debug numbers ----------------------------------------------------
    EXPECT_EQ(BudgetFill(0, 100), 0.0f, "an empty budget is 0%");
    EXPECT_EQ(BudgetFill(100, 100), 1.0f, "a full budget is 100%");
    EXPECT_EQ(BudgetFill(200, 100), 1.0f, "an over-full budget clamps to 100%");
    EXPECT_EQ(BudgetFill(5, 0), 0.0f, "a zero budget does not divide by zero");
    // Both formatters take *bytes*, as the kernel and the volume API report
    // them; the MiB and GB are what they print.
    constexpr std::uint64_t kMib = 1024ull * 1024ull;
    // (kGib is used by FormatBytes' own tests below; kept for symmetry with kMib.)
    constexpr std::uint64_t kGib = 1024ull * kMib;
    (void)kGib;
    EXPECT_EQ(FormatBudget(3211 * kMib, 5120 * kMib), std::string{"3211 / 5120 MiB"},
              "the RAM bar reads used / budget MiB");
    EXPECT_EQ(FormatBytes(1536 * kMib), std::string{"1.5 GB"}, "free space reads in GB");
    EXPECT_EQ(FormatBytes(0), std::string{"unknown"},
              "a volume that did not answer says unknown, not 0");
    EXPECT_EQ(FormatPercent(69), std::string{"69%"}, "a percentage has a percent sign");
    EXPECT_EQ(FormatFrameRate(60.0f, 16.7f), std::string{"60 FPS  /  16.7 ms"},
              "the frame rate reads FPS and milliseconds");
    EXPECT_EQ(ShortenPath("E:\\GR2\\CUSA03694", 52), std::string{"E:\\GR2\\CUSA03694"},
              "a path that fits is not shortened");
    EXPECT(ShortenPath("E:\\a\\b\\c\\d\\e\\f\\g\\h\\i\\j\\k", 14).size() <= 14,
           "a long path is shortened to fit");

    // --- log tail ---------------------------------------------------------
    //
    // The viewer reads the last lines of `gr2toxbox_boot.log`, with a hard cap:
    // the ring on disk is 64 KiB and the viewer must not build a string per line
    // for a file it only shows 50 lines of.
    {
        std::string log;
        for (int i = 0; i < 100; ++i) {
            log += "line " + std::to_string(i) + "\n";
        }
        const auto tail = TailLines(log, 50);
        EXPECT_EQ(tail.size(), std::size_t{50}, "the tail is capped at 50 lines");
        EXPECT_EQ(tail.back(), std::string{"line 99"}, "the tail ends at the last line");
        EXPECT_EQ(tail.front(), std::string{"line 50"}, "the tail starts 49 lines earlier");
        EXPECT(TailLines("", 50).empty(), "an empty log has an empty tail");
        // A byte window that began mid-line drops its fragment; a whole log does
        // not, because that fragment may be the first real line of the log.
        EXPECT_EQ(TailLines(log, 50, true).front(), std::string{"line 51"},
                  "a partial first line is dropped when the caller says so");
        EXPECT_EQ(TailLines("fragment\nline a\nline b", 50, true).size(), std::size_t{2},
                  "a window's leading fragment is dropped");
        EXPECT_EQ(TailLines("line a\nline b", 50).size(), std::size_t{2},
                  "a whole log keeps its first line");
        EXPECT_EQ(ClampLogScroll(0, 10, 20), 0, "a log shorter than the view does not scroll");
        EXPECT_EQ(ClampLogScroll(-5, 100, 20), 0, "a negative scroll is clamped to zero");
        EXPECT_EQ(ClampLogScroll(500, 100, 20), 80, "a scroll past the top is clamped");
    }

    // --- the hint bar always says something ------------------------------
    //
    // A page with no hints is a page the player has to guess at. Every screen in
    // the enum is checked, so adding a seventh page without hints fails here.
    for (std::size_t i = 0; i < static_cast<std::size_t>(Screen::Count); ++i) {
        const HintSet hints = HintsFor(static_cast<Screen>(i));
        EXPECT(hints.count > 0, "every screen has at least one hint");
        EXPECT(hints.hints != nullptr, "every screen's hints are a real table");
        for (int h = 0; h < hints.count; ++h) {
            EXPECT(hints.hints[h].glyph[0] != '\0', "every hint has a glyph");
            EXPECT(hints.hints[h].label[0] != '\0', "every hint has a label");
        }
    }

    // The Home bar must fit inside the 5% safe area at 22 px. The measured widths
    // are the label text plus a 34 px badge and a 40 px gap per group; the first
    // draft added a sixth hint and ran the bar 120 px past the right safe edge.
    {
        const HintSet hints = HintsFor(Screen::Home);
        EXPECT(hints.count <= 5, "the Home bar carries five hints, not six");
    }

    // --- every hint glyph resolves to the icon it should ------------------
    //
    // `GlyphFor` is the one place the hint string and the picture are joined, and
    // it has an obvious trap: "LB" and "B" differ only in length, so a test that
    // matched on the first character would answer B for LB and put a green B on
    // the Prev-tab hint. That is why the comparison is the whole string.
    {
        EXPECT(GlyphFor("A") == PadGlyph::A, "A -> A");
        EXPECT(GlyphFor("B") == PadGlyph::B, "B -> B");
        EXPECT(GlyphFor("X") == PadGlyph::X, "X -> X");
        EXPECT(GlyphFor("Y") == PadGlyph::Y, "Y -> Y");
        EXPECT(GlyphFor("LB") == PadGlyph::LeftBumper, "LB -> LeftBumper, not B");
        EXPECT(GlyphFor("RB") == PadGlyph::RightBumper, "RB -> RightBumper, not B");
        EXPECT(GlyphFor("VIEW") == PadGlyph::View, "VIEW -> View");
        EXPECT(GlyphFor("MENU") == PadGlyph::Menu, "MENU -> Menu");
        EXPECT(GlyphFor("DPAD") == PadGlyph::Dpad, "DPAD -> Dpad");
        EXPECT(GlyphFor("") == PadGlyph::None, "empty glyph -> None");
        EXPECT(GlyphFor(nullptr) == PadGlyph::None, "null glyph -> None");
        EXPECT(GlyphFor("START") == PadGlyph::None, "an unknown glyph degrades, never guesses");
    }

    // Every glyph in every hint table must be either a real button with an icon or
    // a deliberate non-button; anything else means a page asks for a picture that
    // does not ship, and the bar silently falls back to a drawn pill.
    {
        for (int i = 0; i <= static_cast<int>(Screen::Notice); ++i) {
            const HintSet hints = HintsFor(static_cast<Screen>(i));
            for (int h = 0; h < hints.count; ++h) {
                const PadGlyph pad = GlyphFor(hints.hints[h].glyph);
                EXPECT(pad != PadGlyph::None,
                       "every shipped hint glyph names a controller button");
                const int index = static_cast<int>(pad) - 1;
                EXPECT(index >= 0 && index < kGlyphIconCount,
                       "and that button has an icon file in kGlyphIconFiles");
            }
        }
        EXPECT_EQ(static_cast<int>(std::size(kGlyphIconFiles)), kGlyphIconCount,
                  "the file table and the count agree");
        EXPECT_EQ(kGlyphIconCount, 9, "nine sprites ship: A B X Y LB RB DPAD VIEW MENU");
    }

    std::printf("uwp_ui_state_test: all cases passed\n");
    return 0;
}
