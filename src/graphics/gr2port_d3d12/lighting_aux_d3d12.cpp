// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include "graphics/gr2port_d3d12/lighting_aux_d3d12.h"

#include <algorithm>
#include <cstring>

#include "character_depth_frag.h"
#include "character_vert.h"
#include "fog_apply_frag.h"
#include "fog_bake_comp.h"
#include "fog_darkness_comp.h"
#include "fog_density_comp.h"
#include "fog_scatter_comp.h"
#include "fog_shadow_comp.h"
#include "fullscreen_vert.h"
#include "graphics/gr2port/meshes.h"
#include "graphics/gr2port_d3d12/pfx_shader_layout.h"
#include "graphics/gr2port_d3d12/shader_batch_layout.h"
#include "graphics/gr2port_d3d12/world_d3d12.h"
#include "occlusion_comp.h"
#include "occlusion_depth_comp.h"
#include "pfx_shadow_trace_frag.h"
#include "velocity_comp.h"

namespace Gr2Port::D3D12 {

namespace {
constexpr auto Rest = static_cast<D3D12_RESOURCE_STATES>(
    D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE | D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
constexpr DXGI_FORMAT HdrFormat = DXGI_FORMAT_R16G16B16A16_FLOAT;

constexpr ShaderBatch::Ref ToBatchRef(CoreState::Ref r) {
    return {r.arena, r.offset};
}

void CopyRawRgba32ToTex(CommandList& list, ID3D12Resource* src_buf, ID3D12Resource* dst_tex,
                        u32 subresource, u32 width, u32 height) {
    const auto fp = ShaderBatch::Rgba32Scratch({width, height});
    if (!fp.bytes)
        return;
    D3D12_TEXTURE_COPY_LOCATION src{};
    src.pResource = src_buf;
    src.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
    src.PlacedFootprint.Offset = 0;
    src.PlacedFootprint.Footprint.Format = DXGI_FORMAT_R32G32B32A32_FLOAT;
    src.PlacedFootprint.Footprint.Width = width;
    src.PlacedFootprint.Footprint.Height = height;
    src.PlacedFootprint.Footprint.Depth = 1;
    src.PlacedFootprint.Footprint.RowPitch = fp.row_pitch;

    D3D12_TEXTURE_COPY_LOCATION dst{};
    dst.pResource = dst_tex;
    dst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
    dst.SubresourceIndex = subresource;

    const D3D12_BOX box{0, 0, 0, width, height, 1};
    list.list->CopyTextureRegion(&dst, 0, 0, 0, &src, &box);
}
} // namespace

// ---------------------------------------------------------------------------
// LightingAuxPasses
// ---------------------------------------------------------------------------

u32 LightingAuxPasses::OcclusionSrv() const noexcept {
    if (!occ_ready_ || !t_)
        return t_ ? t_->Srv(CoreTargets::Black) : 0;
    return occlusion_srv_[(occ_frame_ + 1u) & 1u].index;
}

u32 LightingAuxPasses::TracedShadowSrv() const noexcept {
    if (!traced_valid_ || !t_)
        return t_ ? t_->Srv(CoreTargets::White) : 0;
    return traced_srv_.index;
}

bool LightingAuxPasses::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    auto* dev = c.device->device.Get();

    D3D12_DESCRIPTOR_HEAP_DESC heap{};
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    heap.NumDescriptors = 1;
    if (FAILED(dev->CreateDescriptorHeap(&heap, IID_PPV_ARGS(rtv_heap_.GetAddressOf()))))
        return false;
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_DSV;
    if (FAILED(dev->CreateDescriptorHeap(&heap, IID_PPV_ARGS(dsv_heap_.GetAddressOf()))))
        return false;

    char_depth_srv_ = c.heap->AllocateSrv();
    depth_levels_srv_ = c.heap->AllocateSrv();
    occlusion_srv_[0] = c.heap->AllocateSrv();
    occlusion_srv_[1] = c.heap->AllocateSrv();
    velocity_raw_srv_ = c.heap->AllocateSrv();
    velocity_raw_uav_ = c.heap->AllocateSrv();
    velocity_tex_srv_ = c.heap->AllocateSrv();
    traced_srv_ = c.heap->AllocateSrv();
    if (!char_depth_srv_ || !depth_levels_srv_ || !occlusion_srv_[0] || !occlusion_srv_[1] ||
        !velocity_raw_srv_ || !velocity_raw_uav_ || !velocity_tex_srv_ || !traced_srv_)
        return false;

