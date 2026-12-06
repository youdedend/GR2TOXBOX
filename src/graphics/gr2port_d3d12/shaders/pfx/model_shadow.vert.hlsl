// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/model_shadow.vert.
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
static uint pfx_vertex_index;
static uint pfx_instance_index;
static uint draw_index;
static float4 pfx_position;
static float4 attr0;
struct PfxVsOut {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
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
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u, v36 = 0u, v37 = 0u, v38 = 0u, v39 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u;
    uint s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u;
    uint s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u;
    uint s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u;
    uint s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s46 = 0u, s47 = 0u;
    uint s48 = 0u, s49 = 0u, s50 = 0u, s51 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef particle = particle_address;
    ArenaRef emitter = emitter_address;
    ArenaRef effect = effect_address;
    ArenaRef description = description_address;
    ArenaRef material = material_address;
    draw_index = uint(pfx_base_instance) >> 20;
    ArenaRef draw_block = ArenaAdd(draws_address, draw_index * 1192u);
    v0 = uint(pfx_vertex_index);
    v3 = uint(pfx_instance_index) & 0xfffffu;
    pfx_position = float4(0.0, 0.0, 0.0, 0.0);
    ArenaRef model_block = ArenaAdd(draws_address, draw_index * 1192u + 368u);
    ArenaRef vertex_constants = ArenaAdd(draws_address, draw_index * 1192u + 464u);
    EffectMesh mesh = LoadEffectMesh(ArenaAdd(draws_address, draw_index * 1192u + 384u));
    const float3 mesh_position = PfxMeshPosition(mesh, pfx_vertex_index);
    v4 = u(mesh_position.x);
    v5 = u(mesh_position.y);
    v6 = u(mesh_position.z);
    if (exec_lo != 0u) {
        v24 = 0x0u;
        v19 = 0x0u;
        v20 = 0x0u;
        v21 = 0x0u;
        v10 = 0x0u;
        v9 = 0x0u;
    }
    s14 = PfxWord(draw_block, uint(80));
    if (exec_lo != 0u) {
        v8 = 0x0u;
        v7 = 0x0u;
        v23 = abs_diff(s14, 0x0u) + v3;
        {
            uint b_at = (v23 * 64u + 16u) >> 2;
            v11 = PfxWord(particle, uint(b_at + 0u));
            v12 = PfxWord(particle, uint(b_at + 1u));
            v13 = PfxWord(particle, uint(b_at + 2u));
            v14 = PfxWord(particle, uint(b_at + 3u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (!(f(v14) <= 0.0)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint s_in = (vcc_lo & 1u);
        uint s_old = exec_lo;
        exec_lo = (s_in & exec_lo);
        scc = exec_lo != 0u ? 1u : 0u;
        s48 = s_old;
        s49 = 0u;
    }
    if (!(exec_lo == 0u)) {
        if (exec_lo != 0u) {
            v2 = 0x0u;
        }
        s14 = exec_lo;
        s15 = 0u;
        exec_lo = s14;
        {
            uint c_out = exec_lo != 0u && (0x0u >= v2) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (exec_lo != 0u) {
            {
                uint b_at = (v23 * 64u + 48u) >> 2;
                v0 = PfxWord(particle, uint(b_at + 0u));
                v1 = PfxWord(particle, uint(b_at + 1u));
            }
        }
        s16 = PfxWord(model_block, uint(0));
        s17 = PfxWord(model_block, uint(1));
        s0 = PfxWord(draw_block, uint(84));
        s1 = PfxWord(draw_block, uint(85));
        s2 = PfxWord(draw_block, uint(86));
        s3 = PfxWord(draw_block, uint(87));
        {
            uint c_out = exec_lo != 0u && (f(s16) > 1.0) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v2 = (vcc_lo & 1u) != 0u ? 0x1u : 0x2u;
        }
        {
            uint c_out = exec_lo != 0u && (s3 > 0xffffffffu - v1) ? 1u : 0u;
            if (exec_lo != 0u) v30 = s3 + v1;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        exec_lo = s14;
        {
            uint c_out = exec_lo != 0u && (0x1u >= v2) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (!((vcc_lo & 1u) == 0u)) {
            if (exec_lo != 0u) {
                v3 = 0xffffu & v3;
            }
            vcc_lo = 0x100u;
            if (exec_lo != 0u) {
                v3 = uint(sext24(v3) * sext24(vcc_lo));
                v3 = u(float(v3));
                v11 = u(float(v30));
                v3 = u(f(v11) + f(v3));
                v3 = cvt_u32(f(v3));
                v3 = 0xc6395u ^ v3;
                v3 = u(float(v3));
                v11 = u(f(0x3ac01c14u) * f(v3));
                v11 = u(frac(abs(f(v11))));
                v3 = u(f(0x3b800000u) * f(v3));
                v11 = u(f(0x402a91b9u) * f(v11));
            }
            {
                uint c_out = exec_lo != 0u && (0.0 > f(v3)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v3 = (vcc_lo & 1u) != 0u ? (v11 ^ 0x80000000u) : v11;
                v11 = u(-1.0 + f(s16));
                v3 = u(f(v3) * f(v11));
                v11 = 0x3ec01c14u;
                v3 = u(f(v11) * -f(v3) + f(s17));
            }
            {
                uint c_out = exec_lo != 0u && (abs(f(v3)) >= 0.5) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((s14 & 1u) & (~(vcc_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s14 = m_out;
                s15 = 0u;
            }
        }
        exec_lo = s14;
        {
            uint c_out = exec_lo != 0u && (0x2u >= v2) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (!((vcc_lo & 1u) == 0u)) {
            if (exec_lo != 0u) {
                v25 = 0xffffffu & v0;
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v25) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            {
                uint s_in = (vcc_lo & 1u);
                uint s_old = exec_lo;
                exec_lo = (s_in & exec_lo);
                scc = exec_lo != 0u ? 1u : 0u;
                s50 = s_old;
                s51 = 0u;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    {
                        uint b_at = (v25 * 128u + 40u) >> 2;
                        v0 = PfxWord(emitter, uint(b_at + 0u));
                    }
                }
                {
                    uint c_out = exec_lo != 0u && (0x0u == v0) ? 1u : 0u;
                    s0 = c_out;
                    s1 = 0u;
                }
                {
                    uint c_out = exec_lo != 0u && (0x1u == v0) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                {
                    uint m_out = ((vcc_lo & 1u) | (s0 & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    vcc_lo = m_out;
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
                        v0 = 0xc6395u ^ v1;
                        v0 = u(float(v0));
                        v1 = u(f(0x3ac01c14u) * f(v0));
                        v1 = u(frac(abs(f(v1))));
                        v1 = u(f(0x402a91b9u) * f(v1));
                        v0 = u(f(0x3b800000u) * f(v0));
                        {
                            uint b_at = (v25 * 128u + 32u) >> 2;
                            v26 = PfxWord(emitter, uint(b_at + 0u));
                        }
                    }
                    {
                        uint c_out = exec_lo != 0u && (0.0 > f(v0)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v11 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                        {
                            uint b_at = (v26 * 256u + 160u) >> 2;
                            v0 = PfxWord(description, uint(b_at + 0u));
                            v1 = PfxWord(description, uint(b_at + 1u));
                            v2 = PfxWord(description, uint(b_at + 2u));
                            v3 = PfxWord(description, uint(b_at + 3u));
                        }
                        {
                            uint b_at = (v26 * 256u + 144u) >> 2;
                            v15 = PfxWord(description, uint(b_at + 0u));
                            v16 = PfxWord(description, uint(b_at + 1u));
                            v17 = PfxWord(description, uint(b_at + 2u));
                            v18 = PfxWord(description, uint(b_at + 3u));
                        }
                        v0 = u(f(v3) - f(v18));
                        v0 = u(f(v11) * f(v0));
                        v0 = u(f(v0) * f(0x3ec01c14u) + f(v18));
                        v31 = u(f(v0) - f(v14));
                        v0 = u(1.0 / f(v0));
                        v22 = u(f(v0) * f(v31));
                    }
                    {
                        uint c_out = exec_lo != 0u && (!(f(v22) < 0.0)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    if (!(exec_lo == 0u)) {
                        {
                            uint c_out = exec_lo != 0u && (!(f(v22) > 1.0)) ? 1u : 0u;
                            vcc_lo = c_out;
                            vcc_hi = 0u;
                            exec_lo = c_out;
                        }
                        if (!(exec_lo == 0u)) {
                            {
                                uint c_out = exec_lo != 0u && (0xd80u > 0xffffffffu - v30) ? 1u
                                    : 0u;
                                if (exec_lo != 0u) v0 = 0xd80u + v30;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v0 = 0xc6395u ^ v0;
                                v0 = u(float(v0));
                                v1 = u(f(0x3b800000u) * f(v0));
                                v0 = u(f(0x3ac01c14u) * f(v0));
                                v0 = u(frac(abs(f(v0))));
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 > f(v1)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v1 = u(f(0x402a91b9u) * f(v0));
                                {
                                    uint b_at = (v25 * 128u + 36u) >> 2;
                                    v0 = PfxWord(emitter, uint(b_at + 0u));
                                }
                                v1 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                                v3 = u(f(0x3ec01c14u) * f(v1));
                                {
                                    uint b_at = (v0 * 192u + 180u) >> 2;
                                    v0 = PfxWord(effect, uint(b_at + 0u));
                                }
                                v24 = v0 << (0x6u & 31u);
                                v32 = abs_diff(s3, 0x0u) + v24;
                                {
                                    uint b_at = (v32 * 560u + 496u) >> 2;
                                    v0 = PfxWord(material, uint(b_at + 0u));
                                }
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v0) ? 1u : 0u;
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
                                if (exec_lo != 0u) {
                                    v0 = abs_diff(v0, 0x0u) + v24;
                                    v2 = 0x7ffu & v0;
                                    v1 = abs_diff(0x1u, 0x0u) + v2;
                                    v1 = u(float(v1));
                                    v2 = u(float(v2));
                                    v7 = v0 >> (0xbu & 31u);
                                    v8 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    {
                                        uint b_at = (v32 * 560u + 512u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v1 = u(clamp(f(v8) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v2 = u(clamp(f(v8) * f(v2) + f(vcc_lo), 0.0, 1.0));
                                    v8 = v7 << (0x6u & 31u);
                                    v7 = u(f(v1) - f(v2));
                                    v1 = u(float(v8));
                                    v8 = u(clamp(max(0.0, f(v22)), 0.0, 1.0));
                                    v1 = u(f(v8) * f(0x427c0000u) + f(v1));
                                    v8 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v8) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(f(v0) * f(v7));
                                    v0 = u(f(v0) * f(v3) + f(v2));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v19 = u(t_out.x);
                                        v20 = u(t_out.y);
                                        v21 = u(t_out.z);
                                    }
                                }
                            }
                            {
                                uint m_out = ((s14 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    {
                                        uint b_at = (v32 * 560u + 112u) >> 2;
                                        v7 = PfxWord(material, uint(b_at + 0u));
                                        v8 = PfxWord(material, uint(b_at + 1u));
                                        v9 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    {
                                        uint b_at = (v32 * 560u + 96u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    v7 = u(f(v7) - f(v0));
                                    v8 = u(f(v8) - f(v1));
                                    v9 = u(f(v9) - f(v2));
                                    v19 = u(f(v7) * f(v3) + f(v0));
                                    v20 = u(f(v8) * f(v3) + f(v1));
                                    v21 = u(f(v9) * f(v3) + f(v2));
                                }
                            }
                            exec_lo = s14;
                            {
                                uint c_out = exec_lo != 0u && (0x4d2u > 0xffffffffu - v30) ? 1u
                                    : 0u;
                                if (exec_lo != 0u) v0 = 0x4d2u + v30;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v0 = 0xc6395u ^ v0;
                                v2 = u(float(v0));
                                v1 = u(f(0x3ac01c14u) * f(v2));
                                {
                                    uint b_at = (v32 * 560u + 500u) >> 2;
                                    v0 = PfxWord(material, uint(b_at + 0u));
                                }
                                v2 = u(f(0x3b800000u) * f(v2));
                                v1 = u(frac(abs(f(v1))));
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 > f(v2)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v1 = u(f(0x402a91b9u) * f(v1));
                                v1 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                                v11 = u(f(0x3ec01c14u) * f(v1));
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v0) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                                exec_lo = c_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v0 = abs_diff(v0, 0x0u) + v24;
                                    v2 = 0x7ffu & v0;
                                    v1 = abs_diff(0x1u, 0x0u) + v2;
                                    v1 = u(float(v1));
                                    v2 = u(float(v2));
                                    v3 = v0 >> (0xbu & 31u);
                                    v7 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    {
                                        uint b_at = (v32 * 560u + 516u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v1 = u(clamp(f(v7) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v2 = u(clamp(f(v7) * f(v2) + f(vcc_lo), 0.0, 1.0));
                                    v7 = v3 << (0x6u & 31u);
                                    v3 = u(f(v1) - f(v2));
                                    v1 = u(float(v7));
                                    v7 = u(clamp(max(0.0, f(v22)), 0.0, 1.0));
                                    v1 = u(f(v7) * f(0x427c0000u) + f(v1));
                                    v7 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v7) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(f(v0) * f(v3));
                                    v0 = u(f(v0) * f(v11) + f(v2));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v7 = u(t_out.x);
                                        v8 = u(t_out.y);
                                        v9 = u(t_out.z);
                                        v10 = u(t_out.w);
                                    }
                                }
                            }
                            {
                                uint m_out = ((s14 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    {
                                        uint b_at = (v32 * 560u + 80u) >> 2;
                                        v7 = PfxWord(material, uint(b_at + 0u));
                                        v8 = PfxWord(material, uint(b_at + 1u));
                                        v9 = PfxWord(material, uint(b_at + 2u));
                                        v10 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v32 * 560u + 64u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v7 = u(f(v7) - f(v0));
                                    v8 = u(f(v8) - f(v1));
                                    v9 = u(f(v9) - f(v2));
                                    v10 = u(f(v10) - f(v3));
                                    v7 = u(f(v7) * f(v11) + f(v0));
                                    v8 = u(f(v8) * f(v11) + f(v1));
                                    v9 = u(f(v9) * f(v11) + f(v2));
                                    v10 = u(f(v10) * f(v11) + f(v3));
                                }
                            }
                            exec_lo = s14;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v26 * 256u + 12u) >> 2;
                                    v11 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v25 * 128u) >> 2;
                                    v0 = PfxWord(emitter, uint(b_at + 0u));
                                    v1 = PfxWord(emitter, uint(b_at + 1u));
                                    v2 = PfxWord(emitter, uint(b_at + 2u));
                                    v3 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v11 = 0x100u & v11;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v11) ? 1u : 0u;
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
                                    v20 = u(f(v3) * f(v20));
                                    v3 = 0x3f800000u;
                                    {
                                        uint b_at = (v25 * 128u + 96u) >> 2;
                                        v11 = PfxWord(emitter, uint(b_at + 0u));
                                        v12 = PfxWord(emitter, uint(b_at + 1u));
                                    }
                                    v21 = u(f(v21) * f(v12));
                                    v19 = u(f(v19) * f(v12));
                                }
                            }
                            exec_lo = vcc_lo;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v26 * 256u + 196u) >> 2;
                                    v15 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v23 * 64u + 32u) >> 2;
                                    v11 = PfxWord(particle, uint(b_at + 0u));
                                    v12 = PfxWord(particle, uint(b_at + 1u));
                                    v13 = PfxWord(particle, uint(b_at + 2u));
                                    v14 = PfxWord(particle, uint(b_at + 3u));
                                }
                            }
                            s32 = PfxWord(draw_block, uint(68));
                            s33 = PfxWord(draw_block, uint(69));
                            s34 = PfxWord(draw_block, uint(70));
                            s35 = PfxWord(draw_block, uint(71));
                            s36 = PfxWord(draw_block, uint(72));
                            s37 = PfxWord(draw_block, uint(73));
                            s38 = PfxWord(draw_block, uint(74));
                            s39 = PfxWord(draw_block, uint(75));
                            if (exec_lo != 0u) {
                                v15 = 0xffu & v15;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x5u != v15) ? 1u : 0u;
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
                                {
                                    uint c_out = exec_lo != 0u && (0x2u != v15) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint s_in = (vcc_lo & 1u);
                                    uint s_old = exec_lo;
                                    exec_lo = (s_in & exec_lo);
                                    scc = exec_lo != 0u ? 1u : 0u;
                                    s0 = s_old;
                                    s1 = 0u;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x3u != v15) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v28 = 0x0u;
                                        v27 = 0x0u;
                                        v35 = 0x0u;
                                        v29 = 0x3f800000u;
                                    }
                                    {
                                        uint s_in = (vcc_lo & 1u);
                                        uint s_old = exec_lo;
                                        exec_lo = (s_in & exec_lo);
                                        scc = exec_lo != 0u ? 1u : 0u;
                                        s2 = s_old;
                                        s3 = 0u;
                                    }
                                    if (!(exec_lo == 0u)) {
                                        if (exec_lo != 0u) {
                                            v14 = u(f(v11) * f(v11));
                                            v14 = u(f(v12) * f(v12) + f(v14));
                                            v14 = u(f(v13) * f(v13) + f(v14));
                                            v14 = u(1.0 / sqrt(f(v14)));
                                            v15 = u(f(v14) * f(v12));
                                        }
                                        vcc_lo = 0x3f7fff58u;
                                        {
                                            uint c_out = exec_lo != 0u && (!(f(v15) >=
                                                f(vcc_lo))) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!(exec_lo == 0u)) {
                                            if (exec_lo != 0u) {
                                                v28 = 0x3f800000u;
                                            }
                                            vcc_lo = 0xbf7fff58u;
                                            if (exec_lo != 0u) {
                                                v29 = 0x0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v15) <=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v12 = u(f(v14) * f(v13));
                                                    v13 = u(0.5 * f(v15) + 0.5);
                                                    v11 = u(-f(v11) * f(v14) + 0.0);
                                                    v14 = u(f(v12) * f(v12));
                                                    v29 = u(sqrt(f(v13)));
                                                    v15 = u(2.0 * f(v29));
                                                    v14 = u(f(v11) * f(v11) + f(v14));
                                                    v13 = u(1.0 / sqrt(f(v14)));
                                                    v14 = u(sqrt(f(v14)));
                                                    v15 = u(1.0 / f(v15));
                                                    v12 = u(f(v13) * f(v12));
                                                    v14 = u(f(v14) * f(v15));
                                                    v11 = u(f(v11) * f(v13));
                                                    v28 = u(f(v12) * f(v14));
                                                    v35 = u(f(v11) * f(v14));
                                                }
                                            }
                                        }
                                    }
                                    exec_lo = s2;
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (~(exec_lo & 1u) & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    exec_lo = m_out;
                                }
                                if (!(exec_lo == 0u)) {
                                    if (exec_lo != 0u) {
                                        v13 = u(0.5 * f(v14));
                                        v14 = u(f(0x3e22f983u) * f(v13));
                                        v15 = u(-f(v11) * f(v11) + 1.0);
                                        v13 = u(frac(f(v14)));
                                        v15 = u(f(v12) * -f(v12) + f(v15));
                                        v13 = u(sin(6.283185307 * f(v13)));
                                        v15 = u(sqrt(f(v15)));
                                        v14 = u(frac(abs(f(v14))));
                                        v28 = u(f(v11) * f(v13));
                                        v27 = u(f(v12) * f(v13));
                                        v35 = u(f(v13) * f(v15));
                                        v29 = u(cos(6.283185307 * f(v14)));
                                    }
                                }
                                exec_lo = s0;
                            }
                            {
                                uint m_out = ((s14 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v14 = 0x3c0efa35u;
                                    v18 = u(f(v14) * f(v12) + f(0x3fc90fdbu));
                                    v17 = u(f(v14) * f(v11) + f(0x3fc90fdbu));
                                    v15 = u(f(0x3c0efa35u) * f(v12));
                                    v16 = u(f(0x3c0efa35u) * f(v11));
                                    v11 = u(f(0x3e22f983u) * f(v18));
                                    v12 = u(f(0x3e22f983u) * f(v17));
                                    v14 = u(f(v14) * f(v13) + f(0x3fc90fdbu));
                                    v15 = u(f(0x3e22f983u) * f(v15));
                                    v16 = u(f(0x3e22f983u) * f(v16));
                                    v13 = u(f(0x3c0efa35u) * f(v13));
                                    v11 = u(frac(f(v11)));
                                    v12 = u(frac(f(v12)));
                                    v17 = u(f(0x3e22f983u) * f(v14));
                                    v18 = u(frac(f(v15)));
                                    v27 = u(frac(f(v16)));
                                    v13 = u(f(0x3e22f983u) * f(v13));
                                    v14 = u(sin(6.283185307 * f(v11)));
                                    v15 = u(sin(6.283185307 * f(v12)));
                                    v11 = u(frac(f(v17)));
                                    v16 = u(sin(6.283185307 * f(v18)));
                                    v17 = u(sin(6.283185307 * f(v27)));
                                    v12 = u(frac(f(v13)));
                                    v13 = u(f(v14) * f(v15));
                                    v11 = u(sin(6.283185307 * f(v11)));
                                    v12 = u(sin(6.283185307 * f(v12)));
                                    v14 = u(f(v14) * f(v17));
                                    v15 = u(f(v16) * f(v15));
                                    v28 = u(f(v11) * f(v13));
                                    v16 = u(f(v16) * f(v17));
                                    v27 = u(f(v11) * f(v14));
                                    v35 = u(f(v11) * f(v15));
                                    v29 = u(f(v12) * f(v13));
                                    v28 = u(f(v16) * f(v12) + f(v28));
                                    v27 = u(f(v15) * f(v12) + f(v27));
                                    v35 = u(f(v14) * f(v12) + f(v35));
                                    v29 = u(f(v16) * f(v11) + f(v29));
                                }
                            }
                            exec_lo = s14;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v23 * 64u) >> 2;
                                    v15 = PfxWord(particle, uint(b_at + 0u));
                                    v16 = PfxWord(particle, uint(b_at + 1u));
                                    v17 = PfxWord(particle, uint(b_at + 2u));
                                    v18 = PfxWord(particle, uint(b_at + 3u));
                                }
                                {
                                    uint b_at = (v32 * 560u + 544u) >> 2;
                                    v23 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v26 * 256u + 72u) >> 2;
                                    v33 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v25 * 128u + 16u) >> 2;
                                    v11 = PfxWord(emitter, uint(b_at + 0u));
                                    v12 = PfxWord(emitter, uint(b_at + 1u));
                                    v13 = PfxWord(emitter, uint(b_at + 2u));
                                    v14 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v4 = u(f(v4) * f(v18));
                                v21 = u(f(v18) * f(v21));
                                v18 = u(f(v18) * f(v20));
                                v19 = u(f(v4) * f(v19));
                                v4 = u(f(v21) * f(v6));
                                v18 = u(f(v18) * f(v5));
                                v6 = u(f(v35) * f(v19));
                                v20 = u(f(v28) * f(v18));
                                v21 = u(f(v27) * f(v4));
                                v5 = u(-f(v28) * f(v4) + f(v6));
                                v6 = u(-f(v27) * f(v19) + f(v20));
                                v21 = u(f(v18) * -f(v35) + f(v21));
                                v20 = u(f(v29) * f(v19) + f(v21));
                                v5 = u(f(v18) * f(v29) + f(v5));
                                v6 = u(f(v4) * f(v29) + f(v6));
                                v26 = u(-f(v35) * f(v5));
                                v34 = u(f(v28) * f(v19));
                                v25 = u(-f(v28) * f(v6));
                                v19 = u(-f(v27) * f(v20));
                                v21 = 0x8u & v23;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v21) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v26 = u(f(v6) * f(v27) + f(v26));
                                v34 = u(f(v18) * f(v27) + f(v34));
                                v18 = u(f(v35) * f(v20) + f(v25));
                                v19 = u(f(v5) * f(v28) + f(v19));
                                v4 = u(f(v35) * f(v4) + f(v34));
                                v26 = u(f(v20) * f(v29) + f(v26));
                                v18 = u(f(v5) * f(v29) + f(v18));
                                v19 = u(f(v6) * f(v29) + f(v19));
                                v34 = u(f(v4) * f(v28) + f(v26));
                                v36 = u(f(v4) * f(v27) + f(v18));
                                v35 = u(f(v4) * f(v35) + f(v19));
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
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v33) ? 1u : 0u;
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
                                        v5 = u(f(v15) * f(v13));
                                        v6 = u(f(v11) * f(v16));
                                        v18 = u(f(v17) * f(v12));
                                        v4 = u(-f(v11) * f(v17) + f(v5));
                                        v5 = u(-f(v15) * f(v12) + f(v6));
                                        v18 = u(f(v13) * -f(v16) + f(v18));
                                        v6 = u(f(v15) * f(v14) + f(v18));
                                        v4 = u(f(v14) * f(v16) + f(v4));
                                        v5 = u(f(v14) * f(v17) + f(v5));
                                        v18 = u(-f(v13) * f(v4));
                                        v20 = u(f(v11) * f(v15));
                                        v19 = u(-f(v11) * f(v5));
                                        v15 = u(-f(v12) * f(v6));
                                        v18 = u(f(v5) * f(v12) + f(v18));
                                        v20 = u(f(v12) * f(v16) + f(v20));
                                        v16 = u(f(v13) * f(v6) + f(v19));
                                        v15 = u(f(v4) * f(v11) + f(v15));
                                        v18 = u(f(v6) * f(v14) + f(v18));
                                        v20 = u(f(v13) * f(v17) + f(v20));
                                        v16 = u(f(v4) * f(v14) + f(v16));
                                        v15 = u(f(v5) * f(v14) + f(v15));
                                        v5 = u(f(v20) * f(v13) + f(v15));
                                        v18 = u(f(v20) * f(v11) + f(v18));
                                        v16 = u(f(v12) * f(v20) + f(v16));
                                        v15 = u(f(v3) * f(v18) + f(v0));
                                        v16 = u(f(v3) * f(v16) + f(v1));
                                        v17 = u(f(v3) * f(v5) + f(v2));
                                    }
                                }
                                exec_lo = vcc_lo;
                                if (exec_lo != 0u) {
                                    v0 = u(1.0 / f(s34));
                                    v0 = u(-f(s38) * f(v0));
                                }
                                s40 = PfxWord(draw_block, uint(0));
                                s41 = PfxWord(draw_block, uint(1));
                                s42 = PfxWord(draw_block, uint(2));
                                s43 = PfxWord(draw_block, uint(3));
                                s44 = PfxWord(draw_block, uint(4));
                                s45 = PfxWord(draw_block, uint(5));
                                s46 = PfxWord(draw_block, uint(6));
                                s47 = PfxWord(draw_block, uint(7));
                                s0 = PfxWord(draw_block, uint(8));
                                s1 = PfxWord(draw_block, uint(9));
                                s2 = PfxWord(draw_block, uint(10));
                                s3 = PfxWord(draw_block, uint(11));
                                s16 = PfxWord(draw_block, uint(16));
                                s17 = PfxWord(draw_block, uint(17));
                                s18 = PfxWord(draw_block, uint(18));
                                s19 = PfxWord(draw_block, uint(19));
                                s20 = PfxWord(draw_block, uint(20));
                                s21 = PfxWord(draw_block, uint(21));
                                s22 = PfxWord(draw_block, uint(22));
                                s23 = PfxWord(draw_block, uint(23));
                                s24 = PfxWord(draw_block, uint(24));
                                s25 = PfxWord(draw_block, uint(25));
                                s26 = PfxWord(draw_block, uint(26));
                                s27 = PfxWord(draw_block, uint(27));
                                s28 = PfxWord(draw_block, uint(28));
                                s29 = PfxWord(draw_block, uint(29));
                                s30 = PfxWord(draw_block, uint(30));
                                s31 = PfxWord(draw_block, uint(31));
                                if (exec_lo != 0u) {
                                    v1 = u(f(s43) + f(v34));
                                    v2 = u(f(s47) + f(v36));
                                    v1 = u(f(s40) * f(v15) + f(v1));
                                    v4 = u(f(s3) + f(v35));
                                    v1 = u(f(s41) * f(v16) + f(v1));
                                    v2 = u(f(s44) * f(v15) + f(v2));
                                    v3 = s27;
                                    v1 = u(f(s42) * f(v17) + f(v1));
                                    v2 = u(f(s45) * f(v16) + f(v2));
                                    v4 = u(f(s0) * f(v15) + f(v4));
                                    v5 = u(f(s24) * f(v1) + f(v3));
                                    v3 = u(f(s1) * f(v16) + f(v4));
                                    v11 = s31;
                                    v6 = s23;
                                    v12 = s19;
                                    v2 = u(f(s46) * f(v17) + f(v2));
                                    v5 = u(f(s25) * f(v2) + f(v5));
                                    v3 = u(f(s2) * f(v17) + f(v3));
                                    v11 = u(f(s28) * f(v1) + f(v11));
                                    v6 = u(f(s20) * f(v1) + f(v6));
                                    v12 = u(f(s16) * f(v1) + f(v12));
                                    v19 = u(f(s26) * f(v3) + f(v5));
                                    v20 = u(f(s21) * f(v2) + f(v6));
                                    v11 = u(f(s29) * f(v2) + f(v11));
                                    v12 = u(f(s17) * f(v2) + f(v12));
                                    v24 = u(f(s30) * f(v3) + f(v11));
                                    v21 = u(f(s18) * f(v3) + f(v12));
                                    v19 = u(2.0 * f(v0) + f(v19));
                                    v20 = u(f(s22) * f(v3) + f(v20));
                                }
                            }
                            {
                                uint m_out = ((s14 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint c_out = exec_lo != 0u && (0x1a57u > 0xffffffffu - v30)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v4 = 0x1a57u + v30;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v4 = 0xc6395u ^ v4;
                                    v5 = u(float(v4));
                                    v4 = u(f(0x3ac01c14u) * f(v5));
                                    v6 = u(f(0x3b800000u) * f(v5));
                                    v4 = u(frac(abs(f(v4))));
                                    {
                                        uint b_at = (v32 * 560u + 504u) >> 2;
                                        v5 = PfxWord(material, uint(b_at + 0u));
                                    }
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v6)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v4 = u(f(0x402a91b9u) * f(v4));
                                    v4 = (vcc_lo & 1u) != 0u ? (v4 ^ 0x80000000u) : v4;
                                    v4 = u(f(0x3ec01c14u) * f(v4));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x0u != v5) ? 1u : 0u;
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
                                    if (exec_lo != 0u) {
                                        v6 = abs_diff(v5, 0x0u) + v24;
                                        v18 = 0x7ffu & v6;
                                        v5 = abs_diff(0x1u, 0x0u) + v18;
                                        v5 = u(float(v5));
                                        v18 = u(float(v18));
                                        v19 = v6 >> (0xbu & 31u);
                                        v20 = 0x3a000000u;
                                    }
                                    vcc_lo = 0x39800000u;
                                    if (exec_lo != 0u) {
                                        {
                                            uint b_at = (v32 * 560u + 520u) >> 2;
                                            v6 = PfxWord(material, uint(b_at + 0u));
                                        }
                                        v5 = u(clamp(f(v20) * f(v5) + f(vcc_lo), 0.0, 1.0));
                                        v18 = u(clamp(f(v20) * f(v18) + f(vcc_lo), 0.0, 1.0));
                                        v20 = v19 << (0x6u & 31u);
                                        v19 = u(f(v5) - f(v18));
                                        v5 = u(float(v20));
                                        v20 = u(clamp(max(0.0, f(v22)), 0.0, 1.0));
                                        v5 = u(f(v20) * f(0x427c0000u) + f(v5));
                                        v20 = 0x3a800000u;
                                    }
                                    vcc_lo = 0x3a000000u;
                                    if (exec_lo != 0u) {
                                        v5 = u(clamp(f(v20) * f(v5) + f(vcc_lo), 0.0, 1.0));
                                        v6 = u(f(v6) * f(v19));
                                        v4 = u(f(v6) * f(v4) + f(v18));
                                        {
                                            float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                                            v4 = u(t_out.x);
                                            v5 = u(t_out.y);
                                            v6 = u(t_out.z);
                                        }
                                    }
                                }
                                {
                                    uint m_out = ((s14 & 1u) & (~(exec_lo & 1u) & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    exec_lo = m_out;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x1a9eu > 0xffffffffu -
                                            v30) ? 1u : 0u;
                                        if (exec_lo != 0u) v5 = 0x1a9eu + v30;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v5 = 0xc6395u ^ v5;
                                        v5 = u(float(v5));
                                        v6 = u(f(0x3b800000u) * f(v5));
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0.0 > f(v6)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v5 = u(f(0x3ac01c14u) * f(v5));
                                        {
                                            uint b_at = (v32 * 560u + 160u) >> 2;
                                            v26 = PfxWord(material, uint(b_at + 0u));
                                            v27 = PfxWord(material, uint(b_at + 1u));
                                            v28 = PfxWord(material, uint(b_at + 2u));
                                            v29 = PfxWord(material, uint(b_at + 3u));
                                        }
                                        {
                                            uint b_at = (v32 * 560u + 144u) >> 2;
                                            v22 = PfxWord(material, uint(b_at + 0u));
                                            v23 = PfxWord(material, uint(b_at + 1u));
                                            v24 = PfxWord(material, uint(b_at + 2u));
                                            v25 = PfxWord(material, uint(b_at + 3u));
                                        }
                                        {
                                            uint b_at = (v32 * 560u + 128u) >> 2;
                                            v18 = PfxWord(material, uint(b_at + 0u));
                                            v19 = PfxWord(material, uint(b_at + 1u));
                                            v20 = PfxWord(material, uint(b_at + 2u));
                                            v21 = PfxWord(material, uint(b_at + 3u));
                                        }
                                        v5 = u(frac(abs(f(v5))));
                                        v5 = u(f(0x402a91b9u) * f(v5));
                                        v5 = (vcc_lo & 1u) != 0u ? (v5 ^ 0x80000000u) : v5;
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0x166fu > 0xffffffffu -
                                            v30) ? 1u : 0u;
                                        if (exec_lo != 0u) v6 = 0x166fu + v30;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v6 = 0xc6395u ^ v6;
                                        v6 = u(float(v6));
                                        v32 = u(f(0x3b800000u) * f(v6));
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0.0 > f(v32)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v6 = u(f(0x3ac01c14u) * f(v6));
                                        v6 = u(frac(abs(f(v6))));
                                        v6 = u(f(0x402a91b9u) * f(v6));
                                        v6 = (vcc_lo & 1u) != 0u ? (v6 ^ 0x80000000u) : v6;
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0x12ceu > 0xffffffffu -
                                            v30) ? 1u : 0u;
                                        if (exec_lo != 0u) v32 = 0x12ceu + v30;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v32 = 0xc6395u ^ v32;
                                        v32 = u(float(v32));
                                        v37 = u(f(0x3b800000u) * f(v32));
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0.0 > f(v37)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v32 = u(f(0x3ac01c14u) * f(v32));
                                        v32 = u(frac(abs(f(v32))));
                                        v32 = u(f(0x402a91b9u) * f(v32));
                                        v32 = (vcc_lo & 1u) != 0u ? (v32 ^ 0x80000000u) : v32;
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0xe9fu > 0xffffffffu -
                                            v30) ? 1u : 0u;
                                        if (exec_lo != 0u) v37 = 0xe9fu + v30;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0x2656u > 0xffffffffu -
                                            v30) ? 1u : 0u;
                                        if (exec_lo != 0u) v30 = 0x2656u + v30;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v37 = 0xc6395u ^ v37;
                                        v30 = 0xc6395u ^ v30;
                                        v38 = u(float(v37));
                                        v30 = u(float(v30));
                                        v37 = u(f(0x3ac01c14u) * f(v38));
                                        v38 = u(f(0x3b800000u) * f(v38));
                                        v39 = u(f(0x3ac01c14u) * f(v30));
                                        v37 = u(frac(abs(f(v37))));
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0.0 > f(v38)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v38 = u(frac(abs(f(v39))));
                                        v30 = u(f(0x3b800000u) * f(v30));
                                        v37 = u(f(0x402a91b9u) * f(v37));
                                        v38 = u(f(0x402a91b9u) * f(v38));
                                        v37 = (vcc_lo & 1u) != 0u ? (v37 ^ 0x80000000u) : v37;
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0.0 > f(v30)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v38 = (vcc_lo & 1u) != 0u ? (v38 ^ 0x80000000u) : v38;
                                        v5 = u(f(0x3ec01c14u) * f(v5));
                                        v6 = u(f(0x3ec01c14u) * f(v6));
                                        v30 = u(f(0x3ec01c14u) * f(v32));
                                        v32 = u(f(0x3ec01c14u) * f(v37));
                                        v37 = u(f(0x3ec01c14u) * f(v38));
                                        v29 = u(f(v29) - f(v28));
                                        v27 = u(f(v27) - f(v26));
                                        v25 = u(f(v25) - f(v24));
                                        v23 = u(f(v23) - f(v22));
                                        v21 = u(f(v21) - f(v20));
                                        v19 = u(f(v19) - f(v18));
                                        v28 = u(f(v5) * f(v29) + f(v28));
                                        v5 = u(f(v23) * f(v32) + f(v22));
                                        v26 = u(f(v6) * f(v27) + f(v26));
                                        v24 = u(f(v30) * f(v25) + f(v24));
                                        v20 = u(f(v37) * f(v21) + f(v20));
                                        v18 = u(f(v4) * f(v19) + f(v18));
                                        v6 = u(f(v31) * f(v28) + f(v26));
                                        v4 = u(f(v31) * f(v20) + f(v18));
                                        v5 = u(f(v24) * f(v31) + f(v5));
                                    }
                                }
                                exec_lo = s14;
                                if (exec_lo != 0u) {
                                    v18 = 0x3c8ef921u;
                                    v19 = u(f(v18) * f(v4) + f(0x3fc90fdbu));
                                    v19 = u(f(0x3e22f983u) * f(v19));
                                    v21 = u(f(0x3c8ef921u) * f(v4));
                                    v20 = u(f(v18) * f(v5) + f(0x3fc90fdbu));
                                    v4 = u(frac(f(v19)));
                                    v19 = u(f(0x3e22f983u) * f(v21));
                                    v20 = u(f(0x3e22f983u) * f(v20));
                                    v21 = u(f(0x3c8ef921u) * f(v5));
                                    v5 = u(sin(6.283185307 * f(v4)));
                                    v4 = u(frac(f(v19)));
                                    v20 = u(frac(f(v20)));
                                    v21 = u(f(0x3e22f983u) * f(v21));
                                    v23 = u(f(v18) * f(v6) + f(0x3fc90fdbu));
                                    v25 = u(f(v5) * f(v35));
                                    v19 = u(sin(6.283185307 * f(v4)));
                                    v4 = u(sin(6.283185307 * f(v20)));
                                    v22 = u(frac(f(v21)));
                                    v23 = u(f(0x3e22f983u) * f(v23));
                                    v20 = u(f(0x3c8ef921u) * f(v6));
                                    v26 = u(f(v4) * f(v34));
                                    v18 = u(sin(6.283185307 * f(v22)));
                                    v22 = u(frac(f(v23)));
                                    v5 = u(f(v5) * f(v36));
                                    v24 = u(f(0x3e22f983u) * f(v20));
                                    v25 = u(f(v36) * -f(v19) + f(v25));
                                    v20 = u(sin(6.283185307 * f(v22)));
                                    v21 = u(frac(f(v24)));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v33) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v26 = u(f(v18) * -f(v25) + f(v26));
                                    v5 = u(f(v35) * f(v19) + f(v5));
                                    v6 = u(f(v26) * f(v20) + f(v15));
                                    v21 = u(sin(6.283185307 * f(v21)));
                                    v16 = u(f(v5) * f(v20) + f(v16));
                                    v17 = u(f(v4) * f(v25) + f(v17));
                                    v4 = u(f(v18) * f(v34) + f(v17));
                                    v6 = u(f(v5) * f(v21) + f(v6));
                                    v5 = u(-f(v26) * f(v21) + f(v16));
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
                                        v16 = u(f(v13) * f(v6));
                                        v17 = u(f(v11) * f(v5));
                                        v18 = u(f(v12) * f(v4));
                                        v15 = u(-f(v11) * f(v4) + f(v16));
                                        v16 = u(-f(v12) * f(v6) + f(v17));
                                        v18 = u(f(v5) * -f(v13) + f(v18));
                                        v17 = u(f(v14) * f(v6) + f(v18));
                                        v15 = u(f(v5) * f(v14) + f(v15));
                                        v16 = u(f(v4) * f(v14) + f(v16));
                                        v18 = u(-f(v13) * f(v15));
                                        v20 = u(f(v11) * f(v6));
                                        v19 = u(-f(v11) * f(v16));
                                        v6 = u(-f(v12) * f(v17));
                                        v18 = u(f(v16) * f(v12) + f(v18));
                                        v20 = u(f(v5) * f(v12) + f(v20));
                                        v5 = u(f(v13) * f(v17) + f(v19));
                                        v6 = u(f(v15) * f(v11) + f(v6));
                                        v18 = u(f(v17) * f(v14) + f(v18));
                                        v20 = u(f(v4) * f(v13) + f(v20));
                                        v4 = u(f(v14) * f(v16) + f(v6));
                                        v5 = u(f(v15) * f(v14) + f(v5));
                                        v18 = u(f(v20) * f(v11) + f(v18));
                                        v5 = u(f(v12) * f(v20) + f(v5));
                                        v4 = u(f(v13) * f(v20) + f(v4));
                                        v6 = u(f(v3) * f(v18) + f(v0));
                                        v5 = u(f(v3) * f(v5) + f(v1));
                                        v4 = u(f(v3) * f(v4) + f(v2));
                                    }
                                }
                                exec_lo = vcc_lo;
                                {
                                    uint c_out = exec_lo != 0u && (f(s38) != 0.0) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                s16 = PfxWord(draw_block, uint(0));
                                s17 = PfxWord(draw_block, uint(1));
                                s18 = PfxWord(draw_block, uint(2));
                                s19 = PfxWord(draw_block, uint(3));
                                s20 = PfxWord(draw_block, uint(4));
                                s21 = PfxWord(draw_block, uint(5));
                                s22 = PfxWord(draw_block, uint(6));
                                s23 = PfxWord(draw_block, uint(7));
                                s24 = PfxWord(draw_block, uint(8));
                                s25 = PfxWord(draw_block, uint(9));
                                s26 = PfxWord(draw_block, uint(10));
                                s27 = PfxWord(draw_block, uint(11));
                                s0 = PfxWord(draw_block, uint(16));
                                s1 = PfxWord(draw_block, uint(17));
                                s2 = PfxWord(draw_block, uint(18));
                                s3 = PfxWord(draw_block, uint(19));
                                s4 = PfxWord(draw_block, uint(20));
                                s5 = PfxWord(draw_block, uint(21));
                                s6 = PfxWord(draw_block, uint(22));
                                s7 = PfxWord(draw_block, uint(23));
                                s8 = PfxWord(draw_block, uint(24));
                                s9 = PfxWord(draw_block, uint(25));
                                s10 = PfxWord(draw_block, uint(26));
                                s11 = PfxWord(draw_block, uint(27));
                                s12 = PfxWord(draw_block, uint(28));
                                s13 = PfxWord(draw_block, uint(29));
                                s14 = PfxWord(draw_block, uint(30));
                                s15 = PfxWord(draw_block, uint(31));
                                if (exec_lo != 0u) {
                                    v0 = s19;
                                    v1 = s23;
                                    v0 = u(f(s16) * f(v6) + f(v0));
                                    v12 = s27;
                                    v0 = u(f(s17) * f(v5) + f(v0));
                                    v1 = u(f(s20) * f(v6) + f(v1));
                                    v3 = s3;
                                    v11 = s7;
                                    v2 = s15;
                                    v0 = u(f(s18) * f(v4) + f(v0));
                                    v1 = u(f(s21) * f(v5) + f(v1));
                                    v12 = u(f(s24) * f(v6) + f(v12));
                                    v6 = s11;
                                    v3 = u(f(s0) * f(v0) + f(v3));
                                    v1 = u(f(s22) * f(v4) + f(v1));
                                    v12 = u(f(s25) * f(v5) + f(v12));
                                    v5 = u(f(s8) * f(v0) + f(v6));
                                    v11 = u(f(s4) * f(v0) + f(v11));
                                    v0 = u(f(s12) * f(v0) + f(v2));
                                    v21 = u(f(s1) * f(v1) + f(v3));
                                    v12 = u(f(s26) * f(v4) + f(v12));
                                    v11 = u(f(s5) * f(v1) + f(v11));
                                    v5 = u(f(s9) * f(v1) + f(v5));
                                    v0 = u(f(s13) * f(v1) + f(v0));
                                    v20 = u(f(s6) * f(v12) + f(v11));
                                    v19 = u(f(s10) * f(v12) + f(v5));
                                    v24 = u(f(s14) * f(v12) + f(v0));
                                    v21 = u(f(s2) * f(v12) + f(v21));
                                }
                                vcc_lo = vcc_lo;
                                vcc_hi = vcc_hi;
                                if (!((vcc_lo & 1u) == 0u)) {
                                    if (exec_lo != 0u) {
                                        v0 = u(1.0 / f(s34));
                                        v0 = u(-f(s38) * f(v0));
                                        v19 = u(2.0 * f(v0) + f(v19));
                                    }
                                }
                            }
                        }
                    }
                }
            }
            exec_lo = s50;
            if (exec_lo != 0u) {
                v2 = 0x3u;
            }
        }
    }
    exec_lo = s48;
    pfx_position = float4(f(v21), f(v20), 0.5 * (f(v19) + f(v24)), f(v24));
    attr0 = float4(f(v7), f(v8), f(v9), f(v10));
    return;
}

PfxVsOut main(uint sv_vertex_id : SV_VertexID, uint sv_instance_id : SV_InstanceID) {
    pfx_vertex_index = pfx_first_vertex + sv_vertex_id;
    pfx_instance_index = pfx_base_instance + sv_instance_id;
    draw_index = 0u;
    pfx_position = float4(0.0, 0.0, 0.0, 0.0);
    attr0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxVsOut o;
    o.position = pfx_position;
    o.draw_index = draw_index;
    o.loc0 = attr0;
    return o;
}
