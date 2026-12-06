// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include "graphics/gr2port_d3d12/effects_enemies_d3d12.h"

#include <cstring>

#include "fullscreen_vert.h"
#include "graphics/gr2port/meshes.h"
#include "graphics/gr2port_d3d12/forward_passes_d3d12.h"
#include "graphics/gr2port_d3d12/pfx_shader_layout.h"
#include "graphics/gr2port_d3d12/world_d3d12.h"
#include "pfx_effect_frag.h"
#include "pfx_effect_skinned_vert.h"
#include "pfx_effect_unskinned_vert.h"
#include "pfx_enemy_boss_frag.h"
#include "pfx_enemy_boss_skinned_vert.h"
#include "pfx_enemy_boss_vert.h"
#include "pfx_enemy_core_alpha_frag.h"
#include "pfx_enemy_core_frag.h"
#include "pfx_enemy_core_skinned_vert.h"
#include "pfx_enemy_core_vert.h"
#include "pfx_enemy_frag.h"
#include "pfx_enemy_skinned_vert.h"
#include "pfx_enemy_vert.h"
#include "pfx_metaball_frag.h"
#include "pfx_metaball_skinned_vert.h"
#include "pfx_metaball_vert.h"
#include "pfx_surface_blur_frag.h"

namespace Gr2Port::D3D12 {

namespace {
constexpr auto Rest = static_cast<D3D12_RESOURCE_STATES>(
    D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE | D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
constexpr DXGI_FORMAT HdrFormat = DXGI_FORMAT_R16G16B16A16_FLOAT;
constexpr DXGI_FORMAT MaskFormat = DXGI_FORMAT_R8_UNORM;
constexpr DXGI_FORMAT NormalFormat = DXGI_FORMAT_R16G16_FLOAT;

constexpr ShaderBatch::Ref ToBatchRef(CoreState::Ref r) {
    return {r.arena, r.offset};
}
} // namespace

// ---------------------------------------------------------------------------
// MetaballsPass
// ---------------------------------------------------------------------------

bool MetaballsPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;

    D3D12_DESCRIPTOR_HEAP_DESC heap{};
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    heap.NumDescriptors = 2;
    if (FAILED(
            c.device->device->CreateDescriptorHeap(&heap, IID_PPV_ARGS(rtv_heap_.GetAddressOf()))))
        return false;

    mask_srv_ = c.heap->AllocateSrv();
    temporary_srv_ = c.heap->AllocateSrv();
    if (!mask_srv_ || !temporary_srv_)
        return false;

    axes_ = c.arenas->Allocate(ArenaKind::Scratch, 32);
    if (!axes_.size || !axes_upload_.Create(c, 32))
        return false;
    constexpr std::array<u32, 8> Axes{1, 0, 0, 0, 0, 1, 0, 0};
    std::memcpy(axes_upload_.cpu, Axes.data(), sizeof(Axes));
    axes_uploaded_ = false;

    const DXGI_FORMAT colors[4]{DXGI_FORMAT_R8G8B8A8_UNORM_SRGB, NormalFormat,
                                DXGI_FORMAT_R8G8B8A8_UNORM, MaskFormat};
    const std::array<std::span<const u8>, 2> vs{Shaders::pfx_metaball_vert_span,
                                                Shaders::pfx_metaball_skinned_vert_span};
    for (u32 skinned = 0; skinned < 2; ++skinned) {
        GraphicsPipelineDesc d{};
        d.vs = vs[skinned];
        d.ps = Shaders::pfx_metaball_frag_span;
        d.color_formats = colors;
        d.depth_format = DXGI_FORMAT_D32_FLOAT;
        d.cull = D3D12_CULL_MODE_NONE;
        d.front_counter_clockwise = true;
        d.depth_test = true;
        d.depth_write = true;
        d.depth_compare = D3D12_COMPARISON_FUNC_GREATER;
        if (!CreateGraphicsPipeline(c.device->device.Get(), *c.root, d, pipelines_[skinned]))
            return false;
    }

