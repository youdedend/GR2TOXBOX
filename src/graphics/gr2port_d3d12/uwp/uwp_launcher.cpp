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
#include "common/logging/log.h"
#include "common/uwp_fs.h"
#include "imgui/imgui_texture.h"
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
#include <optional>
#include <string>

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

std::string ReadSavedDumpPath(const std::filesystem::path& file_path) {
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

bool WriteSavedDumpPath(const std::filesystem::path& file_path,
                        const std::filesystem::path& dump_path) {
    std::FILE* f = Common::UwpFs::OpenCFile(file_path, "wb");
    if (f == nullptr) {
        return false;
    }
    const auto utf8 = dump_path.u8string();
    const size_t wrote = std::fwrite(utf8.data(), 1, utf8.size(), f);
    std::fclose(f);
    return wrote == utf8.size();
}

void RenderBannerFrame(ImGuiIO& io, const char* headline, const char* detail) {
    io.DisplaySize = ImVec2(1920.f, 1080.f);
    io.DeltaTime = 1.f / 60.f;
    ImGui::NewFrame();
    ImGui::SetNextWindowPos(ImVec2(80, 80), ImGuiCond_Always);
    ImGui::SetNextWindowSize(ImVec2(io.DisplaySize.x - 160, io.DisplaySize.y - 160),
                             ImGuiCond_Always);
    ImGui::Begin("Gravity Rush 2 - Xbox Dev Mode", nullptr,
                 ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoResize);
    ImGui::TextWrapped("%s", headline);
    if (detail != nullptr && detail[0] != '\0') {
        ImGui::Separator();
        ImGui::TextWrapped("%s", detail);
    }
    ImGui::End();
    ImGui::Render();
    ImGuiRelay::Capture(*ImGui::GetDrawData());
}
} // namespace

