// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include "graphics/gr2port_d3d12/post_fx_d3d12.h"

#include <algorithm>
#include <cstring>

#include "bloom_blur_frag.h"
#include "bloom_depth_frag.h"
#include "bloom_extract_frag.h"
#include "character_vert.h"
#include "fullscreen_vert.h"
#include "graphics/gr2port/meshes.h"
#include "graphics/gr2port_d3d12/pfx_shader_layout.h"
#include "graphics/gr2port_d3d12/shader_batch_layout.h"
#include "graphics/gr2port_d3d12/world_d3d12.h"
#include "motion_blur_neighbor_comp.h"
#include "motion_blur_tile_comp.h"
#include "motion_blur_vert.h"
#include "pfx_motion_blur_compress_comp.h"
#include "pfx_motion_blur_frag.h"
#include "vision_frag.h"

namespace Gr2Port::D3D12 {

namespace {
constexpr auto Rest = static_cast<D3D12_RESOURCE_STATES>(
    D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE | D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
constexpr DXGI_FORMAT HdrFormat = DXGI_FORMAT_R16G16B16A16_FLOAT;
constexpr u32 TileW = 64;
constexpr u32 TileH = 60;

constexpr ShaderBatch::Ref ToBatchRef(CoreState::Ref r) {
    return {r.arena, r.offset};
}
} // namespace

// ---------------------------------------------------------------------------
// BloomPass
// ---------------------------------------------------------------------------

u32 BloomPass::BloomSrv() const noexcept {
    if (!ran_ || !t_)
        return t_ ? t_->Srv(CoreTargets::Black) : 0;
    return bloom_srv_[current_idx_].index;
}

bool BloomPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    auto* dev = c.device->device.Get();

    D3D12_DESCRIPTOR_HEAP_DESC heap{};
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    heap.NumDescriptors = 3;
    if (FAILED(dev->CreateDescriptorHeap(&heap, IID_PPV_ARGS(rtv_heap_.GetAddressOf()))))
        return false;
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_DSV;
    heap.NumDescriptors = 1;
    if (FAILED(dev->CreateDescriptorHeap(&heap, IID_PPV_ARGS(dsv_heap_.GetAddressOf()))))
        return false;

    for (auto& s : bloom_srv_) {
        s = c.heap->AllocateSrv();
        if (!s)
            return false;
    }

    GraphicsPipelineDesc ext{};
    ext.vs = Shaders::fullscreen_vert_span;
    ext.ps = Shaders::bloom_extract_frag_span;
    ext.color_formats = {&HdrFormat, 1};
    ext.depth_test = false;
    ext.depth_write = false;
    if (!CreateGraphicsPipeline(dev, *c.root, ext, extract_gfx_))
        return false;

    GraphicsPipelineDesc blr = ext;
    blr.ps = Shaders::bloom_blur_frag_span;
    if (!CreateGraphicsPipeline(dev, *c.root, blr, blur_gfx_))
        return false;

    GraphicsPipelineDesc dc{};
    dc.vs = Shaders::fullscreen_vert_span;
    dc.ps = Shaders::bloom_depth_frag_span;
    dc.color_formats = {&HdrFormat, 1};
    dc.depth_format = DXGI_FORMAT_D32_FLOAT;
    dc.depth_test = true;
    dc.depth_write = true;
    dc.depth_compare = D3D12_COMPARISON_FUNC_ALWAYS;
    dc.custom_blend = true;
    dc.blend_target.BlendEnable = FALSE;
    dc.blend_target.RenderTargetWriteMask = 0;
    if (!CreateGraphicsPipeline(dev, *c.root, dc, depth_copy_gfx_))
        return false;

