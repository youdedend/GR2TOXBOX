// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/model_blur.frag.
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
    uint v16 = 0u, v17 = 0u, v18 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u;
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
    if (exec_lo != 0u) {
        v6 = 0x0u;
    }
    m0 = s14;
    s16 = PfxWord(draw_block, uint(64));
    s17 = PfxWord(draw_block, uint(65));
    s14 = exec_lo;
    s15 = 0u;
    if (exec_lo != 0u) {
        v10 = u(attr0.x);
        v11 = u(attr0.y);
        v12 = u(attr0.z);
        v13 = u(attr4.x);
        v14 = u(attr4.y);
        v15 = u(1.0 / f(s16));
        v9 = u(1.0 / f(s17));
        v7 = 0x0u;
        v8 = 0x0u;
    }
    vcc_lo = 0x0u;
    bool again_1 = false;
    do {
        again_1 = false;
        if (exec_lo != 0u) {
            v16 = u(float(vcc_lo));
            v5 = u(f(v10) * f(v16));
            v4 = u(f(v13) * f(v5) + f(v2));
            v4 = u(f(v15) * f(v4));
            v5 = u(-f(v14) * f(v5) + f(v3));
            v18 = u(f(v11) * f(v16));
            v5 = u(f(v9) * f(v5));
            v17 = u(f(v12) * f(v16));
        }
        {
            uint r_out = vcc_lo + 0x1u;
            scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0 ? 1u : 0u;
            vcc_lo = r_out;
        }
        if (exec_lo != 0u) {
            {
                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                v16 = u(t_out.x);
            }
            v4 = u(-f(v14) * f(v18) + f(v3));
            v18 = u(f(v13) * f(v18) + f(v2));
            v5 = u(f(v9) * f(v4));
            v4 = u(f(v15) * f(v18));
            {
                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                v18 = u(t_out.y);
            }
            v4 = u(f(v13) * f(v17) + f(v2));
            v5 = u(-f(v14) * f(v17) + f(v3));
            v4 = u(f(v15) * f(v4));
            v5 = u(f(v9) * f(v5));
            {
                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                v4 = u(t_out.z);
            }
        }
        scc = vcc_lo < 0xau ? 1u : 0u;
        if (exec_lo != 0u) {
            v8 = u(f(v16) + f(v8));
            v7 = u(f(v18) + f(v7));
            v6 = u(f(v4) + f(v6));
        }
        if (scc != 0u) { pc = 1; again_1 = true; }
    } while (again_1);
    if (exec_lo != 0u) {
        v4 = u(f(v2) * f(v15));
        v5 = u(f(v3) * f(v9));
        {
            float4 t_out = f(PfxWord(draw_block, uint(73))) == 0.0 ? float4(1.0, 1.0, 1.0, 1.0) : float4(1.0, 1.0, 1.0, 1.0) -
                PfxSampleLod(depth_texture, SMP_POINT_CLAMP, float2(f(v4), f(v5)), 0.0);
            v3 = u(t_out.x);
        }
    }
    s20 = PfxWord(draw_block, uint(68));
    s21 = PfxWord(draw_block, uint(69));
    s16 = PfxWord(draw_block, uint(84));
    s17 = PfxWord(draw_block, uint(85));
    s18 = PfxWord(draw_block, uint(86));
    s19 = PfxWord(draw_block, uint(87));
    if (exec_lo != 0u) {
        v5 = s20;
        v5 = u(f(s21) - f(v5));
        v9 = u(1.0 / f(v5));
        v5 = s21;
        v5 = u(f(s20) * -f(v5));
        v10 = u(f(v5) * f(v9));
        v12 = u(attr1.x);
        v4 = u(attr0.w);
    }
    vcc_hi = s_bfe_u(s18, 0xe0004u);
    scc = vcc_hi != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v11 = u(clamp(max(0.0, f(v4)), 0.0, 1.0));
    }
    scc = vcc_hi > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v4 = u(f(0x3dcccccdu) * f(v8));
        v5 = u(f(0x3dcccccdu) * f(v7));
        v6 = u(f(0x3dcccccdu) * f(v6));
        v3 = u(-f(s21) * f(v9) + f(v3));
        v3 = u(1.0 / f(v3));
        v12 = u(clamp(f(v10) * f(v3) + -f(v12), 0.0, 1.0));
        v3 = u(f(v11) * f(v12));
        v7 = v12;
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v2 = u(clamp(max(0.0, f(v3)), 0.0, 1.0));
        }
        vcc_lo = s_bfe_u(s18, 0x40012u);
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
            v0 = u(attr5.x);
        }
        {
            uint c_out = exec_lo != 0u && (vcc_hi > 0xffffffffu - v0) ? 1u : 0u;
            if (exec_lo != 0u) v0 = vcc_hi + v0;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v1 = v0 >> (0xbu & 31u);
            v1 = v1 << (0x6u & 31u);
            v1 = u(float(v1));
            v2 = u(clamp(max(0.0, f(v2)), 0.0, 1.0));
            v3 = 0x7ffu & v0;
            v0 = u(f(v2) * f(0x427c0000u) + f(v1));
            v2 = u(float(v3));
            v3 = 0x3a000000u;
        }
        vcc_hi = 0x39800000u;
        if (exec_lo != 0u) {
            v1 = 0x3a800000u;
        }
        vcc_lo = 0x3a000000u;
        if (exec_lo != 0u) {
            v1 = u(clamp(f(v1) * f(v0) + f(vcc_lo), 0.0, 1.0));
            v0 = u(clamp(f(v3) * f(v2) + f(vcc_hi), 0.0, 1.0));
            {
                float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0),
                    f(v1)), 0.0);
                v0 = u(t_out.x);
                v1 = u(t_out.y);
                v2 = u(t_out.z);
                v3 = u(t_out.w);
            }
            v4 = u(f(v0) * f(v4));
            v5 = u(f(v1) * f(v5));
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
            uint m_out = ((vcc_lo & 1u) & (s14 & 1u));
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
            if (exec_lo != 0u) {
                v1 = u(1.0 - f(s0));
                v2 = u(f(v4) * f(v0));
                v3 = u(f(v5) * f(v0));
                v4 = u(f(v6) * f(v0));
                v0 = u(clamp(f(v1) * f(v0), 0.0, 1.0));
                v1 = packHalf2x16(float2(f(v2), f(v3)));
                v0 = packHalf2x16(float2(f(v4), f(v0)));
            }
            if (exec_lo == 0u) discard;
            color0 = float4(unpackHalf2x16(v1), unpackHalf2x16(v0));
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
    attr5 = inp.loc10;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    return o;
}
