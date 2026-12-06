// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/color_backup.comp.
#include "common/pfx_common.hlsli"
cbuffer BackupPfxRoot : register(b1) {
    uint2 size_words;
    uint pfx_output_raw;
    uint pfx_row_pitch;
    uint pfx_output_offset;
    uint bk_root_pad;
};
#define size_address ArenaMake(size_words.x, size_words.y)
cbuffer BackupPassTextures : register(b2) {
    uint input_texture;
    uint3 bk_tex_pad;
};
static uint3 pfx_group_id;
static uint3 pfx_local_id;
static uint3 pfx_dispatch_id;
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u;
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s14 = 0u, s15 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef size = size_address;
    s14 = pfx_group_id.x;
    s15 = pfx_group_id.y;
    v0 = pfx_local_id.x;
    v1 = pfx_local_id.y;
    v2 = pfx_local_id.z;
    s8 = PfxWord(size, uint(0));
    s9 = PfxWord(size, uint(1));
    s10 = PfxWord(size, uint(2));
    s11 = PfxWord(size, uint(3));
    vcc_lo = s14 * 0x8u;
    s14 = s15 * 0x8u;
    {
        uint c_out = exec_lo != 0u && (vcc_lo > 0xffffffffu - v0) ? 1u : 0u;
        if (exec_lo != 0u) v4 = vcc_lo + v0;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint c_out = exec_lo != 0u && (s14 > 0xffffffffu - v1) ? 1u : 0u;
        if (exec_lo != 0u) v5 = s14 + v1;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v0 = cvt_i32(f(s9));
        v1 = cvt_i32(f(s8));
    }
    {
        uint c_out = exec_lo != 0u && (int(v5) >= int(v0)) ? 1u : 0u;
        s8 = c_out;
        s9 = 0u;
    }
    {
        uint c_out = exec_lo != 0u && (int(v4) >= int(v1)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = (~((vcc_lo & 1u) | (s8 & 1u)) & 1u);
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
            v1 = u(float(int(v4)));
            v0 = u(float(int(v5)));
            v1 = u(f(s10) * f(v1));
            v2 = u(f(s11) * f(v0));
            v0 = cvt_i32(f(v1));
            v1 = cvt_i32(f(v2));
            v2 = 0x0u;
            {
                float4 t_out = PfxFetch(input_texture, int2(int(v0),
                    int(v1)), int(v2));
                v0 = u(t_out.x);
                v1 = u(t_out.y);
                v2 = u(t_out.z);
                v3 = u(t_out.w);
            }
            PfxStoreRgba16f(pfx_output_raw, pfx_row_pitch, pfx_output_offset, int2(int(v4), int(v5)), float4(f(v0), f(v1), f(v2), f(v3)));
        }
    }
    return;
}

[numthreads(8, 8, 1)]
void main(uint3 group_id : SV_GroupID, uint3 local_id : SV_GroupThreadID, uint3 dispatch_id : SV_DispatchThreadID) {
    pfx_group_id = group_id;
    pfx_local_id = local_id;
    pfx_dispatch_id = dispatch_id;
    PfxProgram();
}