    GraphicsPipelineDesc vg{};
    vg.vs = Shaders::character_vert_span;
    vg.ps = Shaders::vision_frag_span;
    vg.color_formats = {&HdrFormat, 1};
    vg.depth_format = DXGI_FORMAT_D32_FLOAT;
    vg.cull = D3D12_CULL_MODE_BACK;
    vg.front_counter_clockwise = true;
    vg.depth_test = true;
    vg.depth_write = false;
    vg.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
    vg.custom_blend = true;
    vg.blend_target.BlendEnable = TRUE;
    vg.blend_target.SrcBlend = D3D12_BLEND_BLEND_FACTOR;
    vg.blend_target.DestBlend = D3D12_BLEND_ONE;
    vg.blend_target.BlendOp = D3D12_BLEND_OP_ADD;
    vg.blend_target.SrcBlendAlpha = D3D12_BLEND_ZERO;
    vg.blend_target.DestBlendAlpha = D3D12_BLEND_ONE;
    vg.blend_target.BlendOpAlpha = D3D12_BLEND_OP_ADD;
    vg.blend_target.RenderTargetWriteMask = D3D12_COLOR_WRITE_ENABLE_ALL;
    return CreateGraphicsPipeline(dev, *c.root, vg, vision_glow_gfx_);
}

bool BloomPass::Resize(u32 w, u32 h) {
    if (scene_w_ == w && scene_h_ == h && bloom_[0])
        return true;
    auto& c = *t_->context;
    auto* dev = c.device->device.Get();

    bloom_w_ = std::max(w / 4u, 1u);
    bloom_h_ = std::max(h / 4u, 1u);

    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    desc.Width = bloom_w_;
    desc.Height = bloom_h_;
    desc.DepthOrArraySize = 1;
    desc.MipLevels = 1;
    desc.Format = HdrFormat;
    desc.SampleDesc.Count = 1;
    desc.Flags = D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET;

    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = HdrFormat;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;

    auto rtv = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
    for (u32 i = 0; i < 3; ++i) {
        bloom_[i] = c.allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);
        if (!bloom_[i])
            return false;
        bloom_state_[i] = Rest;
        dev->CreateRenderTargetView(bloom_[i].Get(), nullptr, rtv);
        rtv.ptr += c.device->rtv_descriptor_size;
        c.heap->WriteTexture(bloom_srv_[i], bloom_[i].Get(), srv);
    }

    D3D12_RESOURCE_DESC ddesc = desc;
    ddesc.Format = DXGI_FORMAT_D32_FLOAT;
    ddesc.Flags = D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL;
    glow_depth_ = c.allocator->CreateResource(ddesc, D3D12_HEAP_TYPE_DEFAULT,
                                              D3D12_RESOURCE_STATE_DEPTH_WRITE);
    if (!glow_depth_)
        return false;
    glow_depth_state_ = D3D12_RESOURCE_STATE_DEPTH_WRITE;
    dev->CreateDepthStencilView(glow_depth_.Get(), nullptr,
                                dsv_heap_->GetCPUDescriptorHandleForHeapStart());

    scene_w_ = w;
    scene_h_ = h;
    cleared_ = false;
    ran_ = false;
    return true;
}

void BloomPass::Stop() {
    for (auto& b : bloom_)
        b.Reset();
    glow_depth_.Reset();
    rtv_heap_.Reset();
    dsv_heap_.Reset();
    extract_gfx_ = {};
    blur_gfx_ = {};
    depth_copy_gfx_ = {};
    vision_glow_gfx_ = {};
    scene_w_ = scene_h_ = bloom_w_ = bloom_h_ = 0;
    cleared_ = false;
    ran_ = false;
    t_ = nullptr;
}

