// SPDX-License-Identifier: GPL-2.0-or-later
//
// Regression test for the five-minute hang on the Series S at build 59d5a70.
//
// The launcher presents a "Preparing shaders" frame while a worker creates the
// 185 D3D12 pipeline states. Its loop test was
//
//     if (state != Working && state != Ready) break;
//
// so when the worker published `Ready` -- the state that means "finished" -- the
// condition was false and the loop kept going. The boot log is the proof: the
// worker printed `scene renderers ready (all pipelines created)` at t=74953 ms
// and the next line is the console suspending the app at t=370734 ms, 295 seconds
// later, with the scene ready the whole time.
//
// The fix is a two-line classifier, which is exactly the kind of thing that
// regresses silently, so it is pinned here.

#include <cstdio>
#include <cstdlib>

#include "graphics/gr2port_d3d12/scene_attach.h"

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

using Gr2Port::Attach::AttachStep;
using Gr2Port::Attach::ClassifyAttachState;
using Gr2Port::Attach::ShaderProgress;
using Gr2Port::Renderer::SceneAttachmentState;

// ---------------------------------------------------------------------------
// The hang
// ---------------------------------------------------------------------------

void ReadyMeansFinishedNotKeepWaiting() {
    // The exact bug: the worker's "all pipelines created" state has to end the
    // wait loop. Treating it as a reason to keep presenting is the five minutes.
    CHECK(ClassifyAttachState(SceneAttachmentState::Ready) == AttachStep::Finish);

    // And the state only exists after the worker has really published it, so
    // Finish is the right answer for Complete too (an idempotent re-entry).
    CHECK(ClassifyAttachState(SceneAttachmentState::Complete) == AttachStep::Finish);
}

void WorkingKeepsPresenting() {
    // The one state that legitimately keeps the banner up.
    CHECK(ClassifyAttachState(SceneAttachmentState::Working) == AttachStep::KeepPresenting);
}

void FailuresAbortRatherThanLoop() {
    CHECK(ClassifyAttachState(SceneAttachmentState::Failed) == AttachStep::Abort);
    // Idle is "the worker never started". Waiting for a start that will not
    // happen is the same hang in a different state, so it aborts.
    CHECK(ClassifyAttachState(SceneAttachmentState::Idle) == AttachStep::Abort);
}

void EveryStateTerminates() {
    // No state anywhere may mean "keep presenting forever": at most one of the
    // five may ask for another frame, and it is the one the worker is still
    // running in.
    const SceneAttachmentState all[] = {
        SceneAttachmentState::Idle,     SceneAttachmentState::Working,
        SceneAttachmentState::Ready,    SceneAttachmentState::Complete,
        SceneAttachmentState::Failed,
    };
    int keep_presenting = 0;
    for (const auto state : all) {
        const AttachStep step = ClassifyAttachState(state);
        const bool terminal = step == AttachStep::Finish || step == AttachStep::Abort;
        CHECK(terminal || step == AttachStep::KeepPresenting);
        if (step == AttachStep::KeepPresenting) {
            ++keep_presenting;
            CHECK(state == SceneAttachmentState::Working);
        }
    }
    CHECK(keep_presenting == 1);
}

