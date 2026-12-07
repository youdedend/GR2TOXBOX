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
#include <cstdio>
#include <functional>
#include <thread>
#include <optional>
#include <string>
#include <utility>
#include <vector>

namespace Gr2Port::Uwp {
using namespace winrt::Windows::Storage;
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
    fonts.hint = ImGui::FontStack::AddPrimaryUiFont(io.Fonts, Theme::kHintTextPx, 0, cfg, false);
    io.FontDefault = fonts.body;
    io.FontGlobalScale = 1.0f;
    return fonts;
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
// One borderless page the size of the canvas, with everything inside the 5% safe
// margins: a title block, a status card, the action list, and the hint bar.

void BeginPage(ImGuiIO& io) {
    ImGui::SetNextWindowPos(ImVec2(0.0f, 0.0f), ImGuiCond_Always);
    ImGui::SetNextWindowSize(io.DisplaySize, ImGuiCond_Always);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowRounding, 0.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding,
                        ImVec2(Theme::kSafeMarginX, Theme::kSafeMarginY));
    ImGui::Begin("Gravity Rush 2 - Xbox Dev Mode", nullptr,
                 ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoMove |
                     ImGuiWindowFlags_NoResize | ImGuiWindowFlags_NoCollapse |
                     ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoBringToFrontOnFocus |
                     ImGuiWindowFlags_NoNavFocus);
}

void EndPage() {
    ImGui::End();
    ImGui::PopStyleVar(3);
}

void DrawHeader(const LauncherFonts& fonts) {
    const auto& t = Theme::GravityRush;
    ImGui::PushFont(fonts.title, Theme::kTitleTextPx);
    ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
    ImGui::TextUnformatted("GRAVITY RUSH 2");
    ImGui::PopStyleColor();
    ImGui::PopFont();
    ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
    ImGui::TextUnformatted("GR2port  -  Xbox Dev Mode");
    ImGui::PopStyleColor();

    // The console model, on the title line at the right margin.
    const char* tier = Session::ConsoleTierName();
    const ImVec2 size = ImGui::CalcTextSize(tier);
    ImGui::GetWindowDrawList()->AddText(
        ImVec2(Theme::kCanvasWidth - Theme::kSafeMarginX - size.x,
               Theme::kSafeMarginY + (Theme::kTitleTextPx - size.y) * 0.5f),
        ImGui::ColorConvertFloat4ToU32(t.text_muted), tier);
}

void DrawStatusCard(const LauncherFonts& fonts, const std::string& status,
                    const std::string& folder, const std::string& log_url) {
    const auto& t = Theme::GravityRush;
    const float width = Theme::kCanvasWidth - Theme::kSafeMarginX * 2.0f;
    ImGui::PushStyleColor(ImGuiCol_ChildBg, t.surface);
    ImGui::PushStyleColor(ImGuiCol_Border, t.border);
    ImGui::PushStyleVar(ImGuiStyleVar_ChildRounding, 20.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_ChildBorderSize, 1.0f);
    if (ImGui::BeginChild("##status_card", ImVec2(width, 220.0f), ImGuiChildFlags_Borders)) {
        ImGui::PushFont(fonts.body, Theme::kBodyTextPx);
        ImGui::PushTextWrapPos(ImGui::GetCursorPosX() + width - 64.0f);
        ImGui::TextUnformatted(status.c_str());
        if (!folder.empty()) {
            ImGui::PushStyleColor(ImGuiCol_Text, t.text_muted);
            ImGui::TextUnformatted(("Folder: " + folder).c_str());
            ImGui::PopStyleColor();
        }
        if (!log_url.empty()) {
            ImGui::PushStyleColor(ImGuiCol_Text, t.accent);
            ImGui::TextUnformatted(("Logs: " + log_url).c_str());
            ImGui::PopStyleColor();
        }
        ImGui::PopTextWrapPos();
        ImGui::PopFont();
    }
    ImGui::EndChild();
    ImGui::PopStyleVar(2);
    ImGui::PopStyleColor(2);
}

void DrawActionList(const LauncherFonts& fonts, const ActionRow* rows, int count, int focus) {
    ImGui::PushFont(fonts.body, Theme::kBodyTextPx);
    const float width = Theme::kCanvasWidth - Theme::kSafeMarginX * 2.0f;
    for (int i = 0; i < count; ++i) {
        Theme::DrawActionRow(Theme::GravityRush, rows[i].label, i == focus, true, width, 72.0f);
        ImGui::Dummy(ImVec2(0.0f, 12.0f));
    }
    ImGui::PopFont();
}

