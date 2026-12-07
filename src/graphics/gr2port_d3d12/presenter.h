// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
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
}
