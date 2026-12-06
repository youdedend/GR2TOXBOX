// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_surface_tangent_color.frag.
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
    float4 loc4 : TEXCOORD4;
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
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u;
    uint s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u;
    uint s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u;
    uint s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u;
    uint s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u, s40 = 0u, s41 = 0u;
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
    m0 = s12;
    s40 = exec_lo;
    s41 = 0u;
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
        v2 = u(f(v3) * abs(f(v2)));
        v2 = u(frac(f(v2)));
        v3 = u(attr4.z);
    }
    {
        uint c_out = exec_lo != 0u && (f(v2) > f(v3)) ? 1u : 0u;
        s36 = c_out;
        s37 = 0u;
    }
    {
        uint m_out = ((s36 & 1u) & (exec_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = ((s40 & 1u) & (~(vcc_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        s40 = m_out;
        s41 = 0u;
    }
    if (!(scc == 0u)) {
        exec_lo = s40;
        scc = 1u;
        if (exec_lo != 0u) {
            v4 = u(attr1.w);
        }
        s28 = PfxWord(pixel_constants, uint(16));
        s29 = PfxWord(pixel_constants, uint(17));
        s30 = PfxWord(pixel_constants, uint(18));
        s31 = PfxWord(pixel_constants, uint(19));
        if (exec_lo != 0u) {
            v27 = s28;
            v2 = u(attr3.x);
        }
        {
            uint c_out = exec_lo != 0u && (0x0u == v5) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v13 = (vcc_lo & 1u) != 0u ? (v2 ^ 0x80000000u) : v2;
            v2 = u(attr3.y);
            v14 = (vcc_lo & 1u) != 0u ? (v2 ^ 0x80000000u) : v2;
            v2 = u(attr3.z);
            v11 = (vcc_lo & 1u) != 0u ? (v2 ^ 0x80000000u) : v2;
        }
        s12 = PfxWord(pixel_constants, uint(33));
        s13 = PfxWord(pixel_constants, uint(38));
        if (exec_lo != 0u) {
            v2 = s12;
            v2 = u(f(s13) - f(v2));
            v17 = u(attr2.w);
            v3 = u(f(v2) * f(v17) + f(s12));
            v2 = u(attr1.z);
            v2 = u(f(v2) * f(v3));
            v3 = u(f(v4) * f(v3));
            v4 = u(attr1.x);
            v27 = u(f(s30) * f(v4) + f(v27));
            v5 = u(f(v27));
            v8 = u(f(v27) + ddy_coarse(f(v27)));
            v7 = u(f(v27) + ddx_coarse(f(v27)));
            v9 = u(f(v8) - f(v5));
            v8 = s29;
            v7 = u(f(v7) - f(v5));
            v5 = u(attr1.y);
            v5 = u(f(v5) * f(s31) + f(v8));
            v12 = u(f(v5) + ddy_coarse(f(v5)));
            v8 = u(f(v5) + ddx_coarse(f(v5)));
            v10 = u(f(v5));
            v26 = 0x0u;
            v8 = u(f(v8) - f(v10));
            v10 = u(f(v12) - f(v10));
            v12 = u(f(v13) * f(v13));
            v12 = u(f(v14) * f(v14) + f(v12));
            v12 = u(f(v11) * f(v11) + f(v12));
            v15 = u(1.0 / sqrt(f(v12)));
            v18 = u(f(v15) * f(v11));
            v11 = 0xc0c00000u;
            v11 = u(f(v11) * f(v18) + f(0x41600000u));
            v20 = cvt_i32(f(v11));
            v11 = u(float(int(v20)));
            v22 = u(1.0 / f(v11));
            v25 = u(f(v22) * f(v2));
            v24 = u(f(v22) * f(v3));
        }
        {
            uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v20) ? 1u : 0u;
            if (exec_lo != 0u) v23 = 0x1u + v20;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v11 = v27;
            v12 = v5;
            v19 = 0x3f800000u;
            v16 = 0x3f800000u;
            v21 = 0x0u;
        }
        s24 = exec_lo;
        s25 = 0u;
        bool again_2 = false;
        do {
            again_2 = false;
            {
                uint c_out = exec_lo != 0u && (int(v26) < int(v20)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
                exec_lo = c_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v11 = u(f(v11) - f(v25));
                    v12 = u(f(v12) - f(v24));
                    {
                        float4 t_out = normal_map == 0u ? float4(0.50196, 0.50196, 1.0, 1.0) :
                            PfxSampleGrad(normal_map, SMP_LINEAR_REPEAT, float2(f(v11), f(v12)), float2(f(v7), f(v8)), float2(f(v9), f(v10)));
                        v21 = u(t_out.w);
                    }
                    v16 = u(f(v16) - f(v22));
                }
                {
                    uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v26) ? 1u : 0u;
                    if (exec_lo != 0u) v26 = 0x1u + v26;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                {
                    uint c_out = exec_lo != 0u && (f(v21) > f(v16)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v26 = (vcc_lo & 1u) != 0u ? v23 : v26;
                    v19 = (vcc_lo & 1u) != 0u ? v19 : v21;
                }
                if (true) { pc = 2; again_2 = true; }
            }
        } while (again_2);
        exec_lo = s24;
        if (exec_lo != 0u) {
            v7 = u(f(v22) + f(v16));
            v10 = u(f(v7) - f(v19));
            v8 = u(f(v16) - f(v21));
        }
        {
            uint c_out = exec_lo != 0u && (f(v10) != f(v8)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v9 = u(f(v10) - f(v8));
            v11 = 0x0u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s38 = s_old;
            s39 = 0u;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v4 = u(f(v16) * f(v10));
                v4 = u(f(v7) * -f(v8) + f(v4));
                v8 = u(1.0 / f(v9));
                v11 = u(f(v4) * f(v8));
            }
        }
        exec_lo = s38;
        if (exec_lo != 0u) {
            v8 = u(1.0 - f(v11));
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
            v27 = u(f(v2) * -f(v8) + f(v27));
            v2 = u(1.0 / f(s30));
            v11 = u(f(v2) * f(v27));
            v10 = u(-f(v8) * f(v3) + f(v5));
            v3 = u(1.0 / f(s31));
            v16 = u(f(v3) * f(v10));
            v11 = u(-f(s28) * f(v2) + f(v11));
            v2 = s20;
            v12 = bfe_u(v6, 0x8u, 0x1u);
            v2 = u(f(s22) * f(v11) + f(v2));
            v16 = u(-f(s29) * f(v3) + f(v16));
            v3 = s21;
            v2 = (0x1u & v12) | (~0x1u & v2);
            v3 = u(f(s23) * f(v16) + f(v3));
            {
                float4 t_out = PfxSample(color_map, SMP_LINEAR_REPEAT, float2(f(v2), f(v3)));
                v2 = u(t_out.x);
                v3 = u(t_out.y);
                v4 = u(t_out.z);
                v5 = u(t_out.w);
            }
        }
        {
            uint c_out = exec_lo != 0u && (f(s15) > f(v5)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((vcc_lo & 1u) & (s38 & 1u));
            scc = m_out != 0u ? 1u : 0u;
            vcc_lo = m_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((s40 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s40 = m_out;
            s41 = 0u;
        }
        if (!(scc == 0u)) {
            exec_lo = s40;
            scc = 1u;
            {
                uint m_out = ((s36 & 1u) & (exec_lo & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((s40 & 1u) & (~(vcc_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s40 = m_out;
                s41 = 0u;
            }
            if (!(scc == 0u)) {
                s28 = PfxWord(pixel_constants, uint(20));
                s29 = PfxWord(pixel_constants, uint(21));
                s30 = PfxWord(pixel_constants, uint(22));
                s31 = PfxWord(pixel_constants, uint(23));
                s32 = PfxWord(pixel_constants, uint(24));
                s33 = PfxWord(pixel_constants, uint(25));
                s34 = PfxWord(pixel_constants, uint(26));
                s35 = PfxWord(pixel_constants, uint(27));
                exec_lo = s40;
                scc = 1u;
                if (exec_lo != 0u) {
                    v5 = s32;
                    v6 = s33;
                    v5 = u(f(s34) * f(v11) + f(v5));
                    v5 = (0x1u & v12) | (~0x1u & v5);
                    v6 = u(f(s35) * f(v16) + f(v6));
                    v9 = (0x1u & v12) | (~0x1u & v27);
                    {
                        float4 t_out = PfxSample(mask, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)));
                        v5 = u(t_out.x);
                        v6 = u(t_out.y);
                        v7 = u(t_out.z);
                        v8 = u(t_out.w);
                    }
                }
                s32 = PfxWord(pixel_constants, uint(29));
                s33 = PfxWord(pixel_constants, uint(30));
                s34 = PfxWord(pixel_constants, uint(31));
                s35 = PfxWord(pixel_constants, uint(32));
                s36 = PfxWord(pixel_constants, uint(34));
                s37 = PfxWord(pixel_constants, uint(35));
                s38 = PfxWord(pixel_constants, uint(36));
                s39 = PfxWord(pixel_constants, uint(37));
                if (exec_lo != 0u) {
                    v22 = u(attr0.x);
                    v20 = u(f(v15) * f(v14));
                    v14 = s24;
                    v14 = u(f(s26) * f(v11) + f(v14));
                    v21 = u(f(v15) * f(v13));
                    v13 = s28;
                    v13 = u(f(s30) * f(v11) + f(v13));
                    v11 = (0x1u & v12) | (~0x1u & v13);
                    v13 = s25;
                    v15 = (0x1u & v12) | (~0x1u & v14);
                    v12 = s29;
                    v12 = u(f(s31) * f(v16) + f(v12));
                    v16 = u(f(s27) * f(v16) + f(v13));
                    {
                        float4 t_out = layered_normal == 0u ? float4(0.50196, 0.50196, 1.0, 1.0) :
                            PfxSample(layered_normal, SMP_LINEAR_REPEAT, float2(f(v11), f(v12)));
                        v12 = u(t_out.x);
                        v13 = u(t_out.y);
                        v14 = u(t_out.z);
                    }
                    {
                        float4 t_out = normal_map == 0u ? float4(0.50196, 0.50196, 1.0, 1.0) :
                            PfxSample(normal_map, SMP_LINEAR_REPEAT, float2(f(v9), f(v10)));
                        v9 = u(t_out.x);
                        v10 = u(t_out.y);
                        v11 = u(t_out.z);
                    }
                    {
                        float4 t_out = PfxSample(layered_color, SMP_LINEAR_REPEAT, float2(f(v15), f(v16)));
                        v25 = u(t_out.x);
                        v26 = u(t_out.y);
                        v27 = u(t_out.z);
                    }
                    v16 = u(attr2.x);
                    v15 = u(attr4.x);
                    v7 = u(f(s34) * f(v7));
                    v6 = u(f(s33) * f(v6));
                    v7 = u(f(v7) * f(v17) + f(s38));
                    v6 = u(f(v6) * f(v17) + f(s37));
                    v7 = u(-f(s38) * f(v17) + f(v7));
                    v5 = u(f(s32) * f(v5));
                    v6 = u(-f(s37) * f(v17) + f(v6));
                    v5 = u(f(v5) * f(v17) + f(s36));
                    v5 = u(-f(s36) * f(v17) + f(v5));
                    v8 = u(f(s35) * f(v8));
                    v8 = u(f(v8) * f(v17) + f(s39));
                    v8 = u(-f(s39) * f(v17) + f(v8));
                    v19 = packHalf2x16(float2(f(v5), f(v6)));
                    v6 = u(attr0.y);
                    v8 = packHalf2x16(float2(f(v7), f(v8)));
                    v24 = u(2.0 * f(v13) + -1.0);
                    v23 = u(2.0 * f(v14) + -1.0);
                    v5 = u(2.0 * f(v12) + -1.0);
                    v7 = u(2.0 * f(v10) + -f(v24));
                    v7 = u(-1.0 + f(v7));
                    v13 = u(attr0.w);
                    v12 = u(2.0 * f(v9) + -f(v5));
                    v9 = u(2.0 * f(v11) + -f(v23));
                    v9 = u(-1.0 + f(v9));
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 < f(v13)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v11 = u(-1.0 + f(v12));
                    v5 = u(f(v11) * f(v17) + f(v5));
                    v24 = u(f(v7) * f(v17) + f(v24));
                    v7 = u(attr0.z);
                    v23 = u(f(v9) * f(v17) + f(v23));
                    v9 = u(f(v22) * f(v22));
                    v9 = u(f(v6) * f(v6) + f(v9));
                    v9 = u(f(v7) * f(v7) + f(v9));
                    v12 = u(1.0 / sqrt(f(v9)));
                    v7 = u(f(v7) * f(v12));
                    v6 = u(f(v6) * f(v12));
                    v10 = u(f(v22) * f(v12));
                    v12 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v13)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v13 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
                }
                {
                    uint c_out = exec_lo != 0u && (v13 > v12) ? 1u : 0u;
                    if (exec_lo != 0u) v12 = v12 - v13;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v13 = u(f(v20) * f(v7));
                    v13 = u(f(v6) * -f(v18) + f(v13));
                    v12 = u(float(int(v12)));
                    v14 = u(f(v13) * f(v12));
                    v13 = u(f(v5) * f(v5));
                    v13 = u(f(v24) * f(v24) + f(v13));
                    v13 = u(f(v23) * f(v23) + f(v13));
                    v22 = u(1.0 / sqrt(f(v13)));
                    v13 = u(f(v22) * f(v5));
                    v9 = u(f(v13) * f(v10));
                    v11 = u(f(v22) * f(v24));
                    v5 = u(f(v22) * f(v23));
                    v9 = u(f(v11) * f(v14) + f(v9));
                    v14 = u(f(v18) * f(v10));
                    v14 = u(f(v7) * -f(v21) + f(v14));
                    v7 = u(f(v13) * f(v7));
                    v9 = u(f(v5) * f(v21) + f(v9));
                    v21 = u(f(v21) * f(v6));
                    v6 = u(f(v13) * f(v6));
                    v21 = u(f(v10) * -f(v20) + f(v21));
                    v10 = u(f(v14) * f(v12));
                    v12 = u(f(v21) * f(v12));
                    v6 = u(f(v11) * f(v10) + f(v6));
                    v6 = u(f(v5) * f(v20) + f(v6));
                    v7 = u(f(v11) * f(v12) + f(v7));
                    v7 = u(f(v5) * f(v18) + f(v7));
                    v5 = u(f(v9) * f(v9));
                    v5 = u(f(v6) * f(v6) + f(v5));
                    v5 = u(f(v7) * f(v7) + f(v5));
                    v10 = u(1.0 / sqrt(f(v5)));
                    v5 = u(f(v10) * f(v9));
                    v9 = u(f(v5) * f(v5));
                    v6 = u(f(v10) * f(v6));
                    v7 = u(-f(v10) * f(v7));
                    v9 = u(f(v6) * f(v6) + f(v9));
                    v9 = u(max(f(0x358637bdu), f(v9)));
                    v7 = u(0.5 * f(v7) + 0.5);
                    v9 = u(1.0 / sqrt(f(v9)));
                    v7 = u(sqrt(abs(f(v7))));
                    v7 = u(f(v9) * f(v7));
                    v5 = u(f(v7) * f(v5));
                    v22 = u(f(s18) * f(v27));
                    v21 = u(attr3.w);
                    v6 = u(f(v7) * f(v6));
                    v20 = u(1.0 - f(v21));
                    v12 = u(attr2.y);
                    v18 = u(fma(-f(v21), 2.0, 2.0));
                    v14 = u(1.0 - f(v15));
                    v13 = u(fma(-f(v15), 2.0, 2.0));
                    v10 = u(attr2.z);
                    v11 = u(attr4.y);
                    v1 = u(1.0 - f(v11));
                    v0 = u(fma(-f(v11), 2.0, 2.0));
                    v9 = packHalf2x16(float2(f(v5), f(v6)));
                    v5 = u(f(s16) * f(v25));
                    v2 = u(f(s12) * f(v2) + -f(v5));
                    v5 = u(f(v2) * f(v17) + f(v5));
                    v2 = u(f(v4) * f(s14) + -f(v22));
                    v4 = u(f(v16) * f(v5));
                }
                {
                    uint c_out = exec_lo != 0u && (0.5 <= f(v4)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v7 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
                    v6 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
                    v22 = u(f(v2) * f(v17) + f(v22));
                    v2 = u(f(s17) * f(v26));
                    v3 = u(f(v3) * f(s13) + -f(v2));
                    v2 = u(f(v3) * f(v17) + f(v2));
                    v17 = u(f(v21) * f(v4));
                    v7 = u(2.0 * f(v17) + f(v7));
                    v17 = u(2.0 * f(v17));
                    v3 = u(f(v6) * f(v17) + f(v7));
                    v17 = u(f(v20) * f(v4));
                    v18 = u(-2.0 * f(v17) + f(v18));
                    v3 = u(f(v18) * f(v6) + f(v3));
                    v3 = u(f(v5) * -f(v16) + f(v3));
                    v5 = u(f(v12) * f(v2));
                }
                {
                    uint c_out = exec_lo != 0u && (0.5 <= f(v5)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v7 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
                    v15 = u(f(v15) * f(v5));
                    v6 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
                    v14 = u(f(v14) * f(v5));
                    v7 = u(2.0 * f(v15) + f(v7));
                    v15 = u(2.0 * f(v15));
                    v4 = u(0.5 * f(v3) + f(v4));
                    v3 = u(f(v6) * f(v15) + f(v7));
                    v13 = u(-2.0 * f(v14) + f(v13));
                    v3 = u(f(v13) * f(v6) + f(v3));
                    v3 = u(f(v2) * -f(v12) + f(v3));
                    v5 = u(0.5 * f(v3) + f(v5));
                    v3 = packHalf2x16(float2(f(v4), f(v5)));
                    v4 = u(f(v10) * f(v22));
                }
                {
                    uint c_out = exec_lo != 0u && (0.5 <= f(v4)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v6 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
                    v7 = u(f(v11) * f(v4));
                    v5 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
                    v1 = u(f(v1) * f(v4));
                    v6 = u(2.0 * f(v7) + f(v6));
                    v7 = u(2.0 * f(v7));
                    v2 = u(f(v5) * f(v7) + f(v6));
                    v0 = u(-2.0 * f(v1) + f(v0));
                    v2 = u(f(v0) * f(v5) + f(v2));
                    v2 = u(f(v22) * -f(v10) + f(v2));
                    v4 = u(0.5 * f(v2) + f(v4));
                    v0 = packHalf2x16(float2(f(v4), 1.0));
                }
                exec_lo = s40;
                if (exec_lo == 0u) discard;
                color2 = float4(unpackHalf2x16(v19), unpackHalf2x16(v8));
                if (exec_lo == 0u) discard;
                color1 = float4(unpackHalf2x16(v9), unpackHalf2x16(0u));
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
    attr4 = inp.loc4;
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