    for (u32 i = 0; i < 2; ++i) {
        GraphicsPipelineDesc cd{};
        cd.vs = Shaders::character_vert_span;
        cd.ps = Shaders::character_depth_frag_span;
        cd.depth_format = DXGI_FORMAT_D32_FLOAT;
        cd.cull = i == 0 ? D3D12_CULL_MODE_BACK : D3D12_CULL_MODE_NONE;
        cd.front_counter_clockwise = true;
        cd.depth_test = true;
        cd.depth_write = true;
        cd.depth_compare = D3D12_COMPARISON_FUNC_GREATER;
        if (!CreateGraphicsPipeline(dev, *c.root, cd, char_depth_pipelines_[i]))
            return false;
    }

    if (!CreateComputePipeline(dev, *c.root, Shaders::occlusion_depth_comp_span, occ_depth_comp_) ||
        !CreateComputePipeline(dev, *c.root, Shaders::occlusion_comp_span, occ_comp_) ||
        !CreateComputePipeline(dev, *c.root, Shaders::velocity_comp_span, velocity_comp_))
        return false;

    const DXGI_FORMAT traced_fmt = DXGI_FORMAT_R16G16_FLOAT;
    GraphicsPipelineDesc st{};
    st.vs = Shaders::fullscreen_vert_span;
    st.ps = Shaders::pfx_shadow_trace_frag_span;
    st.color_formats = {&traced_fmt, 1};
    st.depth_test = false;
    st.depth_write = false;
    return CreateGraphicsPipeline(dev, *c.root, st, shadow_trace_gfx_);
}

bool LightingAuxPasses::Resize(u32 w, u32 h) {
    if (width_ == w && height_ == h && char_depth_ && velocity_raw_)
        return true;
    auto& c = *t_->context;
    auto* dev = c.device->device.Get();

    // CharacterDepth D32_FLOAT + R32_FLOAT SRV
    D3D12_RESOURCE_DESC ddesc{};
    ddesc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    ddesc.Width = w;
    ddesc.Height = h;
    ddesc.DepthOrArraySize = 1;
    ddesc.MipLevels = 1;
    ddesc.Format = DXGI_FORMAT_R32_TYPELESS;
    ddesc.SampleDesc.Count = 1;
    ddesc.Flags = D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL;
    char_depth_ = c.allocator->CreateResource(ddesc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!char_depth_)
        return false;
    char_depth_state_ = Rest;

    D3D12_DEPTH_STENCIL_VIEW_DESC dsv{};
    dsv.Format = DXGI_FORMAT_D32_FLOAT;
    dsv.ViewDimension = D3D12_DSV_DIMENSION_TEXTURE2D;
    dev->CreateDepthStencilView(char_depth_.Get(), &dsv,
                                dsv_heap_->GetCPUDescriptorHandleForHeapStart());

    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = DXGI_FORMAT_R32_FLOAT;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(char_depth_srv_, char_depth_.Get(), srv);

    // Occlusion 5-mip depth pyramid (mip 0 = half-res, mip 4 = 1/32-res)
    D3D12_RESOURCE_DESC pyr{};
    pyr.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    pyr.Width = std::max(w >> 1u, 1u);
    pyr.Height = std::max(h >> 1u, 1u);
    pyr.DepthOrArraySize = 1;
    pyr.MipLevels = 5;
    pyr.Format = DXGI_FORMAT_R32G32B32A32_FLOAT;
    pyr.SampleDesc.Count = 1;
    depth_levels_ = c.allocator->CreateResource(pyr, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!depth_levels_)
        return false;
    depth_levels_state_ = Rest;
    srv.Format = DXGI_FORMAT_R32G32B32A32_FLOAT;
    srv.Texture2D.MipLevels = 5;
    c.heap->WriteTexture(depth_levels_srv_, depth_levels_.Get(), srv);

    // Occlusion ping-pong (half-res when >= 1920 wide to stay comfortably inside Xbox budget)
    occ_scale_ = (w >= 1920) ? 2 : 1;
    occ_width_ = (w + u32(occ_scale_) - 1u) / u32(occ_scale_);
    occ_height_ = (h + u32(occ_scale_) - 1u) / u32(occ_scale_);
    D3D12_RESOURCE_DESC occ{};
    occ.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    occ.Width = occ_width_;
    occ.Height = occ_height_;
    occ.DepthOrArraySize = 1;
    occ.MipLevels = 1;
    occ.Format = DXGI_FORMAT_R32G32B32A32_FLOAT;
    occ.SampleDesc.Count = 1;
    srv.Texture2D.MipLevels = 1;
    for (u32 i = 0; i < 2; ++i) {
        occlusion_[i] = c.allocator->CreateResource(occ, D3D12_HEAP_TYPE_DEFAULT, Rest);
        if (!occlusion_[i])
            return false;
        occlusion_state_[i] = Rest;
        c.heap->WriteTexture(occlusion_srv_[i], occlusion_[i].Get(), srv);
    }
    occ_frame_ = 0;
    occ_ready_ = false;

    // Velocity raw buffer + Texture2D
    const auto vfp = ShaderBatch::Rgba32Scratch({w, h});
    if (!vfp.bytes)
        return false;
    velocity_raw_ = c.allocator->CreateBuffer(vfp.bytes, D3D12_HEAP_TYPE_DEFAULT,
                                              D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS, Rest);
    if (!velocity_raw_)
        return false;
    velocity_raw_state_ = Rest;
    c.heap->WriteBuffer(velocity_raw_srv_, velocity_raw_.Get(), 0, u32(vfp.bytes / 4), 0);
    c.heap->WriteBufferUav(velocity_raw_uav_, velocity_raw_.Get(), 0, u32(vfp.bytes / 4), 0);

    D3D12_RESOURCE_DESC vtex{};
    vtex.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    vtex.Width = w;
    vtex.Height = h;
    vtex.DepthOrArraySize = 1;
    vtex.MipLevels = 1;
    vtex.Format = DXGI_FORMAT_R32G32B32A32_FLOAT;
    vtex.SampleDesc.Count = 1;
    velocity_tex_ = c.allocator->CreateResource(vtex, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!velocity_tex_)
        return false;
    velocity_tex_state_ = Rest;
    c.heap->WriteTexture(velocity_tex_srv_, velocity_tex_.Get(), srv);

    // ShadowTrace R16G16_FLOAT
    D3D12_RESOURCE_DESC st{};
    st.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    st.Width = w;
    st.Height = h;
    st.DepthOrArraySize = 1;
    st.MipLevels = 1;
    st.Format = DXGI_FORMAT_R16G16_FLOAT;
    st.SampleDesc.Count = 1;
    st.Flags = D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET;
    traced_ = c.allocator->CreateResource(st, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!traced_)
        return false;
    traced_state_ = Rest;
    dev->CreateRenderTargetView(traced_.Get(), nullptr,
                                rtv_heap_->GetCPUDescriptorHandleForHeapStart());
    srv.Format = DXGI_FORMAT_R16G16_FLOAT;
    c.heap->WriteTexture(traced_srv_, traced_.Get(), srv);
    traced_valid_ = false;

    width_ = w;
    height_ = h;
    return true;
}

void LightingAuxPasses::Stop() {
    char_depth_.Reset();
    depth_levels_.Reset();
    for (auto& o : occlusion_)
        o.Reset();
    velocity_raw_.Reset();
    velocity_tex_.Reset();
    traced_.Reset();
    rtv_heap_.Reset();
    dsv_heap_.Reset();
    for (auto& p : char_depth_pipelines_)
        p = {};
    occ_depth_comp_ = {};
    occ_comp_ = {};
    velocity_comp_ = {};
    shadow_trace_gfx_ = {};
    width_ = height_ = 0;
    occ_ready_ = false;
    traced_valid_ = false;
    t_ = nullptr;
}

void LightingAuxPasses::RecordCharacterDepth(CommandList& list, const Scene::Header& h,
                                             const u8* data, u64 address,
                                             const EnemyDepthFn& enemy_depth) {
    if (!t_ || !char_depth_)
        return;
    list.Transition(char_depth_.Get(), char_depth_state_, D3D12_RESOURCE_STATE_DEPTH_WRITE);
    char_depth_state_ = D3D12_RESOURCE_STATE_DEPTH_WRITE;

    const auto dsv = dsv_heap_->GetCPUDescriptorHandleForHeapStart();
    list.list->ClearDepthStencilView(dsv, D3D12_CLEAR_FLAG_DEPTH, 0.0f, 0, 0, nullptr);
    t_->Bind(list);
    list.list->OMSetRenderTargets(0, nullptr, FALSE, &dsv);

    auto* index = Meshes::IndexBuffer();
    if (index) {
        D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                                   DXGI_FORMAT_R16_UINT};
        list.SetIndexBuffer(ib);
        const auto draws = CoreState::Unpack(address + Scene::DrawsOffset);
        const auto characters = CoreState::Unpack(address + Scene::CharactersOffset);
        const auto decals = CoreState::Unpack(address + Scene::DecalsOffset);
        const auto light = CoreState::Unpack(address + Scene::LightOffset);
        const auto pt_lights = CoreState::Unpack(address + Scene::PointLightsOffset);

        for (auto [list_idx, pipe_idx] : {std::pair{4u, 0u}, std::pair{5u, 1u}}) {
            const u32 count = h.draw_commands[list_idx];
            if (count == 0)
                continue;
            list.SetPipeline(char_depth_pipelines_[pipe_idx]);
            const u32 first = Scene::FirstCommand(h, static_cast<Scene::DrawList>(list_idx));
            for (u32 i = 0; i < count; ++i) {
                Scene::Command cmd{};
                std::memcpy(&cmd, data + Scene::CommandsOffset() + u64(first + i) * sizeof(cmd),
                            sizeof(cmd));
                if (cmd.index_count == 0 || cmd.first_instance >= h.draws)
                    continue;
                const CoreState::CharacterRoot root{
                    draws, characters, decals, light, {1.f / width_, 1.f / height_},
                    pt_lights, {}, 0, cmd.first_instance};
                list.SetDrawConstants(&root, sizeof(root));
                list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count,
                                                cmd.first_index, cmd.vertex_offset, 0);
            }
        }
    }

    if (enemy_depth)
        enemy_depth(list);

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    list.Transition(char_depth_.Get(), char_depth_state_, Rest);
    char_depth_state_ = Rest;
}

