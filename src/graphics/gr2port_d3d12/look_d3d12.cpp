// SPDX-License-Identifier: GPL-2.0-or-later
#include "graphics/gr2port_d3d12/look_d3d12.h"
#include <cstring>
#include "antialias_off_comp.h"
#include "composite_frag.h"
#include "exposure_comp.h"
#include "fullscreen_vert.h"
#include "graphics/gr2port/settings.h"
#include "graphics/gr2port_d3d12/pfx_shader_layout.h"
#include "luminance_comp.h"
#include "pfx_antialias_comp.h"
#include "sky_frag.h"
#include "tonemap_frag.h"
namespace Gr2Port::D3D12 {
namespace {
constexpr auto Rest = static_cast<D3D12_RESOURCE_STATES>(
    D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE | D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
constexpr std::array<u32, 8> TileOffsets{0, 7, 6, 3, 1, 5, 2, 4};

struct AntialiasConstants {
    float size[2];
    float inverse_size[2];
    float source_scale[2];
    float low_frequency;
    float high_frequency;
};
static_assert(sizeof(AntialiasConstants) == 32);
} // namespace

bool LookRenderer::Start(CoreTargets& t) {
    t_ = &t;
    auto& c = *t.context;
    const auto& gfx_cfg = Settings::Get().graphics;
    aa_enabled_ = gfx_cfg.antialiasing;
    bloom_enabled_ = gfx_cfg.bloom;

    aa_history_srv_ = c.heap->AllocateSrv();
    aa_consts_ = c.arenas->Allocate(ArenaKind::Scene, sizeof(AntialiasConstants), 16);
    if (!aa_history_srv_ || !aa_consts_.cpu || aa_consts_.size < sizeof(AntialiasConstants))
        return false;

    auto graphics = [&](Pipeline& out, std::span<const u8> ps, DXGI_FORMAT format, bool sky) {
        GraphicsPipelineDesc d;
        d.vs = Shaders::fullscreen_vert_span;
        d.ps = ps;
        d.color_formats = {&format, 1};
        d.depth_test = sky;
        d.depth_write = false;
        d.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
        if (sky)
            d.depth_format = DXGI_FORMAT_D32_FLOAT;
        return CreateGraphicsPipeline(c.device->device.Get(), *c.root, d, out);
    };
    return bloom_.Start(t) && motion_blur_.Start(t) &&
           graphics(sky_, Shaders::sky_frag_span, DXGI_FORMAT_R16G16B16A16_FLOAT, true) &&
           graphics(tonemap_, Shaders::tonemap_frag_span, DXGI_FORMAT_R8G8B8A8_UNORM, false) &&
           graphics(composite_, Shaders::composite_frag_span, DXGI_FORMAT_R8G8B8A8_UNORM, false) &&
           CreateComputePipeline(c.device->device.Get(), *c.root, Shaders::luminance_comp_span,
                                 luminance_) &&
           CreateComputePipeline(c.device->device.Get(), *c.root, Shaders::exposure_comp_span,
                                 exposure_) &&
           CreateComputePipeline(c.device->device.Get(), *c.root, Shaders::pfx_antialias_comp_span,
                                 antialias_on_) &&
           CreateComputePipeline(c.device->device.Get(), *c.root, Shaders::antialias_off_comp_span,
                                 antialias_off_);
}

bool LookRenderer::Resize(u32 w, u32 h) {
    if (!bloom_.Resize(w, h) || !motion_blur_.Resize(w, h))
        return false;
    if (width_ == w && height_ == h && aa_history_)
        return true;
    auto& c = *t_->context;

    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    desc.Width = w;
    desc.Height = h;
    desc.DepthOrArraySize = 1;
    desc.MipLevels = 1;
    desc.Format = DXGI_FORMAT_R8G8B8A8_TYPELESS;
    desc.SampleDesc.Count = 1;
    aa_history_ = c.allocator->CreateResource(desc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!aa_history_)
        return false;
    aa_history_state_ = Rest;
    aa_history_ready_ = false;

    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = DXGI_FORMAT_R8G8B8A8_UNORM_SRGB;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(aa_history_srv_, aa_history_.Get(), srv);

    const float fw = static_cast<float>(w);
    const float fh = static_cast<float>(h);
    const AntialiasConstants consts{{fw, fh}, {1.f / fw, 1.f / fh}, {1.f, 1.f}, 1.3f, 0.6f};
    std::memcpy(aa_consts_.cpu, &consts, sizeof(consts));

    width_ = w;
    height_ = h;
    return true;
}

void LookRenderer::RecordSky(CommandList& list, const Scene::Header& h, u64 address) {
    if (!h.sky)
        return;
    t_->Bind(list);
    list.SetPipeline(sky_);
    const auto ref = CoreState::Unpack(address + Scene::SkyOffset);
    const u32 root[]{ref.arena, ref.offset, 0, 0, 0};
    list.SetDrawConstants(root, sizeof(root));
    list.DrawFullscreen();
}

void LookRenderer::RecordPost(CommandList& list, const Scene::Header& h, const u8* data,
                              u64 address, u32 velocity_raw_srv, u32 velocity_tex_srv,
                              u32 char_depth_srv, const BloomPass::GlowFn& character_glow) {
    auto& t = *t_;
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    t.To(list, CoreTargets::Depth, Rest);
    t.To(list, CoreTargets::Hdr, Rest);

    // 1. Auto-exposure meter (before Bloom & MotionBlur, matching Vulkan frame order)
    t.Bind(list);
    const CoreState::Ref meter{t.meter.ref.arena, t.meter.ref.offset};
    const auto grade = CoreState::Unpack(address + Scene::GradeOffset);
    t.ScratchTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    const u32 ox = TileOffsets[meter_frame_ & 7u];
    const u32 oy = TileOffsets[(meter_frame_ >> 3u) & 3u];
    ++meter_frame_;
    const CoreState::MeterRoot sample{meter, {t.width, t.height}, {ox, oy}};
    list.SetPipeline(luminance_);
    list.SetDrawConstants(&sample, sizeof(sample));
    const u32 scene = t.Srv(CoreTargets::Hdr);
    list.SetPassConstants(&scene, 4);
    list.Dispatch((t.width + 63) / 64, (t.height + 63) / 64, 1);
    auto* scratch = t.context->arenas->Resource(ArenaKind::Scratch);
    t.Uav(list, scratch);
    const float tiles = float((t.width + 7) / 8) * float((t.height + 7) / 8);
    const CoreState::ExposureRoot exposure{grade, meter, 1.f / tiles};
    list.SetPipeline(exposure_);
    list.SetDrawConstants(&exposure, sizeof(exposure));
    list.Dispatch(1, 1, 1);
    t.Uav(list, scratch);
    t.ScratchTo(list, Rest);

    // 2. Quarter-res Bloom + VisionGlow + CharacterGlow
    if (bloom_enabled_) {
        bloom_.Record(list, h, data, address, character_glow);
    }

    // 3. Per-object & camera Motion Blur (updates CoreTargets::Hdr in-place via swap)
    motion_blur_.Record(list, data, address, velocity_raw_srv, velocity_tex_srv, char_depth_srv);

    // 4. Tonemap + Bloom composite -> CoreTargets::Toned
    t.Bind(list);
    t.To(list, CoreTargets::Hdr, Rest);
    t.To(list, CoreTargets::Toned, D3D12_RESOURCE_STATE_RENDER_TARGET);
    const auto toned = t.Rtv(CoreTargets::Toned);
    list.list->OMSetRenderTargets(1, &toned, FALSE, nullptr);
    list.SetPipeline(tonemap_);
    const CoreState::ToneRoot tone{grade, meter};
    list.SetDrawConstants(&tone, sizeof(tone));
    const u32 bloom_srv = bloom_enabled_ ? bloom_.BloomSrv() : t.Srv(CoreTargets::Black);
    const u32 textures[]{t.Srv(CoreTargets::Hdr), bloom_srv};
    list.SetPassConstants(textures, sizeof(textures));
    list.DrawFullscreen();
    list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    t.To(list, CoreTargets::Toned, Rest);

    // 5. Temporal Antialiasing (or sRGB encode when disabled) -> t.aa -> Picture & aa_history_
    if (t.aa_state != D3D12_RESOURCE_STATE_UNORDERED_ACCESS) {
        list.Transition(t.aa.Get(), t.aa_state, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        t.aa_state = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
    }
    if (aa_enabled_ && velocity_tex_srv != 0 && aa_history_) {
        list.SetPipeline(antialias_on_);
        const PfxLayout::AntialiasPfxRoot aa_root{
            PfxLayout::ToRootRef(aa_consts_.ref),
            t.aa_uav.index,
            t.pitch,
            0u,
            t.Srv(CoreTargets::Hdr),
        };
        const PfxLayout::AntialiasPassTextures aa_pass{
            t.Srv(CoreTargets::Toned),
            aa_history_ready_ ? aa_history_srv_.index : t.Srv(CoreTargets::Black),
            velocity_tex_srv,
            0u,
        };
        list.SetDrawConstants(&aa_root, sizeof(aa_root));
        list.SetPassConstants(&aa_pass, sizeof(aa_pass));
    } else {
        list.SetPipeline(antialias_off_);
        const u32 aa[]{t.width, t.height, t.pitch, 0};
        list.SetDrawConstants(aa, sizeof(aa));
        const u32 handles[]{t.Srv(CoreTargets::Toned), t.aa_uav.index, 0, 0};
        list.SetPassConstants(handles, sizeof(handles));
    }
    list.Dispatch((t.width + 7) / 8, (t.height + 7) / 8, 1);
    t.Uav(list, t.aa.Get());

    list.Transition(t.aa.Get(), t.aa_state, D3D12_RESOURCE_STATE_COPY_SOURCE);
    t.aa_state = D3D12_RESOURCE_STATE_COPY_SOURCE;
    t.To(list, CoreTargets::Picture, D3D12_RESOURCE_STATE_COPY_DEST);
    D3D12_TEXTURE_COPY_LOCATION dst{}, src{};
    dst.pResource = t.targets[CoreTargets::Picture].image.Get();
    dst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
    src.pResource = t.aa.Get();
    src.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
    src.PlacedFootprint.Footprint = {DXGI_FORMAT_R8G8B8A8_UNORM, t.width, t.height, 1, t.pitch};
    list.list->CopyTextureRegion(&dst, 0, 0, 0, &src, nullptr);

    if (aa_enabled_ && aa_history_) {
        list.Transition(aa_history_.Get(), aa_history_state_, D3D12_RESOURCE_STATE_COPY_DEST);
        D3D12_TEXTURE_COPY_LOCATION hdst{};
        hdst.pResource = aa_history_.Get();
        hdst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
        list.list->CopyTextureRegion(&hdst, 0, 0, 0, &src, nullptr);
        list.Transition(aa_history_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
        aa_history_state_ = Rest;
        aa_history_ready_ = true;
    }
    t.To(list, CoreTargets::Picture, Rest);
}

void LookRenderer::RecordComposite(CommandList& list, u64 address, u32 width, u32 height) {
    auto& t = *t_;
    t.Bind(list);
    list.SetViewport(width, height);
    list.SetPipeline(composite_);
    const CoreState::CompositeRoot root{CoreState::Unpack(address + Scene::GradeOffset),
                                        {t.meter.ref.arena, t.meter.ref.offset},
                                        t.Srv(CoreTargets::Picture)};
    list.SetDrawConstants(&root, sizeof(root));
    list.DrawFullscreen();
}

void LookRenderer::Stop() {
    bloom_.Stop();
    motion_blur_.Stop();
    aa_history_.Reset();
    sky_ = {};
    luminance_ = {};
    exposure_ = {};
    tonemap_ = {};
    antialias_on_ = {};
    antialias_off_ = {};
    composite_ = {};
    width_ = height_ = 0;
    aa_history_ready_ = false;
    t_ = nullptr;
}
} // namespace Gr2Port::D3D12
