// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The Xbox Series X|S entry point.
//
// A UWP application does not own its process. The shell starts it, hands it an
// `ICoreWindow` through the `IFrameworkView` contract, and drives the lifetime
// from the app model: there is no `main`, no `WinMain`, and no way to create the
// window yourself. The port therefore has two entry points that converge on one
// function:
//
//   * `WinMain` (desktop): SDL creates the window, and the emulator runs as it
//     always has.
//   * `IFrameworkView::Run` (console): the shell's core window is realised as a
//     swapchain (`CreateSwapChainForCoreWindow`, see device.cpp), and the
//     emulator runs on the view's thread until the window closes.
//
// Both call `Gr2Port::Uwp::RunGame`, so the game's start-up, the memory budget
// clamp and the chord layer cannot differ between the two packages.
//
// Why the console package needs the framework view at all: an Xbox title is a UWP
// app, so the swapchain must present to a CoreWindow rather than to an HWND
// (CreateSwapChainForHwnd fails with DXGI_ERROR_NOT_CURRENTLY_AVAILABLE on a
// console), and the app must declare an application type of "Game" in its
// manifest to be granted the 5 GiB pool rather than an app's.

#include "graphics/gr2port_d3d12/uwp/uwp_main.h"

#include <string>
#include <string_view>

#if defined(GR2_XBOX_UWP)

#include <winrt/Windows.ApplicationModel.Activation.h>
#include <winrt/Windows.ApplicationModel.Core.h>
// SuspendingEventArgs, SuspendingOperation and SuspendingDeferral.
#include <winrt/Windows.ApplicationModel.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Graphics.Display.h>
#include <winrt/Windows.UI.Core.h>
#include <winrt/Windows.UI.ViewManagement.h>
#include <winrt/base.h>

#include <cstdint>
#include <exception>
#include <memory>

#include "common/logging/log.h"
#include "core/uwp_memory.h"
#include "core/uwp_guest_arena.h"
#include "uwp/blackbox_log.h"
#include "uwp/xbox_session.h"

// The WindowsApp.lib entry point. A UWP app's /ENTRY is main() from the app
// model's stub, and the stub calls the Application singleton's factory, so this
// is a plain function that the XAML-less app model resolves rather than a
// decorated WinMain.
namespace {

constexpr std::wstring_view kManifestEntryPoint = L"GR2port.App";

void LogWinrtError(const char* stage, const winrt::hresult_error& error) noexcept {
    const std::int32_t hr = static_cast<std::int32_t>(error.code());
    try {
        const std::string msg = winrt::to_string(error.message());
        Gr2Port::Blackbox::RecordHresultException(stage, hr, msg.c_str());
    } catch (...) {
        Gr2Port::Blackbox::RecordHresultException(stage, hr, "<message conversion failed>");
    }
}

/// The one view the app has. The app model creates it through the factory below,
/// activates it, and then blocks in Run() until the window closes.
class GameView : public winrt::implements<GameView, winrt::Windows::ApplicationModel::Core::IFrameworkView> {
public:
    // IFrameworkView
    void Initialize(const winrt::Windows::ApplicationModel::Core::CoreApplicationView& view) {
        Gr2Port::Blackbox::Milestone("UWP GameView::Initialize entered");
        try {
            // Activated is how the console reports that the user came back from the
            // dashboard. The game has to re-activate the core window before it can
            // present again; the guest memory was never taken away, so nothing else
            // has to be rebuilt.
            view.Activated({this, &GameView::OnActivated});
            Gr2Port::Blackbox::Milestone("UWP GameView::Initialize subscribed to CoreApplicationView::Activated");
            // The process lifetime. Suspending is the console taking the app away --
            // the guide, a title switch, the system menu -- and it gives a few seconds
            // of work before the process is frozen. Resuming is the other half.
            winrt::Windows::ApplicationModel::Core::CoreApplication::Suspending(
                {this, &GameView::OnSuspending});
            winrt::Windows::ApplicationModel::Core::CoreApplication::Resuming(
                {this, &GameView::OnResuming});
            Gr2Port::Blackbox::Milestone("UWP GameView::Initialize subscribed to CoreApplication Suspending/Resuming");
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::Initialize", e);
            throw;
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("GameView::Initialize", e.what());
            throw;
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::Initialize", "unknown exception");
            throw;
        }
    }

