// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include "graphics/gr2port_d3d12/forward_passes_d3d12.h"

#include <cstring>

#include "contour_frag.h"
#include "contour_geom.h"
#include "contour_vert.h"
#include "glass_frag.h"
#include "glass_vert.h"
#include "graphics/gr2port/meshes.h"
#include "graphics/gr2port_d3d12/pfx_shader_layout.h"
#include "graphics/gr2port_d3d12/shader_batch_layout.h"
#include "graphics/gr2port_d3d12/world_d3d12.h"
#include "pfx_character_glass_frag.h"
#include "pfx_character_glass_skinned_vert.h"
#include "pfx_character_glass_vert.h"
#include "pfx_water_frag.h"
#include "pfx_water_vert.h"
#include "self_translucent_frag.h"
#include "self_translucent_vert.h"

namespace Gr2Port::D3D12 {

namespace {
constexpr auto Rest = static_cast<D3D12_RESOURCE_STATES>(
    D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE | D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
constexpr DXGI_FORMAT HdrFormat = DXGI_FORMAT_R16G16B16A16_FLOAT;

constexpr ShaderBatch::Ref ToBatchRef(CoreState::Ref r) {
    return {r.arena, r.offset};
}
} // namespace

D3D12_RENDER_TARGET_BLEND_DESC GameBlendDesc(u32 mode) {
    struct Entry {
        D3D12_BLEND sc, dc, sa, da;
        D3D12_BLEND_OP oc, oa;
    };
    constexpr std::array<Entry, 8> Modes{{
        {D3D12_BLEND_ONE, D3D12_BLEND_INV_SRC_ALPHA, D3D12_BLEND_ZERO, D3D12_BLEND_ONE,
         D3D12_BLEND_OP_ADD, D3D12_BLEND_OP_ADD},
        {D3D12_BLEND_DEST_COLOR, D3D12_BLEND_ONE, D3D12_BLEND_ZERO, D3D12_BLEND_ONE,
         D3D12_BLEND_OP_ADD, D3D12_BLEND_OP_ADD},
        {D3D12_BLEND_ONE, D3D12_BLEND_ONE, D3D12_BLEND_ZERO, D3D12_BLEND_ONE,
         D3D12_BLEND_OP_REV_SUBTRACT, D3D12_BLEND_OP_ADD},
        {D3D12_BLEND_ONE, D3D12_BLEND_ONE, D3D12_BLEND_ZERO, D3D12_BLEND_ONE, D3D12_BLEND_OP_ADD,
         D3D12_BLEND_OP_ADD},
        {D3D12_BLEND_ONE, D3D12_BLEND_INV_SRC_ALPHA, D3D12_BLEND_ONE, D3D12_BLEND_INV_SRC_ALPHA,
         D3D12_BLEND_OP_ADD, D3D12_BLEND_OP_REV_SUBTRACT},
        {D3D12_BLEND_DEST_COLOR, D3D12_BLEND_ONE, D3D12_BLEND_ONE, D3D12_BLEND_INV_SRC_ALPHA,
         D3D12_BLEND_OP_ADD, D3D12_BLEND_OP_REV_SUBTRACT},
        {D3D12_BLEND_ONE, D3D12_BLEND_ONE, D3D12_BLEND_ONE, D3D12_BLEND_INV_SRC_ALPHA,
         D3D12_BLEND_OP_REV_SUBTRACT, D3D12_BLEND_OP_REV_SUBTRACT},
        {D3D12_BLEND_INV_DEST_COLOR, D3D12_BLEND_INV_SRC_ALPHA, D3D12_BLEND_ZERO, D3D12_BLEND_ONE,
         D3D12_BLEND_OP_ADD, D3D12_BLEND_OP_ADD},
    }};
    const Entry& e = Modes[mode & 7u];
    D3D12_RENDER_TARGET_BLEND_DESC d{};
    d.BlendEnable = TRUE;
    d.SrcBlend = e.sc;
    d.DestBlend = e.dc;
    d.BlendOp = e.oc;
    d.SrcBlendAlpha = e.sa;
    d.DestBlendAlpha = e.da;
    d.BlendOpAlpha = e.oa;
    d.RenderTargetWriteMask = D3D12_COLOR_WRITE_ENABLE_ALL;
    return d;
}

// ---------------------------------------------------------------------------
// SelfTranslucentPass
// ---------------------------------------------------------------------------

bool SelfTranslucentPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;

