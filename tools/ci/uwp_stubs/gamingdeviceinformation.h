// SPDX-License-Identifier: GPL-2.0-or-later
// The console-model query, as the SDK declares it. GetGamingDeviceModelInformation is
// the call xbox_hardware_tier.h makes; only the ids that header names are listed.
//
// The device ids here are the values the platform actually reports, not stand-ins.
// An earlier version of this stub invented small sequential values, and the model
// check was only ever compiled against them -- so a header that compared against
// the SDK's own spellings looked correct here while a real Series S failed to
// match any case and reported itself as an Xbox One. A stub for a platform
// constant has to carry the platform's value or it hides the bug.
//
// The Xbox One family is deliberately absent: this port only distinguishes
// Series S from Series X, everything else falls through to XboxOne, and inventing
// ids for a console we do not have hardware values for would repeat the mistake
// in the other direction.
#pragma once
#include "windows.h"
enum GAMING_DEVICE_VENDOR_ID {
    GAMING_DEVICE_VENDOR_ID_NONE = 0x0000,
    GAMING_DEVICE_VENDOR_ID_MICROSOFT = 0x1414,
};
enum GAMING_DEVICE_DEVICE_ID {
    GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S = 0x1D27FABB,
    GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S_DEVKIT = 0x5AD61B3B,
    GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_X = 0x2F7A32BD,
    GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_X_DEVKIT = 0xDE8A5661,
};
struct GAMING_DEVICE_MODEL_INFORMATION {
    GAMING_DEVICE_VENDOR_ID vendorId;
    GAMING_DEVICE_DEVICE_ID deviceId;
};
// The SDK declares this as an unadorned Win32 export (C linkage from C++).
extern "C" HRESULT GetGamingDeviceModelInformation(GAMING_DEVICE_MODEL_INFORMATION* information);
