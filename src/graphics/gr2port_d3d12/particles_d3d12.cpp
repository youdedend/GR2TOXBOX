// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include "graphics/gr2port_d3d12/particles_d3d12.h"

#include <algorithm>
#include <cstring>
#include <deque>
#include <mutex>

#include "common/logging/log.h"
#include "fullscreen_vert.h"
#include "graphics/gr2port/meshes.h"
#include "graphics/gr2port/settings.h"
#include "graphics/gr2port_d3d12/pfx_shader_layout.h"
#include "graphics/gr2port_d3d12/world_d3d12.h"
#include "particle_active_comp.h"
#include "particle_half_frag.h"
#include "pfx_collision_backup_comp.h"
#include "pfx_color_backup_comp.h"
#include "pfx_emitter_color_comp.h"
#include "pfx_gpu_emitter_spawn_comp.h"
#include "pfx_gpu_object_update_comp.h"
#include "pfx_gpu_particle_clear_comp.h"
#include "pfx_gpu_particle_move_comp.h"
#include "pfx_gpu_sample_mesh_comp.h"
#include "pfx_gpu_sample_skinned_mesh_comp.h"
#include "pfx_model_blur_frag.h"
#include "pfx_model_blur_soft_frag.h"
#include "pfx_model_distortion_frag.h"
#include "pfx_model_distortion_soft_frag.h"
#include "pfx_model_fog_frag.h"
#include "pfx_model_fog_lit_frag.h"
#include "pfx_model_fog_lit_soft_frag.h"
#include "pfx_model_fog_soft_frag.h"
#include "pfx_model_gbuffer_frag.h"
#include "pfx_model_gbuffer_soft_frag.h"
#include "pfx_model_lit_frag.h"
#include "pfx_model_lit_soft_frag.h"
#include "pfx_model_plain_frag.h"
#include "pfx_model_plain_soft_frag.h"
#include "pfx_model_shadow_vert.h"
#include "pfx_model_vert.h"
#include "pfx_particle_effect_frag.h"
#include "pfx_particle_effect_shadow_frag.h"
#include "pfx_particle_effect_shadow_vert.h"
#include "pfx_particle_effect_vert.h"
#include "pfx_particle_gem_frag.h"
#include "pfx_particle_gem_shadow_vert.h"
#include "pfx_particle_gem_vert.h"
#include "pfx_particle_mesh_shadow_frag.h"
#include "pfx_particle_surface_color_frag.h"
#include "pfx_particle_surface_color_vert.h"
#include "pfx_particle_surface_frag.h"
#include "pfx_particle_surface_shadow_vert.h"
#include "pfx_particle_surface_tangent_color_frag.h"
#include "pfx_particle_surface_tangent_color_vert.h"
#include "pfx_particle_surface_tangent_frag.h"
#include "pfx_particle_surface_tangent_vert.h"
#include "pfx_particle_surface_vert.h"
#include "pfx_sprite_blur_frag.h"
#include "pfx_sprite_blur_soft_frag.h"
#include "pfx_sprite_distortion_frag.h"
#include "pfx_sprite_distortion_soft_frag.h"
#include "pfx_sprite_fog_frag.h"
#include "pfx_sprite_fog_lit_frag.h"
#include "pfx_sprite_fog_lit_soft_frag.h"
#include "pfx_sprite_fog_soft_frag.h"
#include "pfx_sprite_gbuffer_frag.h"
#include "pfx_sprite_gbuffer_soft_frag.h"
#include "pfx_sprite_lit_frag.h"
#include "pfx_sprite_lit_soft_frag.h"
#include "pfx_sprite_plain_frag.h"
#include "pfx_sprite_plain_soft_frag.h"
#include "pfx_sprite_ribbon_shadow_vert.h"
#include "pfx_sprite_ribbon_vert.h"
#include "pfx_sprite_shadow_frag.h"
#include "pfx_sprite_shadow_soft_frag.h"
#include "pfx_sprite_shadow_vert.h"
#include "pfx_sprite_vert.h"

namespace {
constexpr u32 GroupThreads = 64;
constexpr u32 ActiveListWord = 4;
constexpr u64 DescriptionBytes = u64{0x8000} * 0x100;
constexpr u64 MaterialBytes = u64{0x10000} * 0x230;
constexpr u64 ColorStride = 16;
constexpr u64 NoiseBytes = 0x2200;

constexpr u32 CurveWidth = 0x800;
constexpr u32 CurveHeight = 0x400;
constexpr u32 CurveCpuFirstRow = 0x3c0;
constexpr u32 CurveCpuRows = 0x40;
constexpr u64 CurveTexelBytes = 8;
constexpr u64 CurveCpuBytes = u64{CurveWidth} * CurveCpuRows * CurveTexelBytes;
constexpr u32 CurveRows = 0x40;
constexpr u32 CurveBlockColumns = 0x800;
constexpr u32 CurveBlocks = 0x10;
constexpr u64 CurveStagingCapacity = 4ull * 1024 * 1024;

constexpr u32 CollisionW = 960;
constexpr u32 CollisionH = 540;

struct QueuedCurveItem {
    u32 destination = 0;
    u32 columns = 0;
    std::vector<u8> texels;
};
std::mutex g_curve_mutex;
std::deque<QueuedCurveItem> g_curve_queue;
} // namespace

namespace Gr2Port::Particles {

void QueueCurve(u32 destination, u32 columns, VAddr texels, u32 pitch) {
    if (columns == 0 || texels == 0)
        return;
    const u64 row_bytes = u64{columns} * CurveTexelBytes;
    QueuedCurveItem item{};
    item.destination = destination;
    item.columns = columns;
    item.texels.resize(static_cast<size_t>(row_bytes * CurveRows));
    for (u32 row = 0; row < CurveRows; ++row) {
        std::memcpy(item.texels.data() + row * row_bytes,
                    reinterpret_cast<const void*>(texels + u64{row} * pitch * CurveTexelBytes),
                    static_cast<size_t>(row_bytes));
    }
    std::scoped_lock lock{g_curve_mutex};
    g_curve_queue.push_back(std::move(item));
}

} // namespace Gr2Port::Particles