    D3D12_DESCRIPTOR_HEAP_DESC heap{};
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    heap.NumDescriptors = 1;
    if (FAILED(
            c.device->device->CreateDescriptorHeap(&heap, IID_PPV_ARGS(rtv_heap_.GetAddressOf()))))
        return false;
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_DSV;
    if (FAILED(
            c.device->device->CreateDescriptorHeap(&heap, IID_PPV_ARGS(dsv_heap_.GetAddressOf()))))
        return false;

    color_srv_ = c.heap->AllocateSrv();
    depth_srv_ = c.heap->AllocateSrv();
    if (!color_srv_ || !depth_srv_)
        return false;

    const DXGI_FORMAT fmt = ColorFormat;
    GraphicsPipelineDesc desc{};
    desc.vs = Shaders::self_translucent_vert_span;
    desc.ps = Shaders::self_translucent_frag_span;
    desc.color_formats = {&fmt, 1};
    desc.depth_format = DepthFormat;
    desc.cull = D3D12_CULL_MODE_FRONT;
    desc.front_counter_clockwise = true;
    desc.depth_test = true;
    desc.depth_write = true;
    desc.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
    desc.stencil = true;
    desc.stencil_replace = true;
    return CreateGraphicsPipeline(c.device->device.Get(), *c.root, desc, skin_pipeline_);
}

bool SelfTranslucentPass::Resize(u32 w, u32 h) {
    if (width_ == w && height_ == h && color_ && depth_)
        return true;
    auto& c = *t_->context;

    D3D12_RESOURCE_DESC cdesc{};
    cdesc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    cdesc.Width = w;
    cdesc.Height = h;
    cdesc.DepthOrArraySize = 1;
    cdesc.MipLevels = 1;
    cdesc.Format = ColorFormat;
    cdesc.SampleDesc.Count = 1;
    cdesc.Flags = D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET;
    color_ = c.allocator->CreateResource(cdesc, D3D12_HEAP_TYPE_DEFAULT, Rest);

    D3D12_RESOURCE_DESC ddesc = cdesc;
    ddesc.Format = DXGI_FORMAT_R32G8X24_TYPELESS;
    ddesc.Flags = D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL;
    depth_ = c.allocator->CreateResource(ddesc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!color_ || !depth_)
        return false;

    color_state_ = Rest;
    depth_state_ = Rest;

    c.device->device->CreateRenderTargetView(color_.Get(), nullptr,
                                             rtv_heap_->GetCPUDescriptorHandleForHeapStart());
    D3D12_DEPTH_STENCIL_VIEW_DESC dsv{};
    dsv.Format = DepthFormat;
    dsv.ViewDimension = D3D12_DSV_DIMENSION_TEXTURE2D;
    c.device->device->CreateDepthStencilView(depth_.Get(), &dsv,
                                             dsv_heap_->GetCPUDescriptorHandleForHeapStart());

    D3D12_SHADER_RESOURCE_VIEW_DESC csrv{};
    csrv.Format = ColorFormat;
    csrv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    csrv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    csrv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(color_srv_, color_.Get(), csrv);

    D3D12_SHADER_RESOURCE_VIEW_DESC dsrv = csrv;
    dsrv.Format = DXGI_FORMAT_R32_FLOAT_X8X24_TYPELESS;
    c.heap->WriteTexture(depth_srv_, depth_.Get(), dsrv);

    width_ = w;
    height_ = h;
    cleared_ = false;
    return true;
}

void SelfTranslucentPass::Stop() {
    color_.Reset();
    depth_.Reset();
    rtv_heap_.Reset();
    dsv_heap_.Reset();
    skin_pipeline_ = {};
    width_ = height_ = 0;
    cleared_ = false;
    t_ = nullptr;
}

void SelfTranslucentPass::Record(CommandList& list, const Scene::Header& h, const u8* data,
                                 u64 address, bool has_extra_bodies, const InnerFn& inner_draws) {
    if (!t_ || !color_ || !depth_)
        return;

    const u32 first_list = static_cast<u32>(Scene::DrawList::SelfTranslucent1);
    u32 bodies = has_extra_bodies ? 1u : 0u;
    for (u32 i = 0; i < Scene::SelfTranslucentLists; ++i)
        bodies += h.draw_commands[first_list + i];
    if (bodies == 0 && cleared_)
        return;
    cleared_ = (bodies == 0);

    list.Transition(color_.Get(), color_state_, D3D12_RESOURCE_STATE_RENDER_TARGET);
    list.Transition(depth_.Get(), depth_state_, D3D12_RESOURCE_STATE_DEPTH_WRITE);
    color_state_ = D3D12_RESOURCE_STATE_RENDER_TARGET;
    depth_state_ = D3D12_RESOURCE_STATE_DEPTH_WRITE;

    const auto rtv = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
    const auto dsv = dsv_heap_->GetCPUDescriptorHandleForHeapStart();
    const float clear_col[4]{0.f, 0.f, 0.f, 0.f};
    list.list->ClearRenderTargetView(rtv, clear_col, 0, nullptr);
    list.list->ClearDepthStencilView(
        dsv, static_cast<D3D12_CLEAR_FLAGS>(D3D12_CLEAR_FLAG_DEPTH | D3D12_CLEAR_FLAG_STENCIL),
        0.0f, 0, 0, nullptr);

    if (bodies != 0) {
        t_->Bind(list);
        list.list->OMSetRenderTargets(1, &rtv, FALSE, &dsv);

        auto* index = Meshes::IndexBuffer();
        if (index) {
            D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                                       DXGI_FORMAT_R16_UINT};
            list.SetIndexBuffer(ib);
            list.SetPipeline(skin_pipeline_);
            const auto draws = CoreState::Unpack(address + Scene::DrawsOffset);
            for (u32 s = 0; s < Scene::SelfTranslucentLists; ++s) {
                const u32 count = h.draw_commands[first_list + s];
                if (count == 0)
                    continue;
                list.list->OMSetStencilRef(s + 1);
                const u32 first =
                    Scene::FirstCommand(h, static_cast<Scene::DrawList>(first_list + s));
                for (u32 i = 0; i < count; ++i) {
                    Scene::Command cmd{};
                    std::memcpy(&cmd, data + Scene::CommandsOffset() + u64(first + i) * sizeof(cmd),
                                sizeof(cmd));
                    if (cmd.index_count == 0 || cmd.first_instance >= h.draws)
                        continue;
                    const CoreState::LambertRoot root{draws, {}, cmd.first_instance};
                    list.SetDrawConstants(&root, sizeof(root));
                    list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count,
                                                    cmd.first_index, cmd.vertex_offset, 0);
                }
            }
        }

