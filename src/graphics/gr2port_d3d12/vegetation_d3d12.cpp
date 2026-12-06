// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include "graphics/gr2port_d3d12/vegetation_d3d12.h"

#include <cstring>

#include "branch_comp.h"
#include "branch_frag.h"
#include "branch_vert.h"
#include "graphics/gr2port_d3d12/deformers_d3d12.h"
#include "graphics/gr2port_d3d12/shader_batch_layout.h"
#include "graphics/gr2port_d3d12/world_d3d12.h"
#include "grass_comp.h"
#include "grass_frag.h"
#include "grass_vert.h"
#include "leaf_dom.h"
#include "leaf_frag.h"
#include "leaf_geom.h"
#include "leaf_hull.h"
#include "leaf_shadow_dom.h"
#include "leaf_shadow_geom.h"
#include "leaf_vert.h"
#include "shadow_alpha_frag.h"

namespace Gr2Port::D3D12 {

namespace {
constexpr auto Rest = static_cast<D3D12_RESOURCE_STATES>(
    D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE | D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
constexpr DXGI_FORMAT Surfaces[]{DXGI_FORMAT_R8G8B8A8_UNORM_SRGB, DXGI_FORMAT_R16G16_FLOAT,
                                 DXGI_FORMAT_R8G8B8A8_UNORM};

constexpr ShaderBatch::Ref ToBatchRef(CoreState::Ref r) {
    return {r.arena, r.offset};
}
} // namespace

bool VegetationPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;

    blades_ = c.arenas->Allocate(ArenaKind::Scratch, u64{Scene::MaxBlades} * Scene::BladeBytes);
    grass_count_ = c.arenas->Allocate(ArenaKind::Scratch, 16);
    if (!blades_.size || !grass_count_.size) {
        return false;
    }

    grass_indirect_ = c.allocator->CreateBuffer(16, D3D12_HEAP_TYPE_DEFAULT,
                                                D3D12_RESOURCE_FLAG_NONE,
                                                D3D12_RESOURCE_STATE_INDIRECT_ARGUMENT);
    if (!grass_indirect_) {
        return false;
    }
    indirect_state_ = D3D12_RESOURCE_STATE_INDIRECT_ARGUMENT;

    for (auto& up : reset_uploads_) {
        if (!up.Create(c, 16)) {
            return false;
        }
        const D3D12_DRAW_ARGUMENTS init{0, 1, 0, 0};
        std::memcpy(up.cpu, &init, sizeof(init));
    }

    auto* dev = c.device->device.Get();
    if (!CreateComputePipeline(dev, *c.root, Shaders::grass_comp_span, grass_comp_) ||
        !CreateComputePipeline(dev, *c.root, Shaders::branch_comp_span, branch_comp_)) {
        return false;
    }

    GraphicsPipelineDesc grass_desc{};
    grass_desc.vs = Shaders::grass_vert_span;
    grass_desc.ps = Shaders::grass_frag_span;
    grass_desc.color_formats = Surfaces;
    grass_desc.depth_format = DXGI_FORMAT_D32_FLOAT;
    grass_desc.cull = D3D12_CULL_MODE_NONE;
    grass_desc.front_counter_clockwise = true;
    grass_desc.depth_test = true;
    grass_desc.depth_write = true;
    grass_desc.depth_compare = D3D12_COMPARISON_FUNC_GREATER;
    if (!CreateGraphicsPipeline(dev, *c.root, grass_desc, grass_gfx_)) {
        return false;
    }

    GraphicsPipelineDesc branch_desc = grass_desc;
    branch_desc.vs = Shaders::branch_vert_span;
    branch_desc.ps = Shaders::branch_frag_span;
    if (!CreateGraphicsPipeline(dev, *c.root, branch_desc, branch_gfx_)) {
        return false;
    }

    GraphicsPipelineDesc leaf_desc = grass_desc;
    leaf_desc.vs = Shaders::leaf_vert_span;
    leaf_desc.hs = Shaders::leaf_hull_span;
    leaf_desc.ds = Shaders::leaf_dom_span;
    leaf_desc.gs = Shaders::leaf_geom_span;
    leaf_desc.ps = Shaders::leaf_frag_span;
    leaf_desc.topology = D3D12_PRIMITIVE_TOPOLOGY_TYPE_PATCH;
    leaf_desc.patch_control_points = 3;
    if (!CreateGraphicsPipeline(dev, *c.root, leaf_desc, leaf_gfx_)) {
        return false;
    }