void LightingAuxPasses::RecordOcclusionAndVelocity(CommandList& list, u32 w, u32 h,
                                                   CoreState::Ref light_ref) {
    if (!t_ || !depth_levels_ || !velocity_raw_ || !t_->raw_scratch)
        return;
    auto& t = *t_;
    t.Bind(list);

    // 1. Build 5-mip SSAO depth pyramid via shared raw_scratch
    list.Transition(depth_levels_.Get(), depth_levels_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    depth_levels_state_ = D3D12_RESOURCE_STATE_COPY_DEST;
    list.SetPipeline(occ_depth_comp_);
    for (u32 level = 1; level <= 5; ++level) {
        const u32 mw = std::max(w >> level, 1u);
        const u32 mh = std::max(h >> level, 1u);
        t.RawScratchTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        const ShaderBatch::OcclusionDepthRoot root{{mw, mh}, static_cast<s32>(level)};
        const u32 pass[4]{t.Srv(CoreTargets::Depth), t.raw_scratch_uav.index,
                          char_depth_srv_.index, 0};
        list.SetDrawConstants(&root, sizeof(root));
        list.SetPassConstants(pass, sizeof(pass));
        list.Dispatch((mw + 7u) / 8u, (mh + 7u) / 8u, 1);
        t.Uav(list, t.raw_scratch.Get());

        t.RawScratchTo(list, D3D12_RESOURCE_STATE_COPY_SOURCE);
        CopyRawRgba32ToTex(list, t.raw_scratch.Get(), depth_levels_.Get(), level - 1u, mw, mh);
    }
    list.Transition(depth_levels_.Get(), depth_levels_state_, Rest);
    depth_levels_state_ = Rest;

    // 2. Temporal GTAO into occlusion_[write]
    const u32 write = occ_frame_ & 1u;
    const u32 history = 1u - write;
    if (!occ_ready_) {
        // Seed history with zeroed raw_scratch on first frame
        t.RawScratchTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    }
    t.RawScratchTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    list.SetPipeline(occ_comp_);
    const ShaderBatch::OcclusionRoot occ_root{
        {occ_width_, occ_height_},
        ToBatchRef(light_ref),
        static_cast<s32>(occ_frame_ % 0x7fffffffu),
        occ_scale_,
        t.raw_scratch_uav.index,
        char_depth_srv_.index,
    };
    const u32 occ_pass[4]{t.Srv(CoreTargets::Depth), depth_levels_srv_.index,
                          t.Srv(CoreTargets::Normal),
                          occ_ready_ ? occlusion_srv_[history].index : t.Srv(CoreTargets::Black)};
    list.SetDrawConstants(&occ_root, sizeof(occ_root));
    list.SetPassConstants(occ_pass, sizeof(occ_pass));
    list.Dispatch((occ_width_ + 7u) / 8u, (occ_height_ + 7u) / 8u, 1);
    t.Uav(list, t.raw_scratch.Get());

    t.RawScratchTo(list, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list.Transition(occlusion_[write].Get(), occlusion_state_[write],
                    D3D12_RESOURCE_STATE_COPY_DEST);
    CopyRawRgba32ToTex(list, t.raw_scratch.Get(), occlusion_[write].Get(), 0, occ_width_,
                       occ_height_);
    list.Transition(occlusion_[write].Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
    occlusion_state_[write] = Rest;
    ++occ_frame_;
    occ_ready_ = true;

    // 3. Velocity compute -> velocity_raw_ + CopyTextureRegion -> velocity_tex_
    list.Transition(velocity_raw_.Get(), velocity_raw_state_,
                    D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    velocity_raw_state_ = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
    list.SetPipeline(velocity_comp_);
    const ShaderBatch::VelocityRoot vel_root{{w, h}, ToBatchRef(light_ref), 0};
    const u32 vel_pass[4]{t.Srv(CoreTargets::Depth), char_depth_srv_.index,
                          velocity_raw_uav_.index, 0};
    list.SetDrawConstants(&vel_root, sizeof(vel_root));
    list.SetPassConstants(vel_pass, sizeof(vel_pass));
    list.Dispatch((w + 7u) / 8u, (h + 7u) / 8u, 1);
    t.Uav(list, velocity_raw_.Get());

    list.Transition(velocity_raw_.Get(), velocity_raw_state_, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list.Transition(velocity_tex_.Get(), velocity_tex_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    CopyRawRgba32ToTex(list, velocity_raw_.Get(), velocity_tex_.Get(), 0, w, h);
    list.Transition(velocity_raw_.Get(), D3D12_RESOURCE_STATE_COPY_SOURCE, Rest);
    list.Transition(velocity_tex_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
    velocity_raw_state_ = Rest;
    velocity_tex_state_ = Rest;
}

void LightingAuxPasses::RecordShadowTrace(CommandList& list, const u8* data, u64 address,
                                          CoreState::Ref point_light_grid) {
    if (!t_ || !traced_)
        return;
    Scene::Light light{};
    std::memcpy(&light, data + Scene::LightOffset, sizeof(light));
    if (light.shadow_trace == 0 || light.point_lights == 0) {
        traced_valid_ = false;
        return;
    }
    auto& t = *t_;
    list.Transition(traced_.Get(), traced_state_, D3D12_RESOURCE_STATE_RENDER_TARGET);
    traced_state_ = D3D12_RESOURCE_STATE_RENDER_TARGET;

    const auto rtv = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
    t.Bind(list);
    list.list->OMSetRenderTargets(1, &rtv, FALSE, nullptr);
    list.SetPipeline(shadow_trace_gfx_);

    const PfxLayout::ShadowTracePfxRoot root{
        ToBatchRef(CoreState::Unpack(address + Scene::ShadowTraceOffset)),
        ToBatchRef(CoreState::Unpack(address + Scene::PointLightsOffset)),
        ToBatchRef(point_light_grid),
    };
    const PfxLayout::ShadowTracePassTextures pass{t.Srv(CoreTargets::Depth)};
    list.SetDrawConstants(&root, sizeof(root));
    list.SetPassConstants(&pass, sizeof(pass));
    list.DrawFullscreen();

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    list.Transition(traced_.Get(), traced_state_, Rest);
    traced_state_ = Rest;
    traced_valid_ = true;
}

// ---------------------------------------------------------------------------
// FogPass
// ---------------------------------------------------------------------------

u32 FogPass::ScatteredSrv() const noexcept {
    if (!IsReady() || !t_)
        return t_ ? t_->Srv(CoreTargets::Black) : 0;
    return scattered_.srv.index;
}

bool FogPass::CreateVolume(u32 w, u32 h, u32 d, DXGI_FORMAT fmt, bool allow_uav, Volume& out,
                           u32 cpu_uav_slot) {
    auto& c = *t_->context;
    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE3D;
    desc.Width = w;
    desc.Height = h;
    desc.DepthOrArraySize = static_cast<UINT16>(d);
    desc.MipLevels = 1;
    desc.Format = fmt;
    desc.SampleDesc.Count = 1;
    desc.Flags = allow_uav ? D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS : D3D12_RESOURCE_FLAG_NONE;
    out.resource = c.allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!out.resource)
        return false;
    out.state = Rest;

    out.srv = c.heap->AllocateSrv();
    if (!out.srv)
        return false;
    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = fmt;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE3D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture3D.MipLevels = 1;
    c.heap->WriteTexture(out.srv, out.resource.Get(), srv);

    if (allow_uav) {
        out.uav = c.heap->AllocateSrv();
        if (!out.uav)
            return false;
        D3D12_UNORDERED_ACCESS_VIEW_DESC uav{};
        uav.Format = fmt;
        uav.ViewDimension = D3D12_UAV_DIMENSION_TEXTURE3D;
        uav.Texture3D.MipSlice = 0;
        uav.Texture3D.FirstWSlice = 0;
        uav.Texture3D.WSize = d;
        c.heap->WriteTextureUav(out.uav, out.resource.Get(), uav);

        if (cpu_uav_slot != ~0u && cpu_uav_heap_) {
            auto cpu = cpu_uav_heap_->GetCPUDescriptorHandleForHeapStart();
            cpu.ptr += size_t(cpu_uav_slot) * c.device->srv_descriptor_size;
            c.device->device->CreateUnorderedAccessView(out.resource.Get(), nullptr, &uav, cpu);
        }
    }
    return true;
}

void FogPass::VolTo(CommandList& list, Volume& v, D3D12_RESOURCE_STATES next) {
    if (v.state != next) {
        list.Transition(v.resource.Get(), v.state, next);
        v.state = next;
    }
}

bool FogPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    auto* dev = c.device->device.Get();

    D3D12_DESCRIPTOR_HEAP_DESC uav_heap{};
    uav_heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV;
    uav_heap.NumDescriptors = 8;
    uav_heap.Flags = D3D12_DESCRIPTOR_HEAP_FLAG_NONE;
    if (FAILED(dev->CreateDescriptorHeap(&uav_heap, IID_PPV_ARGS(cpu_uav_heap_.GetAddressOf()))))
        return false;

    for (u32 i = 0; i < 2; ++i) {
        if (!CreateVolume(grid_w_, grid_h_, grid_d_, DXGI_FORMAT_R8G8_UNORM, true, clouds_[i], i) ||
            !CreateVolume(grid_w_, grid_h_, grid_d_, DXGI_FORMAT_R8_UNORM, true, shadow_[i],
                          2 + i) ||
            !CreateVolume(128, 128, 32, DXGI_FORMAT_R8_UNORM, true, maps_[i]) ||
            !CreateVolume(128, 128, 32, DXGI_FORMAT_R8_UNORM, true, darkness_[i]) ||
            !CreateVolume(64, 64, 64, DXGI_FORMAT_R8_UNORM, false, noise_[i]))
            return false;
    }
    if (!CreateVolume(grid_w_, grid_h_, grid_d_, HdrFormat, true, scattered_, 4))
        return false;

    // 64x64x64 R8_UNORM upload with D3D12 256B row pitch = 256 * 64 * 64 = 1 MiB per noise volume
    if (!noise_staging_.Create(c, 2u * 256u * 64u * 64u))
        return false;

    if (!CreateComputePipeline(dev, *c.root, Shaders::fog_bake_comp_span, bake_comp_) ||
        !CreateComputePipeline(dev, *c.root, Shaders::fog_darkness_comp_span, darkness_comp_) ||
        !CreateComputePipeline(dev, *c.root, Shaders::fog_density_comp_span, density_comp_) ||
        !CreateComputePipeline(dev, *c.root, Shaders::fog_shadow_comp_span, shadow_comp_) ||
        !CreateComputePipeline(dev, *c.root, Shaders::fog_scatter_comp_span, scatter_comp_))
        return false;

    GraphicsPipelineDesc ad{};
    ad.vs = Shaders::fullscreen_vert_span;
    ad.ps = Shaders::fog_apply_frag_span;
    ad.color_formats = {&HdrFormat, 1};
    ad.depth_test = false;
    ad.depth_write = false;
    ad.premultiplied_blend = true;
    ad.keep_target_alpha = true;
    enabled_ = CreateGraphicsPipeline(dev, *c.root, ad, apply_gfx_);
    return enabled_;
}

void FogPass::Stop() {
    noise_staging_.Unmap();
    noise_staging_.resource.Reset();
    for (auto& v : clouds_)
        v.resource.Reset();
    for (auto& v : shadow_)
        v.resource.Reset();
    scattered_.resource.Reset();
    for (auto& v : maps_)
        v.resource.Reset();
    for (auto& v : darkness_)
        v.resource.Reset();
    for (auto& v : noise_)
        v.resource.Reset();
    cpu_uav_heap_.Reset();
    bake_comp_ = {};
    darkness_comp_ = {};
    density_comp_ = {};
    shadow_comp_ = {};
    scatter_comp_ = {};
    apply_gfx_ = {};
    noise_source_ = {};
    maps_made_ = {};
    darkness_made_ = {};
    maps_stale_ = true;
    cleared_ = false;
    enabled_ = false;
    t_ = nullptr;
}

void FogPass::RecordVolumes(CommandList& list, const Scene::Header& h, u64 address,
                            const CoreState::TextureRoot& shadows) {
    if (!enabled_ || !t_)
        return;
    auto& t = *t_;
    t.Bind(list);

    if (!cleared_) {
        cleared_ = true;
        const auto clear_vol = [&](Volume& v, u32 cpu_slot, float val, float alpha) {
            VolTo(list, v, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
            auto cpu = cpu_uav_heap_->GetCPUDescriptorHandleForHeapStart();
            cpu.ptr += size_t(cpu_slot) * t.context->device->srv_descriptor_size;
            const auto gpu = t.context->heap->SrvTableGpu(v.uav.index);
            const float values[4]{val, val, val, alpha};
            list.list->ClearUnorderedAccessViewFloat(gpu, cpu, v.resource.Get(), values, 0,
                                                     nullptr);
            VolTo(list, v, Rest);
        };
        for (u32 i = 0; i < 2; ++i) {
            clear_vol(clouds_[i], i, 0.f, 0.f);
            clear_vol(shadow_[i], 2 + i, 1.f, 1.f);
        }
        clear_vol(scattered_, 4, 0.f, 1.f);
    }

    // Copy 64^3 noise volumes on first appearance (row-padded to 256 bytes for D3D12)
    constexpr u64 SlicePadded = 256u * 64u;
    constexpr u64 VolPadded = SlicePadded * 64u;
    for (u32 i = 0; i < 2; ++i) {
        const u64 src_addr = h.fog_noise[i];
        if (src_addr == 0 || src_addr == noise_source_[i])
            continue;
        const auto* src_bytes = reinterpret_cast<const u8*>(src_addr);
        u8* dst_base = noise_staging_.cpu + i * VolPadded;
        for (u32 z = 0; z < 64; ++z) {
            for (u32 y = 0; y < 64; ++y) {
                std::memcpy(dst_base + u64{z} * SlicePadded + u64{y} * 256u,
                            src_bytes + (u64{z} * 64u + y) * 64u, 64u);
            }
        }
        VolTo(list, noise_[i], D3D12_RESOURCE_STATE_COPY_DEST);
        D3D12_TEXTURE_COPY_LOCATION src{};
        src.pResource = noise_staging_.resource.Get();
        src.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
        src.PlacedFootprint.Offset = i * VolPadded;
        src.PlacedFootprint.Footprint.Format = DXGI_FORMAT_R8_UNORM;
        src.PlacedFootprint.Footprint.Width = 64;
        src.PlacedFootprint.Footprint.Height = 64;
        src.PlacedFootprint.Footprint.Depth = 64;
        src.PlacedFootprint.Footprint.RowPitch = 256;
        D3D12_TEXTURE_COPY_LOCATION dst{};
        dst.pResource = noise_[i].resource.Get();
        dst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
        dst.SubresourceIndex = 0;
        list.list->CopyTextureRegion(&dst, 0, 0, 0, &src, nullptr);
        VolTo(list, noise_[i], Rest);
        noise_source_[i] = src_addr;
        maps_stale_ = true;
    }

    if (!IsReady())
        return;

    const auto fog_ref = ToBatchRef(CoreState::Unpack(address + Scene::FogOffset));
    const auto light_ref = ToBatchRef(CoreState::Unpack(address + Scene::LightOffset));

    // Bake stratus & region maps + darkness when dirty
    struct BakeRoot {
        ShaderBatch::Ref fog;
        u32 align_pad[2]{};
        u32 grid[4];
        u32 layer;
        u32 pad[3]{};
    };
    static_assert(sizeof(BakeRoot) == 48);

    struct FogGridRoot {
        ShaderBatch::Ref fog;
        u32 align_pad[2]{};
        u32 grid[4];
    };
    static_assert(sizeof(FogGridRoot) == 32);

    for (u32 i = 0; i < 2; ++i) {
        const bool need_map = maps_stale_ || h.fog_maps[i] != maps_made_[i];
        if (!need_map && h.fog_darkness[i] == darkness_made_[i])
            continue;
        if (need_map) {
            VolTo(list, maps_[i], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
            BakeRoot br{fog_ref, {}, {grid_w_, grid_h_, grid_d_, 0}, i, {}};
            const u32 bp[4]{noise_[1].srv.index, maps_[i].uav.index, 0, 0};
            list.SetPipeline(bake_comp_);
            list.SetDrawConstants(&br, sizeof(br));
            list.SetPassConstants(bp, sizeof(bp));
            list.Dispatch(128 / 8, 128 / 8, 32);
            VolTo(list, maps_[i], Rest);
        }
        VolTo(list, darkness_[i], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        FogGridRoot dr{fog_ref, {}, {grid_w_, grid_h_, grid_d_, 0}};
        const u32 dp[4]{maps_[i].srv.index, darkness_[i].uav.index, 0, 0};
        list.SetPipeline(darkness_comp_);
        list.SetDrawConstants(&dr, sizeof(dr));
        list.SetPassConstants(dp, sizeof(dp));
        list.Dispatch(128 / 8, 128 / 8, 32);
        VolTo(list, darkness_[i], Rest);

        maps_made_[i] = h.fog_maps[i];
        darkness_made_[i] = h.fog_darkness[i];
    }
    maps_stale_ = false;

    // Fog density
    cells_idx_ ^= 1u;
    const u32 prev_cells = 1u - cells_idx_;
    VolTo(list, clouds_[prev_cells], Rest);
    VolTo(list, clouds_[cells_idx_], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    struct DensityRoot {
        ShaderBatch::Ref fog;
        ShaderBatch::Ref light;
        u32 grid[4];
        u32 last_clouds;
        u32 stratus;
        u32 stratus_darkness;
        u32 region;
        u32 region_darkness;
        u32 clouds_out;
        u32 pad[2]{};
    };
    static_assert(sizeof(DensityRoot) == 64);
    const DensityRoot dens{
        fog_ref,
        light_ref,
        {grid_w_, grid_h_, grid_d_, 0},
        clouds_[prev_cells].srv.index,
        maps_[0].srv.index,
        darkness_[0].srv.index,
        maps_[1].srv.index,
        darkness_[1].srv.index,
        clouds_[cells_idx_].uav.index,
        {},
    };
    list.SetPipeline(density_comp_);
    list.SetDrawConstants(&dens, sizeof(dens));
    list.Dispatch((grid_w_ + 7u) / 8u, (grid_h_ + 7u) / 8u, grid_d_);
    VolTo(list, clouds_[cells_idx_], Rest);

    // Fog shadow
    if ((h.fog & Scene::FogShadow) != 0) {
        shadows_idx_ ^= 1u;
        const u32 prev_sh = 1u - shadows_idx_;
        VolTo(list, shadow_[prev_sh], Rest);
        VolTo(list, shadow_[shadows_idx_], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        struct ShadowVolRoot {
            ShaderBatch::Ref fog;
            ShaderBatch::Ref light;
            u32 grid[4];
        };
        static_assert(sizeof(ShadowVolRoot) == 32);
        const ShadowVolRoot sr{fog_ref, light_ref, {grid_w_, grid_h_, grid_d_, 0}};
        const u32 sp[4]{shadow_[prev_sh].srv.index, shadow_[shadows_idx_].uav.index,
                        shadows.near_shadow, shadows.far_shadow};
        list.SetPipeline(shadow_comp_);
        list.SetDrawConstants(&sr, sizeof(sr));
        list.SetPassConstants(sp, sizeof(sp));
        list.Dispatch((grid_w_ + 7u) / 8u, (grid_h_ + 7u) / 8u, grid_d_);
        VolTo(list, shadow_[shadows_idx_], Rest);
    }

    // Fog scatter
    VolTo(list, scattered_, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    const FogGridRoot scr{fog_ref, {}, {grid_w_, grid_h_, grid_d_, 0}};
    const u32 scp[4]{noise_[0].srv.index, clouds_[cells_idx_].srv.index,
                     shadow_[shadows_idx_].srv.index, scattered_.uav.index};
    list.SetPipeline(scatter_comp_);
    list.SetDrawConstants(&scr, sizeof(scr));
    list.SetPassConstants(scp, sizeof(scp));
    list.Dispatch((grid_w_ + 31u) / 32u, grid_h_, 1);
    VolTo(list, scattered_, Rest);
}

void FogPass::RecordApply(CommandList& list, u64 address) {
    if (!IsReady() || !t_)
        return;
    struct ApplyRoot {
        ShaderBatch::Ref fog;
        u32 pad[2]{};
    };
    const ApplyRoot root{ToBatchRef(CoreState::Unpack(address + Scene::FogOffset)), {}};
    const u32 pass[4]{t_->Srv(CoreTargets::Depth), scattered_.srv.index, 0, 0};
    list.SetPipeline(apply_gfx_);
    list.SetDrawConstants(&root, sizeof(root));
    list.SetPassConstants(pass, sizeof(pass));
    list.DrawFullscreen();
}

} // namespace Gr2Port::D3D12