        if (inner_draws)
            inner_draws(list, rtv, dsv);

        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    }

    list.Transition(color_.Get(), color_state_, Rest);
    list.Transition(depth_.Get(), depth_state_, Rest);
    color_state_ = Rest;
    depth_state_ = Rest;
}

// ---------------------------------------------------------------------------
// CharacterGlassPass
// ---------------------------------------------------------------------------

bool CharacterGlassPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    const std::array<std::span<const u8>, 2> vs{Shaders::pfx_character_glass_vert_span,
                                                Shaders::pfx_character_glass_skinned_vert_span};
    for (u32 skinned = 0; skinned < 2; ++skinned) {
        for (u32 mode = 0; mode < 8; ++mode) {
            GraphicsPipelineDesc d{};
            d.vs = vs[skinned];
            d.ps = Shaders::pfx_character_glass_frag_span;
            d.color_formats = {&HdrFormat, 1};
            d.depth_format = DXGI_FORMAT_D32_FLOAT;
            d.cull = D3D12_CULL_MODE_BACK;
            d.front_counter_clockwise = true;
            d.depth_test = true;
            d.depth_write = false;
            d.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
            d.custom_blend = true;
            d.blend_target = GameBlendDesc(mode);
            d.blend_target.SrcBlendAlpha = D3D12_BLEND_ZERO;
            d.blend_target.DestBlendAlpha = D3D12_BLEND_ONE;
            d.blend_target.BlendOpAlpha = D3D12_BLEND_OP_ADD;
            if (!CreateGraphicsPipeline(c.device->device.Get(), *c.root, d,
                                        pipelines_[skinned][mode]))
                return false;
        }
    }
    return true;
}

