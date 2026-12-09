// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The launcher's decision-making, with no ImGui, no WinRT and no file I/O.
//
// Why this file exists at all. Everything in `uwp_launcher.cpp` that can only be
// checked by compiling a WinRT file for a console is expensive to change: the
// file needs the real Windows SDK, the run needs a Series X|S, and a regression
// costs a 25-minute CI run before it costs anything else. So the parts that are
// actually *decisions* -- which row a D-Pad press lands on, what the USB browser
// does with a folder it is asked to enter, which of two badges a folder earns,
// what a settings row steps to next -- live here, are pure functions over plain
// structs, and are driven by `src/tests/uwp_ui_state_test.cpp` on the build host.
//
// The launcher is then only allowed to *draw* what these return and *forward*
// pad events into them. That is the same split `scene_attach.h` uses for the
// shader-prep handoff, and for the same reason: the bug that hung the console
// for five minutes was one line of arithmetic inside a WinRT file.
//
// Two rules are baked in here and must not be re-derived at a call site:
//
//   * focus wraps in both directions and never leaves [0, count);
//   * a folder is "valid" only when it holds the dump's own marker files, and a
//     drive is only offered when it can be read.

#pragma once

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

namespace Gr2Port::Uwp::Launcher {

// ---------------------------------------------------------------------------
// The screens
// ---------------------------------------------------------------------------

/// Every full-screen page the launcher can show. One enum so a transition can
/// be asserted in a test rather than inferred from whichever bool is set.
enum class Screen : std::uint8_t {
    Home,
    UsbBrowser,
    Options,
    Debug,
    ShaderPrep,
    Notice,
    SafeMode,
    Count,
};

/// The Options menu's tabs. LB/RB move between them; the D-Pad moves inside.
enum class OptionsTab : std::uint8_t {
    Display,
    Audio,
    Controller,
    Game,
    Storage,
    System,
    Count,
};

inline constexpr std::size_t TabCount = static_cast<std::size_t>(OptionsTab::Count);

/// The Debug menu's two panes: the live hardware panel, and the log viewer.
enum class DebugPane : std::uint8_t { Overview, Logs, Count };

/// One entry of the bottom hint bar.
struct Hint {
    const char* glyph;
    const char* label;
};

// ---------------------------------------------------------------------------
// Focus arithmetic
// ---------------------------------------------------------------------------

/// Wraps `index` into [0, count) after `delta` steps. A zero or negative count
/// yields 0 rather than a modulo by zero: a menu with no rows is a real state
/// (an empty options tab while its settings load), and it must not crash.
[[nodiscard]] inline int WrapFocus(int index, int delta, int count) noexcept {
    if (count <= 0) {
        return 0;
    }
    int next = (index + delta) % count;
    return next < 0 ? next + count : next;
}

[[nodiscard]] inline int ClampFocus(int index, int count) noexcept {
    if (count <= 0) {
        return 0;
    }
    return std::clamp(index, 0, count - 1);
}

// ---------------------------------------------------------------------------
// The USB / storage folder browser
// ---------------------------------------------------------------------------

/// What a folder turned out to hold.
///
/// The badges are earned, not guessed: `has_eboot` is a real `eboot.bin` in the
/// folder, `has_param_sfo` is a real `sce_sys/param.sfo`, and `has_update` is a
/// `sce_sys/param.sfo` one level down inside a patch folder. A folder that holds
/// only one of the two halves of the game+update pair is reported as exactly
/// that instead of as "valid", because launching it fails after the shader
/// compile -- the most expensive possible way to learn it was incomplete.
struct FolderProbe {
    /// The title id named by `param.sfo`, when the folder has one.
    std::string title_id;
    bool has_eboot = false;
    bool has_param_sfo = false;
    /// `sce_sys/param.sfo` in a child folder: the update beside the game.
    bool has_update = false;
    /// The param.sfo's content id says this is the patch, not the base game.
    bool is_patch_folder = false;

