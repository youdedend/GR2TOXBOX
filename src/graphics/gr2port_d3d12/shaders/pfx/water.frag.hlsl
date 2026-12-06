// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/water.frag.
#include "common/pfx_common.hlsli"
cbuffer EffectWaterDrawRoot : register(b1) {
    uint2 draws_words;
    uint2 lights_words;
    uint2 point_lights_words;
    uint2 light_grid_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define draws_address ArenaMake(draws_words.x, draws_words.y)
#define lights_address ArenaMake(lights_words.x, lights_words.y)
#define point_lights_address ArenaMake(point_lights_words.x, point_lights_words.y)
#define light_grid_address ArenaMake(light_grid_words.x, light_grid_words.y)
cbuffer EffectWaterPassTextures : register(b2) {
    uint depth_texture;
    uint background_texture;
    uint shadow_map;
    uint last_shadow_map;
};
float cube_ma(float x, float y, float z) {
    const float3 a = abs(float3(x, y, z));
    return a.z >= a.x && a.z >= a.y ? 2.0 * z : a.y >= a.x ? 2.0 * y : 2.0 * x;
}
float cube_id(float x, float y, float z) {
    const float3 a = abs(float3(x, y, z));
    if (a.z >= a.x && a.z >= a.y) {
        return z < 0.0 ? 5.0 : 4.0;
    }
    return a.y >= a.x ? (y < 0.0 ? 3.0 : 2.0) : (x < 0.0 ? 1.0 : 0.0);
}
float cube_sc(float x, float y, float z) {
    const float3 a = abs(float3(x, y, z));
    if (a.z >= a.x && a.z >= a.y) {
        return z < 0.0 ? -x : x;
    }
    return a.y >= a.x ? x : (x < 0.0 ? z : -z);
}
float cube_tc(float x, float y, float z) {
    const float3 a = abs(float3(x, y, z));
    if (a.z >= a.x && a.z >= a.y) {
        return -y;
    }
    return a.y >= a.x ? (y < 0.0 ? -z : z) : -y;
}
float3 cube_dir(float s, float t, float face) {
    const float a = 2.0 * (s - 1.5);
    const float b = 2.0 * (t - 1.5);
    switch (int(face + 0.5)) {
    case 0:
        return float3(1.0, -b, -a);
    case 1:
        return float3(-1.0, -b, a);
    case 2:
        return float3(a, 1.0, b);
    case 3:
        return float3(a, -1.0, -b);
    case 4:
        return float3(a, -b, 1.0);
    default:
        return float3(-a, -b, -1.0);
    }
}
static float4 pfx_frag_coord;
static float pfx_frag_depth;
static bool pfx_front_facing;
static uint draw_index;
static float4 attr0;
static float4 attr1;
static float4 attr2;
static float4 attr3;
static float4 attr4;
static float4 attr5;
static float4 attr6;
static float4 attr7;
static float4 color0;
struct PfxPsIn {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
    float4 loc1 : TEXCOORD1;
    float4 loc2 : TEXCOORD2;
    float4 loc3 : TEXCOORD3;
    float4 loc4 : TEXCOORD4;
    float4 loc5 : TEXCOORD5;
    float4 loc6 : TEXCOORD6;
    float4 loc7 : TEXCOORD7;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
    float depth : SV_Depth;
};
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u, v36 = 0u, v37 = 0u, v38 = 0u, v39 = 0u;
    uint v40 = 0u, v41 = 0u, v42 = 0u, v43 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s4 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u;
    uint s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u;
    uint s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u;
    uint s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u;
    uint s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s46 = 0u, s47 = 0u;
    uint s48 = 0u, s49 = 0u, s50 = 0u, s51 = 0u, s52 = 0u, s53 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef draw = ArenaAdd(draws_address, draw_index * 1200u);
    ArenaRef pixel_constants = ArenaAdd(draw, 608u);
    EffectMesh mesh = LoadEffectMesh(ArenaAdd(draw, 1120u));
    ArenaRef lights = lights_address;
    uint reflection = mesh.reflection;
    ArenaRef point_lights = point_lights_address;
    ArenaRef light_grid = light_grid_address;
    uint color_map0 = mesh.color_maps[0];
    uint color_map1 = mesh.color_maps[1];
    uint color_map2 = mesh.color_maps[2];
    uint color_map3 = mesh.color_maps[3];
    uint color_map4 = mesh.color_maps[4];
    const float2 game_size = float2(f(PfxWord(pixel_constants, uint(4))), f(PfxWord(pixel_constants, uint(5))));
    const float2 target_size = float2(PfxTexSize(depth_texture));
    const float2 fetch_scale = target_size / game_size;
    v2 = u(pfx_frag_coord.x * game_size.x / target_size.x);
    v3 = u(pfx_frag_coord.y * game_size.y / target_size.y);
    v4 = u(1.0 - pfx_frag_coord.z);
    v5 = u(1.0 / pfx_frag_coord.w);
    if (exec_lo != 0u) {
        v14 = v4;
    }
    m0 = s12;
    if (exec_lo != 0u) {
        v6 = u(attr5.x);
    }
    s32 = PfxWord(pixel_constants, uint(115));
    if (exec_lo != 0u) {
        v9 = u(f(v6) * f(v6));
        v7 = u(attr5.y);
        v8 = u(attr5.z);
        v9 = u(f(v7) * f(v7) + f(v9));
        v9 = u(f(v8) * f(v8) + f(v9));
        v11 = u(1.0 / sqrt(f(v9)));
    }
    scc = s32 > 0x0u ? 1u : 0u;
    s48 = exec_lo;
    s49 = 0u;
    if (exec_lo != 0u) {
        v9 = u(f(v6) * f(v11));
        v10 = u(f(v7) * f(v11));
        v11 = u(f(v8) * f(v11));
        v27 = u(attr6.x);
    }
    if (!(scc == 0u)) {
        s24 = PfxWord(pixel_constants, uint(112));
        s25 = PfxWord(pixel_constants, uint(113));
        s26 = PfxWord(pixel_constants, uint(114));
        s27 = PfxWord(pixel_constants, uint(115));
        if (exec_lo != 0u) {
            v12 = u(attr5.w);
        }
        s28 = PfxWord(pixel_constants, uint(48));
        s29 = PfxWord(pixel_constants, uint(49));
        if (exec_lo != 0u) {
            v13 = u(attr6.y);
        }
        s12 = PfxWord(pixel_constants, uint(96));
        s13 = PfxWord(pixel_constants, uint(97));
        s14 = PfxWord(pixel_constants, uint(98));
        s15 = PfxWord(pixel_constants, uint(99));
        s16 = PfxWord(pixel_constants, uint(100));
        s17 = PfxWord(pixel_constants, uint(101));
        s18 = PfxWord(pixel_constants, uint(102));
        s19 = PfxWord(pixel_constants, uint(103));
        s20 = PfxWord(pixel_constants, uint(104));
        s21 = PfxWord(pixel_constants, uint(105));
        s22 = PfxWord(pixel_constants, uint(106));
        s23 = PfxWord(pixel_constants, uint(107));
        if (exec_lo != 0u) {
            v16 = u(2.0 * f(v4) + -1.0);
        }
        s33 = 0x0u;
        if (exec_lo != 0u) {
            v21 = 0x0u;
            v15 = u(f(v12) - f(s24));
            v18 = u(f(v15) * f(v15));
            v14 = u(f(v27) - f(s25));
            v17 = u(f(v13) - f(s26));
            v18 = u(f(v14) * f(v14) + f(v18));
            v19 = s29;
            v18 = u(f(v17) * f(v17) + f(v18));
            v18 = u(1.0 / sqrt(f(v18)));
            v19 = u(f(s28) * f(v16) + f(v19));
            v15 = u(f(v18) * f(v15));
            v16 = u(f(v18) * f(v14));
            v17 = u(f(v18) * f(v17));
            v18 = u(1.0 / -f(v19));
            v19 = u(1.0 / f(s28));
            v14 = v4;
        }
        bool again_2 = false;
        do {
            again_2 = false;
            scc = s33 < s32 ? 1u : 0u;
            if (!(scc == 0u)) {
                vcc_lo = s33 * 0x10u;
                {
                    uint r_out = vcc_lo + 0x1d0u;
                    scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x1d0u) ^ int(r_out))) < 0 ? 1u : 0u;
                    s19 = r_out;
                }
                s24 = PfxWord(pixel_constants, uint((s19 >> 2) + 0u));
                s25 = PfxWord(pixel_constants, uint((s19 >> 2) + 1u));
                s26 = PfxWord(pixel_constants, uint((s19 >> 2) + 2u));
                s27 = PfxWord(pixel_constants, uint((s19 >> 2) + 3u));
                if (exec_lo != 0u) {
                    v20 = u(f(s24) - f(v12));
                    v20 = u(f(v20) * f(v20));
                    v22 = u(f(s25) - f(v27));
                    v20 = u(f(v22) * f(v22) + f(v20));
                    v22 = u(f(s26) - f(v13));
                    v20 = u(f(v22) * f(v22) + f(v20));
                    v20 = u(sqrt(f(v20)));
                }
                {
                    uint c_out = exec_lo != 0u && (f(s27) > f(v20)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                {
                    uint s_in = (vcc_lo & 1u);
                    uint s_old = exec_lo;
                    exec_lo = (s_in & exec_lo);
                    scc = exec_lo != 0u ? 1u : 0u;
                    s30 = s_old;
                    s31 = 0u;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v24 = u(f(v12) - f(s24));
                        v20 = u(f(v24) * f(v15));
                        v23 = u(f(v27) - f(s25));
                        v22 = u(f(v13) - f(s26));
                        v20 = u(f(v16) * f(v23) + f(v20));
                        v20 = u(f(v17) * f(v22) + f(v20));
                        v24 = u(f(v20) * -f(v15) + f(v24));
                        v24 = u(f(v24) * f(v24));
                        v23 = u(f(v20) * -f(v16) + f(v23));
                        v24 = u(f(v23) * f(v23) + f(v24));
                        v22 = u(f(v20) * -f(v17) + f(v22));
                        v24 = u(f(v22) * f(v22) + f(v24));
                        v22 = u(sqrt(f(v24)));
                        v23 = u(f(s27) * f(s27));
                        v23 = u(f(v22) * -f(v22) + f(v23));
                        v22 = u(sqrt(f(v23)));
                        v20 = u(f(v22) - f(v20));
                    }
                    {
                        uint c_out = exec_lo != 0u && (f(v20) > f(v21)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    if (!(exec_lo == 0u)) {
                        if (exec_lo != 0u) {
                            v9 = u(f(v15) * f(v20) + f(v12));
                            v10 = u(f(s24) - f(v9));
                            v9 = u(f(v16) * f(v20) + f(v27));
                            v21 = u(f(v10) * f(v10));
                            v9 = u(f(s25) - f(v9));
                            v14 = u(f(v17) * f(v20) + f(v13));
                            v11 = u(f(s26) - f(v14));
                            v21 = u(f(v9) * f(v9) + f(v21));
                            v21 = u(f(v11) * f(v11) + f(v21));
                            v14 = u(1.0 / sqrt(f(v21)));
                            v11 = u(f(v14) * f(v11));
                            v21 = u(f(s20) * f(v11));
                            v9 = u(f(v14) * f(v9));
                            v24 = u(f(s16) * f(v9) + f(v21));
                            v10 = u(f(v14) * f(v10));
                            v23 = u(f(v16) * f(v20));
                            v22 = u(f(s21) * f(v11));
                        }
                        vcc_lo = 0x40a00000u;
                        if (exec_lo != 0u) {
                            v21 = u(f(vcc_lo) * abs(f(v23)));
                            v25 = u(f(s17) * f(v9) + f(v22));
                            v22 = u(f(s22) * f(v11));
                            v24 = u(f(s12) * f(v10) + f(v24));
                            v14 = u(f(v24) - f(v6));
                            v11 = u(min(1.0, f(v21)));
                            v25 = u(f(s13) * f(v10) + f(v25));
                            v22 = u(f(s18) * f(v9) + f(v22));
                            v9 = u(f(v11) * f(v14) + f(v6));
                            v21 = u(f(v25) - f(v7));
                            v22 = u(f(s14) * f(v10) + f(v22));
                            v14 = u(f(v9) * f(v9));
                            v10 = u(f(v11) * f(v21) + f(v7));
                            v22 = u(f(v22) - f(v8));
                            v21 = u(f(v18) - f(v20));
                            v11 = u(f(v11) * f(v22) + f(v8));
                            v21 = u(1.0 / -f(v21));
                            v14 = u(f(v10) * f(v10) + f(v14));
                            v21 = u(f(v21) * f(v19));
                            v14 = u(f(v11) * f(v11) + f(v14));
                            v14 = u(1.0 / sqrt(f(v14)));
                            v21 = u(-f(s29) * f(v19) + f(v21));
                            v9 = u(f(v14) * f(v9));
                            v10 = u(f(v14) * f(v10));
                            v11 = u(f(v14) * f(v11));
                            v14 = u(0.5 * f(v21) + 0.5);
                            v21 = v20;
                        }
                    }
                }
                exec_lo = s30;
                {
                    uint r_out = s33 + 0x1u;
                    scc = ((int(s33) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0 ? 1u : 0u;
                    s33 = r_out;
                }
                if (true) { pc = 2; again_2 = true; }
            }
        } while (again_2);
    }
    s12 = PfxWord(pixel_constants, uint(36));
    s13 = PfxWord(pixel_constants, uint(37));
    s14 = PfxWord(pixel_constants, uint(38));
    s15 = PfxWord(pixel_constants, uint(39));
    s16 = PfxWord(pixel_constants, uint(40));
    s17 = PfxWord(pixel_constants, uint(41));
    s18 = PfxWord(pixel_constants, uint(42));
    s19 = PfxWord(pixel_constants, uint(43));
    if (exec_lo != 0u) {
        v29 = u(attr7.y);
        v28 = u(attr7.z);
        v6 = s12;
        v7 = s13;
        v6 = u(f(s14) * f(v29) + f(v6));
        v7 = u(f(s15) * f(v28) + f(v7));
        {
            float4 t_out = PfxSampleLod(color_map3, SMP_LINEAR_REPEAT, float2(f(v6), f(v7)), 0.0);
            v12 = u(t_out.x);
            v13 = u(t_out.y);
        }
        v8 = u(attr1.z);
    }
    s50 = PfxWord(pixel_constants, uint(50));
    s51 = PfxWord(pixel_constants, uint(51));
    if (exec_lo != 0u) {
        v6 = s16;
        v7 = s17;
        v15 = u(attr1.x);
        v17 = u(f(v15) * f(v15));
        v16 = u(attr1.y);
        v17 = u(f(v16) * f(v16) + f(v17));
        v17 = u(f(v8) * f(v8) + f(v17));
        v17 = u(1.0 / sqrt(f(v17)));
        v15 = u(f(v15) * f(v17));
        v18 = u(f(v9) * f(v15));
        v16 = u(f(v16) * f(v17));
        v17 = u(f(v8) * f(v17));
        v8 = u(attr1.w);
        v18 = u(f(v16) * f(v10) + f(v18));
        v18 = u(f(v17) * f(v11) + f(v18));
        v15 = u(f(v18) * -f(v15) + f(v15));
        v19 = u(f(v15) * f(v15));
        v16 = u(f(v18) * -f(v16) + f(v16));
        v19 = u(f(v16) * f(v16) + f(v19));
        v17 = u(f(v18) * -f(v17) + f(v17));
        v19 = u(f(v17) * f(v17) + f(v19));
        v18 = u(1.0 / sqrt(f(v19)));
        v24 = u(f(v18) * f(v17));
        v25 = u(f(v18) * f(v16));
        v30 = u(f(v18) * f(v15));
        v16 = u(f(v10) * f(v24));
        v17 = u(f(v11) * f(v30));
        v15 = u(f(v9) * f(v25));
        v16 = u(f(v25) * -f(v11) + f(v16));
        v17 = u(f(v24) * -f(v9) + f(v17));
        v15 = u(f(v30) * -f(v10) + f(v15));
        v31 = u(f(v8) * f(v16));
        v26 = u(f(v8) * f(v17));
        v32 = u(f(v8) * f(v15));
    }
    {
        uint r_out = s51 & 0x8u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v15 = u(attr7.x);
        v16 = u(attr6.w);
        v17 = u(attr6.z);
        v19 = 0x0u;
        v20 = 0x0u;
        v18 = 0x0u;
        v21 = 0x0u;
        v22 = 0x0u;
        v23 = 0x0u;
        v33 = u(2.0 * f(v12) + -1.0);
        v8 = u(2.0 * f(v13) + -1.0);
        v33 = u(f(s50) * f(v33) + f(v29));
        v8 = u(f(s50) * f(v8) + f(v28));
        v6 = u(f(s18) * f(v33) + f(v6));
        v7 = u(f(s19) * f(v8) + f(v7));
        {
            float4 t_out = PfxSampleLod(color_map4, SMP_LINEAR_REPEAT, float2(f(v6), f(v7)), 0.0);
            v6 = u(t_out.x);
            v7 = u(t_out.y);
            v8 = u(t_out.z);
        }
        v33 = u(2.0 * f(v6) + -1.0);
        v34 = u(f(v33) * f(v33));
        v7 = u(2.0 * f(v7) + -1.0);
        v6 = u(2.0 * f(v8) + -1.0);
        v34 = u(f(v7) * f(v7) + f(v34));
        v34 = u(f(v6) * f(v6) + f(v34));
        v8 = u(1.0 / sqrt(f(v34)));
        v33 = u(f(v8) * f(v33));
        v30 = u(f(v33) * f(v30));
        v7 = u(f(v8) * f(v7));
        v25 = u(f(v33) * f(v25));
        v33 = u(f(v33) * f(v24));
        v24 = u(f(v31) * f(v7) + f(v30));
        v6 = u(f(v8) * f(v6));
        v25 = u(f(v7) * f(v26) + f(v25));
        v33 = u(f(v7) * f(v32) + f(v33));
        v26 = u(f(v11) * f(v6) + f(v33));
        v24 = u(f(v6) * f(v9) + f(v24));
        v25 = u(f(v6) * f(v10) + f(v25));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v9 = 0x40c00000u;
        }
        s28 = PfxWord(pixel_constants, uint(72));
        s29 = PfxWord(pixel_constants, uint(73));
        s30 = PfxWord(pixel_constants, uint(74));
        s31 = PfxWord(pixel_constants, uint(75));
        s12 = PfxWord(pixel_constants, uint(64));
        s13 = PfxWord(pixel_constants, uint(65));
        s14 = PfxWord(pixel_constants, uint(66));
        s15 = PfxWord(pixel_constants, uint(67));
        s16 = PfxWord(pixel_constants, uint(68));
        s17 = PfxWord(pixel_constants, uint(69));
        s18 = PfxWord(pixel_constants, uint(70));
        s19 = PfxWord(pixel_constants, uint(71));
        if (exec_lo != 0u) {
            v10 = u(f(v17) * f(v24));
            v10 = u(f(v25) * f(v16) + f(v10));
        }
        s36 = PfxWord(pixel_constants, uint(46));
        if (exec_lo != 0u) {
            v10 = u(f(v26) * f(v15) + f(v10));
            v6 = u(f(s28) * f(v26));
            v8 = u(f(s28) * f(v15));
            v7 = u(f(s29) * f(v26));
            v22 = u(f(s29) * f(v15));
            v6 = u(f(s16) * f(v25) + f(v6));
            v8 = u(f(s16) * f(v16) + f(v8));
            v21 = u(f(s30) * f(v26));
            v20 = u(f(s30) * f(v15));
            v6 = u(f(s12) * f(v24) + f(v6));
            v7 = u(f(s17) * f(v25) + f(v7));
            v8 = u(f(s12) * f(v17) + f(v8));
            v22 = u(f(s17) * f(v16) + f(v22));
            v23 = u(f(v6) * f(v6));
            v30 = u(f(v8) * f(v8));
            v18 = u(f(v17) * f(s13) + f(v22));
            v19 = u(f(v16) * f(s18) + f(v20));
            v7 = u(f(s13) * f(v24) + f(v7));
            v21 = u(f(s18) * f(v25) + f(v21));
            v11 = u(f(s14) * f(v24) + f(v21));
            v23 = u(f(v7) * f(v7) + f(v23));
            v30 = u(f(v18) * f(v18) + f(v30));
            v19 = u(f(s14) * f(v17) + f(v19));
            v23 = u(f(v11) * f(v11) + f(v23));
            v30 = u(f(v19) * f(v19) + f(v30));
            v20 = u(1.0 / sqrt(f(v23)));
            v21 = u(1.0 / sqrt(f(v30)));
            v6 = u(f(v20) * f(v6));
            v8 = u(f(v21) * f(v8));
            v22 = u(f(v8) * f(v6));
            v23 = u(f(v21) * f(v18));
            v7 = u(f(v20) * f(v7));
            v18 = u(f(v21) * f(v19));
            v20 = u(f(v20) * f(v11));
            v22 = u(f(v7) * f(v23) + f(v22));
            v22 = u((f(v20) * f(v18) + f(v22)) * 2.0);
            v8 = u(f(v22) * -f(v6) + f(v8));
            v23 = u(f(v22) * -f(v7) + f(v23));
            v18 = u(f(v22) * -f(v20) + f(v18));
            v6 = u(cube_ma(f(v8), f(v23), f(v18)));
            v7 = u(1.0 / abs(f(v6)));
            v6 = u(cube_sc(f(v8), f(v23), f(v18)));
            v19 = u(cube_tc(f(v8), f(v23), f(v18)));
            v6 = u(f(v6) * f(v7) + f(0x3fc00000u));
            v7 = u(f(v19) * f(v7) + f(0x3fc00000u));
            v8 = u(cube_id(f(v8), f(v23), f(v18)));
            {
                float4 t_out = reflection == 0u ? float4(0.0, 0.0, 0.0, 0.0) :
                    PfxSampleCubeLod(reflection, SMP_LINEAR_CLAMP, cube_dir(f(v6), f(v7), f(v8)), f(v9));
                v6 = u(t_out.x);
                v7 = u(t_out.y);
                v8 = u(t_out.z);
            }
            v9 = u(1.0 + f(v10));
            v9 = u(clamp(max(0.0, f(v9)), 0.0, 1.0));
            v9 = u(log2(f(v9)));
            v10 = 0x42480000u;
            v10 = u(clamp(f(s36) * f(v10), 0.0, 1.0));
            v11 = u(f(0x40a00000u) * f(v9));
            v9 = u(f(0xbb1d494cu) * f(v10));
            v10 = u(exp2(f(v11)));
            v11 = u(1.0 - f(s36));
            v18 = s36;
            v9 = u(f(v18) * f(0x3ee7a0f7u) + f(v9));
            v19 = u(f(v10) * f(v11) + f(s36));
            v20 = v19;
            v18 = v19;
            v21 = u(f(v6) * f(v9));
            v22 = u(f(v7) * f(v9));
            v23 = u(f(v8) * f(v9));
        }
    }
    if (exec_lo != 0u) {
        v6 = cvt_u32(f(v2));
        v7 = cvt_u32(f(v3));
        v8 = 0x0u;
    }
    s52 = PfxWord(pixel_constants, uint(48));
    s53 = PfxWord(pixel_constants, uint(49));
    s44 = PfxWord(pixel_constants, uint(4));
    s45 = PfxWord(pixel_constants, uint(5));
    s46 = PfxWord(pixel_constants, uint(6));
    s47 = PfxWord(pixel_constants, uint(7));
    {
        uint r_out = s51 & 0x10u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        {
            float4 t_out = float4(1.0, 1.0, 1.0, 1.0) - PfxFetch(depth_texture, int2((float2(int2(int(v6), int(v7))) + 0.5) * fetch_scale), int(v8));
            v7 = u(t_out.x);
        }
        v6 = s53;
        v31 = u(f(s46) * f(v2));
        v32 = u(f(s47) * f(v3));
        v10 = v31;
        v11 = v32;
        v2 = u(2.0 * f(v7) + -1.0);
        v6 = u(f(s52) * f(v2) + f(v6));
        v30 = u(1.0 / -f(v6));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v2 = u(f(v17) * f(v17));
            v2 = u(f(v16) * f(v16) + f(v2));
            v2 = u(f(v15) * f(v15) + f(v2));
            v6 = u(1.0 / sqrt(f(v2)));
            v3 = u(f(v17) * f(v6));
            v8 = u(f(v24) * f(v3));
            v2 = u(f(v16) * f(v6));
            v7 = u(f(v15) * f(v6));
            v8 = u(f(v2) * f(v25) + f(v8));
            v6 = u(f(v26) * f(v7) + f(v8));
            v8 = u(f(v6) * f(v6));
        }
        vcc_lo = 0x3f101271u;
        if (exec_lo != 0u) {
            v8 = u(f(vcc_lo) * -f(v8) + f(vcc_lo));
        }
        s12 = PfxWord(pixel_constants, uint(64));
        s13 = PfxWord(pixel_constants, uint(65));
        s14 = PfxWord(pixel_constants, uint(66));
        s15 = PfxWord(pixel_constants, uint(67));
        s16 = PfxWord(pixel_constants, uint(68));
        s17 = PfxWord(pixel_constants, uint(69));
        s18 = PfxWord(pixel_constants, uint(70));
        s19 = PfxWord(pixel_constants, uint(71));
        s20 = PfxWord(pixel_constants, uint(72));
        s21 = PfxWord(pixel_constants, uint(73));
        s22 = PfxWord(pixel_constants, uint(74));
        s23 = PfxWord(pixel_constants, uint(75));
        s24 = PfxWord(pixel_constants, uint(76));
        s25 = PfxWord(pixel_constants, uint(77));
        s26 = PfxWord(pixel_constants, uint(78));
        s27 = PfxWord(pixel_constants, uint(79));
        if (exec_lo != 0u) {
            v9 = u(1.0 - f(v8));
            v37 = u(sqrt(abs(f(v9))));
        }
        vcc_lo = 0x3f400c4bu;
        if (exec_lo != 0u) {
            v37 = u(f(vcc_lo) * -f(v6) + -f(v37));
            v6 = u(f(0x3f400c4bu) * f(v7));
        }
        {
            uint c_out = exec_lo != 0u && (1.0 > f(v8)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v7 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
            v9 = u(f(0x3f400c4bu) * f(v2));
            v34 = u(f(s17) * f(v16));
            v35 = u(1.0 / f(v15));
        }
        s46 = PfxWord(pixel_constants, uint(55));
        if (exec_lo != 0u) {
            v36 = s25;
            v6 = u(f(v26) * f(v37) + f(v6));
            v2 = u(f(v7) * f(v6));
            v6 = u(f(0x3f400c4bu) * f(v3));
            v35 = u(f(v35) * f(v30));
            v9 = u(f(v25) * f(v37) + f(v9));
            v34 = u(f(s13) * f(v17) + f(v34));
            v36 = u(f(s21) * f(v30) + f(v36));
            v8 = u(f(s21) * f(v2));
            v3 = u(f(v7) * f(v9));
            v6 = u(f(v24) * f(v37) + f(v6));
            v36 = u(f(v34) * f(v35) + f(v36));
            v6 = u(f(v7) * f(v6));
            v7 = u(f(v27) - f(v36));
        }
        s28 = PfxWord(pixel_constants, uint(80));
        s29 = PfxWord(pixel_constants, uint(81));
        s30 = PfxWord(pixel_constants, uint(82));
        s31 = PfxWord(pixel_constants, uint(83));
        s32 = PfxWord(pixel_constants, uint(84));
        s33 = PfxWord(pixel_constants, uint(85));
        s34 = PfxWord(pixel_constants, uint(86));
        s35 = PfxWord(pixel_constants, uint(87));
        s36 = PfxWord(pixel_constants, uint(88));
        s37 = PfxWord(pixel_constants, uint(89));
        s38 = PfxWord(pixel_constants, uint(90));
        s39 = PfxWord(pixel_constants, uint(91));
        s40 = PfxWord(pixel_constants, uint(92));
        s41 = PfxWord(pixel_constants, uint(93));
        s42 = PfxWord(pixel_constants, uint(94));
        s43 = PfxWord(pixel_constants, uint(95));
        if (exec_lo != 0u) {
            v8 = u(f(s17) * f(v3) + f(v8));
            v7 = u(f(s46) * f(v7));
            v8 = u(f(s13) * f(v6) + f(v8));
            v8 = u(1.0 / -f(v8));
            v7 = u(min(f(0x40a00000u), f(v7)));
            v7 = u(f(v8) * f(v7));
            v2 = u(f(v2) * f(v7) + f(v15));
            v9 = s43;
            v3 = u(f(v3) * f(v7) + f(v16));
            v34 = s40;
            v35 = s42;
            v9 = u(f(s39) * f(v2) + f(v9));
            v8 = u(f(s35) * f(v3) + f(v9));
            v9 = u(f(v6) * f(v7) + f(v17));
            v34 = u(f(s36) * f(v2) + f(v34));
            v35 = u(f(s38) * f(v2) + f(v35));
            v8 = u(f(s31) * f(v9) + f(v8));
            v34 = u(f(s32) * f(v3) + f(v34));
            v35 = u(f(s34) * f(v3) + f(v35));
            v6 = u(1.0 / f(v8));
            v34 = u(f(s28) * f(v9) + f(v34));
            v35 = u(f(s30) * f(v9) + f(v35));
            v7 = u(f(v6) * f(v34));
            v8 = u(-2.0 * f(v32) + 1.0);
            v6 = u(f(v6) * f(v35));
            v6 = u(max(max(abs(f(v7)), abs(f(v8))), abs(f(v6))));
        }
        {
            uint c_out = exec_lo != 0u && (1.0 >= f(v6)) ? 1u : 0u;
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
                v11 = u(-0.5 * f(v8) + 0.5);
                v10 = u(0.5 * f(v7) + 0.5);
                v7 = u(f(s45) * f(v11));
                v6 = u(f(s44) * f(v10));
                v7 = cvt_u32(f(v7));
                v6 = cvt_u32(f(v6));
                v8 = 0x0u;
                {
                    float4 t_out = float4(1.0, 1.0, 1.0, 1.0) - PfxFetch(depth_texture, int2((float2(int2(int(v6), int(v7))) + 0.5) *
                        fetch_scale), int(v8));
                    v8 = u(t_out.x);
                }
                v6 = s53;
                v2 = u(1.0 / f(v2));
                v7 = u(f(s17) * f(v3));
                v3 = s25;
                v7 = u(f(s13) * f(v9) + f(v7));
                v8 = u(2.0 * f(v8) + -1.0);
                v6 = u(f(s52) * f(v8) + f(v6));
                v6 = u(1.0 / -f(v6));
                v2 = u(f(v2) * f(v6));
                v3 = u(f(s21) * f(v6) + f(v3));
                v3 = u(f(v7) * f(v2) + f(v3));
            }
            {
                uint c_out = exec_lo != 0u && (!(f(v3) < f(v27))) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
                exec_lo = c_out;
            }
            if (exec_lo != 0u) {
                v10 = v31;
                v11 = v32;
            }
        }
        exec_lo = s14;
    }
    if (exec_lo != 0u) {
        v39 = 0x3f800000u;
    }
    s12 = PfxWord(pixel_constants, uint(8));
    s13 = PfxWord(pixel_constants, uint(9));
    s14 = PfxWord(pixel_constants, uint(10));
    s15 = PfxWord(pixel_constants, uint(11));
    s16 = PfxWord(pixel_constants, uint(12));
    s17 = PfxWord(pixel_constants, uint(13));
    s18 = PfxWord(pixel_constants, uint(14));
    s19 = PfxWord(pixel_constants, uint(15));
    s20 = PfxWord(pixel_constants, uint(16));
    s21 = PfxWord(pixel_constants, uint(17));
    s22 = PfxWord(pixel_constants, uint(18));
    s23 = PfxWord(pixel_constants, uint(19));
    s24 = PfxWord(pixel_constants, uint(20));
    s25 = PfxWord(pixel_constants, uint(21));
    s26 = PfxWord(pixel_constants, uint(22));
    s27 = PfxWord(pixel_constants, uint(23));
    if (exec_lo != 0u) {
        v35 = 0x3f800000u;
        v37 = 0x3f800000u;
        v38 = 0x3f800000u;
    }
    scc = int(s12) > int(0x0u) ? 1u : 0u;
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v2 = u(f(s24) * f(v12) + f(v29));
        }
        s36 = PfxWord(pixel_constants, uint(24));
        s37 = PfxWord(pixel_constants, uint(25));
        s38 = PfxWord(pixel_constants, uint(26));
        s39 = PfxWord(pixel_constants, uint(27));
        if (exec_lo != 0u) {
            v3 = u(f(s24) * f(v13) + f(v28));
        }
        scc = int(s12) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v7 = s36;
            v6 = s37;
            v2 = u(f(s38) * f(v2) + f(v7));
            v3 = u(f(s39) * f(v3) + f(v6));
            {
                float4 t_out = PfxSampleLod(color_map0, SMP_LINEAR_REPEAT, float2(f(v2), f(v3)), 0.0);
                v6 = u(t_out.x);
                v7 = u(t_out.y);
                v8 = u(t_out.z);
                v9 = u(t_out.w);
            }
            v2 = u(f(s16) * f(v6));
            v3 = u(f(s16) * f(v7));
            v6 = u(f(s16) * f(v8));
            v7 = u(f(s20) * f(v9));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(1.0 + f(v2));
                v9 = u(1.0 + f(v3));
                v27 = u(1.0 + f(v6));
            }
            scc = int(s12) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v39 = u(1.0 + f(v7));
                v35 = v27;
                v37 = v9;
                v38 = v8;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v39 = v7;
                }
                scc = int(s12) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v35 = v6;
                    v37 = v3;
                    v38 = v2;
                }
                if (!(scc == 0u)) {
                    scc = int(s12) != int(0x4u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s12) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v39 = 0x3f800000u;
                            }
                            scc = int(s12) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v35 = v27;
                                v37 = v9;
                                v38 = v8;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v35 = v6;
                                }
                                scc = int(s12) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v37 = v3;
                                    v38 = v2;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v35 = 0x3f800000u;
                                        v37 = 0x3f800000u;
                                        v38 = 0x3f800000u;
                                    }
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v38 = u(1.0 - f(v7));
                                v35 = u(f(v6) * f(v7) + f(v38));
                                v37 = u(f(v3) * f(v7) + f(v38));
                                v39 = 0x3f800000u;
                                v38 = u(f(v7) * f(v2) + f(v38));
                            }
                        }
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v39 = u(1.0 - f(v7));
                v35 = u(f(v6) * f(v7) + f(v39));
                v37 = u(f(v3) * f(v7) + f(v39));
                v38 = u(f(v2) * f(v7) + f(v39));
                v39 = u(f(v7) * f(v7) + f(v39));
            }
        }
    }
    if (exec_lo != 0u) {
        v34 = v39;
    }
    scc = int(s13) > int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v27 = v35;
        v33 = v37;
        v36 = v38;
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v2 = u(f(s25) * f(v12) + f(v29));
        }
        s36 = PfxWord(pixel_constants, uint(28));
        s37 = PfxWord(pixel_constants, uint(29));
        s38 = PfxWord(pixel_constants, uint(30));
        s39 = PfxWord(pixel_constants, uint(31));
        if (exec_lo != 0u) {
            v3 = u(f(s25) * f(v13) + f(v28));
        }
        scc = int(s13) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v7 = s36;
            v6 = s37;
            v2 = u(f(s38) * f(v2) + f(v7));
            v3 = u(f(s39) * f(v3) + f(v6));
            {
                float4 t_out = PfxSampleLod(color_map1, SMP_LINEAR_REPEAT, float2(f(v2), f(v3)), 0.0);
                v6 = u(t_out.x);
                v7 = u(t_out.y);
                v8 = u(t_out.z);
                v9 = u(t_out.w);
            }
            v2 = u(f(s17) * f(v6));
            v3 = u(f(s17) * f(v7));
            v7 = u(f(s17) * f(v8));
            v6 = u(f(s21) * f(v9));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v38) + f(v2));
                v9 = u(f(v37) + f(v3));
                v40 = u(f(v35) + f(v7));
            }
            scc = int(s13) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v34 = u(f(v39) + f(v6));
                v27 = v40;
                v33 = v9;
                v36 = v8;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v41 = u(f(v38) * f(v2));
                    v42 = u(f(v37) * f(v3));
                    v43 = u(f(v35) * f(v7));
                }
                scc = int(s13) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v34 = u(f(v39) * f(v6));
                    v27 = v43;
                    v33 = v42;
                    v36 = v41;
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v34 = v6;
                    }
                    scc = int(s13) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v27 = v7;
                        v33 = v3;
                        v36 = v2;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s13) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v34 = v39;
                            }
                            scc = int(s13) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v27 = v40;
                                v33 = v9;
                                v36 = v8;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v34 = 0x3f800000u;
                                }
                                scc = int(s13) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v27 = 0x3f800000u;
                                    v33 = 0x3f800000u;
                                    v36 = 0x3f800000u;
                                }
                                if (!(scc != 0u)) {
                                    if (exec_lo != 0u) {
                                        v34 = v39;
                                        v27 = v43;
                                        v33 = v42;
                                        v36 = v41;
                                    }
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v8 = u(1.0 - f(v6));
                                v27 = u(f(v7) * f(v6));
                                v33 = u(f(v3) * f(v6));
                                v36 = u(f(v2) * f(v6));
                                v34 = v39;
                                v27 = u(f(v35) * f(v8) + f(v27));
                                v33 = u(f(v37) * f(v8) + f(v33));
                                v36 = u(f(v38) * f(v8) + f(v36));
                            }
                        }
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v8 = u(1.0 - f(v6));
                v34 = u(f(v6) * f(v6));
                v27 = u(f(v7) * f(v6));
                v33 = u(f(v3) * f(v6));
                v36 = u(f(v2) * f(v6));
                v34 = u(f(v39) * f(v8) + f(v34));
                v27 = u(f(v35) * f(v8) + f(v27));
                v33 = u(f(v37) * f(v8) + f(v33));
                v36 = u(f(v38) * f(v8) + f(v36));
            }
        }
    }
    if (exec_lo != 0u) {
        v37 = v34;
    }
    scc = int(s14) > int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v38 = v27;
        v39 = v33;
        v35 = v36;
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v29 = u(f(s26) * f(v12) + f(v29));
        }
        s36 = PfxWord(pixel_constants, uint(32));
        s37 = PfxWord(pixel_constants, uint(33));
        s38 = PfxWord(pixel_constants, uint(34));
        s39 = PfxWord(pixel_constants, uint(35));
        if (exec_lo != 0u) {
            v28 = u(f(s26) * f(v13) + f(v28));
        }
        scc = int(s14) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v2 = s36;
            v3 = s37;
            v2 = u(f(s38) * f(v29) + f(v2));
            v3 = u(f(s39) * f(v28) + f(v3));
            {
                float4 t_out = PfxSampleLod(color_map2, SMP_LINEAR_REPEAT, float2(f(v2), f(v3)), 0.0);
                v6 = u(t_out.x);
                v7 = u(t_out.y);
                v8 = u(t_out.z);
                v9 = u(t_out.w);
            }
            v2 = u(f(s18) * f(v6));
            v3 = u(f(s18) * f(v7));
            v7 = u(f(s18) * f(v8));
            v6 = u(f(s22) * f(v9));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v36) + f(v2));
                v9 = u(f(v39) + f(v3));
                v12 = u(f(v38) + f(v7));
            }
            scc = int(s14) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v34 = u(f(v37) + f(v6));
                v27 = v12;
                v33 = v9;
                v35 = v8;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v13 = u(f(v36) * f(v2));
                    v28 = u(f(v39) * f(v3));
                    v29 = u(f(v38) * f(v7));
                }
                scc = int(s14) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v34 = u(f(v37) * f(v6));
                    v27 = v29;
                    v33 = v28;
                    v35 = v13;
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v34 = v6;
                    }
                    scc = int(s14) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v27 = v7;
                        v33 = v3;
                        v35 = v2;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s14) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v34 = v37;
                            }
                            scc = int(s14) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v27 = v12;
                                v33 = v9;
                                v35 = v8;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v34 = 0x3f800000u;
                                }
                                scc = int(s14) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v27 = 0x3f800000u;
                                    v33 = 0x3f800000u;
                                    v35 = 0x3f800000u;
                                }
                                if (!(scc != 0u)) {
                                    if (exec_lo != 0u) {
                                        v34 = v37;
                                        v27 = v29;
                                        v33 = v28;
                                        v35 = v13;
                                    }
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v8 = u(1.0 - f(v6));
                                v27 = u(f(v7) * f(v6));
                                v33 = u(f(v3) * f(v6));
                                v35 = u(f(v2) * f(v6));
                                v34 = v37;
                                v27 = u(f(v38) * f(v8) + f(v27));
                                v33 = u(f(v39) * f(v8) + f(v33));
                                v35 = u(f(v36) * f(v8) + f(v35));
                            }
                        }
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v8 = u(1.0 - f(v6));
                v34 = u(f(v6) * f(v6));
                v27 = u(f(v7) * f(v6));
                v33 = u(f(v3) * f(v6));
                v35 = u(f(v2) * f(v6));
                v34 = u(f(v37) * f(v8) + f(v34));
                v27 = u(f(v38) * f(v8) + f(v27));
                v33 = u(f(v39) * f(v8) + f(v33));
                v35 = u(f(v36) * f(v8) + f(v35));
            }
        }
    }
    s20 = PfxWord(pixel_constants, uint(0));
    s21 = PfxWord(pixel_constants, uint(1));
    s22 = PfxWord(pixel_constants, uint(2));
    s23 = PfxWord(pixel_constants, uint(3));
    {
        uint c_out = exec_lo != 0u && (f(s21) > f(v5)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint s_in = (vcc_lo & 1u);
        uint s_old = exec_lo;
        exec_lo = (s_in & exec_lo);
        scc = exec_lo != 0u ? 1u : 0u;
        s28 = s_old;
        s29 = 0u;
    }
    if (!(exec_lo == 0u)) {
        if (exec_lo != 0u) {
            v6 = u(attr2.w);
            v7 = u(1.0 / f(v6));
            v5 = u(attr2.z);
            v3 = u(attr2.x);
            v2 = u(attr2.y);
            v5 = u(f(v5) * f(v7));
            v6 = u(f(v3) * f(v7));
            v7 = u(f(v2) * f(v7));
            v2 = u(PfxShadowArray(shadow_map, float4(f(v6), f(v7), 0.0, f(v5))));
        }
    }
    {
        uint m_out = ((s28 & 1u) & (~(exec_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        exec_lo = m_out;
    }
    if (!(exec_lo == 0u)) {
        {
            uint c_out = exec_lo != 0u && (f(s22) > f(v5)) ? 1u : 0u;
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
                v6 = u(attr3.w);
                v7 = u(1.0 / f(v6));
                v5 = u(attr3.z);
                v3 = u(attr3.x);
                v2 = u(attr3.y);
                v5 = u(f(v5) * f(v7));
                v6 = u(f(v3) * f(v7));
                v7 = u(f(v2) * f(v7));
                v2 = u(PfxShadowArray(shadow_map, float4(f(v6), f(v7), 1.0, f(v5))));
            }
        }
        {
            uint m_out = ((vcc_lo & 1u) & (~(exec_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            exec_lo = m_out;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v6 = u(attr4.w);
                v7 = u(1.0 / f(v6));
                v5 = u(attr4.z);
                v3 = u(attr4.x);
                v2 = u(attr4.y);
                v5 = u(f(v5) * f(v7));
                v6 = u(f(v3) * f(v7));
                v7 = u(f(v2) * f(v7));
                v2 = u(PfxShadow2D(last_shadow_map, float3(f(v6), f(v7), f(v5))));
            }
        }
    }
    exec_lo = s28;
    if (exec_lo != 0u) {
        v4 = u(2.0 * f(v4) + -1.0);
    }
    s12 = PfxWord(pixel_constants, uint(52));
    s13 = PfxWord(pixel_constants, uint(53));
    s14 = PfxWord(pixel_constants, uint(54));
    s15 = PfxWord(pixel_constants, uint(55));
    s16 = PfxWord(pixel_constants, uint(56));
    s17 = PfxWord(pixel_constants, uint(57));
    s18 = PfxWord(pixel_constants, uint(58));
    s19 = PfxWord(pixel_constants, uint(59));
    if (exec_lo != 0u) {
        v5 = s53;
        v3 = s52;
        v3 = u(f(s53) - f(v3));
        v5 = u(f(s52) * f(v4) + f(v5));
        v4 = u(1.0 / f(v5));
        v3 = u(1.0 / f(v3));
        v3 = u(f(v4) - f(v3));
        v3 = u(log2(f(v3)));
        v4 = u(f(s16) * f(s16));
        v5 = u(floor(f(v3)));
        v6 = u(f(0x42100000u) * f(v32));
        v3 = u(f(s16) * f(v24));
        v4 = u(f(s17) * f(s17) + f(v4));
        v5 = cvt_u32(f(v5));
        v6 = cvt_u32(f(v6));
        v7 = u(f(0x42700000u) * f(v31));
        v4 = u(f(s18) * f(s18) + f(v4));
        v3 = u(f(s17) * f(v25) + f(v3));
        v5 = uint(max(min(int(0x0u), int(v5)), min(max(int(0x0u), int(v5)), int(0x7u))));
        v6 = 0x3cu * v6;
        v7 = cvt_u32(f(v7));
        v4 = u(1.0 / sqrt(f(v4)));
    }
    s20 = PfxWord(pixel_constants, uint(63));
    vcc_lo = 0x870u;
    if (exec_lo != 0u) {
        v3 = u(f(s18) * f(v26) + f(v3));
        v5 = vcc_lo * v5;
    }
    {
        uint c_out = exec_lo != 0u && (v7 > 0xffffffffu - v6) ? 1u : 0u;
        if (exec_lo != 0u) v6 = v7 + v6;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v3 = u(-f(v4) * f(v3));
    }
    {
        uint c_out = exec_lo != 0u && (v6 > 0xffffffffu - v5) ? 1u : 0u;
        if (exec_lo != 0u) v4 = v6 + v5;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v32 = u(max(0.0, f(v3)));
        v5 = u(f(s12) * f(v2));
        v3 = u(f(s13) * f(v2));
        v2 = u(f(s14) * f(v2));
        v36 = 0x30u * v4;
        v28 = u(f(v5) * f(v32));
        v31 = u(f(v3) * f(v32));
        v29 = u(f(v2) * f(v32));
    }
    s21 = 0x0u;
    bool again_60 = false;
    do {
        again_60 = false;
        scc = s21 < s20 ? 1u : 0u;
        vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
        vcc_hi = 0u;
        {
            uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            vcc_lo = m_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((exec_lo & 1u) & (vcc_lo & 1u));
            scc = m_out != 0u ? 1u : 0u;
            exec_lo = m_out;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v2 = abs_diff(s21, 0x0u) + v36;
                v2 = v2 << (0x2u & 31u);
                {
                    uint b_at = (v2) >> 2;
                    v2 = PfxWord(light_grid, uint(b_at + 0u));
                }
            }
            {
                uint c_out = exec_lo != 0u && (0xffffffffu != v2) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((exec_lo & 1u) & (vcc_lo & 1u));
                scc = m_out != 0u ? 1u : 0u;
                exec_lo = m_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v2 = 0x30u * v2;
                    v12 = uint(int(v2) >> (0x4u & 31u));
                    v13 = 0xfu & v2;
                    v2 = abs_diff(0x1u, 0x0u) + v12;
                    v3 = v13;
                    v8 = abs_diff(0x2u, 0x0u) + v12;
                    v9 = v13;
                    {
                        uint b_at = (v12 * 16u + v13) >> 2;
                        v5 = PfxWord(point_lights, uint(b_at + 0u));
                        v6 = PfxWord(point_lights, uint(b_at + 1u));
                        v7 = PfxWord(point_lights, uint(b_at + 2u));
                    }
                    {
                        uint b_at = (v12 * 16u + v13 + 12u) >> 2;
                        v12 = PfxWord(point_lights, uint(b_at + 0u));
                    }
                    {
                        uint b_at = (v8 * 16u + v9) >> 2;
                        v8 = PfxWord(point_lights, uint(b_at + 0u));
                    }
                    {
                        uint b_at = (v2 * 16u + v3 + 12u) >> 2;
                        v13 = PfxWord(point_lights, uint(b_at + 0u));
                    }
                    {
                        uint b_at = (v2 * 16u + v3) >> 2;
                        v2 = PfxWord(point_lights, uint(b_at + 0u));
                        v3 = PfxWord(point_lights, uint(b_at + 1u));
                        v4 = PfxWord(point_lights, uint(b_at + 2u));
                    }
                }
                {
                    uint r_out = s21 + 0x1u;
                    scc = ((int(s21) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0 ? 1u : 0u;
                    s21 = r_out;
                }
                if (exec_lo != 0u) {
                    v9 = u(f(v5) - f(v17));
                    v38 = u(f(v9) * f(v9));
                    v37 = u(f(v6) - f(v16));
                    v5 = u(f(v7) - f(v15));
                    v6 = u(f(v24) * f(v9));
                    v38 = u(f(v37) * f(v37) + f(v38));
                    v38 = u(f(v5) * f(v5) + f(v38));
                    v6 = u(f(v37) * f(v25) + f(v6));
                    v7 = u(sqrt(f(v38)));
                    v7 = u(f(v7) - f(v13));
                    v7 = u(max(0.0, f(v7)));
                    v5 = u(f(v26) * f(v5) + f(v6));
                    v6 = u(1.0 / sqrt(f(v38)));
                    v5 = u(f(v6) * f(v5));
                    v6 = u(f(v12) - f(v13));
                    v6 = u(1.0 / f(v6));
                    v6 = u(f(v6) * f(v7));
                    v6 = u(min(1.0, f(v6)));
                    v6 = u(log2(abs(f(v6))));
                    v6 = u(f(v8) * f(v6));
                    v6 = u(exp2(f(v6)));
                    v5 = u(max(0.0, f(v5)));
                    v5 = u(f(v5) * -f(v6) + f(v5));
                    v32 = u(f(v32) + f(v5));
                    v28 = u(f(v5) * f(v2) + f(v28));
                    v31 = u(f(v5) * f(v3) + f(v31));
                    v29 = u(f(v5) * f(v4) + f(v29));
                }
                if (true) { pc = 60; again_60 = true; }
            }
        }
    } while (again_60);
    exec_lo = s28;
    s4 = PfxWord(pixel_constants, uint(45));
    if (exec_lo != 0u) {
        v2 = u(attr0.w);
        v3 = u(clamp(max(0.0, f(v34)), 0.0, 1.0));
        v2 = u(f(v2) * f(v3));
    }
    {
        uint r_out = s51 & 0x4u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v5 = u(f(s4) * f(v2));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v2 = u(f(v15) - f(v30));
        }
        s4 = PfxWord(pixel_constants, uint(47));
        if (exec_lo != 0u) {
            v3 = u(1.0 / f(s4));
            v2 = u(f(v2) * f(v3));
            v2 = u(min(1.0, f(v2)));
            v5 = u(f(v5) * f(v2));
            v19 = u(f(v19) * f(v2));
            v20 = u(f(v20) * f(v2));
            v18 = u(f(v18) * f(v2));
        }
    }
    if (exec_lo != 0u) {
        v6 = u(attr0.x);
        v8 = u(clamp(max(0.0, f(v35)), 0.0, 1.0));
        {
            float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v10), f(v11)), 0.0);
            v2 = u(t_out.x);
            v3 = u(t_out.y);
            v4 = u(t_out.z);
        }
        v6 = u(f(v6) * f(v8));
        v7 = u(attr0.y);
        v10 = u(clamp(max(0.0, f(v33)), 0.0, 1.0));
        v9 = u(f(0x3e991687u) * f(v6));
        v0 = u(f(v7) * f(v10));
        v8 = u(attr0.z);
        v1 = u(clamp(max(0.0, f(v27)), 0.0, 1.0));
        v9 = u(f(v0) * f(0x3f1645a2u) + f(v9));
        v7 = u(f(v8) * f(v1));
        v1 = u(f(v7) * f(0x3de978d5u) + f(v9));
        v1 = u(f(v32) * f(v1));
        v1 = u(f(0x43800000u) * f(v1));
        v8 = u(f(0xbe2cca2eu) * f(v6));
    }
    s16 = PfxWord(pixel_constants, uint(44));
    if (exec_lo != 0u) {
        v1 = u(floor(f(v1)));
        v9 = u(f(v0) * f(0xbea99ae9u) + f(v8));
        v6 = u(0.5 * f(v6));
    }
    s0 = PfxWord(pixel_constants, uint(124));
    s1 = PfxWord(pixel_constants, uint(125));
    if (exec_lo != 0u) {
        v11 = u(f(0x3b800000u) * f(v1));
        v6 = u(f(v0) * f(0xbed65e89u) + f(v6));
    }
    vcc_lo = 0x3eb0331eu;
    if (exec_lo != 0u) {
        v9 = u(0.5 * f(v7) + f(v9));
        v0 = u(f(vcc_lo) * -f(v9) + f(v11));
        v7 = u(f(v7) * f(0xbda685dbu) + f(v6));
        v6 = u(max(0.0, f(v31)));
        v8 = u(max(0.0, f(v28)));
        v10 = u(max(0.0, f(v29)));
    }
    s2 = 0x3fe2d0e5u;
    vcc_hi = 0x3fb374bcu;
    vcc_lo = 0x3f36d1e1u;
    if (exec_lo != 0u) {
        v6 = u(f(s16) * f(v6));
        v12 = u(f(v17) * f(v17));
        v8 = u(f(s16) * f(v8));
        v13 = u(f(s16) * f(v10));
        v0 = u(clamp(f(vcc_lo) * -f(v7) + f(v0), 0.0, 1.0));
        v7 = u(clamp(f(vcc_hi) * f(v7) + f(v11), 0.0, 1.0));
        v11 = u(clamp(f(s2) * f(v9) + f(v11), 0.0, 1.0));
        v1 = s0;
        v12 = u(f(v16) * f(v16) + f(v12));
        v10 = u(f(v15) * f(v15) + f(v12));
        v12 = u(f(s1) - f(v1));
        v9 = u(f(v22) * f(v20));
        v1 = u(sqrt(f(v10)));
        v15 = u(1.0 / f(v12));
        v12 = u(f(v21) * f(v19));
        v10 = u(f(v23) * f(v18));
        v1 = u(f(v1) * f(v15));
        v1 = u(clamp(-f(s0) * f(v15) + f(v1), 0.0, 1.0));
        v0 = u(f(v6) * f(v0) + -f(v3));
        v6 = u(f(v8) * f(v7) + -f(v2));
        v7 = u(f(v13) * f(v11) + -f(v4));
        v0 = u(f(v5) * f(v0) + f(v3));
        v6 = u(f(v5) * f(v6) + f(v2));
        v5 = u(f(v5) * f(v7) + f(v4));
        v7 = u(f(v22) * f(v20) + f(v0));
        v8 = u(f(v21) * f(v19) + f(v6));
        v11 = u(f(v23) * f(v18) + f(v5));
        v7 = u(f(v9) * -f(v0) + f(v7));
        v8 = u(f(v12) * -f(v6) + f(v8));
        v11 = u(f(v10) * -f(v5) + f(v11));
        v3 = u(f(v3) - f(v7));
        v2 = u(f(v2) - f(v8));
        v4 = u(f(v4) - f(v11));
        v7 = u(f(v3) * f(v1) + f(v7));
        v8 = u(f(v2) * f(v1) + f(v8));
        v11 = u(f(v4) * f(v1) + f(v11));
        v0 = packHalf2x16(float2(f(v8), f(v7)));
        v1 = packHalf2x16(float2(f(v11), 1.0));
    }
    exec_lo = s48;
    if (exec_lo != 0u) {
        v2 = 0x0u;
    }
    if (exec_lo == 0u) discard;
    pfx_frag_depth = 1.0 - f(v14);
    if (exec_lo == 0u) discard;
    color0 = float4(unpackHalf2x16(v0), unpackHalf2x16(v1));
    return;
}

PfxPsOut main(PfxPsIn inp) {
    pfx_frag_coord = inp.position;
    pfx_frag_depth = inp.position.z;
    pfx_front_facing = true;
    draw_index = inp.draw_index;
    attr0 = inp.loc0;
    attr1 = inp.loc1;
    attr2 = inp.loc2;
    attr3 = inp.loc3;
    attr4 = inp.loc4;
    attr5 = inp.loc5;
    attr6 = inp.loc6;
    attr7 = inp.loc7;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    o.depth = pfx_frag_depth;
    return o;
}