    GraphicsPipelineDesc shadow_desc{};
    shadow_desc.vs = Shaders::leaf_vert_span;
    shadow_desc.hs = Shaders::leaf_hull_span;
    shadow_desc.ds = Shaders::leaf_shadow_dom_span;
    shadow_desc.gs = Shaders::leaf_shadow_geom_span;
    shadow_desc.ps = Shaders::shadow_alpha_frag_span;
    shadow_desc.depth_format = DXGI_FORMAT_D16_UNORM;
    shadow_desc.topology = D3D12_PRIMITIVE_TOPOLOGY_TYPE_PATCH;
    shadow_desc.patch_control_points = 3;
    shadow_desc.cull = D3D12_CULL_MODE_NONE;
    shadow_desc.front_counter_clockwise = true;
    shadow_desc.depth_test = true;
    shadow_desc.depth_write = true;
    shadow_desc.depth_compare = D3D12_COMPARISON_FUNC_LESS_EQUAL;
    shadow_desc.depth_bias = true;
    shadow_desc.depth_bias_constant = 2;
    shadow_desc.depth_bias_slope = 1.5f;
    return CreateGraphicsPipeline(dev, *c.root, shadow_desc, leaf_shadow_);
}

void VegetationPass::Stop() {
    for (auto& up : reset_uploads_) {
        up.Unmap();
        up.resource.Reset();
    }
    grass_indirect_.Reset();
    grass_comp_ = {};
    branch_comp_ = {};
    grass_gfx_ = {};
    branch_gfx_ = {};
    leaf_gfx_ = {};
    leaf_shadow_ = {};
    blades_ = {};
    grass_count_ = {};
    t_ = nullptr;
}

void VegetationPass::RecordKernels(CommandList& list, const Scene::Header& h, u64 address,
                                   u32 slot) {
    if (!t_ || (h.grass == 0 && h.branch_jobs == 0)) {
        return;
    }
    if (h.branch_jobs > Scene::MaxBranches || h.grass > Scene::MaxGrass ||
        h.branch_groups > 65535 || h.grass_groups > 65535) {
        return;
    }
    auto& t = *t_;
    t.Bind(list);

    const auto grid = ToBatchRef(CoreState::Unpack(Deformers::GridAddress()));
    const auto effectors = ToBatchRef(CoreState::Unpack(address + Scene::EffectorsOffset));

    if (h.branch_jobs != 0 && h.branch_groups != 0) {
        Deformers::SkinningTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        ShaderBatch::BranchSimulationRoot root{};
        root.jobs = ToBatchRef(CoreState::Unpack(address + Scene::BranchJobsOffset));
        root.effectors = effectors;
        root.grid = grid;
        std::memcpy(root.timing, &h.branch_timing, sizeof(root.timing));
        list.SetPipeline(branch_comp_);
        list.SetDrawConstants(&root, sizeof(root));
        list.Dispatch(h.branch_groups, h.branch_jobs, 1);
        t.Uav(list, t.context->arenas->Resource(ArenaKind::Skinning));
        Deformers::SkinningTo(list, Rest);
    }

    if (h.grass != 0 && h.grass_groups != 0) {
        auto* scratch = t.context->arenas->Resource(ArenaKind::Scratch);
        t.ScratchTo(list, D3D12_RESOURCE_STATE_COPY_DEST);
        list.list->CopyBufferRegion(scratch, grass_count_.ref.offset,
                                    reset_uploads_[slot % FramesInFlight].resource.Get(), 0, 16);
        t.ScratchTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);

        ShaderBatch::GrassSimulationRoot root{};
        root.grass = ToBatchRef(CoreState::Unpack(address + Scene::GrassOffset));
        root.blades = {blades_.ref.arena, blades_.ref.offset};
        root.effectors = effectors;
        root.grid = grid;
        root.count = {grass_count_.ref.arena, grass_count_.ref.offset};
        list.SetPipeline(grass_comp_);
        list.SetDrawConstants(&root, sizeof(root));
        list.Dispatch(h.grass_groups, h.grass, 1);
        t.Uav(list, scratch);

        t.ScratchTo(list, D3D12_RESOURCE_STATE_COPY_SOURCE);
        if (indirect_state_ != D3D12_RESOURCE_STATE_COPY_DEST) {
            list.Transition(grass_indirect_.Get(), indirect_state_, D3D12_RESOURCE_STATE_COPY_DEST);
            indirect_state_ = D3D12_RESOURCE_STATE_COPY_DEST;
        }
        list.list->CopyBufferRegion(grass_indirect_.Get(), 0, scratch, grass_count_.ref.offset, 16);
        list.Transition(grass_indirect_.Get(), D3D12_RESOURCE_STATE_COPY_DEST,
                        D3D12_RESOURCE_STATE_INDIRECT_ARGUMENT);
        indirect_state_ = D3D12_RESOURCE_STATE_INDIRECT_ARGUMENT;
        t.ScratchTo(list, Rest);
    }
}

