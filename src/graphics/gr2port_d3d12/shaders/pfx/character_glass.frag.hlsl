// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/character_glass.frag.
#include "common/pfx_common.hlsli"
cbuffer SimplePfxDrawRoot : register(b1) {
    uint2 draws_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define draws_address ArenaMake(draws_words.x, draws_words.y)
cbuffer CharacterGlassTextures : register(b2) {
    uint shadow_map;
    uint last_shadow_map;
    uint2 cg_tex_pad;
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
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
};
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u;
    uint s0 = 0u, s1 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u;
    uint s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u;
    uint s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s40 = 0u, s41 = 0u;
    uint s42 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef pixel_constants = ArenaAdd(draws_address, draw_index * 560u + 320u);
    EnemyMesh mesh = LoadEnemyMesh(ArenaAdd(draws_address, draw_index * 560u + 432u));
    uint map0 = mesh.maps[0];
    uint map1 = mesh.maps[1];
    uint map2 = mesh.maps[2];
    v2 = u(1.0 / pfx_frag_coord.w);
    s24 = PfxWord(pixel_constants, uint(0));
    s25 = PfxWord(pixel_constants, uint(1));
    s26 = PfxWord(pixel_constants, uint(2));
    s27 = PfxWord(pixel_constants, uint(3));
    s40 = exec_lo;
    s41 = 0u;
    exec_lo = exec_lo;
    scc = 1u;
    {
        uint c_out = exec_lo != 0u && (f(s25) > f(v2)) ? 1u : 0u;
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
        m0 = s12;
        if (exec_lo != 0u) {
            v2 = u(attr1.w);
            v13 = u(1.0 / f(v2));
            v10 = u(attr1.x);
            v11 = u(attr1.y);
            v3 = u(f(v10) * f(v13) + f(0x3a303ad2u));
            v4 = u(f(v11) * f(v13) + f(0x3a497054u));
            v2 = u(attr1.z);
            v2 = u(f(v2) * f(v13));
            v14 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 0.0, f(v2))));
            v3 = u(f(v10) * f(v13) + f(0x39ae5edeu));
            v4 = u(f(v11) * f(v13) + f(0x399e2617u));
            v15 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 0.0, f(v2))));
            v3 = u(f(v10) * f(v13) + f(0xb992c7e4u));
            v4 = u(f(v11) * f(v13) + f(0x3a6293e4u));
            v12 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 0.0, f(v2))));
            v3 = u(f(v10) * f(v13) + f(0xb96530e5u));
            v4 = u(f(v11) * f(v13) + f(0x390837acu));
            v9 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 0.0, f(v2))));
            v3 = u(f(v10) * f(v13) + f(0xba3574deu));
            v4 = u(f(v11) * f(v13) + f(0x39f12fdeu));
            v8 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 0.0, f(v2))));
            v3 = u(f(v10) * f(v13) + f(0xba890a20u));
            v4 = u(f(v11) * f(v13) + f(0x366128dau));
            v7 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 0.0, f(v2))));
            v3 = u(f(v10) * f(v13) + f(0xb966f641u));
            v4 = u(f(v11) * f(v13) + f(0xba2ab7bcu));
            v6 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 0.0, f(v2))));
            v3 = u(f(v10) * f(v13) + f(0x3957bbadu));
            v4 = u(f(v11) * f(v13) + f(0xb9892136u));
            v5 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 0.0, f(v2))));
            v3 = u(f(v10) * f(v13) + f(0x3a466bc7u));
            v4 = u(f(v11) * f(v13) + f(0xb8bc47dcu));
            v2 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 0.0, f(v2))));
            v3 = u(f(v15) + f(v14));
            v3 = u(f(v3) + f(v12));
            v3 = u(f(v3) + f(v9));
            v3 = u(f(v3) + f(v8));
            v3 = u(f(v3) + f(v7));
            v3 = u(f(v3) + f(v6));
            v3 = u(f(v3) + f(v5));
            v2 = u(f(v3) + f(v2));
            v6 = u(f(0x3de38e39u) * f(v2));
        }
    }
    {
        uint m_out = ((s14 & 1u) & (~(exec_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        exec_lo = m_out;
    }
    if (!(exec_lo == 0u)) {
        {
            uint c_out = exec_lo != 0u && (f(s26) > f(v2)) ? 1u : 0u;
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
            m0 = s12;
            if (exec_lo != 0u) {
                v2 = u(attr2.w);
                v8 = u(1.0 / f(v2));
                v5 = u(attr2.x);
                v6 = u(attr2.y);
                v3 = u(f(v5) * f(v8) + f(0x39087ffbu));
                v4 = u(f(v6) * f(v8) + f(0x39bec07cu));
                v2 = u(attr2.z);
                v2 = u(f(v2) * f(v8));
                v9 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 1.0, f(v2))));
                v3 = u(f(v5) * f(v8) + f(0x39ba9634u));
                v4 = u(f(v6) * f(v8) + f(0x38d3d71du));
                v10 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 1.0, f(v2))));
                v3 = u(f(v5) * f(v8) + f(0xb96af366u));
                v4 = u(f(v6) * f(v8) + f(0x38a6fec7u));
                v7 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 1.0, f(v2))));
                v3 = u(f(v5) * f(v8) + f(0x3953b3feu));
                v4 = u(f(v6) * f(v8) + f(0xb9dd771bu));
                v2 = u(PfxShadowArray(shadow_map, float4(f(v3), f(v4), 1.0, f(v2))));
                v3 = u(f(v10) + f(v9));
                v3 = u(f(v3) + f(v7));
                v2 = u(f(v3) + f(v2));
                v6 = u(f(0x3e800000u) * f(v2));
            }
        }
        {
            uint m_out = ((vcc_lo & 1u) & (~(exec_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            exec_lo = m_out;
        }
        if (!(exec_lo == 0u)) {
            m0 = s12;
            if (exec_lo != 0u) {
                v5 = u(attr3.w);
                v5 = u(1.0 / f(v5));
                v2 = u(attr3.z);
                v3 = u(attr3.x);
                v4 = u(attr3.y);
                v2 = u(f(v2) * f(v5));
                v3 = u(f(v3) * f(v5));
                v4 = u(f(v4) * f(v5));
                v6 = u(PfxShadow2D(last_shadow_map, float3(f(v3), f(v4), f(v2))));
            }
        }
    }
    exec_lo = s14;
    m0 = s12;
    if (exec_lo != 0u) {
        v7 = u(attr5.z);
        v8 = u(attr5.w);
        {
            float4 t_out = PfxSample(map1, SMP_LINEAR_REPEAT, float2(f(v7), f(v8)));
            v2 = u(t_out.x);
            v3 = u(t_out.y);
            v4 = u(t_out.z);
            v5 = u(t_out.w);
        }
        v11 = u(attr0.x);
        v12 = u(f(v11) * f(v11));
        v10 = u(attr0.y);
        v9 = u(attr0.z);
        v12 = u(f(v10) * f(v10) + f(v12));
        v12 = u(f(v9) * f(v9) + f(v12));
        v16 = u(attr4.y);
        v13 = u(attr4.z);
        v14 = u(1.0 / sqrt(f(v12)));
        v12 = u(attr4.x);
    }
    s28 = PfxWord(pixel_constants, uint(20));
    s29 = PfxWord(pixel_constants, uint(21));
    s30 = PfxWord(pixel_constants, uint(22));
    s31 = PfxWord(pixel_constants, uint(23));
    if (exec_lo != 0u) {
        v10 = u(f(v10) * f(v14));
        v11 = u(f(v11) * f(v14));
        v9 = u(f(v9) * f(v14));
        v0 = u(f(v12) * f(v12));
        v0 = u(f(v16) * f(v16) + f(v0));
        v0 = u(f(v13) * f(v13) + f(v0));
        v15 = u(1.0 / sqrt(f(v0)));
        v14 = u(attr0.w);
        v12 = u(f(v12) * f(v15));
        v1 = u(f(v16) * f(v15));
    }
    {
        uint c_out = exec_lo != 0u && (0.0 < f(v14)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v16 = u(f(v12) * f(v10));
        v16 = u(f(v11) * -f(v1) + f(v16));
        v0 = u(f(v13) * f(v15));
        v13 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
    }
    {
        uint c_out = exec_lo != 0u && (0.0 > f(v14)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v14 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
    }
    {
        uint c_out = exec_lo != 0u && (v14 > v13) ? 1u : 0u;
        if (exec_lo != 0u) v13 = v13 - v14;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v14 = u(float(int(v13)));
        v13 = u(f(v1) * f(v9));
        v13 = u(f(v10) * -f(v0) + f(v13));
        v15 = u(f(v13) * f(v14));
        v13 = u(f(v0) * f(v11));
        v13 = u(f(v9) * -f(v12) + f(v13));
        v13 = u(f(v13) * f(v14));
        v14 = u(f(v16) * f(v14));
    }
    s12 = PfxWord(pixel_constants, uint(4));
    s13 = PfxWord(pixel_constants, uint(5));
    s14 = PfxWord(pixel_constants, uint(6));
    s15 = PfxWord(pixel_constants, uint(7));
    s16 = PfxWord(pixel_constants, uint(8));
    s17 = PfxWord(pixel_constants, uint(9));
    s18 = PfxWord(pixel_constants, uint(10));
    s19 = PfxWord(pixel_constants, uint(11));
    s20 = PfxWord(pixel_constants, uint(12));
    s21 = PfxWord(pixel_constants, uint(13));
    s22 = PfxWord(pixel_constants, uint(14));
    s23 = PfxWord(pixel_constants, uint(15));
    s24 = PfxWord(pixel_constants, uint(16));
    s25 = PfxWord(pixel_constants, uint(17));
    s26 = PfxWord(pixel_constants, uint(18));
    s27 = PfxWord(pixel_constants, uint(19));
    s42 = PfxWord(pixel_constants, uint(26));
    s0 = PfxWord(pixel_constants, uint(24));
    s1 = PfxWord(pixel_constants, uint(25));
    if (exec_lo != 0u) {
        v2 = u(2.0 * f(v2) + -1.0);
        v2 = u(f(s28) * f(v2));
        v3 = u(2.0 * f(v3) + -1.0);
        v16 = u(f(v2) * f(v2));
        v3 = u(f(s28) * f(v3));
        v16 = u(f(v3) * f(v3) + f(v16));
        v16 = u(f(v4) * f(v4) + f(v16));
        v17 = u(1.0 / sqrt(f(v16)));
        v16 = u(f(v17) * f(v2));
        v2 = u(f(v17) * f(v4));
        v4 = u(f(v17) * f(v3));
        v3 = u(f(v16) * f(v11));
        v10 = u(f(v16) * f(v10));
        v3 = u(f(v4) * f(v15) + f(v3));
        v11 = u(f(v16) * f(v9));
        v3 = u(f(v2) * f(v12) + f(v3));
        v10 = u(f(v4) * f(v13) + f(v10));
        v9 = u(f(v3) * f(v3));
        v10 = u(f(v2) * f(v1) + f(v10));
        v11 = u(f(v4) * f(v14) + f(v11));
        v1 = u(f(v10) * f(v10) + f(v9));
        v11 = u(f(v2) * f(v0) + f(v11));
        v1 = u(f(v11) * f(v11) + f(v1));
        v9 = u(1.0 / sqrt(f(v1)));
        v2 = u(f(v9) * f(v11));
        v0 = u(f(v9) * f(v3));
        v3 = u(max(0.0, f(v2)));
        v3 = u(log2(f(v3)));
        v3 = u(f(0x41000000u) * f(v3));
        v3 = u(exp2(f(v3)));
        v4 = u(f(s16) * f(v0));
        v1 = u(f(v9) * f(v10));
        v3 = u(f(s42) * f(v3) + 1.0);
        v20 = u(1.0 - f(s0));
        v9 = u(f(s17) * f(v1) + f(v4));
        v3 = u(f(v5) * -f(v20) + f(v3));
        v9 = u(f(s18) * f(v2) + f(v9));
        v4 = u(-f(s1) * f(v5) + f(v3));
        v2 = u(f(v6) * -f(v9));
        v3 = u(f(s1) * f(v5) + f(v3));
        v3 = u(f(v3) - f(v4));
        v4 = u(0.5 * f(v2) + -f(v4));
        v4 = u(0.5 + f(v4));
        v3 = u(1.0 / f(v3));
        v4 = u(clamp(f(v3) * f(v4), 0.0, 1.0));
        v18 = s24;
        v19 = s25;
        v18 = u(f(s26) * f(v7) + f(v18));
        v19 = u(f(s27) * f(v8) + f(v19));
        v0 = u(f(s30) * f(v0) + f(v18));
        v1 = u(f(s30) * f(v1) + f(v19));
        v9 = u(max(f(0x3e4ccccdu), f(v2)));
        v2 = u(f(v4) * f(v4));
        v4 = u(f(v4) * f(v2));
        v2 = u(f(0x40400000u) * f(v2));
        v2 = u(-2.0 * f(v4) + f(v2));
        {
            float4 t_out = PfxSample(map2, SMP_LINEAR_REPEAT, float2(f(v0), f(v1)));
            v4 = u(t_out.x);
            v5 = u(t_out.y);
            v6 = u(t_out.z);
        }
        v10 = u(f(s31) * f(v2));
        {
            float4 t_out = PfxSample(map0, SMP_LINEAR_REPEAT, float2(f(v7), f(v8)));
            v0 = u(t_out.x);
            v1 = u(t_out.y);
            v2 = u(t_out.z);
            v3 = u(t_out.w);
        }
        v11 = u(f(s12) * f(v9));
        v8 = u(f(s13) * f(v9));
        v7 = u(f(s14) * f(v9));
        v12 = u(f(s29) * f(v4));
        v5 = u(f(s29) * f(v5));
        v4 = u(f(s29) * f(v6));
        v6 = u(f(0x3e991687u) * f(v12));
        v6 = u(f(v5) * f(0x3f1645a2u) + f(v6));
        v3 = u(f(s23) * f(v3));
        v2 = u(f(v2) * f(s22) + f(v4));
        v4 = u(f(v4) * f(0x3de978d5u) + f(v6));
        v12 = u(f(s20) * f(v0) + f(v12));
        v5 = u(f(s21) * f(v1) + f(v5));
        v3 = u(f(v9) * f(v4) + f(v3));
        v12 = u(f(s12) * f(v10) + f(v12));
        v5 = u(f(s13) * f(v10) + f(v5));
        v2 = u(f(s14) * f(v10) + f(v2));
        v3 = u(f(s15) * f(v10) + f(v3));
        v0 = u(f(v11) * f(v12));
        v1 = u(f(v8) * f(v5));
        v2 = u(f(v7) * f(v2));
        v3 = u(min(1.0, f(v3)));
        v0 = packHalf2x16(float2(f(v0), f(v1)));
        v1 = packHalf2x16(float2(f(v2), f(v3)));
    }
    exec_lo = s40;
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
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    return o;
}