void CharacterGlassPass::Stop() {
    for (auto& row : pipelines_)
        for (auto& p : row)
            p = {};
    t_ = nullptr;
}

void CharacterGlassPass::Record(CommandList& list, const Scene::Header& h, const u8* data,
                                u64 address, const CoreState::TextureRoot& shadows) {
    if (!t_ || h.character_glass == 0 || h.character_glass > Scene::MaxCharacterGlassDraws)
        return;
    auto* index = Meshes::IndexBuffer();
    if (!index)
        return;
    D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                               DXGI_FORMAT_R16_UINT};
    list.SetIndexBuffer(ib);

    const PfxLayout::CharacterGlassPassTextures pass{shadows.near_shadow, shadows.far_shadow};
    list.SetPassConstants(&pass, sizeof(pass));

    const auto draws = ToBatchRef(CoreState::Unpack(address + Scene::CharacterGlassDrawsOffset));
    const Pipeline* bound = nullptr;
    for (u32 i = 0; i < h.character_glass; ++i) {
        u32 state = 0;
        std::memcpy(&state, data + Scene::CharacterGlassStatesOffset + u64{i} * sizeof(u32),
                    sizeof(u32));
        Scene::Command cmd{};
        std::memcpy(&cmd, data + Scene::CharacterGlassCommandsOffset + u64{i} * sizeof(cmd),
                    sizeof(cmd));
        if (cmd.index_count == 0 || cmd.instance_count == 0)
            continue;

        const u32 skinned = (state & Scene::CharacterGlassSkinned) != 0 ? 1u : 0u;
        const Pipeline& p = pipelines_[skinned][state & 7u];
        if (&p != bound) {
            bound = &p;
            list.SetPipeline(p);
        }
        const PfxLayout::SimplePfxDrawRoot root{draws, cmd.first_instance, 0};
        list.SetDrawConstants(&root, sizeof(root));
        list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count, cmd.first_index,
                                        cmd.vertex_offset, 0);
    }
}

// ---------------------------------------------------------------------------
// ContoursPass
// ---------------------------------------------------------------------------

bool ContoursPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    GraphicsPipelineDesc d{};
    d.vs = Shaders::contour_vert_span;
    d.gs = Shaders::contour_geom_span;
    d.ps = Shaders::contour_frag_span;
    d.color_formats = {&HdrFormat, 1};
    d.depth_format = DXGI_FORMAT_D32_FLOAT;
    d.topology = D3D12_PRIMITIVE_TOPOLOGY_TYPE_TRIANGLE;
    d.ia_topology = D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST_ADJ;
    d.cull = D3D12_CULL_MODE_NONE;
    d.front_counter_clockwise = true;
    d.depth_test = true;
    d.depth_write = false;
    d.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
    d.alpha_blend = true;
    d.clear_target_alpha = true;
    return CreateGraphicsPipeline(c.device->device.Get(), *c.root, d, pipeline_);
}

void ContoursPass::Stop() {
    pipeline_ = {};
    t_ = nullptr;
}