    void SetWindow(const winrt::Windows::UI::Core::CoreWindow& window) {
        Gr2Port::Blackbox::Milestone("UWP GameView::SetWindow entered");
        window_ = window;

        // Landmine #28: on Xbox UWP the controller's B button is not an input --
        // it is `SystemNavigationManager::BackRequested`, and an app that does not
        // handle it is *closed* by the shell. The launcher's own B handling was
        // therefore never reached: pressing B on the Home screen exited the title,
        // which reads as a crash and, with the boot guard armed mid-boot, would
        // arm Safe Mode on the next launch.
        //
        // Marking the event handled is the whole fix. It is registered on the
        // window's thread (this runs from IFrameworkView::SetWindow, i.e. the ASTA
        // thread that owns the CoreWindow), because GetForCurrentView() resolves
        // against the calling thread's view and returns null on any other.
        //
        // Guarded separately: an OS build without the navigation manager must
        // still boot with a window and a swapchain.
        try {
            const auto navigation = winrt::Windows::UI::Core::SystemNavigationManager::GetForCurrentView();
            if (navigation) {
                back_revoked_ = navigation.BackRequested({this, &GameView::OnBackRequested});
                back_registered_ = true;
                Gr2Port::Blackbox::Milestone(
                    "UWP GameView::SetWindow registered SystemNavigationManager::BackRequested");
            } else {
                Gr2Port::Blackbox::Milestone(
                    "UWP GameView::SetWindow has no SystemNavigationManager for this view");
            }
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::SetWindow::BackRequested(non-fatal)", e);
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("GameView::SetWindow::BackRequested(non-fatal)",
                                               e.what());
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::SetWindow::BackRequested(non-fatal)",
                                               "unknown exception");
        }
        // On some Windows.Xbox OS builds PointerCursor(nullptr) throws because no
        // desktop mouse cursor resource exists; never abort boot on cursor hide.
        try {
            window_.PointerCursor(nullptr);
            Gr2Port::Blackbox::Milestone("UWP GameView::SetWindow PointerCursor(nullptr) complete");
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::SetWindow::PointerCursor(non-fatal)", e);
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("GameView::SetWindow::PointerCursor(non-fatal)", e.what());
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::SetWindow::PointerCursor(non-fatal)", "unknown exception");
        }

        // The console's display can change (HDR on and off, a different
        // resolution), and the swapchain has to follow it. Guard independently so
        // an unavailable display projection on Xbox never aborts view creation.
        try {
            const auto display = winrt::Windows::Graphics::Display::DisplayInformation::GetForCurrentView();
            if (display) {
                display.DpiChanged({this, &GameView::OnDpiChanged});
            }
            Gr2Port::Blackbox::Milestone("UWP GameView::SetWindow DisplayInformation ready");
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::SetWindow::DisplayInformation(non-fatal)", e);
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("GameView::SetWindow::DisplayInformation(non-fatal)", e.what());
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::SetWindow::DisplayInformation(non-fatal)", "unknown exception");
        }
        Gr2Port::Blackbox::Milestone("UWP GameView::SetWindow complete");
    }

    void Load(winrt::hstring entry_point) {
        // Nothing to load before the window exists: the emulator constructs its
        // device from the window, so the work belongs in Run().
        try {
            const std::string ep = winrt::to_string(entry_point);
            std::string note = "UWP GameView::Load entered entryPoint=";
            note += ep.empty() ? "<empty>" : ep;
            Gr2Port::Blackbox::Milestone(note.c_str());
        } catch (...) {
            Gr2Port::Blackbox::Milestone("UWP GameView::Load entered");
        }
    }

