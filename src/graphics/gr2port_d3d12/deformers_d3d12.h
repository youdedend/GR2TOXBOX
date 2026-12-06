// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include "graphics/gr2port/deformers.h"
#include "graphics/gr2port_d3d12/world_d3d12.h"

namespace Gr2Port::Deformers {
void SkinningTo(D3D12::CommandList& cmd, D3D12_RESOURCE_STATES state);
} // namespace Gr2Port::Deformers
