// SPDX-License-Identifier: GPL-2.0-or-later
#include "character_frag.h"
#include "character_vert.h"
#include "deferred_frag.h"
#include "fullscreen_vert.h"
#include "graphics/gr2port/deformers.h"
#include "graphics/gr2port/meshes.h"
#include "graphics/gr2port_d3d12/world_d3d12.h"
#include "interior_frag.h"
#include "lambert_frag.h"
#include "lambert_vert.h"
#include "vision_frag.h"
#include "world_alpha_frag.h"
#include "world_decal_frag.h"
#include "world_decal_vert.h"
#include "world_frag.h"
#include "world_lines_comp.h"
#include "world_vert.h"
namespace Gr2Port::D3D12 {
namespace {
constexpr auto Rest = static_cast<D3D12_RESOURCE_STATES>(
    D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE | D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
constexpr DXGI_FORMAT Surfaces[]{DXGI_FORMAT_R8G8B8A8_UNORM_SRGB, DXGI_FORMAT_R16G16_FLOAT,
                                 DXGI_FORMAT_R8G8B8A8_UNORM};
constexpr DXGI_FORMAT HdrFormat = DXGI_FORMAT_R16G16B16A16_FLOAT;
constexpr u32 UploadBytes = 4096;
} // namespace
bool CoreTargets::Start(ResidencyContext& c) {
    context = &c;
    D3D12_DESCRIPTOR_HEAP_DESC heap{};
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    heap.NumDescriptors = Count;
    if (FAILED(c.device->device->CreateDescriptorHeap(&heap, IID_PPV_ARGS(rtvs.GetAddressOf()))))
        return false;
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_DSV;
    heap.NumDescriptors = 2; // 0 = writable, 1 = read-only depth
    if (FAILED(c.device->device->CreateDescriptorHeap(&heap, IID_PPV_ARGS(dsvs.GetAddressOf()))))
        return false;
    for (auto& target : targets) {
        target.srv = c.heap->AllocateSrv();
        if (!target.srv)
            return false;
    }
    aa_uav = c.heap->AllocateSrv();
    raw_scratch_uav = c.heap->AllocateSrv();
    for (u32 i = 0; i < world_lines.size(); ++i) {
        world_lines_srv[i] = c.heap->AllocateSrv();
        world_lines_uav[i] = c.heap->AllocateSrv();
        if (!world_lines_srv[i] || !world_lines_uav[i])
            return false;
    }
    if (!aa_uav || !raw_scratch_uav)
        return false;
    meter = c.arenas->Allocate(ArenaKind::Scratch, 16);
    zero = c.arenas->Allocate(ArenaKind::Scratch, 16);
    // Bind safe comparison and point samplers before the per-scene shadow pass
    // replaces the comparison state with its forward-Z LESS_EQUAL sampler.
    D3D12_SAMPLER_DESC sampler{};
    sampler.Filter = D3D12_FILTER_COMPARISON_MIN_MAG_LINEAR_MIP_POINT;
    sampler.AddressU = sampler.AddressV = sampler.AddressW = D3D12_TEXTURE_ADDRESS_MODE_CLAMP;
    sampler.ComparisonFunc = D3D12_COMPARISON_FUNC_ALWAYS;
    sampler.MaxAnisotropy = 1;
    sampler.MaxLOD = D3D12_FLOAT32_MAX;
    c.heap->WriteSampler({4}, sampler);
    sampler.Filter = D3D12_FILTER_MIN_MAG_MIP_POINT;
    c.heap->WriteSampler({2}, sampler);
    return meter.size && zero.size && zero.ref.offset == meter.ref.offset + 16;
}
D3D12_CPU_DESCRIPTOR_HANDLE CoreTargets::Rtv(Image i) const {
    auto h = rtvs->GetCPUDescriptorHandleForHeapStart();
    h.ptr += size_t(i) * context->device->rtv_descriptor_size;
    return h;
}
D3D12_CPU_DESCRIPTOR_HANDLE CoreTargets::Dsv() const {
    return dsvs->GetCPUDescriptorHandleForHeapStart();
}
D3D12_CPU_DESCRIPTOR_HANDLE CoreTargets::ReadOnlyDsv() const {
    auto h = dsvs->GetCPUDescriptorHandleForHeapStart();
    h.ptr += context->device->dsv_descriptor_size;
    return h;
}
void CoreTargets::Bind(CommandList& list) const {
    list.SetRootSignature(*context->root);
    ID3D12DescriptorHeap* heaps[]{context->heap->SrvHeap(), context->heap->SamplerHeap()};
    list.list->SetDescriptorHeaps(2, heaps);
    list.SetArenaTable(*context->arenas, *context->heap);
    list.SetDescriptorTables(*context->heap);
    list.SetViewport(width, height);
    list.list->IASetPrimitiveTopology(D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST);
}
void CoreTargets::To(CommandList& list, Image i, D3D12_RESOURCE_STATES state) {
    auto& t = targets[i];
    if (t.state != state) {
        list.Transition(t.image.Get(), t.state, state);
        t.state = state;
    }
}
void CoreTargets::ScratchTo(CommandList& list, D3D12_RESOURCE_STATES state) {
    if (scratch_state != state) {
        list.Transition(context->arenas->Resource(ArenaKind::Scratch), scratch_state, state);
        scratch_state = state;
    }
}
void CoreTargets::RawScratchTo(CommandList& list, D3D12_RESOURCE_STATES state) {
    if (raw_scratch && raw_scratch_state != state) {
        list.Transition(raw_scratch.Get(), raw_scratch_state, state);
        raw_scratch_state = state;
    }
}
void CoreTargets::Uav(CommandList& list, ID3D12Resource* resource) const {
    D3D12_RESOURCE_BARRIER b{};
    b.Type = D3D12_RESOURCE_BARRIER_TYPE_UAV;
    b.UAV.pResource = resource;
    list.list->ResourceBarrier(1, &b);
}
bool CoreTargets::Resize(u32 w, u32 h) {
    if (!w || !h || w > 8192 || h > 8192)
        return false;
    const u64 lines_bytes = CoreState::WorldLinesBufferBytes(w, h);
    if (!lines_bytes)
        return false;
    if (width == w && height == h)
        return true;
    WaitForFence(*context->device, context->device->timeline_value);
    // Shared stable handles may be rewritten only after every old user retires.
    for (u32 i = 0; i < Count; ++i) {
        const auto image = static_cast<Image>(i);
        auto& t = targets[i];
        DXGI_FORMAT format = i == Depth               ? DXGI_FORMAT_R32_TYPELESS
                             : i <= Material          ? Surfaces[i - 1]
                             : i == Hdr || i == Black ? HdrFormat
                             : i == Picture           ? DXGI_FORMAT_R8G8B8A8_TYPELESS
                             : i >= White             ? DXGI_FORMAT_R32_FLOAT
                                                      : DXGI_FORMAT_R8G8B8A8_UNORM;
        D3D12_RESOURCE_DESC desc{};
        desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
        desc.Width = i >= White ? 1 : w;
        desc.Height = i >= White ? 1 : h;
        desc.DepthOrArraySize = i == ShadowArray ? 2 : 1;
        desc.MipLevels = 1;
        desc.Format = format;
        desc.SampleDesc.Count = 1;
        desc.Flags = i == Depth     ? D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL
                     : i == Picture ? D3D12_RESOURCE_FLAG_NONE
                                    : D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET;
        auto next = context->allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);
        if (!next)
            return false;
        t.image = std::move(next);
        t.state = Rest;
        D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
        srv.Format = i == Depth     ? DXGI_FORMAT_R32_FLOAT
                     : i == Picture ? DXGI_FORMAT_R8G8B8A8_UNORM_SRGB
                                    : format;
        srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        srv.ViewDimension =
            i == ShadowArray ? D3D12_SRV_DIMENSION_TEXTURE2DARRAY : D3D12_SRV_DIMENSION_TEXTURE2D;
        if (i == ShadowArray) {
            srv.Texture2DArray.MipLevels = 1;
            srv.Texture2DArray.ArraySize = 2;
        } else
            srv.Texture2D.MipLevels = 1;
        context->heap->WriteTexture(t.srv, t.image.Get(), srv);
        if (i == Depth) {
            D3D12_DEPTH_STENCIL_VIEW_DESC dsv{};
            dsv.Format = DXGI_FORMAT_D32_FLOAT;
            dsv.ViewDimension = D3D12_DSV_DIMENSION_TEXTURE2D;
            context->device->device->CreateDepthStencilView(t.image.Get(), &dsv, Dsv());
            dsv.Flags = D3D12_DSV_FLAG_READ_ONLY_DEPTH;
            context->device->device->CreateDepthStencilView(t.image.Get(), &dsv, ReadOnlyDsv());
        } else if (i != Picture)
            context->device->device->CreateRenderTargetView(t.image.Get(), nullptr, Rtv(image));
    }
    pitch = u32(Residency::Align(u64(w) * 4, 256));
    aa = context->allocator->CreateBuffer(u64(pitch) * h, D3D12_HEAP_TYPE_DEFAULT,
                                          D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS,
                                          D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    raw_scratch = context->allocator->CreateBuffer(
        lines_bytes, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS,
        D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    for (u32 i = 0; i < world_lines.size(); ++i) {
        world_lines[i] = context->allocator->CreateBuffer(
            lines_bytes, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS,
            D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        if (!world_lines[i])
            return false;
        context->heap->WriteBufferUav(world_lines_uav[i], world_lines[i].Get(), 0,
                                      static_cast<u32>(lines_bytes / 4), 0);
        context->heap->WriteBuffer(world_lines_srv[i], world_lines[i].Get(), 0,
                                   static_cast<u32>(lines_bytes / 4), 0);
        world_lines_state[i] = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
    }
    world_lines_initialized = false;
    if (!aa || !raw_scratch)
        return false;
    context->heap->WriteBufferUav(aa_uav, aa.Get(), 0, pitch * h / 4, 0);
    context->heap->WriteBufferUav(raw_scratch_uav, raw_scratch.Get(), 0,
                                  static_cast<u32>(lines_bytes / 4), 0);
    aa_state = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
    raw_scratch_state = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
    width = w;
    height = h;
    return true;
}
void CoreTargets::Stop() {
    for (auto& t : targets)
        t.image.Reset();
    aa.Reset();
    raw_scratch.Reset();
    for (auto& image : world_lines)
        image.Reset();
    rtvs.Reset();
    dsvs.Reset();
    context = nullptr;
    width = height = 0;
}
bool WorldRenderer::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    for (u32 i = 0; i < FramesInFlight; ++i) {
        frame_[i] = c.arenas->Allocate(ArenaKind::Scratch, sizeof(Scene::Light) + 32);
        if (!frame_[i].size || !uploads_[i].Create(c, UploadBytes))
            return false;
    }
    static_assert(sizeof(Scene::Light) + 64 < UploadBytes);
    for (u32 i = 0; i < pipelines_.size(); ++i) {
        GraphicsPipelineDesc d;
        d.front_counter_clockwise = true;
        d.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
        d.depth_test = d.depth_write = i < 4 || (i >= 5 && i <= 8);
        d.depth_format = d.depth_test ? DXGI_FORMAT_D32_FLOAT : DXGI_FORMAT_UNKNOWN;
        if (i < 4) {
            d.vs = Shaders::world_vert_span;
            d.ps = i < 2 ? Shaders::world_frag_span : Shaders::world_alpha_frag_span;
            d.color_formats = Surfaces;
            d.cull = (i & 1) ? D3D12_CULL_MODE_NONE : D3D12_CULL_MODE_BACK;
        } else if (i == 4) {
            d.vs = Shaders::world_decal_vert_span;
            d.ps = Shaders::world_decal_frag_span;
            d.color_formats = Surfaces;
            d.cull = D3D12_CULL_MODE_FRONT;
            d.alpha_blend = true;
            d.keep_target_alpha = true;
        } else {
            d.color_formats = {&HdrFormat, 1};
            d.vs = i == 7   ? Shaders::lambert_vert_span
                   : i == 9 ? Shaders::fullscreen_vert_span
                            : Shaders::character_vert_span;
            d.ps = i == 5   ? Shaders::character_frag_span
                   : i == 6 ? Shaders::interior_frag_span
                   : i == 7 ? Shaders::lambert_frag_span
                   : i == 8 ? Shaders::vision_frag_span
                            : Shaders::deferred_frag_span;
            d.cull = i == 9 ? D3D12_CULL_MODE_NONE : D3D12_CULL_MODE_BACK;
        }
        if (!CreateGraphicsPipeline(c.device->device.Get(), *c.root, d, pipelines_[i]))
            return false;
    }
    {
        GraphicsPipelineDesc gd{};
        gd.vs = Shaders::character_vert_span;
        gd.ps = Shaders::character_frag_span;
        gd.color_formats = {&HdrFormat, 1};
        gd.depth_format = DXGI_FORMAT_D32_FLOAT;
        gd.cull = D3D12_CULL_MODE_BACK;
        gd.front_counter_clockwise = true;
        gd.depth_test = true;
        gd.depth_write = false;
        gd.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
        gd.custom_blend = true;
        gd.blend_target.BlendEnable = TRUE;
        gd.blend_target.SrcBlend = D3D12_BLEND_BLEND_FACTOR;
        gd.blend_target.DestBlend = D3D12_BLEND_ONE;
        gd.blend_target.BlendOp = D3D12_BLEND_OP_ADD;
        gd.blend_target.SrcBlendAlpha = D3D12_BLEND_ZERO;
        gd.blend_target.DestBlendAlpha = D3D12_BLEND_ONE;
        gd.blend_target.BlendOpAlpha = D3D12_BLEND_OP_ADD;
        gd.blend_target.RenderTargetWriteMask = D3D12_COLOR_WRITE_ENABLE_ALL;
        if (!CreateGraphicsPipeline(c.device->device.Get(), *c.root, gd, character_glow_pipeline_))
            return false;
    }
    return point_lights_.Start(targets) && shadows_.Start(targets) &&
           vegetation_.Start(targets) && self_translucent_.Start(targets) &&
           character_glass_.Start(targets) && contours_.Start(targets) && glass_.Start(targets) &&
           water_.Start(targets) && metaballs_.Start(targets) && effects_.Start(targets) &&
           enemies_.Start(targets) && lighting_aux_.Start(targets) && fog_.Start(targets) &&
           particles_.Start(targets) &&
           CreateComputePipeline(c.device->device.Get(), *c.root, Shaders::world_lines_comp_span,
                                 world_lines_pipeline_) &&
           Deformers::Start(targets);
}
bool WorldRenderer::Resize(u32 w, u32 h) {
    return self_translucent_.Resize(w, h) && glass_.Resize(w, h) && water_.Resize(w, h) &&
           metaballs_.Resize(w, h) && lighting_aux_.Resize(w, h) && particles_.Resize(w, h);
}
bool WorldRenderer::Record(CommandList& list, const Scene::Header& h, const u8* data, u64 address,
                           u64 packet_offset, u32 slot, u64 fence, const SkyFn& record_sky) {
    recorded_draws_ = 0;
    current_scene_address_ = address;
    if (!CoreState::Header(h) || slot >= FramesInFlight || !Meshes::IndexBuffer())
        return false;
    auto& t = *t_;
    auto& c = *t.context;
    auto& upload = uploads_[slot];
    auto* scratch = c.arenas->Resource(ArenaKind::Scratch);
    std::memset(upload.cpu, 0, UploadBytes);
    const float initial[4]{0, 1, 1, 0};
    std::memcpy(upload.cpu, initial, 16);
    Scene::Light light{};
    std::memcpy(&light, data + Scene::LightOffset, sizeof(light));
    light.point_lights = h.point_lights;
    if (h.point_lights == 0)
        light.shadow_trace = 0;
    std::memcpy(upload.cpu + 32, &light, sizeof(light));

    t.ScratchTo(list, D3D12_RESOURCE_STATE_COPY_DEST);
    if (!t.initialized) {
        list.list->CopyBufferRegion(scratch, t.meter.ref.offset, upload.resource.Get(), 0, 32);
        t.initialized = true;
    }
    list.list->CopyBufferRegion(scratch, frame_[slot].ref.offset, upload.resource.Get(), 32,
                                sizeof(light));
    t.ScratchTo(list, Rest);

    t.Bind(list);
    for (auto image : {CoreTargets::White, CoreTargets::Black, CoreTargets::ShadowArray}) {
        t.To(list, image, D3D12_RESOURCE_STATE_RENDER_TARGET);
        const float v = image == CoreTargets::Black ? 0.f : 1.f;
        const float clear[]{v, v, v, v};
        list.list->ClearRenderTargetView(t.Rtv(image), clear, 0, nullptr);
        t.To(list, image, Rest);
    }

    const CoreState::Ref light_ref{frame_[slot].ref.arena, frame_[slot].ref.offset};

    // 1. Deformers, Vegetation compute, Particle simulation, PointLights
    Deformers::Record(list, h, address);
    vegetation_.RecordKernels(list, h, address, slot);
    particles_.RecordSimulation(list, h, data, address, c.arenas->Resource(ArenaKind::Scene),
                                packet_offset, slot, fence);
    point_lights_.Record(list, h, address);

    // 2. Cascade Shadows (+ Vegetation & Particle shadow casters)
    shadows_.Record(list, h, data, address,
                    [&](CommandList& cmd, u32 cascade, s32 bias_c, float bias_s) {
                        vegetation_.RecordShadow(cmd, h, data, address, cascade);
                        particles_.RecordShadows(cmd, h, data, address, point_lights_.Grid(),
                                                 fog_.ScatteredSrv(), cascade, bias_c, bias_s,
                                                 slot);
                    });

    // 3. SelfTranslucent subsurface buffer (+ Enemy, Effect hidden & Particle inner draws)
    const bool extra_st = (h.effects.lists & 0x3u) != 0 ||
                          EnemiesPass::HasSelfTranslucent(h) || h.particles.runs != 0;
    self_translucent_.Record(
        list, h, data, address, extra_st,
        [&](CommandList& cmd, D3D12_CPU_DESCRIPTOR_HANDLE, D3D12_CPU_DESCRIPTOR_HANDLE) {
            enemies_.RecordSelfTranslucent(cmd, h, data, address, point_lights_.Grid());
            effects_.RecordHidden(cmd, h, data, address, point_lights_.Grid(), shadows_.Textures(),
                                  particles_.CollisionDepthSrv(), glass_.BehindSrv());
            particles_.RecordSelfTranslucent(cmd, h, data, address, point_lights_.Grid(),
                                             fog_.ScatteredSrv(), slot);
        });

    // 4. G-buffer surfaces (World, Decals, Metaballs+blur, Vegetation, Collision backup, Particles)
    RecordSurfaces(list, h, data, address, slot);
    RecordWorldLines(list, slot);

    // 5. CharacterDepth, SSAO Occlusion, Velocity, ShadowTrace, Volumetric Fog compute
    lighting_aux_.RecordCharacterDepth(list, h, data, address, [&](CommandList& cmd) {
        enemies_.RecordDepth(cmd, h, data, address, point_lights_.Grid());
    });
    lighting_aux_.RecordOcclusionAndVelocity(list, t.width, t.height, light_ref);
    lighting_aux_.RecordShadowTrace(list, data, address, point_lights_.Grid());
    fog_.RecordVolumes(list, h, address, shadows_.Textures());

    // Upload resolved DeferredImages descriptor table into frame_[slot] + sizeof(Scene::Light)
    const u32 resolved_lines_idx = (world_lines_frame_ - 1u) & 1u;
    const auto deferred_imgs = CoreState::DeferredImages(
        t.Srv(CoreTargets::Depth), t.Srv(CoreTargets::Albedo), t.Srv(CoreTargets::Normal),
        t.Srv(CoreTargets::Material), t.world_lines_srv[resolved_lines_idx].index,
        lighting_aux_.OcclusionSrv(), lighting_aux_.TracedShadowSrv());
    std::memcpy(upload.cpu + 32 + sizeof(light), deferred_imgs.data(), sizeof(deferred_imgs));
    t.ScratchTo(list, D3D12_RESOURCE_STATE_COPY_DEST);
    list.list->CopyBufferRegion(scratch, frame_[slot].ref.offset + sizeof(light),
                                upload.resource.Get(), 32 + sizeof(light), sizeof(deferred_imgs));
    t.ScratchTo(list, Rest);

    // 6. Deferred lighting -> Hdr
    RecordLight(list, h, slot);

    // 7. Sky + Enemy alpha (lists 8..9) before transparent forward passes
    if (record_sky && h.sky != 0) {
        t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
        t.To(list, CoreTargets::Depth,
             static_cast<D3D12_RESOURCE_STATES>(D3D12_RESOURCE_STATE_DEPTH_READ | Rest));
        const auto hdr = t.Rtv(CoreTargets::Hdr);
        const auto ro_dsv = t.ReadOnlyDsv();
        list.list->OMSetRenderTargets(1, &hdr, FALSE, &ro_dsv);
        record_sky(list);
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    }

    // 8. Full Forward Shading & Volumetric Fog / Transparent Composite
    RecordForward(list, h, data, address, slot);

    // 9. Emitter albedo extraction & quarter-res color backup for next frame
    particles_.RecordEmitterColors(list, h, address, slot);
    return true;
}
void WorldRenderer::RecordWorldLines(CommandList& list, u32 slot) {
    auto& t = *t_;
    const CoreState::Ref light_ref{frame_[slot].ref.arena, frame_[slot].ref.offset};
    struct Root {
        CoreState::Ref light;
        u32 size[2];
        int frame;
        u32 lines;
        u32 history_valid;
    };
    static_assert(sizeof(Root) == 28);
    const u32 write = world_lines_frame_ & 1u;
    const u32 history = 1u - write;
    const Root root{light_ref, {t.width, t.height},
                    static_cast<int>(world_lines_frame_ % 0x7fffffffu),
                    t.world_lines_uav[write].index, t.world_lines_initialized ? 1u : 0u};
    const u32 textures[]{t.Srv(CoreTargets::Depth), t.Srv(CoreTargets::Normal),
                         t.world_lines_srv[history].index};
    t.Bind(list);
    if (t.world_lines_state[write] != D3D12_RESOURCE_STATE_UNORDERED_ACCESS) {
        list.Transition(t.world_lines[write].Get(), t.world_lines_state[write],
                        D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        t.world_lines_state[write] = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
    }
    list.SetPipeline(world_lines_pipeline_);
    list.SetDrawConstants(&root, sizeof(root));
    list.SetPassConstants(textures, sizeof(textures));
    list.Dispatch((t.width + 7) / 8, (t.height + 7) / 8, 1);
    t.Uav(list, t.world_lines[write].Get());
    list.Transition(t.world_lines[write].Get(), t.world_lines_state[write], Rest);
    t.world_lines_state[write] = Rest;
    t.world_lines_initialized = true;
    ++world_lines_frame_;
}
void WorldRenderer::DrawList(CommandList& list, const Scene::Header& h, const u8* data, u64 address,
                             u32 slot, u32 list_index, u32 pipeline) {
    auto& t = *t_;
    const CoreState::Ref light_ref{frame_[slot].ref.arena, frame_[slot].ref.offset};
    const auto draws = CoreState::Unpack(address + Scene::DrawsOffset),
               characters = CoreState::Unpack(address + Scene::CharactersOffset);
    auto* index = Meshes::IndexBuffer();
    D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                               DXGI_FORMAT_R16_UINT};
    list.SetIndexBuffer(ib);
    list.SetPipeline(pipelines_[pipeline]);
    const u32 first = Scene::FirstCommand(h, static_cast<Scene::DrawList>(list_index));
    for (u32 i = 0; i < h.draw_commands[list_index]; ++i) {
        Scene::Command cmd{};
        std::memcpy(&cmd, data + Scene::CommandsOffset() + u64(first + i) * sizeof(cmd),
                    sizeof(cmd));
        if (cmd.first_instance >= h.draws) {
            ++skipped_;
            continue;
        }
        Scene::Draw draw{};
        std::memcpy(&draw, data + Scene::DrawsOffset + u64(cmd.first_instance) * sizeof(draw),
                    sizeof(draw));
        if (!CoreState::Ready(draw, cmd, h.draws, ib.SizeInBytes / 2, h.characters, pipeline >= 5,
                              {t.context->arenas->Capacity(ArenaKind::Geometry),
                               t.context->arenas->Capacity(ArenaKind::Scene),
                               t.context->arenas->Capacity(ArenaKind::Skinning)}) ||
            (pipeline < 4 && draw.material > h.materials)) {
            ++skipped_;
            continue;
        }
        if (pipeline < 4) {
            const CoreState::WorldRoot root{
                draws, CoreState::Unpack(address + Scene::MaterialsOffset()),
                CoreState::Unpack(address + Scene::LayerMaterialsOffset()), cmd.first_instance};
            list.SetDrawConstants(&root, sizeof(root));
        } else if (pipeline == 7) {
            const CoreState::LambertRoot root{draws, characters, cmd.first_instance};
            list.SetDrawConstants(&root, sizeof(root));
        } else {
            const CoreState::CharacterRoot root{
                draws,
                characters,
                CoreState::Unpack(address + Scene::DecalsOffset),
                light_ref,
                {1.f / t.width, 1.f / t.height},
                CoreState::Unpack(current_scene_address_ + Scene::PointLightsOffset),
                point_lights_.Grid(),
                0,
                cmd.first_instance};
            list.SetDrawConstants(&root, sizeof(root));
        }
        list.list->DrawIndexedInstanced(cmd.index_count, 1, cmd.first_index, cmd.vertex_offset, 0);
        ++recorded_draws_;
    }
}
void WorldRenderer::RecordSurfaces(CommandList& list, const Scene::Header& h, const u8* data,
                                   u64 address, u32 slot) {
    auto& t = *t_;
    const CoreState::Ref light_ref{frame_[slot].ref.arena, frame_[slot].ref.offset};
    D3D12_CPU_DESCRIPTOR_HANDLE colors[]{t.Rtv(CoreTargets::Albedo), t.Rtv(CoreTargets::Normal),
                                         t.Rtv(CoreTargets::Material)};
    for (auto image : {CoreTargets::Albedo, CoreTargets::Normal, CoreTargets::Material}) {
        t.To(list, image, D3D12_RESOURCE_STATE_RENDER_TARGET);
        const float clear[4]{};
        list.list->ClearRenderTargetView(t.Rtv(image), clear, 0, nullptr);
    }
    t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_DEPTH_WRITE);
    const auto depth = t.Dsv();
    list.list->ClearDepthStencilView(depth, D3D12_CLEAR_FLAG_DEPTH, 0, 0, 0, nullptr);
    t.Bind(list);
    list.list->OMSetRenderTargets(3, colors, FALSE, &depth);
    for (u32 i = 0; i < 4; ++i)
        DrawList(list, h, data, address, slot, i, i);

    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    t.To(list, CoreTargets::Depth, Rest);
    if (h.world_decals) {
        t.Bind(list);
        list.list->OMSetRenderTargets(3, colors, FALSE, nullptr);
        list.SetPipeline(pipelines_[4]);
        const CoreState::DecalRoot root{CoreState::Unpack(address + Scene::WorldDecalsOffset),
                                        light_ref};
        list.SetDrawConstants(&root, sizeof(root));
        const u32 depth_srv = t.Srv(CoreTargets::Depth);
        list.SetPassConstants(&depth_srv, 4);
        list.list->DrawInstanced(36, h.world_decals, 0, 0);
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    }

    // Metaballs + separable normal blur
    if (h.metaballs != 0) {
        t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_DEPTH_WRITE);
        metaballs_.RecordSurfaces(list, h, data, address);
        metaballs_.RecordBlur(list, h);
    }

