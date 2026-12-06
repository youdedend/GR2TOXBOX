// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include "graphics/gr2port_d3d12/post_fx_d3d12.h"
#include "graphics/gr2port_d3d12/world_d3d12.h"
namespace Gr2Port::D3D12 {
class LookRenderer {
    CoreTargets* t_ = nullptr;
    Pipeline sky_, luminance_, exposure_, tonemap_, antialias_on_, antialias_off_, composite_;
    BloomPass bloom_;
    MotionBlurPass motion_blur_;
    ResourcePtr aa_history_;
    DescriptorSlot aa_history_srv_;
    D3D12_RESOURCE_STATES aa_history_state_ = D3D12_RESOURCE_STATE_COMMON;
    ArenaAllocation aa_consts_{};
    bool aa_enabled_ = true;
    bool bloom_enabled_ = true;
    bool aa_history_ready_ = false;
    u32 width_ = 0;
    u32 height_ = 0;
    u32 meter_frame_ = 0;

  public:
    bool Start(CoreTargets& targets);
    bool Resize(u32 width, u32 height);
    void RecordSky(CommandList& list, const Scene::Header& h, u64 address);
    void RecordPost(CommandList& list, const Scene::Header& h, const u8* data, u64 address,
                    u32 velocity_raw_srv, u32 velocity_tex_srv, u32 char_depth_srv,
                    const BloomPass::GlowFn& character_glow);
    void RecordComposite(CommandList& list, u64 address, u32 width, u32 height);
    void Stop();
};
} // namespace Gr2Port::D3D12
