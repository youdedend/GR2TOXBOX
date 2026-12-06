// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/surface_blur.frag.
#include "common/pfx_common.hlsli"
cbuffer SurfaceBlurPfxRoot : register(b1) {
    uint2 axis_words;
    uint2 sb_pad;
};
#define axis_address ArenaMake(axis_words.x, axis_words.y)
cbuffer SurfaceBlurPassTextures : register(b2) {
    uint source_texture;
    uint mask_texture;
    uint2 sb_tex_pad;
};
static float4 pfx_frag_coord;
static float pfx_frag_depth;
static bool pfx_front_facing;
static uint draw_index;
static float4 color0;
struct PfxPsIn {
    float4 position : SV_Position;
    float2 uv : TEXCOORD0;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
};
void game_main() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u;
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef axis = axis_address;
    v2 = u(pfx_frag_coord.x);
    v3 = u(pfx_frag_coord.y);
    if (exec_lo != 0u) {
        v4 = cvt_i32(f(v2));
    }
    s8 = PfxWord(axis, uint(0));
    s9 = PfxWord(axis, uint(1));
    if (exec_lo != 0u) {
        v5 = cvt_i32(f(v3));
    }
    vcc_lo = s8 * 0xfffffff6u;
    if (exec_lo != 0u) {
        v0 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0xfffffff6u;
    if (exec_lo != 0u) {
        v1 = abs_diff(vcc_lo, 0x0u) + v5;
        v2 = 0x0u;
        v6 = 0x0u;
    }
    vcc_lo = s8 * 0xfffffff8u;
    if (exec_lo != 0u) {
        v8 = 0x0u;
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v0),
                int(v1)), int(v2));
            v26 = u(t_out.x);
            v27 = u(t_out.y);
        }
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v4),
                int(v5)), int(v6));
            v0 = u(t_out.x);
            v1 = u(t_out.y);
            v2 = u(t_out.z);
            v3 = u(t_out.w);
        }
        v6 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0xfffffff8u;
    if (exec_lo != 0u) {
        v7 = abs_diff(vcc_lo, 0x0u) + v5;
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v6),
                int(v7)), int(v8));
            v24 = u(t_out.x);
            v25 = u(t_out.y);
        }
    }
    vcc_lo = s8 * 0xfffffffau;
    if (exec_lo != 0u) {
        v6 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0xfffffffau;
    if (exec_lo != 0u) {
        v7 = abs_diff(vcc_lo, 0x0u) + v5;
        v8 = 0x0u;
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v6),
                int(v7)), int(v8));
            v22 = u(t_out.x);
            v23 = u(t_out.y);
        }
    }
    vcc_lo = s8 * 0xfffffffcu;
    if (exec_lo != 0u) {
        v6 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0xfffffffcu;
    if (exec_lo != 0u) {
        v7 = abs_diff(vcc_lo, 0x0u) + v5;
        v8 = 0x0u;
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v6),
                int(v7)), int(v8));
            v20 = u(t_out.x);
            v21 = u(t_out.y);
        }
    }
    vcc_lo = s8 * 0xfffffffeu;
    if (exec_lo != 0u) {
        v6 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0xfffffffeu;
    if (exec_lo != 0u) {
        v7 = abs_diff(vcc_lo, 0x0u) + v5;
        v8 = 0x0u;
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v6),
                int(v7)), int(v8));
            v18 = u(t_out.x);
            v19 = u(t_out.y);
        }
    }
    vcc_lo = s8 * 0x2u;
    if (exec_lo != 0u) {
        v6 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0x2u;
    if (exec_lo != 0u) {
        v7 = abs_diff(vcc_lo, 0x0u) + v5;
        v8 = 0x0u;
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v6),
                int(v7)), int(v8));
            v16 = u(t_out.x);
            v17 = u(t_out.y);
        }
    }
    s11 = 0x3f999999u;
    vcc_lo = s8 * 0x4u;
    if (exec_lo != 0u) {
        v10 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0x4u;
    if (exec_lo != 0u) {
        v11 = abs_diff(vcc_lo, 0x0u) + v5;
    }
    vcc_lo = s8 * 0x6u;
    if (exec_lo != 0u) {
        v7 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0x6u;
    if (exec_lo != 0u) {
        v8 = abs_diff(vcc_lo, 0x0u) + v5;
    }
    vcc_lo = s8 * 0x8u;
    if (exec_lo != 0u) {
        v13 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0x8u;
    if (exec_lo != 0u) {
        v14 = abs_diff(vcc_lo, 0x0u) + v5;
        v15 = 0x0u;
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v13),
                int(v14)), int(v15));
            v13 = u(t_out.x);
            v14 = u(t_out.y);
        }
    }
    s15 = 0x3fe66666u;
    if (exec_lo != 0u) {
        v12 = 0x0u;
        v9 = 0x0u;
    }
    s10 = 0x3f7ffffeu;
    vcc_lo = s8 * 0xau;
    if (exec_lo != 0u) {
        v6 = abs_diff(vcc_lo, 0x0u) + v4;
    }
    vcc_lo = s9 * 0xau;
    s12 = 0x3fb33333u;
    s13 = 0x3fccccccu;
    s14 = s9 * 0xcu;
    if (exec_lo != 0u) {
        v29 = u(f(v26) * f(v26));
        v29 = u(f(v27) * f(v27) + f(v29));
        v28 = u(1.0 - f(v29));
        v15 = packHalf2x16(float2(f(v2), f(v3)));
        v3 = u(f(v0) * f(v0));
        v3 = u(f(v1) * f(v1) + f(v3));
        v2 = u(1.0 - f(v3));
        v30 = u(sqrt(f(v2)));
        v2 = u((f(v0) * f(v30)) * 2.0);
        v1 = u((f(v1) * f(v30)) * 2.0);
        v3 = u(fma(-f(v3), 2.0, 2.0));
        v0 = u(fma(-f(v29), f(s10), f(s10)));
        v0 = u(f(v3) + f(v0));
        v3 = u(sqrt(f(v28)));
        v26 = u(f(v26) * f(v3));
        v3 = u(f(v27) * f(v3));
        v3 = u(f(v3) * f(0x3f7ffffeu) + f(v1));
        v26 = u(f(v26) * f(0x3f7ffffeu) + f(v2));
        v2 = u(f(v24) * f(v24));
        v2 = u(f(v25) * f(v25) + f(v2));
        v1 = u(1.0 - f(v2));
        v1 = u(sqrt(f(v1)));
        v2 = u(fma(-f(v2), f(s11), f(s11)));
        v25 = u(f(v25) * f(v1));
        v3 = u(f(v25) * f(0x3f999999u) + f(v3));
        v24 = u(f(v24) * f(v1));
        v1 = u(f(v22) * f(v22));
        v1 = u(f(v23) * f(v23) + f(v1));
        v24 = u(f(v24) * f(0x3f999999u) + f(v26));
        v0 = u(f(v0) + f(v2));
        v2 = u(1.0 - f(v1));
        v2 = u(sqrt(f(v2)));
        v22 = u(f(v22) * f(v2));
        v23 = u(f(v23) * f(v2));
        v2 = u(f(v22) * f(0x3fb33333u) + f(v24));
        v22 = u(f(v20) * f(v20));
        v22 = u(f(v21) * f(v21) + f(v22));
        v1 = u(fma(-f(v1), f(s12), f(s12)));
        v1 = u(f(v0) + f(v1));
        v0 = u(f(v23) * f(0x3fb33333u) + f(v3));
        v3 = u(1.0 - f(v22));
        v3 = u(sqrt(f(v3)));
        v20 = u(f(v20) * f(v3));
        v2 = u(f(v20) * f(0x3fccccccu) + f(v2));
        v3 = u(f(v21) * f(v3));
        v21 = u(f(v18) * f(v18));
        v21 = u(f(v19) * f(v19) + f(v21));
        v20 = u(1.0 - f(v21));
        v20 = u(sqrt(f(v20)));
        v21 = u(fma(-f(v21), f(s15), f(s15)));
        v18 = u(f(v18) * f(v20));
        v0 = u(f(v3) * f(0x3fccccccu) + f(v0));
        v22 = u(fma(-f(v22), f(s13), f(s13)));
        v1 = u(f(v1) + f(v22));
        v22 = u(f(v19) * f(v20));
        v1 = u(f(v1) + f(v21));
        v3 = u(f(v18) * f(0x3fe66666u) + f(v2));
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v10),
                int(v11)), int(v12));
            v20 = u(t_out.x);
            v21 = u(t_out.y);
        }
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v7),
                int(v8)), int(v9));
            v18 = u(t_out.x);
            v19 = u(t_out.y);
        }
        v2 = u(f(v16) * f(v16));
        v2 = u(f(v17) * f(v17) + f(v2));
        v7 = u(1.0 - f(v2));
        v8 = 0x0u;
        v9 = u(f(v22) * f(0x3fe66666u) + f(v0));
        v0 = u(fma(-f(v2), f(s15), f(s15)));
        v2 = 0x0u;
        v11 = 0x0u;
        v12 = u(f(v1) + f(v0));
        v0 = u(sqrt(f(v7)));
        v7 = abs_diff(vcc_lo, 0x0u) + v5;
        v1 = u(f(v16) * f(v0));
    }
    vcc_lo = s8 * 0xfffffff4u;
    s8 = s8 * 0xcu;
    if (exec_lo != 0u) {
        v10 = u(f(v17) * f(v0));
        v0 = abs_diff(vcc_lo, 0x0u) + v4;
        v16 = u(f(v1) * f(0x3fe66666u) + f(v3));
        v17 = u(f(v10) * f(0x3fe66666u) + f(v9));
        v9 = abs_diff(s8, 0x0u) + v4;
    }
    vcc_lo = s9 * 0xfffffff4u;
    if (exec_lo != 0u) {
        v1 = abs_diff(vcc_lo, 0x0u) + v5;
        v10 = abs_diff(s14, 0x0u) + v5;
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v0),
                int(v1)), int(v2));
            v0 = u(t_out.x);
            v1 = u(t_out.y);
        }
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v6),
                int(v7)), int(v8));
            v4 = u(t_out.x);
            v5 = u(t_out.y);
        }
        {
            float4 t_out = PfxFetch(source_texture, int2(int(v9),
                int(v10)), int(v11));
            v2 = u(t_out.x);
            v3 = u(t_out.y);
        }
        v7 = u(f(v13) * f(v13));
        v7 = u(f(v14) * f(v14) + f(v7));
        v6 = u(1.0 - f(v7));
        v9 = u(sqrt(f(v6)));
        v8 = u(fma(-f(v7), f(s11), f(s11)));
        v7 = u(f(v13) * f(v9));
        v6 = u(f(v14) * f(v9));
        v10 = u(f(v20) * f(v20));
        v10 = u(f(v21) * f(v21) + f(v10));
        v9 = u(1.0 - f(v10));
        v13 = u(sqrt(f(v9)));
        v9 = u(f(v18) * f(v18));
        v9 = u(f(v19) * f(v19) + f(v9));
        v14 = u(fma(-f(v10), f(s13), f(s13)));
        v11 = u(f(v21) * f(v13));
        v13 = u(f(v20) * f(v13));
        v10 = u(f(v13) * f(0x3fccccccu) + f(v16));
        v13 = u(f(v12) + f(v14));
        v12 = u(1.0 - f(v9));
        v12 = u(sqrt(f(v12)));
        v9 = u(fma(-f(v9), f(s12), f(s12)));
        v9 = u(f(v13) + f(v9));
        v13 = u(f(v18) * f(v12));
        v10 = u(f(v13) * f(0x3fb33333u) + f(v10));
        v11 = u(f(v11) * f(0x3fccccccu) + f(v17));
        v8 = u(f(v9) + f(v8));
        v9 = u(f(v19) * f(v12));
        v9 = u(f(v9) * f(0x3fb33333u) + f(v11));
        v7 = u(f(v7) * f(0x3f999999u) + f(v10));
        v6 = u(f(v6) * f(0x3f999999u) + f(v9));
        v10 = u(f(v4) * f(v4));
        v10 = u(f(v5) * f(v5) + f(v10));
        v9 = u(1.0 - f(v10));
        v9 = u(sqrt(f(v9)));
        v10 = u(fma(-f(v10), f(s10), f(s10)));
        v10 = u(f(v8) + f(v10));
        v8 = u(f(v5) * f(v9));
        v5 = u(f(0xc10cccccu) + f(v10));
        v4 = u(f(v4) * f(v9));
        v4 = u(f(v4) * f(0x3f7ffffeu) + f(v7));
        v7 = u(f(v2) * f(v2));
        v7 = u(f(v3) * f(v3) + f(v7));
        v7 = u(1.0 - f(v7));
        v6 = u(f(v8) * f(0x3f7ffffeu) + f(v6));
        v8 = u(f(v0) * f(v0));
        v8 = u(f(v1) * f(v1) + f(v8));
        v9 = u(1.0 - f(v8));
        v10 = u(sqrt(f(v9)));
        v8 = u(f(v10) * f(v0));
        v1 = u(f(v10) * f(v1));
        v0 = u(f(v9) + f(v7));
        v0 = u(f(v0) * f(0x3f4cccccu) + f(v5));
        v5 = u(sqrt(f(v7)));
        v8 = u(f(v2) * f(v5) + f(v8));
        v2 = u(f(v8) * f(0x3f4cccccu) + f(v4));
        v1 = u(f(v3) * f(v5) + f(v1));
        v3 = u(f(v1) * f(0x3f4cccccu) + f(v6));
        v1 = u(f(v2) * f(v2));
        v1 = u(f(v3) * f(v3) + f(v1));
        v1 = u(f(v0) * f(v0) + f(v1));
        v4 = u(1.0 / sqrt(f(v1)));
        v1 = u(f(v4) * f(v2));
        v2 = u(-f(v4) * f(v0));
        v0 = u(f(v4) * f(v3));
        v3 = u(f(v1) * f(v1));
        v3 = u(f(v0) * f(v0) + f(v3));
        v3 = u(max(f(0x358637bdu), f(v3)));
        v2 = u(0.5 * f(v2) + 0.5);
        v3 = u(1.0 / sqrt(f(v3)));
        v2 = u(sqrt(abs(f(v2))));
        v2 = u(f(v3) * f(v2));
        v1 = u(f(v2) * f(v1));
        v0 = u(f(v2) * f(v0));
        v0 = packHalf2x16(float2(f(v1), f(v0)));
    }
    if (exec_lo == 0u) discard;
    color0 = float4(unpackHalf2x16(v0), unpackHalf2x16(v15));
    return;
}
// The game blurs only where the stencil holds 0x11, which the mask stands for.
void PfxProgram() {
    if (PfxFetch(mask_texture, int2(pfx_frag_coord.xy), 0).r ==
        0.0) {
        discard;
    }
    game_main();
}

PfxPsOut main(PfxPsIn inp) {
    pfx_frag_coord = inp.position;
    pfx_frag_depth = inp.position.z;
    pfx_front_facing = true;
    draw_index = 0u;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    return o;
}
