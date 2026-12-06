// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Remaining honest link adapters for shared capture.cpp. Mesh/texture hooks
// and residency live in their real backend implementation units.

#include <atomic>

#include "common/logging/log.h"
#include "graphics/gr2port/deformers.h"
#include "graphics/gr2port/upscaler.h"
#include "graphics/gr2port/meshes.h"
#include "graphics/gr2port/particles.h"
#include "graphics/gr2port/pipeline.h"
#include "graphics/gr2port/textures.h"

namespace Gr2Port {

// ---------------------------------------------------------------------------
// Pipeline builds
// ---------------------------------------------------------------------------
//
// D3D12 creates each pipeline state object on demand, at the first draw that needs
// it, so there is no build-ahead set. False is the documented answer for "nothing
// was waited for"; the caller then logs nothing, which is right.

bool WaitForPipelineBuilds() {
    return false;
}

BuildProgress PipelineBuildProgress() {
    return BuildProgress{};
}

namespace Upscaler {
Extent RenderSize(u32 width, u32 height) { return {width, height}; }
} // namespace Upscaler

} // namespace Gr2Port