void ContoursPass::Record(CommandList& list, const Scene::Header& h, const u8* data, u64 address) {
    if (!t_ || h.contours == 0 || h.contours > Scene::MaxContours)
        return;
    auto* index = Meshes::IndexBuffer();
    if (!index)
        return;
    D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                               DXGI_FORMAT_R16_UINT};
    list.SetIndexBuffer(ib);
    list.SetPipeline(pipeline_);

    struct ContourRoot {
        ShaderBatch::Ref contours;
        u32 contour_index;
        u32 pad[3]{};
    };
    static_assert(sizeof(ContourRoot) == 24);

    const auto contours = ToBatchRef(CoreState::Unpack(address + Scene::ContoursOffset));
    for (u32 i = 0; i < h.contours; ++i) {
        Scene::Command cmd{};
        std::memcpy(&cmd, data + Scene::ContourCommandsOffset + u64{i} * sizeof(cmd), sizeof(cmd));
        if (cmd.index_count == 0 || cmd.instance_count == 0)
            continue;
        const ContourRoot root{contours, i};
        list.SetDrawConstants(&root, sizeof(root));
        list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count, cmd.first_index,
                                        cmd.vertex_offset, 0);
    }
}

// ---------------------------------------------------------------------------
// GlassPass
// ---------------------------------------------------------------------------

bool GlassPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;

    D3D12_DESCRIPTOR_HEAP_DESC heap{};
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    heap.NumDescriptors = 1;
    if (FAILED(
            c.device->device->CreateDescriptorHeap(&heap, IID_PPV_ARGS(rtv_heap_.GetAddressOf()))))
        return false;

    behind_srv_ = c.heap->AllocateSrv();
    if (!behind_srv_)
        return false;

    GraphicsPipelineDesc d{};
    d.vs = Shaders::glass_vert_span;
    d.ps = Shaders::glass_frag_span;
    d.color_formats = {&HdrFormat, 1};
    d.depth_format = DXGI_FORMAT_D32_FLOAT;
    d.cull = D3D12_CULL_MODE_BACK;
    d.front_counter_clockwise = true;
    d.depth_test = true;
    d.depth_write = true;
    d.depth_compare = D3D12_COMPARISON_FUNC_GREATER;
    d.custom_blend = true;
    d.blend_target.BlendEnable = FALSE;
    d.blend_target.RenderTargetWriteMask =
        D3D12_COLOR_WRITE_ENABLE_RED | D3D12_COLOR_WRITE_ENABLE_GREEN |
        D3D12_COLOR_WRITE_ENABLE_BLUE;
    return CreateGraphicsPipeline(c.device->device.Get(), *c.root, d, pipeline_);
}

bool GlassPass::Resize(u32 w, u32 h) {
    if (width_ == w && height_ == h && behind_)
        return true;
    auto& c = *t_->context;
    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    desc.Width = w;
    desc.Height = h;
    desc.DepthOrArraySize = 1;
    desc.MipLevels = 1;
    desc.Format = HdrFormat;
    desc.SampleDesc.Count = 1;
    desc.Flags = D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET;
    behind_ = c.allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!behind_)
        return false;
    behind_state_ = Rest;
    c.device->device->CreateRenderTargetView(behind_.Get(), nullptr,
                                             rtv_heap_->GetCPUDescriptorHandleForHeapStart());
    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = HdrFormat;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(behind_srv_, behind_.Get(), srv);
    width_ = w;
    height_ = h;
    behind_cleared_ = false;
    return true;
}

void GlassPass::Stop() {
    behind_.Reset();
    rtv_heap_.Reset();
    pipeline_ = {};
    width_ = height_ = 0;
    behind_cleared_ = false;
    t_ = nullptr;
}