void DrawHints(const LauncherFonts& fonts, const Theme::Hint* hints, int count) {
    ImGui::PushFont(fonts.hint, Theme::kHintTextPx);
    Theme::DrawHintBar(Theme::GravityRush, hints, count);
    ImGui::PopFont();
}

void RenderLauncherFrame(ImGuiIO& io, const LauncherFonts& fonts, const std::string& status,
                         const std::string& folder, const std::string& log_url,
                         const ActionRow* rows, int row_count, int focus,
                         const Theme::Hint* hints, int hint_count) {
    io.DisplaySize = ImVec2(Theme::kCanvasWidth, Theme::kCanvasHeight);
    io.DeltaTime = 1.f / 60.f;
    ImGui::NewFrame();
    BeginPage(io);
    DrawHeader(fonts);
    ImGui::Dummy(ImVec2(0.0f, 24.0f));
    DrawStatusCard(fonts, status, folder, log_url);
    ImGui::Dummy(ImVec2(0.0f, 24.0f));
    DrawActionList(fonts, rows, row_count, focus);
    DrawHints(fonts, hints, hint_count);
    EndPage();
    ImGui::Render();
    ImGuiRelay::Capture(*ImGui::GetDrawData());
}

void RenderBannerFrame(ImGuiIO& io, const LauncherFonts& fonts, const char* headline,
                       const char* detail) {
    io.DisplaySize = ImVec2(Theme::kCanvasWidth, Theme::kCanvasHeight);
    io.DeltaTime = 1.f / 60.f;
    ImGui::NewFrame();
    BeginPage(io);
    DrawHeader(fonts);
    ImGui::Dummy(ImVec2(0.0f, 24.0f));
    DrawStatusCard(fonts, headline, detail != nullptr ? detail : "", "");
    EndPage();
    ImGui::Render();
    ImGuiRelay::Capture(*ImGui::GetDrawData());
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
        const LauncherFonts fonts = LoadLauncherFonts(io);
        Theme::ApplyImGuiStyle(Theme::GravityRush);

        RenderBannerFrame(io, fonts, "Initializing the console session...",
                          "Presenting the first frame before probing USB storage and user "
                          "settings.");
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
                RenderLauncherFrame(io, fonts, safe_status, "", log_url, safe_rows,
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
                                RenderBannerFrame(
                                    io, fonts, "Launching Gravity Rush 2...",
                                    "Allocating the D3D12 scene arenas, then creating the "
                                    "pipelines.");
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
                                bool reported = false;
                                bool failed = false;
                                while (SessionRunning()) {
                                    int created = 0, total = 0;
                                    const auto state =
                                        Renderer::SceneAttachmentProgress(&created, &total);
                                    if (state != Renderer::SceneAttachmentState::Working &&
                                        state != Renderer::SceneAttachmentState::Ready) {
                                        failed = state == Renderer::SceneAttachmentState::Failed;
                                        break;
                                    }
                                    char progress[192];
                                    if (total > 0) {
                                        std::snprintf(
                                            progress, sizeof(progress),
                                            "Preparing shaders (%d/%d). The launcher stays "
                                            "responsive while the D3D12 pipelines are created.",
                                            created < total ? created : total, total);
                                    } else {
                                        std::snprintf(progress, sizeof(progress),
                                                      "Preparing shaders (%d). The launcher stays "
                                                      "responsive while the D3D12 pipelines are "
                                                      "created.",
                                                      created);
                                    }
                                    RenderBannerFrame(io, fonts, "Preparing Gravity Rush 2...",
                                                      progress);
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
                                    std::this_thread::sleep_for(std::chrono::milliseconds(16));
                                }
                                if (failed || !Renderer::FinishSceneAttachment()) {
                                    status = "The D3D12 scene could not be initialized.";
                                    Blackbox::Milestone(
                                        "D3D12 scene initialization failed before guest startup");
                                    launch.reset();
                                    RenderBannerFrame(io, fonts, "Launch failed",
                                                      status.c_str());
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
            RenderLauncherFrame(io, fonts, status, selected.string(), log_url, rows.data(),
                                row_count, focus, hints, hint_count);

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
        Blackbox::Milestone("D3D12 scene initialized; validated dump handed to Core::Emulator::Run");
        Session::ArmBootGuard("game_boot");
        if (!BootConsoleGame(*launch)) {
            Blackbox::Milestone("console emulator refused the selected dump before guest startup");
        }
    }
    return true;
}
} // namespace Gr2Port::Uwp
#endif
