// SPDX-License-Identifier: GPL-2.0-or-later
//
// The handoff between the shader-preparation worker and the launcher's frame
// loop, as a value that can be driven without a device, a window or a thread.
//
// This exists because of a real hang (build 59d5a70, Series S). Attaching the
// scene creates 185 pipeline states on a worker thread, and the launcher
// presented a progress banner until it was done. The loop's exit test was
//
//     if (state != Working && state != Ready) break;
//
// and the worker publishes exactly two results that matter: `Ready` when it has
// finished, `Failed` when it could not. `Ready` is not a reason to keep waiting,
// so the loop never exited: it spun on `Ready` for five minutes, presenting the
// same "Preparing shaders" banner, until the console suspended the app. The
// scene was ready the whole time.
//
// The rule is small and has one right answer, so it lives here where a host test
// can pin it rather than inside the WinRT launcher where only a console can
// reach it.

#pragma once

#include <cstddef>

#include "graphics/gr2port_d3d12/presenter.h"

namespace Gr2Port::Attach {

/// What the frame loop should do with the state it just read.
enum class AttachStep {
    /// Present another progress frame and poll again.
    KeepPresenting,
    /// The worker finished: publish the scene and hand off to the guest.
    Finish,
    /// Attaching failed; report it and do not start the guest.
    Abort,
};

/// The progress meter the banner shows.
///
/// Its own type because the arithmetic is the other half of the bug: the banner
/// showed a raw counter, and the one number a player reads -- how far along this
/// is -- has to be clamped, because the pipeline counter is process-wide and can
/// already hold more than the shader count (`startup_pso_count=1` is created
/// before the worker starts). A percent above 100 is not a rounding detail on a
/// screen someone is waiting on.
struct ShaderProgress {
    int completed = 0;
    int total = 0;

    /// 0..100, or -1 when the build has no shader count to divide by (the
    /// desktop build defines one; a check build may not).
    [[nodiscard]] int Percent() const noexcept {
        if (total <= 0) {
            return -1;
        }
        int done = completed;
        if (done < 0) {
            done = 0;
        }
        if (done > total) {
            done = total;
        }
        return static_cast<int>((static_cast<long long>(done) * 100) / total);
    }

    /// The count as it is safe to print: never more than the total, never
    /// negative.
    [[nodiscard]] int ClampedCompleted() const noexcept {
        if (completed < 0) {
            return 0;
        }
        return completed > total && total > 0 ? total : completed;
    }

    [[nodiscard]] bool Complete() const noexcept { return total > 0 && completed >= total; }
};

/// The one decision the loop makes, every frame.
[[nodiscard]] constexpr AttachStep ClassifyAttachState(
    Renderer::SceneAttachmentState state) noexcept {
    switch (state) {
    case Renderer::SceneAttachmentState::Working:
        // Still creating pipelines: keep the banner up and keep presenting.
        return AttachStep::KeepPresenting;
    case Renderer::SceneAttachmentState::Ready:
        // The worker has finished. Presenting again would be waiting for a state
        // that has already arrived -- the five-minute hang.
        return AttachStep::Finish;
    case Renderer::SceneAttachmentState::Complete:
        // Already published by an earlier call; nothing left to do.
        return AttachStep::Finish;
    case Renderer::SceneAttachmentState::Failed:
    case Renderer::SceneAttachmentState::Idle:
        // Idle means the worker never started, which is a failure from the
        // caller's point of view: there is nothing to wait for.
        return AttachStep::Abort;
    }
    return AttachStep::Abort;
}

/// A frame budget. The loop presents one frame per step and then sleeps for the
/// remainder of the period, so the banner advances at the display's rate instead
/// of pinning the ASTA thread.
inline constexpr int kAttachFramePeriodMs = 16;

} // namespace Gr2Port::Attach