bool PumpConsoleEvents() {
    const auto window = winrt::Windows::UI::Core::CoreWindow::GetForCurrentThread();
    window.Dispatcher().ProcessEvents(
        winrt::Windows::UI::Core::CoreProcessEventsOption::ProcessAllIfPresent);
    SDL_UpdateGamepads();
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
        io.FontGlobalScale = 2.f;

        RenderBannerFrame(io, "Gravity Rush 2 - Initializing Xbox console session...",
                          "Presenting first frame before probing USB storage and user settings.");
        if (!PumpConsoleEvents()) {
            return true;
        }
        Blackbox::Milestone("Frame 1 presented; probing USB diagnostics and console settings");

        // Safe post-present initialization: USB blackbox attach + LocalState settings.
        Blackbox::ProbeUsb();
        const auto state =
            std::filesystem::path{ApplicationData::Current().LocalFolder().Path().c_str()};
        InitializeConsoleSettings(state);
        Blackbox::Milestone("file logging initialized; console settings loaded from LocalState");

        auto access = AccessCache::StorageApplicationPermissions::FutureAccessList();
        FolderOperation pending{nullptr};
        bool restoring = false;
        std::optional<GameCheck::Game> game;
        std::filesystem::path selected;
        std::string status =
            "ConsoleSession ready. Scanning USB drives and LocalState for a decrypted Gravity "
            "Rush 2 v1.11 dump...";
        const std::filesystem::path saved_path_file = state / "gr2-dump-path.txt";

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
            WriteSavedDumpPath(saved_path_file, selected);
            Blackbox::SetGameRoot(game->root.wstring().c_str());
            Blackbox::Milestone("selected dump passed console-only validation");
            status =
                "Gravity Rush 2 v1.11 validated. Press A / Menu to launch, Y to rescan USB, or X "
                "to choose another folder.";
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
        bool picker_cancel_requested = false;
        bool pad_disconnected_reported = false;
        int focus = 0;
        bool scan_candidates = !game;

        while (SessionRunning()) {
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
                            status = "Folder selection returned no folder. Press Y to rescan USB "
                                     "or A to browse.";
                            Blackbox::Milestone("system folder picker returned no folder");
                        }
                    } else if (pending.Status() == AsyncStatus::Canceled) {
                        status = "Folder picker canceled. Press Y to rescan USB or A to browse.";
                        if (restoring) {
                            access.Remove(Token);
                            Blackbox::Milestone(
                                "saved folder permission restore was canceled; scanning USB roots");
                        } else if (!picker_cancel_requested) {
                            Blackbox::Milestone(
                                "system folder picker canceled without a folder selection");
                        }
                    } else {
                        status = "Folder picker failed. Press Y to rescan USB or A to browse.";
                        Blackbox::Milestone("USB folder permission or picker operation failed");
                        if (restoring) {
                            access.Remove(Token);
                        }
                    }
                } catch (const winrt::hresult_error&) {
                    status = "USB folder unavailable. Press Y to rescan USB or A to browse.";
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
                bool found_candidate = false;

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
                        "No Gravity Rush 2 v1.11 dump found on USB (D:\\..Z:\\ under GR2, "
                        "GR2port, Games\\GR2, or drive root) or LocalState\\Games. Connect USB "
                        "and press Y to rescan, or press A to browse.";
                    Blackbox::Milestone(
                        "no valid dump was found across mounted USB drives; waiting for Y rescan "
                        "or folder picker");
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
            const bool up = pad.buttons[int(Gr2Sdl::Pad::Button::DpadUp)];
            const bool down = pad.buttons[int(Gr2Sdl::Pad::Button::DpadDown)];
            const bool a_pressed = a && !previous_a, b_pressed = b && !previous_b;
            const bool x_pressed = x && !previous_x, y_pressed = y && !previous_y;
            const bool start_pressed = start && !previous_start;

            if (game && ((up && !previous_up) || (down && !previous_down))) {
                focus = 1 - focus;
            }
            if (pending && pending.Status() == AsyncStatus::Started && b_pressed) {
                pending.Cancel();
                picker_cancel_requested = true;
                status = "Folder picker canceled. Press Y to rescan USB or A to choose again.";
                Blackbox::Milestone("player canceled the system folder picker with B");
            }

            if (!pending && y_pressed) {
                game.reset();
                scan_candidates = true;
                status = "Rescanning mounted USB drives...";
                Blackbox::Milestone("player requested USB drive rescan with Y");
            }

            const bool choose_folder = x_pressed || (a_pressed && (!game || focus == 1));
            const bool launch_game = game && (start_pressed || (a_pressed && focus == 0));
            if (!pending && choose_folder) {
                try {
                    Pickers::FolderPicker picker;
                    picker.SuggestedStartLocation(Pickers::PickerLocationId::ComputerFolder);
                    picker.FileTypeFilter().Append(L"*");
                    pending = picker.PickSingleFolderAsync();
                    restoring = false;
                    status = "Choose the folder holding the game and update. Press B to cancel "
                             "the system picker.";
                    Blackbox::Milestone(
                        "system folder picker opened for an explicit user selection");
                } catch (const winrt::hresult_error&) {
                    status = "Folder picker unavailable. Connect USB and press Y to scan drives "
                             "directly.";
                    Blackbox::Milestone(
                        "system folder picker refused to open; falling back to direct USB scan");
                }
            } else if (!pending && launch_game) {
                if (GameCheck::HoldUserFolder()) {
                    Blackbox::Milestone(
                        "user data folder lock acquired; attaching D3D12 scene before boot");
                    launch = *game;
                    RenderBannerFrame(
                        io, "Launching Gravity Rush 2...",
                        "Allocating D3D12 scene arenas, pipelines, and loading eboot.bin...");
                    PumpConsoleEvents();
                    break;
                }
                status = "Another instance holds the user folder.";
                Blackbox::Milestone(
                    "launch refused because another process holds the user data folder");
            }

            previous_a = a;
            previous_b = b;
            previous_x = x;
            previous_y = y;
            previous_start = start;
            previous_up = up;
            previous_down = down;

            // A fixed logical launcher canvas is scaled to the actual RTV by the relay.
            io.DisplaySize = ImVec2(1920.f, 1080.f);
            io.DeltaTime = 1.f / 60.f;
            ImGui::NewFrame();
            ImGui::SetNextWindowPos(ImVec2(80, 80), ImGuiCond_Always);
            ImGui::SetNextWindowSize(ImVec2(io.DisplaySize.x - 160, io.DisplaySize.y - 160),
                                     ImGuiCond_Always);
            ImGui::Begin("Gravity Rush 2 - Xbox Dev Mode", nullptr,
                         ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoResize);
            ImGui::TextWrapped("%s", status.c_str());
            if (!selected.empty()) {
                ImGui::TextWrapped("Folder: %s", selected.string().c_str());
            }
            ImGui::Separator();
            ImGui::Text("Controls:");
            if (game) {
                ImGui::TextColored(focus == 0 ? ImVec4(1.0f, 0.85f, 0.25f, 1.0f)
                                              : ImVec4(0.8f, 0.8f, 0.8f, 1.0f),
                                   "%s Launch Gravity Rush 2", focus == 0 ? ">" : " ");
                ImGui::TextColored(focus == 1 ? ImVec4(1.0f, 0.85f, 0.25f, 1.0f)
                                              : ImVec4(0.8f, 0.8f, 0.8f, 1.0f),
                                   "%s Choose another folder", focus == 1 ? ">" : " ");
            } else {
                ImGui::TextColored(ImVec4(1.0f, 0.85f, 0.25f, 1.0f),
                                   "> Browse folder (A)  /  Rescan USB drives (Y)");
            }
            ImGui::TextWrapped(
                "Up/Down: move focus   A: activate   Y: rescan USB   X: browse folder   "
                "Menu: launch   B: cancel picker");
            ImGui::End();
            ImGui::Render();
            ImGuiRelay::Capture(*ImGui::GetDrawData());

            if (!PumpConsoleEvents()) {
                break;
            }
        }
        if (pending && pending.Status() == AsyncStatus::Started) {
            pending.Cancel();
        }
    }
    ImGuiRelay::ResetSnapshots();
    if (launch && SessionRunning()) {
        if (!Renderer::EnsureSceneAttached()) {
            Blackbox::Milestone("D3D12 scene initialization failed before guest startup");
            return false;
        }
        Blackbox::Milestone("D3D12 scene initialized; validated dump handed to Core::Emulator::Run");
        if (!BootConsoleGame(*launch)) {
            Blackbox::Milestone("console emulator refused the selected dump before guest startup");
        }
    }
    return true;
}
} // namespace Gr2Port::Uwp
#endif