void BloomPass::Record(CommandList& list, const Scene::Header& h, const u8* data, u64 address,
                       const GlowFn& character_glow) {
    if (!t_ || !bloom_[0])
        return;
    auto& t = *t_;
    const auto rtv_at = [&](u32 idx) {
        auto r = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
        r.ptr += size_t(idx) * t.context->device->rtv_descriptor_size;
        return r;
    };
    const auto bloom_to = [&](u32 idx, D3D12_RESOURCE_STATES st) {
        if (bloom_state_[idx] != st) {
            list.Transition(bloom_[idx].Get(), bloom_state_[idx], st);
            bloom_state_[idx] = st;
        }
    };

    if (!cleared_) {
        cleared_ = true;
        const float z[4]{};
        for (u32 i = 0; i < 3; ++i) {
            bloom_to(i, D3D12_RESOURCE_STATE_RENDER_TARGET);
            list.list->ClearRenderTargetView(rtv_at(i), z, 0, nullptr);
            bloom_to(i, Rest);
        }
    }

    if ((h.bloom & Scene::BloomOn) == 0) {
        ran_ = false;
        return;
    }

    t.To(list, CoreTargets::Hdr, Rest);
    t.To(list, CoreTargets::Depth, Rest);
    t.Bind(list);
    list.SetViewport(bloom_w_, bloom_h_);

    const u32 current = ran_ ? (current_idx_ + 1u) % 3u : 0u;
    const u32 next = (current + 1u) % 3u;
    const u32 last = (current + 2u) % 3u;
    const auto grade = ToBatchRef(CoreState::Unpack(address + Scene::GradeOffset));

    // 1. Extract bright pass into bloom_[current]
    struct ExtractRoot {
        ShaderBatch::Ref grade;
        float scene_pixel[2];
        u32 pad[2]{};
    };
    bloom_to(current, D3D12_RESOURCE_STATE_RENDER_TARGET);
    auto cur_rtv = rtv_at(current);
    list.list->OMSetRenderTargets(1, &cur_rtv, FALSE, nullptr);
    list.SetPipeline(extract_gfx_);
    const ExtractRoot ext_root{grade, {1.f / scene_w_, 1.f / scene_h_}, {}};
    const u32 ext_pass[4]{t.Srv(CoreTargets::Hdr), t.Srv(CoreTargets::Depth), 0, 0};
    list.SetDrawConstants(&ext_root, sizeof(ext_root));
    list.SetPassConstants(ext_pass, sizeof(ext_pass));
    list.DrawFullscreen();

    // 2. VisionGlow + CharacterGlow against quarter-res downsampled depth
    const u32 vglow_count = h.draw_commands[static_cast<u32>(Scene::DrawList::VisionGlow)];
    const u32 cglow_count = h.draw_commands[static_cast<u32>(Scene::DrawList::CharacterGlow)];
    if (vglow_count != 0 || cglow_count != 0) {
        const auto dsv = dsv_heap_->GetCPUDescriptorHandleForHeapStart();
        list.list->OMSetRenderTargets(1, &cur_rtv, FALSE, &dsv);
        list.SetPipeline(depth_copy_gfx_);
        const u32 dc_pass[4]{t.Srv(CoreTargets::Depth), 0, 0, 0};
        list.SetPassConstants(dc_pass, sizeof(dc_pass));
        list.DrawFullscreen();

        if (vglow_count != 0) {
            auto* index = Meshes::IndexBuffer();
            if (index) {
                D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(),
                                           u32(index->GetDesc().Width), DXGI_FORMAT_R16_UINT};
                list.SetIndexBuffer(ib);
                list.SetPipeline(vision_glow_gfx_);
                const auto draws = CoreState::Unpack(address + Scene::DrawsOffset);
                const auto characters = CoreState::Unpack(address + Scene::CharactersOffset);
                const auto decals = CoreState::Unpack(address + Scene::DecalsOffset);
                const auto light = CoreState::Unpack(address + Scene::LightOffset);
                const auto pt_lights = CoreState::Unpack(address + Scene::PointLightsOffset);
                const u32 first = Scene::FirstCommand(h, Scene::DrawList::VisionGlow);
                for (u32 i = 0; i < vglow_count; ++i) {
                    Scene::Command cmd{};
                    std::memcpy(&cmd, data + Scene::CommandsOffset() + u64(first + i) * sizeof(cmd),
                                sizeof(cmd));
                    if (cmd.index_count == 0 || cmd.first_instance >= h.draws)
                        continue;
                    Scene::Draw draw{};
                    std::memcpy(&draw,
                                data + Scene::DrawsOffset + u64(cmd.first_instance) * sizeof(draw),
                                sizeof(draw));
                    float glow_factor = 1.f;
                    if (draw.material > 0 && draw.material <= h.characters) {
                        Scene::Character ch{};
                        std::memcpy(&ch,
                                    data + Scene::CharactersOffset +
                                        u64(draw.material - 1u) * sizeof(ch),
                                    sizeof(ch));
                        std::memcpy(&glow_factor, &ch.pixel_constants[9], sizeof(float));
                    }
                    const float bf[4]{glow_factor, glow_factor, glow_factor, glow_factor};
                    list.list->OMSetBlendFactor(bf);
                    const CoreState::CharacterRoot croot{
                        draws, characters, decals, light, {1.f / bloom_w_, 1.f / bloom_h_},
                        pt_lights, {}, 0, cmd.first_instance};
                    list.SetDrawConstants(&croot, sizeof(croot));
                    list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count,
                                                    cmd.first_index, cmd.vertex_offset, 0);
                }
            }
        }
        if (cglow_count != 0 && character_glow)
            character_glow(list, bloom_w_, bloom_h_);
    }

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    bloom_to(current, Rest);

    // 3. Horizontal blur: bloom_[current] -> bloom_[next]
    struct BlurRoot {
        ShaderBatch::Ref grade;
        float step[2];
        u32 feedback;
        u32 pad;
    };
    bloom_to(next, D3D12_RESOURCE_STATE_RENDER_TARGET);
    auto next_rtv = rtv_at(next);
    list.list->OMSetRenderTargets(1, &next_rtv, FALSE, nullptr);
    list.SetPipeline(blur_gfx_);
    const BlurRoot blur_h{grade, {1.f / bloom_w_, 0.f}, 0u, 0u};
    const u32 pass_h[4]{bloom_srv_[current].index, bloom_srv_[last].index, 0, 0};
    list.SetDrawConstants(&blur_h, sizeof(blur_h));
    list.SetPassConstants(pass_h, sizeof(pass_h));
    list.DrawFullscreen();
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    bloom_to(next, Rest);

    // 4. Vertical blur (+ temporal feedback): bloom_[next] -> bloom_[current]
    bloom_to(current, D3D12_RESOURCE_STATE_RENDER_TARGET);
    list.list->OMSetRenderTargets(1, &cur_rtv, FALSE, nullptr);
    const u32 fb = (ran_ && (h.bloom & Scene::BloomFeedback) != 0) ? 1u : 0u;
    const BlurRoot blur_v{grade, {0.f, 1.f / bloom_h_}, fb, 0u};
    const u32 pass_v[4]{bloom_srv_[next].index, bloom_srv_[last].index, 0, 0};
    list.SetDrawConstants(&blur_v, sizeof(blur_v));
    list.SetPassConstants(pass_v, sizeof(pass_v));
    list.DrawFullscreen();
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    bloom_to(current, Rest);

    list.SetViewport(scene_w_, scene_h_);
    current_idx_ = current;
    ran_ = true;
}