namespace Gr2Port::D3D12 {

namespace {
constexpr auto Rest = static_cast<D3D12_RESOURCE_STATES>(
    D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE | D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
constexpr DXGI_FORMAT HdrFormat = DXGI_FORMAT_R16G16B16A16_FLOAT;
constexpr std::array<DXGI_FORMAT, 3> SurfaceFormats{
    DXGI_FORMAT_R8G8B8A8_UNORM_SRGB,
    DXGI_FORMAT_R16G16_FLOAT,
    DXGI_FORMAT_R8G8B8A8_UNORM,
};

constexpr u32 ProgramCount = static_cast<u32>(Scene::ParticleProgram::Count);
constexpr u32 ShapeCount = static_cast<u32>(Scene::ParticleShape::Count);
constexpr u32 FogFirstProgram = static_cast<u32>(Scene::ParticleProgram::Fog);
constexpr u32 FogEndProgram = static_cast<u32>(Scene::ParticleProgram::Distortion);
constexpr u32 OpaqueMode = 1;
constexpr u32 OpaquePrograms = FogFirstProgram;
constexpr u32 SelfTranslucentFirstMode = 18;
constexpr u32 SelfTranslucentPrograms = FogFirstProgram;
constexpr u32 ShadowPrograms = static_cast<u32>(Scene::ParticleShadowProgram::Count);

struct Modes {
    std::span<const u32> before_copy{};
    std::span<const u32> of_copy{};
    std::span<const u32> after_copy{};
};
constexpr std::array<u32, 1> ModesLowOpaque{11};
constexpr std::array<u32, 1> ModesLowBeforeCopy{10};
constexpr std::array<u32, 2> ModesLowOfCopy{12, 13};
constexpr std::array<u32, 2> ModesBeforeCopy{15, 14};
constexpr std::array<u32, 2> ModesOfCopy{16, 17};
constexpr std::array<u32, 2> ModesAfterCopy{1, 0};

Modes ModesOf(ParticleGroup group) {
    switch (group) {
    case ParticleGroup::LowOpaque:
        return {.before_copy = ModesLowOpaque};
    case ParticleGroup::LowTransparent:
        return {.before_copy = ModesLowBeforeCopy, .of_copy = ModesLowOfCopy};
    default:
        return {
            .before_copy = ModesBeforeCopy, .of_copy = ModesOfCopy, .after_copy = ModesAfterCopy};
    }
}

bool HoldsMode(const Modes& modes, u32 mode) {
    const auto holds = [mode](std::span<const u32> s) {
        return std::find(s.begin(), s.end(), mode) != s.end();
    };
    return holds(modes.before_copy) || holds(modes.of_copy) || holds(modes.after_copy);
}

constexpr u32 Groups(u32 threads) {
    return (threads + GroupThreads - 1u) / GroupThreads;
}

constexpr ShaderBatch::Ref ToBatchRef(ArenaRef r) {
    return {r.arena, r.offset};
}

constexpr ShaderBatch::Ref UnpackBatchRef(u64 packed) {
    const auto u = CoreState::Unpack(packed);
    return {u.arena, u.offset};
}

D3D12_CULL_MODE CullOf(u32 cull) {
    return cull == 1   ? D3D12_CULL_MODE_FRONT
           : cull == 2 ? D3D12_CULL_MODE_BACK
                       : D3D12_CULL_MODE_NONE;
}

using BytecodeSpan = std::span<const u8>;

const std::array<BytecodeSpan, ProgramCount>& SpritePixels() {
    static const std::array<BytecodeSpan, ProgramCount> k{
        Shaders::pfx_sprite_plain_frag_span,           Shaders::pfx_sprite_plain_soft_frag_span,
        Shaders::pfx_sprite_lit_frag_span,             Shaders::pfx_sprite_lit_soft_frag_span,
        Shaders::pfx_sprite_fog_frag_span,             Shaders::pfx_sprite_fog_soft_frag_span,
        Shaders::pfx_sprite_fog_lit_frag_span,         Shaders::pfx_sprite_fog_lit_soft_frag_span,
        Shaders::pfx_sprite_distortion_frag_span,      Shaders::pfx_sprite_distortion_soft_frag_span,
        Shaders::pfx_sprite_blur_frag_span,            Shaders::pfx_sprite_blur_soft_frag_span,
    };
    return k;
}

const std::array<BytecodeSpan, ProgramCount>& ModelPixels() {
    static const std::array<BytecodeSpan, ProgramCount> k{
        Shaders::pfx_model_plain_frag_span,           Shaders::pfx_model_plain_soft_frag_span,
        Shaders::pfx_model_lit_frag_span,             Shaders::pfx_model_lit_soft_frag_span,
        Shaders::pfx_model_fog_frag_span,             Shaders::pfx_model_fog_soft_frag_span,
        Shaders::pfx_model_fog_lit_frag_span,         Shaders::pfx_model_fog_lit_soft_frag_span,
        Shaders::pfx_model_distortion_frag_span,      Shaders::pfx_model_distortion_soft_frag_span,
        Shaders::pfx_model_blur_frag_span,            Shaders::pfx_model_blur_soft_frag_span,
    };
    return k;
}

struct ShapeShaders {
    BytecodeSpan vs;
    D3D_PRIMITIVE_TOPOLOGY ia_topology;
    const std::array<BytecodeSpan, ProgramCount>* ps;
};

ShapeShaders ShapeOf(u32 shape) {
    switch (shape) {
    case 0:
        return {Shaders::pfx_sprite_vert_span, D3D_PRIMITIVE_TOPOLOGY_TRIANGLESTRIP,
                &SpritePixels()};
    case 1:
        return {Shaders::pfx_sprite_ribbon_vert_span, D3D_PRIMITIVE_TOPOLOGY_TRIANGLESTRIP,
                &SpritePixels()};
    default:
        return {Shaders::pfx_model_vert_span, D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST, &ModelPixels()};
    }
}

void IssueRunCommands(CommandList& list, const Scene::ParticleRun& run, const u8* data,
                      ArenaRef packet_ref) {
    const auto fref = ToBatchRef(packet_ref);
    if (run.indexed != 0) {
        for (u32 c = 0; c < run.count; ++c) {
            Scene::Command cmd{};
            std::memcpy(&cmd,
                        data + Scene::ParticleIndexedCommandsOffset +
                            u64(run.first + c) * sizeof(cmd),
                        sizeof(cmd));
            if (cmd.index_count == 0 || cmd.instance_count == 0)
                continue;
            const PfxLayout::ParticleDrawRoot root{fref, cmd.first_instance, 0u};
            list.SetDrawConstants(&root, sizeof(root));
            list.list->DrawIndexedInstanced(cmd.index_count, cmd.instance_count, cmd.first_index,
                                            cmd.vertex_offset, 0);
        }
    } else {
        for (u32 c = 0; c < run.count; ++c) {
            Scene::VertexCommand vcmd{};
            std::memcpy(&vcmd,
                        data + Scene::ParticleCommandsOffset + u64(run.first + c) * sizeof(vcmd),
                        sizeof(vcmd));
            if (vcmd.vertex_count == 0 || vcmd.instance_count == 0)
                continue;
            const PfxLayout::ParticleDrawRoot root{fref, vcmd.first_instance, vcmd.first_vertex};
            list.SetDrawConstants(&root, sizeof(root));
            list.list->DrawInstanced(vcmd.vertex_count, vcmd.instance_count, 0, 0);
        }
    }
}
} // namespace

u32 ParticlesPass::CollisionDepthSrv() const noexcept {
    if (!collision_ready_ || !t_)
        return t_ ? t_->Srv(CoreTargets::Black) : 0;
    return collision_srv_.index;
}

bool ParticlesPass::HasDraws(const Scene::Header& header, const u8* data, ParticleGroup group) {
    const u32 count = std::min(header.particles.runs, Scene::MaxParticleDraws);
    if (count == 0)
        return false;
    const Modes modes = ModesOf(group);
    for (u32 i = 0; i < count; ++i) {
        Scene::ParticleRun run{};
        std::memcpy(&run, data + Scene::ParticleRunsOffset + u64{i} * sizeof(run), sizeof(run));
        if (HoldsMode(modes, run.mode))
            return true;
    }
    return false;
}

void ParticlesPass::ParticleArenaTo(CommandList& list, D3D12_RESOURCE_STATES next) {
    if (particle_arena_state_ != next) {
        auto* res = t_->context->arenas->Resource(ArenaKind::Particles);
        list.Transition(res, particle_arena_state_, next);
        particle_arena_state_ = next;
    }
}

void ParticlesPass::RetireUploads(u64 completed) {
    std::erase_if(retiring_, [completed](const RetiringBuffer& r) { return r.fence <= completed; });
}

ArenaRef ParticlesPass::WriteDrawPacket(u32 slot, u64 address, CoreState::Ref point_light_grid) {
    if (slot >= FramesInFlight || !frame_consts_[slot].cpu)
        return {};
    PfxLayout::ParticleDrawPacket pkt{};
    pkt.draws = address + Scene::ParticleDrawsOffset;
    pkt.particle = PfxLayout::EncodePacketRef(particles_[current_]);
    pkt.emitter = PfxLayout::EncodePacketRef(objects_[current_]);
    pkt.effect = address + Scene::ParticleEffectsOffset;
    pkt.description = PfxLayout::EncodePacketRef(description_);
    pkt.material = PfxLayout::EncodePacketRef(material_);
    pkt.color = PfxLayout::EncodePacketRef(colors_);
    pkt.light = address + Scene::ParticleLightOffset;
    pkt.fog = address + Scene::ParticleFogOffset;
    pkt.instance = PfxLayout::EncodePacketRef(instances_);
    pkt.point_lights = address + Scene::PointLightsOffset;
    pkt.light_grid = PfxLayout::EncodePacketRef({point_light_grid.arena, point_light_grid.offset});
    std::memcpy(frame_consts_[slot].cpu, &pkt, sizeof(pkt));
    return frame_consts_[slot].ref;
}

bool ParticlesPass::Start(CoreTargets& targets) {
    t_ = &targets;
    auto& c = *targets.context;
    auto* dev = c.device->device.Get();

    for (u32 i = 0; i < FramesInFlight; ++i) {
        frame_consts_[i] = c.arenas->Allocate(ArenaKind::Scene, 160, 16);
        if (!frame_consts_[i].cpu || frame_consts_[i].size < 160)
            return false;
        const std::array<u32, ActiveListWord> empty{0, 0, 1, 1};
        std::memcpy(frame_consts_[i].cpu + 128, empty.data(), sizeof(empty));
    }

    // Persistent library slices in ArenaKind::Particles (8 MiB + 35 MiB + 8.5 KiB)
    const auto desc_alloc = c.arenas->Allocate(ArenaKind::Particles, DescriptionBytes, 256);
    const auto mat_alloc = c.arenas->Allocate(ArenaKind::Particles, MaterialBytes, 256);
    const auto noise_alloc = c.arenas->Allocate(ArenaKind::Particles, NoiseBytes, 256);
    if (desc_alloc.size == 0 || mat_alloc.size == 0 || noise_alloc.size == 0) {
        LOG_ERROR(Graphics, "D3D12 particles: ArenaKind::Particles too small for library");
        return false;
    }
    description_ = desc_alloc.ref;
    material_ = mat_alloc.ref;
    noise_ = noise_alloc.ref;

    D3D12_DESCRIPTOR_HEAP_DESC heap{};
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    heap.NumDescriptors = 2; // curves + optional half_color
    if (FAILED(dev->CreateDescriptorHeap(&heap, IID_PPV_ARGS(rtv_heap_.GetAddressOf()))))
        return false;
    heap.Type = D3D12_DESCRIPTOR_HEAP_TYPE_DSV;
    heap.NumDescriptors = 1;
    if (FAILED(dev->CreateDescriptorHeap(&heap, IID_PPV_ARGS(half_dsv_heap_.GetAddressOf()))))
        return false;

    curves_srv_ = c.heap->AllocateSrv();
    background_srv_ = c.heap->AllocateSrv();
    depth_copy_srv_ = c.heap->AllocateSrv();
    collision_srv_ = c.heap->AllocateSrv();
    color_copy_srv_ = c.heap->AllocateSrv();
    half_color_srv_ = c.heap->AllocateSrv();
    half_depth_srv_ = c.heap->AllocateSrv();
    if (!curves_srv_ || !background_srv_ || !depth_copy_srv_ || !collision_srv_ ||
        !color_copy_srv_ || !half_color_srv_ || !half_depth_srv_)
        return false;

    // Curve atlas 2048x1024 RGBA16F
    D3D12_RESOURCE_DESC cdesc{};
    cdesc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    cdesc.Width = CurveWidth;
    cdesc.Height = CurveHeight;
    cdesc.DepthOrArraySize = 1;
    cdesc.MipLevels = 1;
    cdesc.Format = HdrFormat;
    cdesc.SampleDesc.Count = 1;
    cdesc.Flags = D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET;
    curves_tex_ = c.allocator->CreateResource(cdesc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!curves_tex_)
        return false;
    curves_state_ = Rest;
    dev->CreateRenderTargetView(curves_tex_.Get(), nullptr,
                                rtv_heap_->GetCPUDescriptorHandleForHeapStart());
    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = HdrFormat;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(curves_srv_, curves_tex_.Get(), srv);

    // Collision texture 960x540 R32_FLOAT
    D3D12_RESOURCE_DESC col_desc = cdesc;
    col_desc.Width = CollisionW;
    col_desc.Height = CollisionH;
    col_desc.Format = DXGI_FORMAT_R32_FLOAT;
    col_desc.Flags = D3D12_RESOURCE_FLAG_NONE;
    collision_tex_ = c.allocator->CreateResource(col_desc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!collision_tex_)
        return false;
    collision_state_ = Rest;
    srv.Format = DXGI_FORMAT_R32_FLOAT;
    c.heap->WriteTexture(collision_srv_, collision_tex_.Get(), srv);

    active_indirect_ = c.allocator->CreateBuffer(64, D3D12_HEAP_TYPE_DEFAULT,
                                                 D3D12_RESOURCE_FLAG_NONE,
                                                 D3D12_RESOURCE_STATE_INDIRECT_ARGUMENT);
    if (!active_indirect_)
        return false;
    active_indirect_state_ = D3D12_RESOURCE_STATE_INDIRECT_ARGUMENT;

    if (!curve_staging_.Create(c, CurveStagingCapacity))
        return false;

    half_enabled_ = Settings::Get().graphics.half_resolution_particles;
    if (half_enabled_) {
        GraphicsPipelineDesc ds{};
        ds.vs = Shaders::fullscreen_vert_span;
        ds.ps = Shaders::particle_half_frag_span;
        ds.color_formats = {&HdrFormat, 1};
        ds.depth_format = DXGI_FORMAT_D32_FLOAT;
        ds.depth_test = true;
        ds.depth_write = true;
        ds.depth_compare = D3D12_COMPARISON_FUNC_ALWAYS;
        ds.custom_blend = true;
        ds.blend_target.BlendEnable = FALSE;
        ds.blend_target.RenderTargetWriteMask = 0;
        if (!CreateGraphicsPipeline(dev, *c.root, ds, half_downsample_gfx_))
            return false;

        GraphicsPipelineDesc comp{};
        comp.vs = Shaders::fullscreen_vert_span;
        comp.ps = Shaders::particle_half_frag_span;
        comp.color_formats = {&HdrFormat, 1};
        comp.depth_test = false;
        comp.depth_write = false;
        comp.custom_blend = true;
        comp.blend_target.BlendEnable = TRUE;
        comp.blend_target.SrcBlend = D3D12_BLEND_ONE;
        comp.blend_target.DestBlend = D3D12_BLEND_SRC_ALPHA;
        comp.blend_target.BlendOp = D3D12_BLEND_OP_ADD;
        comp.blend_target.SrcBlendAlpha = D3D12_BLEND_ZERO;
        comp.blend_target.DestBlendAlpha = D3D12_BLEND_ZERO;
        comp.blend_target.BlendOpAlpha = D3D12_BLEND_OP_ADD;
        comp.blend_target.RenderTargetWriteMask = D3D12_COLOR_WRITE_ENABLE_ALL;
        if (!CreateGraphicsPipeline(dev, *c.root, comp, half_composite_gfx_))
            return false;
    }

    started_ =
        CreateComputePipeline(dev, *c.root, Shaders::particle_active_comp_span, active_comp_) &&
        CreateComputePipeline(dev, *c.root, Shaders::pfx_gpu_object_update_comp_span,
                              update_comp_) &&
        CreateComputePipeline(dev, *c.root, Shaders::pfx_gpu_particle_clear_comp_span,
                              clear_comp_) &&
        CreateComputePipeline(dev, *c.root, Shaders::pfx_gpu_particle_move_comp_span, move_comp_) &&
        CreateComputePipeline(dev, *c.root, Shaders::pfx_gpu_emitter_spawn_comp_span,
                              spawn_comp_) &&
        CreateComputePipeline(dev, *c.root, Shaders::pfx_gpu_sample_mesh_comp_span, sample_comp_) &&
        CreateComputePipeline(dev, *c.root, Shaders::pfx_gpu_sample_skinned_mesh_comp_span,
                              sample_skinned_comp_) &&
        CreateComputePipeline(dev, *c.root, Shaders::pfx_emitter_color_comp_span,
                              emitter_color_comp_) &&
        CreateComputePipeline(dev, *c.root, Shaders::pfx_color_backup_comp_span,
                              color_backup_comp_) &&
        CreateComputePipeline(dev, *c.root, Shaders::pfx_collision_backup_comp_span,
                              collision_backup_comp_);
    return started_;
}

bool ParticlesPass::Resize(u32 w, u32 h) {
    if (width_ == w && height_ == h && background_tex_ && depth_copy_tex_ && color_copy_tex_)
        return true;
    auto& c = *t_->context;
    auto* dev = c.device->device.Get();

    D3D12_RESOURCE_DESC bg{};
    bg.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    bg.Width = w;
    bg.Height = h;
    bg.DepthOrArraySize = 1;
    bg.MipLevels = 1;
    bg.Format = HdrFormat;
    bg.SampleDesc.Count = 1;
    background_tex_ = c.allocator->CreateResource(bg, D3D12_HEAP_TYPE_DEFAULT, Rest);

    D3D12_RESOURCE_DESC dc = bg;
    dc.Format = DXGI_FORMAT_R32_TYPELESS;
    depth_copy_tex_ = c.allocator->CreateResource(dc, D3D12_HEAP_TYPE_DEFAULT, Rest);

    copy_w_ = std::max(w / 4u, 1u);
    copy_h_ = std::max(h / 4u, 1u);
    D3D12_RESOURCE_DESC cc = bg;
    cc.Width = copy_w_;
    cc.Height = copy_h_;
    color_copy_tex_ = c.allocator->CreateResource(cc, D3D12_HEAP_TYPE_DEFAULT, Rest);
    if (!background_tex_ || !depth_copy_tex_ || !color_copy_tex_)
        return false;

    background_state_ = Rest;
    depth_copy_state_ = Rest;
    color_copy_state_ = Rest;
    background_ready_ = false;
    depth_copy_ready_ = false;
    color_copy_ready_ = false;

    D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
    srv.Format = HdrFormat;
    srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
    srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
    srv.Texture2D.MipLevels = 1;
    c.heap->WriteTexture(background_srv_, background_tex_.Get(), srv);
    c.heap->WriteTexture(color_copy_srv_, color_copy_tex_.Get(), srv);
    srv.Format = DXGI_FORMAT_R32_FLOAT;
    c.heap->WriteTexture(depth_copy_srv_, depth_copy_tex_.Get(), srv);

    if (half_enabled_) {
        const u32 hw = (w + 1u) / 2u;
        const u32 hh = (h + 1u) / 2u;
        D3D12_RESOURCE_DESC hc = bg;
        hc.Width = hw;
        hc.Height = hh;
        hc.Flags = D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET;
        half_color_ = c.allocator->CreateResource(hc, D3D12_HEAP_TYPE_DEFAULT, Rest);

        D3D12_RESOURCE_DESC hd = hc;
        hd.Format = DXGI_FORMAT_R32_TYPELESS;
        hd.Flags = D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL;
        constexpr auto DepthReadRest =
            static_cast<D3D12_RESOURCE_STATES>(D3D12_RESOURCE_STATE_DEPTH_READ | Rest);
        half_depth_ = c.allocator->CreateResource(hd, D3D12_HEAP_TYPE_DEFAULT, DepthReadRest);
        if (!half_color_ || !half_depth_)
            return false;
        half_color_state_ = Rest;
        half_depth_state_ = DepthReadRest;

        auto rtv = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
        rtv.ptr += c.device->rtv_descriptor_size;
        dev->CreateRenderTargetView(half_color_.Get(), nullptr, rtv);

        D3D12_DEPTH_STENCIL_VIEW_DESC dsv{};
        dsv.Format = DXGI_FORMAT_D32_FLOAT;
        dsv.ViewDimension = D3D12_DSV_DIMENSION_TEXTURE2D;
        dsv.Flags = D3D12_DSV_FLAG_READ_ONLY_DEPTH;
        dev->CreateDepthStencilView(half_depth_.Get(), &dsv,
                                    half_dsv_heap_->GetCPUDescriptorHandleForHeapStart());

        srv.Format = HdrFormat;
        c.heap->WriteTexture(half_color_srv_, half_color_.Get(), srv);
        srv.Format = DXGI_FORMAT_R32_FLOAT;
        c.heap->WriteTexture(half_depth_srv_, half_depth_.Get(), srv);
    }

    width_ = w;
    height_ = h;
    return true;
}

void ParticlesPass::Stop() {
    curve_staging_.Unmap();
    curve_staging_.resource.Reset();
    retiring_.clear();
    curves_tex_.Reset();
    active_indirect_.Reset();
    background_tex_.Reset();
    depth_copy_tex_.Reset();
    collision_tex_.Reset();
    color_copy_tex_.Reset();
    half_color_.Reset();
    half_depth_.Reset();
    rtv_heap_.Reset();
    half_dsv_heap_.Reset();
    active_comp_ = {};
    update_comp_ = {};
    clear_comp_ = {};
    move_comp_ = {};
    spawn_comp_ = {};
    sample_comp_ = {};
    sample_skinned_comp_ = {};
    emitter_color_comp_ = {};
    color_backup_comp_ = {};
    collision_backup_comp_ = {};
    half_downsample_gfx_ = {};
    half_composite_gfx_ = {};
    width_ = height_ = 0;
    pool_ready_ = false;
    noise_copied_ = false;
    started_ = false;
    t_ = nullptr;
}

bool ParticlesPass::CreatePool(CommandList& list, const Scene::ParticleHeader& frame, u64 fence) {
    auto& c = *t_->context;
    const u64 objects = frame.object_bytes / Scene::ParticleObjectBytes;
    const u32 capacity = static_cast<u32>(frame.particle_bytes / Scene::ParticleBytes);
    const u64 steps_bytes = objects * sizeof(u32);
    const u64 active_bytes = u64(ActiveListWord) * sizeof(u32) + objects * sizeof(u32);
    const u64 colors_bytes = objects * ColorStride;
    const u64 instances_bytes = u64{capacity} * sizeof(u32);

    for (u32 i = 0; i < 2; ++i) {
        const auto pa = c.arenas->Allocate(ArenaKind::Particles, frame.particle_bytes, 256);
        const auto oa = c.arenas->Allocate(ArenaKind::Particles, frame.object_bytes, 256);
        if (pa.size == 0 || oa.size == 0)
            return false;
        particles_[i] = pa.ref;
        objects_[i] = oa.ref;
    }
    const auto st_a = c.arenas->Allocate(ArenaKind::Particles, steps_bytes, 256);
    const auto ac_a = c.arenas->Allocate(ArenaKind::Particles, active_bytes, 256);
    const auto co_a = c.arenas->Allocate(ArenaKind::Particles, colors_bytes, 256);
    const auto in_a = c.arenas->Allocate(ArenaKind::Particles, instances_bytes, 256);
    if (st_a.size == 0 || ac_a.size == 0 || co_a.size == 0 || in_a.size == 0)
        return false;
    steps_ = st_a.ref;
    active_ = ac_a.ref;
    colors_ = co_a.ref;
    instances_ = in_a.ref;

    // Transient upload buffer to zero pools/steps, fill colors=1.0f, and fill instances=0..N-1
    const u64 zero_span = std::max({frame.particle_bytes, frame.object_bytes, steps_bytes});
    const u64 upload_bytes = zero_span + colors_bytes + instances_bytes;
    UploadBuffer init{};
    if (!init.Create(c, upload_bytes))
        return false;
    std::memset(init.cpu, 0, static_cast<size_t>(zero_span));
    const float one = 1.0f;
    u32 one_bits = 0;
    std::memcpy(&one_bits, &one, sizeof(one_bits));
    auto* col_words = reinterpret_cast<u32*>(init.cpu + zero_span);
    std::fill_n(col_words, colors_bytes / sizeof(u32), one_bits);
    auto* inst_words = reinterpret_cast<u32*>(init.cpu + zero_span + colors_bytes);
    for (u32 i = 0; i < capacity; ++i)
        inst_words[i] = i;
    init.Unmap();

    ParticleArenaTo(list, D3D12_RESOURCE_STATE_COPY_DEST);
    auto* dst = c.arenas->Resource(ArenaKind::Particles);
    for (u32 i = 0; i < 2; ++i) {
        list.list->CopyBufferRegion(dst, particles_[i].offset, init.resource.Get(), 0,
                                    frame.particle_bytes);
        list.list->CopyBufferRegion(dst, objects_[i].offset, init.resource.Get(), 0,
                                    frame.object_bytes);
    }
    list.list->CopyBufferRegion(dst, steps_.offset, init.resource.Get(), 0, steps_bytes);
    list.list->CopyBufferRegion(dst, colors_.offset, init.resource.Get(), zero_span, colors_bytes);
    list.list->CopyBufferRegion(dst, instances_.offset, init.resource.Get(),
                                zero_span + colors_bytes, instances_bytes);

    retiring_.push_back({std::move(init.resource), fence});
    LOG_INFO(Graphics, "D3D12 particles: pool {} bytes ({} particles), objects {} bytes ({})",
             frame.particle_bytes, frame.particles, frame.object_bytes, frame.objects);
    return true;
}

void ParticlesPass::CopyLibrary(CommandList& list, const Scene::ParticleHeader& frame, u64 fence) {
    if (frame.generation == generation_ || frame.description_source == 0 ||
        frame.material_source == 0)
        return;
    auto& c = *t_->context;
    const bool has_curve = frame.curve_source != 0;
    const u64 curve_off =
        Residency::Align(DescriptionBytes + MaterialBytes, D3D12_TEXTURE_DATA_PLACEMENT_ALIGNMENT);
    const u64 total = has_curve ? (curve_off + CurveCpuBytes) : (DescriptionBytes + MaterialBytes);

    UploadBuffer lib{};
    if (!lib.Create(c, total)) {
        LOG_WARNING(Graphics, "D3D12 particles: transient upload busy for library generation {}",
                    frame.generation);
        return;
    }
    std::memcpy(lib.cpu, reinterpret_cast<const void*>(frame.description_source), DescriptionBytes);
    std::memcpy(lib.cpu + DescriptionBytes, reinterpret_cast<const void*>(frame.material_source),
                MaterialBytes);
    if (has_curve) {
        std::memcpy(lib.cpu + curve_off, reinterpret_cast<const void*>(frame.curve_source),
                    CurveCpuBytes);
    }
    lib.Unmap();

    ParticleArenaTo(list, D3D12_RESOURCE_STATE_COPY_DEST);
    auto* dst = c.arenas->Resource(ArenaKind::Particles);
    list.list->CopyBufferRegion(dst, description_.offset, lib.resource.Get(), 0, DescriptionBytes);
    list.list->CopyBufferRegion(dst, material_.offset, lib.resource.Get(), DescriptionBytes,
                                MaterialBytes);

    if (has_curve) {
        list.Transition(curves_tex_.Get(), curves_state_, D3D12_RESOURCE_STATE_COPY_DEST);
        D3D12_TEXTURE_COPY_LOCATION src{};
        src.pResource = lib.resource.Get();
        src.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
        src.PlacedFootprint.Offset = curve_off;
        src.PlacedFootprint.Footprint = {HdrFormat, CurveWidth, CurveCpuRows, 1,
                                         u32(CurveWidth * CurveTexelBytes)};
        D3D12_TEXTURE_COPY_LOCATION cdst{};
        cdst.pResource = curves_tex_.Get();
        cdst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
        const D3D12_BOX box{0, 0, 0, CurveWidth, CurveCpuRows, 1};
        list.list->CopyTextureRegion(&cdst, 0, CurveCpuFirstRow, 0, &src, &box);
        list.Transition(curves_tex_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
        curves_state_ = Rest;
    }

    retiring_.push_back({std::move(lib.resource), fence});
    generation_ = frame.generation;
}

void ParticlesPass::CopyLiveDescriptions(CommandList& list, const Scene::ParticleHeader& frame,
                                         const u8* data, ID3D12Resource* scene_buffer,
                                         u64 packet_offset) {
    const u32 count = std::min(frame.live_descriptions, Scene::MaxParticleLiveDescriptions);
    if (count == 0 || !scene_buffer)
        return;
    ParticleArenaTo(list, D3D12_RESOURCE_STATE_COPY_DEST);
    auto* dst = t_->context->arenas->Resource(ArenaKind::Particles);
    for (u32 i = 0; i < count; ++i) {
        u32 idx = 0;
        std::memcpy(&idx, data + Scene::ParticleLiveIndicesOffset + u64{i} * sizeof(u32),
                    sizeof(u32));
        if (u64{idx + 1u} * Scene::ParticleDescriptionBytes > DescriptionBytes)
            continue;
        list.list->CopyBufferRegion(
            dst, description_.offset + u64{idx} * Scene::ParticleDescriptionBytes, scene_buffer,
            packet_offset + Scene::ParticleLiveOffset + u64{i} * Scene::ParticleDescriptionBytes,
            Scene::ParticleDescriptionBytes);
    }
}

void ParticlesPass::CopyCurves(CommandList& list, u64 fence) {
    if (curve_copied_fence_ > t_->context->completed)
        return;
    std::vector<QueuedCurveItem> batch;
    u64 staged = 0;
    {
        std::scoped_lock lock{g_curve_mutex};
        while (!g_curve_queue.empty()) {
            const auto& front = g_curve_queue.front();
            // Upper bound on 512B-aligned span placements across row wraparounds
            u64 needed = 0;
            for (u32 col = 0; col < front.columns;) {
                const u32 at = front.destination + col;
                const u32 x = at % CurveBlockColumns;
                const u32 cols = std::min(front.columns - col, CurveBlockColumns - x);
                const u64 pitch =
                    Residency::Align(u64{cols} * CurveTexelBytes, D3D12_TEXTURE_DATA_PITCH_ALIGNMENT);
                needed += Residency::Align(pitch * CurveRows,
                                           D3D12_TEXTURE_DATA_PLACEMENT_ALIGNMENT);
                col += cols;
            }
            if (staged + needed > CurveStagingCapacity && !batch.empty())
                break;
            if (needed > CurveStagingCapacity) {
                g_curve_queue.pop_front();
                continue;
            }
            staged += needed;
            batch.push_back(std::move(g_curve_queue.front()));
            g_curve_queue.pop_front();
        }
    }
    if (batch.empty())
        return;

    list.Transition(curves_tex_.Get(), curves_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    u64 write_off = 0;
    for (const auto& item : batch) {
        const u64 src_row_bytes = u64{item.columns} * CurveTexelBytes;
        for (u32 col = 0; col < item.columns;) {
            const u32 at = item.destination + col;
            const u32 x = at % CurveBlockColumns;
            const u32 block = at / CurveBlockColumns;
            const u32 cols = std::min(item.columns - col, CurveBlockColumns - x);
            if (block < CurveBlocks) {
                write_off =
                    Residency::Align(write_off, D3D12_TEXTURE_DATA_PLACEMENT_ALIGNMENT);
                const u32 dst_pitch = u32(Residency::Align(u64{cols} * CurveTexelBytes,
                                                           D3D12_TEXTURE_DATA_PITCH_ALIGNMENT));
                const u64 span_bytes = u64{cols} * CurveTexelBytes;
                for (u32 row = 0; row < CurveRows; ++row) {
                    std::memcpy(curve_staging_.cpu + write_off + u64{row} * dst_pitch,
                                item.texels.data() + u64{row} * src_row_bytes +
                                    u64{col} * CurveTexelBytes,
                                static_cast<size_t>(span_bytes));
                }
                D3D12_TEXTURE_COPY_LOCATION src{};
                src.pResource = curve_staging_.resource.Get();
                src.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
                src.PlacedFootprint.Offset = write_off;
                src.PlacedFootprint.Footprint = {HdrFormat, cols, CurveRows, 1, dst_pitch};

                D3D12_TEXTURE_COPY_LOCATION dst{};
                dst.pResource = curves_tex_.Get();
                dst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
                const D3D12_BOX box{0, 0, 0, cols, CurveRows, 1};
                list.list->CopyTextureRegion(&dst, x, block * CurveRows, 0, &src, &box);
                write_off += u64{dst_pitch} * CurveRows;
            }
            col += cols;
        }
    }
    list.Transition(curves_tex_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
    curves_state_ = Rest;
    curve_copied_fence_ = fence;
}

void ParticlesPass::RecordSimulation(CommandList& list, const Scene::Header& header, const u8* data,
                                     u64 address, ID3D12Resource* scene_buffer, u64 packet_offset,
                                     u32 slot, u64 fence) {
    if (!started_ || !t_ || slot >= FramesInFlight)
        return;
    RetireUploads(t_->context->completed);
    const Scene::ParticleHeader& frame = header.particles;
    if (frame.refused != 0 || frame.particle_bytes == 0 || frame.object_bytes == 0)
        return;

    auto& t = *t_;
    auto& c = *t.context;
    t.Bind(list);

    if (!curves_cleared_) {
        curves_cleared_ = true;
        list.Transition(curves_tex_.Get(), curves_state_, D3D12_RESOURCE_STATE_RENDER_TARGET);
        const float z[4]{};
        list.list->ClearRenderTargetView(rtv_heap_->GetCPUDescriptorHandleForHeapStart(), z, 0,
                                         nullptr);
        list.Transition(curves_tex_.Get(), D3D12_RESOURCE_STATE_RENDER_TARGET, Rest);
        curves_state_ = Rest;
    }

    if (!pool_ready_) {
        if (!CreatePool(list, frame, fence))
            return;
        pool_ready_ = true;
    }

    if (!noise_copied_ && frame.noise_source != 0) {
        UploadBuffer nb{};
        if (nb.Create(c, NoiseBytes)) {
            std::memcpy(nb.cpu, reinterpret_cast<const void*>(frame.noise_source), NoiseBytes);
            nb.Unmap();
            ParticleArenaTo(list, D3D12_RESOURCE_STATE_COPY_DEST);
            list.list->CopyBufferRegion(c.arenas->Resource(ArenaKind::Particles), noise_.offset,
                                        nb.resource.Get(), 0, NoiseBytes);
            retiring_.push_back({std::move(nb.resource), fence});
            noise_copied_ = true;
        }
    }

    CopyLibrary(list, frame, fence);
    CopyLiveDescriptions(list, frame, data, scene_buffer, packet_offset);
    CopyCurves(list, fence);

    // Zero active list header {0, 0, 1, 1} from CPU-mapped Scene slot +128
    ParticleArenaTo(list, D3D12_RESOURCE_STATE_COPY_DEST);
    auto* pbuf = c.arenas->Resource(ArenaKind::Particles);
    list.list->CopyBufferRegion(pbuf, active_.offset, c.arenas->Resource(ArenaKind::Scene),
                                frame_consts_[slot].ref.offset + 128u, 16u);

    ParticleArenaTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    const u32 last = current_;
    const u32 next = 1u - last;
    const auto effects_ref = UnpackBatchRef(address + Scene::ParticleEffectsOffset);
    const auto owners_ref = UnpackBatchRef(address + Scene::ParticleOwnersOffset);
    const u32 object_groups = Groups(frame.objects);
    const u32 particle_groups = Groups(frame.particles);

    // 1. particle_active_comp
    struct ActiveRoot {
        ShaderBatch::Ref owners;
        ShaderBatch::Ref emitters;
        ShaderBatch::Ref descriptions;
        ShaderBatch::Ref steps;
        ShaderBatch::Ref active;
        u32 objects;
        u32 pad = 0;
    };
    const ActiveRoot act_root{
        owners_ref,         ToBatchRef(objects_[last]), ToBatchRef(description_),
        ToBatchRef(steps_), ToBatchRef(active_),        frame.objects,
    };
    list.SetPipeline(active_comp_);
    list.SetDrawConstants(&act_root, sizeof(act_root));
    if (object_groups > 0)
        list.Dispatch(object_groups, 1, 1);
    t.Uav(list, pbuf);

    // Copy 12-byte indirect dispatch group counts out of active_ into active_indirect_
    ParticleArenaTo(list, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list.Transition(active_indirect_.Get(), active_indirect_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    list.list->CopyBufferRegion(active_indirect_.Get(), 0, pbuf, active_.offset + sizeof(u32),
                                sizeof(D3D12_DISPATCH_ARGUMENTS));
    list.Transition(active_indirect_.Get(), D3D12_RESOURCE_STATE_COPY_DEST,
                    D3D12_RESOURCE_STATE_INDIRECT_ARGUMENT);
    active_indirect_state_ = D3D12_RESOURCE_STATE_INDIRECT_ARGUMENT;
    ParticleArenaTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);

    // 2. gpu_object_update_comp (ExecuteIndirect)
    const PfxLayout::GpuObjectUpdateRoot upd_root{
        ToBatchRef(objects_[last]), effects_ref,
        owners_ref,                 ToBatchRef(description_),
        ToBatchRef(objects_[next]), ToBatchRef(active_),
    };
    const PfxLayout::ParticleSimPassTextures curve_pass{curves_srv_.index};
    list.SetPipeline(update_comp_);
    list.SetDrawConstants(&upd_root, sizeof(upd_root));
    list.SetPassConstants(&curve_pass, sizeof(curve_pass));
    list.list->ExecuteIndirect(c.root->dispatch_signature.Get(), 1, active_indirect_.Get(), 0,
                               nullptr, 0);
    t.Uav(list, pbuf);

    // 3. gpu_particle_clear_comp
    const PfxLayout::GpuParticleClearRoot clr_root{ToBatchRef(particles_[next])};
    list.SetPipeline(clear_comp_);
    list.SetDrawConstants(&clr_root, sizeof(clr_root));
    if (particle_groups > 0)
        list.Dispatch(particle_groups, 1, 1);
    t.Uav(list, pbuf);

    // 4. gpu_particle_move_comp
    const PfxLayout::GpuParticleMoveRoot mv_root{
        ToBatchRef(particles_[last]),
        ToBatchRef(objects_[next]),
        effects_ref,
        ToBatchRef(description_),
        ToBatchRef(particles_[next]),
        UnpackBatchRef(address + Scene::ParticleSceneOffset),
        ToBatchRef(noise_),
    };
    const PfxLayout::ParticleSimPassTextures col_pass{
        collision_ready_ ? collision_srv_.index : t.Srv(CoreTargets::Black)};
    list.SetPipeline(move_comp_);
    list.SetDrawConstants(&mv_root, sizeof(mv_root));
    list.SetPassConstants(&col_pass, sizeof(col_pass));
    if (particle_groups > 0 && collision_ready_)
        list.Dispatch(particle_groups, 1, 1);
    t.Uav(list, pbuf);

    // 5. gpu_emitter_spawn_comp (ExecuteIndirect)
    const PfxLayout::GpuEmitterSpawnRoot sp_root{
        effects_ref,                 ToBatchRef(description_), ToBatchRef(particles_[next]),
        ToBatchRef(objects_[next]),  ToBatchRef(active_),
    };
    list.SetPipeline(spawn_comp_);
    list.SetDrawConstants(&sp_root, sizeof(sp_root));
    list.SetPassConstants(&curve_pass, sizeof(curve_pass));
    list.list->ExecuteIndirect(c.root->dispatch_signature.Get(), 1, active_indirect_.Get(), 0,
                               nullptr, 0);
    t.Uav(list, pbuf);

    // 6. Mesh surface particle sampling
    const u32 samples = std::min(frame.samples, Scene::MaxParticleSamples);
    for (u32 i = 0; i < samples; ++i) {
        const u64 at = Scene::ParticleSamplesOffset + u64{i} * sizeof(Scene::ParticleSample);
        Scene::ParticleSample s{};
        std::memcpy(&s, data + at, sizeof(s));
        if (s.weights != 0) {
            const PfxLayout::GpuSampleSkinnedMeshRoot sr{
                UnpackBatchRef(s.vertices),
                ToBatchRef(description_),
                ToBatchRef(particles_[next]),
                ToBatchRef(objects_[next]),
                UnpackBatchRef(address + at),
                UnpackBatchRef(s.weights),
                UnpackBatchRef(address + s.palette_offset),
            };
            list.SetPipeline(sample_skinned_comp_);
            list.SetDrawConstants(&sr, sizeof(sr));
        } else {
            const PfxLayout::GpuSampleMeshRoot sr{
                UnpackBatchRef(s.vertices),
                ToBatchRef(description_),
                ToBatchRef(particles_[next]),
                ToBatchRef(objects_[next]),
                UnpackBatchRef(address + at),
            };
            list.SetPipeline(sample_comp_);
            list.SetDrawConstants(&sr, sizeof(sr));
        }
        list.Dispatch(1, 1, 1);
        t.Uav(list, pbuf);
    }

    ParticleArenaTo(list, Rest);
    current_ = next;
}

void ParticlesPass::RecordCollisionBackup(CommandList& list, u32 slot) {
    if (!started_ || !t_ || !collision_tex_ || !t_->raw_scratch || slot >= FramesInFlight)
        return;
    auto& t = *t_;
    const std::array<float, 4> sz{float(CollisionW), float(CollisionH),
                                  float(width_) / float(CollisionW),
                                  float(height_) / float(CollisionH)};
    std::memcpy(frame_consts_[slot].cpu + 96u, sz.data(), sizeof(sz));
    const ArenaRef sz_ref{frame_consts_[slot].ref.arena, frame_consts_[slot].ref.offset + 96u};

    const u32 pitch = u32(Residency::Align(u64{CollisionW} * 4u, 256u));
    t.To(list, CoreTargets::Depth, Rest);
    t.RawScratchTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    t.Bind(list);
    list.SetPipeline(collision_backup_comp_);
    const PfxLayout::RawImageComputePfxRoot root{ToBatchRef(sz_ref), t.raw_scratch_uav.index, pitch,
                                                 0u};
    const PfxLayout::BackupPassTextures pass{t.Srv(CoreTargets::Depth)};
    list.SetDrawConstants(&root, sizeof(root));
    list.SetPassConstants(&pass, sizeof(pass));
    list.Dispatch((CollisionW + 9u) / 10u, (CollisionH + 9u) / 10u, 1);
    t.Uav(list, t.raw_scratch.Get());

    t.RawScratchTo(list, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list.Transition(collision_tex_.Get(), collision_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    D3D12_TEXTURE_COPY_LOCATION src{};
    src.pResource = t.raw_scratch.Get();
    src.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
    src.PlacedFootprint.Footprint = {DXGI_FORMAT_R32_FLOAT, CollisionW, CollisionH, 1, pitch};
    D3D12_TEXTURE_COPY_LOCATION dst{};
    dst.pResource = collision_tex_.Get();
    dst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
    const D3D12_BOX box{0, 0, 0, CollisionW, CollisionH, 1};
    list.list->CopyTextureRegion(&dst, 0, 0, 0, &src, &box);
    list.Transition(collision_tex_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
    collision_state_ = Rest;
    collision_ready_ = true;
}

void ParticlesPass::RecordEmitterColors(CommandList& list, const Scene::Header& header, u64 address,
                                        u32 slot) {
    if (!started_ || !pool_ready_ || !t_ || !color_copy_tex_ || !t_->raw_scratch ||
        slot >= FramesInFlight)
        return;
    const Scene::ParticleHeader& frame = header.particles;
    if (frame.objects == 0)
        return;

    auto& t = *t_;
    auto* arenas = t.context->arenas;
    t.To(list, CoreTargets::Albedo, Rest);
    t.Bind(list);

    // 1. ExtractEmitterColor from last frame's quarter-res albedo copy
    ParticleArenaTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    const PfxLayout::EmitterColorRoot ec_root{
        ToBatchRef(objects_[current_]),
        ToBatchRef(description_),
        ToBatchRef(colors_),
        UnpackBatchRef(address + Scene::ParticleColorSceneOffset),
    };
    const PfxLayout::ParticleSimPassTextures ec_pass{
        color_copy_ready_ ? color_copy_srv_.index : t.Srv(CoreTargets::White)};
    list.SetPipeline(emitter_color_comp_);
    list.SetDrawConstants(&ec_root, sizeof(ec_root));
    list.SetPassConstants(&ec_pass, sizeof(ec_pass));
    list.Dispatch(Groups(frame.objects), 1, 1);
    t.Uav(list, arenas->Resource(ArenaKind::Particles));
    ParticleArenaTo(list, Rest);

    // 2. BackupColorBuffer for next frame
    const std::array<float, 4> sz{float(copy_w_), float(copy_h_), float(width_) / float(copy_w_),
                                  float(height_) / float(copy_h_)};
    std::memcpy(frame_consts_[slot].cpu + 112u, sz.data(), sizeof(sz));
    const ArenaRef sz_ref{frame_consts_[slot].ref.arena, frame_consts_[slot].ref.offset + 112u};

    const u32 pitch = u32(Residency::Align(u64{copy_w_} * 8u, 256u));
    t.RawScratchTo(list, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    list.SetPipeline(color_backup_comp_);
    const PfxLayout::RawImageComputePfxRoot cb_root{ToBatchRef(sz_ref), t.raw_scratch_uav.index,
                                                    pitch, 0u};
    const PfxLayout::BackupPassTextures cb_pass{t.Srv(CoreTargets::Albedo)};
    list.SetDrawConstants(&cb_root, sizeof(cb_root));
    list.SetPassConstants(&cb_pass, sizeof(cb_pass));
    list.Dispatch((copy_w_ + 7u) / 8u, (copy_h_ + 7u) / 8u, 1);
    t.Uav(list, t.raw_scratch.Get());

    t.RawScratchTo(list, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list.Transition(color_copy_tex_.Get(), color_copy_state_, D3D12_RESOURCE_STATE_COPY_DEST);
    D3D12_TEXTURE_COPY_LOCATION src{};
    src.pResource = t.raw_scratch.Get();
    src.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
    src.PlacedFootprint.Footprint = {HdrFormat, copy_w_, copy_h_, 1, pitch};
    D3D12_TEXTURE_COPY_LOCATION dst{};
    dst.pResource = color_copy_tex_.Get();
    dst.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
    const D3D12_BOX box{0, 0, 0, copy_w_, copy_h_, 1};
    list.list->CopyTextureRegion(&dst, 0, 0, 0, &src, &box);
    list.Transition(color_copy_tex_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
    color_copy_state_ = Rest;
    color_copy_ready_ = true;
}

void ParticlesPass::RecordShadows(CommandList& list, const Scene::Header& header, const u8* data,
                                  u64 address, CoreState::Ref point_light_grid, u32 fog_srv,
                                  u32 cascade, s32 bias_constant, float bias_slope, u32 slot) {
    if (!started_ || !pool_ready_ || !t_ || !t_->context->pipelines)
        return;
    const Scene::ParticleHeader& frame = header.particles;
    if (frame.shadow_runs == 0 || frame.runs == 0)
        return;
    const u32 target_mode = Scene::ParticleShadowMode + cascade;
    const u32 run_count = std::min(frame.runs, Scene::MaxParticleDraws);

    struct ShadowProg {
        BytecodeSpan vs;
        BytecodeSpan ps;
        D3D_PRIMITIVE_TOPOLOGY ia;
    };
    static const std::array<ShadowProg, ShadowPrograms> kShadowProgs{{
        {Shaders::pfx_sprite_shadow_vert_span, Shaders::pfx_sprite_shadow_frag_span,
         D3D_PRIMITIVE_TOPOLOGY_TRIANGLESTRIP},
        {Shaders::pfx_sprite_shadow_vert_span, Shaders::pfx_sprite_shadow_soft_frag_span,
         D3D_PRIMITIVE_TOPOLOGY_TRIANGLESTRIP},
        {Shaders::pfx_model_shadow_vert_span, {}, D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST},
        {Shaders::pfx_sprite_ribbon_shadow_vert_span, Shaders::pfx_sprite_shadow_frag_span,
         D3D_PRIMITIVE_TOPOLOGY_TRIANGLESTRIP},
        {Shaders::pfx_sprite_ribbon_shadow_vert_span, Shaders::pfx_sprite_shadow_soft_frag_span,
         D3D_PRIMITIVE_TOPOLOGY_TRIANGLESTRIP},
        {Shaders::pfx_particle_surface_shadow_vert_span, Shaders::pfx_particle_mesh_shadow_frag_span,
         D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST},
        {Shaders::pfx_particle_gem_shadow_vert_span, Shaders::pfx_particle_mesh_shadow_frag_span,
         D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST},
        {Shaders::pfx_particle_effect_shadow_vert_span,
         Shaders::pfx_particle_effect_shadow_frag_span, D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST},
    }};

    const auto pkt = WriteDrawPacket(slot, address, point_light_grid);
    if (pkt.IsNull())
        return;
    ParticleArenaTo(list, Rest);

    auto* index = Meshes::IndexBuffer();
    if (index) {
        D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                                   DXGI_FORMAT_R16_UINT};
        list.SetIndexBuffer(ib);
    }
    const PfxLayout::ParticleDrawPassTextures pass_tex{
        curves_srv_.index,
        depth_copy_ready_ ? depth_copy_srv_.index : t_->Srv(CoreTargets::Black),
        fog_srv,
        background_ready_ ? background_srv_.index : t_->Srv(CoreTargets::Black),
    };
    list.SetPassConstants(&pass_tex, sizeof(pass_tex));

    for (u32 i = 0; i < run_count; ++i) {
        Scene::ParticleRun run{};
        std::memcpy(&run, data + Scene::ParticleRunsOffset + u64{i} * sizeof(run), sizeof(run));
        if (run.mode != target_mode || run.pipeline >= ShadowPrograms)
            continue;
        GraphicsPipelineDesc desc{};
        desc.vs = kShadowProgs[run.pipeline].vs;
        desc.ps = kShadowProgs[run.pipeline].ps;
        desc.depth_format = DXGI_FORMAT_D16_UNORM;
        desc.ia_topology = kShadowProgs[run.pipeline].ia;
        desc.cull = CullOf(run.cull);
        desc.front_counter_clockwise = true;
        desc.depth_test = run.tested != 0;
        desc.depth_write = run.tested != 0 && run.write != 0;
        desc.depth_compare = D3D12_COMPARISON_FUNC_LESS_EQUAL;
        desc.depth_bias = true;
        desc.depth_bias_constant = bias_constant;
        desc.depth_bias_slope = bias_slope;
        const Pipeline* pso = t_->context->pipelines->GetOrCreateGraphics(desc);
        if (!pso)
            continue;
        list.SetPipeline(*pso);
        IssueRunCommands(list, run, data, pkt);
    }
}

void ParticlesPass::RecordSelfTranslucent(CommandList& list, const Scene::Header& header,
                                          const u8* data, u64 address,
                                          CoreState::Ref point_light_grid, u32 fog_srv, u32 slot) {
    if (!started_ || !pool_ready_ || !t_ || !t_->context->pipelines)
        return;
    const Scene::ParticleHeader& frame = header.particles;
    if (frame.runs == 0)
        return;
    const u32 run_count = std::min(frame.runs, Scene::MaxParticleDraws);
    const auto pkt = WriteDrawPacket(slot, address, point_light_grid);
    if (pkt.IsNull())
        return;
    ParticleArenaTo(list, Rest);

    const PfxLayout::ParticleDrawPassTextures pass_tex{
        curves_srv_.index,
        t_->Srv(CoreTargets::Depth),
        fog_srv,
        background_ready_ ? background_srv_.index : t_->Srv(CoreTargets::Black),
    };
    list.SetPassConstants(&pass_tex, sizeof(pass_tex));

    for (u32 pass = 0; pass < Scene::SelfTranslucentLists; ++pass) {
        list.list->OMSetStencilRef(pass + 1u);
        for (u32 i = 0; i < run_count; ++i) {
            Scene::ParticleRun run{};
            std::memcpy(&run, data + Scene::ParticleRunsOffset + u64{i} * sizeof(run), sizeof(run));
            if (run.mode != SelfTranslucentFirstMode + pass ||
                run.pipeline >= SelfTranslucentPrograms)
                continue;
            const DXGI_FORMAT st_color_fmt = DXGI_FORMAT_R8G8B8A8_UNORM;
            GraphicsPipelineDesc desc{};
            desc.vs = Shaders::pfx_sprite_vert_span;
            desc.ps = SpritePixels()[run.pipeline];
            desc.color_formats = {&st_color_fmt, 1};
            desc.depth_format = DXGI_FORMAT_D32_FLOAT_S8X24_UINT;
            desc.ia_topology = D3D_PRIMITIVE_TOPOLOGY_TRIANGLESTRIP;
            desc.cull = D3D12_CULL_MODE_NONE;
            desc.front_counter_clockwise = true;
            desc.depth_test = run.tested != 0;
            desc.depth_write = false;
            desc.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;
            desc.stencil = true;
            desc.stencil_equal = true;
            desc.premultiplied_blend = true;
            const Pipeline* pso = t_->context->pipelines->GetOrCreateGraphics(desc);
            if (!pso)
                continue;
            list.SetPipeline(*pso);
            IssueRunCommands(list, run, data, pkt);
        }
    }
}

void ParticlesPass::RecordSurfaces(CommandList& list, const Scene::Header& header, const u8* data,
                                   u64 address, CoreState::Ref point_light_grid, u32 fog_srv,
                                   u32 slot) {
    if (!started_ || !pool_ready_ || !t_ || !t_->context->pipelines)
        return;
    const Scene::ParticleHeader& frame = header.particles;
    if (frame.surface_runs == 0 || frame.runs == 0)
        return;
    const u32 run_count = std::min(frame.runs, Scene::MaxParticleDraws);
    const auto pkt = WriteDrawPacket(slot, address, point_light_grid);
    if (pkt.IsNull())
        return;
    ParticleArenaTo(list, Rest);

    auto* index = Meshes::IndexBuffer();
    if (index) {
        D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                                   DXGI_FORMAT_R16_UINT};
        list.SetIndexBuffer(ib);
    }

    // G-buffer Depth is currently bound as writable DSV; sample depth_copy (or Black on frame 0)
    const PfxLayout::ParticleDrawPassTextures pass_tex{
        curves_srv_.index,
        depth_copy_ready_ ? depth_copy_srv_.index : t_->Srv(CoreTargets::Black),
        fog_srv,
        background_ready_ ? background_srv_.index : t_->Srv(CoreTargets::Black),
    };
    list.SetPassConstants(&pass_tex, sizeof(pass_tex));

    for (u32 i = 0; i < run_count; ++i) {
        Scene::ParticleRun run{};
        std::memcpy(&run, data + Scene::ParticleRunsOffset + u64{i} * sizeof(run), sizeof(run));
        if (run.mode != Scene::ParticleSurfaceMode || run.pipeline >= Scene::ParticleSurfacePipelines)
            continue;

        GraphicsPipelineDesc desc{};
        desc.color_formats = SurfaceFormats;
        desc.depth_format = DXGI_FORMAT_D32_FLOAT;
        desc.ia_topology = D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST;
        desc.cull = CullOf(run.cull);
        desc.front_counter_clockwise = true;
        desc.depth_test = run.tested != 0;
        desc.depth_write = run.tested != 0 && run.write != 0;
        desc.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;

        if (run.pipeline == 0) {
            desc.vs = Shaders::pfx_particle_surface_vert_span;
            desc.ps = Shaders::pfx_particle_surface_frag_span;
        } else if (run.pipeline == 1) {
            desc.vs = Shaders::pfx_particle_surface_tangent_vert_span;
            desc.ps = Shaders::pfx_particle_surface_tangent_frag_span;
        } else if (run.pipeline == 2) {
            desc.vs = Shaders::pfx_particle_surface_color_vert_span;
            desc.ps = Shaders::pfx_particle_surface_color_frag_span;
        } else if (run.pipeline == 3) {
            desc.vs = Shaders::pfx_particle_surface_tangent_color_vert_span;
            desc.ps = Shaders::pfx_particle_surface_tangent_color_frag_span;
        } else if (run.pipeline == Scene::ParticleSurfaceGem) {
            desc.vs = Shaders::pfx_particle_gem_vert_span;
            desc.ps = Shaders::pfx_particle_gem_frag_span;
        } else {
            const u32 sub = run.pipeline - Scene::ParticleSurfaceVariants;
            const u32 shape = sub / 2u;
            const u32 soft = sub % 2u;
            const auto sh = ShapeOf(shape);
            desc.vs = sh.vs;
            desc.ia_topology = sh.ia_topology;
            desc.ps = (shape == static_cast<u32>(Scene::ParticleShape::Model))
                          ? (soft ? Shaders::pfx_model_gbuffer_soft_frag_span
                                  : Shaders::pfx_model_gbuffer_frag_span)
                          : (soft ? Shaders::pfx_sprite_gbuffer_soft_frag_span
                                  : Shaders::pfx_sprite_gbuffer_frag_span);
        }

        const Pipeline* pso = t_->context->pipelines->GetOrCreateGraphics(desc);
        if (!pso)
            continue;
        list.SetPipeline(*pso);
        IssueRunCommands(list, run, data, pkt);
    }
}

void ParticlesPass::RecordDraws(CommandList& list, const Scene::Header& header, const u8* data,
                                u64 address, CoreState::Ref point_light_grid, u32 fog_srv,
                                ParticleGroup group, u32 slot) {
    if (!started_ || !pool_ready_ || !t_ || !t_->context->pipelines)
        return;
    const Scene::ParticleHeader& frame = header.particles;
    if (frame.runs <= frame.shadow_runs + frame.surface_runs)
        return;
    const u32 run_count = std::min(frame.runs, Scene::MaxParticleDraws);
    std::array<Scene::ParticleRun, Scene::MaxParticleDraws> runs{};
    std::memcpy(runs.data(), data + Scene::ParticleRunsOffset,
                run_count * sizeof(Scene::ParticleRun));

    const Modes modes = ModesOf(group);
    const bool any_in_group = std::any_of(
        runs.begin(), runs.begin() + run_count,
        [&modes](const Scene::ParticleRun& r) { return HoldsMode(modes, r.mode); });
    if (!any_in_group)
        return;

    const auto pkt = WriteDrawPacket(slot, address, point_light_grid);
    if (pkt.IsNull())
        return;
    ParticleArenaTo(list, Rest);

    auto& t = *t_;
    t.Bind(list);

    const bool writes_depth = std::any_of(
        runs.begin(), runs.begin() + run_count, [&modes](const Scene::ParticleRun& r) {
            return r.write != 0 && r.tested != 0 && HoldsMode(modes, r.mode);
        });

    if (writes_depth) {
        t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_COPY_SOURCE);
        list.Transition(depth_copy_tex_.Get(), depth_copy_state_, D3D12_RESOURCE_STATE_COPY_DEST);
        list.list->CopyResource(depth_copy_tex_.Get(), t.targets[CoreTargets::Depth].image.Get());
        list.Transition(depth_copy_tex_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
        depth_copy_state_ = Rest;
        depth_copy_ready_ = true;
    }

    const u32 sampled_depth_srv =
        writes_depth ? depth_copy_srv_.index : t.Srv(CoreTargets::Depth);

    const auto begin_full = [&]() {
        t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
        const auto rtv = t.Rtv(CoreTargets::Hdr);
        if (writes_depth) {
            t.To(list, CoreTargets::Depth, D3D12_RESOURCE_STATE_DEPTH_WRITE);
            const auto dsv = t.Dsv();
            list.list->OMSetRenderTargets(1, &rtv, FALSE, &dsv);
        } else {
            t.To(list, CoreTargets::Depth,
                 static_cast<D3D12_RESOURCE_STATES>(D3D12_RESOURCE_STATE_DEPTH_READ | Rest));
            const auto ro_dsv = t.ReadOnlyDsv();
            list.list->OMSetRenderTargets(1, &rtv, FALSE, &ro_dsv);
        }
        list.SetViewport(width_, height_);
        if (auto* index = Meshes::IndexBuffer()) {
            D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                                       DXGI_FORMAT_R16_UINT};
            list.SetIndexBuffer(ib);
        }
        const PfxLayout::ParticleDrawPassTextures pass_tex{
            curves_srv_.index,
            sampled_depth_srv,
            fog_srv,
            background_ready_ ? background_srv_.index : t.Srv(CoreTargets::Black),
        };
        list.SetPassConstants(&pass_tex, sizeof(pass_tex));
    };

    const bool use_half =
        half_enabled_ && group == ParticleGroup::AfterFog && half_color_ && half_depth_;
    bool full_begun = false;
    bool half_begun = false;
    bool half_depth_stale = true;
    const u32 half_w = (width_ + 1u) / 2u;
    const u32 half_h = (height_ + 1u) / 2u;

    auto half_rtv = [&]() {
        auto r = rtv_heap_->GetCPUDescriptorHandleForHeapStart();
        r.ptr += t.context->device->rtv_descriptor_size;
        return r;
    };

    const auto downsample_half_depth = [&]() {
        t.To(list, CoreTargets::Depth, Rest);
        list.Transition(half_color_.Get(), half_color_state_, D3D12_RESOURCE_STATE_RENDER_TARGET);
        half_color_state_ = D3D12_RESOURCE_STATE_RENDER_TARGET;
        list.Transition(half_depth_.Get(), half_depth_state_, D3D12_RESOURCE_STATE_DEPTH_WRITE);
        half_depth_state_ = D3D12_RESOURCE_STATE_DEPTH_WRITE;

        D3D12_DEPTH_STENCIL_VIEW_DESC wdsv{};
        wdsv.Format = DXGI_FORMAT_D32_FLOAT;
        wdsv.ViewDimension = D3D12_DSV_DIMENSION_TEXTURE2D;
        t.context->device->device->CreateDepthStencilView(
            half_depth_.Get(), &wdsv, half_dsv_heap_->GetCPUDescriptorHandleForHeapStart());

        const auto hrtv = half_rtv();
        const auto hdsv = half_dsv_heap_->GetCPUDescriptorHandleForHeapStart();
        list.list->OMSetRenderTargets(1, &hrtv, FALSE, &hdsv);
        list.SetViewport(half_w, half_h);
        list.SetPipeline(half_downsample_gfx_);
        const u32 comp_flag = 0u;
        const u32 ds_pass[4]{t.Srv(CoreTargets::Depth), 0, 0, 0};
        list.SetDrawConstants(&comp_flag, sizeof(comp_flag));
        list.SetPassConstants(ds_pass, sizeof(ds_pass));
        list.DrawFullscreen();
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);

        wdsv.Flags = D3D12_DSV_FLAG_READ_ONLY_DEPTH;
        t.context->device->device->CreateDepthStencilView(
            half_depth_.Get(), &wdsv, half_dsv_heap_->GetCPUDescriptorHandleForHeapStart());
        constexpr auto DepthReadRest =
            static_cast<D3D12_RESOURCE_STATES>(D3D12_RESOURCE_STATE_DEPTH_READ | Rest);
        list.Transition(half_depth_.Get(), half_depth_state_, DepthReadRest);
        half_depth_state_ = DepthReadRest;
    };

    const auto composite_half = [&]() {
        if (!half_begun)
            return;
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
        half_begun = false;
        list.Transition(half_color_.Get(), half_color_state_, Rest);
        half_color_state_ = Rest;

        t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_RENDER_TARGET);
        const auto rtv = t.Rtv(CoreTargets::Hdr);
        list.list->OMSetRenderTargets(1, &rtv, FALSE, nullptr);
        list.SetViewport(width_, height_);
        list.SetPipeline(half_composite_gfx_);
        const u32 comp_flag = 1u;
        const u32 cp_pass[4]{half_color_srv_.index, 0, 0, 0};
        list.SetDrawConstants(&comp_flag, sizeof(comp_flag));
        list.SetPassConstants(cp_pass, sizeof(cp_pass));
        list.DrawFullscreen();
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    };

    const auto begin_half = [&]() {
        if (half_depth_stale) {
            half_depth_stale = false;
            downsample_half_depth();
        }
        list.Transition(half_color_.Get(), half_color_state_, D3D12_RESOURCE_STATE_RENDER_TARGET);
        half_color_state_ = D3D12_RESOURCE_STATE_RENDER_TARGET;
        const auto hrtv = half_rtv();
        const auto hdsv = half_dsv_heap_->GetCPUDescriptorHandleForHeapStart();
        const float empty[4]{0.f, 0.f, 0.f, 1.f};
        list.list->ClearRenderTargetView(hrtv, empty, 0, nullptr);
        list.list->OMSetRenderTargets(1, &hrtv, FALSE, &hdsv);
        list.SetViewport(half_w, half_h);
        if (auto* index = Meshes::IndexBuffer()) {
            D3D12_INDEX_BUFFER_VIEW ib{index->GetGPUVirtualAddress(), u32(index->GetDesc().Width),
                                       DXGI_FORMAT_R16_UINT};
            list.SetIndexBuffer(ib);
        }
        const PfxLayout::ParticleDrawPassTextures pass_tex{
            curves_srv_.index,
            half_depth_srv_.index,
            fog_srv,
            background_ready_ ? background_srv_.index : t.Srv(CoreTargets::Black),
        };
        list.SetPassConstants(&pass_tex, sizeof(pass_tex));
        half_begun = true;
    };

    const auto draw_run = [&](const Scene::ParticleRun& run) {
        const bool effect = run.pipeline == Scene::ParticleEffectPipeline;
        if (!effect && run.pipeline >= ShapeCount * ProgramCount)
            return;
        const u32 program = run.pipeline % ProgramCount;
        if (!effect && program >= FogFirstProgram && program < FogEndProgram &&
            fog_srv == t.Srv(CoreTargets::Black))
            return;

        const bool depth_write = run.write != 0 && run.tested != 0;
        const bool to_half = use_half && !depth_write;

        if (to_half && !half_begun) {
            if (full_begun) {
                list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
                full_begun = false;
            }
            begin_half();
        } else if (!to_half) {
            composite_half();
            half_depth_stale = half_depth_stale || depth_write;
            if (!full_begun) {
                begin_full();
                full_begun = true;
            }
        }

        const bool opaque = run.mode == OpaqueMode && (effect || program < OpaquePrograms);
        GraphicsPipelineDesc desc{};
        desc.color_formats = {&HdrFormat, 1};
        desc.depth_format = DXGI_FORMAT_D32_FLOAT;
        desc.cull = CullOf(run.cull);
        desc.front_counter_clockwise = true;
        desc.depth_test = run.tested != 0;
        desc.depth_write = depth_write && writes_depth && !to_half;
        desc.depth_compare = D3D12_COMPARISON_FUNC_GREATER_EQUAL;

        if (effect) {
            desc.vs = Shaders::pfx_particle_effect_vert_span;
            desc.ps = Shaders::pfx_particle_effect_frag_span;
            desc.ia_topology = D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST;
        } else {
            const auto sh = ShapeOf(run.pipeline / ProgramCount);
            desc.vs = sh.vs;
            desc.ps = (*sh.ps)[program];
            desc.ia_topology = sh.ia_topology;
        }

        if (opaque) {
            desc.custom_blend = true;
            desc.blend_target.BlendEnable = TRUE;
            desc.blend_target.SrcBlend = D3D12_BLEND_ONE;
            desc.blend_target.DestBlend = D3D12_BLEND_ZERO;
            desc.blend_target.BlendOp = D3D12_BLEND_OP_ADD;
            desc.blend_target.SrcBlendAlpha = D3D12_BLEND_ZERO;
            desc.blend_target.DestBlendAlpha = D3D12_BLEND_ZERO;
            desc.blend_target.BlendOpAlpha = D3D12_BLEND_OP_ADD;
            desc.blend_target.RenderTargetWriteMask = D3D12_COLOR_WRITE_ENABLE_ALL;
        } else if (to_half) {
            desc.custom_blend = true;
            desc.blend_target.BlendEnable = TRUE;
            desc.blend_target.SrcBlend = D3D12_BLEND_ONE;
            desc.blend_target.DestBlend = D3D12_BLEND_INV_SRC_ALPHA;
            desc.blend_target.BlendOp = D3D12_BLEND_OP_ADD;
            desc.blend_target.SrcBlendAlpha = D3D12_BLEND_ZERO;
            desc.blend_target.DestBlendAlpha = D3D12_BLEND_INV_SRC_ALPHA;
            desc.blend_target.BlendOpAlpha = D3D12_BLEND_OP_ADD;
            desc.blend_target.RenderTargetWriteMask = D3D12_COLOR_WRITE_ENABLE_ALL;
        } else {
            desc.premultiplied_blend = true;
            desc.clear_target_alpha = true;
        }

        const Pipeline* pso = t.context->pipelines->GetOrCreateGraphics(desc);
        if (!pso)
            return;
        list.SetPipeline(*pso);
        IssueRunCommands(list, run, data, pkt);
    };

    const auto draw_modes = [&](std::span<const u32> mode_list) {
        for (const u32 m : mode_list) {
            for (u32 i = 0; i < run_count; ++i) {
                if (runs[i].mode == m)
                    draw_run(runs[i]);
            }
        }
    };

    draw_modes(modes.before_copy);

    const bool reads_copy = std::any_of(
        runs.begin(), runs.begin() + run_count, [&modes](const Scene::ParticleRun& r) {
            return std::find(modes.of_copy.begin(), modes.of_copy.end(), r.mode) !=
                   modes.of_copy.end();
        });
    if (reads_copy) {
        if (full_begun) {
            list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
            full_begun = false;
        }
        composite_half();
        t.To(list, CoreTargets::Hdr, D3D12_RESOURCE_STATE_COPY_SOURCE);
        list.Transition(background_tex_.Get(), background_state_, D3D12_RESOURCE_STATE_COPY_DEST);
        list.list->CopyResource(background_tex_.Get(), t.targets[CoreTargets::Hdr].image.Get());
        list.Transition(background_tex_.Get(), D3D12_RESOURCE_STATE_COPY_DEST, Rest);
        background_state_ = Rest;
        background_ready_ = true;
    }

    draw_modes(modes.of_copy);
    draw_modes(modes.after_copy);

    if (full_begun)
        list.list->OMSetRenderTargets(0, nullptr, FALSE, nullptr);
    composite_half();

    if (!writes_depth)
        t.To(list, CoreTargets::Depth, Rest);
}

} // namespace Gr2Port::D3D12
