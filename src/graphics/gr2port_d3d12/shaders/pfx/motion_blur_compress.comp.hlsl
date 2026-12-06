// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/motion_blur_compress.comp.
#include "common/pfx_common.hlsli"
cbuffer MbCompressPfxRoot : register(b1) {
    uint2 constants_words;
    uint pfx_output_raw;
    uint pfx_row_pitch;
    uint pfx_output_offset;
    uint mbc_root_pad;
};
#define constants_address ArenaMake(constants_words.x, constants_words.y)
cbuffer MbCompressPassTextures : register(b2) {
    uint velocity_texture;
    uint depth_texture;
    uint2 mbc_tex_pad;
};
static uint3 pfx_group_id;
static uint3 pfx_local_id;
static uint3 pfx_dispatch_id;
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint s0 = 0u, s8 = 0u, s9 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef constants = constants_address;
    s14 = pfx_group_id.x;
    s15 = pfx_group_id.y;
    v0 = pfx_local_id.x;
    v1 = pfx_local_id.y;
    v2 = pfx_local_id.z;
    vcc_lo = s14 * 0x10u;
    s14 = s15 * 0x10u;
    if (exec_lo != 0u) {
        v2 = abs_diff(vcc_lo, 0x0u) + v0;
        v3 = abs_diff(s14, 0x0u) + v1;
    }
    s14 = PfxWord(constants, uint(0));
    s15 = PfxWord(constants, uint(1));
    if (exec_lo != 0u) {
        v0 = u(float(v3));
        v1 = u(float(v2));
    }
    {
        uint c_out = exec_lo != 0u && (f(s15) < f(v0)) ? 1u : 0u;
        s16 = c_out;
        s17 = 0u;
    }
    {
        uint c_out = exec_lo != 0u && (f(s14) < f(v1)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = (~((vcc_lo & 1u) | (s16 & 1u)) & 1u);
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    {
        uint s_in = (vcc_lo & 1u);
        uint s_old = exec_lo;
        exec_lo = (s_in & exec_lo);
        scc = exec_lo != 0u ? 1u : 0u;
        vcc_lo = s_old;
        vcc_hi = 0u;
    }
    if (!(exec_lo == 0u)) {
        if (exec_lo != 0u) {
            v4 = 0x0u;
            {
                float4 t_out = PfxFetch(velocity_texture, int2(int(v2), int(v3)), int(v4));
                v0 = u(t_out.x);
                v1 = u(t_out.y);
            }
            {
                float4 t_out = float4(1.0, 1.0, 1.0, 1.0) - PfxFetch(depth_texture, int2(int(v2), int(v3)), int(v4));
                v4 = u(t_out.x);
            }
        }
        s0 = PfxWord(constants, uint(6));
        if (exec_lo != 0u) {
            v6 = s15;
            v5 = s0;
            v6 = u(f(s0) * f(v6));
            v7 = u(f(s14) * f(v5));
        }
        s8 = PfxWord(constants, uint(4));
        s9 = PfxWord(constants, uint(5));
        if (exec_lo != 0u) {
            v5 = s9;
            v1 = u(f(v6) * f(v1));
            v6 = u((f(v7) * f(v0)) * 0.5);
            v0 = u(-0.5 * f(v1));
            v6 = u(f(v6) * f(v6));
            v4 = u(2.0 * f(v4) + -1.0);
            v6 = u(f(v0) * f(v0) + f(v6));
            v5 = u(f(s8) * f(v4) + f(v5));
            v0 = u(max(f(0x358637bdu), f(v6)));
            v1 = u(1.0 / f(v5));
            v0 = u(sqrt(f(v0)));
            v1 = u(f(0x3d000000u) * f(v1));
            v0 = u(f(0x3d000000u) * f(v0));
            v1 = u(min(1.0, f(v1)));
            PfxStoreRgba16f(pfx_output_raw, pfx_row_pitch, pfx_output_offset, int2(int(v2), int(v3)), float4(f(v0), f(v1), 0.0, 0.0));
        }
    }
    return;
}

[numthreads(16, 16, 1)]
void main(uint3 group_id : SV_GroupID, uint3 local_id : SV_GroupThreadID, uint3 dispatch_id : SV_DispatchThreadID) {
    pfx_group_id = group_id;
    pfx_local_id = local_id;
    pfx_dispatch_id = dispatch_id;
    PfxProgram();
}
