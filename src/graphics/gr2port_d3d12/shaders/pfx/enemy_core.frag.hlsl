// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/enemy_core.frag.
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
static float4 pfx_frag_coord;
static float pfx_frag_depth;
static bool pfx_front_facing;
static uint draw_index;
static float4 attr0;
static float4 attr1;
static float4 attr2;
static float4 color0;
struct PfxPsIn {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
    float4 loc1 : TEXCOORD1;
    float4 loc2 : TEXCOORD2;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
};
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint s8 = 0u, s10 = 0u, s11 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u;
    uint s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u, s32 = 0u;
    uint s33 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef pixel_constants = ArenaAdd(draws_address, draw_index * 896u + 272u);
    EnemyMesh mesh = LoadEnemyMesh(ArenaAdd(draws_address, draw_index * 896u + 768u));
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
    s32 = exec_lo;
    s33 = 0u;
    exec_lo = exec_lo;
    scc = 1u;
    if (exec_lo != 0u) {
        v2 = u(f(0x3d9df94au) * f(v2));
    }
    s16 = PfxWord(pixel_constants, uint(24));
    s17 = PfxWord(pixel_constants, uint(25));
    if (exec_lo != 0u) {
        v2 = u(f(v3) * f(0x3c118d6bu) + f(v2));
        v2 = u(f(s16) * f(v2));
        v3 = 0x43800000u;
        v2 = u(f(v3) * f(v2) + f(0x33d6bf95u));
        v3 = u(1.0 / f(v2));
        v3 = u(f(0x4ceb79a3u) * f(v3));
        v3 = u(frac(abs(f(v3))));
        v2 = u(f(v3) * abs(f(v2)));
        v2 = u(frac(f(v2)));
    }
    {
        uint c_out = exec_lo != 0u && (f(s17) < f(v2)) ? 1u : 0u;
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
        uint m_out = ((s32 & 1u) & (~(vcc_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        s32 = m_out;
        s33 = 0u;
    }
    if (!(scc == 0u)) {
        exec_lo = s32;
        scc = 1u;
        m0 = s14;
        if (exec_lo != 0u) {
            v2 = u(attr2.z);
            v3 = u(attr2.w);
            {
                float4 t_out = PfxSampleLod(map1, SMP_LINEAR_REPEAT, float2(f(v2), f(v3)), 0.0);
                v5 = u(t_out.x);
                v6 = u(t_out.y);
                v7 = u(t_out.z);
            }
            v12 = u(attr0.x);
            v9 = u(f(v12) * f(v12));
            v10 = u(attr0.y);
            v8 = u(attr0.z);
            v9 = u(f(v10) * f(v10) + f(v9));
            v9 = u(f(v8) * f(v8) + f(v9));
            v17 = u(1.0 / sqrt(f(v9)));
            v11 = u(attr1.x);
            v16 = u(f(v11) * f(v11));
            v9 = u(attr1.y);
            v14 = u(attr0.w);
            v16 = u(f(v9) * f(v9) + f(v16));
        }
        {
            uint c_out = exec_lo != 0u && (0.0 < f(v14)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v8 = u(f(v8) * f(v17));
            v13 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
        }
        {
            uint c_out = exec_lo != 0u && (0.0 > f(v14)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v15 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
            v14 = u(f(v12) * f(v17));
            v12 = u(f(v10) * f(v17));
            v17 = u(attr1.z);
            v16 = u(f(v17) * f(v17) + f(v16));
        }
        s14 = PfxWord(pixel_constants, uint(12));
        s15 = PfxWord(pixel_constants, uint(13));
        if (exec_lo != 0u) {
            v16 = u(1.0 / sqrt(f(v16)));
            v10 = u(f(v9) * f(v16));
            v18 = u(f(v10) * f(v8));
            v9 = u(f(v17) * f(v16));
        }
        {
            uint c_out = exec_lo != 0u && (v15 > v13) ? 1u : 0u;
            if (exec_lo != 0u) v15 = v13 - v15;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v15 = u(float(int(v15)));
            v17 = u(f(v11) * f(v16));
            v11 = u(f(v9) * f(v14));
            v18 = u(f(v12) * -f(v9) + f(v18));
            v19 = u(f(v18) * f(v15));
            v21 = u(f(v17) * f(v12));
            v11 = u(f(v8) * -f(v17) + f(v11));
            v18 = u(f(v11) * f(v15));
            v21 = u(f(v14) * -f(v10) + f(v21));
            v15 = u(f(v21) * f(v15));
            v13 = u(attr1.w);
            v16 = u(f(v13) * f(v13));
            v11 = u(attr2.x);
            v20 = u(2.0 * f(v5) + -1.0);
            v5 = u(2.0 * f(v7) + -1.0);
            v0 = u(attr2.y);
            v1 = u(2.0 * f(v6) + -1.0);
            v6 = u(f(v20) * f(v20));
            v6 = u(f(v1) * f(v1) + f(v6));
            v6 = u(f(v5) * f(v5) + f(v6));
            v7 = u(1.0 / sqrt(f(v6)));
            v6 = u(f(s14) * f(v7));
            v1 = u(f(v6) * f(v1));
            v5 = u(f(v7) * f(v5));
            v7 = u(f(v6) * f(v20));
            v20 = u(f(v7) * f(v14));
            v20 = u(f(v1) * f(v19) + f(v20));
            v6 = u(f(v7) * f(v8));
            v7 = u(f(v7) * f(v12));
            v20 = u(f(v5) * f(v17) + f(v20));
            v7 = u(f(v1) * f(v18) + f(v7));
            v8 = u(f(v20) * f(v20));
            v7 = u(f(v5) * f(v10) + f(v7));
            v6 = u(f(v1) * f(v15) + f(v6));
            v1 = u(f(v9) * f(v5) + f(v6));
            v16 = u(f(v11) * f(v11) + f(v16));
            v8 = u(f(v7) * f(v7) + f(v8));
            v5 = u(f(v1) * f(v1) + f(v8));
            v16 = u(f(v0) * f(v0) + f(v16));
            v5 = u(1.0 / sqrt(f(v5)));
            v16 = u(1.0 / sqrt(f(v16)));
            v9 = u(f(v5) * f(v20));
            v22 = u(f(v13) * f(v16));
            v10 = u(f(v5) * f(v7));
            v23 = u(f(v11) * f(v16));
            v5 = u(f(v5) * f(v1));
            v16 = u(f(v0) * f(v16));
            v0 = u(f(v22) * f(v9));
            v0 = u(f(v10) * f(v23) + f(v0));
        }
        s25 = PfxWord(pixel_constants, uint(3));
        if (exec_lo != 0u) {
            v21 = s15;
            v0 = u(f(v5) * f(v16) + f(v0));
            v11 = u(clamp(-f(s15) * f(v0) + f(v21), 0.0, 1.0));
        }
        {
            uint c_out = exec_lo != 0u && (f(s25) > f(v11)) ? 1u : 0u;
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
            s16 = PfxWord(pixel_constants, uint(0));
            s17 = PfxWord(pixel_constants, uint(1));
            s18 = PfxWord(pixel_constants, uint(2));
            s19 = PfxWord(pixel_constants, uint(3));
            if (exec_lo != 0u) {
                v11 = s16;
                v12 = s17;
                v13 = s18;
            }
        }
        {
            uint m_out = ((s14 & 1u) & (~(exec_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            exec_lo = m_out;
        }
        if (!(exec_lo == 0u)) {
            s24 = PfxWord(pixel_constants, uint(7));
            {
                uint c_out = exec_lo != 0u && (f(s24) > f(v11)) ? 1u : 0u;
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
                    v1 = s25;
                    v1 = u(f(s24) - f(v1));
                    v1 = u(1.0 / f(v1));
                    v0 = u(f(v1) * f(v11));
                }
                s16 = PfxWord(pixel_constants, uint(0));
                s17 = PfxWord(pixel_constants, uint(1));
                s18 = PfxWord(pixel_constants, uint(2));
                s19 = PfxWord(pixel_constants, uint(3));
                s20 = PfxWord(pixel_constants, uint(4));
                s21 = PfxWord(pixel_constants, uint(5));
                s22 = PfxWord(pixel_constants, uint(6));
                s23 = PfxWord(pixel_constants, uint(7));
                if (exec_lo != 0u) {
                    v0 = u(clamp(-f(s25) * f(v1) + f(v0), 0.0, 1.0));
                    v1 = u(f(v0) * f(v0));
                    v0 = u(f(v0) * f(v1));
                    v14 = u(f(0x40400000u) * f(v1));
                    v12 = s16;
                    v11 = s17;
                    v1 = s18;
                    v12 = u(f(s20) - f(v12));
                    v13 = u(f(s21) - f(v11));
                    v1 = u(f(s22) - f(v1));
                    v14 = u(-2.0 * f(v0) + f(v14));
                    v11 = u(f(v12) * f(v14) + f(s16));
                    v12 = u(f(v13) * f(v14) + f(s17));
                    v13 = u(f(v1) * f(v14) + f(s18));
                }
            }
            {
                uint m_out = ((vcc_lo & 1u) & (~(exec_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                exec_lo = m_out;
            }
            if (!(exec_lo == 0u)) {
                s16 = PfxWord(pixel_constants, uint(11));
                {
                    uint c_out = exec_lo != 0u && (f(s16) > f(v11)) ? 1u : 0u;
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
                        v1 = s24;
                        v1 = u(f(s16) - f(v1));
                        v1 = u(1.0 / f(v1));
                        v11 = u(f(v1) * f(v11));
                        v11 = u(clamp(-f(s24) * f(v1) + f(v11), 0.0, 1.0));
                        v0 = u(f(v11) * f(v11));
                        v1 = u(f(v11) * f(v0));
                        v0 = u(f(0x40400000u) * f(v0));
                    }
                    s16 = PfxWord(pixel_constants, uint(4));
                    s17 = PfxWord(pixel_constants, uint(5));
                    s18 = PfxWord(pixel_constants, uint(6));
                    s19 = PfxWord(pixel_constants, uint(7));
                    s20 = PfxWord(pixel_constants, uint(8));
                    s21 = PfxWord(pixel_constants, uint(9));
                    s22 = PfxWord(pixel_constants, uint(10));
                    s23 = PfxWord(pixel_constants, uint(11));
                    if (exec_lo != 0u) {
                        v0 = u(-2.0 * f(v1) + f(v0));
                        v0 = u(log2(abs(f(v0))));
                        v0 = u(f(0x3ecccccdu) * f(v0));
                        v12 = s16;
                        v11 = s17;
                        v1 = s18;
                        v0 = u(exp2(f(v0)));
                        v12 = u(f(s20) - f(v12));
                        v13 = u(f(s21) - f(v11));
                        v1 = u(f(s22) - f(v1));
                        v11 = u(f(v0) * f(v12) + f(s16));
                        v12 = u(f(v0) * f(v13) + f(s17));
                        v13 = u(f(v0) * f(v1) + f(s18));
                    }
                }
                {
                    uint m_out = ((vcc_lo & 1u) & (~(exec_lo & 1u) & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    exec_lo = m_out;
                }
                if (!(exec_lo == 0u)) {
                    s16 = PfxWord(pixel_constants, uint(8));
                    s17 = PfxWord(pixel_constants, uint(9));
                    s18 = PfxWord(pixel_constants, uint(10));
                    s19 = PfxWord(pixel_constants, uint(11));
                    if (exec_lo != 0u) {
                        v11 = s16;
                        v12 = s17;
                        v13 = s18;
                    }
                }
            }
        }
        exec_lo = s14;
        if (exec_lo != 0u) {
            v0 = bfe_u(v4, 0x8u, 0x1u);
            v0 = (0x1u & v0) | (~0x1u & v2);
            v1 = v3;
            {
                float4 t_out = PfxSample(map0, SMP_LINEAR_REPEAT, float2(f(v0), f(v1)));
                v0 = u(t_out.x);
                v1 = u(t_out.y);
                v2 = u(t_out.z);
                v3 = u(t_out.w);
            }
            v14 = u(-f(v22) * f(v9));
        }
        s4 = PfxWord(pixel_constants, uint(16));
        s5 = PfxWord(pixel_constants, uint(17));
        s6 = PfxWord(pixel_constants, uint(18));
        s7 = PfxWord(pixel_constants, uint(19));
        if (exec_lo != 0u) {
            v4 = u(-f(v23) * f(v10));
            v9 = u(f(s5) * f(v9));
            v9 = u(f(s6) * f(v10) + f(v9));
            v6 = u(f(s5) * f(v22));
            v9 = u((f(s7) * f(v5) + f(v9)) * 2.0);
            v6 = u(f(v9) * f(v14) + f(v6));
            v6 = u(f(s6) * f(v23) + f(v6));
            v6 = u(f(v9) * f(v4) + f(v6));
            v5 = u(-f(v16) * f(v5));
            v6 = u(f(s7) * f(v16) + f(v6));
            v6 = u(f(v9) * f(v5) + f(v6));
            v4 = u(max(0.0, f(v6)));
        }
        s8 = PfxWord(pixel_constants, uint(16));
        if (exec_lo != 0u) {
            v4 = u(log2(f(v4)));
        }
        s10 = PfxWord(pixel_constants, uint(14));
        s11 = PfxWord(pixel_constants, uint(15));
        if (exec_lo != 0u) {
            v4 = u(f(s8) * f(v4));
            v4 = u(exp2(f(v4)));
            v7 = u(f(s10) * f(v11));
        }
        s0 = PfxWord(pixel_constants, uint(20));
        s1 = PfxWord(pixel_constants, uint(21));
        s2 = PfxWord(pixel_constants, uint(22));
        s3 = PfxWord(pixel_constants, uint(23));
        if (exec_lo != 0u) {
            v6 = u(f(s10) * f(v12));
            v5 = u(f(s10) * f(v13));
            v4 = u(f(s11) * f(v4));
            v0 = u(-f(s10) * f(v11) + f(v0));
            v1 = u(-f(s10) * f(v12) + f(v1));
            v2 = u(-f(s10) * f(v13) + f(v2));
            v7 = u(f(v3) * f(v0) + f(v7));
            v6 = u(f(v3) * f(v1) + f(v6));
            v5 = u(f(v3) * f(v2) + f(v5));
            v7 = u(clamp(f(s0) * f(v4) + f(v7), 0.0, 1.0));
            v6 = u(clamp(f(s1) * f(v4) + f(v6), 0.0, 1.0));
            v5 = u(clamp(f(s2) * f(v4) + f(v5), 0.0, 1.0));
            v0 = packHalf2x16(float2(f(v7), f(v6)));
            v1 = packHalf2x16(float2(f(v5), 1.0));
        }
        exec_lo = s32;
        if (exec_lo == 0u) discard;
        color0 = float4(unpackHalf2x16(v0), unpackHalf2x16(v1));
        return;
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
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    return o;
}
