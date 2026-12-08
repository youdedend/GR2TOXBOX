// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The console-model check, compiled the way the console build compiles it.
//
// On the 4894f6a Series S run the launcher reported "Xbox One". Every `case` label
// in the switch was guarded by `#ifdef` on the SDK's own constant, the SDK in use
// did not define them, and every console therefore fell into `default`. The header
// was never compiled by a host check -- no test included it -- so nothing caught it
// before the hardware did.
//
// This test supplies its own GetGamingDeviceModelInformation, so the decision can
// be exercised with each console's real device id.

#include <cstdio>
#include <cstdlib>

#include "uwp/xbox_hardware_tier.h"

namespace {

// The stub declares the function; this test defines it. `g_model` is what the
// fake console reports.
GAMING_DEVICE_MODEL_INFORMATION g_model{};
HRESULT g_result = 0;

extern "C" HRESULT GetGamingDeviceModelInformation(GAMING_DEVICE_MODEL_INFORMATION* information) {
    if (g_result < 0) {
        return g_result;
    }
    if (information == nullptr) {
        return -1;
    }
    *information = g_model;
    return 0;
}

void Report(GAMING_DEVICE_VENDOR_ID vendor, GAMING_DEVICE_DEVICE_ID device, HRESULT hr = 0) {
    g_model.vendorId = vendor;
    g_model.deviceId = device;
    g_result = hr;
}

int g_checks = 0;
int g_failures = 0;

void Check(bool condition, const char* expression, int line) {
    ++g_checks;
    if (!condition) {
        std::fprintf(stderr, "FAIL line %d: %s\n", line, expression);
        ++g_failures;
    }
}

#define CHECK(expr) Check((expr), #expr, __LINE__)

using xbox::hw::ConsoleTier;
using xbox::hw::DetectConsoleTier;

void SeriesSIsRecognised() {
    // This is the exact failure: a Series S reporting 0x1D27FABB must not come
    // back as Xbox One.
    Report(GAMING_DEVICE_VENDOR_ID_MICROSOFT, GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S);
    CHECK(DetectConsoleTier() == ConsoleTier::SeriesS);
    CHECK(DetectConsoleTier() != ConsoleTier::XboxOne);

    Report(GAMING_DEVICE_VENDOR_ID_MICROSOFT, GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S_DEVKIT);
    CHECK(DetectConsoleTier() == ConsoleTier::SeriesS);
}

void SeriesXIsRecognised() {
    Report(GAMING_DEVICE_VENDOR_ID_MICROSOFT, GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_X);
    CHECK(DetectConsoleTier() == ConsoleTier::SeriesX);

    Report(GAMING_DEVICE_VENDOR_ID_MICROSOFT, GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_X_DEVKIT);
    CHECK(DetectConsoleTier() == ConsoleTier::SeriesX);

    // Both Series X identifiers are in circulation (the SDK's, which the stub
    // carries, and the one the playbook's template names). A build that matched
    // only one of them would report "Xbox One" on the other, so both are pinned.
    Report(GAMING_DEVICE_VENDOR_ID_MICROSOFT,
           static_cast<GAMING_DEVICE_DEVICE_ID>(xbox::hw::kDeviceIdXboxSeriesXAlt));
    CHECK(DetectConsoleTier() == ConsoleTier::SeriesX);
}

void UnknownModelFallsBackToXboxOne() {
    // An id this port does not know is an older console, not a Series S.
    Report(GAMING_DEVICE_VENDOR_ID_MICROSOFT, static_cast<GAMING_DEVICE_DEVICE_ID>(0));
    CHECK(DetectConsoleTier() == ConsoleTier::XboxOne);
}

void OtherVendorIsDesktop() {
    Report(GAMING_DEVICE_VENDOR_ID_NONE, GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S);
    CHECK(DetectConsoleTier() == ConsoleTier::DesktopOrUnknown);
}

void FailedQueryIsDesktop() {
    // A failed call must not be mistaken for a console: every tier below
    // SeriesS changes what the launcher recommends.
    Report(GAMING_DEVICE_VENDOR_ID_MICROSOFT, GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_S, -1);
    CHECK(DetectConsoleTier() == ConsoleTier::DesktopOrUnknown);
}

void ConstantsMatchThePlatform() {
    // The ids are spelled out in the header as uint32_t because the SDK does not
    // provide them everywhere. If they drifted from the platform's values the
    // switch above would silently stop matching, so pin them here too.
    CHECK(xbox::hw::kDeviceIdXboxSeriesS == 0x1D27FABB);
    CHECK(xbox::hw::kDeviceIdXboxSeriesSDevkit == 0x5AD61B3B);
    CHECK(xbox::hw::kDeviceIdXboxSeriesX == 0x2F7A32BD);
    CHECK(xbox::hw::kDeviceIdXboxSeriesXAlt == 0x2F7A3DFF);
    CHECK(xbox::hw::kDeviceIdXboxSeriesXDevkit == 0xDE8A5661);
    // The value the *platform* reports is what has to match a case label.
    CHECK(static_cast<std::uint32_t>(GAMING_DEVICE_DEVICE_ID_XBOX_SERIES_X) ==
          xbox::hw::kDeviceIdXboxSeriesX);
}

} // namespace

int main() {
    std::printf("Xbox hardware tier tests (the 'Xbox One' mis-detection)\n");
    SeriesSIsRecognised();
    SeriesXIsRecognised();
    UnknownModelFallsBackToXboxOne();
    OtherVendorIsDesktop();
    FailedQueryIsDesktop();
    ConstantsMatchThePlatform();
    std::printf("%d checks, %d failure(s)\n", g_checks, g_failures);
    return g_failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