    [[nodiscard]] bool Complete() const noexcept { return has_eboot && has_param_sfo; }
    /// Anything worth highlighting as a candidate at all.
    [[nodiscard]] bool Candidate() const noexcept {
        return has_eboot || has_param_sfo || has_update;
    }
};

/// The badge a folder row draws beside its name.
enum class Badge : std::uint8_t {
    /// An empty folder: no markers, nothing to say.
    None,
    /// Holds a game and its update: the launch row is live.
    Ready,
    /// Holds `eboot.bin` but no `sce_sys/param.sfo`, or the reverse.
    Incomplete,
    /// Holds only a patch/update folder.
    UpdateOnly,
    /// Not readable, or the drive went away mid-browse.
    Unreadable,
};

/// The one function that turns a probe into what the player sees.
[[nodiscard]] inline Badge ClassifyProbe(const FolderProbe& probe, bool readable) noexcept {
    if (!readable) {
        return Badge::Unreadable;
    }
    if (probe.Complete()) {
        return Badge::Ready;
    }
    if (probe.is_patch_folder && probe.has_param_sfo && !probe.has_eboot) {
        return Badge::UpdateOnly;
    }
    if (probe.Candidate()) {
        return Badge::Incomplete;
    }
    return Badge::None;
}

/// The badge's short label, for the row and for the panel's hint line.
[[nodiscard]] inline const char* BadgeLabel(Badge badge) noexcept {
    switch (badge) {
    case Badge::Ready:
        return "GAME + UPDATE FOUND";
    case Badge::Incomplete:
        return "INCOMPLETE DUMP";
    case Badge::UpdateOnly:
        return "UPDATE ONLY";
    case Badge::Unreadable:
        return "NOT READABLE";
    case Badge::None:
    default:
        return "NO GAME HERE";
    }
}

/// Why a badge is not `Ready`, in one sentence the player can act on. Empty for
/// a ready folder, so a caller can test one string rather than a switch.
[[nodiscard]] inline std::string_view BadgeAdvice(Badge badge) noexcept {
    switch (badge) {
    case Badge::Ready:
        return {};
    case Badge::Incomplete:
        return "This folder has eboot.bin or sce_sys/param.sfo, but not both. Choose the "
               "folder that holds the whole dump.";
    case Badge::UpdateOnly:
        return "This is the update, not the game. Choose the folder that holds eboot.bin.";
    case Badge::Unreadable:
        return "This folder could not be read. Reconnect the drive, then press Y to refresh.";
    case Badge::None:
    default:
        return "Nothing here yet. Open a folder to look inside, or go up a level.";
    }
}

/// One row of the browser's list.
struct BrowserEntry {
    /// The leaf name shown on the row ("GR2", "sce_sys", "E:").
    std::string name;
    /// The full path, which is what a confirmed selection persists.
    std::string path;
    bool is_directory = false;
    /// Set only for a row that is a volume root.
    bool is_drive = false;
    /// Bytes free on the volume, or 0 when the platform did not answer.
    std::uint64_t free_bytes = 0;
    /// Bytes total on the volume, or 0 when unknown.
    std::uint64_t total_bytes = 0;
    /// The badge this row has already been probed to. Drawing never re-probes:
    /// probing stats a folder, and a frame must not do file I/O.
    Badge badge = Badge::None;
};

/// The browser's state. Deliberately a value: the launcher stores one and the
/// tests construct them.
struct BrowserState {
    /// The folder being shown. Empty before the browser is opened.
    std::string current_path;
    /// The path components above `current_path`, for the breadcrumb and for B.
    std::vector<std::string> crumbs;
    std::vector<BrowserEntry> entries;
    int focus = 0;
    /// The first entry drawn. Kept as an index rather than a pixel offset so a
    /// re-sorted list cannot scroll to a different row.
    int scroll = 0;
    /// What the highlighted folder holds, probed on the frame the focus moved.
    FolderProbe probe{};
    Badge probe_badge = Badge::None;
    /// Set when the folder being shown could not be listed at all.
    bool listing_failed = false;
    /// The folder the player confirmed, or empty.
    std::string selected_path;
};

/// How many rows fit in the browser's list panel, and what page-step actions do.
/// `row_height` and `panel_height` are canvas pixels from the same layout the
/// drawing code uses, so the two cannot disagree about how many rows exist.
[[nodiscard]] inline int VisibleRows(float panel_height, float row_height) noexcept {
    if (row_height <= 0.0f) {
        return 0;
    }
    const int rows = static_cast<int>(panel_height / row_height);
    return std::max(0, rows);
}

/// Moves the browser's focus by `delta`, scrolling only when the focus would
/// leave the window. Returns true when the focus actually moved, which is what
/// the caller uses to decide whether to probe the newly highlighted folder.
[[nodiscard]] inline bool MoveBrowserFocus(BrowserState& state, int delta, int visible_rows) noexcept {
    const int count = static_cast<int>(state.entries.size());
    if (count == 0) {
        state.focus = 0;
        state.scroll = 0;
        return false;
    }
    const int before = state.focus;
    state.focus = ClampFocus(state.focus + delta, count);
    if (visible_rows > 0) {
        if (state.focus < state.scroll) {
            state.scroll = state.focus;
        } else if (state.focus >= state.scroll + visible_rows) {
            state.scroll = state.focus - visible_rows + 1;
        }
        // Never scroll past the end: the last page is full, not short.
        state.scroll = std::clamp(state.scroll, 0, std::max(0, count - visible_rows));
    } else {
        state.scroll = 0;
    }
    return state.focus != before;
}

/// The rows actually drawn: `[scroll, scroll + visible_rows)`, clipped to the
/// list. Returned as a half-open range so a caller cannot index past the end.
struct RowRange {
    int begin = 0;
    int end = 0;
    [[nodiscard]] int Count() const noexcept { return end > begin ? end - begin : 0; }
};

[[nodiscard]] inline RowRange VisibleRange(const BrowserState& state, int visible_rows) noexcept {
    const int count = static_cast<int>(state.entries.size());
    if (count == 0 || visible_rows <= 0) {
        return {};
    }
    const int begin = std::clamp(state.scroll, 0, std::max(0, count - 1));
    const int end = std::min(count, begin + visible_rows);
    return {begin, end};
}

/// The path one level up, or empty when `path` is already a volume root ("E:\").
///
/// This is the whole of the B button, and it is a string function on purpose: a
/// `std::filesystem::path::parent_path()` on "E:" yields "" but on "E:\" yields
/// "E:\" on some implementations and "E:" on others, and the difference is a
/// parent that cannot be opened. Roots are recognised explicitly.
[[nodiscard]] inline std::string ParentFolder(std::string_view path) {
    if (path.empty()) {
        return {};
    }
    std::string trimmed{path};
    // A drive root "E:\", "E:/" or bare "E:" has no parent.
    if (trimmed.size() == 3 && trimmed[1] == ':' && (trimmed[2] == '\\' || trimmed[2] == '/')) {
        return {};
    }
    if (trimmed.size() == 2 && trimmed[1] == ':') {
        return {};
    }
    while (trimmed.size() > 1 && (trimmed.back() == '\\' || trimmed.back() == '/')) {
        trimmed.pop_back();
    }
    const auto slash = trimmed.find_last_of("\\/");
    if (slash == std::string::npos) {
        return {};
    }
    // "E:\GR2" -> "E:\", not "E:".
    if (slash == 2 && trimmed[1] == ':') {
        return trimmed.substr(0, 3);
    }
    if (slash == 0) {
        return trimmed.substr(0, 1);
    }
    return trimmed.substr(0, slash);
}

/// Splits a path into the breadcrumb trail drawn above the list.
///
/// "E:\Games\GR2" -> {"E:\", "Games", "GR2"}. The root keeps its separator so
/// the first crumb reads as a drive rather than as a word.
[[nodiscard]] inline std::vector<std::string> Breadcrumbs(std::string_view path) {
    std::vector<std::string> crumbs;
    if (path.empty()) {
        return crumbs;
    }
    std::string current;
    std::string_view rest = path;
    // A drive root is the first component and includes its colon and slash.
    if (rest.size() >= 2 && rest[1] == ':') {
        const std::size_t root_len = rest.size() >= 3 && (rest[2] == '\\' || rest[2] == '/') ? 3 : 2;
        current = std::string{rest.substr(0, root_len)};
        crumbs.push_back(current);
        rest.remove_prefix(root_len);
        current.clear();
    }
    for (std::size_t i = 0; i < rest.size(); ++i) {
        const char c = rest[i];
        if (c == '\\' || c == '/') {
            if (!current.empty()) {
                crumbs.push_back(current);
                current.clear();
            }
        } else {
            current.push_back(c);
        }
    }
    if (!current.empty()) {
        crumbs.push_back(current);
    }
    return crumbs;
}

/// The folder name a selection persists as. A drive root keeps its trailing
/// separator ("E:\"), a folder does not ("E:\GR2"): the saved file is read back
/// by `std::filesystem::u8path`, and a stray trailing slash on a folder made the
/// restored path compare unequal to the scanned one.
[[nodiscard]] inline std::string NormalizeFolderPath(std::string_view path) {
    std::string out{path};
    if (out.size() == 3 && out[1] == ':' && (out[2] == '\\' || out[2] == '/')) {
        out[2] = '\\';
        return out;
    }
    if (out.size() == 2 && out[1] == ':') {
        out.push_back('\\');
        return out;
    }
    while (out.size() > 1 && (out.back() == '\\' || out.back() == '/')) {
        out.pop_back();
    }
    for (char& c : out) {
        if (c == '/') {
            c = '\\';
        }
    }
    return out;
}

// ---------------------------------------------------------------------------
// The volume list
// ---------------------------------------------------------------------------

/// The volumes the browser offers. The development drive is first because it is
/// where the Xbox dev workflow puts loose content, and it is not removable, so
/// it is not discovered by the removable-drive probe.
struct Volume {
    std::string root;
    std::string label;
    bool removable = false;
};

/// The letters to probe, in the order they are shown. `D:` is the dev drive on
/// a dev-kit console; E: onward is USB. LocalState is offered separately, as a
/// labelled row, because it is not a volume and has no free-space figure.
inline constexpr std::array<char, 23> kDriveLetters{
    'E', 'D', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N',
    'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'};

/// Human-readable free space, as the browser's volume rows show it:
/// "1.8 TB free", "412 GB free", "8.4 GB free". Binary units, matching what
/// Xbox Device Portal and Explorer report, so two screens agree.
[[nodiscard]] inline std::string FormatBytes(std::uint64_t bytes) {
    if (bytes == 0) {
        return "unknown";
    }
    constexpr std::uint64_t mb = 1024ull * 1024ull;
    constexpr std::uint64_t gb = 1024ull * mb;
    constexpr std::uint64_t tb = 1024ull * gb;
    char text[64];
    if (bytes >= tb) {
        const double v = static_cast<double>(bytes) / static_cast<double>(tb);
        std::snprintf(text, sizeof(text), v >= 10.0 ? "%.0f TB" : "%.1f TB", v);
    } else if (bytes >= gb) {
        const double v = static_cast<double>(bytes) / static_cast<double>(gb);
        std::snprintf(text, sizeof(text), v >= 100.0 ? "%.0f GB" : "%.1f GB", v);
    } else {
        const double v = static_cast<double>(bytes) / static_cast<double>(mb);
        std::snprintf(text, sizeof(text), v >= 100.0 ? "%.0f MB" : "%.0f MB", v);
    }
    return text;
}

// ---------------------------------------------------------------------------
// The Options menu
// ---------------------------------------------------------------------------

/// One settings row's kind. A `Toggle` steps true/false, a `Choice` steps through
/// `choices`, a `Slider` steps `step` between `min` and `max`, and an `Action`
/// runs something (open the browser, clear the cache) and stores no value.
enum class RowKind : std::uint8_t { Toggle, Choice, Slider, Action, ReadOnly };

/// A row of the Options menu, as data rather than as a lambda per site.
///
/// `id` is the stable key the launcher maps onto real state; the strings are what
/// the row draws. Keeping the choices here means a test can assert that HDR is
/// only offered when the panel reports it, rather than that a particular bool
/// was read at a particular call site.
struct OptionRow {
    const char* id;
    const char* label;
    RowKind kind = RowKind::Toggle;
    /// The choice labels for a `Choice` row, or the on/off pair for a toggle.
    const char* const* choices = nullptr;
    int choice_count = 0;
    int value = 0;
    int min = 0;
    int max = 100;
    int step = 5;
    /// What the row shows on its right-hand side, filled by the launcher from
    /// live state ("1080p", "58 FPS", "E:\GR2").
    const char* detail = nullptr;
    /// A row that cannot be changed here, with the reason in `detail`.
    bool disabled = false;
    /// The value shown when an `Action` row has nothing to report.
    const char* hint = nullptr;
};

/// The rows of one options tab, as a fixed array the launcher fills.
struct OptionPage {
    OptionsTab tab = OptionsTab::Display;
    std::vector<OptionRow> rows;
    int focus = 0;
};

/// Steps a row's value by `delta` and returns the new value. Pure so the same
/// arithmetic is used by every row kind and can be asserted once.
[[nodiscard]] inline int StepRow(const OptionRow& row, int value, int delta) noexcept {
    // A disabled row is refused here rather than at the call site. The row that
    // made this necessary is HDR: a panel without HDR draws the row greyed out,
    // and the launcher was still stepping it because the *drawer* checked
    // `disabled` and the stepper did not. One owner, or two answers.
    if (row.disabled) {
        return value;
    }
    switch (row.kind) {
    case RowKind::Toggle:
        return value != 0 ? 0 : 1;
    case RowKind::Choice: {
        const int count = std::max(1, row.choice_count);
        int next = (value + delta) % count;
        if (next < 0) {
            next += count;
        }
        return next;
    }
    case RowKind::Slider: {
        const int step = std::max(1, row.step);
        int next = value + delta * step;
        next = std::clamp(next, std::min(row.min, row.max), std::max(row.min, row.max));
        return next;
    }
    case RowKind::Action:
    case RowKind::ReadOnly:
    default:
        return value;
    }
}

/// The tab `delta` steps to. LB is -1, RB is +1, and the ring wraps: from System
/// forward is Display again, so a player never has to remember which end is which.
[[nodiscard]] inline OptionsTab StepTab(OptionsTab tab, int delta) noexcept {
    const int count = static_cast<int>(OptionsTab::Count);
    int next = (static_cast<int>(tab) + delta) % count;
    if (next < 0) {
        next += count;
    }
    return static_cast<OptionsTab>(next);
}

[[nodiscard]] inline const char* TabName(OptionsTab tab) noexcept {
    switch (tab) {
    case OptionsTab::Display:
        return "DISPLAY & GRAPHICS";
    case OptionsTab::Audio:
        return "AUDIO";
    case OptionsTab::Controller:
        return "CONTROLLER";
    case OptionsTab::Game:
        return "GAME";
    case OptionsTab::Storage:
        return "STORAGE & SYSTEM";
    case OptionsTab::System:
    default:
        return "WIFI & DIAGNOSTICS";
    }
}

// ---------------------------------------------------------------------------
// The Debug menu
// ---------------------------------------------------------------------------

/// The live numbers the debug panel shows. Filled by the launcher from the
/// backend; formatted here so the debug screen and the boot log cannot disagree.
struct DebugStats {
    const char* tier = "Xbox Series X";
    const char* adapter = "SraKmd_arden";
    /// Bytes of the 5,120 MiB pool in use, and the pool itself.
    std::uint64_t ram_used = 0;
    std::uint64_t ram_budget = 5ull * 1024ull * 1024ull * 1024ull;
    /// The guest's own ceiling, which is what a player actually cares about.
    std::uint64_t guest_used = 0;
    std::uint64_t guest_ceiling = 0;
    float fps = 0.0f;
    float frame_ms = 0.0f;
    /// Pipelines created this session, and the total the scene needs.
    int pso_created = 0;
    int pso_total = 0;
    bool log_server_running = false;
    const char* log_url = "";
    bool verbose_logging = false;
    bool safe_mode_armed = false;
};

/// The RAM bar's fill, 0..1, from the two byte counts. A zero budget reports 0
/// rather than dividing, because on a moment where the platform has not answered
/// the budget really is unknown and a full bar would read as "out of memory".
[[nodiscard]] inline float BudgetFill(std::uint64_t used, std::uint64_t budget) noexcept {
    if (budget == 0) {
        return 0.0f;
    }
    const double ratio = static_cast<double>(used) / static_cast<double>(budget);
    return static_cast<float>(std::clamp(ratio, 0.0, 1.0));
}

/// "used / 5120 MiB", the exact string the debug panel and the log both print.
[[nodiscard]] inline std::string FormatBudget(std::uint64_t used, std::uint64_t budget) {
    char text[64];
    std::snprintf(text, sizeof(text), "%llu / %llu MiB",
                  static_cast<unsigned long long>(used / (1024ull * 1024ull)),
                  static_cast<unsigned long long>(budget / (1024ull * 1024ull)));
    return text;
}

/// How many log lines the viewer keeps. The viewer shows the tail, so a longer
/// buffer costs memory for nothing; 200 lines is ten screens of 20.
inline constexpr std::size_t kLogViewerLines = 200;

/// Splits a log's tail into lines, keeping the last `max_lines`.
///
/// The log is read with `ReadFile` on a `CreateFile2FromAppW` handle and handed
/// here as one byte string; this trims to the tail, drops a partial first line
/// (the read started mid-line), and strips CRs so the viewer never draws a stray
/// box. A pure function so the viewer's "last 50 lines" can be tested.
/// `first_line_partial` says the text began mid-line because the caller read a
/// byte window off the end of a file rather than the whole file. Dropping that
/// fragment is right there and wrong otherwise: it silently ate the first line
/// of every complete log, which on a failure notice is the line that says which
/// step failed.
[[nodiscard]] inline std::vector<std::string> TailLines(std::string_view text, std::size_t max_lines,
                                                        bool first_line_partial = false) {
    std::vector<std::string> lines;
    if (max_lines == 0 || text.empty()) {
        return lines;
    }
    std::string current;
    for (const char c : text) {
        if (c == '\n') {
            lines.push_back(current);
            current.clear();
        } else if (c != '\r') {
            current.push_back(c);
        }
    }
    if (!current.empty()) {
        lines.push_back(current);
    }
    if (lines.size() > max_lines) {
        lines.erase(lines.begin(), lines.begin() + static_cast<std::ptrdiff_t>(lines.size() - max_lines));
    }
    // A window read off the end of a file usually starts mid-line; that fragment
    // is misleading, so drop it unless it is the only line there is.
    if (first_line_partial && lines.size() > 1) {
        lines.erase(lines.begin());
    }
    return lines;
}

/// The log viewer's scroll, kept in range as new lines arrive under it.
[[nodiscard]] inline int ClampLogScroll(int scroll, std::size_t line_count, int visible_lines) noexcept {
    const int lines = static_cast<int>(line_count);
    if (visible_lines <= 0) {
        return 0;
    }
    const int max_scroll = std::max(0, lines - visible_lines);
    return std::clamp(scroll, 0, max_scroll);
}

// ---------------------------------------------------------------------------
// The launcher's own state machine
// ---------------------------------------------------------------------------

/// The pages the launcher moves between, and what each transition is allowed to
/// touch. Kept here so a test can walk every edge without a window.
struct Navigator {
    Screen screen = Screen::Home;
    /// The page B returns to, which is not always Home (the Debug menu opened
    /// from the browser returns to the browser).
    Screen back_to = Screen::Home;
    OptionsTab tab = OptionsTab::Display;
    DebugPane pane = DebugPane::Overview;
    int home_focus = 0;
    int option_focus = 0;
    int debug_focus = 0;
};

enum class TickResult { Continue, LaunchRequested, Stopped };

[[nodiscard]] constexpr TickResult HomeLaunchIntent(const Navigator& nav, bool validated_game,
                                                    bool a_pressed) noexcept {
    return (nav.screen == Screen::Home || nav.screen == Screen::SafeMode) &&
                   validated_game && nav.home_focus == 0 && a_pressed
               ? TickResult::LaunchRequested : TickResult::Continue;
}

/// Every push records where to come back to. A push from the same screen twice
/// is a no-op rather than a stack, which is what keeps the Debug chord from
/// nesting pages when it is held.
inline void Push(Navigator& nav, Screen next) noexcept {
    if (nav.screen == next) {
        return;
    }
    nav.back_to = nav.screen;
    nav.screen = next;
}

/// Pops to `back_to`, or to Home if the page has nothing to return to.
inline void Pop(Navigator& nav) noexcept {
    nav.screen = nav.back_to;
    nav.back_to = Screen::Home;
}

/// The hint bar for a screen. Returned as a view so the caller cannot mutate the
/// table and the strings are compile-time constants.
/// Which real controller button a hint's glyph names, or `None` for a glyph that
/// is not a button (`MENU`/`VIEW` are, but a future keyboard hint would not be).
///
/// The hint tables already spell the button in `Hint::glyph`; this turns that
/// string into something the draw code can look up in the loaded icon set. Keeping
/// the mapping here means the string a page compares against and the picture it
/// draws cannot drift apart, and it keeps the icon choice out of the model -- which
/// must stay ImGui-free (`launcher_model.h` has no texture types on purpose).
enum class PadGlyph {
    None,
    A,
    B,
    X,
    Y,
    LeftBumper,
    RightBumper,
    Dpad,
    View,
    Menu,
};

[[nodiscard]] inline PadGlyph GlyphFor(const char* glyph) noexcept {
    if (glyph == nullptr) {
        return PadGlyph::None;
    }
    // Compared as a whole string, not by first character: "LB" and "B" differ only
    // in length, and a prefix test would answer B for LB.
    const std::string_view g{glyph};
    if (g == "A") return PadGlyph::A;
    if (g == "B") return PadGlyph::B;
    if (g == "X") return PadGlyph::X;
    if (g == "Y") return PadGlyph::Y;
    if (g == "LB") return PadGlyph::LeftBumper;
    if (g == "RB") return PadGlyph::RightBumper;
    if (g == "DPAD") return PadGlyph::Dpad;
    if (g == "VIEW") return PadGlyph::View;
    if (g == "MENU") return PadGlyph::Menu;
    return PadGlyph::None;
}

/// The nine icon files, in the order `uwp/Assets/icons/` ships them. Indexed by
/// `static_cast<int>(PadGlyph) - 1`, so this order is the enum's order.
inline constexpr const char* kGlyphIconFiles[] = {
    "xbox_a.png", "xbox_b.png", "xbox_x.png",   "xbox_y.png",  "xbox_lb.png",
    "xbox_rb.png", "xbox_dpad.png", "xbox_view.png", "xbox_menu.png",
};
inline constexpr int kGlyphIconCount = static_cast<int>(std::size(kGlyphIconFiles));

struct HintSet {
    const Hint* hints = nullptr;
    int count = 0;
};

/// One row of hints, not two. "VIEW opens Debug" and "LB+RB+VIEW opens Debug"
/// said the same thing twice and pushed the bar past the right safe edge; the
/// chord is documented on the Home page's own shortcut card instead.
inline constexpr Hint kHomeHints[] = {
    {"A", "Select"}, {"X", "Browse"}, {"Y", "Rescan"}, {"MENU", "Options"},
    {"VIEW", "Debug"},
};
inline constexpr Hint kBrowserHints[] = {
    {"A", "Open"}, {"B", "Up"}, {"Y", "Use this folder"}, {"X", "Refresh"},
    {"VIEW", "Debug"},
};
inline constexpr Hint kOptionsHints[] = {
    {"A", "Change"}, {"B", "Back"}, {"LB", "Prev tab"}, {"RB", "Next tab"},
};
/// Y clears the *force-Safe-Mode* boot flag, not the shader cache. The bar used
/// to promise "Clear cache" and the launcher did something else -- and on a
/// console with no keyboard, that flag is a boot loop a controller player has no
/// other way out of. The shader cache is cleared from Options, where its row
/// says so. A hint bar that lies is worse than a shorter one.
inline constexpr Hint kDebugHints[] = {
    {"LB", "Prev pane"}, {"RB", "Next pane"}, {"Y", "Clear safe-mode flag"},
    {"X", "Log server"}, {"B", "Back"},
};
inline constexpr Hint kShaderHints[] = {{"B", "Cancel and return"}};
inline constexpr Hint kNoticeHints[] = {{"B", "Back"}};

[[nodiscard]] inline HintSet HintsFor(Screen screen) noexcept {
    switch (screen) {
    case Screen::Home:
    case Screen::SafeMode:
        return {kHomeHints, static_cast<int>(std::size(kHomeHints))};
    case Screen::UsbBrowser:
        return {kBrowserHints, static_cast<int>(std::size(kBrowserHints))};
    case Screen::Options:
        return {kOptionsHints, static_cast<int>(std::size(kOptionsHints))};
    case Screen::Debug:
        return {kDebugHints, static_cast<int>(std::size(kDebugHints))};
    case Screen::ShaderPrep:
        return {kShaderHints, static_cast<int>(std::size(kShaderHints))};
    case Screen::Notice:
    default:
        return {kNoticeHints, static_cast<int>(std::size(kNoticeHints))};
    }
}

// ---------------------------------------------------------------------------
// Controller chords
// ---------------------------------------------------------------------------

/// A held-button snapshot, so a chord is a value the test can build.
struct Buttons {
    bool a = false;
    bool b = false;
    bool x = false;
    bool y = false;
    bool lb = false;
    bool rb = false;
    bool view = false;
    bool menu = false;
    bool up = false;
    bool down = false;
    bool left = false;
    bool right = false;
};

/// The chord that opens the Debug menu: LB + RB + View. Chosen because View
/// alone already means "logs" on the home screen, and LB/RB are the tab keys
/// inside Options -- so the combination is deliberate and cannot fire while a
/// player is tabbing.
///
/// It is evaluated as an edge by the caller (`ChordPressed` on the frame the
/// third button goes down), not as a level, so holding the chord does not
/// re-enter the page every frame.
[[nodiscard]] inline bool IsDebugChord(const Buttons& buttons) noexcept {
    return buttons.lb && buttons.rb && buttons.view;
}

/// True on the frame `now` first satisfies the chord, given the previous frame.
[[nodiscard]] inline bool ChordPressed(bool was_held, bool is_held) noexcept {
    return is_held && !was_held;
}

// ---------------------------------------------------------------------------
// Frame pacing and display choices
// ---------------------------------------------------------------------------

/// The three present paths the Options menu offers.
///
/// `Vrr` is not a different swapchain: on Xbox it means "tearing allowed, present
/// immediately", which lets the panel's variable refresh rate do the pacing.
/// `Uncapped` is the same present path without the claim, and exists for capture
/// and for diagnosing a pacing bug.
enum class FramePacing : std::uint8_t { VSync, Vrr, Uncapped };

[[nodiscard]] inline bool WantsTearing(FramePacing pacing) noexcept {
    return pacing != FramePacing::VSync;
}

/// The swapchain's vsync flag for a pacing choice, which is what `Present` takes.
[[nodiscard]] inline bool WantsVSync(FramePacing pacing) noexcept {
    return pacing == FramePacing::VSync;
}

[[nodiscard]] inline const char* FramePacingName(FramePacing pacing) noexcept {
    switch (pacing) {
    case FramePacing::Vrr:
        return "VRR";
    case FramePacing::Uncapped:
        return "Uncapped";
    case FramePacing::VSync:
    default:
        return "V-Sync";
    }
}

/// The render targets the Display tab offers, as a scale of the panel.
struct RenderTarget {
    const char* label;
    /// The backbuffer's short side, or 0 for "the panel's own size".
    std::uint32_t short_side;
};

inline constexpr std::array<RenderTarget, 4> kRenderTargets{{
    {"1080p", 1080},
    {"1440p", 1440},
    {"4K", 2160},
    {"Panel (native)", 0},
}};

/// The backbuffer size for a target and a panel. A target larger than the panel
/// is clamped to the panel: asking for 4K on a 1080p output is pure waste, and
/// the display_mode.h planner would clamp it anyway -- doing it here means the
/// Options row shows the size that will actually be used.
inline void ResolveRenderTarget(const RenderTarget& target, std::uint32_t panel_w,
                                              std::uint32_t panel_h, std::uint32_t& out_w,
                                              std::uint32_t& out_h) noexcept {
    if (target.short_side == 0 || panel_h == 0) {
        out_w = panel_w;
        out_h = panel_h;
        return;
    }
    const std::uint32_t short_side = std::min(target.short_side, panel_h);
    if (short_side >= panel_h) {
        out_w = panel_w;
        out_h = panel_h;
        return;
    }
    // Keep 16:9 from the short side; the planner re-derives the exact size from
    // the mode it is handed, so this only has to be sane.
    out_h = short_side;
    out_w = (short_side * 16u) / 9u;
    out_w = std::min(out_w, panel_w);
}

// ---------------------------------------------------------------------------
// Formatting helpers the drawing code uses
// ---------------------------------------------------------------------------

/// "58 FPS  /  17.2 ms". Both numbers are drawn from the same sample so the two
/// cannot disagree by a frame.
[[nodiscard]] inline std::string FormatFrameRate(float fps, float frame_ms) {
    char text[64];
    std::snprintf(text, sizeof(text), "%.0f FPS  /  %.1f ms", fps, frame_ms);
    return text;
}

/// A percentage, for the shader meter and the RAM bar: "43%".
[[nodiscard]] inline std::string FormatPercent(int percent) {
    char text[16];
    std::snprintf(text, sizeof(text), "%d%%", percent);
    return text;
}

/// Shortens a path for a row that has a fixed width, keeping the leaf and the
/// drive: "E:\...\Gravity Rush 2". Never returns a string longer than max_len.
[[nodiscard]] inline std::string ShortenPath(std::string_view path, std::size_t max_len) {
    if (path.size() <= max_len || max_len < 8) {
        return std::string{path};
    }
    const auto cut = path.find_last_of("\\/");
    std::string leaf = cut == std::string_view::npos ? std::string{path} : std::string{path.substr(cut + 1)};
    if (leaf.empty()) {
        return std::string{path.substr(0, max_len)};
    }
    const std::string prefix = std::string{path.substr(0, 2)} + "\\...\\";
    const std::size_t room = max_len > prefix.size() + 1 ? max_len - prefix.size() : 0;
    if (room == 0) {
        return std::string{path.substr(0, max_len)};
    }
    if (leaf.size() > room) {
        leaf = leaf.substr(0, room);
    }
    return prefix + leaf;
}

} // namespace Gr2Port::Uwp::Launcher
