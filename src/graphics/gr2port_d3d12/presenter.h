// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once

#include <string>

namespace Gr2Port::Renderer {
// UWP calls Initialize/Tick only on the CoreWindow thread. Desktop Start owns
// a render worker. Shutdown joins it before releasing queue-owned resources.
bool Initialize(void* core_window);
bool EnsureSceneAttached();

/// Scene attachment as a pollable job, so the caller's frame loop keeps running
/// while the pipelines are created. Begin does the cheap part and starts a
/// worker; the caller presents while Progress() reports Working; Finish publishes
/// the scene. EnsureSceneAttached() is the same thing done in one blocking call.
enum class SceneAttachmentState { Idle, Working, Ready, Complete, Failed };
bool BeginSceneAttachment();
SceneAttachmentState SceneAttachmentProgress(int* created, int* total);
bool FinishSceneAttachment();

bool Tick();
void RequestResize();
void Shutdown();

/// The PLM `Suspending` half of landmine #41: `IDXGIDevice3::Trim()` on the live
/// device, called *before* the suspend deferral is completed.
///
/// Cheap, non-blocking and safe with no device: suspending before the first frame
/// is something the shell does to a title that is still starting, and a suspend
/// handler that faults on a null device turns a normal Guide press into a crash.
void TrimForSuspend();

/// The device's adapter name, which is what the Debug page prints beside "D3D12
/// adapter". On the console this is the SraKmd UMD's own string (`SraKmd_arden`),
/// not a marketing name, and it is the one fact that tells a support thread which
/// driver the frame that failed was actually on.
///
/// Empty before Initialize, and on a build or a device where DXGI gave no
/// description. The launcher draws "unavailable" for empty rather than inventing
/// one.
std::string AdapterName();

/// Whether the output the swapchain was created for is HDR-capable. The Options
/// tab uses this to decide whether to offer the HDR row at all: a panel that
/// reports no HDR must not present the player with a switch that does nothing.
bool HdrSupported();

/// Pipelines created this session, and how many the scene needs. The same
/// numbers SceneAttachmentProgress reports, available after the attach has
/// finished -- the launcher's Debug page reads them every frame.
void PipelineCounts(int* created, int* total);
}
