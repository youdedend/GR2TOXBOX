// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <array>
#include <functional>

#include "graphics/gr2port_d3d12/command.h"
#include "graphics/gr2port_d3d12/core_state.h"
#include "graphics/gr2port_d3d12/pipeline.h"
#include "graphics/gr2port_d3d12/residency_context.h"

namespace Gr2Port::D3D12 {

struct CoreTargets;

class LightingAuxPasses {
public:
    bool Start(CoreTargets& targets);
    bool Resize(u32 width, u32 height);
    void Stop();

    using EnemyDepthFn = std::function<void(CommandList&)>;
    void RecordCharacterDepth(CommandList& list, const Scene::Header& header, const u8* data,
                              u64 address, const EnemyDepthFn& enemy_depth);

    void RecordOcclusionAndVelocity(CommandList& list, u32 width, u32 height,
                                    CoreState::Ref light_ref);

    void RecordShadowTrace(CommandList& list, const u8* data, u64 address,
                           CoreState::Ref point_light_grid);

    [[nodiscard]] u32 CharacterDepthSrv() const noexcept { return char_depth_srv_.index; }
    [[nodiscard]] u32 OcclusionSrv() const noexcept;
    [[nodiscard]] u32 TracedShadowSrv() const noexcept;
    [[nodiscard]] u32 VelocityRawSrv() const noexcept { return velocity_raw_srv_.index; }
    [[nodiscard]] u32 VelocityTexSrv() const noexcept { return velocity_tex_srv_.index; }

private:
    CoreTargets* t_ = nullptr;
    ComPtr<ID3D12DescriptorHeap> rtv_heap_;
    ComPtr<ID3D12DescriptorHeap> dsv_heap_;

    // CharacterDepth
    ResourcePtr char_depth_;
    DescriptorSlot char_depth_srv_;
    D3D12_RESOURCE_STATES char_depth_state_ = D3D12_RESOURCE_STATE_COMMON;
    std::array<Pipeline, 2> char_depth_pipelines_{};

    // Occlusion (5-mip depth pyramid + temporal GTAO ping-pong)
    ResourcePtr depth_levels_;
    DescriptorSlot depth_levels_srv_;
    D3D12_RESOURCE_STATES depth_levels_state_ = D3D12_RESOURCE_STATE_COMMON;
    std::array<ResourcePtr, 2> occlusion_{};
    std::array<DescriptorSlot, 2> occlusion_srv_{};
    std::array<D3D12_RESOURCE_STATES, 2> occlusion_state_{D3D12_RESOURCE_STATE_COMMON,
                                                          D3D12_RESOURCE_STATE_COMMON};
    Pipeline occ_depth_comp_{};
    Pipeline occ_comp_{};
    u32 occ_frame_ = 0;
    u32 occ_width_ = 0;
    u32 occ_height_ = 0;
    s32 occ_scale_ = 1;
    bool occ_ready_ = false;

    // Velocity (raw buffer for motion_blur_tile + Texture2D for antialias/compress)
    ResourcePtr velocity_raw_;
    DescriptorSlot velocity_raw_srv_;
    DescriptorSlot velocity_raw_uav_;
    D3D12_RESOURCE_STATES velocity_raw_state_ = D3D12_RESOURCE_STATE_COMMON;
    ResourcePtr velocity_tex_;
    DescriptorSlot velocity_tex_srv_;
    D3D12_RESOURCE_STATES velocity_tex_state_ = D3D12_RESOURCE_STATE_COMMON;
    Pipeline velocity_comp_{};

    // ShadowTrace
    ResourcePtr traced_;
    DescriptorSlot traced_srv_;
    D3D12_RESOURCE_STATES traced_state_ = D3D12_RESOURCE_STATE_COMMON;
    Pipeline shadow_trace_gfx_{};
    bool traced_valid_ = false;

    u32 width_ = 0;
    u32 height_ = 0;
};

class FogPass {
public:
    bool Start(CoreTargets& targets);
    void Stop();

    void RecordVolumes(CommandList& list, const Scene::Header& header, u64 address,
                       const CoreState::TextureRoot& shadows);
    void RecordApply(CommandList& list, u64 address);

    [[nodiscard]] bool IsReady() const noexcept {
        return enabled_ && noise_source_[0] != 0 && noise_source_[1] != 0;
    }
    [[nodiscard]] u32 ScatteredSrv() const noexcept;

private:
    struct Volume {
        ResourcePtr resource;
        DescriptorSlot srv;
        DescriptorSlot uav;
        D3D12_RESOURCE_STATES state = D3D12_RESOURCE_STATE_COMMON;
    };
    bool CreateVolume(u32 w, u32 h, u32 d, DXGI_FORMAT fmt, bool allow_uav, Volume& out,
                      u32 cpu_uav_slot = ~0u);
    void VolTo(CommandList& list, Volume& v, D3D12_RESOURCE_STATES next);

    CoreTargets* t_ = nullptr;
    ComPtr<ID3D12DescriptorHeap> cpu_uav_heap_;

    std::array<Volume, 2> clouds_{};
    std::array<Volume, 2> shadow_{};
    Volume scattered_{};
    std::array<Volume, 2> maps_{};
    std::array<Volume, 2> darkness_{};
    std::array<Volume, 2> noise_{};
    UploadBuffer noise_staging_{};

    std::array<u64, 2> noise_source_{};
    std::array<u32, 2> maps_made_{};
    std::array<u32, 2> darkness_made_{};
    bool maps_stale_ = true;
    bool cleared_ = false;
    bool enabled_ = false;
    u32 cells_idx_ = 0;
    u32 shadows_idx_ = 0;
    u32 grid_w_ = 160;
    u32 grid_h_ = 90;
    u32 grid_d_ = 128;

    Pipeline bake_comp_{};
    Pipeline darkness_comp_{};
    Pipeline density_comp_{};
    Pipeline shadow_comp_{};
    Pipeline scatter_comp_{};
    Pipeline apply_gfx_{};
};

} // namespace Gr2Port::D3D12
