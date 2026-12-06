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
