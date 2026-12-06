// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <array>
#include <vector>

#include "graphics/gr2port_d3d12/arena.h"
#include "graphics/gr2port_d3d12/command.h"
#include "graphics/gr2port_d3d12/core_state.h"
#include "graphics/gr2port_d3d12/pipeline.h"
#include "graphics/gr2port_d3d12/residency_context.h"

namespace Gr2Port::D3D12 {

struct CoreTargets;

enum class ParticleGroup {
    LowOpaque,
    LowTransparent,
    AfterFog,
};

class ParticlesPass {
public:
    bool Start(CoreTargets& targets);
    bool Resize(u32 width, u32 height);
    void Stop();

    void RecordSimulation(CommandList& list, const Scene::Header& header, const u8* data,
                          u64 address, ID3D12Resource* scene_buffer, u64 packet_offset, u32 slot,
                          u64 fence);

    void RecordShadows(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                       CoreState::Ref point_light_grid, u32 fog_srv, u32 cascade, s32 bias_constant,
                       float bias_slope, u32 slot);

    void RecordSelfTranslucent(CommandList& list, const Scene::Header& header, const u8* data,
                               u64 address, CoreState::Ref point_light_grid, u32 fog_srv, u32 slot);

    void RecordCollisionBackup(CommandList& list, u32 slot);

    void RecordSurfaces(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                        CoreState::Ref point_light_grid, u32 fog_srv, u32 slot);

    void RecordDraws(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                     CoreState::Ref point_light_grid, u32 fog_srv, ParticleGroup group, u32 slot);

    void RecordEmitterColors(CommandList& list, const Scene::Header& header, u64 address, u32 slot);

    [[nodiscard]] static bool HasDraws(const Scene::Header& header, const u8* data,
                                       ParticleGroup group);
    [[nodiscard]] u32 CollisionDepthSrv() const noexcept;

private:
    struct RetiringBuffer {
        ResourcePtr resource;
        u64 fence = 0;
    };

    bool CreatePool(CommandList& list, const Scene::ParticleHeader& frame, u64 fence);
    void CopyLibrary(CommandList& list, const Scene::ParticleHeader& frame, u64 fence);
    void CopyLiveDescriptions(CommandList& list, const Scene::ParticleHeader& frame, const u8* data,
                              ID3D12Resource* scene_buffer, u64 packet_offset);
    void CopyCurves(CommandList& list, u64 fence);
    void RetireUploads(u64 completed_fence);
    void ParticleArenaTo(CommandList& list, D3D12_RESOURCE_STATES next);
    ArenaRef WriteDrawPacket(u32 slot, u64 address, CoreState::Ref point_light_grid);

    CoreTargets* t_ = nullptr;
    ComPtr<ID3D12DescriptorHeap> rtv_heap_;
    ComPtr<ID3D12DescriptorHeap> half_dsv_heap_;

    // Per-frame CPU-mapped constant slots in ArenaKind::Scene (160B each)
    std::array<ArenaAllocation, FramesInFlight> frame_consts_{};

    // Persistent library + simulation allocations inside ArenaKind::Particles
    ArenaRef description_{};
    ArenaRef material_{};
    ArenaRef noise_{};
    std::array<ArenaRef, 2> particles_{};
    std::array<ArenaRef, 2> objects_{};
    ArenaRef steps_{};
    ArenaRef active_{};
    ArenaRef colors_{};
    ArenaRef instances_{};
    D3D12_RESOURCE_STATES particle_arena_state_ = D3D12_RESOURCE_STATE_COMMON;

    // Dedicated 64B DEFAULT buffer for ExecuteIndirect(dispatch) to avoid UAV+INDIRECT state clash
    ResourcePtr active_indirect_;
    D3D12_RESOURCE_STATES active_indirect_state_ = D3D12_RESOURCE_STATE_COMMON;

    // Curve atlas (2048x1024 RGBA16F) + reusable 4 MiB curve upload buffer
    ResourcePtr curves_tex_;
    DescriptorSlot curves_srv_;
    D3D12_RESOURCE_STATES curves_state_ = D3D12_RESOURCE_STATE_COMMON;
    UploadBuffer curve_staging_{};
    u64 curve_copied_fence_ = 0;
    bool curves_cleared_ = false;

    std::vector<RetiringBuffer> retiring_;

    // Resize-dependent textures
    ResourcePtr background_tex_;
    DescriptorSlot background_srv_;
    D3D12_RESOURCE_STATES background_state_ = D3D12_RESOURCE_STATE_COMMON;
    bool background_ready_ = false;

    ResourcePtr depth_copy_tex_;
    DescriptorSlot depth_copy_srv_;
    D3D12_RESOURCE_STATES depth_copy_state_ = D3D12_RESOURCE_STATE_COMMON;
    bool depth_copy_ready_ = false;

    ResourcePtr collision_tex_;
    DescriptorSlot collision_srv_;
    D3D12_RESOURCE_STATES collision_state_ = D3D12_RESOURCE_STATE_COMMON;
    bool collision_ready_ = false;

    ResourcePtr color_copy_tex_;
    DescriptorSlot color_copy_srv_;
    D3D12_RESOURCE_STATES color_copy_state_ = D3D12_RESOURCE_STATE_COMMON;
    bool color_copy_ready_ = false;

    // Optional half-res particle targets
    bool half_enabled_ = false;
    ResourcePtr half_color_;
    DescriptorSlot half_color_srv_;
    D3D12_RESOURCE_STATES half_color_state_ = D3D12_RESOURCE_STATE_COMMON;
    ResourcePtr half_depth_;
    DescriptorSlot half_depth_srv_;
    D3D12_RESOURCE_STATES half_depth_state_ = D3D12_RESOURCE_STATE_COMMON;
    Pipeline half_downsample_gfx_{};
    Pipeline half_composite_gfx_{};

    // Simulation & backup compute PSOs
    Pipeline active_comp_{};
    Pipeline update_comp_{};
    Pipeline clear_comp_{};
    Pipeline move_comp_{};
    Pipeline spawn_comp_{};
    Pipeline sample_comp_{};
    Pipeline sample_skinned_comp_{};
    Pipeline emitter_color_comp_{};
    Pipeline color_backup_comp_{};
    Pipeline collision_backup_comp_{};

    u32 width_ = 0;
    u32 height_ = 0;
    u32 copy_w_ = 0;
    u32 copy_h_ = 0;
    u32 current_ = 0;
    u32 generation_ = 0;
    bool pool_ready_ = false;
    bool noise_copied_ = false;
    bool started_ = false;
};

} // namespace Gr2Port::D3D12
