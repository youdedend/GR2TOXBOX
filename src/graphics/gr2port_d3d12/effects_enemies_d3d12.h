// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <array>

#include "graphics/gr2port_d3d12/arena.h"
#include "graphics/gr2port_d3d12/command.h"
#include "graphics/gr2port_d3d12/core_state.h"
#include "graphics/gr2port_d3d12/pipeline.h"
#include "graphics/gr2port_d3d12/residency_context.h"

namespace Gr2Port::D3D12 {

struct CoreTargets;

class MetaballsPass {
public:
    bool Start(CoreTargets& targets);
    bool Resize(u32 width, u32 height);
    void Stop();

    void RecordSurfaces(CommandList& list, const Scene::Header& header, const u8* data,
                        u64 address);
    void RecordBlur(CommandList& list, const Scene::Header& header);

private:
    CoreTargets* t_ = nullptr;
    ComPtr<ID3D12DescriptorHeap> rtv_heap_;
    ResourcePtr mask_;
    ResourcePtr temporary_;
    DescriptorSlot mask_srv_;
    DescriptorSlot temporary_srv_;
    D3D12_RESOURCE_STATES mask_state_ = D3D12_RESOURCE_STATE_COMMON;
    D3D12_RESOURCE_STATES temporary_state_ = D3D12_RESOURCE_STATE_COMMON;
    ArenaAllocation axes_{};
    UploadBuffer axes_upload_{};
    bool axes_uploaded_ = false;
    std::array<Pipeline, 2> pipelines_{};
    Pipeline blur_pipeline_{};
    u32 width_ = 0;
    u32 height_ = 0;
};

class EffectsPass {
public:
    static constexpr u32 ListTransparentBg = 4;
    static constexpr u32 ListTransparentFg = 5;
    static constexpr u32 ListTopMost = 6;

    bool Start(CoreTargets& targets);
    void Stop();

    void RecordHidden(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                      CoreState::Ref point_light_grid, const CoreState::TextureRoot& shadows,
                      u32 collision_depth_srv, u32 behind_srv);

    void RecordList(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                    u32 effect_list, CoreState::Ref point_light_grid,
                    const CoreState::TextureRoot& shadows, u32 behind_srv);

private:
    struct PfxLayoutPass {
        u32 depth_srv;
        u32 behind_srv;
        u32 near_shadow;
        u32 far_shadow;
    };

    Pipeline* GetPipeline(bool hidden, u32 skinned, u32 blend, u32 depth_mode, bool depth_writes);
    void DrawRuns(CommandList& list, const Scene::EffectHeader& frame, const u8* data, u64 address,
                  u32 first_list, u32 end_list, bool hidden, bool depth_writes,
                  CoreState::Ref point_light_grid, const PfxLayoutPass& pass);

    CoreTargets* t_ = nullptr;
};

class EnemiesPass {
public:
    bool Start(CoreTargets& targets);
    void Stop();

    [[nodiscard]] static bool HasSelfTranslucent(const Scene::Header& header) noexcept;

    void RecordSelfTranslucent(CommandList& list, const Scene::Header& header, const u8* data,
                               u64 address, CoreState::Ref point_light_grid);
    void RecordDepth(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                     CoreState::Ref point_light_grid);
    void RecordForward(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                       CoreState::Ref point_light_grid, u32 self_translucent_color_srv);
    void RecordAlpha(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                     CoreState::Ref point_light_grid);

private:
    void DrawRange(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                   CoreState::Ref point_light_grid, const Pipeline* pipelines, u32 first_list,
                   u32 end_list, u32 self_translucent_color_srv);

    CoreTargets* t_ = nullptr;
    std::array<Pipeline, Scene::EnemyLists> forward_{};
    std::array<Pipeline, Scene::EnemySelfTranslucentLists> depth_{};
};

} // namespace Gr2Port::D3D12
