// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The console session's lifecycle, in one place: the crash-loop guard, the app
// model's suspend/resume, and the controller-disconnect auto-pause.
//
// Three threads touch this:
//   * the app model's thread, which raises Suspending and Resuming;
//   * the CoreWindow thread, which pumps one frame at a time (PumpConsoleEvents);
//   * the present thread, which draws the overlay's ImGui layer.
// Everything shared between them is an atomic or taken under the session mutex.

#pragma once

#include <string>

namespace Gr2Port::Uwp::Session {

/// Records where the crash-loop flag lives (LocalState). Call once, before any
/// other function here.
void SetLocalState(const std::wstring& local_state);

/// True when the previous launch armed the guard and never reached 15 seconds
/// of presented frames. The launcher answers that with Safe Mode.
bool PreviousLaunchCrashed();

/// Arms the guard. Call immediately before the guest boots.
void ArmBootGuard(const char* stage);

/// The session ended without a fault (the window closed, or the guest refused to
/// start): the flag is not evidence of a crash, so it is removed.
void DisarmBootGuard();

/// One presented frame. The guard disarms itself once the guest has been up for
/// 15 seconds.
void TickHealthyFrame();

// Latest process-wide pressure sample for render-thread cache reclamation.
bool UnderMemoryPressure();

/// The app model's Suspending handler, on its own thread: zeroes the rumble,
/// stops the audio engine and pauses the guest so its clock does not jump when
/// the process is frozen. The caller completes the deferral afterwards.
void NotifySuspending();

/// The app model's Resuming handler: restarts the audio engine. The guest stays
/// paused until the player presses A.
void NotifyResuming();

/// Once per frame on the CoreWindow thread. Pauses the guest when the pad goes
/// away and resumes it when the player presses A after it came back.
void Update();

/// "Xbox Series S", "Xbox Series X", ... for the launcher and the boot log.
const char* ConsoleTierName();

/// The preset the detected console would default to, as one line for the log.
std::string RecommendedPresetLine();

} // namespace Gr2Port::Uwp::Session