// ---------------------------------------------------------------------------
// MotionBlurPass
// ---------------------------------------------------------------------------

bool MotionBlurPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    auto* dev = c.device->device.Get();

    D3D12_DESCRIPTOR_HEAP_DESC heap{};
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    heap.NumDescriptors = 1;
    if (FAILED(dev->CreateDescriptorHeap(&heap, IID_PPV_ARGS(rtv_heap_.GetAddressOf()))))
        return false;

    tile_raw_srv_ = c.heap->AllocateSrv();
    tile_raw_uav_ = c.heap->AllocateSrv();
    neighbor_raw_uav_ = c.heap->AllocateSrv();
    neighbor_tex_srv_ = c.heap->AllocateSrv();
    compressed_tex_srv_ = c.heap->AllocateSrv();
    second_hdr_srv_ = c.heap->AllocateSrv();
    if (!tile_raw_srv_ || !tile_raw_uav_ || !neighbor_raw_uav_ || !neighbor_tex_srv_ ||
        !compressed_tex_srv_ || !second_hdr_srv_)
        return false;

    // Fixed-size 64x60 tile buffers & texture
    const auto tfp = ShaderBatch::Rgba32Scratch({TileW, TileH});
    tile_raw_ = c.allocator->CreateBuffer(tfp.bytes, D3D12_HEAP_TYPE_DEFAULT,
                                          D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS, Rest);
    neighbor_raw_ = c.allocator->CreateBuffer(tfp.bytes, D3D12_HEAP_TYPE_DEFAULT,
                                              D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS, Rest);
    if (!tile_raw_ || !neighbor_raw_)
        return false;
    tile_raw_state_ = Rest;
    neighbor_raw_state_ = Rest;
    c.heap->WriteBuffer(tile_raw_srv_, tile_raw_.Get(), 0, u32(tfp.bytes / 4), 0);
    c.heap->WriteBufferUav(tile_raw_uav_, tile_raw_.Get(), 0, u32(tfp.bytes / 4), 0);
    c.heap->WriteBufferUav(neighbor_raw_uav_, neighbor_raw_.Get(), 0, u32(tfp.bytes / 4), 0);

    D3D12_RESOURCE_DESC ntex{};
    ntex.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    ntex.Width = TileW;
    ntex.Height = TileH;
    ntex.DepthOrArraySize = 1;
    ntex.MipLevels = 1;
    ntex.Format = DXGI_FORMAT_R32G32B32A32_FLOAT;
    ntex.SampleDesc.Count = 1;
    neighbor_tex_ = c.allocator->CreateResource(ntex, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!neighbor_tex_)
        return false;
    neighbor_tex_state_ = Rest;
    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = DXGI_FORMAT_R32G32B32A32_FLOAT;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(neighbor_tex_srv_, neighbor_tex_.Get(), srv);

    if (!CreateComputePipeline(dev, *c.root, Shaders::pfx_motion_blur_compress_comp_span,
                               compress_comp_) ||
        !CreateComputePipeline(dev, *c.root, Shaders::motion_blur_tile_comp_span, tile_comp_) ||
        !CreateComputePipeline(dev, *c.root, Shaders::motion_blur_neighbor_comp_span,
                               neighbor_comp_))
        return false;

    GraphicsPipelineDesc rd{};
    rd.vs = Shaders::motion_blur_vert_span;
    rd.ps = Shaders::pfx_motion_blur_frag_span;
    rd.color_formats = {&HdrFormat, 1};
    rd.depth_test = false;
    rd.depth_write = false;
    return CreateGraphicsPipeline(dev, *c.root, rd, reconstruct_gfx_);
}

