// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The launcher's button edges, driven directly (playbook landmine #53).
//
// Both cases below are real double-fires from this launcher: `A` opening the USB
// browser and confirming the first row of it on the next frame, and `B` inside
// Debug popping back to the browser and then popping the browser's folder in the
// same frame. Neither needs a window, a pad or a console to reproduce once the
// edge logic is a value rather than a function-local static.

#include <cstdio>

#include "uwp/xbox_input_latch.h"

namespace {

#define EXPECT(cond, msg)                                                                          \
    do {                                                                                           \
        if (!(cond)) {                                                                             \
            std::fprintf(stderr, "FAIL [%s:%d]: %s\n", __FILE__, __LINE__, msg);                   \
            return 1;                                                                              \
        }                                                                                          \
    } while (0)

constexpr std::size_t kA = 0;
constexpr std::size_t kB = 1;

} // namespace

int main() {
    using Gr2Port::Uwp::Input::Latch;

    // --- a strict rising edge, not a level --------------------------------
    {
        Latch latch;
        latch.Begin();
        EXPECT(latch.Pressed(kA, false) == false, "a button that is up cannot be pressed");
        latch.Begin();
        EXPECT(latch.Pressed(kA, true), "the frame a button goes down is an edge");
        latch.Begin();
        EXPECT(latch.Pressed(kA, true) == false, "a held button is not a second press");
        latch.Begin();
        EXPECT(latch.Pressed(kA, true) == false, "and is still not one a frame later");
        latch.Begin();
        EXPECT(latch.Pressed(kA, false) == false, "release is not a press");
        latch.Begin();
        EXPECT(latch.Pressed(kA, true), "the next real press is an edge again");
    }

    // --- B that closes Debug must not also act on the page beneath --------
    //
    // The shipped bug: `Pop(nav)` ran on b_pressed, then the switch fell through
    // to the newly current screen with the *same* b_pressed still true.
    {
        Latch latch;
        latch.Begin();
        latch.Pressed(kB, false);
        latch.Begin();
        const bool b_pressed = latch.Pressed(kB, true); // closes Debug
        EXPECT(b_pressed, "B closing the debug page is an edge");
        latch.ConsumeFrame(); // the page was popped
        EXPECT(latch.Usable(b_pressed) == false,
               "the screen underneath must not see the press that closed Debug");
        latch.Begin();
        EXPECT(latch.Pressed(kB, true) == false, "B is still held, so it is not a new edge");
        latch.Begin();
        EXPECT(latch.Pressed(kB, false) == false, "release");
        latch.Begin();
        EXPECT(latch.Usable(latch.Pressed(kB, true)), "a fresh press works on the new screen");
    }

    // --- the transition flag is per frame, not sticky ---------------------
    {
        Latch latch;
        latch.Begin();
        latch.Pressed(kA, true);
        latch.ConsumeFrame();
        EXPECT(latch.FrameConsumed(), "the flag is set for the rest of the frame");
        latch.Begin();
        EXPECT(latch.FrameConsumed() == false, "the next frame starts unconsumed");
        EXPECT(latch.Usable(latch.Pressed(kA, false)) == false, "and with no edge to use");
    }

    // --- resync: coming back from a suspend is not a press ----------------
    //
    // A player holds A to dismiss the guide, the app resumes, and the resume card
    // says "Press A to continue" -- which a latched held button would instantly
    // satisfy, skipping the card before it was read.
    {
        Latch latch;
        const bool now[Latch::kButtons] = {true, false};
        latch.Resync(now, Latch::kButtons);
        latch.Begin();
        EXPECT(latch.Held(kA), "resync records that A is physically down");
        EXPECT(latch.Pressed(kA, true) == false, "but a held A is not an edge after a resync");
        latch.Begin();
        EXPECT(latch.Pressed(kA, false) == false, "release");
        latch.Begin();
        EXPECT(latch.Pressed(kA, true), "the player's next press is a real edge");
    }

    // --- clear: no state at all ------------------------------------------
    {
        Latch latch;
        latch.Begin();
        latch.Pressed(kA, true);
        latch.ConsumeFrame();
        latch.Clear();
        EXPECT(latch.Held(kA) == false, "clear forgets the held state");
        EXPECT(latch.FrameConsumed() == false, "clear forgets the consumed flag");
    }

    // --- an out-of-range index is inert, not a buffer overrun -------------
    {
        Latch latch;
        latch.Begin();
        EXPECT(latch.Pressed(Latch::kButtons, true) == false,
               "an index past the latch is reported as no edge");
        EXPECT(latch.Held(Latch::kButtons) == false, "and is not held");
        latch.Begin();
        EXPECT(latch.Pressed(kA, true), "and did not disturb the real latches");
    }

    {
        using Gr2Port::Uwp::Input::TabCooldown;
        using namespace std::chrono_literals;
        TabCooldown tabs;
        Latch latch;
        const auto now = TabCooldown::Clock::time_point{};
        const auto sample = [&](bool left, bool right, auto time) {
            latch.Begin();
            const bool lb = latch.Pressed(9, left);
            const bool rb = latch.Pressed(10, right);
            return tabs.Step(lb, rb, time);
        };
        EXPECT(sample(false, true, now) == 1, "RB advances one tab");
        EXPECT(sample(true, false, now + 149ms) == 0, "shared cooldown rejects LB");
        EXPECT(sample(true, false, now + 150ms) == 0, "rejected edges are not replayed");
        EXPECT(sample(false, false, now + 151ms) == 0, "release is not a step");
        EXPECT(sample(true, false, now + 152ms) == -1, "fresh LB moves one tab back");
        EXPECT(sample(false, false, now + 153ms) == 0, "release both shoulders");
        EXPECT(sample(true, true, now + 302ms) == 1, "simultaneous edges move only one tab");
    }

    std::printf("input latch: edge, per-frame consume, resync and clear tests passed\n");
    return 0;
}