    GraphicsPipelineDesc bd{};
    bd.vs = Shaders::fullscreen_vert_span;
    bd.ps = Shaders::pfx_surface_blur_frag_span;
    bd.color_formats = {&NormalFormat, 1};
    bd.depth_test = false;
    bd.depth_write = false;
    return CreateGraphicsPipeline(c.device->device.Get(), *c.root, bd, blur_pipeline_);
}

bool MetaballsPass::Resize(u32 w, u32 h) {
    if (width_ == w && height_ == h && mask_ && temporary_)
        return true;
    auto& c = *t_->context;

    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    desc.Width = w;
    desc.Height = h;
    desc.DepthOrArraySize = 1;
    desc.MipLevels = 1;
    desc.Format = MaskFormat;
    desc.SampleDesc.Count = 1;
    desc.Flags = D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET;
    mask_ = c.allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);

    desc.Format = NormalFormat;
    temporary_ = c.allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!mask_ || !temporary_)
        return false;

    mask_state_ = Rest;
    temporary_state_ = Rest;

    auto rtv = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
    c.device->device->CreateRenderTargetView(mask_.Get(), nullptr, rtv);
    rtv.ptr += c.device->rtv_descriptor_size;
    c.device->device->CreateRenderTargetView(temporary_.Get(), nullptr, rtv);

    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = MaskFormat;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(mask_srv_, mask_.Get(), srv);
    srv.Format = NormalFormat;
    c.heap->WriteTexture(temporary_srv_, temporary_.Get(), srv);

    width_ = w;
    height_ = h;
    return true;
}

void MetaballsPass::Stop() {
    axes_upload_.Unmap();
    axes_upload_.resource.Reset();
    mask_.Reset();
    temporary_.Reset();
    rtv_heap_.Reset();
    for (auto& p : pipelines_)
        p = {};
    blur_pipeline_ = {};
    width_ = height_ = 0;
    axes_uploaded_ = false;
    t_ = nullptr;
}

void MetaballsPass::RecordSurfaces(CommandList& list, const Scene::Header& h, const u8* data,
                                   u64 address) {
    if (!t_ || !mask_ || h.metaballs == 0)
        return;
    auto& t = *t_;
    auto* index = Meshes::IndexBuffer();
    if (!index)
        return;

    if (!axes_uploaded_) {
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
        t.ScratchTo(list, D3D12_RESOURCE_STATE_COPY_DEST);
        list.list->CopyBufferRegion(t.context->arenas->Resource(ArenaKind::Scratch),
                                    axes_.ref.offset, axes_upload_.resource.Get(), 0, 32);
        t.ScratchTo(list, Rest);
        axes_uploaded_ = true;
    }

    list.Transition(mask_.Get(), mask_state_, D3D12_RESOURCE_STATE_RENDER_TARGET);
    mask_state_ = D3D12_RESOURCE_STATE_RENDER_TARGET;
    const auto mask_rtv = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
    const float clear[4]{};
    list.list->ClearRenderTargetView(mask_rtv, clear, 0, nullptr);

    D3D12_CPU_DESCRIPTOR_HANDLE rtvs[4]{t.Rtv(CoreTargets::Albedo), t.Rtv(CoreTargets::Normal),
                                        t.Rtv(CoreTargets::Material), mask_rtv};
    const auto dsv = t.Dsv();
    list.list->OMSetRenderTargets(4, rtvs, FALSE, &dsv);

    D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                               DXGI_FORMAT_R16_UINT};
    list.SetIndexBuffer(ib);

    const auto draws = ToBatchRef(CoreState::Unpack(address + Scene::MetaballDrawsOffset));
    for (u32 skinned = 0; skinned < 2; ++skinned) {
        const u32 count = h.metaball_commands[skinned];
        if (count == 0 || count > Scene::MaxMetaballs)
            continue;
        list.SetPipeline(pipelines_[skinned]);
        const u64 base =
            Scene::MetaballCommandsOffset + u64{skinned} * Scene::MaxMetaballs * sizeof(Scene::Command);
        for (u32 i = 0; i < count; ++i) {
            Scene::Command cmd{};
            std::memcpy(&cmd, data + base + u64{i} * sizeof(cmd), sizeof(cmd));
            if (cmd.index_count == 0 || cmd.instance_count == 0)
                continue;
            const PfxLayout::SimplePfxDrawRoot root{draws, cmd.first_instance, 0};
            list.SetDrawConstants(&root, sizeof(root));
            list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count, cmd.first_index,
                                            cmd.vertex_offset, 0);
        }
    }

    // Rebind the 3 standard G-buffer RTVs and transition mask to SRV for RecordBlur.
    list.list->OMSetRenderTargets(3, rtvs, FALSE, &dsv);
    list.Transition(mask_.Get(), mask_state_, Rest);
    mask_state_ = Rest;
}

