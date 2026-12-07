#pragma once
#include "base.h"
#include "Windows.Foundation.h"
#include "Windows.Storage.h"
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

// Package is how the launcher finds the files it ships with: InstalledLocation()
// is the read-only install directory, i.e. where Assets\ lives. Declared here so
// the Linux syntax check still type-checks the call rather than needing an #ifdef.
struct Package {
    static Package Current();
    winrt::Windows::Storage::StorageFolder InstalledLocation() const;
};
} // namespace winrt::Windows::ApplicationModel
