// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_surface_tangent.frag.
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
    uint s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u;
    uint s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u;
    uint s32 = 0u, s33 = 0u, s36 = 0u, s37 = 0u, s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u;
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
    s36 = exec_lo;
    s37 = 0u;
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
        v2 = u(attr4.z);
    }
    {
        uint c_out = exec_lo != 0u && (f(v3) > f(v2)) ? 1u : 0u;
        s14 = c_out;
        s15 = 0u;
    }
    {
        uint m_out = ((s14 & 1u) & (exec_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = ((s36 & 1u) & (~(vcc_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        s36 = m_out;
        s37 = 0u;
    }
    if (!(scc == 0u)) {
        exec_lo = s36;
        scc = 1u;
        s24 = PfxWord(pixel_constants, uint(16));
        s25 = PfxWord(pixel_constants, uint(17));
        s26 = PfxWord(pixel_constants, uint(18));
        s27 = PfxWord(pixel_constants, uint(19));
        if (exec_lo != 0u) {
            v2 = u(attr1.x);
            v26 = s24;
            v26 = u(f(s26) * f(v2) + f(v26));
            v3 = u(attr3.x);
            v27 = s25;
        }
        {
            uint c_out = exec_lo != 0u && (0x0u == v5) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v5 = u(f(v26));
            v14 = (vcc_lo & 1u) != 0u ? (v3 ^ 0x80000000u) : v3;
            v3 = u(attr3.y);
            v15 = (vcc_lo & 1u) != 0u ? (v3 ^ 0x80000000u) : v3;
            v3 = u(attr3.z);
            v11 = (vcc_lo & 1u) != 0u ? (v3 ^ 0x80000000u) : v3;
            v3 = u(attr1.z);
        }
        s16 = PfxWord(pixel_constants, uint(33));
        if (exec_lo != 0u) {
            v7 = u(f(v26) + ddx_coarse(f(v26)));
            v9 = u(f(v26) + ddy_coarse(f(v26)));
            v4 = u(f(s16) * f(v3));
            v3 = u(attr1.w);
            v3 = u(f(s16) * f(v3));
            v7 = u(f(v7) - f(v5));
            v9 = u(f(v9) - f(v5));
            v5 = u(attr1.y);
            v27 = u(f(s27) * f(v5) + f(v27));
            v12 = u(f(v27));
            v8 = u(f(v27) + ddx_coarse(f(v27)));
            v10 = u(f(v27) + ddy_coarse(f(v27)));
            v8 = u(f(v8) - f(v12));
            v10 = u(f(v10) - f(v12));
            v12 = u(f(v14) * f(v14));
            v12 = u(f(v15) * f(v15) + f(v12));
            v12 = u(f(v11) * f(v11) + f(v12));
            v16 = u(1.0 / sqrt(f(v12)));
            v13 = u(f(v16) * f(v11));
            v11 = 0xc0c00000u;
            v11 = u(f(v11) * f(v13) + f(0x41600000u));
            v20 = cvt_i32(f(v11));
            v11 = u(float(int(v20)));
            v22 = u(1.0 / f(v11));
            v23 = u(f(v22) * f(v4));
            v24 = u(f(v22) * f(v3));
        }
        {
            uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v20) ? 1u : 0u;
            if (exec_lo != 0u) v25 = 0x1u + v20;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v11 = v26;
            v12 = v27;
            v17 = 0x0u;
            v21 = 0x3f800000u;
            v18 = 0x3f800000u;
            v19 = 0x0u;
        }
        s32 = exec_lo;
        s33 = 0u;
        bool again_2 = false;
        do {
            again_2 = false;
            {
                uint c_out = exec_lo != 0u && (int(v17) < int(v20)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
                exec_lo = c_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v11 = u(f(v11) - f(v23));
                    v12 = u(f(v12) - f(v24));
                    {
                        float4 t_out = normal_map == 0u ? float4(0.50196, 0.50196, 1.0, 1.0) :
                            PfxSampleGrad(normal_map, SMP_LINEAR_REPEAT, float2(f(v11), f(v12)), float2(f(v7), f(v8)), float2(f(v9), f(v10)));
                        v19 = u(t_out.w);
                    }
                    v18 = u(f(v18) - f(v22));
                }
                {
                    uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v17) ? 1u : 0u;
                    if (exec_lo != 0u) v17 = 0x1u + v17;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                {
                    uint c_out = exec_lo != 0u && (f(v19) > f(v18)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v17 = (vcc_lo & 1u) != 0u ? v25 : v17;
                    v21 = (vcc_lo & 1u) != 0u ? v21 : v19;
                }
                if (true) { pc = 2; again_2 = true; }
            }
        } while (again_2);
        exec_lo = s32;
        if (exec_lo != 0u) {
            v7 = u(f(v22) + f(v18));
            v9 = u(f(v7) - f(v21));
            v10 = u(f(v18) - f(v19));
        }
        {
            uint c_out = exec_lo != 0u && (f(v9) != f(v10)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v8 = u(f(v9) - f(v10));
            v11 = 0x0u;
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
                v2 = u(f(v18) * f(v9));
                v8 = u(1.0 / f(v8));
                v2 = u(f(v7) * -f(v10) + f(v2));
                v11 = u(f(v2) * f(v8));
            }
        }
        exec_lo = s28;
        if (exec_lo != 0u) {
            v7 = u(1.0 - f(v11));
        }
        s20 = PfxWord(pixel_constants, uint(8));
        s21 = PfxWord(pixel_constants, uint(9));
        s22 = PfxWord(pixel_constants, uint(10));
        s23 = PfxWord(pixel_constants, uint(11));
        if (exec_lo != 0u) {
            v26 = u(f(v4) * -f(v7) + f(v26));
            v4 = u(1.0 / f(s26));
            v20 = u(f(v4) * f(v26));
            v10 = u(-f(v7) * f(v3) + f(v27));
            v2 = u(1.0 / f(s27));
            v7 = u(f(v2) * f(v10));
            v3 = s20;
            v20 = u(-f(s24) * f(v4) + f(v20));
            v8 = bfe_u(v6, 0x8u, 0x1u);
            v4 = s21;
            v3 = u(f(s22) * f(v20) + f(v3));
            v7 = u(-f(s25) * f(v2) + f(v7));
            v2 = (0x1u & v8) | (~0x1u & v3);
            v3 = u(f(s23) * f(v7) + f(v4));
            {
                float4 t_out = PfxSample(color_map, SMP_LINEAR_REPEAT, float2(f(v2), f(v3)));
                v2 = u(t_out.x);
                v3 = u(t_out.y);
                v4 = u(t_out.z);
                v5 = u(t_out.w);
            }
        }
        s40 = PfxWord(pixel_constants, uint(0));
        s41 = PfxWord(pixel_constants, uint(1));
        s42 = PfxWord(pixel_constants, uint(2));
        s43 = PfxWord(pixel_constants, uint(3));
        {
            uint c_out = exec_lo != 0u && (f(s43) > f(v5)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((vcc_lo & 1u) & (s28 & 1u));
            scc = m_out != 0u ? 1u : 0u;
            vcc_lo = m_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((s36 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s36 = m_out;
            s37 = 0u;
        }
        if (!(scc == 0u)) {
            exec_lo = s36;
            scc = 1u;
            {
                uint m_out = ((s14 & 1u) & (exec_lo & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((s36 & 1u) & (~(vcc_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s36 = m_out;
                s37 = 0u;
            }
            if (!(scc == 0u)) {
                exec_lo = s36;
                scc = 1u;
                if (exec_lo != 0u) {
                    v11 = u(attr0.w);
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 < f(v11)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v9 = (0x1u & v8) | (~0x1u & v26);
                    v18 = u(attr0.x);
                }
                s24 = PfxWord(pixel_constants, uint(24));
                s25 = PfxWord(pixel_constants, uint(25));
                s26 = PfxWord(pixel_constants, uint(26));
                s27 = PfxWord(pixel_constants, uint(27));
                if (exec_lo != 0u) {
                    v21 = u(attr0.z);
                    v5 = s25;
                    v6 = u(f(s27) * f(v7) + f(v5));
                    v7 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v11)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v5 = s24;
                    v5 = u(f(s26) * f(v20) + f(v5));
                    v5 = (0x1u & v8) | (~0x1u & v5);
                    v8 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
                }
                {
                    uint c_out = exec_lo != 0u && (v8 > v7) ? 1u : 0u;
                    if (exec_lo != 0u) v11 = v7 - v8;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    {
                        float4 t_out = PfxSample(mask, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)));
                        v5 = u(t_out.x);
                        v6 = u(t_out.y);
                        v7 = u(t_out.z);
                        v8 = u(t_out.w);
                    }
                    v17 = u(f(v16) * f(v15));
                    v15 = u(f(v18) * f(v18));
                    v27 = u(attr2.z);
                    v20 = u(float(int(v11)));
                    {
                        float4 t_out = normal_map == 0u ? float4(0.50196, 0.50196, 1.0, 1.0) :
                            PfxSample(normal_map, SMP_LINEAR_REPEAT, float2(f(v9), f(v10)));
                        v9 = u(t_out.x);
                        v10 = u(t_out.y);
                        v11 = u(t_out.z);
                    }
                    v19 = u(f(v16) * f(v14));
                    v14 = u(attr0.y);
                    v15 = u(f(v14) * f(v14) + f(v15));
                    v15 = u(f(v21) * f(v21) + f(v15));
                    v15 = u(1.0 / sqrt(f(v15)));
                    v21 = u(f(v21) * f(v15));
                    v22 = u(f(v14) * f(v15));
                    v14 = u(f(v17) * f(v21));
                    v23 = u(f(v18) * f(v15));
                    v26 = u(f(v13) * f(v23));
                    v14 = u(f(v22) * -f(v13) + f(v14));
                    v25 = u(f(v14) * f(v20));
                    v14 = u(f(v19) * f(v22));
                    v26 = u(f(v21) * -f(v19) + f(v26));
                    v26 = u(f(v26) * f(v20));
                    v14 = u(f(v23) * -f(v17) + f(v14));
                    v24 = u(f(v14) * f(v20));
                    v2 = u(f(s40) * f(v2));
                    v12 = u(attr2.x);
                    v18 = u(attr3.w);
                    v16 = u(f(v2) * f(v12));
                }
                s16 = PfxWord(pixel_constants, uint(29));
                s17 = PfxWord(pixel_constants, uint(30));
                s18 = PfxWord(pixel_constants, uint(31));
                s19 = PfxWord(pixel_constants, uint(32));
                if (exec_lo != 0u) {
                    v14 = u(attr2.y);
                    v15 = u(f(v14) * f(v3));
                }
                {
                    uint c_out = exec_lo != 0u && (0.5 <= f(v16)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v14 = u(f(s41) * f(v15));
                    v4 = u(f(v27) * f(v4));
                    v3 = u(f(s42) * f(v4));
                    v20 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
                    v8 = u(f(s19) * f(v8));
                    v5 = u(f(s16) * f(v5));
                    v6 = u(f(s17) * f(v6));
                    v7 = u(f(s18) * f(v7));
                    v5 = packHalf2x16(float2(f(v5), f(v6)));
                    v6 = packHalf2x16(float2(f(v7), f(v8)));
                    v27 = u(2.0 * f(v9) + -1.0);
                    v9 = u(2.0 * f(v11) + -1.0);
                    v11 = u(2.0 * f(v10) + -1.0);
                    v10 = u(f(v27) * f(v23));
                    v10 = u(f(v11) * f(v25) + f(v10));
                    v10 = u(f(v9) * f(v19) + f(v10));
                    v19 = u(f(v27) * f(v21));
                    v21 = u(f(v27) * f(v22));
                    v21 = u(f(v11) * f(v26) + f(v21));
                    v21 = u(f(v9) * f(v17) + f(v21));
                    v19 = u(f(v11) * f(v24) + f(v19));
                    v11 = u(f(v13) * f(v9) + f(v19));
                    v9 = u(f(v10) * f(v10));
                    v9 = u(f(v21) * f(v21) + f(v9));
                    v9 = u(f(v11) * f(v11) + f(v9));
                    v13 = u(1.0 / sqrt(f(v9)));
                    v10 = u(f(v13) * f(v10));
                    v9 = u(f(v13) * f(v21));
                    v17 = u(f(v10) * f(v10));
                    v11 = u(-f(v13) * f(v11));
                    v17 = u(f(v9) * f(v9) + f(v17));
                    v13 = u(max(f(0x358637bdu), f(v17)));
                    v11 = u(0.5 * f(v11) + 0.5);
                    v13 = u(1.0 / sqrt(f(v13)));
                    v11 = u(sqrt(abs(f(v11))));
                    v17 = u(f(v13) * f(v11));
                    v8 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
                }
                {
                    uint c_out = exec_lo != 0u && (0.5 <= f(v14)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v11 = u(f(v17) * f(v10));
                    v10 = u(fma(-f(v18), 2.0, 2.0));
                    v13 = u(f(v18) * f(v16));
                    v20 = u(2.0 * f(v13) + f(v20));
                    v13 = u(2.0 * f(v13));
                    v20 = u(f(v13) * f(v8) + f(v20));
                    v17 = u(f(v17) * f(v9));
                    v9 = u(1.0 - f(v18));
                    v9 = u(f(v9) * f(v16));
                    v10 = u(-2.0 * f(v9) + f(v10));
                    v9 = u(attr4.x);
                    v0 = u(attr4.y);
                    v1 = u(f(v0) * f(v3));
                    v20 = u(f(v10) * f(v8) + f(v20));
                    v10 = u(f(v9) * f(v14));
                    v8 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
                    v20 = u(f(v12) * -f(v2) + f(v20));
                    v16 = u(0.5 * f(v20) + f(v16));
                    v7 = packHalf2x16(float2(f(v11), f(v17)));
                    v11 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
                }
                {
                    uint c_out = exec_lo != 0u && (0.5 <= f(v3)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v2 = u(2.0 * f(v10) + f(v11));
                    v10 = u(2.0 * f(v10));
                    v2 = u(f(v10) * f(v8) + f(v2));
                    v10 = u(fma(-f(v9), 2.0, 2.0));
                    v9 = u(1.0 - f(v9));
                    v9 = u(f(v9) * f(v14));
                    v10 = u(-2.0 * f(v9) + f(v10));
                    v9 = u(2.0 * f(v1));
                    v2 = u(f(v10) * f(v8) + f(v2));
                    v8 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
                    v8 = u(2.0 * f(v1) + f(v8));
                    v1 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x0u;
                    v8 = u(f(v9) * f(v1) + f(v8));
                    v9 = u(fma(-f(v0), 2.0, 2.0));
                    v0 = u(1.0 - f(v0));
                    v0 = u(f(v0) * f(v3));
                    v9 = u(-2.0 * f(v0) + f(v9));
                    v8 = u(f(v9) * f(v1) + f(v8));
                    v2 = u(f(s41) * -f(v15) + f(v2));
                    v8 = u(f(s42) * -f(v4) + f(v8));
                    v14 = u(0.5 * f(v2) + f(v14));
                    v3 = u(0.5 * f(v8) + f(v3));
                    v2 = packHalf2x16(float2(f(v16), f(v14)));
                    v0 = packHalf2x16(float2(f(v3), 1.0));
                }
                exec_lo = s36;
                if (exec_lo == 0u) discard;
                color2 = float4(unpackHalf2x16(v5), unpackHalf2x16(v6));
                if (exec_lo == 0u) discard;
                color1 = float4(unpackHalf2x16(v7), unpackHalf2x16(0u));
                if (exec_lo == 0u) discard;
                color0 = float4(unpackHalf2x16(v2), unpackHalf2x16(v0));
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