void VegetationPass::RecordSurfaces(CommandList& list, const Scene::Header& h, const u8* data,
                                    u64 address) {
    if (!t_) {
        return;
    }
    if (h.grass != 0 && h.grass <= Scene::MaxGrass && h.grass_groups != 0) {
        ShaderBatch::GrassRoot root{};
        root.grass = ToBatchRef(CoreState::Unpack(address + Scene::GrassOffset));
        root.blades = {blades_.ref.arena, blades_.ref.offset};
        list.SetPipeline(grass_gfx_);
        list.SetDrawConstants(&root, sizeof(root));
        list.list->ExecuteIndirect(t_->context->root->draw_signature.Get(), 1,
                                   grass_indirect_.Get(), 0, nullptr, 0);
    }

    if (h.branches != 0 && h.branches <= Scene::MaxBranches) {
        list.SetPipeline(branch_gfx_);
        const auto branches = ToBatchRef(CoreState::Unpack(address + Scene::BranchesOffset));
        for (u32 i = 0; i < h.branches; ++i) {
            Scene::VertexCommand vcmd{};
            std::memcpy(&vcmd, data + Scene::BranchCommandsOffset + u64{i} * sizeof(vcmd),
                        sizeof(vcmd));
            if (vcmd.vertex_count == 0 || vcmd.instance_count == 0) {
                continue;
            }
            const ShaderBatch::BranchRoot root{branches, vcmd.first_instance};
            list.SetDrawConstants(&root, sizeof(root));
            list.list->DrawInstanced(vcmd.vertex_count, vcmd.instance_count, vcmd.first_vertex, 0);
        }
    }

    if (h.leaf_commands != 0 && h.leaf_commands <= Scene::MaxLeaves) {
        list.SetPipeline(leaf_gfx_);
        const auto leaves = ToBatchRef(CoreState::Unpack(address + Scene::LeavesOffset));
        const auto shadows = ToBatchRef(CoreState::Unpack(address + Scene::ShadowsOffset));
        for (u32 i = 0; i < h.leaf_commands; ++i) {
            Scene::VertexCommand vcmd{};
            std::memcpy(&vcmd, data + Scene::LeafCommandsOffset + u64{i} * sizeof(vcmd),
                        sizeof(vcmd));
            if (vcmd.vertex_count == 0 || vcmd.instance_count == 0) {
                continue;
            }
            const ShaderBatch::LeafRoot root{leaves, shadows, 0, vcmd.first_instance};
            list.SetDrawConstants(&root, sizeof(root));
            list.list->DrawInstanced(vcmd.vertex_count, vcmd.instance_count, vcmd.first_vertex, 0);
        }
    }
}

void VegetationPass::RecordShadow(CommandList& list, const Scene::Header& h, const u8* data,
                                  u64 address, u32 cascade) {
    if (!t_ || cascade >= Scene::Cascades) {
        return;
    }
    const u32 count = h.leaf_shadow_commands[cascade];
    if (count == 0 || count > Scene::MaxLeaves) {
        return;
    }
    list.SetPipeline(leaf_shadow_);
    const auto leaves = ToBatchRef(CoreState::Unpack(address + Scene::LeavesOffset));
    const auto shadows = ToBatchRef(CoreState::Unpack(address + Scene::ShadowsOffset));
    const u64 base = Scene::LeafShadowCommandsOffset +
                     u64{cascade} * Scene::MaxLeaves * sizeof(Scene::VertexCommand);
    for (u32 i = 0; i < count; ++i) {
        Scene::VertexCommand vcmd{};
        std::memcpy(&vcmd, data + base + u64{i} * sizeof(vcmd), sizeof(vcmd));
        if (vcmd.vertex_count == 0 || vcmd.instance_count == 0) {
            continue;
        }
        const ShaderBatch::LeafRoot root{leaves, shadows, cascade, vcmd.first_instance};
        list.SetDrawConstants(&root, sizeof(root));
        list.list->DrawInstanced(vcmd.vertex_count, vcmd.instance_count, vcmd.first_vertex, 0);
    }
}

} // namespace Gr2Port::D3D12
