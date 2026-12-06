// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_gem.frag.
#include "common/pfx_common.hlsli"
cbuffer ParticleDrawPfxRoot : register(b1) {
    uint2 pfx_frame_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define pfx_frame_packet ArenaMake(pfx_frame_words.x, pfx_frame_words.y)
cbuffer ParticleDrawPassTextures : register(b2) {
    uint curve_texture;
    uint depth_texture;
    uint fog_texture;
    uint background_texture;
};
static float4 pfx_frag_coord;
static float pfx_frag_depth;
static bool pfx_front_facing;
static uint draw_index;
static float4 attr0;
static float4 attr1;
static float4 attr2;
static float4 attr3;
static float4 color0;
static float4 color1;
static float4 color2;
struct PfxPsIn {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
    float4 loc1 : TEXCOORD1;
    float4 loc2 : TEXCOORD2;
    float4 loc3 : TEXCOORD3;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
    float4 color1 : SV_Target1;
    float4 color2 : SV_Target2;
};
void PfxProgram() {
    ArenaRef draws_address = PfxLoadRef(pfx_frame_packet, 0u);
    ArenaRef particle_address = PfxLoadRef(pfx_frame_packet, 8u);
    ArenaRef emitter_address = PfxLoadRef(pfx_frame_packet, 16u);
    ArenaRef effect_address = PfxLoadRef(pfx_frame_packet, 24u);
    ArenaRef description_address = PfxLoadRef(pfx_frame_packet, 32u);
    ArenaRef material_address = PfxLoadRef(pfx_frame_packet, 40u);
    ArenaRef color_address = PfxLoadRef(pfx_frame_packet, 48u);
    ArenaRef light_address = PfxLoadRef(pfx_frame_packet, 56u);
    ArenaRef fog_address = PfxLoadRef(pfx_frame_packet, 64u);
    ArenaRef instance_address = PfxLoadRef(pfx_frame_packet, 72u);
    ArenaRef point_lights_address = PfxLoadRef(pfx_frame_packet, 80u);
    ArenaRef light_grid_address = PfxLoadRef(pfx_frame_packet, 88u);
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u;
    uint s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u;
    uint s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef draw_block = ArenaAdd(draws_address, draw_index * 1192u);
    ArenaRef pixel_constants = ArenaAdd(draws_address, draw_index * 1192u + 880u);
    uint color_map = PfxWord(draw_block, uint(292));
    uint normal_map = PfxWord(draw_block, uint(293));
    uint mask = PfxWord(draw_block, uint(294));
    uint layered_color = PfxWord(draw_block, uint(295));
    uint layered_normal = PfxWord(draw_block, uint(296));
    uint texture0 = PfxWord(draw_block, uint(88));
    uint texture1 = PfxWord(draw_block, uint(89));
    uint texture2 = PfxWord(draw_block, uint(90));
    uint texture3 = PfxWord(draw_block, uint(91));
    float2 target_size = float2(PfxTexSize(depth_texture));
    v2 = u(pfx_frag_coord.x * f(PfxWord(draw_block, uint(64))) / target_size.x);
    v3 = u(pfx_frag_coord.y * f(PfxWord(draw_block, uint(65))) / target_size.y);
    v4 = u(1.0 - pfx_frag_coord.z);
    m0 = s14;
    s32 = exec_lo;
    s33 = 0u;
    exec_lo = exec_lo;
    scc = 1u;
    if (exec_lo != 0u) {
        v2 = u(f(0x3d9df94au) * f(v2));
        v2 = u(f(v3) * f(0x3c118d6bu) + f(v2));
        v2 = u(f(v4) * f(v2));
        v3 = 0x43800000u;
        v2 = u(f(v3) * f(v2) + f(0x33d6bf95u));
        v3 = u(1.0 / f(v2));
        v3 = u(f(0x4ceb79a3u) * f(v3));
        v3 = u(frac(abs(f(v3))));
        v3 = u(f(v3) * abs(f(v2)));
        v3 = u(frac(f(v3)));
        v2 = u(attr3.x);
    }
    {
        uint c_out = exec_lo != 0u && (f(v3) > f(v2)) ? 1u : 0u;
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
        if (exec_lo != 0u) {
            v2 = u(attr0.w);
        }
        {
            uint c_out = exec_lo != 0u && (0.0 < f(v2)) ? 1u : 0u;
            s14 = c_out;
            s15 = 0u;
        }
        {
            uint c_out = exec_lo != 0u && (0.0 > f(v2)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v5 = bfe_u(v5, 0x8u, 0x1u);
            v2 = u(attr2.z);
            v4 = (s14 & 1u) != 0u ? 0x1u : 0x0u;
            v7 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
            v2 = (0x1u & v5) | (~0x1u & v2);
            v3 = u(attr2.w);
        }
        {
            uint c_out = exec_lo != 0u && (v7 > v4) ? 1u : 0u;
            if (exec_lo != 0u) v4 = v4 - v7;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v9 = u(attr0.x);
            v10 = u(f(v9) * f(v9));
            v8 = u(attr0.y);
            v7 = u(attr0.z);
            v10 = u(f(v8) * f(v8) + f(v10));
            v10 = u(f(v7) * f(v7) + f(v10));
            v13 = u(1.0 / sqrt(f(v10)));
            v6 = u(attr1.x);
            v12 = u(attr1.y);
            v11 = u(attr1.z);
            v10 = u(f(v9) * f(v13));
            v9 = u(f(v7) * f(v13));
            v8 = u(f(v8) * f(v13));
            v13 = u(f(v6) * f(v6));
            v13 = u(f(v12) * f(v12) + f(v13));
            v13 = u(f(v11) * f(v11) + f(v13));
            v13 = u(1.0 / sqrt(f(v13)));
            v12 = u(f(v12) * f(v13));
            v14 = u(f(v12) * f(v9));
            v11 = u(f(v11) * f(v13));
            v7 = u(float(int(v4)));
            {
                float4 t_out = normal_map == 0u ? float4(0.50196, 0.50196, 1.0, 1.0) :
                    PfxSample(normal_map, SMP_LINEAR_REPEAT, float2(f(v2), f(v3)));
                v2 = u(t_out.x);
                v3 = u(t_out.y);
                v4 = u(t_out.z);
            }
        }
        s12 = PfxWord(pixel_constants, uint(0));
        s13 = PfxWord(pixel_constants, uint(1));
        s14 = PfxWord(pixel_constants, uint(2));
        s15 = PfxWord(pixel_constants, uint(3));
        s16 = PfxWord(pixel_constants, uint(4));
        s17 = PfxWord(pixel_constants, uint(5));
        s18 = PfxWord(pixel_constants, uint(6));
        s19 = PfxWord(pixel_constants, uint(7));
        s20 = PfxWord(pixel_constants, uint(8));
        s21 = PfxWord(pixel_constants, uint(9));
        s22 = PfxWord(pixel_constants, uint(10));
        s23 = PfxWord(pixel_constants, uint(11));
        s24 = PfxWord(pixel_constants, uint(12));
        s25 = PfxWord(pixel_constants, uint(13));
        s26 = PfxWord(pixel_constants, uint(14));
        s27 = PfxWord(pixel_constants, uint(15));
        if (exec_lo != 0u) {
            v18 = u(f(v6) * f(v13));
            v13 = u(f(v11) * f(v10));
            v14 = u(f(v8) * -f(v11) + f(v14));
            v21 = u(f(v14) * f(v7));
            v14 = u(f(v18) * f(v8));
            v13 = u(f(v9) * -f(v18) + f(v13));
            v19 = u(f(v13) * f(v7));
            v14 = u(f(v10) * -f(v12) + f(v14));
            v20 = u(f(v14) * f(v7));
            v6 = u(attr1.w);
            v7 = u(attr2.x);
            v0 = u(attr2.y);
            v1 = u(f(v6) * f(v6));
            v1 = u(f(v7) * f(v7) + f(v1));
            v1 = u(f(v0) * f(v0) + f(v1));
            v1 = u(1.0 / sqrt(f(v1)));
            v16 = u(f(v6) * f(v1));
            v15 = u(f(v7) * f(v1));
        }
        s28 = PfxWord(pixel_constants, uint(16));
        s29 = PfxWord(pixel_constants, uint(17));
        s30 = PfxWord(pixel_constants, uint(18));
        s31 = PfxWord(pixel_constants, uint(19));
        if (exec_lo != 0u) {
            v17 = u(f(v0) * f(v1));
            v14 = u(f(s31) * f(s31));
            v13 = u(f(s31) * f(v17));
            v1 = u(f(s31) * f(v16));
            v0 = u(f(s31) * f(v15));
            v6 = s28;
            v7 = s30;
            v6 = packHalf2x16(float2(f(s27), f(v6)));
            v7 = packHalf2x16(float2(f(s29), f(v7)));
            v2 = u(2.0 * f(v2) + -1.0);
            v2 = u(f(s26) * f(v2));
            v22 = u(2.0 * f(v3) + -1.0);
            v3 = u(f(v2) * f(v2));
            v22 = u(f(s26) * f(v22));
            v3 = u(f(v22) * f(v22) + f(v3));
            v3 = u(f(v4) * f(v4) + f(v3));
            v23 = u(1.0 / sqrt(f(v3)));
            v3 = u(f(v23) * f(v2));
            v22 = u(f(v23) * f(v22));
            v2 = u(f(v23) * f(v4));
            v4 = u(f(v3) * f(v10));
            v8 = u(f(v3) * f(v8));
            v4 = u(f(v22) * f(v21) + f(v4));
            v10 = u(f(v19) * f(v22) + f(v8));
            v3 = u(f(v3) * f(v9));
            v4 = u(f(v2) * f(v18) + f(v4));
            v8 = u(f(v4) * f(v4));
            v10 = u(f(v2) * f(v12) + f(v10));
            v3 = u(f(v22) * f(v20) + f(v3));
            v2 = u(f(v11) * f(v2) + f(v3));
            v8 = u(f(v10) * f(v10) + f(v8));
            v8 = u(f(v2) * f(v2) + f(v8));
            v9 = u(1.0 / sqrt(f(v8)));
            v4 = u(f(v9) * f(v4));
            v8 = u(f(v9) * f(v10));
            v3 = u(f(v16) * f(v4));
            v2 = u(f(v9) * f(v2));
            v3 = u(f(v8) * f(v15) + f(v3));
            v3 = u(f(v2) * f(v17) + f(v3));
            v9 = u(f(v3) * f(v3));
            v14 = u(f(v14) * -f(v9) + f(v14));
            v10 = u(1.0 - f(v14));
            v11 = u(sqrt(abs(f(v10))));
            v11 = u(f(s31) * -f(v3) + -f(v11));
        }
        {
            uint c_out = exec_lo != 0u && (1.0 > f(v14)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v10 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
            v13 = u(f(v2) * f(v11) + f(v13));
            v10 = u(f(v10) * f(v13));
            v10 = u(1.0 / f(v10));
            v1 = u(f(v4) * f(v11) + f(v1));
            v0 = u(f(v8) * f(v11) + f(v0));
            v11 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
            v3 = u(f(v10) * f(v11));
            v9 = u(-0.5 * f(v2) + 0.5);
            v2 = u(f(s20) * f(v10));
            v2 = u(f(v2) * f(v11));
            v1 = u((f(v2) * f(v1) + f(s22)) * 0.5);
            v2 = u(f(s21) * f(v3));
            v0 = u(f(v2) * f(v0) + f(s23));
            v1 = u(f(s24) * f(v1) + 0.5);
            v2 = u(f(s25) * f(v0));
            v0 = (0x1u & v5) | (~0x1u & v1);
            v1 = u(-0.5 * f(v2) + 0.5);
            {
                float4 t_out = PfxSample(color_map, SMP_LINEAR_REPEAT, float2(f(v0), f(v1)));
                v0 = u(t_out.x);
                v1 = u(t_out.y);
                v2 = u(t_out.z);
                v3 = u(t_out.w);
            }
            v5 = u(f(v4) * f(v4));
            v5 = u(f(v8) * f(v8) + f(v5));
            v5 = u(max(f(0x358637bdu), f(v5)));
            v5 = u(1.0 / sqrt(f(v5)));
            v9 = u(sqrt(abs(f(v9))));
            v5 = u(f(v5) * f(v9));
            v4 = u(f(v5) * f(v4));
            v5 = u(f(v5) * f(v8));
            v4 = packHalf2x16(float2(f(v4), f(v5)));
            v5 = u(f(s12) * f(v0));
            v0 = u(f(s13) * f(v1));
            v2 = u(f(s14) * f(v2));
            v1 = u(f(v5) * f(v3) + f(s16));
            v0 = u(f(v0) * f(v3) + f(s17));
            v2 = u(f(v2) * f(v3) + f(s18));
            v1 = u(-f(s16) * f(v3) + f(v1));
            v0 = u(-f(s17) * f(v3) + f(v0));
            v2 = u(-f(s18) * f(v3) + f(v2));
            v0 = packHalf2x16(float2(f(v1), f(v0)));
            v2 = packHalf2x16(float2(f(v2), 1.0));
        }
        exec_lo = s32;
        if (exec_lo == 0u) discard;
        color2 = float4(unpackHalf2x16(v6), unpackHalf2x16(v7));
        if (exec_lo == 0u) discard;
        color1 = float4(unpackHalf2x16(v4), unpackHalf2x16(0u));
        if (exec_lo == 0u) discard;
        color0 = float4(unpackHalf2x16(v0), unpackHalf2x16(v2));
        return;
    }
    exec_lo = 0u;
    if (exec_lo == 0u) discard;
    color2 = float4(unpackHalf2x16(0u), unpackHalf2x16(0u));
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
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    color1 = float4(0.0, 0.0, 0.0, 0.0);
    color2 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    o.color1 = color1;
    o.color2 = color2;
    return o;
}
