// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/motion_blur.frag.
#include "common/pfx_common.hlsli"
cbuffer MotionBlurPfxRoot : register(b1) {
    uint2 constants_words;
    uint character_depth;
    uint pfx_double_step;
};
#define constants_address ArenaMake(constants_words.x, constants_words.y)
#define DoubleStep (pfx_double_step != 0u)
cbuffer MotionBlurPassTextures : register(b2) {
    uint color_texture;
    uint neighbor_texture;
    uint compressed_texture;
    uint scene_depth;
};
static float4 pfx_frag_coord;
static float pfx_frag_depth;
static bool pfx_front_facing;
static uint draw_index;
static float4 attr0;
static float4 color0;
struct PfxPsIn {
    float4 position : SV_Position;
    float4 loc0 : TEXCOORD0;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
};
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint s14 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s28 = 0u, s29 = 0u, s30 = 0u;
    uint s31 = 0u, s32 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef pixel_constants = constants_address;
    {
        const int2 pixel = int2(pfx_frag_coord.xy);
        const float character = PfxFetch(character_depth, pixel, 0).r;
        if (character > 0.0 &&
            character >= PfxFetch(scene_depth, pixel, 0).r) {
            color0 = PfxFetch(color_texture, pixel, 0);
            return;
        }
    }
    v2 = u(pfx_frag_coord.x);
    v3 = u(pfx_frag_coord.y);
    if (exec_lo != 0u) {
        v4 = cvt_i32(f(v2));
    }
    m0 = s14;
    if (exec_lo != 0u) {
        v7 = u(attr0.x);
        v8 = u(attr0.y);
        {
            float4 t_out = PfxSampleLod(neighbor_texture, SMP_POINT_CLAMP, float2(f(v7),
                f(v8)), 0.0);
            v9 = u(t_out.x);
            v10 = u(t_out.y);
        }
        v5 = cvt_i32(f(v3));
        v6 = 0x0u;
        {
            float4 t_out = PfxFetch(color_texture, int2(int(v4),
                int(v5)), int(v6));
            v0 = u(t_out.x);
            v1 = u(t_out.y);
            v2 = u(t_out.z);
            v3 = u(t_out.w);
        }
    }
    s28 = exec_lo;
    s29 = 0u;
    if (exec_lo != 0u) {
        v6 = u(f(v9) * f(v9));
        v6 = u(f(v10) * f(v10) + f(v6));
        v11 = u(max(f(0x358637bdu), f(v6)));
        v6 = u(sqrt(f(v11)));
    }
    {
        uint c_out = exec_lo != 0u && (!(f(v6) < 1.0)) ? 1u : 0u;
        vcc_lo = c_out;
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
            v6 = u(min(f(0x40a00000u), f(v6)));
            v11 = u(1.0 / sqrt(f(v11)));
        }
        s20 = PfxWord(pixel_constants, uint(4));
        s21 = PfxWord(pixel_constants, uint(5));
        s22 = PfxWord(pixel_constants, uint(6));
        s23 = PfxWord(pixel_constants, uint(7));
        if (DoubleStep) {
            s22 = u(2.0 * f(s22));
            s23 = u(2.0 * f(s23));
        }
        if (exec_lo != 0u) {
            v11 = u(f(v11) * f(v6));
            v6 = 0x0u;
            v9 = u(f(s22) * f(v9));
            v12 = u(f(v9) * f(v11) + f(v7));
            {
                float4 t_out = PfxFetch(compressed_texture, int2(int(v4), int(v5)), int(v6));
                v20 = u(t_out.x);
                v21 = u(t_out.y);
            }
            v6 = u(f(s23) * f(v10));
            v10 = u(-f(v6) * f(v11) + f(v8));
            v5 = u(f(v9) * f(v11));
            v9 = u(-f(v9) * f(v11) + f(v7));
            v4 = u(-0.5 * f(v5) + f(v7));
            v14 = u(0.5 * f(v5) + f(v7));
            v7 = u(f(v6) * f(v11));
            v5 = u(-0.5 * f(v7) + f(v8));
            v15 = u(0.5 * f(v7) + f(v8));
            v13 = u(f(v6) * f(v11) + f(v8));
            {
                float4 t_out = PfxSampleLod(compressed_texture, SMP_POINT_CLAMP, float2(f(v9), f(v10)), 0.0);
                v24 = u(t_out.x);
                v25 = u(t_out.y);
            }
            {
                float4 t_out = PfxSampleLod(compressed_texture, SMP_POINT_CLAMP, float2(f(v4), f(v5)), 0.0);
                v22 = u(t_out.x);
                v23 = u(t_out.y);
            }
            {
                float4 t_out = PfxSampleLod(compressed_texture, SMP_POINT_CLAMP, float2(f(v14), f(v15)), 0.0);
                v16 = u(t_out.x);
                v17 = u(t_out.y);
            }
            {
                float4 t_out = PfxSampleLod(compressed_texture, SMP_POINT_CLAMP, float2(f(v12), f(v13)), 0.0);
                v18 = u(t_out.x);
                v19 = u(t_out.y);
            }
            {
                float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v9),
                    f(v10)), 0.0);
                v8 = u(t_out.x);
                v9 = u(t_out.y);
                v10 = u(t_out.z);
                v11 = u(t_out.w);
            }
            {
                float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v4),
                    f(v5)), 0.0);
                v4 = u(t_out.x);
                v5 = u(t_out.y);
                v6 = u(t_out.z);
                v7 = u(t_out.w);
            }
        }
        s30 = 0x42000000u;
        s31 = 0x3ff9999au;
        s32 = 0x3f733333u;
        if (exec_lo != 0u) {
            v30 = u(f(0xc2000000u) * f(v20));
            v28 = u(f(0x42000000u) * f(v21));
            v21 = u(f(s30) * f(v21) + 1.0);
            v26 = u(f(0x42000000u) * f(v20));
            v27 = u(1.0 / -f(v26));
            v29 = u(f(v27) * abs(f(v30)) + 1.0);
            v24 = u(f(0x42000000u) * f(v24));
            v31 = u(1.0 / f(v24));
            v24 = u(clamp(-abs(f(v30)) * f(v31) + 1.0, 0.0, 1.0));
            v22 = u(f(0x42000000u) * f(v22));
            v30 = u(clamp(-abs(f(v30)) * f(v31) + f(s31), 0.0, 1.0));
            v31 = u(clamp(f(s30) * -f(v25) + f(v21), 0.0, 1.0));
            v24 = u(f(v31) * f(v24));
            v25 = u(f(s30) * f(v25) + -f(v28));
            v25 = u(clamp(1.0 + f(v25), 0.0, 1.0));
            v31 = u(clamp(max(0.0, f(v29)), 0.0, 1.0));
            v18 = u(f(0x42000000u) * f(v18));
            v31 = u(f(v25) * f(v31) + f(v24));
            v24 = u(f(0x42000000u) * f(v16));
            v24 = u(1.0 / f(v24));
            v16 = u(clamp(f(s32) + f(v29), 0.0, 1.0));
            v16 = u(f(v30) * f(v16));
            v18 = u(1.0 / f(v18));
            v31 = u(2.0 * f(v16) + f(v31));
            v30 = u(f(0xc1800000u) * f(v20));
            v29 = u(1.0 / f(v22));
            v22 = u(f(s30) * f(v23) + -f(v28));
            v25 = u(clamp(f(s30) * -f(v23) + f(v21), 0.0, 1.0));
            v23 = u(clamp(1.0 + f(v22), 0.0, 1.0));
            v22 = u(f(0x41800000u) * f(v20));
            v20 = u(clamp(-abs(f(v30)) * f(v29) + 1.0, 0.0, 1.0));
            v16 = u(f(v25) * f(v20));
            v29 = u(clamp(-abs(f(v30)) * f(v29) + f(s31), 0.0, 1.0));
            v30 = u(f(v27) * abs(f(v30)) + 1.0);
            v25 = u(clamp(max(0.0, f(v30)), 0.0, 1.0));
            v30 = u(clamp(f(s32) + f(v30), 0.0, 1.0));
            v29 = u(f(v29) * f(v30));
            v30 = u(clamp(f(s30) * -f(v17) + f(v21), 0.0, 1.0));
            v17 = u(f(s30) * f(v17) + -f(v28));
            v28 = u(f(s30) * f(v19) + -f(v28));
            v20 = u(clamp(f(s30) * -f(v19) + f(v21), 0.0, 1.0));
            v19 = u(clamp(-abs(f(v22)) * f(v24) + 1.0, 0.0, 1.0));
            v24 = u(clamp(-abs(f(v22)) * f(v24) + f(s31), 0.0, 1.0));
            v22 = u(f(v27) * abs(f(v22)) + 1.0);
            v16 = u(f(v25) * f(v23) + f(v16));
            v23 = u(clamp(1.0 + f(v17), 0.0, 1.0));
            v25 = u(f(v30) * f(v19));
            v19 = u(f(v27) * abs(f(v26)) + 1.0);
            v27 = u(clamp(max(0.0, f(v22)), 0.0, 1.0));
            v22 = u(clamp(f(s32) + f(v22), 0.0, 1.0));
            v17 = u(2.0 * f(v29) + f(v16));
            v21 = u(f(v23) * f(v27) + f(v25));
            v23 = u(max(0.5, f(v26)));
            v23 = u(1.0 / f(v23));
            v16 = u(f(v23) * f(v0));
            v0 = u(clamp(1.0 + f(v28), 0.0, 1.0));
            v24 = u(f(v24) * f(v22));
            v22 = u(clamp(-abs(f(v26)) * f(v18) + 1.0, 0.0, 1.0));
            v20 = u(f(v20) * f(v22));
            v27 = u(f(v23) + f(v31));
            v25 = u(f(v23) * f(v2));
            v2 = u(f(v23) * f(v3));
            v2 = u(f(v31) * f(v11) + f(v2));
            v16 = u(f(v31) * f(v8) + f(v16));
            v8 = u(f(v23) * f(v1));
            v1 = u(clamp(-abs(f(v26)) * f(v18) + f(s31), 0.0, 1.0));
            v18 = u(clamp(f(s32) + f(v19), 0.0, 1.0));
            v1 = u(f(v1) * f(v18));
            v18 = u(f(v27) + f(v17));
            v21 = u(2.0 * f(v24) + f(v21));
            v8 = u(f(v31) * f(v9) + f(v8));
            v9 = u(clamp(max(0.0, f(v19)), 0.0, 1.0));
            v20 = u(f(v9) * f(v0) + f(v20));
            v25 = u(f(v31) * f(v10) + f(v25));
            v9 = u(f(v4) * f(v17) + f(v16));
            v16 = u(f(v18) + f(v21));
            v10 = u(f(v7) * f(v17) + f(v2));
            v20 = u(2.0 * f(v1) + f(v20));
            v8 = u(f(v17) * f(v5) + f(v8));
            v25 = u(f(v17) * f(v6) + f(v25));
            {
                float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v14),
                    f(v15)), 0.0);
                v4 = u(t_out.x);
                v5 = u(t_out.y);
                v6 = u(t_out.z);
                v7 = u(t_out.w);
            }
            {
                float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v12),
                    f(v13)), 0.0);
                v0 = u(t_out.x);
                v1 = u(t_out.y);
                v2 = u(t_out.z);
                v3 = u(t_out.w);
            }
            v12 = u(f(v16) + f(v20));
            v12 = u(1.0 / f(v12));
            v9 = u(f(v21) * f(v4) + f(v9));
            v8 = u(f(v21) * f(v5) + f(v8));
            v25 = u(f(v21) * f(v6) + f(v25));
            v10 = u(f(v21) * f(v7) + f(v10));
            v9 = u(f(v20) * f(v0) + f(v9));
            v8 = u(f(v20) * f(v1) + f(v8));
            v25 = u(f(v20) * f(v2) + f(v25));
            v10 = u(f(v20) * f(v3) + f(v10));
            v0 = u(f(v12) * f(v9));
            v1 = u(f(v12) * f(v8));
            v2 = u(f(v12) * f(v25));
            v3 = u(f(v12) * f(v10));
        }
    }
    exec_lo = vcc_lo;
    if (exec_lo != 0u) {
        v0 = packHalf2x16(float2(f(v0), f(v1)));
        v1 = packHalf2x16(float2(f(v2), f(v3)));
    }
    exec_lo = s28;
    if (exec_lo == 0u) discard;
    color0 = float4(unpackHalf2x16(v0), unpackHalf2x16(v1));
    return;
}

PfxPsOut main(PfxPsIn inp) {
    pfx_frag_coord = inp.position;
    pfx_frag_depth = inp.position.z;
    pfx_front_facing = true;
    draw_index = 0u;
    attr0 = inp.loc0;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    return o;
}