void MetaballsPass::RecordBlur(CommandList& list, const Scene::Header& h) {
    if (!t_ || !mask_ || !temporary_ || h.metaballs == 0)
        return;
    auto& t = *t_;

    auto temp_rtv = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
    temp_rtv.ptr += t.context->device->rtv_descriptor_size;

    t.To(list, CoreTargets::Normal, Rest);
    list.Transition(temporary_.Get(), temporary_state_, D3D12_RESOURCE_STATE_RENDER_TARGET);
    temporary_state_ = D3D12_RESOURCE_STATE_RENDER_TARGET;
    const float clear[4]{};
    list.list->ClearRenderTargetView(temp_rtv, clear, 0, nullptr);

    t.Bind(list);
    list.SetPipeline(blur_pipeline_);

    // Pass 1: Normal -> temporary (axis +0)
    list.list->OMSetRenderTargets(1, &temp_rtv, FALSE, nullptr);
    const PfxLayout::SurfaceBlurPfxRoot axis_x{{axes_.ref.arena, axes_.ref.offset}};
    const PfxLayout::SurfaceBlurPassTextures pass_x{t.Srv(CoreTargets::Normal), mask_srv_.index};
    list.SetDrawConstants(&axis_x, sizeof(axis_x));
    list.SetPassConstants(&pass_x, sizeof(pass_x));
    list.DrawFullscreen();

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    list.Transition(temporary_.Get(), temporary_state_, Rest);
    temporary_state_ = Rest;
    t.To(list, CoreTargets::Normal, D3D12_RESOURCE_STATE_RENDER_TARGET);

    // Pass 2: temporary -> Normal (axis +16)
    const auto norm_rtv = t.Rtv(CoreTargets::Normal);
    list.list->OMSetRenderTargets(1, &norm_rtv, FALSE, nullptr);
    const PfxLayout::SurfaceBlurPfxRoot axis_y{{axes_.ref.arena, axes_.ref.offset + 16u}};
    const PfxLayout::SurfaceBlurPassTextures pass_y{temporary_srv_.index, mask_srv_.index};
    list.SetDrawConstants(&axis_y, sizeof(axis_y));
    list.SetPassConstants(&pass_y, sizeof(pass_y));
    list.DrawFullscreen();

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    t.To(list, CoreTargets::Normal, Rest);
}

// ---------------------------------------------------------------------------
// EffectsPass
// ---------------------------------------------------------------------------

bool EffectsPass::Start(CoreTargets& targets) {
    t_ = &targets;
    return targets.context && targets.context->pipelines != nullptr;
}

void EffectsPass::Stop() {
    t_ = nullptr;
}

Pipeline* EffectsPass::GetPipeline(bool hidden, u32 skinned, u32 blend, u32 depth_mode,
                                   bool depth_writes) {
    struct DepthSpec {
        D3D12_CULL_MODE cull;
        bool test;
        bool write;
    };
    constexpr std::array<DepthSpec, 8> DepthSpecs{{
        {D3D12_CULL_MODE_NONE, false, false},
        {D3D12_CULL_MODE_BACK, false, false},
        {D3D12_CULL_MODE_NONE, true, false},
        {D3D12_CULL_MODE_BACK, true, false},
        {D3D12_CULL_MODE_NONE, false, false},
        {D3D12_CULL_MODE_BACK, false, false},
        {D3D12_CULL_MODE_NONE, true, true},
        {D3D12_CULL_MODE_BACK, true, true},
    }};
    const DepthSpec& ds = DepthSpecs[depth_mode & 7u];

    const DXGI_FORMAT color_fmt = hidden ? SelfTranslucentPass::ColorFormat : HdrFormat;
    GraphicsPipelineDesc d{};
    d.vs = (skinned & 1u) ? Shaders::pfx_effect_skinned_vert_span
                          : Shaders::pfx_effect_unskinned_vert_span;
    d.ps = Shaders::pfx_effect_frag_span;
    d.color_formats = {&color_fmt, 1};
    d.depth_format = hidden ? SelfTranslucentPass::DepthFormat : DXGI_FORMAT_D32_FLOAT;
    d.cull = ds.cull;
    d.front_counter_clockwise = true;
    d.depth_test = ds.test;
    d.depth_write = ds.write && depth_writes;
    d.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
    d.custom_blend = true;
    d.blend_target = GameBlendDesc(blend);
    if (!hidden) {
        d.blend_target.SrcBlendAlpha = D3D12_BLEND_ZERO;
        d.blend_target.DestBlendAlpha = D3D12_BLEND_BLEND_FACTOR;
        d.blend_target.BlendOpAlpha = D3D12_BLEND_OP_ADD;
    }
    return t_->context->pipelines->GetOrCreateGraphics(d);
}

