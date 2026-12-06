// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <array>

#include "graphics/gr2port/scene.h"
#include "graphics/gr2port_d3d12/arena.h"
#include "graphics/gr2port_d3d12/command.h"
#include "graphics/gr2port_d3d12/pipeline.h"
#include "graphics/gr2port_d3d12/residency_context.h"

namespace Gr2Port::D3D12 {

struct CoreTargets;

class VegetationPass {
public:
    bool Start(CoreTargets& targets);
    void Stop();

    void RecordKernels(CommandList& list, const Scene::Header& header, u64 address, u32 slot);
    void RecordSurfaces(CommandList& list, const Scene::Header& header, const u8* data,
                        u64 address);
    void RecordShadow(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                      u32 cascade);

private:
    CoreTargets* t_ = nullptr;
    ArenaAllocation blades_{};
    ArenaAllocation grass_count_{};
    ResourcePtr grass_indirect_;
    D3D12_RESOURCE_STATES indirect_state_ = D3D12_RESOURCE_STATE_INDIRECT_ARGUMENT;
    std::array<UploadBuffer, FramesInFlight> reset_uploads_{};

    Pipeline grass_comp_{};
    Pipeline branch_comp_{};
    Pipeline grass_gfx_{};
    Pipeline branch_gfx_{};
    Pipeline leaf_gfx_{};
    Pipeline leaf_shadow_{};
};

} // namespace Gr2Port::D3D12
