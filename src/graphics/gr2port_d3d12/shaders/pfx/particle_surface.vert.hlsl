// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_surface.vert.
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
static float4 attr1;
static float4 attr2;
static float4 attr3;
struct PfxVsOut {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
    float4 loc1 : TEXCOORD1;
    float4 loc2 : TEXCOORD2;
    float4 loc3 : TEXCOORD3;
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
    uint v40 = 0u, v41 = 0u, v42 = 0u, v43 = 0u, v44 = 0u, v45 = 0u, v46 = 0u, v47 = 0u;
    uint v48 = 0u, v49 = 0u, v50 = 0u, v51 = 0u, v52 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u;
    uint s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u;
    uint s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u;
    uint s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u, s40 = 0u, s41 = 0u;
    uint s42 = 0u, s43 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef particle = particle_address;
    ArenaRef emitter = emitter_address;
    ArenaRef color = color_address;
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
    const float3 mesh_normal = PfxMeshNormal(mesh, pfx_vertex_index);
    v8 = u(mesh_normal.x);
    v9 = u(mesh_normal.y);
    v10 = u(mesh_normal.z);
    const int2 mesh_texcoord = PfxMeshTexcoord(mesh, mesh.texcoord, pfx_vertex_index);
    v12 = uint(mesh_texcoord.x);
    v13 = uint(mesh_texcoord.y);
    if (exec_lo != 0u) {
        v17 = 0x0u;
        v30 = 0x0u;
        v31 = 0x0u;
        v32 = 0x0u;
        v33 = 0x0u;
        v37 = 0x0u;
        v14 = 0x0u;
        v15 = 0x0u;
        v16 = 0x0u;
        v38 = 0x0u;
        v39 = 0x0u;
        v40 = 0x0u;
        v41 = 0x0u;
        v26 = 0x0u;
        v28 = 0x0u;
        v27 = 0x0u;
        v29 = 0x0u;
    }
    s14 = PfxWord(draw_block, uint(80));
    if (exec_lo != 0u) {
        v36 = abs_diff(s14, 0x0u) + v3;
        {
            uint b_at = (v36 * 64u + 16u) >> 2;
            v18 = PfxWord(particle, uint(b_at + 0u));
            v19 = PfxWord(particle, uint(b_at + 1u));
            v20 = PfxWord(particle, uint(b_at + 2u));
            v21 = PfxWord(particle, uint(b_at + 3u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (!(f(v21) <= 0.0)) ? 1u : 0u;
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
            v2 = 0x0u;
        }
        s24 = exec_lo;
        s25 = 0u;
        exec_lo = s24;
        {
            uint c_out = exec_lo != 0u && (0x0u >= v2) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (exec_lo != 0u) {
            {
                uint b_at = (v36 * 64u + 48u) >> 2;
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
            if (exec_lo != 0u) v7 = s3 + v1;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        exec_lo = s24;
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
                v11 = u(float(v7));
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
                uint m_out = ((s24 & 1u) & (~(vcc_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s24 = m_out;
                s25 = 0u;
            }
        }
        exec_lo = s24;
        {
            uint c_out = exec_lo != 0u && (0x2u >= v2) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (!((vcc_lo & 1u) == 0u)) {
            if (exec_lo != 0u) {
                v11 = 0xffffffu & v0;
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
                s40 = s_old;
                s41 = 0u;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    {
                        uint b_at = (v11 * 128u + 40u) >> 2;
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
                    }
                    {
                        uint c_out = exec_lo != 0u && (0.0 > f(v0)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v18 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                        {
                            uint b_at = (v11 * 128u + 32u) >> 2;
                            v43 = PfxWord(emitter, uint(b_at + 0u));
                        }
                        {
                            uint b_at = (v43 * 256u + 160u) >> 2;
                            v0 = PfxWord(description, uint(b_at + 0u));
                            v1 = PfxWord(description, uint(b_at + 1u));
                            v2 = PfxWord(description, uint(b_at + 2u));
                            v3 = PfxWord(description, uint(b_at + 3u));
                        }
                        {
                            uint b_at = (v43 * 256u + 144u) >> 2;
                            v22 = PfxWord(description, uint(b_at + 0u));
                            v23 = PfxWord(description, uint(b_at + 1u));
                            v24 = PfxWord(description, uint(b_at + 2u));
                            v25 = PfxWord(description, uint(b_at + 3u));
                        }
                        v0 = u(f(v3) - f(v25));
                        v0 = u(f(v18) * f(v0));
                        v0 = u(f(v0) * f(0x3ec01c14u) + f(v25));
                        v34 = u(f(v0) - f(v21));
                        v0 = u(1.0 / f(v0));
                        v35 = u(f(v0) * f(v34));
                    }
                    {
                        uint c_out = exec_lo != 0u && (!(f(v35) < 0.0)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    if (!(exec_lo == 0u)) {
                        {
                            uint c_out = exec_lo != 0u && (!(f(v35) > 1.0)) ? 1u : 0u;
                            vcc_lo = c_out;
                            vcc_hi = 0u;
                            exec_lo = c_out;
                        }
                        if (!(exec_lo == 0u)) {
                            {
                                uint c_out = exec_lo != 0u && (0x4d2u > 0xffffffffu - v7) ? 1u : 0u;
                                if (exec_lo != 0u) v0 = 0x4d2u + v7;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v0 = 0xc6395u ^ v0;
                                v1 = u(float(v0));
                                v0 = u(f(0x3b800000u) * f(v1));
                                v1 = u(f(0x3ac01c14u) * f(v1));
                                v1 = u(frac(abs(f(v1))));
                                v1 = u(f(0x402a91b9u) * f(v1));
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 > f(v0)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v0 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                                v18 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v11 * 128u + 36u) >> 2;
                                    v0 = PfxWord(emitter, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v0 * 192u + 180u) >> 2;
                                    v0 = PfxWord(effect, uint(b_at + 0u));
                                }
                                v21 = v0 << (0x6u & 31u);
                                v33 = abs_diff(s3, 0x0u) + v21;
                                {
                                    uint b_at = (v33 * 560u + 500u) >> 2;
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
                                s20 = s_old;
                                s21 = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v0 = abs_diff(v0, 0x0u) + v21;
                                    v3 = 0x7ffu & v0;
                                    v14 = v0 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v3;
                                    v3 = u(float(v3));
                                    v1 = u(float(v1));
                                    v2 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v2) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v2) * f(v3) + f(vcc_lo), 0.0, 1.0));
                                    v3 = v14 << (0x6u & 31u);
                                    v3 = u(float(v3));
                                    v2 = u(f(v1) - f(v0));
                                    v1 = u(clamp(max(0.0, f(v35)), 0.0, 1.0));
                                    v1 = u(f(v1) * f(0x427c0000u) + f(v3));
                                    v3 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v3) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v33 * 560u + 516u) >> 2;
                                        v3 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v3) * f(v2));
                                    v0 = u(f(v18) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v14 = u(t_out.x);
                                        v15 = u(t_out.y);
                                        v16 = u(t_out.z);
                                        v17 = u(t_out.w);
                                    }
                                }
                            }
                            {
                                uint m_out = ((s20 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    {
                                        uint b_at = (v33 * 560u + 80u) >> 2;
                                        v14 = PfxWord(material, uint(b_at + 0u));
                                        v15 = PfxWord(material, uint(b_at + 1u));
                                        v16 = PfxWord(material, uint(b_at + 2u));
                                        v17 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v33 * 560u + 64u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v14 = u(f(v14) - f(v0));
                                    v15 = u(f(v15) - f(v1));
                                    v16 = u(f(v16) - f(v2));
                                    v17 = u(f(v17) - f(v3));
                                    v14 = u(f(v14) * f(v18) + f(v0));
                                    v15 = u(f(v15) * f(v18) + f(v1));
                                    v16 = u(f(v16) * f(v18) + f(v2));
                                    v17 = u(f(v17) * f(v18) + f(v3));
                                }
                            }
                            exec_lo = s20;
                            {
                                uint c_out = exec_lo != 0u && (0xd80u > 0xffffffffu - v7) ? 1u : 0u;
                                if (exec_lo != 0u) v0 = 0xd80u + v7;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v0 = 0xc6395u ^ v0;
                                v0 = u(float(v0));
                                v1 = u(f(0x3ac01c14u) * f(v0));
                                v1 = u(frac(abs(f(v1))));
                                v0 = u(f(0x3b800000u) * f(v0));
                                v1 = u(f(0x402a91b9u) * f(v1));
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 > f(v0)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v0 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                                v3 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v33 * 560u + 496u) >> 2;
                                    v0 = PfxWord(material, uint(b_at + 0u));
                                }
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v0) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                                exec_lo = c_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v0 = abs_diff(v0, 0x0u) + v21;
                                    v18 = 0x7ffu & v0;
                                    v19 = v0 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v18;
                                    v18 = u(float(v18));
                                    v1 = u(float(v1));
                                    v2 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v2) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v2) * f(v18) + f(vcc_lo), 0.0, 1.0));
                                    v18 = v19 << (0x6u & 31u);
                                    v18 = u(float(v18));
                                    v2 = u(f(v1) - f(v0));
                                    v1 = u(clamp(max(0.0, f(v35)), 0.0, 1.0));
                                    v1 = u(f(v1) * f(0x427c0000u) + f(v18));
                                    v18 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v18) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v33 * 560u + 512u) >> 2;
                                        v18 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v18) * f(v2));
                                    v0 = u(f(v3) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v30 = u(t_out.x);
                                        v31 = u(t_out.y);
                                        v32 = u(t_out.z);
                                    }
                                }
                            }
                            {
                                uint m_out = ((s20 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    {
                                        uint b_at = (v33 * 560u + 112u) >> 2;
                                        v18 = PfxWord(material, uint(b_at + 0u));
                                        v19 = PfxWord(material, uint(b_at + 1u));
                                        v20 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    {
                                        uint b_at = (v33 * 560u + 96u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    v18 = u(f(v18) - f(v0));
                                    v19 = u(f(v19) - f(v1));
                                    v20 = u(f(v20) - f(v2));
                                    v30 = u(f(v18) * f(v3) + f(v0));
                                    v31 = u(f(v19) * f(v3) + f(v1));
                                    v32 = u(f(v20) * f(v3) + f(v2));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v43 * 256u + 12u) >> 2;
                                    v18 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v11 * 128u) >> 2;
                                    v0 = PfxWord(emitter, uint(b_at + 0u));
                                    v1 = PfxWord(emitter, uint(b_at + 1u));
                                    v2 = PfxWord(emitter, uint(b_at + 2u));
                                    v3 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v18 = 0x100u & v18;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v18) ? 1u : 0u;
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
                                    v31 = u(f(v3) * f(v31));
                                    v3 = 0x3f800000u;
                                    {
                                        uint b_at = (v11 * 128u + 96u) >> 2;
                                        v18 = PfxWord(emitter, uint(b_at + 0u));
                                        v19 = PfxWord(emitter, uint(b_at + 1u));
                                    }
                                    v30 = u(f(v30) * f(v19));
                                    v32 = u(f(v32) * f(v19));
                                }
                            }
                            exec_lo = vcc_lo;
                            {
                                uint c_out = exec_lo != 0u && (0x1a57u > 0xffffffffu - v7) ? 1u
                                    : 0u;
                                if (exec_lo != 0u) v18 = 0x1a57u + v7;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v18 = 0xc6395u ^ v18;
                                v18 = u(float(v18));
                                v19 = u(f(0x3ac01c14u) * f(v18));
                                v19 = u(frac(abs(f(v19))));
                                v18 = u(f(0x3b800000u) * f(v18));
                                v19 = u(f(0x402a91b9u) * f(v19));
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 > f(v18)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v18 = (vcc_lo & 1u) != 0u ? (v19 ^ 0x80000000u) : v19;
                                v37 = u(f(0x3ec01c14u) * f(v18));
                                {
                                    uint b_at = (v33 * 560u + 504u) >> 2;
                                    v18 = PfxWord(material, uint(b_at + 0u));
                                }
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v18) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            {
                                uint s_in = (vcc_lo & 1u);
                                uint s_old = exec_lo;
                                exec_lo = (s_in & exec_lo);
                                scc = exec_lo != 0u ? 1u : 0u;
                                s20 = s_old;
                                s21 = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v18 = abs_diff(v18, 0x0u) + v21;
                                    v21 = 0x7ffu & v18;
                                    v22 = v18 >> (0xbu & 31u);
                                    v19 = abs_diff(0x1u, 0x0u) + v21;
                                    v21 = u(float(v21));
                                    v19 = u(float(v19));
                                    v20 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v19 = u(clamp(f(v20) * f(v19) + f(vcc_lo), 0.0, 1.0));
                                    v18 = u(clamp(f(v20) * f(v21) + f(vcc_lo), 0.0, 1.0));
                                    v21 = v22 << (0x6u & 31u);
                                    v21 = u(float(v21));
                                    v20 = u(f(v19) - f(v18));
                                    v19 = u(clamp(max(0.0, f(v35)), 0.0, 1.0));
                                    v19 = u(f(v19) * f(0x427c0000u) + f(v21));
                                    v21 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v19 = u(clamp(f(v21) * f(v19) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v33 * 560u + 520u) >> 2;
                                        v21 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v20 = u(f(v21) * f(v20));
                                    v18 = u(f(v37) * f(v20) + f(v18));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v18), f(v19)), 0.0);
                                        v18 = u(t_out.x);
                                        v19 = u(t_out.y);
                                        v20 = u(t_out.z);
                                    }
                                }
                            }
                            {
                                uint m_out = ((s20 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint c_out = exec_lo != 0u && (0x2656u > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v18 = 0x2656u + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v18 = 0xc6395u ^ v18;
                                    v19 = u(float(v18));
                                    v18 = u(f(0x3b800000u) * f(v19));
                                    v19 = u(f(0x3ac01c14u) * f(v19));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v18)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v19 = u(frac(abs(f(v19))));
                                    v19 = u(f(0x402a91b9u) * f(v19));
                                    v38 = (vcc_lo & 1u) != 0u ? (v19 ^ 0x80000000u) : v19;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x12ceu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v18 = 0x12ceu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v18 = 0xc6395u ^ v18;
                                    v19 = u(float(v18));
                                    v18 = u(f(0x3b800000u) * f(v19));
                                    v19 = u(f(0x3ac01c14u) * f(v19));
                                    v19 = u(frac(abs(f(v19))));
                                    v19 = u(f(0x402a91b9u) * f(v19));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v18)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v39 = (vcc_lo & 1u) != 0u ? (v19 ^ 0x80000000u) : v19;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0xe9fu > 0xffffffffu - v7) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v40 = 0xe9fu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v40 = 0xc6395u ^ v40;
                                    {
                                        uint b_at = (v33 * 560u + 128u) >> 2;
                                        v26 = PfxWord(material, uint(b_at + 0u));
                                        v27 = PfxWord(material, uint(b_at + 1u));
                                        v28 = PfxWord(material, uint(b_at + 2u));
                                        v29 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v33 * 560u + 144u) >> 2;
                                        v22 = PfxWord(material, uint(b_at + 0u));
                                        v23 = PfxWord(material, uint(b_at + 1u));
                                        v24 = PfxWord(material, uint(b_at + 2u));
                                        v25 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v33 * 560u + 160u) >> 2;
                                        v18 = PfxWord(material, uint(b_at + 0u));
                                        v19 = PfxWord(material, uint(b_at + 1u));
                                        v20 = PfxWord(material, uint(b_at + 2u));
                                        v21 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v40 = u(float(v40));
                                    v41 = u(f(0x3b800000u) * f(v40));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v41)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v40 = u(f(0x3ac01c14u) * f(v40));
                                    v40 = u(frac(abs(f(v40))));
                                    v40 = u(f(0x402a91b9u) * f(v40));
                                    v40 = (vcc_lo & 1u) != 0u ? (v40 ^ 0x80000000u) : v40;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1a9eu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v41 = 0x1a9eu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v41 = 0xc6395u ^ v41;
                                    v41 = u(float(v41));
                                    v42 = u(f(0x3b800000u) * f(v41));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v42)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v41 = u(f(0x3ac01c14u) * f(v41));
                                    v41 = u(frac(abs(f(v41))));
                                    v41 = u(f(0x402a91b9u) * f(v41));
                                    v41 = (vcc_lo & 1u) != 0u ? (v41 ^ 0x80000000u) : v41;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x166fu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v42 = 0x166fu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v42 = 0xc6395u ^ v42;
                                    v42 = u(float(v42));
                                    v44 = u(f(0x3ac01c14u) * f(v42));
                                    v44 = u(frac(abs(f(v44))));
                                    v42 = u(f(0x3b800000u) * f(v42));
                                    v44 = u(f(0x402a91b9u) * f(v44));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v42)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v44 = (vcc_lo & 1u) != 0u ? (v44 ^ 0x80000000u) : v44;
                                    v42 = u(f(0x3ec01c14u) * f(v38));
                                    v38 = u(f(0x3ec01c14u) * f(v39));
                                    v39 = u(f(0x3ec01c14u) * f(v40));
                                    v40 = u(f(0x3ec01c14u) * f(v41));
                                    v41 = u(f(0x3ec01c14u) * f(v44));
                                    v29 = u(f(v29) - f(v28));
                                    v27 = u(f(v27) - f(v26));
                                    v25 = u(f(v25) - f(v24));
                                    v23 = u(f(v23) - f(v22));
                                    v21 = u(f(v21) - f(v20));
                                    v19 = u(f(v19) - f(v18));
                                    v28 = u(f(v42) * f(v29) + f(v28));
                                    v26 = u(f(v37) * f(v27) + f(v26));
                                    v24 = u(f(v38) * f(v25) + f(v24));
                                    v22 = u(f(v39) * f(v23) + f(v22));
                                    v20 = u(f(v40) * f(v21) + f(v20));
                                    v21 = u(f(v19) * f(v41) + f(v18));
                                    v18 = u(f(v34) * f(v28) + f(v26));
                                    v19 = u(f(v34) * f(v24) + f(v22));
                                    v20 = u(f(v34) * f(v20) + f(v21));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                v22 = 0x3c8ef921u;
                                v23 = u(f(v22) * f(v18) + f(0x3fc90fdbu));
                                v23 = u(f(0x3e22f983u) * f(v23));
                                v23 = u(frac(f(v23)));
                                v21 = u(f(v22) * f(v19) + f(0x3fc90fdbu));
                                v18 = u(f(0x3c8ef921u) * f(v18));
                                v19 = u(f(0x3c8ef921u) * f(v19));
                                v21 = u(f(0x3e22f983u) * f(v21));
                                v19 = u(f(0x3e22f983u) * f(v19));
                                v24 = u(f(0x3c8ef921u) * f(v20));
                                v21 = u(frac(f(v21)));
                                v19 = u(frac(f(v19)));
                                v22 = u(f(v22) * f(v20) + f(0x3fc90fdbu));
                                v20 = u(f(0x3e22f983u) * f(v18));
                                v20 = u(frac(f(v20)));
                                v18 = u(f(0x3e22f983u) * f(v24));
                                v22 = u(f(0x3e22f983u) * f(v22));
                                v24 = u(frac(f(v22)));
                                v22 = u(frac(f(v18)));
                                v41 = u(sin(6.283185307 * f(v23)));
                                v37 = u(sin(6.283185307 * f(v21)));
                                v39 = u(sin(6.283185307 * f(v24)));
                                v42 = u(sin(6.283185307 * f(v20)));
                                v38 = u(sin(6.283185307 * f(v19)));
                                v40 = u(sin(6.283185307 * f(v22)));
                                {
                                    uint b_at = (v43 * 256u + 196u) >> 2;
                                    v23 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v36 * 64u + 32u) >> 2;
                                    v18 = PfxWord(particle, uint(b_at + 0u));
                                    v19 = PfxWord(particle, uint(b_at + 1u));
                                    v20 = PfxWord(particle, uint(b_at + 2u));
                                    v21 = PfxWord(particle, uint(b_at + 3u));
                                }
                            }
                            s0 = PfxWord(draw_block, uint(68));
                            s1 = PfxWord(draw_block, uint(69));
                            s2 = PfxWord(draw_block, uint(70));
                            s3 = PfxWord(draw_block, uint(71));
                            s4 = PfxWord(draw_block, uint(72));
                            s5 = PfxWord(draw_block, uint(73));
                            s6 = PfxWord(draw_block, uint(74));
                            s7 = PfxWord(draw_block, uint(75));
                            if (exec_lo != 0u) {
                                v44 = 0xffu & v23;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x5u != v44) ? 1u : 0u;
                                s0 = c_out;
                                s1 = 0u;
                            }
                            {
                                uint s_in = (s0 & 1u);
                                uint s_old = exec_lo;
                                exec_lo = (s_in & exec_lo);
                                scc = exec_lo != 0u ? 1u : 0u;
                                s4 = s_old;
                                s5 = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint c_out = exec_lo != 0u && (0x2u != v44) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint s_in = (vcc_lo & 1u);
                                    uint s_old = exec_lo;
                                    exec_lo = (s_in & exec_lo);
                                    scc = exec_lo != 0u ? 1u : 0u;
                                    s8 = s_old;
                                    s9 = 0u;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x3u != v44) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v46 = 0x0u;
                                        v45 = 0x0u;
                                        v48 = 0x0u;
                                        v47 = 0x3f800000u;
                                    }
                                    {
                                        uint s_in = (vcc_lo & 1u);
                                        uint s_old = exec_lo;
                                        exec_lo = (s_in & exec_lo);
                                        scc = exec_lo != 0u ? 1u : 0u;
                                        s10 = s_old;
                                        s11 = 0u;
                                    }
                                    if (!(exec_lo == 0u)) {
                                        if (exec_lo != 0u) {
                                            v22 = u(f(v18) * f(v18));
                                            v22 = u(f(v19) * f(v19) + f(v22));
                                            v22 = u(f(v20) * f(v20) + f(v22));
                                            v23 = u(1.0 / sqrt(f(v22)));
                                            v24 = u(f(v23) * f(v19));
                                        }
                                        vcc_lo = 0x3f7fff58u;
                                        {
                                            uint c_out = exec_lo != 0u && (!(f(v24) >=
                                                f(vcc_lo))) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!(exec_lo == 0u)) {
                                            if (exec_lo != 0u) {
                                                v46 = 0x3f800000u;
                                            }
                                            vcc_lo = 0xbf7fff58u;
                                            if (exec_lo != 0u) {
                                                v47 = 0x0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v24) <=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v22 = u(f(v23) * f(v20));
                                                    v24 = u(0.5 * f(v24) + 0.5);
                                                    v23 = u(-f(v18) * f(v23) + 0.0);
                                                    v25 = u(f(v22) * f(v22));
                                                    v47 = u(sqrt(f(v24)));
                                                    v26 = u(2.0 * f(v47));
                                                    v25 = u(f(v23) * f(v23) + f(v25));
                                                    v24 = u(1.0 / sqrt(f(v25)));
                                                    v25 = u(sqrt(f(v25)));
                                                    v26 = u(1.0 / f(v26));
                                                    v22 = u(f(v24) * f(v22));
                                                    v25 = u(f(v25) * f(v26));
                                                    v23 = u(f(v23) * f(v24));
                                                    v46 = u(f(v22) * f(v25));
                                                    v48 = u(f(v23) * f(v25));
                                                }
                                            }
                                        }
                                    }
                                    exec_lo = s10;
                                }
                                {
                                    uint m_out = ((s8 & 1u) & (~(exec_lo & 1u) & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    exec_lo = m_out;
                                }
                                if (!(exec_lo == 0u)) {
                                    if (exec_lo != 0u) {
                                        v22 = u(0.5 * f(v21));
                                        v23 = u(f(0x3e22f983u) * f(v22));
                                        v24 = u(-f(v18) * f(v18) + 1.0);
                                        v22 = u(frac(f(v23)));
                                        v24 = u(f(v19) * -f(v19) + f(v24));
                                        v22 = u(sin(6.283185307 * f(v22)));
                                        v24 = u(sqrt(f(v24)));
                                        v23 = u(frac(abs(f(v23))));
                                        v46 = u(f(v18) * f(v22));
                                        v45 = u(f(v19) * f(v22));
                                        v48 = u(f(v22) * f(v24));
                                        v47 = u(cos(6.283185307 * f(v23)));
                                    }
                                }
                                exec_lo = s8;
                            }
                            {
                                uint m_out = ((s4 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v25 = 0x3c0efa35u;
                                    v23 = u(f(v25) * f(v19) + f(0x3fc90fdbu));
                                    v24 = u(f(v25) * f(v18) + f(0x3fc90fdbu));
                                    v26 = u(f(0x3c0efa35u) * f(v19));
                                    v22 = u(f(0x3c0efa35u) * f(v18));
                                    v23 = u(f(0x3e22f983u) * f(v23));
                                    v24 = u(f(0x3e22f983u) * f(v24));
                                    v25 = u(f(v25) * f(v20) + f(0x3fc90fdbu));
                                    v26 = u(f(0x3e22f983u) * f(v26));
                                    v29 = u(f(0x3e22f983u) * f(v22));
                                    v22 = u(f(0x3c0efa35u) * f(v20));
                                    v23 = u(frac(f(v23)));
                                    v24 = u(frac(f(v24)));
                                    v27 = u(f(0x3e22f983u) * f(v25));
                                    v28 = u(frac(f(v26)));
                                    v29 = u(frac(f(v29)));
                                    v22 = u(f(0x3e22f983u) * f(v22));
                                    v25 = u(sin(6.283185307 * f(v23)));
                                    v26 = u(sin(6.283185307 * f(v24)));
                                    v23 = u(frac(f(v27)));
                                    v27 = u(sin(6.283185307 * f(v28)));
                                    v28 = u(sin(6.283185307 * f(v29)));
                                    v29 = u(frac(f(v22)));
                                    v24 = u(f(v25) * f(v26));
                                    v22 = u(sin(6.283185307 * f(v23)));
                                    v23 = u(sin(6.283185307 * f(v29)));
                                    v25 = u(f(v25) * f(v28));
                                    v26 = u(f(v27) * f(v26));
                                    v46 = u(f(v22) * f(v24));
                                    v27 = u(f(v27) * f(v28));
                                    v45 = u(f(v22) * f(v25));
                                    v48 = u(f(v22) * f(v26));
                                    v47 = u(f(v23) * f(v24));
                                    v46 = u(f(v27) * f(v23) + f(v46));
                                    v45 = u(f(v26) * f(v23) + f(v45));
                                    v48 = u(f(v25) * f(v23) + f(v48));
                                    v47 = u(f(v27) * f(v22) + f(v47));
                                }
                            }
                            exec_lo = s4;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v36 * 64u) >> 2;
                                    v26 = PfxWord(particle, uint(b_at + 0u));
                                    v27 = PfxWord(particle, uint(b_at + 1u));
                                    v28 = PfxWord(particle, uint(b_at + 2u));
                                    v29 = PfxWord(particle, uint(b_at + 3u));
                                }
                                {
                                    uint b_at = (v33 * 560u + 544u) >> 2;
                                    v49 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v43 * 256u + 72u) >> 2;
                                    v36 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v11 * 128u + 16u) >> 2;
                                    v22 = PfxWord(emitter, uint(b_at + 0u));
                                    v23 = PfxWord(emitter, uint(b_at + 1u));
                                    v24 = PfxWord(emitter, uint(b_at + 2u));
                                    v25 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v4 = u(f(v4) * f(v29));
                                v32 = u(f(v29) * f(v32));
                                v29 = u(f(v29) * f(v31));
                                v31 = u(f(v4) * f(v30));
                                v4 = u(f(v32) * f(v6));
                                v30 = u(f(v29) * f(v5));
                                v50 = u(f(v48) * f(v31));
                                v32 = u(f(v46) * f(v30));
                                v43 = u(f(v45) * f(v4));
                                v6 = u(-f(v46) * f(v4) + f(v50));
                                v29 = u(-f(v45) * f(v31) + f(v32));
                                v43 = u(f(v30) * -f(v48) + f(v43));
                                v32 = u(f(v47) * f(v31) + f(v43));
                                v6 = u(f(v30) * f(v47) + f(v6));
                                v29 = u(f(v4) * f(v47) + f(v29));
                                v51 = u(-f(v48) * f(v6));
                                v52 = u(f(v46) * f(v31));
                                v50 = u(-f(v46) * f(v29));
                                v31 = u(-f(v45) * f(v32));
                                v43 = 0x8u & v49;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v43) ? 1u : 0u;
                                s4 = c_out;
                                s5 = 0u;
                            }
                            if (exec_lo != 0u) {
                                v51 = u(f(v29) * f(v45) + f(v51));
                                v52 = u(f(v30) * f(v45) + f(v52));
                                v30 = u(f(v48) * f(v32) + f(v50));
                                v31 = u(f(v6) * f(v46) + f(v31));
                                v51 = u(f(v32) * f(v47) + f(v51));
                                v52 = u(f(v4) * f(v48) + f(v52));
                                v4 = u(f(v47) * f(v29) + f(v31));
                                v30 = u(f(v6) * f(v47) + f(v30));
                                v29 = u(f(v52) * f(v45) + f(v30));
                                v51 = u(f(v46) * f(v52) + f(v51));
                                v4 = u(f(v48) * f(v52) + f(v4));
                            }
                            {
                                uint s_in = (s4 & 1u);
                                uint s_old = exec_lo;
                                exec_lo = (s_in & exec_lo);
                                scc = exec_lo != 0u ? 1u : 0u;
                                s42 = s_old;
                                s43 = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v36) ? 1u : 0u;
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
                                        v31 = u(f(v26) * f(v24));
                                        v32 = u(f(v22) * f(v27));
                                        v43 = u(f(v28) * f(v23));
                                        v30 = u(-f(v22) * f(v28) + f(v31));
                                        v31 = u(-f(v26) * f(v23) + f(v32));
                                        v43 = u(f(v24) * -f(v27) + f(v43));
                                        v32 = u(f(v26) * f(v25) + f(v43));
                                        v30 = u(f(v25) * f(v27) + f(v30));
                                        v31 = u(f(v25) * f(v28) + f(v31));
                                        v43 = u(-f(v24) * f(v30));
                                        v46 = u(f(v22) * f(v26));
                                        v45 = u(-f(v22) * f(v31));
                                        v26 = u(-f(v23) * f(v32));
                                        v43 = u(f(v31) * f(v23) + f(v43));
                                        v46 = u(f(v23) * f(v27) + f(v46));
                                        v27 = u(f(v24) * f(v32) + f(v45));
                                        v26 = u(f(v30) * f(v22) + f(v26));
                                        v43 = u(f(v32) * f(v25) + f(v43));
                                        v46 = u(f(v24) * f(v28) + f(v46));
                                        v28 = u(f(v25) * f(v31) + f(v26));
                                        v27 = u(f(v30) * f(v25) + f(v27));
                                        v43 = u(f(v46) * f(v22) + f(v43));
                                        v27 = u(f(v23) * f(v46) + f(v27));
                                        v28 = u(f(v24) * f(v46) + f(v28));
                                        v26 = u(f(v3) * f(v43) + f(v0));
                                        v27 = u(f(v3) * f(v27) + f(v1));
                                        v28 = u(f(v3) * f(v28) + f(v2));
                                    }
                                }
                                exec_lo = vcc_lo;
                                if (exec_lo != 0u) {
                                    v0 = u(1.0 / f(s2));
                                    v0 = u(-f(s6) * f(v0));
                                }
                                s32 = PfxWord(draw_block, uint(0));
                                s33 = PfxWord(draw_block, uint(1));
                                s34 = PfxWord(draw_block, uint(2));
                                s35 = PfxWord(draw_block, uint(3));
                                s36 = PfxWord(draw_block, uint(4));
                                s37 = PfxWord(draw_block, uint(5));
                                s38 = PfxWord(draw_block, uint(6));
                                s39 = PfxWord(draw_block, uint(7));
                                s8 = PfxWord(draw_block, uint(8));
                                s9 = PfxWord(draw_block, uint(9));
                                s10 = PfxWord(draw_block, uint(10));
                                s11 = PfxWord(draw_block, uint(11));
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
                                    v1 = u(f(s35) + f(v51));
                                    v2 = u(f(s39) + f(v29));
                                    v1 = u(f(s32) * f(v26) + f(v1));
                                    v4 = u(f(s11) + f(v4));
                                    v1 = u(f(s33) * f(v27) + f(v1));
                                    v2 = u(f(s36) * f(v26) + f(v2));
                                    v3 = s27;
                                    v1 = u(f(s34) * f(v28) + f(v1));
                                    v2 = u(f(s37) * f(v27) + f(v2));
                                    v4 = u(f(s8) * f(v26) + f(v4));
                                    v6 = u(f(s24) * f(v1) + f(v3));
                                    v3 = u(f(s9) * f(v27) + f(v4));
                                    v27 = s19;
                                    v26 = s23;
                                    v29 = s31;
                                    v2 = u(f(s38) * f(v28) + f(v2));
                                    v30 = u(f(s16) * f(v1) + f(v27));
                                    v6 = u(f(s25) * f(v2) + f(v6));
                                    v3 = u(f(s10) * f(v28) + f(v3));
                                    v28 = u(f(s20) * f(v1) + f(v26));
                                    v29 = u(f(s28) * f(v1) + f(v29));
                                    v27 = u(f(s26) * f(v3) + f(v6));
                                    v30 = u(f(s17) * f(v2) + f(v30));
                                    v28 = u(f(s21) * f(v2) + f(v28));
                                    v29 = u(f(s29) * f(v2) + f(v29));
                                    v26 = u(f(s18) * f(v3) + f(v30));
                                    v27 = u(2.0 * f(v0) + f(v27));
                                    v28 = u(f(s22) * f(v3) + f(v28));
                                    v29 = u(f(s30) * f(v3) + f(v29));
                                }
                            }
                            {
                                uint m_out = ((s42 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v30 = u(f(v41) * f(v4));
                                    v31 = u(f(v37) * f(v51));
                                    v30 = u(f(v29) * -f(v42) + f(v30));
                                    v29 = u(f(v41) * f(v29));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v36) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v31 = u(f(v38) * -f(v30) + f(v31));
                                    v29 = u(f(v4) * f(v42) + f(v29));
                                    v26 = u(f(v39) * f(v31) + f(v26));
                                    v27 = u(f(v29) * f(v39) + f(v27));
                                    v28 = u(f(v37) * f(v30) + f(v28));
                                    v6 = u(-f(v31) * f(v40) + f(v27));
                                    v4 = u(f(v38) * f(v51) + f(v28));
                                    v26 = u(f(v29) * f(v40) + f(v26));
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
                                        v28 = u(f(v24) * f(v26));
                                        v29 = u(f(v22) * f(v6));
                                        v30 = u(f(v23) * f(v4));
                                        v27 = u(-f(v22) * f(v4) + f(v28));
                                        v28 = u(-f(v23) * f(v26) + f(v29));
                                        v30 = u(f(v6) * -f(v24) + f(v30));
                                        v29 = u(f(v25) * f(v26) + f(v30));
                                        v27 = u(f(v6) * f(v25) + f(v27));
                                        v28 = u(f(v4) * f(v25) + f(v28));
                                        v30 = u(-f(v24) * f(v27));
                                        v32 = u(f(v22) * f(v26));
                                        v31 = u(-f(v22) * f(v28));
                                        v26 = u(-f(v23) * f(v29));
                                        v30 = u(f(v28) * f(v23) + f(v30));
                                        v32 = u(f(v6) * f(v23) + f(v32));
                                        v6 = u(f(v24) * f(v29) + f(v31));
                                        v26 = u(f(v27) * f(v22) + f(v26));
                                        v30 = u(f(v29) * f(v25) + f(v30));
                                        v32 = u(f(v4) * f(v24) + f(v32));
                                        v4 = u(f(v25) * f(v28) + f(v26));
                                        v6 = u(f(v27) * f(v25) + f(v6));
                                        v30 = u(f(v32) * f(v22) + f(v30));
                                        v6 = u(f(v23) * f(v32) + f(v6));
                                        v4 = u(f(v24) * f(v32) + f(v4));
                                        v26 = u(f(v3) * f(v30) + f(v0));
                                        v6 = u(f(v3) * f(v6) + f(v1));
                                        v4 = u(f(v3) * f(v4) + f(v2));
                                    }
                                }
                                exec_lo = vcc_lo;
                                {
                                    uint c_out = exec_lo != 0u && (f(s6) != 0.0) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                s32 = PfxWord(draw_block, uint(0));
                                s33 = PfxWord(draw_block, uint(1));
                                s34 = PfxWord(draw_block, uint(2));
                                s35 = PfxWord(draw_block, uint(3));
                                s36 = PfxWord(draw_block, uint(4));
                                s37 = PfxWord(draw_block, uint(5));
                                s38 = PfxWord(draw_block, uint(6));
                                s39 = PfxWord(draw_block, uint(7));
                                s8 = PfxWord(draw_block, uint(8));
                                s9 = PfxWord(draw_block, uint(9));
                                s10 = PfxWord(draw_block, uint(10));
                                s11 = PfxWord(draw_block, uint(11));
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
                                    v0 = s35;
                                    v1 = s39;
                                    v0 = u(f(s32) * f(v26) + f(v0));
                                    v28 = s11;
                                    v0 = u(f(s33) * f(v6) + f(v0));
                                    v1 = u(f(s36) * f(v26) + f(v1));
                                    v3 = s19;
                                    v27 = s23;
                                    v2 = s31;
                                    v0 = u(f(s34) * f(v4) + f(v0));
                                    v1 = u(f(s37) * f(v6) + f(v1));
                                    v28 = u(f(s8) * f(v26) + f(v28));
                                    v26 = s27;
                                    v3 = u(f(s16) * f(v0) + f(v3));
                                    v1 = u(f(s38) * f(v4) + f(v1));
                                    v28 = u(f(s9) * f(v6) + f(v28));
                                    v6 = u(f(s24) * f(v0) + f(v26));
                                    v27 = u(f(s20) * f(v0) + f(v27));
                                    v2 = u(f(s28) * f(v0) + f(v2));
                                    v26 = u(f(s17) * f(v1) + f(v3));
                                    v0 = u(f(s10) * f(v4) + f(v28));
                                    v27 = u(f(s21) * f(v1) + f(v27));
                                    v6 = u(f(s25) * f(v1) + f(v6));
                                    v2 = u(f(s29) * f(v1) + f(v2));
                                    v28 = u(f(s22) * f(v0) + f(v27));
                                    v27 = u(f(s26) * f(v0) + f(v6));
                                    v29 = u(f(s30) * f(v0) + f(v2));
                                    v26 = u(f(s18) * f(v0) + f(v26));
                                }
                                vcc_lo = vcc_lo;
                                vcc_hi = vcc_hi;
                                if (!((vcc_lo & 1u) == 0u)) {
                                    if (exec_lo != 0u) {
                                        v0 = u(1.0 / f(s2));
                                        v0 = u(-f(s6) * f(v0));
                                        v27 = u(2.0 * f(v0) + f(v27));
                                    }
                                }
                            }
                            exec_lo = s42;
                            if (exec_lo != 0u) {
                                v2 = u(2.0 * f(v8) + -1.0);
                                v1 = u(2.0 * f(v9) + -1.0);
                                v0 = u(2.0 * f(v10) + -1.0);
                            }
                            {
                                uint s_in = (s4 & 1u);
                                uint s_old = exec_lo;
                                exec_lo = (s_in & exec_lo);
                                scc = exec_lo != 0u ? 1u : 0u;
                                s16 = s_old;
                                s17 = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint s_in = (s0 & 1u);
                                    uint s_old = exec_lo;
                                    exec_lo = (s_in & exec_lo);
                                    scc = exec_lo != 0u ? 1u : 0u;
                                    s2 = s_old;
                                    s3 = 0u;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x2u != v44) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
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
                                        {
                                            uint c_out = exec_lo != 0u && (0x3u != v44) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v4 = 0x0u;
                                            v22 = 0x0u;
                                            v23 = 0x0u;
                                            v3 = 0x3f800000u;
                                        }
                                        {
                                            uint s_in = (vcc_lo & 1u);
                                            uint s_old = exec_lo;
                                            exec_lo = (s_in & exec_lo);
                                            scc = exec_lo != 0u ? 1u : 0u;
                                            s6 = s_old;
                                            s7 = 0u;
                                        }
                                        if (!(exec_lo == 0u)) {
                                            if (exec_lo != 0u) {
                                                v9 = u(f(v18) * f(v18));
                                                v9 = u(f(v19) * f(v19) + f(v9));
                                                v9 = u(f(v20) * f(v20) + f(v9));
                                                v9 = u(1.0 / sqrt(f(v9)));
                                                v10 = u(f(v9) * f(v19));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v10) >=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v4 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v3 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v10) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v4 = u(f(v9) * f(v20));
                                                        v6 = u(0.5 * f(v10) + 0.5);
                                                        v8 = u(-f(v18) * f(v9) + 0.0);
                                                        v10 = u(f(v4) * f(v4));
                                                        v3 = u(sqrt(f(v6)));
                                                        v18 = u(2.0 * f(v3));
                                                        v10 = u(f(v8) * f(v8) + f(v10));
                                                        v9 = u(1.0 / sqrt(f(v10)));
                                                        v10 = u(sqrt(f(v10)));
                                                        v18 = u(1.0 / f(v18));
                                                        v4 = u(f(v9) * f(v4));
                                                        v10 = u(f(v10) * f(v18));
                                                        v8 = u(f(v8) * f(v9));
                                                        v4 = u(f(v4) * f(v10));
                                                        v23 = u(f(v8) * f(v10));
                                                    }
                                                }
                                            }
                                        }
                                        exec_lo = s6;
                                    }
                                    {
                                        uint m_out = ((s4 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        exec_lo = m_out;
                                    }
                                    if (!(exec_lo == 0u)) {
                                        if (exec_lo != 0u) {
                                            v3 = u(0.5 * f(v21));
                                            v3 = u(f(0x3e22f983u) * f(v3));
                                            v8 = u(-f(v18) * f(v18) + 1.0);
                                            v4 = u(frac(f(v3)));
                                            v8 = u(f(v19) * -f(v19) + f(v8));
                                            v6 = u(sin(6.283185307 * f(v4)));
                                            v8 = u(sqrt(f(v8)));
                                            v9 = u(frac(abs(f(v3))));
                                            v4 = u(f(v18) * f(v6));
                                            v22 = u(f(v19) * f(v6));
                                            v23 = u(f(v6) * f(v8));
                                            v3 = u(cos(6.283185307 * f(v9)));
                                        }
                                    }
                                    exec_lo = s4;
                                }
                                {
                                    uint m_out = ((s2 & 1u) & (~(exec_lo & 1u) & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    exec_lo = m_out;
                                }
                                if (!(exec_lo == 0u)) {
                                    if (exec_lo != 0u) {
                                        v6 = 0x3c0efa35u;
                                        v3 = u(f(v6) * f(v19) + f(0x3fc90fdbu));
                                        v4 = u(f(v6) * f(v18) + f(0x3fc90fdbu));
                                        v8 = u(f(0x3c0efa35u) * f(v19));
                                        v9 = u(f(0x3c0efa35u) * f(v18));
                                        v3 = u(f(0x3e22f983u) * f(v3));
                                        v4 = u(f(0x3e22f983u) * f(v4));
                                        v6 = u(f(v6) * f(v20) + f(0x3fc90fdbu));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v9 = u(f(0x3e22f983u) * f(v9));
                                        v10 = u(f(0x3c0efa35u) * f(v20));
                                        v3 = u(frac(f(v3)));
                                        v18 = u(frac(f(v4)));
                                        v6 = u(f(0x3e22f983u) * f(v6));
                                        v8 = u(frac(f(v8)));
                                        v9 = u(frac(f(v9)));
                                        v20 = u(f(0x3e22f983u) * f(v10));
                                        v4 = u(sin(6.283185307 * f(v3)));
                                        v10 = u(sin(6.283185307 * f(v18)));
                                        v6 = u(frac(f(v6)));
                                        v18 = u(sin(6.283185307 * f(v8)));
                                        v19 = u(sin(6.283185307 * f(v9)));
                                        v8 = u(frac(f(v20)));
                                        v3 = u(f(v4) * f(v10));
                                        v6 = u(sin(6.283185307 * f(v6)));
                                        v8 = u(sin(6.283185307 * f(v8)));
                                        v9 = u(f(v4) * f(v19));
                                        v10 = u(f(v18) * f(v10));
                                        v4 = u(f(v6) * f(v3));
                                        v18 = u(f(v18) * f(v19));
                                        v22 = u(f(v6) * f(v9));
                                        v23 = u(f(v6) * f(v10));
                                        v3 = u(f(v8) * f(v3));
                                        v4 = u(f(v18) * f(v8) + f(v4));
                                        v22 = u(f(v10) * f(v8) + f(v22));
                                        v23 = u(f(v9) * f(v8) + f(v23));
                                        v3 = u(f(v18) * f(v6) + f(v3));
                                    }
                                }
                                exec_lo = s2;
                                if (exec_lo != 0u) {
                                    v10 = u(f(v23) * f(v2));
                                    v18 = u(f(v4) * f(v1));
                                    v19 = u(f(v22) * f(v0));
                                    v9 = u(-f(v4) * f(v0) + f(v10));
                                    v10 = u(-f(v22) * f(v2) + f(v18));
                                    v19 = u(f(v1) * -f(v23) + f(v19));
                                    v18 = u(f(v3) * f(v2) + f(v19));
                                    v9 = u(f(v1) * f(v3) + f(v9));
                                    v10 = u(f(v0) * f(v3) + f(v10));
                                    v19 = u(-f(v23) * f(v9));
                                    v21 = u(f(v4) * f(v2));
                                    v20 = u(-f(v4) * f(v10));
                                    v2 = u(-f(v22) * f(v18));
                                    v19 = u(f(v10) * f(v22) + f(v19));
                                    v21 = u(f(v1) * f(v22) + f(v21));
                                    v1 = u(f(v23) * f(v18) + f(v20));
                                    v2 = u(f(v9) * f(v4) + f(v2));
                                    v32 = u(f(v3) * f(v10) + f(v2));
                                    v19 = u(f(v18) * f(v3) + f(v19));
                                    v21 = u(f(v0) * f(v23) + f(v21));
                                    v1 = u(f(v9) * f(v3) + f(v1));
                                    v30 = u(f(v21) * f(v4) + f(v19));
                                    v31 = u(f(v21) * f(v22) + f(v1));
                                    v32 = u(f(v23) * f(v21) + f(v32));
                                }
                            }
                            {
                                uint m_out = ((s16 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint s_in = (s0 & 1u);
                                    uint s_old = exec_lo;
                                    exec_lo = (s_in & exec_lo);
                                    scc = exec_lo != 0u ? 1u : 0u;
                                    s0 = s_old;
                                    s1 = 0u;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x2u != v44) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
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
                                        {
                                            uint c_out = exec_lo != 0u && (0x3u != v44) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v4 = 0x0u;
                                            v31 = 0x0u;
                                            v32 = 0x0u;
                                            v3 = 0x3f800000u;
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
                                                v9 = u(f(v18) * f(v18));
                                                v9 = u(f(v19) * f(v19) + f(v9));
                                                v9 = u(f(v20) * f(v20) + f(v9));
                                                v9 = u(1.0 / sqrt(f(v9)));
                                                v10 = u(f(v9) * f(v19));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v10) >=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v4 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v3 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v10) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v4 = u(f(v9) * f(v20));
                                                        v6 = u(0.5 * f(v10) + 0.5);
                                                        v8 = u(-f(v18) * f(v9) + 0.0);
                                                        v10 = u(f(v4) * f(v4));
                                                        v3 = u(sqrt(f(v6)));
                                                        v18 = u(2.0 * f(v3));
                                                        v10 = u(f(v8) * f(v8) + f(v10));
                                                        v9 = u(1.0 / sqrt(f(v10)));
                                                        v10 = u(sqrt(f(v10)));
                                                        v18 = u(1.0 / f(v18));
                                                        v4 = u(f(v9) * f(v4));
                                                        v10 = u(f(v10) * f(v18));
                                                        v8 = u(f(v8) * f(v9));
                                                        v4 = u(f(v4) * f(v10));
                                                        v32 = u(f(v8) * f(v10));
                                                    }
                                                }
                                            }
                                        }
                                        exec_lo = s4;
                                    }
                                    {
                                        uint m_out = ((s2 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        exec_lo = m_out;
                                    }
                                    if (!(exec_lo == 0u)) {
                                        if (exec_lo != 0u) {
                                            v3 = u(0.5 * f(v21));
                                            v3 = u(f(0x3e22f983u) * f(v3));
                                            v8 = u(-f(v18) * f(v18) + 1.0);
                                            v4 = u(frac(f(v3)));
                                            v8 = u(f(v19) * -f(v19) + f(v8));
                                            v6 = u(sin(6.283185307 * f(v4)));
                                            v8 = u(sqrt(f(v8)));
                                            v9 = u(frac(abs(f(v3))));
                                            v4 = u(f(v18) * f(v6));
                                            v31 = u(f(v19) * f(v6));
                                            v32 = u(f(v6) * f(v8));
                                            v3 = u(cos(6.283185307 * f(v9)));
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
                                        v6 = 0x3c0efa35u;
                                        v3 = u(f(v6) * f(v19) + f(0x3fc90fdbu));
                                        v4 = u(f(v6) * f(v18) + f(0x3fc90fdbu));
                                        v8 = u(f(0x3c0efa35u) * f(v19));
                                        v9 = u(f(0x3c0efa35u) * f(v18));
                                        v3 = u(f(0x3e22f983u) * f(v3));
                                        v4 = u(f(0x3e22f983u) * f(v4));
                                        v6 = u(f(v6) * f(v20) + f(0x3fc90fdbu));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v9 = u(f(0x3e22f983u) * f(v9));
                                        v10 = u(f(0x3c0efa35u) * f(v20));
                                        v3 = u(frac(f(v3)));
                                        v18 = u(frac(f(v4)));
                                        v6 = u(f(0x3e22f983u) * f(v6));
                                        v8 = u(frac(f(v8)));
                                        v9 = u(frac(f(v9)));
                                        v20 = u(f(0x3e22f983u) * f(v10));
                                        v4 = u(sin(6.283185307 * f(v3)));
                                        v10 = u(sin(6.283185307 * f(v18)));
                                        v6 = u(frac(f(v6)));
                                        v18 = u(sin(6.283185307 * f(v8)));
                                        v19 = u(sin(6.283185307 * f(v9)));
                                        v8 = u(frac(f(v20)));
                                        v3 = u(f(v4) * f(v10));
                                        v6 = u(sin(6.283185307 * f(v6)));
                                        v8 = u(sin(6.283185307 * f(v8)));
                                        v9 = u(f(v4) * f(v19));
                                        v10 = u(f(v18) * f(v10));
                                        v4 = u(f(v6) * f(v3));
                                        v18 = u(f(v18) * f(v19));
                                        v31 = u(f(v6) * f(v9));
                                        v32 = u(f(v6) * f(v10));
                                        v3 = u(f(v8) * f(v3));
                                        v4 = u(f(v18) * f(v8) + f(v4));
                                        v31 = u(f(v10) * f(v8) + f(v31));
                                        v32 = u(f(v9) * f(v8) + f(v32));
                                        v3 = u(f(v18) * f(v6) + f(v3));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v9 = u(f(v31) * f(v0));
                                    v18 = u(f(v32) * f(v2));
                                    v20 = u(f(v4) * f(v1));
                                    v9 = u(f(v1) * -f(v32) + f(v9));
                                    v10 = u(-f(v4) * f(v0) + f(v18));
                                    v9 = u(f(v2) * f(v3) + f(v9));
                                    v20 = u(f(v2) * -f(v31) + f(v20));
                                    v21 = u(-f(v31) * f(v9));
                                    v18 = u(f(v3) * f(v0) + f(v20));
                                    v20 = u(f(v4) * f(v2));
                                    v10 = u(f(v1) * f(v3) + f(v10));
                                    v19 = u(-f(v4) * f(v18));
                                    v30 = u(-f(v32) * f(v10));
                                    v21 = u(f(v10) * f(v4) + f(v21));
                                    v20 = u(f(v1) * f(v31) + f(v20));
                                    v21 = u(f(v18) * f(v3) + f(v21));
                                    v20 = u(f(v0) * f(v32) + f(v20));
                                    v0 = u(f(v32) * f(v9) + f(v19));
                                    v30 = u(f(v18) * f(v31) + f(v30));
                                    v21 = u(f(v32) * f(v20) + f(v21));
                                    v0 = u(f(v10) * f(v3) + f(v0));
                                    v30 = u(f(v9) * f(v3) + f(v30));
                                    v2 = u(f(v41) * f(v21));
                                    v3 = u(f(v20) * f(v31) + f(v0));
                                    v30 = u(f(v4) * f(v20) + f(v30));
                                    v0 = u(f(v37) * f(v30));
                                    v1 = u(f(v41) * f(v3));
                                    v2 = u(f(v3) * -f(v42) + f(v2));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v36) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v0 = u(f(v38) * -f(v2) + f(v0));
                                    v1 = u(f(v21) * f(v42) + f(v1));
                                    v18 = u(f(v0) * f(v39));
                                    v19 = u(f(v39) * f(v1));
                                    v20 = u(f(v2) * f(v37));
                                    v18 = u(f(v1) * f(v40) + f(v18));
                                    v19 = u(f(v40) * -f(v0) + f(v19));
                                    v20 = u(f(v30) * f(v38) + f(v20));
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
                                        v4 = u(f(v18) * f(v24));
                                        v6 = u(f(v22) * f(v19));
                                        v8 = u(f(v20) * f(v23));
                                        v3 = u(-f(v22) * f(v20) + f(v4));
                                        v4 = u(-f(v18) * f(v23) + f(v6));
                                        v8 = u(f(v24) * -f(v19) + f(v8));
                                        v6 = u(f(v18) * f(v25) + f(v8));
                                        v3 = u(f(v25) * f(v19) + f(v3));
                                        v4 = u(f(v25) * f(v20) + f(v4));
                                        v8 = u(-f(v24) * f(v3));
                                        v10 = u(f(v22) * f(v18));
                                        v9 = u(-f(v22) * f(v4));
                                        v2 = u(-f(v23) * f(v6));
                                        v1 = u(f(v24) * f(v6) + f(v9));
                                        v9 = u(f(v22) * f(v3) + f(v2));
                                        v8 = u(f(v4) * f(v23) + f(v8));
                                        v10 = u(f(v23) * f(v19) + f(v10));
                                        v8 = u(f(v6) * f(v25) + f(v8));
                                        v10 = u(f(v24) * f(v20) + f(v10));
                                        v1 = u(f(v3) * f(v25) + f(v1));
                                        v9 = u(f(v4) * f(v25) + f(v9));
                                        v18 = u(f(v22) * f(v10) + f(v8));
                                        v19 = u(f(v10) * f(v23) + f(v1));
                                        v20 = u(f(v10) * f(v24) + f(v9));
                                    }
                                }
                                exec_lo = vcc_lo;
                                s0 = PfxWord(draw_block, uint(0));
                                s1 = PfxWord(draw_block, uint(1));
                                s2 = PfxWord(draw_block, uint(2));
                                s3 = PfxWord(draw_block, uint(3));
                                s4 = PfxWord(draw_block, uint(4));
                                s5 = PfxWord(draw_block, uint(5));
                                s6 = PfxWord(draw_block, uint(6));
                                s7 = PfxWord(draw_block, uint(7));
                                s8 = PfxWord(draw_block, uint(8));
                                s9 = PfxWord(draw_block, uint(9));
                                s10 = PfxWord(draw_block, uint(10));
                                s11 = PfxWord(draw_block, uint(11));
                                if (exec_lo != 0u) {
                                    v3 = u(f(s0) * f(v18));
                                    v6 = u(f(s4) * f(v18));
                                    v3 = u(f(s1) * f(v19) + f(v3));
                                    v2 = u(f(s8) * f(v18));
                                    v3 = u(f(s2) * f(v20) + f(v3));
                                    v6 = u(f(s5) * f(v19) + f(v6));
                                    v4 = u(f(v3) * f(v3));
                                    v6 = u(f(s6) * f(v20) + f(v6));
                                    v2 = u(f(s9) * f(v19) + f(v2));
                                    v1 = u(f(v6) * f(v6) + f(v4));
                                    v2 = u(f(s10) * f(v20) + f(v2));
                                    v1 = u(f(v2) * f(v2) + f(v1));
                                    v1 = u(1.0 / sqrt(f(v1)));
                                    v30 = u(f(v1) * f(v3));
                                    v31 = u(f(v1) * f(v6));
                                    v32 = u(f(v1) * f(v2));
                                }
                            }
                            exec_lo = s16;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v33 * 560u + 464u) >> 2;
                                    v0 = PfxWord(material, uint(b_at + 0u));
                                }
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 <= f(v0)) ? 1u : 0u;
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
                            if (exec_lo != 0u) {
                                v1 = u(log2(abs(f(v35))));
                                v0 = u(f(v0) * f(v1));
                                v0 = u(exp2(f(v0)));
                            }
                            {
                                uint m_out = ((vcc_lo & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(1.0 - f(v35), 0.0, 1.0));
                                    v1 = u(log2(abs(f(v1))));
                                    v0 = u(-f(v0) * f(v1));
                                    v0 = u(exp2(f(v0)));
                                    v0 = u(1.0 - f(v0));
                                }
                            }
                            exec_lo = vcc_lo;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v33 * 560u + 480u) >> 2;
                                    v1 = PfxWord(material, uint(b_at + 0u));
                                }
                                v2 = bfe_u(v1, 0x2u, 0x1u);
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u < v2) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v2 = bfe_u(v1, 0x6u, 0x2u);
                                v4 = (vcc_lo & 1u) != 0u ? v34 : v0;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v2) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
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
                                {
                                    uint c_out = exec_lo != 0u && (0x1a8eu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v0 = 0x1a8eu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v0 = 0xc6395u ^ v0;
                                    v0 = u(float(v0));
                                    v1 = u(f(0x3ac01c14u) * f(v0));
                                    v1 = u(frac(abs(f(v1))));
                                    v0 = u(f(0x3b800000u) * f(v0));
                                    v1 = u(f(0x402a91b9u) * f(v1));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v0)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v0 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                                    v10 = u(f(0x3ec01c14u) * f(v0));
                                    {
                                        uint b_at = (v33 * 560u + 400u) >> 2;
                                        v22 = PfxWord(material, uint(b_at + 0u));
                                        v23 = PfxWord(material, uint(b_at + 1u));
                                        v24 = PfxWord(material, uint(b_at + 2u));
                                        v25 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v33 * 560u + 272u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v33 * 560u + 336u) >> 2;
                                        v18 = PfxWord(material, uint(b_at + 0u));
                                        v19 = PfxWord(material, uint(b_at + 1u));
                                        v20 = PfxWord(material, uint(b_at + 2u));
                                        v21 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v33 * 560u + 208u) >> 2;
                                        v6 = PfxWord(material, uint(b_at + 0u));
                                        v7 = PfxWord(material, uint(b_at + 1u));
                                        v8 = PfxWord(material, uint(b_at + 2u));
                                        v9 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v33 = u(f(v22) - f(v0));
                                    v34 = u(f(v18) - f(v6));
                                    v22 = u(f(v23) - f(v1));
                                    v18 = u(f(v19) - f(v7));
                                    v19 = u(f(v24) - f(v2));
                                    v20 = u(f(v20) - f(v8));
                                    v23 = u(f(v25) - f(v3));
                                    v21 = u(f(v21) - f(v9));
                                    v0 = u(f(v10) * f(v33) + f(v0));
                                    v33 = u(f(v34) * f(v10) + f(v6));
                                    v1 = u(f(v10) * f(v22) + f(v1));
                                    v7 = u(f(v10) * f(v18) + f(v7));
                                    v2 = u(f(v10) * f(v19) + f(v2));
                                    v8 = u(f(v10) * f(v20) + f(v8));
                                    v3 = u(f(v10) * f(v23) + f(v3));
                                    v9 = u(f(v10) * f(v21) + f(v9));
                                    v37 = u(f(v4) * f(v1) + f(v7));
                                    v18 = u(f(v4) * f(v2) + f(v8));
                                    v33 = u(f(v0) * f(v4) + f(v33));
                                    v9 = u(f(v3) * f(v4) + f(v9));
                                }
                            }
                            {
                                uint m_out = ((s4 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v0 = bfe_u(v1, 0x1u, 0x1u);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x0u != v0) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v0 = bfe_u(v1, 0x10u, 0x8u);
                                    v1 = bfe_u(v1, 0x8u, 0x8u);
                                    v2 = 0x0u;
                                }
                                {
                                    uint s_in = (vcc_lo & 1u);
                                    uint s_old = exec_lo;
                                    exec_lo = (s_in & exec_lo);
                                    scc = exec_lo != 0u ? 1u : 0u;
                                    s6 = s_old;
                                    s7 = 0u;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x1a8eu > 0xffffffffu -
                                            v7) ? 1u : 0u;
                                        if (exec_lo != 0u) v2 = 0x1a8eu + v7;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v2 = 0xc6395u ^ v2;
                                        v2 = u(float(v2));
                                        v3 = u(f(0x3ac01c14u) * f(v2));
                                        v3 = u(frac(abs(f(v3))));
                                        v2 = u(f(0x3b800000u) * f(v2));
                                        v3 = u(f(0x402a91b9u) * f(v3));
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (0.0 > f(v2)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v2 = v1 * v0;
                                        v3 = (vcc_lo & 1u) != 0u ? (v3 ^ 0x80000000u) : v3;
                                        v2 = u(float(v2));
                                        v2 = u(f(v3) * f(v2));
                                        v2 = u(f(0x3ec01c14u) * f(v2));
                                    }
                                }
                                exec_lo = s6;
                                if (exec_lo != 0u) {
                                    v3 = u(float(v1));
                                    v6 = u(1.0 / f(v3));
                                    v6 = u(f(0x4f800000u) * f(v6));
                                    v6 = cvt_u32(f(v6));
                                    v7 = v1 * v6;
                                    v8 = mul_hi_u(v1, v6);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v7 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v9 = 0x0u - v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v8)) ? 1u : 0u;
                                    s6 = c_out;
                                    s7 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v7 = (s6 & 1u) != 0u ? v7 : v9;
                                    v8 = mul_hi_u(v7, v6);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 > v6) ? 1u : 0u;
                                    if (exec_lo != 0u) v7 = v6 - v8;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v6 > 0xffffffffu - v8) ? 1u : 0u;
                                    if (exec_lo != 0u) v8 = v6 + v8;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v6 = u(float(v0));
                                    v7 = (s6 & 1u) != 0u ? v7 : v8;
                                    v8 = u(1.0 / f(v6));
                                    v8 = u(f(0x4f800000u) * f(v8));
                                    v10 = cvt_u32(f(v8));
                                    v18 = mul_hi_u(v0, v10);
                                    {
                                        uint b_at = (v33 * 560u + 176u) >> 2;
                                        v8 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    {
                                        uint b_at = (v33 * 560u + 192u) >> 2;
                                        v9 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v19 = v0 * v10;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v18)) ? 1u : 0u;
                                    s6 = c_out;
                                    s7 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v19 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v18 = 0x0u - v19;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v18 = (s6 & 1u) != 0u ? v19 : v18;
                                    v19 = mul_hi_u(v18, v10);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v1)) ? 1u : 0u;
                                    s8 = c_out;
                                    s9 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v19 > v10) ? 1u : 0u;
                                    if (exec_lo != 0u) v18 = v10 - v19;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v10 > 0xffffffffu - v19) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v10 = v10 + v19;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v10 = (s6 & 1u) != 0u ? v18 : v10;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v0)) ? 1u : 0u;
                                    s10 = c_out;
                                    s11 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v6 = u(1.0 / f(v6));
                                    v18 = u(1.0 / f(v3));
                                    v2 = u(f(v8) + f(v2));
                                    v2 = u(f(v4) * f(v9) + f(v2));
                                    v2 = cvt_u32(f(v2));
                                    v4 = mul_hi_u(v7, v2);
                                    v7 = v4 * v1;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v7 > v2) ? 1u : 0u;
                                    if (exec_lo != 0u) v8 = v2 - v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 >= v1) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v2 >= v7) ? 1u : 0u;
                                    s6 = c_out;
                                    s7 = 0u;
                                }
                                {
                                    uint m_out = ((s6 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v4, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v4 = 0x0u + v4 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v4, (s6 & 1u)) != 0u) ? 1u
                                        : 0u;
                                    if (exec_lo != 0u) v4 = 0xffffffffu + v4 + (s6 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v4 = (s8 & 1u) != 0u ? v4 : 0xffffffffu;
                                    v7 = mul_hi_u(v10, v4);
                                    v8 = v7 * v0;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 > v4) ? 1u : 0u;
                                    if (exec_lo != 0u) v9 = v4 - v8;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v9 >= v0) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v4 >= v8) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v1 = v4 * v1;
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v7, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v7 = 0x0u + v7 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v7, (s0 & 1u)) != 0u) ? 1u
                                        : 0u;
                                    if (exec_lo != 0u) v7 = 0xffffffffu + v7 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v7 = (s10 & 1u) != 0u ? v7 : 0xffffffffu;
                                    v0 = v7 * v0;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v0 > v4) ? 1u : 0u;
                                    if (exec_lo != 0u) v0 = v4 - v0;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v1 > v2) ? 1u : 0u;
                                    if (exec_lo != 0u) v1 = v2 - v1;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v2 = u(float(v0));
                                    v1 = u(float(v1));
                                    v37 = u(f(v2) * f(v6));
                                    v9 = u(f(v2) * f(v6) + f(v6));
                                    v33 = u(f(v1) * f(v18));
                                    v18 = u(f(v18) * f(v1) + f(v18));
                                }
                            }
                            exec_lo = s4;
                            if (exec_lo != 0u) {
                                v3 = u(float(int(v12)));
                                v4 = u(f(0x3a800000u) * f(v3));
                                v1 = u(f(v18) - f(v33));
                                v3 = 0x3f7ffffeu;
                                v7 = u(float(int(v13)));
                                v7 = u(f(0x3a800000u) * f(v7));
                                v6 = u(f(v9) - f(v37));
                                v38 = 0x3f800000u;
                                v33 = u(f(v4) * f(v1) + f(v33));
                                v37 = u(f(v7) * f(v6) + f(v37));
                            }
                            s0 = PfxWord(vertex_constants, uint(48));
                            s1 = PfxWord(vertex_constants, uint(49));
                            s2 = PfxWord(vertex_constants, uint(50));
                            s3 = PfxWord(vertex_constants, uint(51));
                            s4 = PfxWord(vertex_constants, uint(52));
                            s5 = PfxWord(vertex_constants, uint(53));
                            s6 = PfxWord(vertex_constants, uint(54));
                            s7 = PfxWord(vertex_constants, uint(55));
                            s8 = PfxWord(draw_block, uint(76));
                            if (exec_lo != 0u) {
                                v0 = u(f(s7) * f(v5));
                                v4 = s7;
                                v2 = s1;
                                v1 = s2;
                                v2 = u(f(s5) - f(v2));
                                v1 = u(f(s6) - f(v1));
                            }
                            {
                                uint c_out = exec_lo != 0u && (f(s8) >= f(v3)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v3 = s0;
                                v3 = u(f(s4) - f(v3));
                                v0 = u(clamp(-f(s3) * f(v4) + f(v0), 0.0, 1.0));
                                v39 = u(f(v3) * f(v0) + f(s0));
                                v40 = u(f(v2) * f(v0) + f(s1));
                                v41 = u(f(v1) * f(v0) + f(s2));
                            }
                            if (!((vcc_lo & 1u) == 0u)) {
                                if (exec_lo != 0u) {
                                    v0 = v11 << (0x4u & 31u);
                                    {
                                        uint b_at = (v0) >> 2;
                                        v0 = PfxWord(color, uint(b_at + 0u));
                                        v1 = PfxWord(color, uint(b_at + 1u));
                                        v2 = PfxWord(color, uint(b_at + 2u));
                                    }
                                    v14 = u(f(v0) * f(v14));
                                    v15 = u(f(v15) * f(v1));
                                    v16 = u(f(v16) * f(v2));
                                }
                            }
                        }
                    }
                }
            }
            exec_lo = s40;
            if (exec_lo != 0u) {
                v2 = 0x3u;
            }
        }
    }
    exec_lo = s14;
    pfx_position = float4(f(v26), f(v28), 0.5 * (f(v29) - f(v27)), f(v29));
    if (exec_lo != 0u) {
        v0 = 0x0u;
    }
    attr3 = float4(f(v40), f(v41), f(v17), f(v0));
    attr2 = float4(f(v30), f(v31), f(v32), f(v39));
    attr1 = float4(f(v14), f(v15), f(v16), f(v38));
    attr0 = float4(f(v33), f(v37), f(v0), f(v0));
    return;
}

PfxVsOut main(uint sv_vertex_id : SV_VertexID, uint sv_instance_id : SV_InstanceID) {
    pfx_vertex_index = pfx_first_vertex + sv_vertex_id;
    pfx_instance_index = pfx_base_instance + sv_instance_id;
    draw_index = 0u;
    pfx_position = float4(0.0, 0.0, 0.0, 0.0);
    attr0 = float4(0.0, 0.0, 0.0, 0.0);
    attr1 = float4(0.0, 0.0, 0.0, 0.0);
    attr2 = float4(0.0, 0.0, 0.0, 0.0);
    attr3 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxVsOut o;
    o.position = pfx_position;
    o.draw_index = draw_index;
    o.loc0 = attr0;
    o.loc1 = attr1;
    o.loc2 = attr2;
    o.loc3 = attr3;
    return o;
}