void GlassPass::RefreshBehind(CommandList& list) {
    if (!t_ || !behind_)
        return;
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    t_->To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list.Transition(behind_.Get(), behind_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    list.list->CopyResource(behind_.Get(), t_->targets[CoreTargets::Hdr].image.Get());
    list.Transition(behind_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
    behind_state_ = Rest;
    behind_cleared_ = true;
}

void GlassPass::Record(CommandList& list, const Scene::Header& h, const u8* data, u64 address,
                       CoreState::Ref light_ref, const CoreState::TextureRoot& shadows,
                       const FogApplyFn& apply_fog) {
    if (!t_ || !behind_)
        return;
    auto& t = *t_;
    const u32 count = h.draw_commands[static_cast<u32>(Scene::DrawList::Glass)];
    const bool readers = h.effects.background != 0 || h.effects.water_draws != 0;

    if (!behind_cleared_ && count == 0 && !readers) {
        list.Transition(behind_.Get(), behind_state_, D3D12_RESOURCE_STATE_RENDER_TARGET);
        const float clear[4]{};
        list.list->ClearRenderTargetView(rtv_heap_->GetCPUDescriptorHandleForHeapStart(), clear, 0,
                                         nullptr);
        list.Transition(behind_.Get(), D3D12_RESOURCE_STATE_RENDER_TARGET, Rest);
        behind_state_ = Rest;
        behind_cleared_ = true;
        return;
    }
    if (count == 0 && !readers)
        return;

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_COPY_SOURCE);
    t.To(list, CoreTargets::Depth, Rest);
    list.Transition(behind_.Get(), behind_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    list.list->CopyResource(behind_.Get(), t.targets[CoreTargets::Hdr].image.Get());

    list.Transition(behind_.Get(), D3D12_RESOURCE_STATE_COPY_DEST,
                    D3D12_RESOURCE_STATE_RENDER_TARGET);
    behind_state_ = D3D12_RESOURCE_STATE_RENDER_TARGET;
    const auto behind_rtv = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
    t.Bind(list);
    list.list->OMSetRenderTargets(1, &behind_rtv, FALSE, nullptr);
    if (apply_fog)
        apply_fog(list);
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    list.Transition(behind_.Get(), D3D12_RESOURCE_STATE_RENDER_TARGET, Rest);
    behind_state_ = Rest;
    behind_cleared_ = true;

    t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
    t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_DEPTH_WRITE);
    const auto hdr_rtv = t.Rtv(CoreTargets::Hdr);
    const auto dsv = t.Dsv();
    list.list->OMSetRenderTargets(1, &hdr_rtv, FALSE, &dsv);

    if (count == 0)
        return;
    auto* index = Meshes::IndexBuffer();
    if (!index)
        return;
    D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                               DXGI_FORMAT_R16_UINT};
    list.SetIndexBuffer(ib);
    list.SetPipeline(pipeline_);

    const u32 pass_tex[4]{shadows.near_shadow, shadows.far_shadow, behind_srv_.index, 0};
    list.SetPassConstants(pass_tex, sizeof(pass_tex));

    const auto draws = ToBatchRef(CoreState::Unpack(address + Scene::DrawsOffset));
    const auto materials = ToBatchRef(CoreState::Unpack(address + Scene::GlassMaterialsOffset));
    const auto light = ToBatchRef(light_ref);
    const u32 first = Scene::FirstCommand(h, Scene::DrawList::Glass);
    for (u32 i = 0; i < count; ++i) {
        Scene::Command cmd{};
        std::memcpy(&cmd, data + Scene::CommandsOffset() + u64(first + i) * sizeof(cmd),
                    sizeof(cmd));
        if (cmd.index_count == 0 || cmd.first_instance >= h.draws)
            continue;
        const ShaderBatch::GlassRoot root{draws, materials, light, 0, cmd.first_instance};
        list.SetDrawConstants(&root, sizeof(root));
        list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count, cmd.first_index,
                                        cmd.vertex_offset, 0);
    }
}

// ---------------------------------------------------------------------------
// WaterPass
// ---------------------------------------------------------------------------

