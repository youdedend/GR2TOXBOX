// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/model_distortion_soft.frag.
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
static const uint table_e94[16] = {
    0x0u, 0x41000000u, 0x40000000u, 0x41200000u, 0x41400000u, 0x40800000u,
    0x41600000u, 0x40c00000u, 0x40400000u, 0x41300000u, 0x3f800000u, 0x41100000u,
    0x41700000u, 0x40e00000u, 0x41500000u, 0x40a00000u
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
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint v32 = 0u, v33 = 0u, v34 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s14 = 0u, s15 = 0u;
    uint s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u;
    uint s24 = 0u, s25 = 0u, s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef material = material_address;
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
    if (exec_lo != 0u) {
        v5 = u(attr6.y);
        v5 = abs_diff(s35, 0x0u) + v5;
        {
            uint b_at = (v5 * 560u + 528u) >> 2;
            v5 = PfxWord(material, uint(b_at + 0u));
        }
        v6 = u(attr6.z);
        v28 = u(attr2.x);
        v19 = u(attr2.y);
        v22 = abs_diff(v5, 0x0u) + v6;
        {
            uint b_at = (v22 * 560u + 16u) >> 2;
            v9 = PfxWord(material, uint(b_at + 0u));
            v10 = PfxWord(material, uint(b_at + 1u));
            v11 = PfxWord(material, uint(b_at + 2u));
            v12 = PfxWord(material, uint(b_at + 3u));
        }
        {
            uint b_at = (v22 * 560u + 48u) >> 2;
            v5 = PfxWord(material, uint(b_at + 0u));
            v6 = PfxWord(material, uint(b_at + 1u));
            v7 = PfxWord(material, uint(b_at + 2u));
            v8 = PfxWord(material, uint(b_at + 3u));
        }
        {
            uint b_at = (v22 * 560u) >> 2;
            v20 = PfxWord(material, uint(b_at + 0u));
            v21 = PfxWord(material, uint(b_at + 1u));
        }
    }
    vcc_lo = s_bfe_u(s34, 0x10003u);
    scc = vcc_lo != 0u ? 1u : 0u;
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v4 = bfe_u(v4, 0x8u, 0x1u);
            v18 = (0x1u & v4) | (~0x1u & v28);
            v17 = 0x0u;
            {
                float4 t_out = PfxSampleBias(texture0, SMP_LINEAR_REPEAT, float2(f(v18), f(v19)), f(v17));
                v16 = u(t_out.x);
            }
            v13 = 0x3f800000u;
            v14 = 0x3f800000u;
            v15 = 0x3f800000u;
        }
    } else {
        if (exec_lo != 0u) {
            v4 = bfe_u(v4, 0x8u, 0x1u);
            v14 = (0x1u & v4) | (~0x1u & v28);
            v13 = 0x0u;
            v15 = v19;
            {
                float4 t_out = PfxSampleBias(texture0, SMP_LINEAR_REPEAT, float2(f(v14), f(v15)), f(v13));
                v13 = u(t_out.x);
                v14 = u(t_out.y);
                v15 = u(t_out.z);
                v16 = u(t_out.w);
            }
        }
    }
    if (exec_lo != 0u) {
        v4 = u(2.0 * f(v13) + -1.0);
        v14 = u(2.0 * f(v14) + -1.0);
        v13 = u(2.0 * f(v15) + -1.0);
        v15 = u(2.0 * f(v16) + -1.0);
        v16 = u(f(v4) * f(v4));
        v16 = u(f(v14) * f(v14) + f(v16));
        v16 = u(f(v13) * f(v13) + f(v16));
        v16 = u(f(v15) * f(v15) + f(v16));
        v15 = u(attr0.x);
        v18 = u(1.0 / sqrt(f(v16)));
        v29 = u(f(v18) * f(v4));
        v24 = u(attr5.z);
        v27 = u(attr5.y);
        v17 = u(f(v18) * f(v14));
        v23 = u(attr4.z);
        v16 = u(attr5.x);
        v4 = u(attr4.x);
        v14 = u(f(v18) * f(v13));
        v13 = u(attr4.y);
        v18 = u(f(v23) * f(v16));
        v18 = u(f(v24) * -f(v4) + f(v18));
        v24 = u(f(v13) * f(v24));
        v24 = u(f(v27) * -f(v23) + f(v24));
        v25 = u(f(0x41200000u) * f(v15));
        v15 = u(attr0.z);
        v15 = u(f(0x41200000u) * f(v15));
        v31 = u(f(v29) * f(v15));
        v26 = u(f(v17) * f(v15));
        v30 = u(f(v16) * f(v31) + f(v2));
        v30 = u(f(v26) * f(v24) + f(v30));
        v31 = u(f(v27) * f(v31));
        v32 = u(f(v18) * f(v26) + f(v31));
        v15 = u(f(v14) * f(v15));
        v31 = u(f(v29) * f(v25));
        v32 = u(f(v15) * f(v13) + f(v32));
        v26 = u(f(v3) - f(v32));
        v32 = u(f(v27) * f(v31));
        v15 = u(f(v4) * f(v15) + f(v30));
        v30 = u(attr0.y);
        v30 = u(f(0x41200000u) * f(v30));
        v33 = u(f(v29) * f(v30));
        v34 = u(f(v27) * f(v33));
        v27 = u(f(v16) * f(v31) + f(v2));
        v31 = u(f(v17) * f(v25));
        v17 = u(f(v17) * f(v30));
        v29 = u(f(v18) * f(v31) + f(v32));
        v25 = u(f(v14) * f(v25));
        v14 = u(f(v14) * f(v30));
        v16 = u(f(v16) * f(v33) + f(v2));
        v34 = u(f(v17) * f(v18) + f(v34));
        v30 = u(f(v24) * f(v17) + f(v16));
        v29 = u(f(v25) * f(v13) + f(v29));
        v27 = u(f(v31) * f(v24) + f(v27));
        v34 = u(f(v14) * f(v13) + f(v34));
        v17 = u(f(v3) - f(v29));
        v18 = u(f(v3) - f(v34));
        v27 = u(f(v25) * f(v4) + f(v27));
        v30 = u(f(v14) * f(v4) + f(v30));
    }
    s32 = PfxWord(draw_block, uint(72));
    s33 = PfxWord(draw_block, uint(73));
    s16 = PfxWord(draw_block, uint(64));
    s17 = PfxWord(draw_block, uint(65));
    s18 = PfxWord(draw_block, uint(66));
    s19 = PfxWord(draw_block, uint(67));
    s20 = PfxWord(draw_block, uint(68));
    s21 = PfxWord(draw_block, uint(69));
    s22 = PfxWord(draw_block, uint(70));
    s23 = PfxWord(draw_block, uint(71));
    if (exec_lo != 0u) {
        v4 = u(attr0.w);
        v24 = u(1.0 / f(s17));
        v25 = u(1.0 / f(s16));
        v14 = u(f(v24) * f(v17));
        v13 = u(f(v25) * f(v27));
        v16 = u(f(v24) * f(v26));
        v15 = u(f(v25) * f(v15));
        v18 = u(f(v24) * f(v18));
        v17 = u(f(v25) * f(v30));
        {
            float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v15),
                f(v16)), 0.0);
            v15 = u(t_out.z);
        }
        {
            float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v17),
                f(v18)), 0.0);
            v16 = u(t_out.y);
        }
        {
            float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v13),
                f(v14)), 0.0);
            v17 = u(t_out.x);
        }
    }
    {
        uint c_out = exec_lo != 0u && (f(s33) > 0.0) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v27 = u(clamp(max(0.0, f(v4)), 0.0, 1.0));
        v4 = u(attr4.w);
        v18 = u(attr6.x);
        v26 = 0x3f800000u;
    }
    if (!((vcc_lo & 1u) == 0u)) {
        vcc_hi = 0x34000000u;
        if (exec_lo != 0u) {
            {
                uint b_at = (v22 * 560u + 32u) >> 2;
                v14 = PfxWord(material, uint(b_at + 0u));
            }
            {
                uint b_at = (v22 * 560u + 488u) >> 2;
                v13 = PfxWord(material, uint(b_at + 0u));
            }
        }
        vcc_lo = 0x3e99999au;
        if (exec_lo != 0u) {
            v26 = vcc_lo;
        }
        {
            uint c_out = exec_lo != 0u && (f(vcc_hi) > f(v14)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v26 = (vcc_lo & 1u) != 0u ? v26 : v14;
        }
        {
            uint c_out = exec_lo != 0u && (0x0u != v13) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s16 = s_old;
            s17 = 0u;
        }
        if (!(exec_lo == 0u)) {
            {
                uint c_out = exec_lo != 0u && (v13 > 0xffffffffu - v18) ? 1u : 0u;
                if (exec_lo != 0u) v14 = v13 + v18;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v13 = v14 >> (0xbu & 31u);
                v14 = 0x7ffu & v14;
                v13 = v13 << (0x6u & 31u);
                v26 = u(float(v14));
                v14 = u(float(v13));
            }
            vcc_lo = 0x39800000u;
            if (exec_lo != 0u) {
                v13 = 0x3a000000u;
                v13 = u(clamp(f(v13) * f(v26) + f(vcc_lo), 0.0, 1.0));
                v26 = u(clamp(max(0.0, f(v4)), 0.0, 1.0));
                v14 = u(f(v26) * f(0x427c0000u) + f(v14));
                v26 = 0x3a800000u;
            }
            vcc_lo = 0x3a000000u;
            if (exec_lo != 0u) {
                v14 = u(clamp(f(v26) * f(v14) + f(vcc_lo), 0.0, 1.0));
                {
                    float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v13), f(v14)), 0.0);
                    v26 = u(t_out.x);
                }
            }
        }
        exec_lo = s16;
    }
    if (exec_lo != 0u) {
        {
            uint b_at = (v22 * 560u + 480u) >> 2;
            v13 = PfxWord(material, uint(b_at + 0u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (0x0u < v13) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint s_in = (vcc_lo & 1u);
        uint s_old = exec_lo;
        exec_lo = (s_in & exec_lo);
        scc = exec_lo != 0u ? 1u : 0u;
        s16 = s_old;
        s17 = 0u;
    }
    if (!(exec_lo == 0u)) {
        {
            uint c_out = exec_lo != 0u && (v13 > 0xffffffffu - v18) ? 1u : 0u;
            if (exec_lo != 0u) v14 = v13 + v18;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v13 = v14 >> (0xbu & 31u);
            v14 = 0x7ffu & v14;
            v13 = v13 << (0x6u & 31u);
            v20 = u(float(v14));
            v14 = u(float(v13));
        }
        vcc_lo = 0x39800000u;
        if (exec_lo != 0u) {
            v13 = 0x3a000000u;
            v13 = u(clamp(f(v13) * f(v20) + f(vcc_lo), 0.0, 1.0));
            v20 = u(clamp(max(0.0, f(v4)), 0.0, 1.0));
            v14 = u(f(v20) * f(0x427c0000u) + f(v14));
            v20 = 0x3a800000u;
        }
        vcc_lo = 0x3a000000u;
        if (exec_lo != 0u) {
            v14 = u(clamp(f(v20) * f(v14) + f(vcc_lo), 0.0, 1.0));
            {
                float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v13),
                    f(v14)), 0.0);
                v20 = u(t_out.x);
                v21 = u(t_out.y);
            }
        }
    }
    exec_lo = s16;
    vcc_lo = 0x34000000u;
    if (exec_lo != 0u) {
        {
            uint b_at = (v22 * 560u + 484u) >> 2;
            v14 = PfxWord(material, uint(b_at + 0u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v20)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v13 = u(f(0x3c23d70au) * f(v20));
        v13 = (vcc_lo & 1u) != 0u ? 0xbf800000u : v13;
    }
    {
        uint c_out = exec_lo != 0u && (0x0u < v14) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint s_in = (vcc_lo & 1u);
        uint s_old = exec_lo;
        exec_lo = (s_in & exec_lo);
        scc = exec_lo != 0u ? 1u : 0u;
        s16 = s_old;
        s17 = 0u;
    }
    if (!(exec_lo == 0u)) {
        {
            uint c_out = exec_lo != 0u && (v14 > 0xffffffffu - v18) ? 1u : 0u;
            if (exec_lo != 0u) v10 = v14 + v18;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v9 = v10 >> (0xbu & 31u);
            v10 = 0x7ffu & v10;
            v9 = v9 << (0x6u & 31u);
            v11 = u(float(v10));
            v10 = u(float(v9));
        }
        vcc_lo = 0x39800000u;
        if (exec_lo != 0u) {
            v9 = 0x3a000000u;
            v9 = u(clamp(f(v9) * f(v11) + f(vcc_lo), 0.0, 1.0));
            v11 = u(clamp(max(0.0, f(v4)), 0.0, 1.0));
            v10 = u(f(v11) * f(0x427c0000u) + f(v10));
            v11 = 0x3a800000u;
        }
        vcc_lo = 0x3a000000u;
        if (exec_lo != 0u) {
            v10 = u(clamp(f(v11) * f(v10) + f(vcc_lo), 0.0, 1.0));
            {
                float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v9),
                    f(v10)), 0.0);
                v9 = u(t_out.x);
                v10 = u(t_out.y);
                v11 = u(t_out.z);
                v12 = u(t_out.w);
            }
        }
    }
    exec_lo = s16;
    if (exec_lo != 0u) {
        v14 = u(min(f(v9), f(v11)));
    }
    vcc_lo = 0x34000000u;
    {
        uint c_out = exec_lo != 0u && (!(f(v14) < f(vcc_lo))) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v14 = u(attr1.x);
        v29 = v27;
    }
    {
        uint s_in = (vcc_lo & 1u);
        uint s_old = exec_lo;
        exec_lo = (s_in & exec_lo);
        scc = exec_lo != 0u ? 1u : 0u;
        s24 = s_old;
        s25 = 0u;
    }
    if (!(exec_lo == 0u)) {
        if (exec_lo != 0u) {
            v20 = u(attr1.w);
            v20 = u(f(s22) * f(v20));
            v29 = u(1.0 / f(v14));
            v29 = u(f(v20) * f(v29));
            v20 = u(f(v28) * f(v29));
            v28 = u(f(0x3e800000u) * f(v20));
            v19 = u(f(v19) * f(v29));
            v29 = u(f(0x41b92023u) * f(v28));
            v30 = u(f(0x3e800000u) * f(v19));
            v29 = u(f(v30) * f(0x402a91b9u) + f(v29));
            v30 = u(f(0x41b92023u) * f(v30));
            v30 = u(f(v28) * f(0x402a91b9u) + f(v30));
            v28 = 0x43800000u;
            v29 = u(f(v28) * f(v29) + f(0x33d6bf95u));
            v31 = u(1.0 / f(v29));
            v31 = u(f(0x4ceb79a3u) * f(v31));
            v32 = u(frac(abs(f(v31))));
            v30 = u(f(v28) * f(v30) + f(0x33d6bf95u));
            v33 = u(f(0x3b000000u) * f(v20));
            v31 = u(f(0x3b000000u) * f(v19));
            v29 = u(f(v32) * abs(f(v29)));
            v32 = u(1.0 / f(v30));
            v32 = u(f(0x4ceb79a3u) * f(v32));
            v32 = u(frac(abs(f(v32))));
            v30 = u(f(v32) * abs(f(v30)));
            v32 = u(f(0x41b92023u) * f(v33));
            v32 = u(f(v31) * f(0x402a91b9u) + f(v32));
            v32 = u(f(v28) * f(v32) + f(0x33d6bf95u));
            v31 = u(f(0x41b92023u) * f(v31));
            v31 = u(f(v33) * f(0x402a91b9u) + f(v31));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(frac(f(v32)));
            v32 = u(f(v28) * f(v31) + f(0x33d6bf95u));
            v31 = u(f(0x3e000000u) * f(v19));
            v29 = u(frac(f(v29)));
            v30 = u(frac(f(v30)));
            v29 = u(f(v29) * f(0x3c000000u) + f(v33));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(f(0x3e000000u) * f(v20));
            v32 = u(frac(f(v32)));
            v30 = u(f(v30) * f(0x3c000000u) + f(v32));
            v32 = u(f(0x41b92023u) * f(v33));
            v32 = u(f(v31) * f(0x402a91b9u) + f(v32));
            v32 = u(f(v28) * f(v32) + f(0x33d6bf95u));
            v31 = u(f(0x41b92023u) * f(v31));
            v31 = u(f(v33) * f(0x402a91b9u) + f(v31));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(frac(f(v32)));
            v32 = u(f(v28) * f(v31) + f(0x33d6bf95u));
            v31 = u(f(0x3d800000u) * f(v19));
            v29 = u(f(v33) * f(0x3c800000u) + f(v29));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(f(0x3d800000u) * f(v20));
            v32 = u(frac(f(v32)));
            v30 = u(f(v32) * f(0x3c800000u) + f(v30));
            v32 = u(f(0x41b92023u) * f(v33));
            v32 = u(f(v31) * f(0x402a91b9u) + f(v32));
            v32 = u(f(v28) * f(v32) + f(0x33d6bf95u));
            v31 = u(f(0x41b92023u) * f(v31));
            v31 = u(f(v33) * f(0x402a91b9u) + f(v31));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(frac(f(v32)));
            v32 = u(f(v28) * f(v31) + f(0x33d6bf95u));
            v31 = u(f(0x3d000000u) * f(v19));
            v29 = u(f(v33) * f(0x3d000000u) + f(v29));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(f(0x3d000000u) * f(v20));
            v32 = u(frac(f(v32)));
            v30 = u(f(v32) * f(0x3d000000u) + f(v30));
            v32 = u(f(0x41b92023u) * f(v33));
            v32 = u(f(v31) * f(0x402a91b9u) + f(v32));
            v32 = u(f(v28) * f(v32) + f(0x33d6bf95u));
            v31 = u(f(0x41b92023u) * f(v31));
            v31 = u(f(v33) * f(0x402a91b9u) + f(v31));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(frac(f(v32)));
            v32 = u(f(v28) * f(v31) + f(0x33d6bf95u));
            v31 = u(f(0x3c800000u) * f(v19));
            v29 = u(f(v33) * f(0x3d800000u) + f(v29));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(f(0x3c800000u) * f(v20));
            v32 = u(frac(f(v32)));
            v30 = u(f(v32) * f(0x3d800000u) + f(v30));
            v32 = u(f(0x41b92023u) * f(v33));
            v32 = u(f(v31) * f(0x402a91b9u) + f(v32));
            v32 = u(f(v28) * f(v32) + f(0x33d6bf95u));
            v31 = u(f(0x41b92023u) * f(v31));
            v31 = u(f(v33) * f(0x402a91b9u) + f(v31));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(frac(f(v32)));
            v32 = u(f(v28) * f(v31) + f(0x33d6bf95u));
            v31 = u(f(0x3c000000u) * f(v19));
            v29 = u(f(v33) * f(0x3e000000u) + f(v29));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v33 = u(f(0x3c000000u) * f(v20));
            v32 = u(frac(f(v32)));
            v30 = u(f(v32) * f(0x3e000000u) + f(v30));
            v32 = u(f(0x41b92023u) * f(v33));
            v32 = u(f(v31) * f(0x402a91b9u) + f(v32));
            v32 = u(f(v28) * f(v32) + f(0x33d6bf95u));
            v31 = u(f(0x41b92023u) * f(v31));
            v31 = u(f(v33) * f(0x402a91b9u) + f(v31));
            v33 = u(1.0 / f(v32));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v33 = u(frac(abs(f(v33))));
            v32 = u(f(v33) * abs(f(v32)));
            v32 = u(frac(f(v32)));
            v31 = u(f(v28) * f(v31) + f(0x33d6bf95u));
            v34 = u(f(v32) * f(0x3e800000u) + f(v29));
            v32 = u(1.0 / f(v31));
            v32 = u(f(0x4ceb79a3u) * f(v32));
            v32 = u(frac(abs(f(v32))));
            v32 = u(f(v32) * abs(f(v31)));
            v32 = u(frac(f(v32)));
            v31 = u(f(0x3b800000u) * f(v19));
            v30 = u(f(v32) * f(0x3e800000u) + f(v30));
            v32 = u(f(0x3b800000u) * f(v20));
            v33 = u(f(0x41b92023u) * f(v32));
            v33 = u(f(v31) * f(0x402a91b9u) + f(v33));
            v31 = u(f(0x41b92023u) * f(v31));
            v32 = u(f(v32) * f(0x402a91b9u) + f(v31));
            v31 = u(f(v28) * f(v33) + f(0x33d6bf95u));
            v28 = u(f(v28) * f(v32) + f(0x33d6bf95u));
            v33 = u(1.0 / f(v31));
            v32 = u(1.0 / f(v28));
            v33 = u(f(0x4ceb79a3u) * f(v33));
            v32 = u(f(0x4ceb79a3u) * f(v32));
            v33 = u(frac(abs(f(v33))));
            v32 = u(frac(abs(f(v32))));
            v31 = u(f(v33) * abs(f(v31)));
            v28 = u(f(v32) * abs(f(v28)));
            v31 = u(frac(f(v31)));
            v32 = u(frac(f(v28)));
            v34 = u(0.5 * f(v31) + f(v34));
            v30 = u(0.5 * f(v32) + f(v30));
            v31 = u(f(v27) * f(v34));
            v29 = u(f(v27) * f(v30));
            v31 = u(log2(abs(f(v31))));
            v29 = u(log2(abs(f(v29))));
            v31 = u(f(v31) * f(v12));
            v12 = u(f(v29) * f(v12));
            v29 = u(exp2(f(v31)));
            v12 = u(exp2(f(v12)));
            v29 = u(f(v29) * f(v11));
            v11 = u(f(v12) * f(v11));
            v11 = u(min(f(v29), f(v11)));
            v29 = 0x0u;
        }
        {
            uint c_out = exec_lo != 0u && (!(f(v11) < f(v13))) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v11 = u(f(v19) * f(v30));
                v12 = u(frac(f(v11)));
                v11 = u(f(v20) * f(v34));
                v12 = u(f(v19) * f(v30) + -f(v12));
                v11 = u(frac(f(v11)));
                v11 = u(f(v20) * f(v34) + -f(v11));
            }
            {
                uint c_out = exec_lo != 0u && (0.0 > f(v12)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v12 = u(f(0x3e800000u) * f(v12));
                v12 = u((frac(abs(f(v12)))) * 4.0);
                v12 = (vcc_lo & 1u) != 0u ? (v12 ^ 0x80000000u) : v12;
            }
            {
                uint c_out = exec_lo != 0u && (0.0 > f(v11)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v11 = u(f(0x3e800000u) * f(v11));
                v11 = u((frac(abs(f(v11)))) * 4.0);
                v12 = cvt_i32(f(v12));
                v11 = (vcc_lo & 1u) != 0u ? (v11 ^ 0x80000000u) : v11;
                v12 = v12 << (0x2u & 31u);
                v11 = cvt_i32(f(v11));
                v11 = abs_diff(v11, 0x0u) + v12;
                v11 = v11 << (0x2u & 31u);
                {
                    uint o_at = (v11 + 0u) >> 2;
                    v11 = table_e94[o_at + 0u];
                }
                v12 = u(log2(abs(f(v27))));
                v10 = u(f(v12) * f(v10));
                v10 = u(exp2(f(v10)));
                v9 = u(f(v10) * f(v9));
                v10 = u(f(0x3d800000u) * f(v11));
            }
            {
                uint c_out = exec_lo != 0u && (!(f(v9) < f(v10))) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
                exec_lo = c_out;
            }
            if (exec_lo != 0u) {
                v29 = v27;
            }
        }
    }
    exec_lo = s24;
    vcc_lo = 0x34000000u;
    {
        uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v29)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = ((vcc_lo & 1u) & (s24 & 1u));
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
            {
                uint b_at = (v22 * 560u + 492u) >> 2;
                v9 = PfxWord(material, uint(b_at + 0u));
            }
        }
        {
            uint c_out = exec_lo != 0u && (0x0u < v9) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s16 = s_old;
            s17 = 0u;
        }
        if (!(exec_lo == 0u)) {
            {
                uint c_out = exec_lo != 0u && (v9 > 0xffffffffu - v18) ? 1u : 0u;
                if (exec_lo != 0u) v5 = v9 + v18;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v6 = v5 >> (0xbu & 31u);
                v6 = v6 << (0x6u & 31u);
                v6 = u(float(v6));
                v7 = u(clamp(max(0.0, f(v4)), 0.0, 1.0));
                v5 = 0x7ffu & v5;
            }
            vcc_lo = 0x39800000u;
            if (exec_lo != 0u) {
                v4 = u(float(v5));
                v5 = u(f(v7) * f(0x427c0000u) + f(v6));
                v6 = 0x3a000000u;
                v4 = u(clamp(f(v6) * f(v4) + f(vcc_lo), 0.0, 1.0));
                v6 = 0x3a800000u;
            }
            vcc_lo = 0x3a000000u;
            if (exec_lo != 0u) {
                v5 = u(clamp(f(v6) * f(v5) + f(vcc_lo), 0.0, 1.0));
                {
                    float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                    v5 = u(t_out.x);
                    v6 = u(t_out.y);
                    v7 = u(t_out.z);
                    v8 = u(t_out.w);
                }
            }
        }
        exec_lo = s16;
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (!(f(v5) < f(vcc_lo))) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v9 = 0x3f800000u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s16 = s_old;
            s17 = 0u;
        }
        if (!(exec_lo == 0u)) {
            vcc_lo = 0x3fffffffu;
            {
                uint c_out = exec_lo != 0u && (f(vcc_lo) < f(v5)) ? 1u : 0u;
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
                    v4 = u(1.0 - f(v23));
                    v5 = u(f(v7) - f(v6));
                    v7 = u(log2(abs(f(v4))));
                    v4 = u(1.0 / f(v5));
                    v5 = u(f(0x40a00000u) * f(v7));
                    v5 = u(exp2(f(v5)));
                    v7 = u(f(v5) + f(v8));
                    v7 = u(f(v8) * -f(v5) + f(v7));
                    v5 = u(f(v7) - f(v6));
                    v5 = u(clamp(f(v4) * f(v5), 0.0, 1.0));
                    v4 = u(f(v5) * f(v5));
                    v5 = u(f(v5) * f(v4));
                    v4 = u(f(0x40400000u) * f(v4));
                    v4 = u(-2.0 * f(v5) + f(v4));
                    v9 = u(1.0 - f(v4));
                }
            }
            {
                uint m_out = ((vcc_lo & 1u) & (~(exec_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                exec_lo = m_out;
            }
            if (!(exec_lo == 0u)) {
                vcc_lo = 0x3f7ffffeu;
                {
                    uint c_out = exec_lo != 0u && (f(vcc_lo) < f(v5)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                    exec_lo = c_out;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v4 = u(f(v7) - f(v6));
                        v4 = u(1.0 / f(v4));
                        v5 = u(abs(f(v23)) + -f(v6));
                        v5 = u(clamp(f(v5) * f(v4), 0.0, 1.0));
                        v4 = u(f(v5) * f(v5));
                        v5 = u(f(v5) * f(v4));
                        v9 = u(f(0x40400000u) * f(v4));
                        v9 = u(-2.0 * f(v5) + f(v9));
                    }
                }
            }
        }
        exec_lo = s16;
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v9)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((vcc_lo & 1u) & (s16 & 1u));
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
                v4 = u(f(v2) * f(v25));
                v5 = u(f(v3) * f(v24));
                {
                    float4 t_out = f(PfxWord(draw_block, uint(73))) == 0.0 ? float4(1.0, 1.0, 1.0, 1.0) : float4(1.0, 1.0, 1.0, 1.0) -
                        PfxSampleLod(depth_texture, SMP_POINT_CLAMP, float2(f(v4), f(v5)), 0.0);
                    v2 = u(t_out.x);
                }
                v3 = s20;
                v3 = u(f(s21) - f(v3));
                v3 = u(1.0 / f(v3));
                v4 = s21;
                v4 = u(f(s20) * -f(v4));
                v4 = u(f(v4) * f(v3));
            }
            vcc_hi = s_bfe_u(s34, 0xe0004u);
            scc = vcc_hi != 0u ? 1u : 0u;
            if (exec_lo != 0u) {
                v5 = u(f(v9) * f(v29));
            }
            scc = vcc_hi > 0x0u ? 1u : 0u;
            if (exec_lo != 0u) {
                v2 = u(-f(s21) * f(v3) + f(v2));
                v2 = u(1.0 / f(v2));
                v14 = u(f(v4) * f(v2) + -f(v14));
                v3 = u(clamp(f(v14) * f(v26), 0.0, 1.0));
                v2 = u(f(v5) * f(v3));
                v4 = v3;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v6 = u(clamp(max(0.0, f(v2)), 0.0, 1.0));
                }
                vcc_lo = s_bfe_u(s34, 0x40012u);
                scc = vcc_lo != 0u ? 1u : 0u;
                if (exec_lo != 0u) {
                    v4 = v3;
                    v5 = 0x3f800000u;
                }
                if (!(scc == 0u)) {
                    scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        if (exec_lo != 0u) {
                            v6 = v3;
                        }
                        scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
                        if (exec_lo != 0u) {
                            v4 = 0x3f800000u;
                            v5 = v2;
                        }
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v6 = 0x0u;
                            }
                            scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v4 = v3;
                            }
                            if (!(scc != 0u)) {
                                if (exec_lo != 0u) {
                                    v0 = u(attr3.z);
                                }
                                vcc_lo = 0x3a83126fu;
                                if (exec_lo != 0u) {
                                    v6 = u(clamp(f(vcc_lo) * f(v0), 0.0, 1.0));
                                }
                            }
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v3 = u(attr2.z);
                            v3 = u(f(v3) * f(v3));
                            v0 = u(attr2.w);
                            v3 = u(f(v0) * f(v0) + f(v3));
                            v6 = u(clamp(sqrt(f(v3)), 0.0, 1.0));
                            v5 = v2;
                        }
                    }
                }
                {
                    uint c_out = exec_lo != 0u && (vcc_hi > 0xffffffffu - v18) ? 1u : 0u;
                    if (exec_lo != 0u) v1 = vcc_hi + v18;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v2 = v1 >> (0xbu & 31u);
                    v2 = v2 << (0x6u & 31u);
                    v1 = 0x7ffu & v1;
                    v2 = u(float(v2));
                    v0 = u(clamp(max(0.0, f(v6)), 0.0, 1.0));
                    v1 = u(float(v1));
                }
                vcc_lo = 0x39800000u;
                if (exec_lo != 0u) {
                    v2 = u(f(v0) * f(0x427c0000u) + f(v2));
                    v0 = 0x3a000000u;
                    v0 = u(clamp(f(v0) * f(v1) + f(vcc_lo), 0.0, 1.0));
                    v1 = 0x3a800000u;
                }
                vcc_lo = 0x3a000000u;
                if (exec_lo != 0u) {
                    v1 = u(clamp(f(v1) * f(v2) + f(vcc_lo), 0.0, 1.0));
                    {
                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                        v0 = u(t_out.x);
                        v1 = u(t_out.y);
                        v2 = u(t_out.z);
                        v3 = u(t_out.w);
                    }
                    v17 = u(f(v17) * f(v0));
                    v16 = u(f(v1) * f(v16));
                    v15 = u(f(v2) * f(v15));
                    v2 = u(f(v5) * f(v3));
                }
            }
            if (exec_lo != 0u) {
                v0 = u(f(v4) * f(v2));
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
                s0 = PfxWord(draw_block, uint(76));
                s1 = PfxWord(draw_block, uint(77));
                s2 = PfxWord(draw_block, uint(78));
                s3 = PfxWord(draw_block, uint(79));
                {
                    uint c_out = exec_lo != 0u && (0.0 < f(v13)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v1 = u(f(s3) * f(v0));
                    v0 = v1;
                }
                {
                    uint s_in = (vcc_lo & 1u);
                    uint s_old = exec_lo;
                    exec_lo = (s_in & exec_lo);
                    scc = exec_lo != 0u ? 1u : 0u;
                    s4 = s_old;
                    s5 = 0u;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v0 = 0x0u;
                    }
                    {
                        uint c_out = exec_lo != 0u && (!(f(v1) < f(v13))) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    vcc_lo = 0x3f7ffffeu;
                    {
                        uint c_out = exec_lo != 0u && (f(vcc_lo) <= f(v21)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v0 = (vcc_lo & 1u) != 0u ? 0x3f800000u : v1;
                    }
                }
                exec_lo = s4;
                vcc_lo = 0x34000000u;
                {
                    uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v0)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                {
                    uint m_out = ((vcc_lo & 1u) & (s4 & 1u));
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
                        v3 = u(f(v0) * f(v16));
                        v1 = u(f(v0) * f(v15));
                        v2 = u(f(v0) * f(v17));
                        v2 = packHalf2x16(float2(f(v2), f(v3)));
                        v3 = u(1.0 - f(s32));
                        v0 = u(clamp(f(v3) * f(v0), 0.0, 1.0));
                        v0 = packHalf2x16(float2(f(v1), f(v0)));
                    }
                    exec_lo = s14;
                    if (exec_lo == 0u) discard;
                    color0 = float4(unpackHalf2x16(v2), unpackHalf2x16(v0));
                    return;
                }
            }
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