void EffectsPass::DrawRuns(CommandList& list, const Scene::EffectHeader& frame, const u8* data,
                           u64 address, u32 first_list, u32 end_list, bool hidden,
                           bool depth_writes, CoreState::Ref point_light_grid,
                           const PfxLayoutPass& pass_in) {
    if (frame.runs == 0 || frame.runs > Scene::MaxEffectDraws)
        return;
    auto* index = Meshes::IndexBuffer();
    if (!index)
        return;
    D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                               DXGI_FORMAT_R16_UINT};
    list.SetIndexBuffer(ib);

    const PfxLayout::EffectWaterPassTextures pass{pass_in.depth_srv, pass_in.behind_srv,
                                                  pass_in.near_shadow, pass_in.far_shadow};
    list.SetPassConstants(&pass, sizeof(pass));

    const auto draws = ToBatchRef(CoreState::Unpack(address + Scene::EffectDrawsOffset));
    const auto lights = ToBatchRef(CoreState::Unpack(address + Scene::ParticleLightOffset));
    const auto point_lights = ToBatchRef(CoreState::Unpack(address + Scene::PointLightsOffset));
    const auto grid = ToBatchRef(point_light_grid);

    const Pipeline* bound = nullptr;
    for (u32 r = 0; r < frame.runs; ++r) {
        Scene::EffectRun run{};
        std::memcpy(&run, data + Scene::EffectRunsOffset + u64{r} * sizeof(run), sizeof(run));
        if (run.list < first_list || run.list >= end_list || run.count == 0)
            continue;
        if (u64{run.first} + run.count > Scene::MaxEffectDraws)
            continue;
        Pipeline* p = GetPipeline(hidden, run.skinned, run.blend, run.depth_mode, depth_writes);
        if (!p)
            continue;
        if (p != bound) {
            bound = p;
            list.SetPipeline(*p);
        }
        for (u32 i = 0; i < run.count; ++i) {
            Scene::Command cmd{};
            std::memcpy(&cmd,
                        data + Scene::EffectCommandsOffset + u64(run.first + i) * sizeof(cmd),
                        sizeof(cmd));
            if (cmd.index_count == 0 || cmd.instance_count == 0)
                continue;
            const PfxLayout::EffectWaterDrawRoot root{draws, lights, point_lights, grid,
                                                      cmd.first_instance, 0};
            list.SetDrawConstants(&root, sizeof(root));
            list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count, cmd.first_index,
                                            cmd.vertex_offset, 0);
        }
    }
}

void EffectsPass::RecordHidden(CommandList& list, const Scene::Header& h, const u8* data,
                               u64 address, CoreState::Ref point_light_grid,
                               const CoreState::TextureRoot& shadows, u32 collision_depth_srv,
                               u32 behind_srv) {
    if (!t_ || h.effects.runs == 0)
        return;
    DrawRuns(list, h.effects, data, address, 0, 2, true, true, point_light_grid,
             {collision_depth_srv, behind_srv, shadows.near_shadow, shadows.far_shadow});
}