    void Run() {
        Gr2Port::Blackbox::Milestone("UWP GameView::Run entered");
        // RunGame blocks for the whole session: it drives the frame loop and
        // returns when the game exits or the window closes, at which point the
        // app model tears the view down through Uninitialize. Keep both
        // CoreWindow::Activate() and RunGame() inside the SEH + C++/WinRT guard.
        Gr2Port::Blackbox::RunGuarded([](void* raw_self) {
            auto* self = static_cast<GameView*>(raw_self);
            try {
                if (!self->window_) {
                    Gr2Port::Blackbox::Milestone("UWP GameView::Run aborted: CoreWindow is null");
                    return;
                }
                Gr2Port::Blackbox::Milestone("UWP GameView::Run activating CoreWindow");
                self->window_.Activate();
                Gr2Port::Blackbox::Milestone("UWP GameView::Run CoreWindow activated; entering RunGame");
                Gr2Port::Uwp::RunGame(winrt::get_abi(self->window_));
                Gr2Port::Blackbox::Milestone("UWP GameView::Run RunGame returned cleanly");
            } catch (const winrt::hresult_error& e) {
                LogWinrtError("GameView::Run", e);
            } catch (const std::exception& e) {
                Gr2Port::Blackbox::RecordException("GameView::Run", e.what());
            } catch (...) {
                Gr2Port::Blackbox::RecordException("GameView::Run", "unknown exception");
            }
        }, this);
        Gr2Port::Blackbox::Milestone("UWP GameView::Run exiting");
    }

    void Uninitialize() {
        Gr2Port::Blackbox::Milestone("UWP GameView::Uninitialize entered");
        try {
            // Drop the navigation subscription before the view is destroyed. The
            // shell owns the navigation manager, so a handler left registered is a
            // call into freed memory on the next B press -- during teardown, which
            // is exactly when the log would be least able to explain it.
            if (back_registered_) {
                back_registered_ = false;
                try {
                    const auto navigation =
                        winrt::Windows::UI::Core::SystemNavigationManager::GetForCurrentView();
                    if (navigation) {
                        navigation.BackRequested(back_revoked_);
                    }
                } catch (...) {
                    Gr2Port::Blackbox::Milestone(
                        "UWP GameView::Uninitialize could not drop BackRequested");
                }
            }
            Gr2Port::Uwp::Shutdown();
            window_ = nullptr;
            Gr2Port::Blackbox::Milestone("UWP GameView::Uninitialize complete");
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::Uninitialize", e);
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("GameView::Uninitialize", e.what());
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::Uninitialize", "unknown exception");
        }
    }

private:
    void OnSuspending(const winrt::Windows::Foundation::IInspectable&,
                      const winrt::Windows::ApplicationModel::SuspendingEventArgs& args) {
        Gr2Port::Blackbox::Milestone("UWP app model Suspending received");
        try {
            // The deferral is what buys the time: the console freezes the process when
            // it is completed, or when its deadline passes, whichever is first.
            const auto deferral = args.SuspendingOperation().GetDeferral();
            Gr2Port::Blackbox::Snapshot("suspend-deferral-acquired");
            try {
                Gr2Port::Uwp::Session::NotifySuspending();
            } catch (...) {
                Gr2Port::Blackbox::RecordException("GameView::OnSuspending::NotifySuspending",
                                                   "unknown exception");
            }
            Gr2Port::Blackbox::Milestone("suspend: completing deferral");
            deferral.Complete();
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::OnSuspending", e);
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("GameView::OnSuspending", e.what());
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::OnSuspending", "unknown exception");
        }
    }

    /// The console's back button, which is not an input (landmine #28).
    ///
    /// Every launcher screen draws its own "B goes back" affordance, and the game
    /// maps B itself; the shell's back request is never what the player meant, so
    /// it is always consumed. An unhandled one closes the whole app.
    // `EventHandler<BackRequestedEventArgs>`, not
    // `TypedEventHandler<SystemNavigationManager, ...>`: the sender really is
    // IInspectable here. The 26100 projection rejects a manager-typed first
    // parameter with "no viable conversion from 'const IInspectable' to
    // 'const SystemNavigationManager'", which is delegate contravariance and not
    // an overload choice.
    void OnBackRequested(const winrt::Windows::Foundation::IInspectable&,
                         const winrt::Windows::UI::Core::BackRequestedEventArgs& args) {
        try {
            args.Handled(true);
            Gr2Port::Blackbox::Milestone(
                "app model BackRequested: handled, so B cannot exit the app");
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::OnBackRequested", e);
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::OnBackRequested", "unknown exception");
        }
    }

