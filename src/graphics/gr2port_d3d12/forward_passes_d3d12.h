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

/// Shared helper returning the game's 8 blend modes (used by Effects and CharacterGlass).
D3D12_RENDER_TARGET_BLEND_DESC GameBlendDesc(u32 mode);

class SelfTranslucentPass {
public:
    static constexpr DXGI_FORMAT ColorFormat = DXGI_FORMAT_R8G8B8A8_UNORM;
    static constexpr DXGI_FORMAT DepthFormat = DXGI_FORMAT_D32_FLOAT_S8X24_UINT;

    bool Start(CoreTargets& targets);
    bool Resize(u32 width, u32 height);
    void Stop();

    using InnerFn = std::function<void(CommandList&, D3D12_CPU_DESCRIPTOR_HANDLE rtv,
                                       D3D12_CPU_DESCRIPTOR_HANDLE dsv)>;
    void Record(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                bool has_extra_bodies, const InnerFn& inner_draws);

    [[nodiscard]] u32 ColorSrv() const noexcept { return color_srv_.index; }
    [[nodiscard]] u32 DepthSrv() const noexcept { return depth_srv_.index; }

private:
    CoreTargets* t_ = nullptr;
    ComPtr<ID3D12DescriptorHeap> rtv_heap_;
    ComPtr<ID3D12DescriptorHeap> dsv_heap_;
    ResourcePtr color_;
    ResourcePtr depth_;
    DescriptorSlot color_srv_;
    DescriptorSlot depth_srv_;
    D3D12_RESOURCE_STATES color_state_ = D3D12_RESOURCE_STATE_COMMON;
    D3D12_RESOURCE_STATES depth_state_ = D3D12_RESOURCE_STATE_COMMON;
    Pipeline skin_pipeline_{};
    u32 width_ = 0;
    u32 height_ = 0;
    bool cleared_ = false;
};

class CharacterGlassPass {
public:
    bool Start(CoreTargets& targets);
    void Stop();

    void Record(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                const CoreState::TextureRoot& shadows);

private:
    CoreTargets* t_ = nullptr;
    std::array<std::array<Pipeline, 8>, 2> pipelines_{};
};

class ContoursPass {
public:
    bool Start(CoreTargets& targets);
    void Stop();

    void Record(CommandList& list, const Scene::Header& header, const u8* data, u64 address);

private:
    CoreTargets* t_ = nullptr;
    Pipeline pipeline_{};
};

class GlassPass {
public:
    bool Start(CoreTargets& targets);
    bool Resize(u32 width, u32 height);
    void Stop();

    using FogApplyFn = std::function<void(CommandList&)>;
    void Record(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                CoreState::Ref light_ref, const CoreState::TextureRoot& shadows,
                const FogApplyFn& apply_fog);
    void RefreshBehind(CommandList& list);

    [[nodiscard]] u32 BehindSrv() const noexcept { return behind_srv_.index; }

private:
    CoreTargets* t_ = nullptr;
    ComPtr<ID3D12DescriptorHeap> rtv_heap_;
    ResourcePtr behind_;
    DescriptorSlot behind_srv_;
    D3D12_RESOURCE_STATES behind_state_ = D3D12_RESOURCE_STATE_COMMON;
    Pipeline pipeline_{};
    u32 width_ = 0;
    u32 height_ = 0;
    bool behind_cleared_ = false;
};

class WaterPass {
public:
    bool Start(CoreTargets& targets);
    bool Resize(u32 width, u32 height);
    void Stop();

    void Record(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                CoreState::Ref point_light_grid, const CoreState::TextureRoot& shadows,
                u32 behind_srv);

private:
    CoreTargets* t_ = nullptr;
    ResourcePtr depth_copy_;
    DescriptorSlot depth_copy_srv_;
    D3D12_RESOURCE_STATES depth_copy_state_ = D3D12_RESOURCE_STATE_COMMON;
    Pipeline pipeline_{};
    u32 width_ = 0;
    u32 height_ = 0;
};

} // namespace Gr2Port::D3D12