bool MotionBlurPass::Resize(u32 w, u32 h) {
    if (width_ == w && height_ == h && compressed_tex_ && second_hdr_)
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
    compressed_tex_ = c.allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);

    desc.Flags = D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET;
    second_hdr_ = c.allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!compressed_tex_ || !second_hdr_)
        return false;

    compressed_tex_state_ = Rest;
    second_hdr_state_ = Rest;

    c.device->device->CreateRenderTargetView(second_hdr_.Get(), nullptr,
                                             rtv_heap_->GetCPUDescriptorHandleForHeapStart());
    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = HdrFormat;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(compressed_tex_srv_, compressed_tex_.Get(), srv);
    c.heap->WriteTexture(second_hdr_srv_, second_hdr_.Get(), srv);

    width_ = w;
    height_ = h;
    return true;
}

void MotionBlurPass::Stop() {
    tile_raw_.Reset();
    neighbor_raw_.Reset();
    neighbor_tex_.Reset();
    compressed_tex_.Reset();
    second_hdr_.Reset();
    rtv_heap_.Reset();
    compress_comp_ = {};
    tile_comp_ = {};
    neighbor_comp_ = {};
    reconstruct_gfx_ = {};
    width_ = height_ = 0;
    t_ = nullptr;
}

void MotionBlurPass::Record(CommandList& list, const u8* data, u64 address, u32 velocity_raw_srv,
                            u32 velocity_tex_srv, u32 char_depth_srv) {
    if (!t_ || !compressed_tex_ || !second_hdr_ || !t_->raw_scratch)
        return;
    Scene::MotionBlur mb{};
    std::memcpy(&mb, data + Scene::MotionBlurOffset, sizeof(mb));
    if (mb.velocity_scale <= 0.0f)
        return;

    auto& t = *t_;
    t.To(list, CoreTargets::Hdr, Rest);
    t.To(list, CoreTargets::Depth, Rest);
    t.Bind(list);

    // 1. Compress velocity + depth -> raw_scratch (RGBA16F, 8B/px) -> compressed_tex_
    const u32 comp_pitch = u32(Residency::Align(u64(width_) * 8u, 256u));
    t.RawScratchTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    list.SetPipeline(compress_comp_);
    const PfxLayout::RawImageComputePfxRoot comp_root{
        ToBatchRef(CoreState::Unpack(address + Scene::MotionBlurOffset)),
        t.raw_scratch_uav.index,
        comp_pitch,
        0u,
    };
    const PfxLayout::MbCompressPassTextures comp_pass{velocity_tex_srv, t.Srv(CoreTargets::Depth)};
    list.SetDrawConstants(&comp_root, sizeof(comp_root));
    list.SetPassConstants(&comp_pass, sizeof(comp_pass));
    list.Dispatch((width_ + 15u) / 16u, (height_ + 15u) / 16u, 1);
    t.Uav(list, t.raw_scratch.Get());

    t.RawScratchTo(list, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list.Transition(compressed_tex_.Get(), compressed_tex_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    {
        D3D12_TEXTURE_COPY_LOCATION src{};
        src.pResource = t.raw_scratch.Get();
        src.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
        src.PlacedFootprint.Footprint = {HdrFormat, width_, height_, 1, comp_pitch};
        D3D12_TEXTURE_COPY_LOCATION dst{};
        dst.pResource = compressed_tex_.Get();
        dst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
        const D3D12_BOX box{0, 0, 0, width_, height_, 1};
        list.list->CopyTextureRegion(&dst, 0, 0, 0, &src, &box);
    }
    list.Transition(compressed_tex_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
    compressed_tex_state_ = Rest;

    // 2. Tile max (reads velocity_raw_srv) -> tile_raw_
    list.Transition(tile_raw_.Get(), tile_raw_state_, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    tile_raw_state_ = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
    list.SetPipeline(tile_comp_);
    const ShaderBatch::MotionTileRoot tile_root{
        {TileW, TileH}, ToBatchRef(CoreState::Unpack(address + Scene::MotionBlurOffset + 32u))};
    const u32 tile_pass[4]{velocity_raw_srv, tile_raw_uav_.index, 0, 0};
    list.SetDrawConstants(&tile_root, sizeof(tile_root));
    list.SetPassConstants(tile_pass, sizeof(tile_pass));
    list.Dispatch(TileW, TileH, 1);
    t.Uav(list, tile_raw_.Get());
    list.Transition(tile_raw_.Get(), tile_raw_state_, Rest);
    tile_raw_state_ = Rest;

    // 3. Neighbor max -> neighbor_raw_ -> neighbor_tex_
    list.Transition(neighbor_raw_.Get(), neighbor_raw_state_,
                    D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    neighbor_raw_state_ = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
    list.SetPipeline(neighbor_comp_);
    const ShaderBatch::MotionNeighborRoot nb_root{{TileW, TileH}};
    const u32 nb_pass[4]{tile_raw_srv_.index, neighbor_raw_uav_.index, 0, 0};
    list.SetDrawConstants(&nb_root, sizeof(nb_root));
    list.SetPassConstants(nb_pass, sizeof(nb_pass));
    list.Dispatch(TileW, TileH, 1);
    t.Uav(list, neighbor_raw_.Get());

    list.Transition(neighbor_raw_.Get(), neighbor_raw_state_, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list.Transition(neighbor_tex_.Get(), neighbor_tex_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    {
        const auto tfp = ShaderBatch::Rgba32Scratch({TileW, TileH});
        D3D12_TEXTURE_COPY_LOCATION src{};
        src.pResource = neighbor_raw_.Get();
        src.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
        src.PlacedFootprint.Footprint = {DXGI_FORMAT_R32G32B32A32_FLOAT, TileW, TileH, 1,
                                         tfp.row_pitch};
        D3D12_TEXTURE_COPY_LOCATION dst{};
        dst.pResource = neighbor_tex_.Get();
        dst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
        const D3D12_BOX box{0, 0, 0, TileW, TileH, 1};
        list.list->CopyTextureRegion(&dst, 0, 0, 0, &src, &box);
    }
    list.Transition(neighbor_raw_.Get(), D3D12_RESOURCE_STATE_COPY_SOURCE, Rest);
    list.Transition(neighbor_tex_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
    neighbor_raw_state_ = Rest;
    neighbor_tex_state_ = Rest;

    // 4. Two-pass fullscreen reconstruction: Hdr -> second_hdr_ -> Hdr
    const PfxLayout::MotionBlurPfxRoot rec_root{
        ToBatchRef(CoreState::Unpack(address + Scene::MotionBlurOffset + 64u)), char_depth_srv, 0u};
    list.SetPipeline(reconstruct_gfx_);
    list.SetDrawConstants(&rec_root, sizeof(rec_root));

    list.Transition(second_hdr_.Get(), second_hdr_state_, D3D12_RESOURCE_STATE_RENDER_TARGET);
    second_hdr_state_ = D3D12_RESOURCE_STATE_RENDER_TARGET;
    const auto sec_rtv = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
    list.list->OMSetRenderTargets(1, &sec_rtv, FALSE, nullptr);
    const PfxLayout::MotionBlurPassTextures pass1{
        t.Srv(CoreTargets::Hdr), neighbor_tex_srv_.index, compressed_tex_srv_.index,
        t.Srv(CoreTargets::Depth)};
    list.SetPassConstants(&pass1, sizeof(pass1));
    list.DrawFullscreen();
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    list.Transition(second_hdr_.Get(), second_hdr_state_, Rest);
    second_hdr_state_ = Rest;

    t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
    const auto hdr_rtv = t.Rtv(CoreTargets::Hdr);
    list.list->OMSetRenderTargets(1, &hdr_rtv, FALSE, nullptr);
    const PfxLayout::MotionBlurPassTextures pass2{
        second_hdr_srv_.index, neighbor_tex_srv_.index, compressed_tex_srv_.index,
        t.Srv(CoreTargets::Depth)};
    list.SetPassConstants(&pass2, sizeof(pass2));
    list.DrawFullscreen();
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    t.To(list, CoreTargets::Hdr, Rest);
}

} // namespace Gr2Port::D3D12