    void OnResuming(const winrt::Windows::Foundation::IInspectable&,
                    const winrt::Windows::Foundation::IInspectable&) {
        Gr2Port::Blackbox::Milestone("UWP app model Resuming received");
        try {
            Gr2Port::Uwp::Session::NotifyResuming();
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::OnResuming", e);
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("GameView::OnResuming", e.what());
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::OnResuming", "unknown exception");
        }
    }

    void OnActivated(const winrt::Windows::ApplicationModel::Core::CoreApplicationView&,
                     const winrt::Windows::ApplicationModel::Activation::IActivatedEventArgs&) {
        Gr2Port::Blackbox::Milestone("UWP activation callback received; activating CoreWindow");
        try {
            if (window_) {
                window_.Activate();
                Gr2Port::Blackbox::Milestone("UWP OnActivated CoreWindow::Activate complete");
            } else {
                Gr2Port::Blackbox::Milestone("UWP OnActivated deferred: CoreWindow not set yet");
            }
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::OnActivated", e);
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("GameView::OnActivated", e.what());
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::OnActivated", "unknown exception");
        }
    }

    void OnDpiChanged(const winrt::Windows::Graphics::Display::DisplayInformation&,
                      const winrt::Windows::Foundation::IInspectable&) {
        Gr2Port::Blackbox::Milestone("UWP GameView::OnDpiChanged received");
        try {
            Gr2Port::Uwp::NotifyDisplayChanged();
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("GameView::OnDpiChanged", e);
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("GameView::OnDpiChanged", e.what());
        } catch (...) {
            Gr2Port::Blackbox::RecordException("GameView::OnDpiChanged", "unknown exception");
        }
    }

    winrt::Windows::UI::Core::CoreWindow window_{nullptr};
    /// The `BackRequested` subscription, kept so `Uninitialize` can drop it: the
    /// navigation manager outlives the view and holds this handler.
    // Root namespace: C++/WinRT declares event_token in `winrt`, not in
    // `winrt::Windows::Foundation` (the projection only spells it in signatures).
    winrt::event_token back_revoked_{};
    bool back_registered_ = false;
};

/// The view's factory: the app model asks for one of these and then for a view.
struct GameViewSource : winrt::implements<GameViewSource,
                                          winrt::Windows::ApplicationModel::Core::IFrameworkViewSource> {
    winrt::Windows::ApplicationModel::Core::IFrameworkView CreateView() {
        Gr2Port::Blackbox::Milestone("UWP GameViewSource::CreateView creating heap GameView");
        return winrt::make<GameView>();
    }
};

// The app-model entry point in Package.appxmanifest is GR2port.App. Its
// activation factory returns the same framework-view source used by wWinMain.
struct AppActivationFactory : winrt::implements<
                                 AppActivationFactory,
                                 winrt::Windows::Foundation::IActivationFactory> {
    winrt::Windows::Foundation::IInspectable ActivateInstance() {
        Gr2Port::Blackbox::Milestone(
            "UWP AppActivationFactory::ActivateInstance creating heap GameViewSource");
        return winrt::make<GameViewSource>();
    }
};

} // namespace

// This name is aliased by gr2port.def to the app-model export. Keep the runtime
// class check explicit so unrelated activations are not claimed by this module.
extern "C" std::int32_t __stdcall WINRT_GetActivationFactory(void* classId,
                                                              void** factory) noexcept try {
    if (!factory)
        return static_cast<std::int32_t>(0x80004003L); // E_POINTER
    *factory = nullptr;
    const std::wstring_view name{*reinterpret_cast<const winrt::hstring*>(&classId)};
    if (name != kManifestEntryPoint)
        return winrt::hresult_class_not_available(name).to_abi();
    Gr2Port::Blackbox::Milestone("UWP WINRT_GetActivationFactory matched GR2port.App");
    auto activation = winrt::make<AppActivationFactory>();
    *factory = winrt::detach_abi(activation);
    return 0;
} catch (const winrt::hresult_error& e) {
    LogWinrtError("WINRT_GetActivationFactory", e);
    return static_cast<std::int32_t>(e.code());
} catch (const std::exception& e) {
    Gr2Port::Blackbox::RecordException("WINRT_GetActivationFactory", e.what());
    return winrt::to_hresult();
} catch (...) {
    Gr2Port::Blackbox::RecordException("WINRT_GetActivationFactory", "unknown exception");
    return winrt::to_hresult();
}