bool WaterPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    depth_copy_srv_ = c.heap->AllocateSrv();
    if (!depth_copy_srv_)
        return false;

    GraphicsPipelineDesc d{};
    d.vs = Shaders::pfx_water_vert_span;
    d.ps = Shaders::pfx_water_frag_span;
    d.color_formats = {&HdrFormat, 1};
    d.depth_format = DXGI_FORMAT_D32_FLOAT;
    d.cull = D3D12_CULL_MODE_BACK;
    d.front_counter_clockwise = true;
    d.depth_test = true;
    d.depth_write = true;
    d.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
    d.custom_blend = true;
    d.blend_target.BlendEnable = FALSE;
    d.blend_target.RenderTargetWriteMask =
        D3D12_COLOR_WRITE_ENABLE_RED | D3D12_COLOR_WRITE_ENABLE_GREEN |
        D3D12_COLOR_WRITE_ENABLE_BLUE;
    return CreateGraphicsPipeline(c.device->device.Get(), *c.root, d, pipeline_);
}

bool WaterPass::Resize(u32 w, u32 h) {
    if (width_ == w && height_ == h && depth_copy_)
        return true;
    auto& c = *t_->context;
    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    desc.Width = w;
    desc.Height = h;
    desc.DepthOrArraySize = 1;
    desc.MipLevels = 1;
    desc.Format = DXGI_FORMAT_R32_TYPELESS;
    desc.SampleDesc.Count = 1;
    depth_copy_ = c.allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!depth_copy_)
        return false;
    depth_copy_state_ = Rest;

    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = DXGI_FORMAT_R32_FLOAT;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(depth_copy_srv_, depth_copy_.Get(), srv);
    width_ = w;
    height_ = h;
    return true;
}

void WaterPass::Stop() {
    depth_copy_.Reset();
    pipeline_ = {};
    width_ = height_ = 0;
    t_ = nullptr;
}

void WaterPass::Record(CommandList& list, const Scene::Header& h, const u8* data, u64 address,
                       CoreState::Ref point_light_grid, const CoreState::TextureRoot& shadows,
                       u32 behind_srv) {
    const u32 count = h.effects.water_draws;
    if (!t_ || !depth_copy_ || count == 0 || count > Scene::MaxWaterDraws)
        return;
    auto& t = *t_;
    auto* index = Meshes::IndexBuffer();
    if (!index)
        return;

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list.Transition(depth_copy_.Get(), depth_copy_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    list.list->CopyResource(depth_copy_.Get(), t.targets[CoreTargets::Depth].image.Get());
    list.Transition(depth_copy_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
    depth_copy_state_ = Rest;

    t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
    t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_DEPTH_WRITE);
    const auto hdr_rtv = t.Rtv(CoreTargets::Hdr);
    const auto dsv = t.Dsv();
    t.Bind(list);
    list.list->OMSetRenderTargets(1, &hdr_rtv, FALSE, &dsv);

    D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                               DXGI_FORMAT_R16_UINT};
    list.SetIndexBuffer(ib);
    list.SetPipeline(pipeline_);

    const PfxLayout::EffectWaterPassTextures pass{depth_copy_srv_.index, behind_srv,
                                                  shadows.near_shadow, shadows.far_shadow};
    list.SetPassConstants(&pass, sizeof(pass));

    const auto draws = ToBatchRef(CoreState::Unpack(address + Scene::WaterDrawsOffset));
    const auto lights = ToBatchRef(CoreState::Unpack(address + Scene::ParticleLightOffset));
    const auto point_lights = ToBatchRef(CoreState::Unpack(address + Scene::PointLightsOffset));
    const auto grid = ToBatchRef(point_light_grid);

    for (u32 i = 0; i < count; ++i) {
        Scene::Command cmd{};
        std::memcpy(&cmd, data + Scene::WaterCommandsOffset + u64{i} * sizeof(cmd), sizeof(cmd));
        if (cmd.index_count == 0 || cmd.instance_count == 0)
            continue;
        const PfxLayout::EffectWaterDrawRoot root{draws, lights, point_lights, grid,
                                                  cmd.first_instance, 0};
        list.SetDrawConstants(&root, sizeof(root));
        list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count, cmd.first_index,
                                        cmd.vertex_offset, 0);
    }
}

} // namespace Gr2Port::D3D12
