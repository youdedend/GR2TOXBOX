#pragma once
#include "base.h"
#include "Windows.Foundation.h"
// The three types the Suspending handler walks: args -> operation -> deferral.
namespace winrt::Windows::ApplicationModel {
struct SuspendingDeferral : Windows::Foundation::IInspectable {
    void Complete() const;
};
struct SuspendingOperation : Windows::Foundation::IInspectable {
    SuspendingDeferral GetDeferral() const;
};
struct SuspendingEventArgs : Windows::Foundation::IInspectable {
    // Qualified, as C++/WinRT declares it: the property and the type share a name.
    winrt::Windows::ApplicationModel::SuspendingOperation SuspendingOperation() const;
};
} // namespace winrt::Windows::ApplicationModel
