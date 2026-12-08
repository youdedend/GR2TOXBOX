// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>

#if !defined(_MSC_VER) && !defined(__stdcall)
#define __stdcall
#endif

namespace winrt {
struct hresult {
    std::int32_t value{};
    constexpr hresult(std::int32_t v = 0) noexcept : value(v) {}
    constexpr operator std::int32_t() const noexcept { return value; }
};

struct hstring {
    hstring() = default;
    hstring(const wchar_t*) noexcept;
    const wchar_t* c_str() const noexcept;
    operator std::wstring_view() const noexcept;
};

struct hresult_error {
    hresult code() const noexcept;
    hstring message() const noexcept;
};

struct hresult_class_not_available : hresult_error {
    explicit hresult_class_not_available(std::wstring_view) noexcept;
    hresult to_abi() const noexcept;
};

hresult to_hresult() noexcept;
std::string to_string(std::wstring_view);

enum class apartment_type { multi_threaded, single_threaded };
void init_apartment(apartment_type = apartment_type::multi_threaded);

template <class T>
void* get_abi(const T&) noexcept {
    return nullptr;
}
template <class T>
void* detach_abi(T&) noexcept {
    return nullptr;
}

// winrt::event_token, not winrt::Windows::Foundation::event_token: C++/WinRT
// declares the token struct in the root `winrt` namespace (base.h), which is why
// the Windows SDK rejected `winrt::Windows::Foundation::event_token` in
// uwp_main.cpp -- this stub had it in the wrong namespace and the host check
// therefore agreed with the mistake. Foundation keeps an alias because the
// projection spells it in signatures.
struct event_token {
    std::int64_t value{};
};

namespace Windows::Foundation {
struct IInspectable {};
struct IActivationFactory : IInspectable {};
using event_token = ::winrt::event_token;
// EventHandler<T> is delegate<void(IInspectable const&, T const&)>, the shape of
// CoreApplication::Suspending and ::Resuming. The constructor checks the handler's
// signature, so a handler taking the wrong argument types fails here rather than on
// the Windows runner.
template <class TResult>
struct EventHandler {
    template <class O, class M>
    EventHandler(O*, M method) noexcept {
        void (O::*checked)(const IInspectable&, const TResult&) = method;
        (void)checked;
    }
};
template <class TSender, class TResult>
struct TypedEventHandler {
    template <class O, class M>
    TypedEventHandler(O*, M method) noexcept {
        void (O::*checked)(const TSender&, const TResult&) = method;
        (void)checked;
    }
};
} // namespace Windows::Foundation

namespace impl {
template <class D>
struct heap_implements final : D {
    using D::D;
    void use_make_function_to_create_this_object() override {}
};
} // namespace impl

// Mirrors C++/WinRT's pure-virtual heap guard: any direct stack construction
// (`GameViewSource{}`) fails compilation because `D` remains abstract until
// instantiated through `winrt::make<D>()`.
template <class D, class I0, class... Is>
struct implements {
    using default_interface_type = I0;

protected:
    implements() noexcept = default;
    virtual ~implements() = default;
    virtual void use_make_function_to_create_this_object() = 0;
};

template <class D, class... Args>
typename D::default_interface_type make(Args&&... args) {
    impl::heap_implements<D> probe(static_cast<Args&&>(args)...);
    (void)probe;
    return typename D::default_interface_type{};
}

namespace Windows::ApplicationModel::Activation {
struct IActivatedEventArgs : Windows::Foundation::IInspectable {};
} // namespace Windows::ApplicationModel::Activation

namespace Windows::ApplicationModel {
// Defined in Windows.ApplicationModel.h, which includes this header.
struct SuspendingEventArgs;
} // namespace Windows::ApplicationModel

namespace Windows::ApplicationModel::Core {
struct CoreApplicationView : Windows::Foundation::IInspectable {
    explicit operator bool() const noexcept;
    Windows::Foundation::event_token Activated(
        const Windows::Foundation::TypedEventHandler<
            CoreApplicationView,
            Windows::ApplicationModel::Activation::IActivatedEventArgs>&) const;
};
struct IFrameworkView : Windows::Foundation::IInspectable {};
struct IFrameworkViewSource : Windows::Foundation::IInspectable {};
struct CoreApplication {
    static CoreApplicationView MainView();
    static void Run(const IFrameworkViewSource&);
    static Windows::Foundation::event_token Suspending(
        const Windows::Foundation::EventHandler<Windows::ApplicationModel::SuspendingEventArgs>&);
    static Windows::Foundation::event_token Resuming(
        const Windows::Foundation::EventHandler<Windows::Foundation::IInspectable>&);
};
} // namespace Windows::ApplicationModel::Core

namespace Windows::Graphics::Display {
struct DisplayInformation : Windows::Foundation::IInspectable {
    static DisplayInformation GetForCurrentView();
    explicit operator bool() const;
    int ResolutionScale() const;
    Windows::Foundation::event_token DpiChanged(
        const Windows::Foundation::TypedEventHandler<DisplayInformation,
                                                     Windows::Foundation::IInspectable>&) const;
};
namespace Core {
struct HdmiDisplayMode {
    explicit operator bool() const;
    unsigned ResolutionWidthInRawPixels() const;
    unsigned ResolutionHeightInRawPixels() const;
};
struct HdmiDisplayInformation {
    static HdmiDisplayInformation GetForCurrentView();
    explicit operator bool() const;
    HdmiDisplayMode GetCurrentDisplayMode() const;
};
} // namespace Core
} // namespace Windows::Graphics::Display
} // namespace winrt
