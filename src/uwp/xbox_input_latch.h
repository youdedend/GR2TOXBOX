// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Rising-edge button detection for the console launcher (playbook landmine #53).
//
// The bug this exists for: on a console, `A` is held for several frames -- the
// player presses it to open a dialog or a browser and does not let go until the
// next screen is already drawn -- so anything that reacts to "the button is down"
// fires again on the new screen. xemu-uwp hit exactly this, and the launcher here
// had the sibling of it: `B` inside Debug popped the page *and* the handler for
// the page underneath ran in the same frame, because both read the same
// `b_pressed`.
//
// Two rules, both implemented here so a host test drives them:
//
//   1. An edge is `now && !previous` -- a strict rising edge, per button, with the
//      previous state held by this object rather than by a function-local static.
//   2. A screen transition *consumes the rest of the frame*. `ConsumeFrame()`
//      makes every later edge read false until the next `Begin()`, so the screen
//      that was just opened cannot act on the press that opened it.

#pragma once

#include <array>
#include <cstddef>
#include <chrono>
#include <optional>

namespace Gr2Port::Uwp::Input {

/// One rising-edge latch per button, plus the frame's transition flag.
///
/// The button indices are the caller's; `kButtons` is the widest set any launcher
/// screen uses (the twelve face/shoulder/dpad buttons plus the four the debug
/// overlay reads).
class Latch {
public:
    static constexpr std::size_t kButtons = 16;

    /// Starts a frame. Clears the transition flag; keeps the held state, which is
    /// what makes an edge an edge.
    void Begin() noexcept { consumed_ = false; }

    /// Reports whether `index` rose on this frame and records the new state.
    ///
    /// Out-of-range indices return false rather than touching memory: a button
    /// enum that grew without `kButtons` keeping up is a programming error, not a
    /// reason to corrupt the latch.
    bool Pressed(std::size_t index, bool now) noexcept {
        if (index >= kButtons) {
            return false;
        }
        const bool rose = now && !held_[index];
        held_[index] = now;
        return rose;
    }

    /// The state the previous frame left for `index`.
    [[nodiscard]] bool Held(std::size_t index) const noexcept {
        return index < kButtons && held_[index];
    }

    /// A screen transition happened: nothing else may act on this frame's edges.
    void ConsumeFrame() noexcept { consumed_ = true; }

    /// True once a transition consumed this frame.
    [[nodiscard]] bool FrameConsumed() const noexcept { return consumed_; }

    /// The edge value a screen handler should use: the raw edge, suppressed once
    /// the frame has been consumed.
    [[nodiscard]] bool Usable(bool edge) const noexcept { return edge && !consumed_; }

    /// Re-seeds the latch from the pad's real state, so a button that is *already*
    /// down is not an edge on the next frame. Used when input resumes from a
    /// suspend or a controller reconnect, where the previous state is unknown and
    /// treating "down" as "just pressed" would dismiss the card the player is
    /// reading.
    void Resync(const bool* now, std::size_t count) noexcept {
        if (now == nullptr) {
            held_.fill(false);
            return;
        }
        for (std::size_t i = 0; i < kButtons; ++i) {
            held_[i] = i < count && now[i];
        }
    }

    /// Forgets every latch entirely: no button is held and no edge can fire until
    /// one is released and pressed again after a Resync.
    void Clear() noexcept {
        held_.fill(false);
        consumed_ = false;
    }

private:
    std::array<bool, kButtons> held_{};
    bool consumed_ = false;
};

// Filter rising edges only; a tap during the cooldown is discarded, not queued.
class TabCooldown {
public:
    using Clock = std::chrono::steady_clock;

    int Step(bool left, bool right, Clock::time_point now) noexcept {
        if ((!left && !right) || (next_ && now < *next_)) {
            return 0;
        }
        next_ = now + std::chrono::milliseconds{150};
        return right ? 1 : -1;
    }

private:
    std::optional<Clock::time_point> next_;
};

} // namespace Gr2Port::Uwp::Input