void EffectsPass::RecordList(CommandList& list, const Scene::Header& h, const u8* data, u64 address,
                             u32 effect_list, CoreState::Ref point_light_grid,
                             const CoreState::TextureRoot& shadows, u32 behind_srv) {
    if (!t_ || (h.effects.lists & (1u << effect_list)) == 0)
        return;
    auto& t = *t_;

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
    const auto read_depth = static_cast<D3D12_RESOURCE_STATES>(
        D3D12_RESOURCE_STATE_DEPTH_READ | D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE);
    t.To(list, CoreTargets::Depth, read_depth);

    const auto hdr_rtv = t.Rtv(CoreTargets::Hdr);
    const auto ro_dsv = t.ReadOnlyDsv();
    t.Bind(list);
    list.list->OMSetRenderTargets(1, &hdr_rtv, FALSE, &ro_dsv);

    const float blend_factor[4]{0.f, 0.f, 0.f, effect_list == ListTopMost ? 0.f : 1.f};
    list.list->OMSetBlendFactor(blend_factor);

    DrawRuns(list, h.effects, data, address, effect_list, effect_list + 1, false, false,
             point_light_grid,
             {t.Srv(CoreTargets::Depth), behind_srv, shadows.near_shadow, shadows.far_shadow});

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
}

// ---------------------------------------------------------------------------
// EnemiesPass
// ---------------------------------------------------------------------------

bool EnemiesPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    auto* dev = c.device->device.Get();

    const std::array<std::span<const u8>, Scene::EnemyLists> vs{
        Shaders::pfx_enemy_vert_span,      Shaders::pfx_enemy_skinned_vert_span,
        Shaders::pfx_enemy_boss_vert_span, Shaders::pfx_enemy_boss_skinned_vert_span,
        Shaders::pfx_enemy_core_vert_span, Shaders::pfx_enemy_core_skinned_vert_span,
        Shaders::pfx_enemy_core_vert_span, Shaders::pfx_enemy_core_skinned_vert_span,
        Shaders::pfx_enemy_core_vert_span, Shaders::pfx_enemy_core_skinned_vert_span,
    };
    const std::array<std::span<const u8>, Scene::EnemyLists> ps{
        Shaders::pfx_enemy_frag_span,            Shaders::pfx_enemy_frag_span,
        Shaders::pfx_enemy_boss_frag_span,       Shaders::pfx_enemy_boss_frag_span,
        Shaders::pfx_enemy_core_frag_span,       Shaders::pfx_enemy_core_frag_span,
        Shaders::pfx_enemy_core_frag_span,       Shaders::pfx_enemy_core_frag_span,
        Shaders::pfx_enemy_core_alpha_frag_span, Shaders::pfx_enemy_core_alpha_frag_span,
    };

    for (u32 i = 0; i < Scene::EnemySelfTranslucentLists; ++i) {
        GraphicsPipelineDesc d{};
        d.vs = vs[i];
        d.ps = ps[i];
        d.color_formats = {&HdrFormat, 1};
        d.depth_format = DXGI_FORMAT_D32_FLOAT;
        d.cull = D3D12_CULL_MODE_BACK;
        d.front_counter_clockwise = true;
        d.depth_test = true;
        d.depth_write = true;
        d.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
        if (!CreateGraphicsPipeline(dev, *c.root, d, forward_[i]))
            return false;

        GraphicsPipelineDesc dd = d;
        dd.ps = {};
        dd.color_formats = {};
        if (!CreateGraphicsPipeline(dev, *c.root, dd, depth_[i]))
            return false;
    }

    const DXGI_FORMAT st_fmt = SelfTranslucentPass::ColorFormat;
    for (u32 i = Scene::EnemySelfTranslucentLists; i < Scene::EnemyAlphaLists; ++i) {
        GraphicsPipelineDesc d{};
        d.vs = vs[i];
        d.ps = ps[i];
        d.color_formats = {&st_fmt, 1};
        d.depth_format = SelfTranslucentPass::DepthFormat;
        d.cull = D3D12_CULL_MODE_NONE;
        d.front_counter_clockwise = true;
        d.depth_test = true;
        d.depth_write = true;
        d.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
        d.stencil = true;
        d.stencil_replace = true;
        if (!CreateGraphicsPipeline(dev, *c.root, d, forward_[i]))
            return false;
    }

    for (u32 i = Scene::EnemyAlphaLists; i < Scene::EnemyLists; ++i) {
        GraphicsPipelineDesc d{};
        d.vs = vs[i];
        d.ps = ps[i];
        d.color_formats = {&HdrFormat, 1};
        d.depth_format = DXGI_FORMAT_D32_FLOAT;
        d.cull = D3D12_CULL_MODE_BACK;
        d.front_counter_clockwise = true;
        d.depth_test = true;
        d.depth_write = false;
        d.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
        d.alpha_blend = true;
        d.keep_target_alpha = true;
        if (!CreateGraphicsPipeline(dev, *c.root, d, forward_[i]))
            return false;
    }

    return true;
}

