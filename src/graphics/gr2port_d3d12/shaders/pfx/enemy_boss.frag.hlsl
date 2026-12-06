// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/enemy_boss.frag.
#include "common/pfx_common.hlsli"
cbuffer EnemyDrawRoot : register(b1) {
    uint2 draws_words;
    uint2 point_lights_words;
    uint2 light_grid_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define draws_address ArenaMake(draws_words.x, draws_words.y)
#define point_lights_address ArenaMake(point_lights_words.x, point_lights_words.y)
#define light_grid_address ArenaMake(light_grid_words.x, light_grid_words.y)
cbuffer EnemyPassTextures : register(b2) {
    uint self_translucent_color;
    uint3 enemy_tex_pad;
};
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
static float4 attr8;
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
    float4 loc8 : TEXCOORD8;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
};
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u, v36 = 0u, v37 = 0u, v38 = 0u, v39 = 0u;
    uint v40 = 0u, v41 = 0u, v42 = 0u, v43 = 0u, v44 = 0u, v45 = 0u, v46 = 0u, v47 = 0u;
    uint s4 = 0u, s5 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u;
    uint s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u;
    uint s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u;
    uint s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u, s40 = 0u, s41 = 0u;
    uint s42 = 0u, s43 = 0u, s52 = 0u, s53 = 0u, s54 = 0u, s55 = 0u, s56 = 0u, s57 = 0u;
    uint s58 = 0u, s59 = 0u, s68 = 0u, s69 = 0u, s70 = 0u, s71 = 0u, s72 = 0u, s73 = 0u;
    uint s74 = 0u, s75 = 0u, s76 = 0u, s77 = 0u, s78 = 0u, s79 = 0u, s80 = 0u, s81 = 0u;
    uint s82 = 0u, s83 = 0u, s84 = 0u, s85 = 0u, s86 = 0u, s87 = 0u, s88 = 0u, s89 = 0u;
    uint s90 = 0u, s91 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef pixel_constants = ArenaAdd(draws_address, draw_index * 896u + 272u);
    EnemyMesh mesh = LoadEnemyMesh(ArenaAdd(draws_address, draw_index * 896u + 768u));
    ArenaRef point_lights = point_lights_address;
    ArenaRef light_grid = light_grid_address;
    uint map0 = mesh.maps[0];
    uint map1 = mesh.maps[1];
    uint map2 = mesh.maps[2];
    uint map3 = mesh.maps[3];
    uint map4 = mesh.maps[4];
    uint map5 = mesh.maps[5];
    uint map6 = mesh.maps[6];
    uint map7 = mesh.maps[7];
    v2 = u(pfx_frag_coord.x);
    v3 = u(pfx_frag_coord.y);
    v4 = u(1.0 - pfx_frag_coord.z);
    s14 = PfxWord(pixel_constants, uint(98));
    s15 = PfxWord(pixel_constants, uint(99));
    s68 = exec_lo;
    s69 = 0u;
    exec_lo = exec_lo;
    scc = 1u;
    if (exec_lo != 0u) {
        v6 = u(f(0x3d9df94au) * f(v2));
        v6 = u(f(v3) * f(0x3c118d6bu) + f(v6));
        v6 = u(f(s14) * f(v6));
        v7 = 0x43800000u;
        v6 = u(f(v7) * f(v6) + f(0x33d6bf95u));
        v7 = u(1.0 / f(v6));
        v7 = u(f(0x4ceb79a3u) * f(v7));
        v7 = u(frac(abs(f(v7))));
        v6 = u(f(v7) * abs(f(v6)));
        v6 = u(frac(f(v6)));
    }
    {
        uint c_out = exec_lo != 0u && (f(s15) < f(v6)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = ((vcc_lo & 1u) & (exec_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = ((s68 & 1u) & (~(vcc_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        s68 = m_out;
        s69 = 0u;
    }
    if (!(scc == 0u)) {
        s20 = PfxWord(pixel_constants, uint(52));
        s21 = PfxWord(pixel_constants, uint(53));
        s22 = PfxWord(pixel_constants, uint(54));
        s23 = PfxWord(pixel_constants, uint(55));
        exec_lo = s68;
        scc = 1u;
        m0 = s12;
        if (exec_lo != 0u) {
            v15 = u(attr8.x);
            v6 = s20;
            v13 = bfe_u(v5, 0x8u, 0x1u);
            v14 = u(attr8.y);
            v7 = s21;
            v6 = u(f(s22) * f(v15) + f(v6));
            v5 = (0x1u & v13) | (~0x1u & v6);
            v6 = u(f(v14) * f(s23) + f(v7));
            {
                float4 t_out = PfxSample(map1, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)));
                v5 = u(t_out.x);
                v6 = u(t_out.y);
            }
            v10 = u(attr1.x);
            v9 = u(f(v10) * f(v10));
            v8 = u(attr1.y);
        }
        s32 = PfxWord(pixel_constants, uint(0));
        s33 = PfxWord(pixel_constants, uint(1));
        s34 = PfxWord(pixel_constants, uint(2));
        s35 = PfxWord(pixel_constants, uint(3));
        if (exec_lo != 0u) {
            v7 = u(attr1.z);
            v9 = u(f(v8) * f(v8) + f(v9));
            v9 = u(f(v7) * f(v7) + f(v9));
            v9 = u(1.0 / sqrt(f(v9)));
            v30 = u(attr6.y);
            v11 = u(f(v10) * f(v9));
            v27 = u(f(v30) - f(s32));
            v31 = u(attr6.z);
            v10 = u(f(v27) * f(v11));
            v12 = u(f(v8) * f(v9));
            v25 = u(f(v31) - f(s33));
            v29 = u(attr6.w);
            v7 = u(f(v7) * f(v9));
            v26 = u(f(v29) - f(s34));
            v10 = u(f(v12) * f(v25) + f(v10));
            v28 = u(f(v26) * f(v7) + f(v10));
        }
        s52 = PfxWord(pixel_constants, uint(84));
        s53 = PfxWord(pixel_constants, uint(85));
        s54 = PfxWord(pixel_constants, uint(86));
        s55 = PfxWord(pixel_constants, uint(87));
        {
            uint c_out = exec_lo != 0u && (0.0 > f(v28)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v10 = u(attr7.x);
            v9 = u(attr7.y);
            v24 = u(attr1.w);
            v8 = 0x0u;
            v21 = 0x0u;
            v19 = 0x0u;
            v20 = 0x0u;
            v18 = 0x0u;
            v17 = u(2.0 * f(v5) + -1.0);
            v16 = u(2.0 * f(v6) + -1.0);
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
                v5 = u(f(v27) * f(v27));
                v5 = u(f(v25) * f(v25) + f(v5));
                v5 = u(f(v26) * f(v26) + f(v5));
                v5 = u(1.0 / sqrt(f(v5)));
                v21 = u(-f(v28) * f(v5));
            }
            {
                uint c_out = exec_lo != 0u && (0.0 >= f(v21)) ? 1u : 0u;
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
                    v5 = u(1.0 + f(v21));
                    v22 = u(f(v5) * f(v5));
                }
                s15 = 0xbb2ffdb3u;
                if (exec_lo != 0u) {
                    v6 = u(f(v5) * f(v22));
                    v23 = u(mad(f(v21), f(s15), f(s15)));
                }
                s15 = 0xbdf15befu;
                if (exec_lo != 0u) {
                    v23 = u(f(v6) * f(0xb9c90930u) + f(v23));
                    v21 = u(mad(f(v21), f(s15), f(s15)));
                    v32 = 0xb921c939u;
                    v23 = u(f(0xbc014caeu) + f(v23));
                    v32 = u(f(v32) * f(v22) + f(0xba8197e8u));
                    v21 = u(f(v22) * f(0xbcd93924u) + f(v21));
                    v21 = u(f(0xbfb504f3u) + f(v21));
                    v23 = u(f(v32) * f(v22) + f(v23));
                    v5 = u(sqrt(f(v5)));
                    v21 = u(f(v23) * f(v6) + f(v21));
                    v22 = u(f(v5) * f(v21) + f(0x40490fdbu));
                }
            }
            {
                uint m_out = ((vcc_lo & 1u) & (~(exec_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                exec_lo = m_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v6 = u(1.0 - f(v21));
                    v22 = u(f(v6) * f(v6));
                }
                s15 = 0xbb2ffdb3u;
                if (exec_lo != 0u) {
                    v5 = u(f(v6) * f(v22));
                    v23 = u(mad(-f(v21), f(s15), f(s15)));
                }
                s15 = 0xbdf15befu;
                if (exec_lo != 0u) {
                    v23 = u(f(v5) * f(0xb9c90930u) + f(v23));
                    v21 = u(mad(-f(v21), f(s15), f(s15)));
                    v32 = 0xb921c939u;
                    v23 = u(f(0xbc014caeu) + f(v23));
                    v32 = u(f(v32) * f(v22) + f(0xba8197e8u));
                    v21 = u(f(v22) * f(0xbcd93924u) + f(v21));
                    v21 = u(f(0xbfb504f3u) + f(v21));
                    v6 = u(1.0 / sqrt(f(v6)));
                    v23 = u(f(v32) * f(v22) + f(v23));
                    v6 = u(1.0 / -f(v6));
                    v21 = u(f(v23) * f(v5) + f(v21));
                    v22 = u(f(v6) * f(v21));
                }
            }
            s15 = PfxWord(pixel_constants, uint(93));
            exec_lo = vcc_lo;
            if (exec_lo != 0u) {
                v21 = 0x0u;
                v5 = s15;
                v23 = u(f(0x3c8efa35u) * f(v5));
            }
            {
                uint c_out = exec_lo != 0u && (f(v22) < f(v23)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
                exec_lo = c_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v6 = u(f(v30) * f(v11));
                }
                s30 = PfxWord(pixel_constants, uint(90));
                s31 = PfxWord(pixel_constants, uint(91));
                if (exec_lo != 0u) {
                    v5 = u(f(s32) * f(v11));
                    v6 = u(f(v12) * f(v31) + f(v6));
                    v18 = u(f(v29) * f(v7) + f(v6));
                    v8 = 0x42c80000u;
                    v5 = u(f(s33) * f(v12) + f(v5));
                    v18 = u(-f(s31) * f(v8) + f(v18));
                    v5 = u(f(s34) * f(v7) + f(v5));
                    v5 = u(f(v18) - f(v5));
                    v18 = u(1.0 / f(v28));
                    v6 = u(attr2.x);
                    v18 = u(f(v18) * f(v5) + -1.0);
                    v21 = u(f(v6) * f(v6));
                    v8 = u(attr2.y);
                    v5 = u(f(v27) * f(v18));
                    v28 = u(attr2.z);
                    v21 = u(f(v8) * f(v8) + f(v21));
                    v29 = u(f(v5) * f(v5));
                    v19 = u(f(v25) * f(v18));
                    v27 = u(f(v28) * f(v28) + f(v21));
                    v25 = u(f(v26) * f(v18));
                    v27 = u(1.0 / sqrt(f(v27)));
                    v29 = u(f(v19) * f(v19) + f(v29));
                    v18 = u(f(v25) * f(v25) + f(v29));
                    v8 = u(f(v8) * f(v27));
                    v20 = u(attr2.w);
                    v21 = u(1.0 / sqrt(f(v18)));
                    v6 = u(f(v6) * f(v27));
                }
                s12 = PfxWord(pixel_constants, uint(92));
                if (exec_lo != 0u) {
                    v29 = u(f(v11) * f(v8));
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 < f(v20)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v26 = u(f(v21) * f(v25));
                    v27 = u(f(v28) * f(v27));
                    v28 = u(f(v7) * f(v6));
                    v29 = u(f(v6) * -f(v12) + f(v29));
                }
                s20 = PfxWord(pixel_constants, uint(64));
                s21 = PfxWord(pixel_constants, uint(65));
                s22 = PfxWord(pixel_constants, uint(66));
                s23 = PfxWord(pixel_constants, uint(67));
                s32 = PfxWord(pixel_constants, uint(94));
                s33 = PfxWord(pixel_constants, uint(95));
                if (exec_lo != 0u) {
                    v25 = u(f(v27) * f(v26));
                    v19 = u(f(v21) * f(v19));
                    v26 = u(f(v26) * f(v29));
                    v28 = u(f(v27) * -f(v11) + f(v28));
                    v11 = u(f(v12) * f(v27));
                    v12 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v20)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v20 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
                    v5 = u(f(v21) * f(v5));
                    v18 = u(sqrt(f(v18)));
                    v25 = u(f(v19) * f(v8) + f(v25));
                    v26 = u(f(v28) * f(v19) + f(v26));
                    v11 = u(f(v8) * -f(v7) + f(v11));
                }
                {
                    uint c_out = exec_lo != 0u && (v20 > v12) ? 1u : 0u;
                    if (exec_lo != 0u) v8 = v12 - v20;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v7 = u(float(int(v8)));
                    v25 = u(f(v5) * f(v6) + f(v25));
                    v6 = u(f(s12) * f(v18));
                    v26 = u(f(v11) * f(v5) + f(v26));
                    v12 = u(f(v25) * f(v6) + f(s20));
                    v11 = u(f(s33) * f(v17) + f(v10));
                    v5 = u(f(v7) * f(v26));
                    v6 = u(f(v5) * f(v6) + f(s21));
                    v8 = u(f(s33) * f(v16) + f(v9));
                    v12 = u(f(s22) * f(v11) + f(v12));
                    v5 = (0x1u & v13) | (~0x1u & v12);
                    v6 = u(f(s23) * f(v8) + f(v6));
                    {
                        float4 t_out = PfxSample(map4, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)));
                        v5 = u(t_out.x);
                        v6 = u(t_out.y);
                        v7 = u(t_out.z);
                        v8 = u(t_out.w);
                    }
                    v11 = 0x3c8efa35u;
                    v11 = u(f(v11) * -f(s32) + f(v23));
                    v12 = u(f(v23) - f(v11));
                    v12 = u(1.0 / f(v12));
                }
                s13 = PfxWord(pixel_constants, uint(45));
                if (exec_lo != 0u) {
                    v19 = u(f(v22) * f(v12));
                    v19 = u(clamp(f(v12) * -f(v11) + f(v19), 0.0, 1.0));
                    v18 = u(f(v19) * f(v19));
                    v11 = u(1.0 - f(s31));
                    v12 = u(f(v19) * f(v18));
                    v18 = u(f(0x40400000u) * f(v18));
                    v11 = u(f(s13) * f(v11));
                    v18 = u(-2.0 * f(v12) + f(v18));
                    v18 = u(-f(v24) * f(v18) + f(v24));
                    v19 = s53;
                    v20 = s31;
                    v12 = s54;
                    v18 = u(f(s30) * f(v18));
                    v21 = u(f(v11) * f(v5));
                    v6 = u(f(v11) * f(v6));
                    v7 = u(f(v11) * f(v7));
                    v19 = u(f(s31) * f(v19) + f(v6));
                    v21 = u(f(s52) * f(v20) + f(v21));
                    v20 = u(f(s31) * f(v12) + f(v7));
                }
            }
        }
        s20 = PfxWord(pixel_constants, uint(48));
        s21 = PfxWord(pixel_constants, uint(49));
        s22 = PfxWord(pixel_constants, uint(50));
        s23 = PfxWord(pixel_constants, uint(51));
        exec_lo = s28;
        if (exec_lo != 0u) {
            v5 = s20;
            v6 = s21;
            v5 = u(f(s22) * f(v10) + f(v5));
            v6 = u(f(s23) * f(v9) + f(v6));
            {
                float4 t_out = PfxSampleLod(map0, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                v9 = u(t_out.x);
                v10 = u(t_out.y);
                v11 = u(t_out.z);
                v12 = u(t_out.w);
            }
            v22 = u(attr0.w);
            v7 = u(attr0.x);
        }
        {
            uint c_out = exec_lo != 0u && (0.0 < f(v22)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v6 = u(f(v7) * f(v7));
            v23 = u(attr0.z);
        }
        s28 = PfxWord(pixel_constants, uint(112));
        s29 = PfxWord(pixel_constants, uint(113));
        s30 = PfxWord(pixel_constants, uint(114));
        s31 = PfxWord(pixel_constants, uint(115));
        s32 = PfxWord(pixel_constants, uint(116));
        s33 = PfxWord(pixel_constants, uint(117));
        s34 = PfxWord(pixel_constants, uint(118));
        s35 = PfxWord(pixel_constants, uint(119));
        if (exec_lo != 0u) {
            v5 = u(attr0.y);
            v25 = u(f(v5) * f(v5) + f(v6));
            v6 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
        }
        {
            uint c_out = exec_lo != 0u && (0.0 > f(v22)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v22 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
        }
        {
            uint c_out = exec_lo != 0u && (v22 > v6) ? 1u : 0u;
            if (exec_lo != 0u) v29 = v6 - v22;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v6 = s29;
            v25 = u(f(v23) * f(v23) + f(v25));
            v28 = u(1.0 / sqrt(f(v25)));
        }
        s74 = PfxWord(pixel_constants, uint(44));
        if (exec_lo != 0u) {
            v26 = u(attr4.x);
            v25 = u(attr3.x);
            v27 = u(attr4.y);
            v38 = u(attr3.y);
        }
        s70 = PfxWord(pixel_constants, uint(122));
        s71 = PfxWord(pixel_constants, uint(123));
        if (exec_lo != 0u) {
            v22 = u(attr7.z);
            v33 = s32;
            v35 = s33;
            v32 = u(f(s71) * f(v17) + f(v22));
            v37 = u(attr3.w);
        }
        {
            uint c_out = exec_lo != 0u && (0.0 < f(v37)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v39 = u(f(v23) * f(v28));
            v23 = u(float(int(v29)));
            v29 = u(f(v26) * f(v26));
            v29 = u(f(v27) * f(v27) + f(v29));
            v36 = u(f(v5) * f(v28));
            v5 = u(attr8.z);
            v41 = u(f(v7) * f(v28));
            v7 = u(attr3.z);
            v28 = u(attr4.z);
            v29 = u(f(v28) * f(v28) + f(v29));
            v29 = u(1.0 / sqrt(f(v29)));
            v30 = u(f(v27) * f(v29));
            v31 = u(f(v26) * f(v29));
            v29 = u(f(v28) * f(v29));
            v27 = u(f(v30) * f(v39));
            v26 = u(f(v31) * f(v36));
            v27 = u(f(v36) * -f(v29) + f(v27));
            v26 = u(f(v41) * -f(v30) + f(v26));
            v42 = u(f(v27) * f(v23));
            v27 = u(f(v29) * f(v41));
            v40 = u(f(v26) * f(v23));
            v27 = u(f(v39) * -f(v31) + f(v27));
            v43 = u(f(v27) * f(v23));
            v23 = s28;
            v5 = u(f(s30) * f(v5) + f(v23));
            v23 = u(attr8.w);
            v6 = u(f(s31) * f(v23) + f(v6));
            v23 = u(f(v25) * f(v25));
            v23 = u(f(v38) * f(v38) + f(v23));
            v23 = u(f(v7) * f(v7) + f(v23));
            v44 = u(1.0 / sqrt(f(v23)));
            v38 = u(f(v38) * f(v44));
            v23 = u(attr7.w);
            v34 = u(f(v25) * f(v44));
            v28 = u(attr5.z);
            v26 = u(attr5.w);
        }
        s76 = PfxWord(pixel_constants, uint(12));
        s77 = PfxWord(pixel_constants, uint(13));
        s78 = PfxWord(pixel_constants, uint(14));
        s79 = PfxWord(pixel_constants, uint(15));
        s80 = PfxWord(pixel_constants, uint(16));
        s81 = PfxWord(pixel_constants, uint(17));
        s82 = PfxWord(pixel_constants, uint(18));
        s83 = PfxWord(pixel_constants, uint(19));
        s84 = PfxWord(pixel_constants, uint(20));
        s85 = PfxWord(pixel_constants, uint(21));
        s86 = PfxWord(pixel_constants, uint(22));
        s87 = PfxWord(pixel_constants, uint(23));
        s88 = PfxWord(pixel_constants, uint(24));
        s89 = PfxWord(pixel_constants, uint(25));
        s90 = PfxWord(pixel_constants, uint(26));
        s91 = PfxWord(pixel_constants, uint(27));
        if (exec_lo != 0u) {
            v25 = u(attr6.x);
        }
        s56 = PfxWord(pixel_constants, uint(36));
        s57 = PfxWord(pixel_constants, uint(37));
        s58 = PfxWord(pixel_constants, uint(38));
        s59 = PfxWord(pixel_constants, uint(39));
        s72 = PfxWord(pixel_constants, uint(74));
        s73 = PfxWord(pixel_constants, uint(75));
        s12 = PfxWord(pixel_constants, uint(28));
        s13 = PfxWord(pixel_constants, uint(29));
        s14 = PfxWord(pixel_constants, uint(30));
        s15 = PfxWord(pixel_constants, uint(31));
        s16 = PfxWord(pixel_constants, uint(32));
        s17 = PfxWord(pixel_constants, uint(33));
        s18 = PfxWord(pixel_constants, uint(34));
        s19 = PfxWord(pixel_constants, uint(35));
        s55 = PfxWord(pixel_constants, uint(87));
        s75 = PfxWord(pixel_constants, uint(40));
        if (exec_lo != 0u) {
            v27 = s79;
            v9 = u(2.0 * f(v9) + -1.0);
            v45 = u(f(v9) * f(v9));
            v10 = u(2.0 * f(v10) + -1.0);
            v11 = u(2.0 * f(v11) + -1.0);
            v45 = u(f(v10) * f(v10) + f(v45));
            v45 = u(f(v11) * f(v11) + f(v45));
            v45 = u(1.0 / sqrt(f(v45)));
            v46 = u(f(s74) * f(v45));
            v10 = u(f(v46) * f(v10));
            v45 = u(f(v46) * f(v9));
            v9 = u(f(v46) * f(v11));
            v11 = u(f(v7) * f(v44));
            {
                float4 t_out = PfxSampleLod(map5, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                v5 = u(t_out.x);
                v6 = u(t_out.y);
                v7 = u(t_out.z);
            }
            v44 = u(f(s71) * f(v16) + f(v23));
            v47 = u(f(v45) * f(v41));
            v41 = u(f(v45) * f(v36));
            v45 = u(f(v45) * f(v39));
            v45 = u(f(v10) * f(v40) + f(v45));
            v47 = u(f(v10) * f(v42) + f(v47));
            v42 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
        }
        {
            uint c_out = exec_lo != 0u && (0.0 > f(v37)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v37 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
            v36 = u(f(v43) * f(v10) + f(v41));
            v10 = u(f(s35) * f(v44) + f(v35));
        }
        {
            uint c_out = exec_lo != 0u && (v37 > v42) ? 1u : 0u;
            if (exec_lo != 0u) v43 = v42 - v37;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v37 = u(f(v31) * f(v38));
            v37 = u(f(v34) * -f(v30) + f(v37));
            v41 = u(float(int(v43)));
            v47 = u(f(v9) * f(v31) + f(v47));
            v42 = u(f(v47) * f(v47));
            v36 = u(f(v9) * f(v30) + f(v36));
            v39 = u(f(v36) * f(v36) + f(v42));
            v35 = u(f(v29) * f(v9) + f(v45));
            v9 = u(f(v30) * f(v11));
            v9 = u(f(v38) * -f(v29) + f(v9));
            v40 = u(f(v9) * f(v41));
            v9 = u(f(s34) * f(v32) + f(v33));
            {
                float4 t_out = PfxSampleLod(map6, SMP_LINEAR_REPEAT, float2(f(v9), f(v10)), 0.0);
                v33 = u(t_out.x);
            }
            v9 = u(f(v29) * f(v34));
            v9 = u(f(v11) * -f(v31) + f(v9));
            v42 = u(f(v9) * f(v41));
            v9 = u(f(v28) * f(v28));
            v39 = u(f(v35) * f(v35) + f(v39));
            v9 = u(f(v26) * f(v26) + f(v9));
            v10 = u(1.0 / sqrt(f(v39)));
            v43 = u(f(v37) * f(v41));
            v9 = u(f(v25) * f(v25) + f(v9));
            v41 = u(f(v10) * f(v47));
            v46 = u(1.0 / sqrt(f(v9)));
            v39 = u(f(v10) * f(v36));
            v9 = u(f(v28) * f(v46));
            v32 = u(f(v10) * f(v35));
            v26 = u(f(v26) * f(v46));
            v27 = u(f(s76) * f(v9) + f(v27));
            v25 = u(f(v25) * f(v46));
            v27 = u(f(s77) * f(v26) + f(v27));
            v28 = u(f(s78) * f(v25) + f(v27));
            v27 = u(f(v9) * f(v26));
        }
        s36 = PfxWord(pixel_constants, uint(68));
        s37 = PfxWord(pixel_constants, uint(69));
        s38 = PfxWord(pixel_constants, uint(70));
        s39 = PfxWord(pixel_constants, uint(71));
        if (exec_lo != 0u) {
            v46 = s83;
            v46 = u(f(s80) * f(v9) + f(v46));
            v46 = u(f(s81) * f(v26) + f(v46));
            v46 = u(f(s82) * f(v25) + f(v46));
            v46 = u(f(s12) * f(v27) + f(v46));
        }
        {
            uint r_out = s75 & 0x20u;
            scc = r_out != 0u ? 1u : 0u;
            vcc_lo = r_out;
        }
        if (exec_lo != 0u) {
            v44 = u(2.0 * f(v5) + -1.0);
            v37 = u(f(v44) * f(v44));
            v5 = u(2.0 * f(v6) + -1.0);
            v6 = u(2.0 * f(v7) + -1.0);
            v37 = u(f(v5) * f(v5) + f(v37));
            v37 = u(f(v6) * f(v6) + f(v37));
            v7 = u(1.0 / sqrt(f(v37)));
            v45 = u(f(s70) * f(v7));
            v7 = u(f(v45) * f(v44));
            v34 = u(f(v7) * f(v34));
            v5 = u(f(v45) * f(v5));
            v6 = u(f(v45) * f(v6));
            v34 = u(f(v5) * f(v40) + f(v34));
            v34 = u(f(v6) * f(v31) + f(v34));
            v31 = u(-f(v10) * f(v47) + f(v34));
            v34 = u(f(v7) * f(v38));
            v7 = u(f(v7) * f(v11));
            v34 = u(f(v5) * f(v42) + f(v34));
            v34 = u(f(v6) * f(v30) + f(v34));
            v7 = u(f(v5) * f(v43) + f(v7));
            v34 = u(f(v36) * -f(v10) + f(v34));
            v7 = u(f(v6) * f(v29) + f(v7));
            v7 = u(f(v35) * -f(v10) + f(v7));
            v30 = u(f(v25) * f(v25));
            v29 = u(clamp(max(0.0, f(s52)), 0.0, 1.0));
            v11 = u(f(v33) * f(v24));
            v41 = u(f(v31) * f(v11) + f(v41));
            v24 = u(f(v41) * f(v41));
            v39 = u(f(v34) * f(v11) + f(v39));
            v5 = u(f(v39) * f(v39) + f(v24));
            v32 = u(f(v7) * f(v11) + f(v32));
            v5 = u(f(v32) * f(v32) + f(v5));
            v31 = u(f(v9) * f(v25));
            v11 = s39;
            v7 = u(1.0 / sqrt(f(v5)));
            v5 = u(f(s88) * f(v27) + f(v28));
            v28 = u(f(v26) * f(v25));
            v5 = u(f(s89) * f(v28) + f(v5));
            v5 = u(f(s90) * f(v30) + f(v5));
            v5 = u(f(s91) * f(v31) + f(v5));
            v11 = u(f(s73) - f(v11));
            v24 = u(f(v7) * f(v32));
            v32 = u(f(v9) * f(v9));
            v32 = u(f(v26) * -f(v26) + f(v32));
            v5 = u(f(s56) * f(v32) + f(v5));
            v10 = u(1.0 / f(v11));
            v11 = u(abs(f(v24)) * f(v10));
            v34 = s36;
            v11 = u(clamp(-f(s39) * f(v10) + f(v11), 0.0, 1.0));
            v46 = u(f(s13) * f(v28) + f(v46));
            v10 = u(f(v11) * f(v11));
            v11 = u(f(v11) * f(v10));
            v10 = u(f(0x40400000u) * f(v10));
            v10 = u(-2.0 * f(v11) + f(v10));
            v11 = u(1.0 - f(v10));
            v33 = u(f(s72) * f(v5));
            v5 = s87;
            v5 = u(f(s84) * f(v9) + f(v5));
            v5 = u(f(s85) * f(v26) + f(v5));
            v5 = u(f(s86) * f(v25) + f(v5));
            v5 = u(f(s16) * f(v27) + f(v5));
            v5 = u(f(s17) * f(v28) + f(v5));
            v5 = u(f(s18) * f(v30) + f(v5));
            v5 = u(f(s19) * f(v31) + f(v5));
            v26 = s38;
            v5 = u(f(s58) * f(v32) + f(v5));
            v25 = u(f(s72) * f(v5));
            v9 = s37;
            v11 = u(f(s55) * f(v11));
            v33 = u(-f(s72) * f(v34) + f(v33));
            v34 = u(f(s14) * f(v30) + f(v46));
            v34 = u(f(s15) * f(v31) + f(v34));
            v34 = u(f(s57) * f(v32) + f(v34));
            v6 = u(f(s72) * f(v34));
            v6 = u(-f(s72) * f(v9) + f(v6));
            v25 = u(-f(s72) * f(v26) + f(v25));
            v26 = u(clamp(max(0.0, f(s54)), 0.0, 1.0));
            v29 = u(f(v11) * f(v29));
            v33 = u(f(s36) + f(v33));
            v9 = u(f(s37) + f(v6));
            v27 = u(f(v11) * f(v26));
            v26 = u(clamp(max(0.0, f(s53)), 0.0, 1.0));
            v26 = u(f(v11) * f(v26));
            v28 = u(f(s38) + f(v25));
            v25 = u(f(v10) * f(v33) + f(v29));
            v26 = u(f(v9) * f(v10) + f(v26));
            v27 = u(f(v28) * f(v10) + f(v27));
        }
        if (!(scc == 0u)) {
            s12 = PfxWord(pixel_constants, uint(4));
            s13 = PfxWord(pixel_constants, uint(5));
            s14 = PfxWord(pixel_constants, uint(6));
            s15 = PfxWord(pixel_constants, uint(7));
            s16 = PfxWord(pixel_constants, uint(8));
            s17 = PfxWord(pixel_constants, uint(9));
            s18 = PfxWord(pixel_constants, uint(10));
            s19 = PfxWord(pixel_constants, uint(11));
            if (exec_lo != 0u) {
                v28 = u(attr4.w);
            }
            s20 = PfxWord(pixel_constants, uint(76));
            s21 = PfxWord(pixel_constants, uint(77));
            s22 = PfxWord(pixel_constants, uint(78));
            s23 = PfxWord(pixel_constants, uint(79));
            s24 = PfxWord(pixel_constants, uint(80));
            s25 = PfxWord(pixel_constants, uint(81));
            s26 = PfxWord(pixel_constants, uint(82));
            s27 = PfxWord(pixel_constants, uint(83));
            if (exec_lo != 0u) {
                v29 = u(attr5.x);
                v30 = u(attr5.y);
                v10 = u(f(s12) - f(v28));
                v0 = u(f(v10) * f(v10));
                v9 = u(f(s13) - f(v29));
                v11 = u(f(v9) * f(v9) + f(v0));
                v1 = u(f(s14) - f(v30));
                v31 = u(f(v7) * f(v41));
            }
            s28 = PfxWord(pixel_constants, uint(88));
            s29 = PfxWord(pixel_constants, uint(89));
            if (exec_lo != 0u) {
                v0 = u(f(s20) * f(v31));
                v32 = u(f(v7) * f(v39));
                v11 = u(f(v1) * f(v1) + f(v11));
                v6 = u(1.0 / sqrt(f(v11)));
                v0 = u(f(s21) * f(v32) + f(v0));
                v33 = u(f(v6) * f(v10));
                v0 = u(f(s22) * f(v24) + f(v0));
                v11 = u(-f(v31) * f(v33));
                v35 = u(f(s20) * f(v33));
                v5 = u(2.0 * f(v0));
                v7 = u(2.0 * f(v4) + -1.0);
                v36 = s29;
                v4 = s28;
                v34 = u(f(v6) * f(v9));
                v9 = u(f(s29) - f(v4));
                v35 = u(f(v5) * f(v11) + f(v35));
                v36 = u(f(s28) * f(v7) + f(v36));
                v11 = u(-f(v32) * f(v34));
                v4 = u(1.0 / f(v36));
                v7 = u(1.0 / f(v9));
            }
            s30 = PfxWord(pixel_constants, uint(41));
            s31 = PfxWord(pixel_constants, uint(42));
            if (exec_lo != 0u) {
                v35 = u(f(s21) * f(v34) + f(v35));
                v9 = u(f(v11) * f(v5) + f(v35));
                v35 = u(f(v6) * f(v1));
                v1 = u(f(v4) - f(v7));
                v6 = u(-f(v24) * f(v35));
            }
            s32 = PfxWord(pixel_constants, uint(72));
            s33 = PfxWord(pixel_constants, uint(73));
            if (exec_lo != 0u) {
                v7 = u(log2(f(v1)));
                v1 = u(f(s19) * f(v3));
                v9 = u(f(s22) * f(v35) + f(v9));
                v9 = u(f(v5) * f(v6) + f(v9));
                v5 = u(floor(f(v7)));
                v7 = u(f(0x42100000u) * f(v1));
                v6 = u(f(s18) * f(v2));
                v1 = u(max(0.0, f(v9)));
                v4 = cvt_u32(f(v5));
                v5 = cvt_u32(f(v7));
                v6 = u(f(0x42700000u) * f(v6));
                v36 = u(0.5 * f(s31));
                v37 = u(0.5 * -f(s31) + 1.0);
                v1 = u(log2(f(v1)));
                v4 = uint(max(min(int(0x0u), int(v4)), min(max(int(0x0u), int(v4)), int(0x7u))));
                v5 = 0x3cu * v5;
                v7 = cvt_u32(f(v6));
                v6 = u(f(v37) * -f(v0) + f(v36));
            }
            s34 = PfxWord(pixel_constants, uint(43));
            vcc_lo = 0x870u;
            if (exec_lo != 0u) {
                v1 = u(f(s33) * f(v1));
                v4 = vcc_lo * v4;
            }
            {
                uint c_out = exec_lo != 0u && (v7 > 0xffffffffu - v5) ? 1u : 0u;
                if (exec_lo != 0u) v5 = v7 + v5;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v6 = u(max(0.0, f(v6)));
                v0 = u(max(0.0, f(v0)));
                v1 = u(exp2(f(v1)));
            }
            {
                uint c_out = exec_lo != 0u && (v5 > 0xffffffffu - v4) ? 1u : 0u;
                if (exec_lo != 0u) v4 = v5 + v4;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v6 = u(f(s30) * f(v0) + f(v6));
                v41 = u(f(s32) * f(v1));
                v42 = 0x30u * v4;
                v40 = u(f(s24) * f(v6));
                v39 = u(f(s25) * f(v6));
                v38 = u(f(s26) * f(v6));
            }
            s35 = 0x0u;
            s36 = exec_lo;
            s37 = 0u;
            bool again_10 = false;
            do {
                again_10 = false;
                scc = s35 < s34 ? 1u : 0u;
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
                        v0 = abs_diff(s35, 0x0u) + v42;
                        v0 = v0 << (0x2u & 31u);
                        {
                            uint b_at = (v0) >> 2;
                            v0 = PfxWord(light_grid, uint(b_at + 0u));
                        }
                    }
                    {
                        uint c_out = exec_lo != 0u && (0xffffffffu != v0) ? 1u : 0u;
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
                            v0 = 0x30u * v0;
                            v4 = uint(int(v0) >> (0x4u & 31u));
                            v5 = 0xfu & v0;
                            v0 = abs_diff(0x1u, 0x0u) + v4;
                            v1 = v5;
                            v6 = abs_diff(0x2u, 0x0u) + v4;
                            v7 = v5;
                            {
                                uint b_at = (v4 * 16u + v5) >> 2;
                                v9 = PfxWord(point_lights, uint(b_at + 0u));
                                v10 = PfxWord(point_lights, uint(b_at + 1u));
                                v11 = PfxWord(point_lights, uint(b_at + 2u));
                            }
                            {
                                uint b_at = (v4 * 16u + v5 + 12u) >> 2;
                                v43 = PfxWord(point_lights, uint(b_at + 0u));
                            }
                            {
                                uint b_at = (v0 * 16u + v1 + 12u) >> 2;
                                v44 = PfxWord(point_lights, uint(b_at + 0u));
                            }
                            {
                                uint b_at = (v6 * 16u + v7) >> 2;
                                v7 = PfxWord(point_lights, uint(b_at + 0u));
                            }
                            {
                                uint b_at = (v0 * 16u + v1) >> 2;
                                v4 = PfxWord(point_lights, uint(b_at + 0u));
                                v5 = PfxWord(point_lights, uint(b_at + 1u));
                                v6 = PfxWord(point_lights, uint(b_at + 2u));
                            }
                        }
                        {
                            uint r_out = s35 + 0x1u;
                            scc = ((int(s35) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0 ? 1u
                                : 0u;
                            s35 = r_out;
                        }
                        if (exec_lo != 0u) {
                            v0 = u(f(v9) - f(v28));
                            v9 = u(f(v0) * f(v0));
                            v1 = u(f(v10) - f(v29));
                            v10 = u(f(v11) - f(v30));
                            v9 = u(f(v1) * f(v1) + f(v9));
                            v9 = u(f(v10) * f(v10) + f(v9));
                            v11 = u(1.0 / sqrt(f(v9)));
                            v45 = u(f(v11) * f(v0));
                            v0 = u(f(v31) * f(v45));
                            v1 = u(f(v11) * f(v1));
                            v10 = u(f(v11) * f(v10));
                            v0 = u(f(v1) * f(v32) + f(v0));
                            v0 = u(f(v10) * f(v24) + f(v0));
                            v11 = u(-2.0 * f(v0));
                            v9 = u(sqrt(f(v9)));
                            v9 = u(f(v9) - f(v44));
                            v45 = u(-f(v31) * f(v11) + -f(v45));
                            v9 = u(max(0.0, f(v9)));
                            v45 = u(f(v45) * f(v33));
                            v1 = u(-f(v32) * f(v11) + -f(v1));
                            v10 = u(-f(v24) * f(v11) + -f(v10));
                            v11 = u(f(v43) - f(v44));
                            v11 = u(1.0 / f(v11));
                            v9 = u(f(v11) * f(v9));
                            v9 = u(min(1.0, f(v9)));
                            v45 = u(f(v34) * f(v1) + f(v45));
                            v9 = u(log2(abs(f(v9))));
                            v45 = u(f(v35) * f(v10) + f(v45));
                            v1 = u(max(0.0, f(v45)));
                            v7 = u(f(v7) * f(v9));
                            v1 = u(log2(f(v1)));
                            v7 = u(exp2(f(v7)));
                            v1 = u(f(s33) * f(v1));
                            v7 = u(1.0 - f(v7));
                            v9 = u(f(0x3e991687u) * f(v4));
                            v10 = u(f(v37) * f(v0) + f(v36));
                            v1 = u(exp2(f(v1)));
                            v9 = u(f(v5) * f(0x3f1645a2u) + f(v9));
                            v10 = u(max(0.0, f(v10)));
                            v11 = u(max(0.0, -f(v0)));
                            v0 = u(f(v6) * f(0x3de978d5u) + f(v9));
                            v4 = u(f(v4) * f(v7));
                            v5 = u(f(v7) * f(v5));
                            v6 = u(f(v7) * f(v6));
                            v7 = u(f(s32) * f(v7));
                            v1 = u(f(v7) * f(v1));
                            v10 = u(f(s30) * f(v11) + f(v10));
                            v41 = u(f(v0) * f(v1) + f(v41));
                            v40 = u(f(v10) * f(v4) + f(v40));
                            v39 = u(f(v10) * f(v5) + f(v39));
                            v38 = u(f(v10) * f(v6) + f(v38));
                        }
                        if (true) { pc = 10; again_10 = true; }
                    }
                }
            } while (again_10);
            exec_lo = s36;
            if (exec_lo != 0u) {
                v1 = u(max(0.0, f(v41)));
                v0 = u(f(v25) + f(v1));
                v4 = u(max(0.0, f(v40)));
                v5 = u(f(v26) + f(v1));
                v6 = u(max(0.0, f(v39)));
                v1 = u(f(v27) + f(v1));
                v7 = u(max(0.0, f(v38)));
                v25 = u(f(v4) * f(v0));
                v26 = u(f(v6) * f(v5));
                v27 = u(f(v7) * f(v1));
            }
        }
        s40 = PfxWord(pixel_constants, uint(96));
        s41 = PfxWord(pixel_constants, uint(97));
        s12 = PfxWord(pixel_constants, uint(56));
        s13 = PfxWord(pixel_constants, uint(57));
        s14 = PfxWord(pixel_constants, uint(58));
        s15 = PfxWord(pixel_constants, uint(59));
        s16 = PfxWord(pixel_constants, uint(60));
        s17 = PfxWord(pixel_constants, uint(61));
        s18 = PfxWord(pixel_constants, uint(62));
        s19 = PfxWord(pixel_constants, uint(63));
        s42 = PfxWord(pixel_constants, uint(120));
        s43 = PfxWord(pixel_constants, uint(121));
        if (exec_lo != 0u) {
            v0 = s16;
            v4 = s12;
            v22 = u(f(s41) * f(v17) + f(v22));
            v15 = u(f(s40) * f(v17) + f(v15));
            v10 = s13;
            v1 = s17;
            v0 = u(f(s18) * f(v22) + f(v0));
            v23 = u(f(s41) * f(v16) + f(v23));
            v4 = u(f(s14) * f(v15) + f(v4));
            v14 = u(f(s40) * f(v16) + f(v14));
            v0 = (0x1u & v13) | (~0x1u & v0);
            v9 = (0x1u & v13) | (~0x1u & v4);
            v1 = u(f(s19) * f(v23) + f(v1));
            v10 = u(f(s15) * f(v14) + f(v10));
            {
                float4 t_out = PfxSample(map3, SMP_LINEAR_REPEAT, float2(f(v0), f(v1)));
                v4 = u(t_out.x);
                v5 = u(t_out.y);
                v6 = u(t_out.z);
                v7 = u(t_out.w);
            }
            {
                float4 t_out = PfxSample(map2, SMP_LINEAR_REPEAT, float2(f(v9), f(v10)));
                v13 = u(t_out.x);
                v14 = u(t_out.y);
                v15 = u(t_out.z);
                v16 = u(t_out.w);
            }
            v0 = u(max(max(f(v7), f(v8)), f(v16)));
            v0 = u(f(s43) * f(v0));
            v0 = u(min(f(0x3f7fbe77u), f(v0)));
        }
        {
            uint c_out = exec_lo != 0u && (f(s42) > f(v0)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((vcc_lo & 1u) & (exec_lo & 1u));
            scc = m_out != 0u ? 1u : 0u;
            vcc_lo = m_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((s68 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s68 = m_out;
            s69 = 0u;
        }
        if (!(scc == 0u)) {
            s4 = PfxWord(pixel_constants, uint(46));
            s5 = PfxWord(pixel_constants, uint(47));
            exec_lo = s68;
            scc = 1u;
            s20 = PfxWord(pixel_constants, uint(100));
            if (exec_lo != 0u) {
                v0 = u(1.0 - f(v18));
                v1 = u(f(s4) * f(v13));
                v7 = u(f(s4) * f(v14));
                v8 = u(f(s4) * f(v15));
                v1 = u(f(s5) * f(v4) + f(v1));
                v7 = u(f(s5) * f(v5) + f(v7));
                v8 = u(f(s5) * f(v6) + f(v8));
                v25 = u(f(v1) * f(v0) + f(v25));
                v26 = u(f(v7) * f(v0) + f(v26));
                v27 = u(f(v8) * f(v0) + f(v27));
            }
            {
                uint c_out = exec_lo != 0u && (f(s20) > 0.0) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v25 = u(f(v18) * f(v21) + f(v25));
                v26 = u(f(v18) * f(v19) + f(v26));
                v27 = u(f(v18) * f(v20) + f(v27));
                v4 = u(f(v12) * f(v25));
                v5 = u(f(v12) * f(v26));
                v6 = u(f(v12) * f(v27));
            }
            if (!((vcc_lo & 1u) == 0u)) {
                s12 = PfxWord(pixel_constants, uint(108));
                s13 = PfxWord(pixel_constants, uint(109));
                s14 = PfxWord(pixel_constants, uint(110));
                s15 = PfxWord(pixel_constants, uint(111));
                if (exec_lo != 0u) {
                    v0 = u(f(s14) * f(v2));
                    v1 = u(f(s15) * f(v3));
                    {
                        float4 t_out = PfxSample(self_translucent_color, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)));
                        v0 = u(t_out.x);
                        v1 = u(t_out.y);
                        v2 = u(t_out.z);
                        v3 = u(t_out.w);
                    }
                    v0 = u(f(v0) - f(v4));
                    v3 = u(f(s20) * f(v3));
                    v1 = u(f(v1) - f(v5));
                    v2 = u(f(v2) - f(v6));
                    v4 = u(f(v3) * f(v0) + f(v4));
                    v5 = u(f(v3) * f(v1) + f(v5));
                    v6 = u(f(v3) * f(v2) + f(v6));
                }
            }
            if (exec_lo != 0u) {
                v0 = packHalf2x16(float2(f(v4), f(v5)));
                v1 = packHalf2x16(float2(f(v6), 1.0));
            }
            exec_lo = s68;
            if (exec_lo == 0u) discard;
            color0 = float4(unpackHalf2x16(v0), unpackHalf2x16(v1));
            return;
        }
    }
    exec_lo = 0u;
    if (exec_lo == 0u) discard;
    color0 = float4(unpackHalf2x16(0u), unpackHalf2x16(0u));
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
    attr8 = inp.loc8;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    return o;
}
