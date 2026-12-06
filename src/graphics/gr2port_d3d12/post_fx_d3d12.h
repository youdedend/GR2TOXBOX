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

class BloomPass {
public:
    bool Start(CoreTargets& targets);
    bool Resize(u32 width, u32 height);
    void Stop();

    using GlowFn = std::function<void(CommandList&, u32 width, u32 height)>;
    void Record(CommandList& list, const Scene::Header& header, const u8* data, u64 address,
                const GlowFn& character_glow);

    [[nodiscard]] u32 BloomSrv() const noexcept;

private:
    CoreTargets* t_ = nullptr;
    ComPtr<ID3D12DescriptorHeap> rtv_heap_;
    ComPtr<ID3D12DescriptorHeap> dsv_heap_;

    std::array<ResourcePtr, 3> bloom_{};
    std::array<DescriptorSlot, 3> bloom_srv_{};
    std::array<D3D12_RESOURCE_STATES, 3> bloom_state_{
        D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_COMMON};
    ResourcePtr glow_depth_;
    D3D12_RESOURCE_STATES glow_depth_state_ = D3D12_RESOURCE_STATE_COMMON;

    Pipeline extract_gfx_{};
    Pipeline blur_gfx_{};
    Pipeline depth_copy_gfx_{};
    Pipeline vision_glow_gfx_{};

    u32 scene_w_ = 0;
    u32 scene_h_ = 0;
    u32 bloom_w_ = 0;
    u32 bloom_h_ = 0;
    u32 current_idx_ = 0;
    bool cleared_ = false;
    bool ran_ = false;
};

class MotionBlurPass {
public:
    bool Start(CoreTargets& targets);
    bool Resize(u32 width, u32 height);
    void Stop();

    void Record(CommandList& list, const u8* data, u64 address, u32 velocity_raw_srv,
                u32 velocity_tex_srv, u32 char_depth_srv);

private:
    CoreTargets* t_ = nullptr;
    ComPtr<ID3D12DescriptorHeap> rtv_heap_;

    ResourcePtr tile_raw_;
    DescriptorSlot tile_raw_srv_;
    DescriptorSlot tile_raw_uav_;
    D3D12_RESOURCE_STATES tile_raw_state_ = D3D12_RESOURCE_STATE_COMMON;

    ResourcePtr neighbor_raw_;
    DescriptorSlot neighbor_raw_uav_;
    D3D12_RESOURCE_STATES neighbor_raw_state_ = D3D12_RESOURCE_STATE_COMMON;

    ResourcePtr neighbor_tex_;
    DescriptorSlot neighbor_tex_srv_;
    D3D12_RESOURCE_STATES neighbor_tex_state_ = D3D12_RESOURCE_STATE_COMMON;

    ResourcePtr compressed_tex_;
    DescriptorSlot compressed_tex_srv_;
    D3D12_RESOURCE_STATES compressed_tex_state_ = D3D12_RESOURCE_STATE_COMMON;

    ResourcePtr second_hdr_;
    DescriptorSlot second_hdr_srv_;
    D3D12_RESOURCE_STATES second_hdr_state_ = D3D12_RESOURCE_STATE_COMMON;

    Pipeline compress_comp_{};
    Pipeline tile_comp_{};
    Pipeline neighbor_comp_{};
    Pipeline reconstruct_gfx_{};

    u32 width_ = 0;
    u32 height_ = 0;
};

} // namespace Gr2Port::D3D12
