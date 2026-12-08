// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Dropped in from https://github.com/youdedend/xbox-uwp-playbook (templates/xbox_hardware_tier.h).
// The playbook marks these patterns as verified on Xbox Series X|S Dev Mode hardware.

#pragma once

#include <cstdint>

#if defined(GR2_XBOX_UWP) || defined(_WIN32)
#include <gamingdeviceinformation.h>
#endif

namespace xbox::hw {

enum class ConsoleTier {
    DesktopOrUnknown,
    XboxOne,
    SeriesS,
    SeriesX
};

enum class QualityPreset {
    Performance,
    Balanced,
    Quality
};

struct RenderPresetConfig {
    uint32_t internalWidth  = 1280;
    uint32_t internalHeight = 720;
    uint32_t targetFps      = 30;
    bool     enableFsr1     = true;
    bool     lighterTextures = false; // Recommended on Series S for heavy PS4 titles under 5,120 MiB
};

// Official Xbox Series X|S device IDs, spelled out as uint32_t.
//
// The SDK's own GAMING_DEVICE_DEVICE_ID_* constants are not present in every
// Windows SDK that can build this package, and the previous version of this
// function guarded each `case` label with `#ifdef`. On a SDK that omits them no
// case survived, every console fell into `default`, and the launcher reported
// and logged "Xbox One" on a Series S -- which is exactly what the hardware log
// shows. These values are fixed by the platform, so they are defined here and no
// longer depend on the header the build happens to use.
inline constexpr uint32_t kDeviceIdXboxSeriesS = 0x1D27FABB;
inline constexpr uint32_t kDeviceIdXboxSeriesSDevkit = 0x5AD61B3B;
inline constexpr uint32_t kDeviceIdXboxSeriesX = 0x2F7A32BD;
/// The second identifier in circulation for the same console.
///
/// The playbook's template (`templates/xbox_hardware_tier.h`, synced at 87802ee)
/// spells the Series X as `0x2F7A3DFF` and calls this one "legacy"; the hardware
/// log from this port and the SDK header both report `0x2F7A32BD`. Rather than
/// bet a console's model detection on which of the two a given OS build answers,
/// both are accepted: a build that knows only one reports "Xbox One" on the
/// other, which is exactly the bug the comment above records, one identifier
/// further along.
inline constexpr uint32_t kDeviceIdXboxSeriesXAlt = 0x2F7A3DFF;
inline constexpr uint32_t kDeviceIdXboxSeriesXDevkit = 0xDE8A5661;

inline ConsoleTier DetectConsoleTier() noexcept {
#if defined(GR2_XBOX_UWP) || defined(_WIN32)
    GAMING_DEVICE_MODEL_INFORMATION info{};
    if (FAILED(GetGamingDeviceModelInformation(&info)) ||
        info.vendorId != GAMING_DEVICE_VENDOR_ID_MICROSOFT) {
        return ConsoleTier::DesktopOrUnknown;
    }
    switch (static_cast<uint32_t>(info.deviceId)) {
    case kDeviceIdXboxSeriesS:
    case kDeviceIdXboxSeriesSDevkit:
        return ConsoleTier::SeriesS;
    case kDeviceIdXboxSeriesX:
    case kDeviceIdXboxSeriesXAlt:
    case kDeviceIdXboxSeriesXDevkit:
        return ConsoleTier::SeriesX;
    default:
        return ConsoleTier::XboxOne;
    }
#else
    return ConsoleTier::DesktopOrUnknown;
#endif
}

inline RenderPresetConfig GetDefaultPreset(ConsoleTier tier, QualityPreset preset) noexcept {
    if (tier == ConsoleTier::SeriesX) {
        switch (preset) {
        case QualityPreset::Performance: return {1920, 1080, 60, true,  false};
        case QualityPreset::Quality:     return {2560, 1440, 30, true,  false};
        case QualityPreset::Balanced:
        default:                         return {1920, 1080, 30, true,  false};
        }
    }
    // Xbox Series S (4 TFLOPS, 5,120 MiB UWP ceiling) & fallback
    switch (preset) {
    case QualityPreset::Performance: return {1280, 720,  60, true,  true};
    case QualityPreset::Quality:     return {1920, 1080, 30, false, false};
    case QualityPreset::Balanced:
    default:                         return {1280, 720,  30, true,  false};
    }
}

} // namespace xbox::hw
