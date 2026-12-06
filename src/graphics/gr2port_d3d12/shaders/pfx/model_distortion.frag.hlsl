// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/model_distortion.frag.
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
static float4 attr4;
static float4 attr5;
static float4 attr6;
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
    float4 loc9 : TEXCOORD9;
    nointerpolation float4 loc10 : TEXCOORD10;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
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
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u;
    uint s22 = 0u, s23 = 0u, s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef draw_block = ArenaAdd(draws_address, draw_index * 1192u);
    uint texture0 = PfxWord(draw_block, uint(88));
    uint texture1 = PfxWord(draw_block, uint(89));
    uint texture2 = PfxWord(draw_block, uint(90));
    uint texture3 = PfxWord(draw_block, uint(91));
    float2 target_size = float2(PfxTexSize(depth_texture));
    v2 = u(pfx_frag_coord.x * f(PfxWord(draw_block, uint(64))) / target_size.x);
    v3 = u(pfx_frag_coord.y * f(PfxWord(draw_block, uint(65))) / target_size.y);
    m0 = s14;
    s32 = PfxWord(draw_block, uint(84));
    s33 = PfxWord(draw_block, uint(85));
    s34 = PfxWord(draw_block, uint(86));
    s35 = PfxWord(draw_block, uint(87));
    s14 = exec_lo;
    s15 = 0u;
    exec_lo = exec_lo;
    scc = 1u;
    vcc_lo = s_bfe_u(s34, 0x10003u);
    scc = vcc_lo != 0u ? 1u : 0u;
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v5 = u(attr2.x);
        v7 = u(attr2.y);
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v4 = bfe_u(v4, 0x8u, 0x1u);
            v6 = (0x1u & v4) | (~0x1u & v5);
            v5 = 0x0u;
            {
                float4 t_out = PfxSampleBias(texture0, SMP_LINEAR_REPEAT, float2(f(v6), f(v7)), f(v5));
                v7 = u(t_out.x);
            }
            v4 = 0x3f800000u;
            v5 = 0x3f800000u;
            v6 = 0x3f800000u;
        }
    } else {
        if (exec_lo != 0u) {
            v4 = bfe_u(v4, 0x8u, 0x1u);
            v5 = (0x1u & v4) | (~0x1u & v5);
            v4 = 0x0u;
            v6 = v7;
            {
                float4 t_out = PfxSampleBias(texture0, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), f(v4));
                v4 = u(t_out.x);
                v5 = u(t_out.y);
                v6 = u(t_out.z);
                v7 = u(t_out.w);
            }
        }
    }
    if (exec_lo != 0u) {
        v8 = u(2.0 * f(v4) + -1.0);
        v4 = u(2.0 * f(v5) + -1.0);
        v5 = u(2.0 * f(v7) + -1.0);
        v7 = u(2.0 * f(v6) + -1.0);
        v6 = u(f(v8) * f(v8));
        v6 = u(f(v4) * f(v4) + f(v6));
        v6 = u(f(v7) * f(v7) + f(v6));
        v6 = u(f(v5) * f(v5) + f(v6));
        v13 = u(1.0 / sqrt(f(v6)));
        v12 = u(attr0.x);
        v6 = u(f(v13) * f(v8));
        v16 = u(f(0x41200000u) * f(v12));
        v9 = u(attr5.x);
        v20 = u(f(v6) * f(v16));
        v10 = u(attr5.y);
        v17 = u(f(v13) * f(v4));
        v4 = u(attr0.z);
        v18 = u(f(0x41200000u) * f(v4));
        v5 = u(attr4.x);
        v11 = u(attr5.z);
        v15 = u(f(v13) * f(v7));
        v7 = u(attr4.z);
        v13 = u(f(v7) * f(v9));
    }
    s16 = PfxWord(draw_block, uint(64));
    s17 = PfxWord(draw_block, uint(65));
    s18 = PfxWord(draw_block, uint(66));
    s19 = PfxWord(draw_block, uint(67));
    s20 = PfxWord(draw_block, uint(68));
    s21 = PfxWord(draw_block, uint(69));
    s22 = PfxWord(draw_block, uint(70));
    s23 = PfxWord(draw_block, uint(71));
    if (exec_lo != 0u) {
        v14 = u(f(v17) * f(v18));
        v4 = u(attr0.y);
        v13 = u(f(v11) * -f(v5) + f(v13));
        v8 = u(attr4.y);
        v4 = u(f(0x41200000u) * f(v4));
        v19 = u(f(v6) * f(v4));
        v21 = u(f(v8) * f(v11));
        v12 = u(f(v17) * f(v4));
        v4 = u(f(v15) * f(v4));
        v11 = u(f(v9) * f(v19) + f(v2));
        v19 = u(f(v10) * f(v19));
        v21 = u(f(v10) * -f(v7) + f(v21));
        v7 = u(1.0 / f(s16));
        v19 = u(f(v12) * f(v13) + f(v19));
        v19 = u(f(v4) * f(v8) + f(v19));
        v11 = u(f(v12) * f(v21) + f(v11));
        v11 = u(f(v4) * f(v5) + f(v11));
        v12 = u(f(v3) - f(v19));
        v19 = u(f(v17) * f(v16));
        v17 = u(f(v15) * f(v18));
        v18 = u(f(v6) * f(v18));
        v6 = u(f(v2) * f(v7));
        v15 = u(f(v15) * f(v16));
        v16 = u(f(v10) * f(v20));
        v22 = u(f(v13) * f(v19) + f(v16));
        v22 = u(f(v15) * f(v8) + f(v22));
        v4 = u(f(v7) * f(v11));
        v11 = u(f(v9) * f(v20) + f(v2));
        v20 = u(f(v9) * f(v18) + f(v2));
        v2 = u(f(v10) * f(v18));
        v16 = u(f(v13) * f(v14) + f(v2));
        v16 = u(f(v17) * f(v8) + f(v16));
        v13 = u(1.0 / f(s17));
        v11 = u(f(v19) * f(v21) + f(v11));
        v20 = u(f(v14) * f(v21) + f(v20));
        v9 = u(f(v5) * f(v15) + f(v11));
        v20 = u(f(v17) * f(v5) + f(v20));
        v5 = u(f(v3) - f(v22));
        v8 = u(f(v7) * f(v9));
        v9 = u(f(v13) * f(v5));
        v10 = u(f(v7) * f(v20));
        v7 = u(f(v3) - f(v16));
        v11 = u(f(v13) * f(v7));
        v7 = s20;
        v7 = u(f(s21) - f(v7));
        v5 = u(f(v13) * f(v12));
        v14 = u(1.0 / f(v7));
        v7 = u(f(v3) * f(v13));
        {
            float4 t_out = f(PfxWord(draw_block, uint(73))) == 0.0 ? float4(1.0, 1.0, 1.0, 1.0) : float4(1.0, 1.0, 1.0, 1.0) -
                PfxSampleLod(depth_texture, SMP_POINT_CLAMP, float2(f(v6), f(v7)), 0.0);
            v3 = u(t_out.x);
        }
        v2 = s21;
        {
            float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v10),
                f(v11)), 0.0);
            v6 = u(t_out.z);
        }
        {
            float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v4),
                f(v5)), 0.0);
            v4 = u(t_out.y);
        }
        {
            float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v8),
                f(v9)), 0.0);
            v5 = u(t_out.x);
        }
        v2 = u(f(s20) * -f(v2));
        v2 = u(f(v2) * f(v14));
        v12 = u(attr1.x);
        v7 = u(attr0.w);
    }
    vcc_hi = s_bfe_u(s34, 0xe0004u);
    scc = vcc_hi != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v7 = u(clamp(max(0.0, f(v7)), 0.0, 1.0));
    }
    scc = vcc_hi > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v3 = u(-f(s21) * f(v14) + f(v3));
        v3 = u(1.0 / f(v3));
        v12 = u(clamp(f(v2) * f(v3) + -f(v12), 0.0, 1.0));
        v3 = u(f(v7) * f(v12));
        v7 = v12;
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v2 = u(clamp(max(0.0, f(v3)), 0.0, 1.0));
        }
        vcc_lo = s_bfe_u(s34, 0x40012u);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
            v7 = v12;
            v8 = 0x3f800000u;
        }
        if (!(scc == 0u)) {
            scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v2 = v12;
                }
                scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v7 = 0x3f800000u;
                    v8 = v3;
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v2 = 0x0u;
                    }
                    scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v7 = v12;
                    }
                    if (!(scc != 0u)) {
                        if (exec_lo != 0u) {
                            v0 = u(attr3.z);
                        }
                        vcc_lo = 0x3a83126fu;
                        if (exec_lo != 0u) {
                            v2 = u(clamp(f(vcc_lo) * f(v0), 0.0, 1.0));
                        }
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v2 = u(attr2.z);
                    v2 = u(f(v2) * f(v2));
                    v0 = u(attr2.w);
                    v2 = u(f(v0) * f(v0) + f(v2));
                    v2 = u(clamp(sqrt(f(v2)), 0.0, 1.0));
                    v8 = v3;
                }
            }
        }
        if (exec_lo != 0u) {
            v0 = u(attr6.x);
        }
        {
            uint c_out = exec_lo != 0u && (vcc_hi > 0xffffffffu - v0) ? 1u : 0u;
            if (exec_lo != 0u) v1 = vcc_hi + v0;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v0 = v1 >> (0xbu & 31u);
            v0 = v0 << (0x6u & 31u);
            v1 = 0x7ffu & v1;
            v0 = u(float(v0));
            v2 = u(clamp(max(0.0, f(v2)), 0.0, 1.0));
            v1 = u(float(v1));
        }
        vcc_lo = 0x39800000u;
        if (exec_lo != 0u) {
            v2 = u(f(v2) * f(0x427c0000u) + f(v0));
            v0 = 0x3a000000u;
            v0 = u(clamp(f(v0) * f(v1) + f(vcc_lo), 0.0, 1.0));
            v1 = 0x3a800000u;
        }
        vcc_lo = 0x3a000000u;
        if (exec_lo != 0u) {
            v1 = u(clamp(f(v1) * f(v2) + f(vcc_lo), 0.0, 1.0));
            {
                float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0),
                    f(v1)), 0.0);
                v0 = u(t_out.x);
                v1 = u(t_out.y);
                v2 = u(t_out.z);
                v3 = u(t_out.w);
            }
            v5 = u(f(v5) * f(v0));
            v4 = u(f(v1) * f(v4));
            v6 = u(f(v2) * f(v6));
            v3 = u(f(v8) * f(v3));
        }
    }
    if (exec_lo != 0u) {
        v0 = u(f(v7) * f(v3));
    }
    vcc_lo = 0x34000000u;
    {
        uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v0)) ? 1u : 0u;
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
        s0 = PfxWord(draw_block, uint(72));
        s1 = PfxWord(draw_block, uint(73));
        s2 = PfxWord(draw_block, uint(74));
        s3 = PfxWord(draw_block, uint(75));
        s4 = PfxWord(draw_block, uint(76));
        s5 = PfxWord(draw_block, uint(77));
        s6 = PfxWord(draw_block, uint(78));
        s7 = PfxWord(draw_block, uint(79));
        vcc_lo = 0x34000000u;
        if (exec_lo != 0u) {
            v0 = u(f(s7) * f(v0));
        }
        {
            uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v0)) ? 1u : 0u;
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
            if (exec_lo != 0u) {
                v3 = u(f(v5) * f(v0));
                v1 = u(1.0 - f(s0));
                v2 = u(f(v4) * f(v0));
                v2 = packHalf2x16(float2(f(v3), f(v2)));
                v3 = u(f(v6) * f(v0));
                v0 = u(clamp(f(v1) * f(v0), 0.0, 1.0));
                v0 = packHalf2x16(float2(f(v3), f(v0)));
            }
            exec_lo = s14;
            if (exec_lo == 0u) discard;
            color0 = float4(unpackHalf2x16(v2), unpackHalf2x16(v0));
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
    attr4 = inp.loc6;
    attr5 = inp.loc7;
    attr6 = inp.loc10;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    return o;
}