/// The application's entry point. On a UWP app the linker resolves /ENTRY to the
/// app model's stub, which calls this.
// The parameter types are spelled out rather than HINSTANCE/PWSTR: neither is in
// the onecore surface this build compiles against, and the app model never passes
// anything the entry point reads. wWinMain's signature is what the linker looks
// for, and these are the same four types it declares (a handle, a handle, a wide
// string and an int).
int __stdcall wWinMain(void* /*hInstance*/, void* /*hPrevInstance*/,
                       wchar_t* /*commandLine*/, int /*showCommand*/) {
    const bool reserved = Core::Xbox::ReserveEarlyGuestArena();
    std::int32_t apartment_hr = 0;
    try {
        // CoreApplication::Run expects the process entry thread in MTA (matching
        // [MTAThread] / C++/WinRT's default init_apartment()); CoreApplication
        // creates and dispatches GameView on its ASTA UI thread.
        winrt::init_apartment();
    } catch (const winrt::hresult_error& e) {
        apartment_hr = static_cast<std::int32_t>(e.code());
    } catch (...) {
        apartment_hr = static_cast<std::int32_t>(0x80004005L);
    }
    Gr2Port::Blackbox::Initialize();
    Gr2Port::Blackbox::Milestone("UWP application entry reached; opening local diagnostics");
    if (apartment_hr != 0) {
        Gr2Port::Blackbox::RecordHresultException(
            "wWinMain::init_apartment(non-fatal)", apartment_hr,
            "continuing with existing thread apartment");
    }
    Gr2Port::Blackbox::RecordGuestArena(reinterpret_cast<void*>(Core::Xbox::EarlyGuestBase),
                                        Core::Xbox::EarlyGuestBytes, reserved);
    if (!reserved) {
        Gr2Port::Blackbox::Milestone("UWP wWinMain aborting: early guest arena reservation failed");
        return 1;
    }
    int exit_code = 0;
    Gr2Port::Blackbox::RunGuarded([](void* raw_exit_code) {
        auto* rc = static_cast<int*>(raw_exit_code);
        try {
            // Never pass a stack-constructed winrt::implements temporary to
            // CoreApplication::Run: COM Release() calls `delete this`, which
            // triggers STATUS_HEAP_CORRUPTION (__fastfail) on a stack address.
            Gr2Port::Blackbox::Milestone(
                "UWP wWinMain invoking CoreApplication::Run(winrt::make<GameViewSource>())");
            winrt::Windows::ApplicationModel::Core::CoreApplication::Run(
                winrt::make<GameViewSource>());
            Gr2Port::Blackbox::Milestone("UWP CoreApplication::Run returned cleanly");
        } catch (const winrt::hresult_error& e) {
            LogWinrtError("wWinMain::CoreApplication::Run", e);
            *rc = 1;
        } catch (const std::exception& e) {
            Gr2Port::Blackbox::RecordException("wWinMain::CoreApplication::Run", e.what());
            *rc = 1;
        } catch (...) {
            Gr2Port::Blackbox::RecordException("wWinMain::CoreApplication::Run", "unknown exception");
            *rc = 1;
        }
    }, &exit_code);
    return exit_code;
}

#else // GR2_XBOX_UWP

// The desktop package uses src/main.cpp. This file still compiles to nothing so a
// build that lists it unconditionally does not have to special-case it.
namespace {
[[maybe_unused]] constexpr int UwpMainDesktopStub = 0;
}

#endif // GR2_XBOX_UWP