void EnemiesPass::Stop() {
    for (auto& p : forward_)
        p = {};
    for (auto& p : depth_)
        p = {};
    t_ = nullptr;
}

bool EnemiesPass::HasSelfTranslucent(const Scene::Header& h) noexcept {
    return h.enemy_commands[Scene::EnemySelfTranslucentLists] +
               h.enemy_commands[Scene::EnemySelfTranslucentLists + 1] !=
           0;
}

void EnemiesPass::DrawRange(CommandList& list, const Scene::Header& h, const u8* data, u64 address,
                            CoreState::Ref point_light_grid, const Pipeline* pipelines,
                            u32 first_list, u32 end_list, u32 self_translucent_color_srv) {
    if (!t_)
        return;
    u32 total = 0;
    for (u32 l = first_list; l < end_list; ++l)
        total += h.enemy_commands[l];
    if (total == 0)
        return;

    auto* index = Meshes::IndexBuffer();
    if (!index)
        return;
    D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                               DXGI_FORMAT_R16_UINT};
    list.SetIndexBuffer(ib);

    const PfxLayout::EnemyPassTextures pass{self_translucent_color_srv};
    list.SetPassConstants(&pass, sizeof(pass));

    const auto draws = ToBatchRef(CoreState::Unpack(address + Scene::EnemyDrawsOffset));
    const auto point_lights = ToBatchRef(CoreState::Unpack(address + Scene::PointLightsOffset));
    const auto grid = ToBatchRef(point_light_grid);

    for (u32 l = first_list; l < end_list; ++l) {
        const u32 count = h.enemy_commands[l];
        if (count == 0 || count > Scene::MaxEnemyDraws)
            continue;
        list.SetPipeline(pipelines[l]);
        const u64 base =
            Scene::EnemyCommandsOffset + u64{l} * Scene::MaxEnemyDraws * sizeof(Scene::Command);
        for (u32 i = 0; i < count; ++i) {
            Scene::Command cmd{};
            std::memcpy(&cmd, data + base + u64{i} * sizeof(cmd), sizeof(cmd));
            if (cmd.index_count == 0 || cmd.instance_count == 0)
                continue;
            const PfxLayout::EnemyDrawRoot root{draws, point_lights, grid, cmd.first_instance, 0};
            list.SetDrawConstants(&root, sizeof(root));
            list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count, cmd.first_index,
                                            cmd.vertex_offset, 0);
        }
    }
}

void EnemiesPass::RecordSelfTranslucent(CommandList& list, const Scene::Header& h, const u8* data,
                                        u64 address, CoreState::Ref point_light_grid) {
    if (!HasSelfTranslucent(h))
        return;
    list.list->OMSetStencilRef(3);
    DrawRange(list, h, data, address, point_light_grid, forward_.data(),
              Scene::EnemySelfTranslucentLists, Scene::EnemyAlphaLists, 0);
}

void EnemiesPass::RecordDepth(CommandList& list, const Scene::Header& h, const u8* data,
                              u64 address, CoreState::Ref point_light_grid) {
    DrawRange(list, h, data, address, point_light_grid, depth_.data(), 0,
              Scene::EnemySelfTranslucentLists, 0);
}

void EnemiesPass::RecordForward(CommandList& list, const Scene::Header& h, const u8* data,
                                u64 address, CoreState::Ref point_light_grid,
                                u32 self_translucent_color_srv) {
    DrawRange(list, h, data, address, point_light_grid, forward_.data(), 0,
              Scene::EnemySelfTranslucentLists, self_translucent_color_srv);
}

void EnemiesPass::RecordAlpha(CommandList& list, const Scene::Header& h, const u8* data,
                              u64 address, CoreState::Ref point_light_grid) {
    DrawRange(list, h, data, address, point_light_grid, forward_.data(), Scene::EnemyAlphaLists,
              Scene::EnemyLists, 0);
}

} // namespace Gr2Port::D3D12