void TheLoopFromTheLogTerminates() {
    // Drive the real sequence the hardware produced: the worker runs for a while,
    // then publishes Ready. With the old test this loop needed the 295-second app
    // suspend to end; it has to end on its own here.
    const SceneAttachmentState sequence[] = {
        SceneAttachmentState::Working, SceneAttachmentState::Working,
        SceneAttachmentState::Working, SceneAttachmentState::Ready,
        // Anything after Ready must not be waited for either.
        SceneAttachmentState::Complete,
    };
    int frames = 0;
    bool finished = false;
    for (const auto state : sequence) {
        ++frames;
        const AttachStep step = ClassifyAttachState(state);
        if (step != AttachStep::KeepPresenting) {
            finished = step == AttachStep::Finish;
            break;
        }
        // A loop bound: the reported hang was 295 s at 16 ms a frame, which is
        // 18,437 frames of a scene that was already ready.
        CHECK(frames < 64);
    }
    CHECK(finished);
    CHECK(frames == 4); // three Working frames, then Ready ends it

    // The same sequence judged by the old rule, for the record. The old loop
    // broke only on a state that was neither Working nor Ready -- and Complete,
    // the one state that satisfies that, is published *inside*
    // FinishSceneAttachment(), which runs after the loop. So the states the loop
    // could observe were Working and Ready, and Ready never stopped it.
    const SceneAttachmentState observable_by_the_loop[] = {
        SceneAttachmentState::Working,
        SceneAttachmentState::Ready, // the worker finished; the old rule kept going
    };
    bool old_rule_stops = false;
    for (const auto state : observable_by_the_loop) {
        if (!(state == SceneAttachmentState::Working || state == SceneAttachmentState::Ready)) {
            old_rule_stops = true;
            break;
        }
    }
    CHECK(!old_rule_stops);

    // The new rule ends on exactly that sequence, which is the whole fix.
    bool new_rule_stops = false;
    for (const auto state : observable_by_the_loop) {
        if (ClassifyAttachState(state) != AttachStep::KeepPresenting) {
            new_rule_stops = true;
            break;
        }
    }
    CHECK(new_rule_stops);
}

// ---------------------------------------------------------------------------
// The meter
// ---------------------------------------------------------------------------

void PercentIsClampedAndExact() {
    CHECK((ShaderProgress{42, 185}.Percent() == 22)); // 22.7% truncates to 22
    CHECK((ShaderProgress{0, 185}.Percent() == 0));
    CHECK((ShaderProgress{185, 185}.Percent() == 100));
    CHECK((ShaderProgress{185, 185}.Complete()));
    CHECK((ShaderProgress{184, 185}.Percent() < 100));
}

void OverCountingDoesNotShowMoreThanAllOfThem() {
    // The counter is process-wide: one pipeline exists before the worker starts
    // (the boot log's startup_pso_count=1), and the worker's own count includes
    // it, so completed can meet or pass total without anything being wrong.
    const ShaderProgress over{186, 185};
    CHECK(over.Percent() == 100);
    CHECK(over.ClampedCompleted() == 185);
    CHECK(over.Complete());
    CHECK((ShaderProgress{900, 185}.Percent() == 100));
    // A negative reading (an int that wrapped, a driver that miscounted) is shown
    // as zero rather than as a negative bar.
    CHECK((ShaderProgress{-4, 185}.Percent() == 0));
    CHECK((ShaderProgress{-4, 185}.ClampedCompleted() == 0));
}

void NoTotalMeansNoPercent() {
    // A build without GR2_COMPILED_SHADER_COUNT has nothing to divide by. The
    // banner shows a count and a pulse rather than dividing by zero.
    CHECK((ShaderProgress{42, 0}.Percent() == -1));
    CHECK(!(ShaderProgress{42, 0}.Complete()));
    CHECK((ShaderProgress{42, 0}.ClampedCompleted() == 42));
    CHECK((ShaderProgress{42, -7}.Percent() == -1));
}

void TheFramePeriodIsAFrame() {
    // 16 ms: fast enough that the bar moves, slow enough not to pin one ASTA core
    // for the minute the pipelines take.
    CHECK(Gr2Port::Attach::kAttachFramePeriodMs == 16);
}

} // namespace

int main() {
    std::printf("Scene-attach handoff tests (the five-minute 'Preparing shaders' hang)\n");
    ReadyMeansFinishedNotKeepWaiting();
    WorkingKeepsPresenting();
    FailuresAbortRatherThanLoop();
    EveryStateTerminates();
    TheLoopFromTheLogTerminates();
    PercentIsClampedAndExact();
    OverCountingDoesNotShowMoreThanAllOfThem();
    NoTotalMeansNoPercent();
    TheFramePeriodIsAFrame();
    std::printf("%d checks, %d failure(s)\n", g_checks, g_failures);
    return g_failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
