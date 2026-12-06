// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_surface.frag.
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
    bool front_facing : SV_IsFrontFace;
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
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s14 = 0u, s15 = 0u, s20 = 0u, s21 = 0u;
    uint s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u;
    uint s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u;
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
    v5 = pfx_front_facing ? 1u : 0u;
    m0 = s14;
    s14 = exec_lo;
    s15 = 0u;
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
        v2 = u(attr3.z);
    }
    {
        uint c_out = exec_lo != 0u && (f(v3) > f(v2)) ? 1u : 0u;
        s28 = c_out;
        s29 = 0u;
    }
    {
        uint m_out = ((s28 & 1u) & (exec_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = ((s14 & 1u) & (~(vcc_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        s14 = m_out;
        s15 = 0u;
    }
    if (!(scc == 0u)) {
        exec_lo = s14;
        scc = 1u;
        s20 = PfxWord(pixel_constants, uint(16));
        s21 = PfxWord(pixel_constants, uint(17));
        s22 = PfxWord(pixel_constants, uint(18));
        s23 = PfxWord(pixel_constants, uint(19));
        if (exec_lo != 0u) {
            v3 = u(attr0.x);
            v4 = s20;
        }
        s24 = PfxWord(pixel_constants, uint(8));
        s25 = PfxWord(pixel_constants, uint(9));
        s26 = PfxWord(pixel_constants, uint(10));
        s27 = PfxWord(pixel_constants, uint(11));
        if (exec_lo != 0u) {
            v2 = u(attr0.y);
            v7 = s21;
            v4 = u(f(s22) * f(v3) + f(v4));
            v3 = u(1.0 / f(s22));
            v4 = u(f(v3) * f(v4));
            v7 = u(f(s23) * f(v2) + f(v7));
            v2 = u(1.0 / f(s23));
            v7 = u(f(v2) * f(v7));
            v4 = u(-f(s20) * f(v3) + f(v4));
            v3 = s24;
            v6 = bfe_u(v6, 0x8u, 0x1u);
            v8 = s25;
            v3 = u(f(s26) * f(v4) + f(v3));
            v7 = u(-f(s21) * f(v2) + f(v7));
            v2 = (0x1u & v6) | (~0x1u & v3);
            v3 = u(f(s27) * f(v7) + f(v8));
            {
                float4 t_out = PfxSample(color_map, SMP_LINEAR_REPEAT, float2(f(v2), f(v3)));
                v10 = u(t_out.x);
                v11 = u(t_out.y);
                v12 = u(t_out.z);
                v13 = u(t_out.w);
            }
        }
        s32 = PfxWord(pixel_constants, uint(0));
        s33 = PfxWord(pixel_constants, uint(1));
        s34 = PfxWord(pixel_constants, uint(2));
        s35 = PfxWord(pixel_constants, uint(3));
        {
            uint c_out = exec_lo != 0u && (f(s35) > f(v13)) ? 1u : 0u;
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
            uint m_out = ((s14 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s14 = m_out;
            s15 = 0u;
        }
        if (!(scc == 0u)) {
            exec_lo = s14;
            scc = 1u;
            {
                uint m_out = ((s28 & 1u) & (exec_lo & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((s14 & 1u) & (~(vcc_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s14 = m_out;
                s15 = 0u;
            }
            if (!(scc == 0u)) {
                s20 = PfxWord(pixel_constants, uint(24));
                s21 = PfxWord(pixel_constants, uint(25));
                s22 = PfxWord(pixel_constants, uint(26));
                s23 = PfxWord(pixel_constants, uint(27));
                exec_lo = s14;
                scc = 1u;
                if (exec_lo != 0u) {
                    v2 = s21;
                    v3 = u(f(s23) * f(v7) + f(v2));
                    v2 = s20;
                    v2 = u(f(s22) * f(v4) + f(v2));
                    v2 = (0x1u & v6) | (~0x1u & v2);
                    {
                        float4 t_out = PfxSample(mask, SMP_LINEAR_REPEAT, float2(f(v2), f(v3)));
                        v6 = u(t_out.x);
                        v7 = u(t_out.y);
                        v8 = u(t_out.z);
                        v9 = u(t_out.w);
                    }
                    v2 = u(attr2.z);
                }
                {
                    uint c_out = exec_lo != 0u && (0x0u == v5) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v3 = u(attr2.y);
                    v4 = (vcc_lo & 1u) != 0u ? (v3 ^ 0x80000000u) : v3;
                    v5 = (vcc_lo & 1u) != 0u ? (v2 ^ 0x80000000u) : v2;
                    v2 = u(attr2.x);
                    v2 = (vcc_lo & 1u) != 0u ? (v2 ^ 0x80000000u) : v2;
                    v3 = u(f(s32) * f(v10));
                    v10 = u(f(v2) * f(v2));
                    v10 = u(f(v4) * f(v4) + f(v10));
                    v10 = u(f(v5) * f(v5) + f(v10));
                    v10 = u(1.0 / sqrt(f(v10)));
                    v2 = u(f(v10) * f(v2));
                    v4 = u(f(v10) * f(v4));
                    v5 = u(-f(v10) * f(v5));
                    v10 = u(f(v2) * f(v2));
                    v10 = u(f(v4) * f(v4) + f(v10));
                    v10 = u(max(f(0x358637bdu), f(v10)));
                    v5 = u(0.5 * f(v5) + 0.5);
                    v10 = u(1.0 / sqrt(f(v10)));
                    v5 = u(sqrt(abs(f(v5))));
                    v5 = u(f(v10) * f(v5));
                    v4 = u(f(v5) * f(v4));
                    v10 = u(attr2.w);
                }
                s8 = PfxWord(pixel_constants, uint(29));
                s9 = PfxWord(pixel_constants, uint(30));
                s10 = PfxWord(pixel_constants, uint(31));
                s11 = PfxWord(pixel_constants, uint(32));
                if (exec_lo != 0u) {
                    v2 = u(f(v5) * f(v2));
                    v5 = u(attr1.x);
                    v2 = packHalf2x16(float2(f(v2), f(v4)));
                    v4 = u(f(v3) * f(v5));
                }
                {
                    uint c_out = exec_lo != 0u && (0.5 <= f(v4)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v15 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
                    v14 = u(f(v10) * f(v4));
                    v15 = u(2.0 * f(v14) + f(v15));
                    v13 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
                    v14 = u(2.0 * f(v14));
                    v14 = u(f(v13) * f(v14) + f(v15));
                    v15 = u(mad(-f(v10), 2.0, 2.0));
                    v10 = u(1.0 - f(v10));
                    v10 = u(f(v10) * f(v4));
                    v15 = u(-2.0 * f(v10) + f(v15));
                    v14 = u(f(v15) * f(v13) + f(v14));
                    v14 = u(f(v5) * -f(v3) + f(v14));
                    v3 = u(attr1.y);
                    v5 = u(f(v3) * f(v11));
                    v3 = u(f(s33) * f(v5));
                    v11 = u(attr3.x);
                }
                {
                    uint c_out = exec_lo != 0u && (0.5 <= f(v3)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v4 = u(0.5 * f(v14) + f(v4));
                    v13 = u(f(v11) * f(v3));
                    v10 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
                    v14 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
                    v15 = u(2.0 * f(v13) + f(v14));
                    v13 = u(2.0 * f(v13));
                    v15 = u(f(v13) * f(v10) + f(v15));
                    v13 = u(mad(-f(v11), 2.0, 2.0));
                    v11 = u(1.0 - f(v11));
                    v11 = u(f(v11) * f(v3));
                    v13 = u(-2.0 * f(v11) + f(v13));
                    v15 = u(f(v13) * f(v10) + f(v15));
                    v15 = u(f(s33) * -f(v5) + f(v15));
                    v0 = u(attr1.z);
                    v5 = u(attr3.y);
                    v1 = u(f(v0) * f(v12));
                    v0 = u(f(s34) * f(v1));
                }
                {
                    uint c_out = exec_lo != 0u && (0.5 <= f(v0)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v10 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
                    v3 = u(0.5 * f(v15) + f(v3));
                    v3 = packHalf2x16(float2(f(v4), f(v3)));
                    v4 = u(f(v5) * f(v0));
                    v11 = u(2.0 * f(v4));
                    v10 = u(2.0 * f(v4) + f(v10));
                    v4 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
                    v10 = u(f(v11) * f(v4) + f(v10));
                    v11 = u(mad(-f(v5), 2.0, 2.0));
                    v5 = u(1.0 - f(v5));
                    v5 = u(f(v5) * f(v0));
                    v11 = u(-2.0 * f(v5) + f(v11));
                    v10 = u(f(v11) * f(v4) + f(v10));
                    v10 = u(f(s34) * -f(v1) + f(v10));
                    v1 = u(f(s8) * f(v6));
                    v5 = u(f(s9) * f(v7));
                    v4 = u(f(s10) * f(v8));
                    v6 = u(f(s11) * f(v9));
                    v0 = u(0.5 * f(v10) + f(v0));
                    v1 = packHalf2x16(float2(f(v1), f(v5)));
                    v4 = packHalf2x16(float2(f(v4), f(v6)));
                    v0 = packHalf2x16(float2(f(v0), 1.0));
                }
                exec_lo = s14;
                if (exec_lo == 0u) discard;
                color2 = float4(unpackHalf2x16(v1), unpackHalf2x16(v4));
                if (exec_lo == 0u) discard;
                color1 = float4(unpackHalf2x16(v2), unpackHalf2x16(0u));
                if (exec_lo == 0u) discard;
                color0 = float4(unpackHalf2x16(v3), unpackHalf2x16(v0));
                return;
            }
        }
    }
    exec_lo = 0u;
    if (exec_lo == 0u) discard;
    color2 = float4(unpackHalf2x16(0u), unpackHalf2x16(0u));
    return;
}

PfxPsOut main(PfxPsIn inp) {
    pfx_frag_coord = inp.position;
    pfx_frag_depth = inp.position.z;
    pfx_front_facing = inp.front_facing;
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
