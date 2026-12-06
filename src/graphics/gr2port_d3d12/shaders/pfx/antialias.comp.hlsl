// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/antialias.comp.
#include "common/pfx_common.hlsli"
cbuffer AntialiasPfxRoot : register(b1) {
    uint2 constants_words;
    uint pfx_output_raw;
    uint pfx_row_pitch;
    uint pfx_output_offset;
    uint scene_texture;
};
#define constants_address ArenaMake(constants_words.x, constants_words.y)
cbuffer AntialiasPassTextures : register(b2) {
    uint color_texture;
    uint history_texture;
    uint velocity_texture;
    uint aa_tex_pad;
};
static uint3 pfx_group_id;
static uint3 pfx_local_id;
static uint3 pfx_dispatch_id;
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint s0 = 0u, s1 = 0u, s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s14 = 0u, s15 = 0u;
    uint s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u;
    uint s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef constants = constants_address;
    s14 = pfx_group_id.x;
    s15 = pfx_group_id.y;
    v0 = pfx_local_id.x;
    v1 = pfx_local_id.y;
    v2 = pfx_local_id.z;
    vcc_lo = s14 * 0x8u;
    s24 = PfxWord(constants, uint(0));
    s25 = PfxWord(constants, uint(1));
    s26 = PfxWord(constants, uint(2));
    s27 = PfxWord(constants, uint(3));
    s14 = s15 * 0x8u;
    {
        uint c_out = exec_lo != 0u && (vcc_lo > 0xffffffffu - v0) ? 1u : 0u;
        if (exec_lo != 0u) v21 = vcc_lo + v0;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint c_out = exec_lo != 0u && (s14 > 0xffffffffu - v1) ? 1u : 0u;
        if (exec_lo != 0u) v22 = s14 + v1;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v24 = cvt_i32(f(s24));
        v23 = cvt_i32(f(s25));
    }
    {
        uint c_out = exec_lo != 0u && (int(v22) >= int(v23)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint c_out = exec_lo != 0u && (int(v21) >= int(v24)) ? 1u : 0u;
        s14 = c_out;
        s15 = 0u;
    }
    {
        uint m_out = (~((s14 & 1u) | (vcc_lo & 1u)) & 1u);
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
            v1 = u(float(int(v21)));
            v0 = u(float(int(v22)));
            v25 = u(0.5 + f(v1));
            v26 = u(0.5 + f(v0));
            v13 = u(f(s26) * f(v25));
            v14 = u(f(s27) * f(v26));
            v12 = 0xffffu;
            {
                float4 t_out = PfxGatherAlpha(color_texture, SMP_LINEAR_CLAMP, (float2(f(v13), f(v14)) + float2(int(bfe_i(uint(v12), uint(0), uint(6))),
                    int(bfe_i(uint(v12), uint(8), uint(6)))) /
                    float2(PfxTexSize(color_texture))));
                v4 = u(t_out.x);
                v5 = u(t_out.y);
                v6 = u(t_out.z);
                v7 = u(t_out.w);
            }
            {
                float4 t_out = PfxGatherAlpha(color_texture, SMP_LINEAR_CLAMP, float2(f(v13), f(v14)));
                v8 = u(t_out.x);
                v9 = u(t_out.y);
                v10 = u(t_out.z);
                v11 = u(t_out.w);
            }
            {
                float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v13),
                    f(v14)), 0.0);
                v0 = u(t_out.x);
                v1 = u(t_out.y);
                v2 = u(t_out.z);
                v3 = u(t_out.w);
            }
            v19 = v13;
            v17 = v14;
            v5 = u(max(max(f(v10), f(v8)), f(v4)));
            v11 = u(min(min(f(v10), f(v8)), f(v4)));
            v5 = u(max(max(f(v3), f(v5)), f(v6)));
            v11 = u(min(min(f(v3), f(v11)), f(v6)));
            v12 = u(f(0x3e000000u) * f(v5));
            v11 = u(f(v5) - f(v11));
            v5 = u(max(f(0x3d800000u), f(v12)));
        }
        {
            uint c_out = exec_lo != 0u && (!(f(v11) < f(v5))) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s14 = s_old;
            s15 = 0u;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v15 = 0x1ffu;
                v16 = v19;
                v18 = 0xff01u;
                v20 = v17;
                {
                    float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, (float2(f(v19), f(v20)) + float2(int(bfe_i(uint(v18), uint(0), uint(6))),
                        int(bfe_i(uint(v18), uint(8), uint(6)))) /
                        float2(PfxTexSize(color_texture))), 0.0);
                    v18 = u(t_out.w);
                }
                {
                    float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, (float2(f(v16), f(v17)) + float2(int(bfe_i(uint(v15), uint(0), uint(6))),
                        int(bfe_i(uint(v15), uint(8), uint(6)))) /
                        float2(PfxTexSize(color_texture))), 0.0);
                    v19 = u(t_out.w);
                }
                v12 = u(f(v8) + f(v6));
                v15 = u(f(v4) + f(v10));
                v5 = u(-2.0 * f(v3) + f(v12));
                v2 = u(-2.0 * f(v3) + f(v15));
                v0 = s26;
                v1 = s27;
            }
            s18 = 0x3fc00000u;
            if (exec_lo != 0u) {
                v16 = u(f(v9) + f(v18));
                v17 = u(f(v19) + f(v7));
                v20 = u(f(v7) + f(v18));
                v7 = u(f(v19) + f(v9));
                v7 = u(-2.0 * f(v8) + f(v7));
                v18 = u(-2.0 * f(v10) + f(v16));
                v20 = u(-2.0 * f(v6) + f(v20));
                v9 = u(abs(f(v20)) + abs(f(v7)));
                v7 = u(-2.0 * f(v4) + f(v17));
                v7 = u(abs(f(v18)) + abs(f(v7)));
                v7 = u(2.0 * abs(f(v5)) + f(v7));
                v9 = u(2.0 * abs(f(v2)) + f(v9));
            }
            {
                uint c_out = exec_lo != 0u && (f(v7) >= f(v9)) ? 1u : 0u;
                s16 = c_out;
                s17 = 0u;
            }
            if (exec_lo != 0u) {
                v2 = (s16 & 1u) != 0u ? v6 : v4;
                v4 = (s16 & 1u) != 0u ? v8 : v10;
                v6 = u(f(v2) - f(v3));
                v5 = u(f(v4) - f(v3));
            }
            {
                uint c_out = exec_lo != 0u && (abs(f(v6)) >= abs(f(v5))) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v2 = (vcc_lo & 1u) != 0u ? v2 : v4;
                v5 = u(max(abs(f(v6)), abs(f(v5))));
                v27 = (s16 & 1u) != 0u ? v0 : 0x0u;
                v20 = (s16 & 1u) != 0u ? 0x0u : v1;
                v4 = u(f(v3) + f(v2));
                v2 = (s16 & 1u) != 0u ? v1 : v0;
                v8 = (vcc_lo & 1u) != 0u ? (v2 ^ 0x80000000u) : v2;
                v2 = u(0.5 * f(v8) + f(v14));
                v6 = (s16 & 1u) != 0u ? v2 : v14;
                v2 = u(0.5 * f(v8) + f(v13));
                v18 = u(f(0x3e800000u) * f(v5));
                v5 = (s16 & 1u) != 0u ? v13 : v2;
                v1 = u(f(v5) - f(v27));
                v2 = u(f(v6) - f(v20));
                v5 = u(f(v27) + f(v5));
                v6 = u(f(v6) + f(v20));
                {
                    float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v1), f(v2)), 0.0);
                    v10 = u(t_out.w);
                }
                {
                    float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                    v30 = u(t_out.w);
                }
                v0 = u(f(s18) * -f(v27) + f(v1));
                v31 = u(f(s18) * -f(v20) + f(v2));
                v29 = u(f(v27) * f(0x3fc00000u) + f(v5));
                v28 = u(f(v20) * f(0x3fc00000u) + f(v6));
                v19 = u(0.5 * f(v4));
                v10 = u(-0.5 * f(v4) + f(v10));
                v30 = u(-0.5 * f(v4) + f(v30));
            }
            {
                uint c_out = exec_lo != 0u && (abs(f(v10)) >= f(v18)) ? 1u : 0u;
                s20 = c_out;
                s21 = 0u;
            }
            {
                uint c_out = exec_lo != 0u && (abs(f(v30)) >= f(v18)) ? 1u : 0u;
                s22 = c_out;
                s23 = 0u;
            }
            if (exec_lo != 0u) {
                v0 = (s20 & 1u) != 0u ? v1 : v0;
                v1 = (s20 & 1u) != 0u ? v2 : v31;
                v4 = (s22 & 1u) != 0u ? v5 : v29;
                v5 = (s22 & 1u) != 0u ? v6 : v28;
            }
            {
                uint m_out = (~((s22 & 1u) & (s20 & 1u)) & 1u);
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint s_in = (vcc_lo & 1u);
                uint s_old = exec_lo;
                exec_lo = (s_in & exec_lo);
                scc = exec_lo != 0u ? 1u : 0u;
                s18 = s_old;
                s19 = 0u;
            }
            if (!(exec_lo == 0u)) {
                {
                    uint m_out = ~(s20 & 1u) & 1u;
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
                        {
                            float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                            v10 = u(t_out.w);
                        }
                    }
                }
                exec_lo = vcc_lo;
                {
                    uint m_out = ~(s22 & 1u) & 1u;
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
                        {
                            float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                            v30 = u(t_out.w);
                        }
                    }
                }
                exec_lo = vcc_lo;
                if (exec_lo != 0u) {
                    v6 = u(f(v10) - f(v19));
                    v10 = (s20 & 1u) != 0u ? v10 : v6;
                    v6 = u(f(v30) - f(v19));
                    v30 = (s22 & 1u) != 0u ? v30 : v6;
                    v6 = u(2.0 * f(v20) + f(v5));
                }
                {
                    uint c_out = exec_lo != 0u && (abs(f(v10)) >= f(v18)) ? 1u : 0u;
                    s22 = c_out;
                    s23 = 0u;
                }
                {
                    uint c_out = exec_lo != 0u && (abs(f(v30)) >= f(v18)) ? 1u : 0u;
                    s20 = c_out;
                    s21 = 0u;
                }
                if (exec_lo != 0u) {
                    v5 = (s20 & 1u) != 0u ? v5 : v6;
                    v6 = u(2.0 * f(v27) + f(v4));
                    v4 = (s20 & 1u) != 0u ? v4 : v6;
                    v6 = u(-2.0 * f(v20) + f(v1));
                }
                {
                    uint m_out = (~((s22 & 1u) & (s20 & 1u)) & 1u);
                    scc = m_out != 0u ? 1u : 0u;
                    vcc_lo = m_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v1 = (s22 & 1u) != 0u ? v1 : v6;
                    v6 = u(-2.0 * f(v27) + f(v0));
                    v0 = (s22 & 1u) != 0u ? v0 : v6;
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
                    {
                        uint m_out = ~(s22 & 1u) & 1u;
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
                            {
                                float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                v10 = u(t_out.w);
                            }
                        }
                    }
                    exec_lo = vcc_lo;
                    {
                        uint m_out = ~(s20 & 1u) & 1u;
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
                            {
                                float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                                v30 = u(t_out.w);
                            }
                        }
                    }
                    exec_lo = vcc_lo;
                    if (exec_lo != 0u) {
                        v6 = u(f(v10) - f(v19));
                        v10 = (s22 & 1u) != 0u ? v10 : v6;
                        v6 = u(f(v30) - f(v19));
                        v30 = (s20 & 1u) != 0u ? v30 : v6;
                        v6 = u(4.0 * f(v20) + f(v5));
                    }
                    {
                        uint c_out = exec_lo != 0u && (abs(f(v10)) >= f(v18)) ? 1u : 0u;
                        s22 = c_out;
                        s23 = 0u;
                    }
                    {
                        uint c_out = exec_lo != 0u && (abs(f(v30)) >= f(v18)) ? 1u : 0u;
                        s20 = c_out;
                        s21 = 0u;
                    }
                    if (exec_lo != 0u) {
                        v5 = (s20 & 1u) != 0u ? v5 : v6;
                        v6 = u(4.0 * f(v27) + f(v4));
                        v4 = (s20 & 1u) != 0u ? v4 : v6;
                        v6 = u(-4.0 * f(v20) + f(v1));
                    }
                    {
                        uint m_out = (~((s22 & 1u) & (s20 & 1u)) & 1u);
                        scc = m_out != 0u ? 1u : 0u;
                        vcc_lo = m_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v1 = (s22 & 1u) != 0u ? v1 : v6;
                        v6 = u(-4.0 * f(v27) + f(v0));
                        v0 = (s22 & 1u) != 0u ? v0 : v6;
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
                        {
                            uint m_out = ~(s22 & 1u) & 1u;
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
                                {
                                    float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                    v10 = u(t_out.w);
                                }
                            }
                        }
                        exec_lo = vcc_lo;
                        {
                            uint m_out = ~(s20 & 1u) & 1u;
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
                                {
                                    float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                                    v30 = u(t_out.w);
                                }
                            }
                        }
                        exec_lo = vcc_lo;
                        if (exec_lo != 0u) {
                            v6 = u(f(v10) - f(v19));
                            v10 = (s22 & 1u) != 0u ? v10 : v6;
                        }
                        s22 = 0x41400000u;
                        {
                            uint c_out = exec_lo != 0u && (abs(f(v10)) >= f(v18)) ? 1u : 0u;
                            vcc_lo = c_out;
                            vcc_hi = 0u;
                        }
                        if (exec_lo != 0u) {
                            v28 = u(f(s22) * -f(v27) + f(v0));
                            v6 = u(f(v27) * f(0x41400000u) + f(v4));
                            v27 = u(f(s22) * -f(v20) + f(v1));
                            v0 = (vcc_lo & 1u) != 0u ? v0 : v28;
                            v1 = (vcc_lo & 1u) != 0u ? v1 : v27;
                            v27 = u(f(v30) - f(v19));
                            v30 = (s20 & 1u) != 0u ? v30 : v27;
                        }
                        {
                            uint c_out = exec_lo != 0u && (abs(f(v30)) >= f(v18)) ? 1u : 0u;
                            vcc_lo = c_out;
                            vcc_hi = 0u;
                        }
                        if (exec_lo != 0u) {
                            v4 = (vcc_lo & 1u) != 0u ? v4 : v6;
                            v20 = u(f(0x41400000u) * f(v20));
                        }
                        {
                            uint m_out = ~(vcc_lo & 1u) & 1u;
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
                        if (exec_lo != 0u) {
                            v5 = u(f(v5) + f(v20));
                        }
                    }
                }
            }
            exec_lo = s18;
            if (exec_lo != 0u) {
                v6 = u(f(v12) + f(v15));
                v12 = u(f(v16) + f(v17));
            }
            {
                uint c_out = exec_lo != 0u && (f(v3) < f(v19)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v12 = u(2.0 * f(v6) + f(v12));
                v6 = u(1.0 / f(v11));
                v1 = u(f(v14) - f(v1));
                v0 = u(f(v13) - f(v0));
            }
            s18 = 0x3daaaaabu;
            if (exec_lo != 0u) {
                v11 = u(f(s18) * f(v12) + -f(v3));
                v5 = u(f(v5) - f(v14));
                v12 = u(f(v4) - f(v13));
                v4 = u(clamp(abs(f(v11)) * f(v6), 0.0, 1.0));
                v0 = (s16 & 1u) != 0u ? v0 : v1;
                v1 = (s16 & 1u) != 0u ? v12 : v5;
                v5 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
            }
            {
                uint c_out = exec_lo != 0u && (0.0 > f(v10)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v6 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
            }
            {
                uint c_out = exec_lo != 0u && (0.0 > f(v30)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v2 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
                v10 = u(-2.0 * f(v4) + f(0x40400000u));
                v11 = u(f(v4) * f(v4));
                v4 = u(f(v0) + f(v1));
            }
            {
                uint c_out = exec_lo != 0u && (f(v0) < f(v1)) ? 1u : 0u;
                s18 = c_out;
                s19 = 0u;
            }
            {
                uint c_out = exec_lo != 0u && (v6 != v5) ? 1u : 0u;
                s20 = c_out;
                s21 = 0u;
            }
            {
                uint c_out = exec_lo != 0u && (v2 != v5) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v2 = u(f(v11) * f(v10));
                v4 = u(1.0 / -f(v4));
                v0 = u(min(f(v0), f(v1)));
                v1 = u(f(v2) * f(v2));
            }
            {
                uint m_out = ((s20 & 1u) & (s18 & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s20 = m_out;
                s21 = 0u;
            }
            {
                uint m_out = ((vcc_lo & 1u) & (~(s18 & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v0 = u(f(v4) * f(v0) + 0.5);
            }
            {
                uint m_out = ((vcc_lo & 1u) | (s20 & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v1 = u(f(0x3f400000u) * f(v1));
                v0 = (vcc_lo & 1u) != 0u ? v0 : 0x0u;
                v1 = u(max(f(v0), f(v1)));
                v0 = u(f(v8) * f(v1) + f(v14));
            }
            {
                uint c_out = exec_lo != 0u && (f(v7) >= f(v9)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v2 = u(f(v8) * f(v1) + f(v13));
                v1 = (vcc_lo & 1u) != 0u ? v0 : v14;
                v0 = (s16 & 1u) != 0u ? v13 : v2;
                {
                    float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                    v0 = u(t_out.x);
                    v1 = u(t_out.y);
                    v2 = u(t_out.z);
                }
            }
        }
        exec_lo = s14;
        s8 = PfxWord(constants, uint(4));
        s9 = PfxWord(constants, uint(5));
        if (exec_lo != 0u) {
            v5 = u(float(v21));
            v4 = u(float(v22));
            v5 = u(f(s8) * f(v5));
            v4 = u(f(s9) * f(v4));
            v6 = cvt_i32(f(v5));
            v7 = cvt_i32(f(v4));
            v8 = 0x0u;
            v4 = (PfxFetch(scene_texture, int2(int(v6), int(v7)), 0).a != 0.0 ? 8u : 0u);
            v4 = 0x8u & v4;
        }
        {
            uint c_out = exec_lo != 0u && (0x0u != v4) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v8 = 0x0u;
            }
            s28 = 0x43800000u;
            if (exec_lo != 0u) {
                {
                    float4 t_out = PfxFetch(velocity_texture, int2(int(v6), int(v7)), int(v8));
                    v7 = u(t_out.x);
                    v8 = u(t_out.y);
                }
                v4 = v0;
                v5 = v1;
                v6 = v2;
                v10 = u(f(s24) * f(v7));
                v9 = u(f(s25) * f(v8));
                v11 = u(0.5 * f(v10));
                v25 = u(0.5 * f(v10) + f(v25));
                v26 = u(-0.5 * f(v9) + f(v26));
            }
            {
                uint c_out = exec_lo != 0u && (f(s25) >= f(v26)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            {
                uint c_out = exec_lo != 0u && (f(s24) >= f(v25)) ? 1u : 0u;
                s8 = c_out;
                s9 = 0u;
            }
            if (exec_lo != 0u) {
                v10 = u(min(f(v25), f(v26)));
                v7 = u(f(v11) * f(v11));
                v9 = u(-0.5 * f(v9));
            }
            {
                uint c_out = exec_lo != 0u && (0.0 <= f(v10)) ? 1u : 0u;
                s10 = c_out;
                s11 = 0u;
            }
            if (exec_lo != 0u) {
                v7 = u(f(v9) * f(v9) + f(v7));
            }
            {
                uint c_out = exec_lo != 0u && (f(s28) >= f(v7)) ? 1u : 0u;
                s16 = c_out;
                s17 = 0u;
            }
            {
                uint m_out = ((s8 & 1u) & (vcc_lo & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((s10 & 1u) & (vcc_lo & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((s16 & 1u) & (vcc_lo & 1u));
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
                    v4 = u(f(s26) * f(v25));
                    v5 = u(f(s27) * f(v26));
                    {
                        float4 t_out = PfxSampleLod(history_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                        v4 = u(t_out.x);
                        v5 = u(t_out.y);
                        v6 = u(t_out.z);
                    }
                }
            }
            exec_lo = vcc_lo;
            {
                uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v22) ? 1u : 0u;
                if (exec_lo != 0u) v7 = 0x1u + v22;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v7 = uint(min(int(v23), int(v7)));
                v15 = 0x0u;
                v12 = 0x0u;
                v17 = uint(max(int(0x0u), int(v7)));
            }
            {
                uint c_out = exec_lo != 0u && (0xffffffffu > 0xffffffffu - v21) ? 1u : 0u;
                if (exec_lo != 0u) v7 = 0xffffffffu + v21;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v7 = uint(min(int(v24), int(v7)));
                v10 = uint(max(int(0x0u), int(v7)));
            }
            {
                uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v21) ? 1u : 0u;
                if (exec_lo != 0u) v7 = 0x1u + v21;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v7 = uint(min(int(v24), int(v7)));
                v13 = uint(max(int(0x0u), int(v7)));
            }
            {
                uint c_out = exec_lo != 0u && (0xffffffffu > 0xffffffffu - v22) ? 1u : 0u;
                if (exec_lo != 0u) v7 = 0xffffffffu + v22;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v11 = uint(min(int(v23), int(v7)));
                v7 = uint(min(int(v22), int(v23)));
                v14 = uint(max(int(0x0u), int(v7)));
                v8 = uint(min(int(v24), int(v21)));
                v18 = 0x0u;
                v16 = uint(max(int(0x0u), int(v8)));
                {
                    float4 t_out = PfxFetch(color_texture, int2(int(v16), int(v17)), int(v18));
                    v7 = u(t_out.x);
                    v8 = u(t_out.y);
                    v9 = u(t_out.z);
                }
                v17 = uint(max(int(0x0u), int(v11)));
                v11 = v14;
                v18 = 0x0u;
                {
                    float4 t_out = PfxFetch(color_texture, int2(int(v13), int(v14)), int(v15));
                    v13 = u(t_out.x);
                    v14 = u(t_out.y);
                    v15 = u(t_out.z);
                }
                {
                    float4 t_out = PfxFetch(color_texture, int2(int(v10), int(v11)), int(v12));
                    v10 = u(t_out.x);
                    v11 = u(t_out.y);
                    v12 = u(t_out.z);
                }
                {
                    float4 t_out = PfxFetch(color_texture, int2(int(v16), int(v17)), int(v18));
                    v16 = u(t_out.x);
                    v17 = u(t_out.y);
                    v18 = u(t_out.z);
                }
            }
            vcc_lo = 0x3e800000u;
            s0 = PfxWord(constants, uint(6));
            s1 = PfxWord(constants, uint(7));
            if (exec_lo != 0u) {
                v19 = s0;
                v19 = u(f(s1) - f(v19));
                v20 = u(f(v13) + f(v10));
                v23 = u(max(f(v13), f(v10)));
                v23 = u(max(max(f(v16), f(v23)), f(v7)));
                v10 = u(min(f(v13), f(v10)));
                v13 = u(f(v20) + f(v7));
                v4 = u(min(f(v4), f(v23)));
                v7 = u(min(min(f(v16), f(v10)), f(v7)));
                v10 = u(f(v13) + f(v16));
                v4 = u(max(f(v7), f(v4)));
                v7 = u(f(vcc_lo) * f(v10) + -f(v0));
                v7 = u(abs(f(v7)) * f(v19) + f(s0));
                v4 = u(f(v4) - f(v0));
                v7 = u(clamp(1.0 / f(v7), 0.0, 1.0));
                v0 = u(f(v7) * f(v4) + f(v0));
                v4 = u(max(f(v11), f(v14)));
                v4 = u(max(max(f(v17), f(v4)), f(v8)));
                v7 = u(min(f(v11), f(v14)));
                v4 = u(min(f(v5), f(v4)));
                v5 = u(f(v11) + f(v14));
                v5 = u(f(v5) + f(v8));
                v5 = u(f(v5) + f(v17));
                v7 = u(min(min(f(v17), f(v7)), f(v8)));
                v5 = u(f(vcc_lo) * f(v5) + -f(v1));
                v4 = u(max(f(v7), f(v4)));
                v5 = u(abs(f(v5)) * f(v19) + f(s0));
                v4 = u(f(v4) - f(v1));
                v5 = u(clamp(1.0 / f(v5), 0.0, 1.0));
                v7 = u(min(f(v12), f(v15)));
                v7 = u(min(min(f(v18), f(v7)), f(v9)));
                v1 = u(f(v5) * f(v4) + f(v1));
                v4 = u(f(v12) + f(v15));
                v4 = u(f(v4) + f(v9));
                v5 = u(max(f(v12), f(v15)));
                v4 = u(f(v4) + f(v18));
                v5 = u(max(max(f(v18), f(v5)), f(v9)));
                v4 = u(f(vcc_lo) * f(v4) + -f(v2));
                v5 = u(min(f(v6), f(v5)));
                v4 = u(abs(f(v4)) * f(v19) + f(s0));
                v5 = u(max(f(v7), f(v5)));
                v4 = u(clamp(1.0 / f(v4), 0.0, 1.0));
                v5 = u(f(v5) - f(v2));
                v2 = u(f(v4) * f(v5) + f(v2));
            }
        }
        exec_lo = s14;
        if (exec_lo != 0u) {
            v5 = u(max(0.0, f(v0)));
            v6 = u(max(0.0, f(v1)));
            v4 = u(max(0.0, f(v2)));
            v5 = u(log2(f(v5)));
            v6 = u(log2(f(v6)));
            v4 = u(log2(f(v4)));
        }
        s8 = 0x3b4d2e1cu;
        if (exec_lo != 0u) {
            v5 = u(f(0x3ed55555u) * f(v5));
        }
        {
            uint c_out = exec_lo != 0u && (f(s8) > f(v0)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v6 = u(f(0x3ed55555u) * f(v6));
            v8 = u(f(0x3ed55555u) * f(v4));
            v4 = u(exp2(f(v5)));
            v7 = u(exp2(f(v6)));
            v5 = u(exp2(f(v8)));
            v6 = 0x3f870a3du;
            v4 = u(f(v6) * f(v4) + f(0xbd6147aeu));
            v0 = u(f(0x414eb852u) * f(v0));
            v7 = u(f(v6) * f(v7) + f(0xbd6147aeu));
            v8 = u(f(0x414eb852u) * f(v1));
            v6 = u(f(v6) * f(v5) + f(0xbd6147aeu));
            v9 = u(f(0x414eb852u) * f(v2));
            v4 = (vcc_lo & 1u) != 0u ? v0 : v4;
        }
        {
            uint c_out = exec_lo != 0u && (f(s8) > f(v1)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v5 = (vcc_lo & 1u) != 0u ? v8 : v7;
        }
        {
            uint c_out = exec_lo != 0u && (f(s8) > f(v2)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v6 = (vcc_lo & 1u) != 0u ? v9 : v6;
            v7 = v3;
            PfxStoreRgba8(pfx_output_raw, pfx_row_pitch, pfx_output_offset, int2(int(v21), int(v22)), float4(f(v4), f(v5), f(v6), f(v7)));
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