    // Vegetation G-buffer (branches, grass, leaves)
    if (h.branches != 0 || h.grass != 0 || h.leaves != 0) {
        for (auto image : {CoreTargets::Albedo, CoreTargets::Normal, CoreTargets::Material})
            t.To(list, image, D3D12_RESOURCE_STATE_RENDER_TARGET);
        t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_DEPTH_WRITE);
        t.Bind(list);
        list.list->OMSetRenderTargets(3, colors, FALSE, &depth);
        vegetation_.RecordSurfaces(list, h, data, address);
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    }

    // BackupCollisionBuffer (960x540 depth snapshot before mesh particles write depth)
    particles_.RecordCollisionBackup(list, slot);

    // G-buffer mesh/sprite particles
    if (h.particles.surface_runs != 0) {
        for (auto image : {CoreTargets::Albedo, CoreTargets::Normal, CoreTargets::Material})
            t.To(list, image, D3D12_RESOURCE_STATE_RENDER_TARGET);
        t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_DEPTH_WRITE);
        t.Bind(list);
        list.list->OMSetRenderTargets(3, colors, FALSE, &depth);
        particles_.RecordSurfaces(list, h, data, address, point_lights_.Grid(),
                                  fog_.ScatteredSrv(), slot);
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    }

    for (auto image : {CoreTargets::Albedo, CoreTargets::Normal, CoreTargets::Material})
        t.To(list, image, Rest);
    t.To(list, CoreTargets::Depth, Rest);
}
void WorldRenderer::RecordLight(CommandList& list, const Scene::Header& h, u32 slot) {
    auto& t = *t_;
    const CoreState::Ref light_ref{frame_[slot].ref.arena, frame_[slot].ref.offset};
    t.Bind(list);
    t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
    const auto hdr = t.Rtv(CoreTargets::Hdr);
    const float background[]{h.background[0], h.background[1], h.background[2], 0};
    list.list->ClearRenderTargetView(hdr, background, 0, nullptr);
    list.list->OMSetRenderTargets(1, &hdr, FALSE, nullptr);
    list.SetPipeline(pipelines_[9]);
    const CoreState::DeferredRoot deferred{
        light_ref,
        CoreState::Unpack(current_scene_address_ + Scene::PointLightsOffset),
        point_lights_.Grid(),
        {light_ref.arena, light_ref.offset + u32(sizeof(Scene::Light))}};
    list.SetDrawConstants(&deferred, sizeof(deferred));
    const CoreState::TextureRoot textures = shadows_.Textures();
    list.SetPassConstants(&textures, sizeof(textures));
    list.DrawFullscreen();
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
}
void WorldRenderer::RecordForward(CommandList& list, const Scene::Header& h, const u8* data,
                                  u64 address, u32 slot) {
    auto& t = *t_;
    const CoreState::Ref light_ref{frame_[slot].ref.arena, frame_[slot].ref.offset};
    const CoreState::TextureRoot sh_tex = shadows_.Textures();
    const CoreState::TextureRoot char_tex{sh_tex.near_shadow, sh_tex.far_shadow,
                                          self_translucent_.ColorSrv(),
                                          self_translucent_.DepthSrv()};

    const auto bind_hdr_depth = [&]() {
        t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
        t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_DEPTH_WRITE);
        const auto hdr = t.Rtv(CoreTargets::Hdr);
        const auto depth = t.Dsv();
        t.Bind(list);
        list.list->OMSetRenderTargets(1, &hdr, FALSE, &depth);
    };

    // Enemy alpha (8..9), Lambert (6), Enemies opaque/core (0..5)
    bind_hdr_depth();
    enemies_.RecordAlpha(list, h, data, address, point_lights_.Grid());
    list.SetPassConstants(&sh_tex, sizeof(sh_tex));
    DrawList(list, h, data, address, slot, 6u, 7u);
    enemies_.RecordForward(list, h, data, address, point_lights_.Grid(),
                           self_translucent_.ColorSrv());
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);

    // Low-path opaque particles
    particles_.RecordDraws(list, h, data, address, point_lights_.Grid(), fog_.ScatteredSrv(),
                           ParticleGroup::LowOpaque, slot);

    // Vision (7), Character (4), CharacterGlass, Contours, Interior (5)
    bind_hdr_depth();
    list.SetPassConstants(&sh_tex, sizeof(sh_tex));
    DrawList(list, h, data, address, slot, 7u, 8u);
    list.SetPassConstants(&char_tex, sizeof(char_tex));
    DrawList(list, h, data, address, slot, 4u, 5u);
    character_glass_.Record(list, h, data, address, sh_tex);
    contours_.Record(list, h, data, address);
    list.SetPassConstants(&sh_tex, sizeof(sh_tex));
    DrawList(list, h, data, address, slot, 5u, 6u);
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);

    // Effects TransparentBg (list 4)
    if ((h.effects.background & (1u << EffectsPass::ListTransparentBg)) != 0)
        glass_.RefreshBehind(list);
    effects_.RecordList(list, h, data, address, EffectsPass::ListTransparentBg,
                        point_lights_.Grid(), sh_tex, glass_.BehindSrv());

    // Low-path transparent particles
    particles_.RecordDraws(list, h, data, address, point_lights_.Grid(), fog_.ScatteredSrv(),
                           ParticleGroup::LowTransparent, slot);

    // Glass (snapshots behind_ + applies fog to behind_ + draws refractive glass)
    glass_.Record(list, h, data, address, light_ref, sh_tex,
                  [&](CommandList& cmd) { fog_.RecordApply(cmd, address); });

    // Water
    water_.Record(list, h, data, address, point_lights_.Grid(), sh_tex, glass_.BehindSrv());

    // Effects TransparentFg (list 5)
    if ((h.effects.background & (1u << EffectsPass::ListTransparentFg)) != 0)
        glass_.RefreshBehind(list);
    effects_.RecordList(list, h, data, address, EffectsPass::ListTransparentFg,
                        point_lights_.Grid(), sh_tex, glass_.BehindSrv());

    // Volumetric Fog apply over scene
    if (fog_.IsReady()) {
        t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
        t.To(list, CoreTargets::Depth, Rest);
        const auto hdr = t.Rtv(CoreTargets::Hdr);
        t.Bind(list);
        list.list->OMSetRenderTargets(1, &hdr, FALSE, nullptr);
        fog_.RecordApply(list, address);
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    }

    // High-path particles (AfterFog)
    particles_.RecordDraws(list, h, data, address, point_lights_.Grid(), fog_.ScatteredSrv(),
                           ParticleGroup::AfterFog, slot);

    // Effects TopMost (list 6)
    if ((h.effects.background & (1u << EffectsPass::ListTopMost)) != 0)
        glass_.RefreshBehind(list);
    effects_.RecordList(list, h, data, address, EffectsPass::ListTopMost, point_lights_.Grid(),
                        sh_tex, glass_.BehindSrv());
}
void WorldRenderer::RecordCharacterGlow(CommandList& list, const Scene::Header& h, const u8* data,
                                        u64 address, u32 slot, u32 bloom_w, u32 bloom_h) {
    if (!t_ || slot >= FramesInFlight)
        return;
    const u32 list_idx = static_cast<u32>(Scene::DrawList::CharacterGlow);
    const u32 count = h.draw_commands[list_idx];
    auto* index = Meshes::IndexBuffer();
    if (count == 0 || !index)
        return;
    t_->Bind(list);
    list.SetViewport(bloom_w, bloom_h);
    D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                               DXGI_FORMAT_R16_UINT};
    list.SetIndexBuffer(ib);
    list.SetPipeline(character_glow_pipeline_);
    const CoreState::TextureRoot sh_tex = shadows_.Textures();
    const CoreState::TextureRoot char_tex{sh_tex.near_shadow, sh_tex.far_shadow,
                                          self_translucent_.ColorSrv(),
                                          self_translucent_.DepthSrv()};
    list.SetPassConstants(&char_tex, sizeof(char_tex));

    const CoreState::Ref light_ref{frame_[slot].ref.arena, frame_[slot].ref.offset};
    const auto draws = CoreState::Unpack(address + Scene::DrawsOffset);
    const auto characters = CoreState::Unpack(address + Scene::CharactersOffset);
    const auto decals = CoreState::Unpack(address + Scene::DecalsOffset);
    const auto pt_lights = CoreState::Unpack(address + Scene::PointLightsOffset);
    const u32 first = Scene::FirstCommand(h, Scene::DrawList::CharacterGlow);

    for (u32 i = 0; i < count; ++i) {
        Scene::Command cmd{};
        std::memcpy(&cmd, data + Scene::CommandsOffset() + u64(first + i) * sizeof(cmd),
                    sizeof(cmd));
        if (cmd.index_count == 0 || cmd.first_instance >= h.draws)
            continue;
        Scene::Draw draw{};
        std::memcpy(&draw, data + Scene::DrawsOffset + u64(cmd.first_instance) * sizeof(draw),
                    sizeof(draw));
        float glow_val = 1.f;
        if (draw.material > 0 && draw.material <= h.characters) {
            Scene::Character ch{};
            std::memcpy(&ch, data + Scene::CharactersOffset + u64(draw.material - 1u) * sizeof(ch),
                        sizeof(ch));
            glow_val = ch.glow;
        }
        const float bf[4]{glow_val, glow_val, glow_val, glow_val};
        list.list->OMSetBlendFactor(bf);
        const CoreState::CharacterRoot root{draws,
                                            characters,
                                            decals,
                                            light_ref,
                                            {1.f / bloom_w, 1.f / bloom_h},
                                            pt_lights,
                                            point_lights_.Grid(),
                                            1u,
                                            cmd.first_instance};
        list.SetDrawConstants(&root, sizeof(root));
        list.list->DrawIndexedInstanced(cmd.index_count, 1, cmd.first_index, cmd.vertex_offset, 0);
    }
}
void WorldRenderer::Stop() {
    Deformers::Stop();
    particles_.Stop();
    fog_.Stop();
    lighting_aux_.Stop();
    enemies_.Stop();
    effects_.Stop();
    metaballs_.Stop();
    water_.Stop();
    glass_.Stop();
    contours_.Stop();
    character_glass_.Stop();
    self_translucent_.Stop();
    vegetation_.Stop();
    shadows_.Stop();
    point_lights_.Stop();
    for (auto& upload : uploads_) {
        upload.Unmap();
        upload.resource.Reset();
    }
    for (auto& p : pipelines_)
        p = {};
    character_glow_pipeline_ = {};
    world_lines_pipeline_ = {};
    world_lines_frame_ = 0;
    t_ = nullptr;
}
} // namespace Gr2Port::D3D12
