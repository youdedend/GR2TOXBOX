// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include "base.h"
namespace winrt {
struct auto_revoke_t {};
inline constexpr auto_revoke_t auto_revoke{};
} // namespace winrt
namespace winrt::Windows::UI::Core {
enum class CoreProcessEventsOption { ProcessAllIfPresent };
struct CoreDispatcher {
    void ProcessEvents(CoreProcessEventsOption) const;
};
struct CoreCursor {
    CoreCursor(std::nullptr_t) noexcept {}
};
// The controller's B button on Xbox is this event, not an input: an app that does
// not mark it Handled is closed by the shell (playbook landmine #28). The stub
// carries the real shape -- a projectable argument type, a GetForCurrentView that
// can answer null, and an event that is both subscribed and revoked with a token --
// because the negative fixture below relies on `Handled` being the only way to
// consume it.
struct BackRequestedEventArgs : Windows::Foundation::IInspectable {
    void Handled(bool) const;
    bool Handled() const;
};
struct SystemNavigationManager : Windows::Foundation::IInspectable {
    SystemNavigationManager() = default;
    SystemNavigationManager(std::nullptr_t) noexcept {}
    SystemNavigationManager& operator=(std::nullptr_t) noexcept { return *this; }
    explicit operator bool() const noexcept;
    static SystemNavigationManager GetForCurrentView();
    // Add and remove are const in the real projection: the wrapper is immutable and
    // the subscription lives behind the ABI pointer, which is why `const auto
    // navigation = ...` followed by a subscribe and a revoke compiles on the console.
    // The real event is
    //   TypedEventHandler<SystemNavigationManager, BackRequestedEventArgs>
    // -- the sender is the manager, not IInspectable. Carrying EventHandler<T> here
    // let a handler taking (IInspectable const&, ...) compile on the host and fail
    // on the Windows runner, so the stub spells the delegate the way the projection
    // does and its constructor checks the handler's signature.
    ::winrt::event_token BackRequested(
        const Windows::Foundation::TypedEventHandler<SystemNavigationManager, BackRequestedEventArgs>&) const;
    void BackRequested(const ::winrt::event_token&) const;
};
struct CoreWindow : Windows::Foundation::IInspectable {
    CoreWindow() = default;
    CoreWindow(std::nullptr_t) noexcept {}
    CoreWindow& operator=(std::nullptr_t) noexcept { return *this; }
    explicit operator bool() const noexcept;
    static CoreWindow GetForCurrentThread();
    CoreDispatcher Dispatcher() const;
    void PointerCursor(const CoreCursor&) const;
    void Activate() const;
    struct Revoker {};
    template <class F>
    Revoker Closed(winrt::auto_revoke_t, F) const {
        return {};
    }
};
} // namespace winrt::Windows::UI::Core
