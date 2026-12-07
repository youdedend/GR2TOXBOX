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

inline ConsoleTier DetectConsoleTier() noexcept {
#if defined(GR2_XBOX_UWP) || defined(_WIN32)
    GAMING_DEVICE_MODEL_INFORMATION info{};
    if (FAILED(GetGamingDeviceModelInformation(&info)) ||
        info.vendorId != GAMING_DEVICE_VENDOR_ID_MICROSOFT) {
        return ConsoleTier::DesktopOrUnknown;
    }
    // The device-id spellings are the SDK's; each one is guarded so a kit whose
    // header lacks a devkit id still compiles and reports the retail model.
    switch (info.deviceId) {
#ifdef GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S
    case GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S:
#endif
#ifdef GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S_DEVKIT
    case GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S_DEVKIT:
#endif
        return ConsoleTier::SeriesS;
#ifdef GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_X
    case GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_X:
#endif
#ifdef GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_X_DEVKIT
    case GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_X_DEVKIT:
#endif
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
