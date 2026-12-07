// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Locks down the stick shaping in xbox_gamepad_feel.h, which the SDL pad shim
// applies to both sticks before anything else sees them.
//
// The properties that matter on a console are the ones that are invisible on a
// build host: a stick resting inside the deadzone must read exactly zero (or the
// camera creeps), a stick at full deflection must still read full (or the game
// never runs at top speed), the deadzone must be round (or diagonals snap to an
// axis), and the transition out of the deadzone must start at zero rather than
// jumping to the deadzone's radius.
//
//   c++ -std=c++23 -Isrc -DGR2_GAMEPAD_FEEL_SELFTEST
//       src/tests/xbox_gamepad_feel_test.cpp -o feel && ./feel

#include <cmath>
#include <cstdio>

#include "uwp/xbox_gamepad_feel.h"

namespace {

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

using xbox::input::ApplyRadialDeadZone;
using xbox::input::Stick2D;

bool Near(float a, float b, float tolerance = 1e-4f) {
    return std::fabs(a - b) <= tolerance;
}

float Magnitude(const Stick2D& v) {
    return std::sqrt(v.x * v.x + v.y * v.y);
}

void TestRestIsZero() {
    CHECK(ApplyRadialDeadZone(0.0f, 0.0f).x == 0.0f);
    CHECK(ApplyRadialDeadZone(0.0f, 0.0f).y == 0.0f);
    // A worn stick never reports exactly zero, and a pad resting on a table
    // reports a little of everything. All of it is inside the deadzone.
    CHECK(ApplyRadialDeadZone(0.05f, -0.04f).x == 0.0f);
    CHECK(ApplyRadialDeadZone(0.05f, -0.04f).y == 0.0f);
    // A diagonal whose components are both small is still a small deflection:
    // 0.09 x 0.09 is 0.127 from centre, inside the 0.14 radius.
    CHECK(ApplyRadialDeadZone(0.09f, 0.09f).x == 0.0f);
    CHECK(ApplyRadialDeadZone(0.09f, 0.09f).y == 0.0f);
}

void TestFullDeflectionIsFull() {
    const Stick2D right = ApplyRadialDeadZone(1.0f, 0.0f);
    CHECK(Near(right.x, 1.0f));
    CHECK(Near(right.y, 0.0f));
    const Stick2D up = ApplyRadialDeadZone(0.0f, -1.0f);
    CHECK(Near(up.x, 0.0f));
    CHECK(Near(up.y, -1.0f));
    // A stick pushed into its corner reports more than 1 on both axes, which is
    // outside the circle the output lives in: the result is a unit vector along
    // the same diagonal, so a diagonal run is no faster than a straight one.
    const Stick2D corner = ApplyRadialDeadZone(1.0f, 1.0f);
    CHECK(Near(Magnitude(corner), 1.0f, 1e-3f));
    CHECK(Near(corner.x, corner.y, 1e-4f));
    // An axis at full deflection is not shortened by the other axis resting off
    // centre: this is what an axial deadzone gets wrong. The 0.96 outer radius
    // leaves a fraction of a percent at the very end, which is the intended
    // "full output slightly before the physical stop".
    const Stick2D off_axis = ApplyRadialDeadZone(1.0f, 0.10f);
    CHECK(off_axis.x > 0.99f);
    CHECK(off_axis.x <= 1.0f);
}

void TestDeadzoneIsRound() {
    // Every direction just outside the radius produces the same magnitude. An
    // axial deadzone would let the cardinal directions through and zero the
    // diagonals.
    const float radius = 0.16f;
    const float expected = Magnitude(ApplyRadialDeadZone(radius, 0.0f));
    CHECK(expected > 0.0f);
    for (int i = 1; i < 16; ++i) {
        const float angle = static_cast<float>(i) * 3.14159265f / 8.0f;
        const Stick2D v =
            ApplyRadialDeadZone(std::cos(angle) * radius, std::sin(angle) * radius);
        CHECK(Near(Magnitude(v), expected, 1e-4f));
    }
}

void TestNoJumpAtTheEdge() {
    // Just outside the deadzone the output is near zero, not near the deadzone's
    // radius. The curve also keeps small deflections small.
    const Stick2D just_outside = ApplyRadialDeadZone(0.145f, 0.0f);
    CHECK(just_outside.x > 0.0f);
    CHECK(just_outside.x < 0.01f);
    const Stick2D quarter = ApplyRadialDeadZone(0.25f, 0.0f);
    const Stick2D half = ApplyRadialDeadZone(0.55f, 0.0f);
    CHECK(quarter.x < half.x);
    CHECK(half.x < 0.55f);
}

void TestDirectionIsPreserved() {
    const float x = 0.4f, y = -0.3f;
    const Stick2D v = ApplyRadialDeadZone(x, y);
    // Same direction: the cross product is zero and the dot product positive.
    CHECK(Near(v.x * y - v.y * x, 0.0f, 1e-5f));
    CHECK(v.x * x + v.y * y > 0.0f);
}

void TestMonotonic() {
    float previous = 0.0f;
    for (int i = 0; i <= 100; ++i) {
        const float raw = static_cast<float>(i) / 100.0f;
        const float shaped = ApplyRadialDeadZone(raw, 0.0f).x;
        CHECK(shaped >= previous - 1e-6f);
        CHECK(shaped >= 0.0f);
        CHECK(shaped <= 1.0f);
        previous = shaped;
    }
}

void TestDegenerateParameters() {
    // An outer radius at or below the inner one cannot be normalised; the
    // helper must return zero rather than divide by zero.
    const Stick2D v = ApplyRadialDeadZone(0.8f, 0.0f, 0.5f, 0.5f, 1.6f);
    CHECK(v.x == 0.0f);
    CHECK(v.y == 0.0f);
    const Stick2D w = ApplyRadialDeadZone(0.8f, 0.0f, 0.5f, 0.2f, 1.6f);
    CHECK(w.x == 0.0f);
    CHECK(w.y == 0.0f);
}

void TestHapticScaling() {
    xbox::input::HapticMotors motors;
    motors.leftMotor = 0.5f;
    motors.rightMotor = 1.0f;
    motors.leftTrigger = 0.25f;
    motors.rightTrigger = 0.75f;
    const auto half = motors.Scaled(0.5f);
    CHECK(Near(half.leftMotor, 0.25f));
    CHECK(Near(half.rightMotor, 0.5f));
    CHECK(Near(half.leftTrigger, 0.125f));
    CHECK(Near(half.rightTrigger, 0.375f));
    // Out-of-range strength and motor values are clamped, not extrapolated.
    const auto over = motors.Scaled(4.0f);
    CHECK(Near(over.rightMotor, 1.0f));
    const auto under = motors.Scaled(-1.0f);
    CHECK(Near(under.leftMotor, 0.0f));
}

} // namespace

int main() {
    TestRestIsZero();
    TestFullDeflectionIsFull();
    TestDeadzoneIsRound();
    TestNoJumpAtTheEdge();
    TestDirectionIsPreserved();
    TestMonotonic();
    TestDegenerateParameters();
    TestHapticScaling();

    if (g_failures != 0) {
        std::fprintf(stderr, "gamepad feel: %d checks, %d failure(s)\n", g_checks, g_failures);
        return 1;
    }
    std::printf("gamepad feel: %d checks, 0 failure(s)\n", g_checks);
    return 0;
}
