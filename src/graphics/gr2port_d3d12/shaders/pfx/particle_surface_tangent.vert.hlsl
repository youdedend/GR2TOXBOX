// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_surface_tangent.vert.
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
static float4 attr4;
struct PfxVsOut {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
    float4 loc1 : TEXCOORD1;
    float4 loc2 : TEXCOORD2;
    float4 loc3 : TEXCOORD3;
    float4 loc4 : TEXCOORD4;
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
    uint v48 = 0u, v49 = 0u, v50 = 0u, v51 = 0u, v52 = 0u, v53 = 0u, v54 = 0u, v55 = 0u;
    uint v56 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u;
    uint s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u;
    uint s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u;
    uint s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u, s40 = 0u, s41 = 0u;
    uint s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s46 = 0u, s47 = 0u;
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
    const float4 mesh_tangent = PfxMeshTangent(mesh, pfx_vertex_index);
    v16 = u(mesh_tangent.x);
    v17 = u(mesh_tangent.y);
    v18 = u(mesh_tangent.z);
    v19 = u(mesh_tangent.w);
    if (exec_lo != 0u) {
        v23 = 0x0u;
        v36 = 0x0u;
        v37 = 0x0u;
        v53 = 0x0u;
        v40 = 0x0u;
        v41 = 0x0u;
        v42 = 0x0u;
        v48 = 0x0u;
        v44 = 0x0u;
        v45 = 0x0u;
        v43 = 0x0u;
        v39 = 0x0u;
        v20 = 0x0u;
        v21 = 0x0u;
        v22 = 0x0u;
        v47 = 0x0u;
        v50 = 0x0u;
        v51 = 0x0u;
        v52 = 0x0u;
        v32 = 0x0u;
    }
    s14 = PfxWord(draw_block, uint(80));
    if (exec_lo != 0u) {
        v34 = 0x0u;
        v55 = 0x0u;
        v35 = 0x0u;
        v46 = abs_diff(s14, 0x0u) + v3;
        {
            uint b_at = (v46 * 64u + 16u) >> 2;
            v24 = PfxWord(particle, uint(b_at + 0u));
            v25 = PfxWord(particle, uint(b_at + 1u));
            v26 = PfxWord(particle, uint(b_at + 2u));
            v27 = PfxWord(particle, uint(b_at + 3u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (!(f(v27) <= 0.0)) ? 1u : 0u;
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
                uint b_at = (v46 * 64u + 48u) >> 2;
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
                        v14 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                        {
                            uint b_at = (v11 * 128u + 32u) >> 2;
                            v49 = PfxWord(emitter, uint(b_at + 0u));
                        }
                        {
                            uint b_at = (v49 * 256u + 160u) >> 2;
                            v0 = PfxWord(description, uint(b_at + 0u));
                            v1 = PfxWord(description, uint(b_at + 1u));
                            v2 = PfxWord(description, uint(b_at + 2u));
                            v3 = PfxWord(description, uint(b_at + 3u));
                        }
                        {
                            uint b_at = (v49 * 256u + 144u) >> 2;
                            v28 = PfxWord(description, uint(b_at + 0u));
                            v29 = PfxWord(description, uint(b_at + 1u));
                            v30 = PfxWord(description, uint(b_at + 2u));
                            v31 = PfxWord(description, uint(b_at + 3u));
                        }
                        v0 = u(f(v3) - f(v31));
                        v0 = u(f(v14) * f(v0));
                        v0 = u(f(v0) * f(0x3ec01c14u) + f(v31));
                        v14 = u(f(v0) - f(v27));
                        v0 = u(1.0 / f(v0));
                        v15 = u(f(v0) * f(v14));
                    }
                    {
                        uint c_out = exec_lo != 0u && (!(f(v15) < 0.0)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    if (!(exec_lo == 0u)) {
                        {
                            uint c_out = exec_lo != 0u && (!(f(v15) > 1.0)) ? 1u : 0u;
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
                                v24 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v11 * 128u + 36u) >> 2;
                                    v0 = PfxWord(emitter, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v0 * 192u + 180u) >> 2;
                                    v0 = PfxWord(effect, uint(b_at + 0u));
                                }
                                v27 = v0 << (0x6u & 31u);
                                v39 = abs_diff(s3, 0x0u) + v27;
                                {
                                    uint b_at = (v39 * 560u + 500u) >> 2;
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
                                    v0 = abs_diff(v0, 0x0u) + v27;
                                    v3 = 0x7ffu & v0;
                                    v20 = v0 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v3;
                                    v3 = u(float(v3));
                                    v1 = u(float(v1));
                                    v2 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v2) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v2) * f(v3) + f(vcc_lo), 0.0, 1.0));
                                    v3 = v20 << (0x6u & 31u);
                                    v3 = u(float(v3));
                                    v2 = u(f(v1) - f(v0));
                                    v1 = u(clamp(max(0.0, f(v15)), 0.0, 1.0));
                                    v1 = u(f(v1) * f(0x427c0000u) + f(v3));
                                    v3 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v3) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v39 * 560u + 516u) >> 2;
                                        v3 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v3) * f(v2));
                                    v0 = u(f(v24) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v20 = u(t_out.x);
                                        v21 = u(t_out.y);
                                        v22 = u(t_out.z);
                                        v23 = u(t_out.w);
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
                                        uint b_at = (v39 * 560u + 80u) >> 2;
                                        v20 = PfxWord(material, uint(b_at + 0u));
                                        v21 = PfxWord(material, uint(b_at + 1u));
                                        v22 = PfxWord(material, uint(b_at + 2u));
                                        v23 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v39 * 560u + 64u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v20 = u(f(v20) - f(v0));
                                    v21 = u(f(v21) - f(v1));
                                    v22 = u(f(v22) - f(v2));
                                    v23 = u(f(v23) - f(v3));
                                    v20 = u(f(v20) * f(v24) + f(v0));
                                    v21 = u(f(v21) * f(v24) + f(v1));
                                    v22 = u(f(v22) * f(v24) + f(v2));
                                    v23 = u(f(v23) * f(v24) + f(v3));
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
                                    uint b_at = (v39 * 560u + 496u) >> 2;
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
                                    v0 = abs_diff(v0, 0x0u) + v27;
                                    v24 = 0x7ffu & v0;
                                    v25 = v0 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v24;
                                    v24 = u(float(v24));
                                    v1 = u(float(v1));
                                    v2 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v2) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v2) * f(v24) + f(vcc_lo), 0.0, 1.0));
                                    v24 = v25 << (0x6u & 31u);
                                    v24 = u(float(v24));
                                    v2 = u(f(v1) - f(v0));
                                    v1 = u(clamp(max(0.0, f(v15)), 0.0, 1.0));
                                    v1 = u(f(v1) * f(0x427c0000u) + f(v24));
                                    v24 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v24) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v39 * 560u + 512u) >> 2;
                                        v24 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v24) * f(v2));
                                    v0 = u(f(v3) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v36 = u(t_out.x);
                                        v37 = u(t_out.y);
                                        v38 = u(t_out.z);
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
                                        uint b_at = (v39 * 560u + 112u) >> 2;
                                        v24 = PfxWord(material, uint(b_at + 0u));
                                        v25 = PfxWord(material, uint(b_at + 1u));
                                        v26 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    {
                                        uint b_at = (v39 * 560u + 96u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    v24 = u(f(v24) - f(v0));
                                    v25 = u(f(v25) - f(v1));
                                    v26 = u(f(v26) - f(v2));
                                    v36 = u(f(v24) * f(v3) + f(v0));
                                    v37 = u(f(v25) * f(v3) + f(v1));
                                    v38 = u(f(v26) * f(v3) + f(v2));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v49 * 256u + 12u) >> 2;
                                    v0 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v11 * 128u) >> 2;
                                    v28 = PfxWord(emitter, uint(b_at + 0u));
                                    v29 = PfxWord(emitter, uint(b_at + 1u));
                                    v30 = PfxWord(emitter, uint(b_at + 2u));
                                    v31 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v0 = 0x100u & v0;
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
                                vcc_lo = s_old;
                                vcc_hi = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v37 = u(f(v31) * f(v37));
                                    v31 = 0x3f800000u;
                                    {
                                        uint b_at = (v11 * 128u + 96u) >> 2;
                                        v0 = PfxWord(emitter, uint(b_at + 0u));
                                        v1 = PfxWord(emitter, uint(b_at + 1u));
                                    }
                                    v36 = u(f(v36) * f(v1));
                                    v38 = u(f(v38) * f(v1));
                                }
                            }
                            exec_lo = vcc_lo;
                            {
                                uint c_out = exec_lo != 0u && (0x1a57u > 0xffffffffu - v7) ? 1u
                                    : 0u;
                                if (exec_lo != 0u) v0 = 0x1a57u + v7;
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
                                v40 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v39 * 560u + 504u) >> 2;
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
                                    v0 = abs_diff(v0, 0x0u) + v27;
                                    v3 = 0x7ffu & v0;
                                    v24 = v0 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v3;
                                    v3 = u(float(v3));
                                    v1 = u(float(v1));
                                    v2 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v2) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v2) * f(v3) + f(vcc_lo), 0.0, 1.0));
                                    v3 = v24 << (0x6u & 31u);
                                    v3 = u(float(v3));
                                    v2 = u(f(v1) - f(v0));
                                    v1 = u(clamp(max(0.0, f(v15)), 0.0, 1.0));
                                    v1 = u(f(v1) * f(0x427c0000u) + f(v3));
                                    v3 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v3) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v39 * 560u + 520u) >> 2;
                                        v3 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v3) * f(v2));
                                    v0 = u(f(v40) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v0 = u(t_out.x);
                                        v1 = u(t_out.y);
                                        v2 = u(t_out.z);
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
                                    if (exec_lo != 0u) v0 = 0x2656u + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v0 = 0xc6395u ^ v0;
                                    v1 = u(float(v0));
                                    v0 = u(f(0x3b800000u) * f(v1));
                                    v1 = u(f(0x3ac01c14u) * f(v1));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v0)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v1 = u(frac(abs(f(v1))));
                                    v1 = u(f(0x402a91b9u) * f(v1));
                                    v41 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x12ceu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v0 = 0x12ceu + v7;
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
                                    v42 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0xe9fu > 0xffffffffu - v7) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v43 = 0xe9fu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v43 = 0xc6395u ^ v43;
                                    {
                                        uint b_at = (v39 * 560u + 128u) >> 2;
                                        v32 = PfxWord(material, uint(b_at + 0u));
                                        v33 = PfxWord(material, uint(b_at + 1u));
                                        v34 = PfxWord(material, uint(b_at + 2u));
                                        v35 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v39 * 560u + 144u) >> 2;
                                        v24 = PfxWord(material, uint(b_at + 0u));
                                        v25 = PfxWord(material, uint(b_at + 1u));
                                        v26 = PfxWord(material, uint(b_at + 2u));
                                        v27 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v39 * 560u + 160u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v43 = u(float(v43));
                                    v44 = u(f(0x3b800000u) * f(v43));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v44)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v43 = u(f(0x3ac01c14u) * f(v43));
                                    v43 = u(frac(abs(f(v43))));
                                    v43 = u(f(0x402a91b9u) * f(v43));
                                    v43 = (vcc_lo & 1u) != 0u ? (v43 ^ 0x80000000u) : v43;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1a9eu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v44 = 0x1a9eu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v44 = 0xc6395u ^ v44;
                                    v44 = u(float(v44));
                                    v45 = u(f(0x3b800000u) * f(v44));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v45)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v44 = u(f(0x3ac01c14u) * f(v44));
                                    v44 = u(frac(abs(f(v44))));
                                    v44 = u(f(0x402a91b9u) * f(v44));
                                    v44 = (vcc_lo & 1u) != 0u ? (v44 ^ 0x80000000u) : v44;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x166fu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v45 = 0x166fu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v45 = 0xc6395u ^ v45;
                                    v45 = u(float(v45));
                                    v47 = u(f(0x3ac01c14u) * f(v45));
                                    v47 = u(frac(abs(f(v47))));
                                    v45 = u(f(0x3b800000u) * f(v45));
                                    v47 = u(f(0x402a91b9u) * f(v47));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v45)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v47 = (vcc_lo & 1u) != 0u ? (v47 ^ 0x80000000u) : v47;
                                    v45 = u(f(0x3ec01c14u) * f(v41));
                                    v41 = u(f(0x3ec01c14u) * f(v42));
                                    v42 = u(f(0x3ec01c14u) * f(v43));
                                    v43 = u(f(0x3ec01c14u) * f(v44));
                                    v44 = u(f(0x3ec01c14u) * f(v47));
                                    v35 = u(f(v35) - f(v34));
                                    v33 = u(f(v33) - f(v32));
                                    v27 = u(f(v27) - f(v26));
                                    v25 = u(f(v25) - f(v24));
                                    v3 = u(f(v3) - f(v2));
                                    v1 = u(f(v1) - f(v0));
                                    v34 = u(f(v45) * f(v35) + f(v34));
                                    v32 = u(f(v40) * f(v33) + f(v32));
                                    v26 = u(f(v41) * f(v27) + f(v26));
                                    v24 = u(f(v42) * f(v25) + f(v24));
                                    v2 = u(f(v43) * f(v3) + f(v2));
                                    v3 = u(f(v1) * f(v44) + f(v0));
                                    v0 = u(f(v14) * f(v34) + f(v32));
                                    v1 = u(f(v14) * f(v26) + f(v24));
                                    v2 = u(f(v14) * f(v2) + f(v3));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                v24 = 0x3c8ef921u;
                                v25 = u(f(v24) * f(v0) + f(0x3fc90fdbu));
                                v25 = u(f(0x3e22f983u) * f(v25));
                                v25 = u(frac(f(v25)));
                                v3 = u(f(v24) * f(v1) + f(0x3fc90fdbu));
                                v0 = u(f(0x3c8ef921u) * f(v0));
                                v1 = u(f(0x3c8ef921u) * f(v1));
                                v3 = u(f(0x3e22f983u) * f(v3));
                                v1 = u(f(0x3e22f983u) * f(v1));
                                v26 = u(f(0x3c8ef921u) * f(v2));
                                v3 = u(frac(f(v3)));
                                v1 = u(frac(f(v1)));
                                v24 = u(f(v24) * f(v2) + f(0x3fc90fdbu));
                                v2 = u(f(0x3e22f983u) * f(v0));
                                v2 = u(frac(f(v2)));
                                v0 = u(f(0x3e22f983u) * f(v26));
                                v24 = u(f(0x3e22f983u) * f(v24));
                                v26 = u(frac(f(v24)));
                                v24 = u(frac(f(v0)));
                                v44 = u(sin(6.283185307 * f(v25)));
                                v40 = u(sin(6.283185307 * f(v3)));
                                v42 = u(sin(6.283185307 * f(v26)));
                                v45 = u(sin(6.283185307 * f(v2)));
                                v41 = u(sin(6.283185307 * f(v1)));
                                v43 = u(sin(6.283185307 * f(v24)));
                                {
                                    uint b_at = (v49 * 256u + 196u) >> 2;
                                    v25 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v46 * 64u + 32u) >> 2;
                                    v0 = PfxWord(particle, uint(b_at + 0u));
                                    v1 = PfxWord(particle, uint(b_at + 1u));
                                    v2 = PfxWord(particle, uint(b_at + 2u));
                                    v3 = PfxWord(particle, uint(b_at + 3u));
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
                                v47 = 0xffu & v25;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x5u != v47) ? 1u : 0u;
                                s42 = c_out;
                                s43 = 0u;
                            }
                            {
                                uint s_in = (s42 & 1u);
                                uint s_old = exec_lo;
                                exec_lo = (s_in & exec_lo);
                                scc = exec_lo != 0u ? 1u : 0u;
                                s0 = s_old;
                                s1 = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint c_out = exec_lo != 0u && (0x2u != v47) ? 1u : 0u;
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
                                        uint c_out = exec_lo != 0u && (0x3u != v47) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v50 = 0x0u;
                                        v48 = 0x0u;
                                        v52 = 0x0u;
                                        v51 = 0x3f800000u;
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
                                        if (exec_lo != 0u) {
                                            v24 = u(f(v0) * f(v0));
                                            v24 = u(f(v1) * f(v1) + f(v24));
                                            v24 = u(f(v2) * f(v2) + f(v24));
                                            v25 = u(1.0 / sqrt(f(v24)));
                                            v26 = u(f(v25) * f(v1));
                                        }
                                        vcc_lo = 0x3f7fff58u;
                                        {
                                            uint c_out = exec_lo != 0u && (!(f(v26) >=
                                                f(vcc_lo))) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!(exec_lo == 0u)) {
                                            if (exec_lo != 0u) {
                                                v50 = 0x3f800000u;
                                            }
                                            vcc_lo = 0xbf7fff58u;
                                            if (exec_lo != 0u) {
                                                v51 = 0x0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v26) <=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v24 = u(f(v25) * f(v2));
                                                    v26 = u(0.5 * f(v26) + 0.5);
                                                    v25 = u(-f(v0) * f(v25) + 0.0);
                                                    v27 = u(f(v24) * f(v24));
                                                    v51 = u(sqrt(f(v26)));
                                                    v32 = u(2.0 * f(v51));
                                                    v27 = u(f(v25) * f(v25) + f(v27));
                                                    v26 = u(1.0 / sqrt(f(v27)));
                                                    v27 = u(sqrt(f(v27)));
                                                    v32 = u(1.0 / f(v32));
                                                    v24 = u(f(v26) * f(v24));
                                                    v27 = u(f(v27) * f(v32));
                                                    v25 = u(f(v25) * f(v26));
                                                    v50 = u(f(v24) * f(v27));
                                                    v52 = u(f(v25) * f(v27));
                                                }
                                            }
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
                                        v24 = u(0.5 * f(v3));
                                        v25 = u(f(0x3e22f983u) * f(v24));
                                        v26 = u(-f(v0) * f(v0) + 1.0);
                                        v24 = u(frac(f(v25)));
                                        v26 = u(f(v1) * -f(v1) + f(v26));
                                        v24 = u(sin(6.283185307 * f(v24)));
                                        v26 = u(sqrt(f(v26)));
                                        v25 = u(frac(abs(f(v25))));
                                        v50 = u(f(v0) * f(v24));
                                        v48 = u(f(v1) * f(v24));
                                        v52 = u(f(v24) * f(v26));
                                        v51 = u(cos(6.283185307 * f(v25)));
                                    }
                                }
                                exec_lo = s4;
                            }
                            {
                                uint m_out = ((s0 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v27 = 0x3c0efa35u;
                                    v25 = u(f(v27) * f(v1) + f(0x3fc90fdbu));
                                    v26 = u(f(v27) * f(v0) + f(0x3fc90fdbu));
                                    v32 = u(f(0x3c0efa35u) * f(v1));
                                    v24 = u(f(0x3c0efa35u) * f(v0));
                                    v25 = u(f(0x3e22f983u) * f(v25));
                                    v26 = u(f(0x3e22f983u) * f(v26));
                                    v27 = u(f(v27) * f(v2) + f(0x3fc90fdbu));
                                    v32 = u(f(0x3e22f983u) * f(v32));
                                    v35 = u(f(0x3e22f983u) * f(v24));
                                    v24 = u(f(0x3c0efa35u) * f(v2));
                                    v25 = u(frac(f(v25)));
                                    v26 = u(frac(f(v26)));
                                    v33 = u(f(0x3e22f983u) * f(v27));
                                    v34 = u(frac(f(v32)));
                                    v35 = u(frac(f(v35)));
                                    v24 = u(f(0x3e22f983u) * f(v24));
                                    v27 = u(sin(6.283185307 * f(v25)));
                                    v32 = u(sin(6.283185307 * f(v26)));
                                    v25 = u(frac(f(v33)));
                                    v33 = u(sin(6.283185307 * f(v34)));
                                    v34 = u(sin(6.283185307 * f(v35)));
                                    v35 = u(frac(f(v24)));
                                    v26 = u(f(v27) * f(v32));
                                    v24 = u(sin(6.283185307 * f(v25)));
                                    v25 = u(sin(6.283185307 * f(v35)));
                                    v27 = u(f(v27) * f(v34));
                                    v32 = u(f(v33) * f(v32));
                                    v50 = u(f(v24) * f(v26));
                                    v33 = u(f(v33) * f(v34));
                                    v48 = u(f(v24) * f(v27));
                                    v52 = u(f(v24) * f(v32));
                                    v51 = u(f(v25) * f(v26));
                                    v50 = u(f(v33) * f(v25) + f(v50));
                                    v48 = u(f(v32) * f(v25) + f(v48));
                                    v52 = u(f(v27) * f(v25) + f(v52));
                                    v51 = u(f(v33) * f(v24) + f(v51));
                                }
                            }
                            exec_lo = s0;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v46 * 64u) >> 2;
                                    v32 = PfxWord(particle, uint(b_at + 0u));
                                    v33 = PfxWord(particle, uint(b_at + 1u));
                                    v34 = PfxWord(particle, uint(b_at + 2u));
                                    v35 = PfxWord(particle, uint(b_at + 3u));
                                }
                                {
                                    uint b_at = (v39 * 560u + 544u) >> 2;
                                    v53 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v49 * 256u + 72u) >> 2;
                                    v46 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v11 * 128u + 16u) >> 2;
                                    v24 = PfxWord(emitter, uint(b_at + 0u));
                                    v25 = PfxWord(emitter, uint(b_at + 1u));
                                    v26 = PfxWord(emitter, uint(b_at + 2u));
                                    v27 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v4 = u(f(v4) * f(v35));
                                v38 = u(f(v35) * f(v38));
                                v35 = u(f(v35) * f(v37));
                                v37 = u(f(v4) * f(v36));
                                v4 = u(f(v38) * f(v6));
                                v36 = u(f(v35) * f(v5));
                                v35 = u(f(v52) * f(v37));
                                v38 = u(f(v50) * f(v36));
                                v49 = u(f(v48) * f(v4));
                                v6 = u(-f(v50) * f(v4) + f(v35));
                                v35 = u(-f(v48) * f(v37) + f(v38));
                                v49 = u(f(v36) * -f(v52) + f(v49));
                                v38 = u(f(v51) * f(v37) + f(v49));
                                v6 = u(f(v36) * f(v51) + f(v6));
                                v35 = u(f(v4) * f(v51) + f(v35));
                                v55 = u(-f(v52) * f(v6));
                                v56 = u(f(v50) * f(v37));
                                v54 = u(-f(v50) * f(v35));
                                v37 = u(-f(v48) * f(v38));
                                v49 = 0x8u & v53;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v49) ? 1u : 0u;
                                s44 = c_out;
                                s45 = 0u;
                            }
                            if (exec_lo != 0u) {
                                v55 = u(f(v35) * f(v48) + f(v55));
                                v56 = u(f(v36) * f(v48) + f(v56));
                                v36 = u(f(v52) * f(v38) + f(v54));
                                v37 = u(f(v6) * f(v50) + f(v37));
                                v55 = u(f(v38) * f(v51) + f(v55));
                                v56 = u(f(v4) * f(v52) + f(v56));
                                v36 = u(f(v6) * f(v51) + f(v36));
                                v6 = u(f(v51) * f(v35) + f(v37));
                                v35 = u(f(v56) * f(v48) + f(v36));
                                v55 = u(f(v50) * f(v56) + f(v55));
                                v6 = u(f(v52) * f(v56) + f(v6));
                            }
                            {
                                uint s_in = (s44 & 1u);
                                uint s_old = exec_lo;
                                exec_lo = (s_in & exec_lo);
                                scc = exec_lo != 0u ? 1u : 0u;
                                s46 = s_old;
                                s47 = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v46) ? 1u : 0u;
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
                                        v37 = u(f(v32) * f(v26));
                                        v38 = u(f(v24) * f(v33));
                                        v48 = u(f(v34) * f(v25));
                                        v36 = u(-f(v24) * f(v34) + f(v37));
                                        v37 = u(-f(v32) * f(v25) + f(v38));
                                        v48 = u(f(v26) * -f(v33) + f(v48));
                                        v38 = u(f(v32) * f(v27) + f(v48));
                                        v36 = u(f(v27) * f(v33) + f(v36));
                                        v37 = u(f(v27) * f(v34) + f(v37));
                                        v48 = u(-f(v26) * f(v36));
                                        v50 = u(f(v24) * f(v32));
                                        v49 = u(-f(v24) * f(v37));
                                        v32 = u(-f(v25) * f(v38));
                                        v48 = u(f(v37) * f(v25) + f(v48));
                                        v50 = u(f(v25) * f(v33) + f(v50));
                                        v33 = u(f(v26) * f(v38) + f(v49));
                                        v32 = u(f(v36) * f(v24) + f(v32));
                                        v48 = u(f(v38) * f(v27) + f(v48));
                                        v50 = u(f(v26) * f(v34) + f(v50));
                                        v34 = u(f(v27) * f(v37) + f(v32));
                                        v33 = u(f(v36) * f(v27) + f(v33));
                                        v48 = u(f(v50) * f(v24) + f(v48));
                                        v33 = u(f(v25) * f(v50) + f(v33));
                                        v34 = u(f(v26) * f(v50) + f(v34));
                                        v32 = u(f(v31) * f(v48) + f(v28));
                                        v33 = u(f(v31) * f(v33) + f(v29));
                                        v34 = u(f(v31) * f(v34) + f(v30));
                                    }
                                }
                                exec_lo = vcc_lo;
                                if (exec_lo != 0u) {
                                    v28 = u(1.0 / f(s2));
                                    v30 = u(-f(s6) * f(v28));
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
                                    v4 = u(f(s35) + f(v55));
                                    v28 = u(f(s39) + f(v35));
                                    v4 = u(f(s32) * f(v32) + f(v4));
                                    v35 = u(f(s36) * f(v32) + f(v28));
                                    v6 = u(f(s11) + f(v6));
                                    v4 = u(f(s33) * f(v33) + f(v4));
                                    v29 = s27;
                                    v4 = u(f(s34) * f(v34) + f(v4));
                                    v35 = u(f(s37) * f(v33) + f(v35));
                                    v6 = u(f(s8) * f(v32) + f(v6));
                                    v28 = u(f(s38) * f(v34) + f(v35));
                                    v35 = u(f(s9) * f(v33) + f(v6));
                                    v33 = s19;
                                    v32 = s23;
                                    v6 = s31;
                                    v29 = u(f(s24) * f(v4) + f(v29));
                                    v31 = u(f(s25) * f(v28) + f(v29));
                                    v29 = u(f(s10) * f(v34) + f(v35));
                                    v34 = u(f(s20) * f(v4) + f(v32));
                                    v33 = u(f(s16) * f(v4) + f(v33));
                                    v6 = u(f(s28) * f(v4) + f(v6));
                                    v55 = u(f(s26) * f(v29) + f(v31));
                                    v35 = u(f(s29) * f(v28) + f(v6));
                                    v33 = u(f(s17) * f(v28) + f(v33));
                                    v34 = u(f(s21) * f(v28) + f(v34));
                                    v32 = u(f(s18) * f(v29) + f(v33));
                                    v55 = u(2.0 * f(v30) + f(v55));
                                    v34 = u(f(s22) * f(v29) + f(v34));
                                    v35 = u(f(s30) * f(v29) + f(v35));
                                }
                            }
                            {
                                uint m_out = ((s46 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v36 = u(f(v44) * f(v6));
                                    v48 = u(f(v40) * f(v55));
                                    v36 = u(f(v35) * -f(v45) + f(v36));
                                    v35 = u(f(v44) * f(v35));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v46) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v48 = u(f(v41) * -f(v36) + f(v48));
                                    v35 = u(f(v6) * f(v45) + f(v35));
                                    v38 = u(f(v48) * f(v42) + f(v32));
                                    v32 = u(f(v42) * f(v35) + f(v33));
                                    v34 = u(f(v40) * f(v36) + f(v34));
                                    v6 = u(f(v41) * f(v55) + f(v34));
                                    v38 = u(f(v35) * f(v43) + f(v38));
                                    v32 = u(f(v43) * -f(v48) + f(v32));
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
                                        v34 = u(f(v26) * f(v38));
                                        v35 = u(f(v24) * f(v32));
                                        v36 = u(f(v25) * f(v6));
                                        v4 = u(-f(v24) * f(v6) + f(v34));
                                        v34 = u(-f(v25) * f(v38) + f(v35));
                                        v36 = u(f(v32) * -f(v26) + f(v36));
                                        v35 = u(f(v27) * f(v38) + f(v36));
                                        v4 = u(f(v32) * f(v27) + f(v4));
                                        v34 = u(f(v6) * f(v27) + f(v34));
                                        v36 = u(-f(v26) * f(v4));
                                        v38 = u(f(v24) * f(v38));
                                        v37 = u(-f(v24) * f(v34));
                                        v33 = u(-f(v25) * f(v35));
                                        v36 = u(f(v34) * f(v25) + f(v36));
                                        v38 = u(f(v32) * f(v25) + f(v38));
                                        v32 = u(f(v24) * f(v4) + f(v33));
                                        v37 = u(f(v35) * f(v26) + f(v37));
                                        v36 = u(f(v35) * f(v27) + f(v36));
                                        v38 = u(f(v6) * f(v26) + f(v38));
                                        v37 = u(f(v4) * f(v27) + f(v37));
                                        v32 = u(f(v34) * f(v27) + f(v32));
                                        v6 = u(f(v38) * f(v26) + f(v32));
                                        v36 = u(f(v38) * f(v24) + f(v36));
                                        v37 = u(f(v25) * f(v38) + f(v37));
                                        v38 = u(f(v31) * f(v36) + f(v28));
                                        v32 = u(f(v31) * f(v37) + f(v29));
                                        v6 = u(f(v31) * f(v6) + f(v30));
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
                                    v4 = s35;
                                    v28 = s39;
                                    v4 = u(f(s32) * f(v38) + f(v4));
                                    v34 = s11;
                                    v4 = u(f(s33) * f(v32) + f(v4));
                                    v28 = u(f(s36) * f(v38) + f(v28));
                                    v30 = s19;
                                    v33 = s23;
                                    v31 = s27;
                                    v35 = s31;
                                    v4 = u(f(s34) * f(v6) + f(v4));
                                    v28 = u(f(s37) * f(v32) + f(v28));
                                    v34 = u(f(s8) * f(v38) + f(v34));
                                    v29 = u(f(s9) * f(v32) + f(v34));
                                    v30 = u(f(s16) * f(v4) + f(v30));
                                    v28 = u(f(s38) * f(v6) + f(v28));
                                    v33 = u(f(s20) * f(v4) + f(v33));
                                    v31 = u(f(s24) * f(v4) + f(v31));
                                    v35 = u(f(s28) * f(v4) + f(v35));
                                    v32 = u(f(s17) * f(v28) + f(v30));
                                    v55 = u(f(s25) * f(v28) + f(v31));
                                    v29 = u(f(s10) * f(v6) + f(v29));
                                    v33 = u(f(s21) * f(v28) + f(v33));
                                    v35 = u(f(s29) * f(v28) + f(v35));
                                    v34 = u(f(s22) * f(v29) + f(v33));
                                    v32 = u(f(s18) * f(v29) + f(v32));
                                    v55 = u(f(s26) * f(v29) + f(v55));
                                    v35 = u(f(s30) * f(v29) + f(v35));
                                }
                                vcc_lo = vcc_lo;
                                vcc_hi = vcc_hi;
                                if (!((vcc_lo & 1u) == 0u)) {
                                    if (exec_lo != 0u) {
                                        v4 = u(1.0 / f(s2));
                                        v4 = u(-f(s6) * f(v4));
                                        v55 = u(2.0 * f(v4) + f(v55));
                                    }
                                    s0 = PfxWord(draw_block, uint(48));
                                    s1 = PfxWord(draw_block, uint(49));
                                    s2 = PfxWord(draw_block, uint(50));
                                    s3 = PfxWord(draw_block, uint(51));
                                    s4 = PfxWord(draw_block, uint(52));
                                    s5 = PfxWord(draw_block, uint(53));
                                    s6 = PfxWord(draw_block, uint(54));
                                    s7 = PfxWord(draw_block, uint(55));
                                    s8 = PfxWord(draw_block, uint(56));
                                    s9 = PfxWord(draw_block, uint(57));
                                    s10 = PfxWord(draw_block, uint(58));
                                    s11 = PfxWord(draw_block, uint(59));
                                    if (exec_lo != 0u) {
                                        v6 = s3;
                                        v28 = s7;
                                        v4 = s11;
                                        v29 = u(f(s8) * f(v32) + f(v4));
                                        v6 = u(f(s0) * f(v32) + f(v6));
                                        v28 = u(f(s4) * f(v32) + f(v28));
                                        v4 = u(f(s1) * f(v34) + f(v6));
                                        v28 = u(f(s5) * f(v34) + f(v28));
                                        v29 = u(f(s9) * f(v34) + f(v29));
                                        v4 = u(f(s2) * f(v55) + f(v4));
                                        v28 = u(f(s6) * f(v55) + f(v28));
                                        v29 = u(f(s10) * f(v55) + f(v29));
                                    }
                                }
                            }
                            exec_lo = s46;
                            if (exec_lo != 0u) {
                                v30 = u(2.0 * f(v8) + -1.0);
                                v8 = u(2.0 * f(v9) + -1.0);
                                v6 = u(2.0 * f(v10) + -1.0);
                            }
                            {
                                uint s_in = (s44 & 1u);
                                uint s_old = exec_lo;
                                exec_lo = (s_in & exec_lo);
                                scc = exec_lo != 0u ? 1u : 0u;
                                s16 = s_old;
                                s17 = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint s_in = (s42 & 1u);
                                    uint s_old = exec_lo;
                                    exec_lo = (s_in & exec_lo);
                                    scc = exec_lo != 0u ? 1u : 0u;
                                    s0 = s_old;
                                    s1 = 0u;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x2u != v47) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v47) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v10 = 0x0u;
                                            v52 = 0x0u;
                                            v54 = 0x0u;
                                            v9 = 0x3f800000u;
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
                                                v36 = u(f(v0) * f(v0));
                                                v36 = u(f(v1) * f(v1) + f(v36));
                                                v36 = u(f(v2) * f(v2) + f(v36));
                                                v36 = u(1.0 / sqrt(f(v36)));
                                                v37 = u(f(v36) * f(v1));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v37) >=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v10 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v9 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v37) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v10 = u(f(v36) * f(v2));
                                                        v31 = u(0.5 * f(v37) + 0.5);
                                                        v36 = u(-f(v0) * f(v36) + 0.0);
                                                        v38 = u(f(v10) * f(v10));
                                                        v9 = u(sqrt(f(v31)));
                                                        v48 = u(2.0 * f(v9));
                                                        v38 = u(f(v36) * f(v36) + f(v38));
                                                        v37 = u(1.0 / sqrt(f(v38)));
                                                        v38 = u(sqrt(f(v38)));
                                                        v48 = u(1.0 / f(v48));
                                                        v10 = u(f(v37) * f(v10));
                                                        v38 = u(f(v38) * f(v48));
                                                        v36 = u(f(v36) * f(v37));
                                                        v10 = u(f(v10) * f(v38));
                                                        v54 = u(f(v36) * f(v38));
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
                                            v9 = u(0.5 * f(v3));
                                            v9 = u(f(0x3e22f983u) * f(v9));
                                            v36 = u(-f(v0) * f(v0) + 1.0);
                                            v10 = u(frac(f(v9)));
                                            v36 = u(f(v1) * -f(v1) + f(v36));
                                            v31 = u(sin(6.283185307 * f(v10)));
                                            v36 = u(sqrt(f(v36)));
                                            v37 = u(frac(abs(f(v9))));
                                            v10 = u(f(v0) * f(v31));
                                            v52 = u(f(v1) * f(v31));
                                            v54 = u(f(v31) * f(v36));
                                            v9 = u(cos(6.283185307 * f(v37)));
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
                                        v36 = 0x3c0efa35u;
                                        v10 = u(f(v36) * f(v1) + f(0x3fc90fdbu));
                                        v31 = u(f(v36) * f(v0) + f(0x3fc90fdbu));
                                        v37 = u(f(0x3c0efa35u) * f(v1));
                                        v9 = u(f(0x3c0efa35u) * f(v0));
                                        v10 = u(f(0x3e22f983u) * f(v10));
                                        v31 = u(f(0x3e22f983u) * f(v31));
                                        v36 = u(f(v36) * f(v2) + f(0x3fc90fdbu));
                                        v37 = u(f(0x3e22f983u) * f(v37));
                                        v38 = u(f(0x3e22f983u) * f(v9));
                                        v9 = u(f(0x3c0efa35u) * f(v2));
                                        v10 = u(frac(f(v10)));
                                        v31 = u(frac(f(v31)));
                                        v36 = u(f(0x3e22f983u) * f(v36));
                                        v37 = u(frac(f(v37)));
                                        v49 = u(frac(f(v38)));
                                        v9 = u(f(0x3e22f983u) * f(v9));
                                        v10 = u(sin(6.283185307 * f(v10)));
                                        v38 = u(sin(6.283185307 * f(v31)));
                                        v31 = u(frac(f(v36)));
                                        v48 = u(sin(6.283185307 * f(v37)));
                                        v49 = u(sin(6.283185307 * f(v49)));
                                        v36 = u(frac(f(v9)));
                                        v9 = u(f(v10) * f(v38));
                                        v31 = u(sin(6.283185307 * f(v31)));
                                        v36 = u(sin(6.283185307 * f(v36)));
                                        v37 = u(f(v10) * f(v49));
                                        v38 = u(f(v48) * f(v38));
                                        v10 = u(f(v31) * f(v9));
                                        v48 = u(f(v48) * f(v49));
                                        v52 = u(f(v31) * f(v37));
                                        v54 = u(f(v31) * f(v38));
                                        v9 = u(f(v36) * f(v9));
                                        v10 = u(f(v48) * f(v36) + f(v10));
                                        v52 = u(f(v38) * f(v36) + f(v52));
                                        v54 = u(f(v37) * f(v36) + f(v54));
                                        v9 = u(f(v48) * f(v31) + f(v9));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v37 = u(f(v54) * f(v30));
                                    v48 = u(f(v10) * f(v8));
                                    v49 = u(f(v52) * f(v6));
                                    v36 = u(-f(v10) * f(v6) + f(v37));
                                    v37 = u(-f(v52) * f(v30) + f(v48));
                                    v49 = u(f(v8) * -f(v54) + f(v49));
                                    v48 = u(f(v9) * f(v30) + f(v49));
                                    v36 = u(f(v8) * f(v9) + f(v36));
                                    v37 = u(f(v6) * f(v9) + f(v37));
                                    v49 = u(-f(v54) * f(v36));
                                    v51 = u(f(v10) * f(v30));
                                    v50 = u(-f(v10) * f(v37));
                                    v30 = u(-f(v52) * f(v48));
                                    v49 = u(f(v37) * f(v52) + f(v49));
                                    v51 = u(f(v8) * f(v52) + f(v51));
                                    v8 = u(f(v54) * f(v48) + f(v50));
                                    v30 = u(f(v36) * f(v10) + f(v30));
                                    v53 = u(f(v9) * f(v37) + f(v30));
                                    v49 = u(f(v48) * f(v9) + f(v49));
                                    v51 = u(f(v6) * f(v54) + f(v51));
                                    v8 = u(f(v36) * f(v9) + f(v8));
                                    v36 = u(f(v51) * f(v10) + f(v49));
                                    v37 = u(f(v51) * f(v52) + f(v8));
                                    v53 = u(f(v54) * f(v51) + f(v53));
                                }
                            }
                            {
                                uint m_out = ((s16 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint s_in = (s42 & 1u);
                                    uint s_old = exec_lo;
                                    exec_lo = (s_in & exec_lo);
                                    scc = exec_lo != 0u ? 1u : 0u;
                                    s0 = s_old;
                                    s1 = 0u;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x2u != v47) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v47) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v10 = 0x0u;
                                            v53 = 0x0u;
                                            v54 = 0x0u;
                                            v9 = 0x3f800000u;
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
                                                v37 = u(f(v0) * f(v0));
                                                v37 = u(f(v1) * f(v1) + f(v37));
                                                v37 = u(f(v2) * f(v2) + f(v37));
                                                v37 = u(1.0 / sqrt(f(v37)));
                                                v38 = u(f(v37) * f(v1));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v38) >=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v10 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v9 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v38) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v10 = u(f(v37) * f(v2));
                                                        v31 = u(0.5 * f(v38) + 0.5);
                                                        v36 = u(-f(v0) * f(v37) + 0.0);
                                                        v38 = u(f(v10) * f(v10));
                                                        v9 = u(sqrt(f(v31)));
                                                        v48 = u(2.0 * f(v9));
                                                        v38 = u(f(v36) * f(v36) + f(v38));
                                                        v37 = u(1.0 / sqrt(f(v38)));
                                                        v38 = u(sqrt(f(v38)));
                                                        v48 = u(1.0 / f(v48));
                                                        v10 = u(f(v37) * f(v10));
                                                        v38 = u(f(v38) * f(v48));
                                                        v36 = u(f(v36) * f(v37));
                                                        v10 = u(f(v10) * f(v38));
                                                        v54 = u(f(v36) * f(v38));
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
                                            v9 = u(0.5 * f(v3));
                                            v9 = u(f(0x3e22f983u) * f(v9));
                                            v36 = u(-f(v0) * f(v0) + 1.0);
                                            v10 = u(frac(f(v9)));
                                            v36 = u(f(v1) * -f(v1) + f(v36));
                                            v31 = u(sin(6.283185307 * f(v10)));
                                            v36 = u(sqrt(f(v36)));
                                            v37 = u(frac(abs(f(v9))));
                                            v10 = u(f(v0) * f(v31));
                                            v53 = u(f(v1) * f(v31));
                                            v54 = u(f(v31) * f(v36));
                                            v9 = u(cos(6.283185307 * f(v37)));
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
                                        v36 = 0x3c0efa35u;
                                        v10 = u(f(v36) * f(v1) + f(0x3fc90fdbu));
                                        v31 = u(f(v36) * f(v0) + f(0x3fc90fdbu));
                                        v37 = u(f(0x3c0efa35u) * f(v1));
                                        v9 = u(f(0x3c0efa35u) * f(v0));
                                        v10 = u(f(0x3e22f983u) * f(v10));
                                        v31 = u(f(0x3e22f983u) * f(v31));
                                        v36 = u(f(v36) * f(v2) + f(0x3fc90fdbu));
                                        v37 = u(f(0x3e22f983u) * f(v37));
                                        v38 = u(f(0x3e22f983u) * f(v9));
                                        v9 = u(f(0x3c0efa35u) * f(v2));
                                        v10 = u(frac(f(v10)));
                                        v31 = u(frac(f(v31)));
                                        v36 = u(f(0x3e22f983u) * f(v36));
                                        v37 = u(frac(f(v37)));
                                        v49 = u(frac(f(v38)));
                                        v9 = u(f(0x3e22f983u) * f(v9));
                                        v10 = u(sin(6.283185307 * f(v10)));
                                        v38 = u(sin(6.283185307 * f(v31)));
                                        v31 = u(frac(f(v36)));
                                        v48 = u(sin(6.283185307 * f(v37)));
                                        v49 = u(sin(6.283185307 * f(v49)));
                                        v36 = u(frac(f(v9)));
                                        v9 = u(f(v10) * f(v38));
                                        v31 = u(sin(6.283185307 * f(v31)));
                                        v36 = u(sin(6.283185307 * f(v36)));
                                        v37 = u(f(v10) * f(v49));
                                        v38 = u(f(v48) * f(v38));
                                        v10 = u(f(v31) * f(v9));
                                        v48 = u(f(v48) * f(v49));
                                        v53 = u(f(v31) * f(v37));
                                        v54 = u(f(v31) * f(v38));
                                        v9 = u(f(v36) * f(v9));
                                        v10 = u(f(v48) * f(v36) + f(v10));
                                        v53 = u(f(v38) * f(v36) + f(v53));
                                        v54 = u(f(v37) * f(v36) + f(v54));
                                        v9 = u(f(v48) * f(v31) + f(v9));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v37 = u(f(v53) * f(v6));
                                    v48 = u(f(v54) * f(v30));
                                    v50 = u(f(v10) * f(v8));
                                    v37 = u(f(v8) * -f(v54) + f(v37));
                                    v38 = u(-f(v10) * f(v6) + f(v48));
                                    v37 = u(f(v30) * f(v9) + f(v37));
                                    v50 = u(f(v30) * -f(v53) + f(v50));
                                    v51 = u(-f(v53) * f(v37));
                                    v48 = u(f(v9) * f(v6) + f(v50));
                                    v50 = u(f(v10) * f(v30));
                                    v38 = u(f(v8) * f(v9) + f(v38));
                                    v49 = u(-f(v10) * f(v48));
                                    v52 = u(-f(v54) * f(v38));
                                    v51 = u(f(v38) * f(v10) + f(v51));
                                    v50 = u(f(v8) * f(v53) + f(v50));
                                    v51 = u(f(v48) * f(v9) + f(v51));
                                    v50 = u(f(v6) * f(v54) + f(v50));
                                    v6 = u(f(v54) * f(v37) + f(v49));
                                    v52 = u(f(v48) * f(v53) + f(v52));
                                    v51 = u(f(v54) * f(v50) + f(v51));
                                    v6 = u(f(v38) * f(v9) + f(v6));
                                    v52 = u(f(v37) * f(v9) + f(v52));
                                    v37 = u(f(v44) * f(v51));
                                    v30 = u(f(v50) * f(v53) + f(v6));
                                    v52 = u(f(v10) * f(v50) + f(v52));
                                    v10 = u(f(v40) * f(v52));
                                    v6 = u(f(v44) * f(v30));
                                    v37 = u(f(v30) * -f(v45) + f(v37));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v46) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v10 = u(f(v41) * -f(v37) + f(v10));
                                    v6 = u(f(v51) * f(v45) + f(v6));
                                    v9 = u(f(v10) * f(v42));
                                    v8 = u(f(v42) * f(v6));
                                    v48 = u(f(v37) * f(v40));
                                    v9 = u(f(v6) * f(v43) + f(v9));
                                    v8 = u(f(v43) * -f(v10) + f(v8));
                                    v48 = u(f(v52) * f(v41) + f(v48));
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
                                        v30 = u(f(v9) * f(v26));
                                        v31 = u(f(v24) * f(v8));
                                        v36 = u(f(v48) * f(v25));
                                        v10 = u(-f(v24) * f(v48) + f(v30));
                                        v30 = u(-f(v9) * f(v25) + f(v31));
                                        v36 = u(f(v26) * -f(v8) + f(v36));
                                        v31 = u(f(v9) * f(v27) + f(v36));
                                        v10 = u(f(v27) * f(v8) + f(v10));
                                        v30 = u(f(v27) * f(v48) + f(v30));
                                        v36 = u(-f(v26) * f(v10));
                                        v38 = u(f(v24) * f(v9));
                                        v37 = u(-f(v24) * f(v30));
                                        v9 = u(-f(v25) * f(v31));
                                        v36 = u(f(v30) * f(v25) + f(v36));
                                        v38 = u(f(v25) * f(v8) + f(v38));
                                        v8 = u(f(v26) * f(v31) + f(v37));
                                        v37 = u(f(v24) * f(v10) + f(v9));
                                        v36 = u(f(v31) * f(v27) + f(v36));
                                        v38 = u(f(v26) * f(v48) + f(v38));
                                        v8 = u(f(v10) * f(v27) + f(v8));
                                        v37 = u(f(v30) * f(v27) + f(v37));
                                        v9 = u(f(v24) * f(v38) + f(v36));
                                        v48 = u(f(v38) * f(v26) + f(v37));
                                        v8 = u(f(v25) * f(v38) + f(v8));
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
                                    v10 = u(f(s0) * f(v9));
                                    v31 = u(f(s4) * f(v9));
                                    v10 = u(f(s1) * f(v8) + f(v10));
                                    v9 = u(f(s8) * f(v9));
                                    v10 = u(f(s2) * f(v48) + f(v10));
                                    v31 = u(f(s5) * f(v8) + f(v31));
                                    v30 = u(f(v10) * f(v10));
                                    v31 = u(f(s6) * f(v48) + f(v31));
                                    v9 = u(f(s9) * f(v8) + f(v9));
                                    v8 = u(f(v31) * f(v31) + f(v30));
                                    v9 = u(f(s10) * f(v48) + f(v9));
                                    v8 = u(f(v9) * f(v9) + f(v8));
                                    v8 = u(1.0 / sqrt(f(v8)));
                                    v36 = u(f(v8) * f(v10));
                                    v37 = u(f(v8) * f(v31));
                                    v53 = u(f(v8) * f(v9));
                                }
                            }
                            exec_lo = s16;
                            if (exec_lo != 0u) {
                                v48 = v19;
                            }
                            {
                                uint s_in = (s44 & 1u);
                                uint s_old = exec_lo;
                                exec_lo = (s_in & exec_lo);
                                scc = exec_lo != 0u ? 1u : 0u;
                                s16 = s_old;
                                s17 = 0u;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint s_in = (s42 & 1u);
                                    uint s_old = exec_lo;
                                    exec_lo = (s_in & exec_lo);
                                    scc = exec_lo != 0u ? 1u : 0u;
                                    s0 = s_old;
                                    s1 = 0u;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x2u != v47) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v47) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v6 = 0x0u;
                                            v25 = 0x0u;
                                            v9 = 0x0u;
                                            v26 = 0x3f800000u;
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
                                                v10 = u(f(v0) * f(v0));
                                                v10 = u(f(v1) * f(v1) + f(v10));
                                                v10 = u(f(v2) * f(v2) + f(v10));
                                                v10 = u(1.0 / sqrt(f(v10)));
                                                v19 = u(f(v10) * f(v1));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v19) >=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v6 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v26 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v19) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v1 = u(f(v10) * f(v2));
                                                        v2 = u(0.5 * f(v19) + 0.5);
                                                        v0 = u(-f(v0) * f(v10) + 0.0);
                                                        v6 = u(f(v1) * f(v1));
                                                        v26 = u(sqrt(f(v2)));
                                                        v9 = u(2.0 * f(v26));
                                                        v6 = u(f(v0) * f(v0) + f(v6));
                                                        v2 = u(1.0 / sqrt(f(v6)));
                                                        v6 = u(sqrt(f(v6)));
                                                        v9 = u(1.0 / f(v9));
                                                        v1 = u(f(v2) * f(v1));
                                                        v9 = u(f(v6) * f(v9));
                                                        v0 = u(f(v0) * f(v2));
                                                        v6 = u(f(v1) * f(v9));
                                                        v9 = u(f(v0) * f(v9));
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
                                            v2 = u(0.5 * f(v3));
                                            v3 = u(f(0x3e22f983u) * f(v2));
                                            v6 = u(-f(v0) * f(v0) + 1.0);
                                            v2 = u(frac(f(v3)));
                                            v6 = u(f(v1) * -f(v1) + f(v6));
                                            v2 = u(sin(6.283185307 * f(v2)));
                                            v8 = u(sqrt(f(v6)));
                                            v10 = u(frac(abs(f(v3))));
                                            v6 = u(f(v0) * f(v2));
                                            v25 = u(f(v1) * f(v2));
                                            v9 = u(f(v2) * f(v8));
                                            v26 = u(cos(6.283185307 * f(v10)));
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
                                        v3 = 0x3c0efa35u;
                                        v10 = u(f(v3) * f(v1) + f(0x3fc90fdbu));
                                        v9 = u(f(v3) * f(v0) + f(0x3fc90fdbu));
                                        v6 = u(f(0x3c0efa35u) * f(v1));
                                        v8 = u(f(0x3c0efa35u) * f(v0));
                                        v0 = u(f(0x3e22f983u) * f(v10));
                                        v1 = u(f(0x3e22f983u) * f(v9));
                                        v3 = u(f(v3) * f(v2) + f(0x3fc90fdbu));
                                        v6 = u(f(0x3e22f983u) * f(v6));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v2 = u(f(0x3c0efa35u) * f(v2));
                                        v0 = u(frac(f(v0)));
                                        v1 = u(frac(f(v1)));
                                        v9 = u(f(0x3e22f983u) * f(v3));
                                        v10 = u(frac(f(v6)));
                                        v8 = u(frac(f(v8)));
                                        v2 = u(f(0x3e22f983u) * f(v2));
                                        v3 = u(sin(6.283185307 * f(v0)));
                                        v6 = u(sin(6.283185307 * f(v1)));
                                        v0 = u(frac(f(v9)));
                                        v9 = u(sin(6.283185307 * f(v10)));
                                        v10 = u(sin(6.283185307 * f(v8)));
                                        v1 = u(frac(f(v2)));
                                        v2 = u(f(v3) * f(v6));
                                        v0 = u(sin(6.283185307 * f(v0)));
                                        v1 = u(sin(6.283185307 * f(v1)));
                                        v8 = u(f(v3) * f(v10));
                                        v3 = u(f(v9) * f(v6));
                                        v6 = u(f(v0) * f(v2));
                                        v10 = u(f(v9) * f(v10));
                                        v25 = u(f(v0) * f(v8));
                                        v9 = u(f(v0) * f(v3));
                                        v26 = u(f(v1) * f(v2));
                                        v6 = u(f(v10) * f(v1) + f(v6));
                                        v25 = u(f(v3) * f(v1) + f(v25));
                                        v9 = u(f(v8) * f(v1) + f(v9));
                                        v26 = u(f(v10) * f(v0) + f(v26));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v1 = u(f(v16) * f(v9));
                                    v2 = u(f(v6) * f(v17));
                                    v10 = u(f(v25) * f(v18));
                                    v0 = u(-f(v6) * f(v18) + f(v1));
                                    v1 = u(-f(v16) * f(v25) + f(v2));
                                    v10 = u(f(v17) * -f(v9) + f(v10));
                                    v2 = u(f(v16) * f(v26) + f(v10));
                                    v0 = u(f(v17) * f(v26) + f(v0));
                                    v1 = u(f(v18) * f(v26) + f(v1));
                                    v24 = u(-f(v9) * f(v0));
                                    v16 = u(f(v16) * f(v6));
                                    v19 = u(-f(v6) * f(v1));
                                    v10 = u(-f(v25) * f(v2));
                                    v24 = u(f(v1) * f(v25) + f(v24));
                                    v16 = u(f(v17) * f(v25) + f(v16));
                                    v17 = u(f(v9) * f(v2) + f(v19));
                                    v10 = u(f(v0) * f(v6) + f(v10));
                                    v24 = u(f(v2) * f(v26) + f(v24));
                                    v16 = u(f(v18) * f(v9) + f(v16));
                                    v17 = u(f(v0) * f(v26) + f(v17));
                                    v10 = u(f(v1) * f(v26) + f(v10));
                                    v40 = u(f(v16) * f(v6) + f(v24));
                                    v41 = u(f(v16) * f(v25) + f(v17));
                                    v42 = u(f(v16) * f(v9) + f(v10));
                                }
                            }
                            {
                                uint m_out = ((s16 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint s_in = (s42 & 1u);
                                    uint s_old = exec_lo;
                                    exec_lo = (s_in & exec_lo);
                                    scc = exec_lo != 0u ? 1u : 0u;
                                    s0 = s_old;
                                    s1 = 0u;
                                }
                                if (!(exec_lo == 0u)) {
                                    {
                                        uint c_out = exec_lo != 0u && (0x2u != v47) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v47) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v6 = 0x0u;
                                            v47 = 0x0u;
                                            v9 = 0x0u;
                                            v49 = 0x3f800000u;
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
                                                v10 = u(f(v0) * f(v0));
                                                v10 = u(f(v1) * f(v1) + f(v10));
                                                v10 = u(f(v2) * f(v2) + f(v10));
                                                v10 = u(1.0 / sqrt(f(v10)));
                                                v19 = u(f(v10) * f(v1));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v19) >=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v6 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v49 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v19) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v1 = u(f(v10) * f(v2));
                                                        v2 = u(0.5 * f(v19) + 0.5);
                                                        v0 = u(-f(v0) * f(v10) + 0.0);
                                                        v6 = u(f(v1) * f(v1));
                                                        v49 = u(sqrt(f(v2)));
                                                        v9 = u(2.0 * f(v49));
                                                        v6 = u(f(v0) * f(v0) + f(v6));
                                                        v2 = u(1.0 / sqrt(f(v6)));
                                                        v6 = u(sqrt(f(v6)));
                                                        v9 = u(1.0 / f(v9));
                                                        v1 = u(f(v2) * f(v1));
                                                        v9 = u(f(v6) * f(v9));
                                                        v0 = u(f(v0) * f(v2));
                                                        v6 = u(f(v1) * f(v9));
                                                        v9 = u(f(v0) * f(v9));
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
                                            v2 = u(0.5 * f(v3));
                                            v3 = u(f(0x3e22f983u) * f(v2));
                                            v6 = u(-f(v0) * f(v0) + 1.0);
                                            v2 = u(frac(f(v3)));
                                            v6 = u(f(v1) * -f(v1) + f(v6));
                                            v2 = u(sin(6.283185307 * f(v2)));
                                            v8 = u(sqrt(f(v6)));
                                            v10 = u(frac(abs(f(v3))));
                                            v6 = u(f(v0) * f(v2));
                                            v47 = u(f(v1) * f(v2));
                                            v9 = u(f(v2) * f(v8));
                                            v49 = u(cos(6.283185307 * f(v10)));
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
                                        v3 = 0x3c0efa35u;
                                        v10 = u(f(v3) * f(v1) + f(0x3fc90fdbu));
                                        v9 = u(f(v3) * f(v0) + f(0x3fc90fdbu));
                                        v6 = u(f(0x3c0efa35u) * f(v1));
                                        v8 = u(f(0x3c0efa35u) * f(v0));
                                        v0 = u(f(0x3e22f983u) * f(v10));
                                        v1 = u(f(0x3e22f983u) * f(v9));
                                        v3 = u(f(v3) * f(v2) + f(0x3fc90fdbu));
                                        v6 = u(f(0x3e22f983u) * f(v6));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v2 = u(f(0x3c0efa35u) * f(v2));
                                        v0 = u(frac(f(v0)));
                                        v1 = u(frac(f(v1)));
                                        v9 = u(f(0x3e22f983u) * f(v3));
                                        v10 = u(frac(f(v6)));
                                        v8 = u(frac(f(v8)));
                                        v2 = u(f(0x3e22f983u) * f(v2));
                                        v3 = u(sin(6.283185307 * f(v0)));
                                        v6 = u(sin(6.283185307 * f(v1)));
                                        v0 = u(frac(f(v9)));
                                        v9 = u(sin(6.283185307 * f(v10)));
                                        v10 = u(sin(6.283185307 * f(v8)));
                                        v1 = u(frac(f(v2)));
                                        v2 = u(f(v3) * f(v6));
                                        v0 = u(sin(6.283185307 * f(v0)));
                                        v1 = u(sin(6.283185307 * f(v1)));
                                        v8 = u(f(v3) * f(v10));
                                        v3 = u(f(v9) * f(v6));
                                        v6 = u(f(v0) * f(v2));
                                        v10 = u(f(v9) * f(v10));
                                        v47 = u(f(v0) * f(v8));
                                        v9 = u(f(v0) * f(v3));
                                        v49 = u(f(v1) * f(v2));
                                        v6 = u(f(v10) * f(v1) + f(v6));
                                        v47 = u(f(v3) * f(v1) + f(v47));
                                        v9 = u(f(v8) * f(v1) + f(v9));
                                        v49 = u(f(v10) * f(v0) + f(v49));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v0 = u(f(v47) * f(v18));
                                    v2 = u(f(v16) * f(v9));
                                    v19 = u(f(v6) * f(v17));
                                    v0 = u(f(v17) * -f(v9) + f(v0));
                                    v1 = u(-f(v6) * f(v18) + f(v2));
                                    v0 = u(f(v49) * f(v16) + f(v0));
                                    v19 = u(f(v47) * -f(v16) + f(v19));
                                    v10 = u(-f(v47) * f(v0));
                                    v2 = u(f(v49) * f(v18) + f(v19));
                                    v30 = u(f(v16) * f(v6));
                                    v1 = u(f(v17) * f(v49) + f(v1));
                                    v31 = u(f(v6) * f(v1) + f(v10));
                                    v10 = u(-f(v6) * f(v2));
                                    v16 = u(-f(v9) * f(v1));
                                    v30 = u(f(v17) * f(v47) + f(v30));
                                    v31 = u(f(v2) * f(v49) + f(v31));
                                    v2 = u(f(v47) * f(v2) + f(v16));
                                    v30 = u(f(v18) * f(v9) + f(v30));
                                    v10 = u(f(v0) * f(v9) + f(v10));
                                    v31 = u(f(v9) * f(v30) + f(v31));
                                    v10 = u(f(v1) * f(v49) + f(v10));
                                    v2 = u(f(v0) * f(v49) + f(v2));
                                    v1 = u(f(v44) * f(v31));
                                    v0 = u(f(v30) * f(v6) + f(v2));
                                    v10 = u(f(v47) * f(v30) + f(v10));
                                    v3 = u(f(v40) * f(v0));
                                    v2 = u(f(v44) * f(v10));
                                    v1 = u(f(v10) * -f(v45) + f(v1));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v46) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v3 = u(f(v41) * -f(v1) + f(v3));
                                    v2 = u(f(v31) * f(v45) + f(v2));
                                    v17 = u(f(v3) * f(v42));
                                    v18 = u(f(v42) * f(v2));
                                    v19 = u(f(v1) * f(v40));
                                    v17 = u(f(v2) * f(v43) + f(v17));
                                    v18 = u(f(v43) * -f(v3) + f(v18));
                                    v19 = u(f(v0) * f(v41) + f(v19));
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
                                        v6 = u(f(v17) * f(v26));
                                        v8 = u(f(v24) * f(v18));
                                        v9 = u(f(v19) * f(v25));
                                        v3 = u(-f(v24) * f(v19) + f(v6));
                                        v6 = u(-f(v17) * f(v25) + f(v8));
                                        v9 = u(f(v26) * -f(v18) + f(v9));
                                        v8 = u(f(v17) * f(v27) + f(v9));
                                        v3 = u(f(v27) * f(v18) + f(v3));
                                        v6 = u(f(v27) * f(v19) + f(v6));
                                        v9 = u(-f(v26) * f(v3));
                                        v16 = u(f(v24) * f(v17));
                                        v10 = u(-f(v24) * f(v6));
                                        v2 = u(-f(v25) * f(v8));
                                        v1 = u(f(v26) * f(v8) + f(v10));
                                        v10 = u(f(v24) * f(v3) + f(v2));
                                        v9 = u(f(v6) * f(v25) + f(v9));
                                        v16 = u(f(v25) * f(v18) + f(v16));
                                        v9 = u(f(v8) * f(v27) + f(v9));
                                        v16 = u(f(v26) * f(v19) + f(v16));
                                        v1 = u(f(v3) * f(v27) + f(v1));
                                        v10 = u(f(v6) * f(v27) + f(v10));
                                        v17 = u(f(v24) * f(v16) + f(v9));
                                        v18 = u(f(v16) * f(v25) + f(v1));
                                        v19 = u(f(v16) * f(v26) + f(v10));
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
                                    v3 = u(f(s0) * f(v17));
                                    v8 = u(f(s4) * f(v17));
                                    v3 = u(f(s1) * f(v18) + f(v3));
                                    v2 = u(f(s8) * f(v17));
                                    v3 = u(f(s2) * f(v19) + f(v3));
                                    v8 = u(f(s5) * f(v18) + f(v8));
                                    v6 = u(f(v3) * f(v3));
                                    v8 = u(f(s6) * f(v19) + f(v8));
                                    v2 = u(f(s9) * f(v18) + f(v2));
                                    v1 = u(f(v8) * f(v8) + f(v6));
                                    v2 = u(f(s10) * f(v19) + f(v2));
                                    v1 = u(f(v2) * f(v2) + f(v1));
                                    v1 = u(1.0 / sqrt(f(v1)));
                                    v40 = u(f(v1) * f(v3));
                                    v41 = u(f(v1) * f(v8));
                                    v42 = u(f(v1) * f(v2));
                                }
                            }
                            exec_lo = s16;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v39 * 560u + 464u) >> 2;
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
                                v1 = u(log2(abs(f(v15))));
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
                                    v1 = u(clamp(1.0 - f(v15), 0.0, 1.0));
                                    v1 = u(log2(abs(f(v1))));
                                    v0 = u(-f(v0) * f(v1));
                                    v0 = u(exp2(f(v0)));
                                    v0 = u(1.0 - f(v0));
                                }
                            }
                            exec_lo = vcc_lo;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v39 * 560u + 480u) >> 2;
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
                                v10 = (vcc_lo & 1u) != 0u ? v14 : v0;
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
                                    v18 = u(f(0x3ec01c14u) * f(v0));
                                    {
                                        uint b_at = (v39 * 560u + 400u) >> 2;
                                        v24 = PfxWord(material, uint(b_at + 0u));
                                        v25 = PfxWord(material, uint(b_at + 1u));
                                        v26 = PfxWord(material, uint(b_at + 2u));
                                        v27 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v39 * 560u + 272u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v39 * 560u + 336u) >> 2;
                                        v14 = PfxWord(material, uint(b_at + 0u));
                                        v15 = PfxWord(material, uint(b_at + 1u));
                                        v16 = PfxWord(material, uint(b_at + 2u));
                                        v17 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v39 * 560u + 208u) >> 2;
                                        v6 = PfxWord(material, uint(b_at + 0u));
                                        v7 = PfxWord(material, uint(b_at + 1u));
                                        v8 = PfxWord(material, uint(b_at + 2u));
                                        v9 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v24 = u(f(v24) - f(v0));
                                    v30 = u(f(v14) - f(v6));
                                    v19 = u(f(v25) - f(v1));
                                    v14 = u(f(v15) - f(v7));
                                    v15 = u(f(v26) - f(v2));
                                    v16 = u(f(v16) - f(v8));
                                    v25 = u(f(v27) - f(v3));
                                    v17 = u(f(v17) - f(v9));
                                    v44 = u(f(v30) * f(v18) + f(v6));
                                    v0 = u(f(v18) * f(v24) + f(v0));
                                    v1 = u(f(v18) * f(v19) + f(v1));
                                    v7 = u(f(v18) * f(v14) + f(v7));
                                    v2 = u(f(v18) * f(v15) + f(v2));
                                    v8 = u(f(v18) * f(v16) + f(v8));
                                    v3 = u(f(v18) * f(v25) + f(v3));
                                    v9 = u(f(v18) * f(v17) + f(v9));
                                    v45 = u(f(v10) * f(v1) + f(v7));
                                    v17 = u(f(v10) * f(v2) + f(v8));
                                    v6 = u(f(v10) * f(v3) + f(v9));
                                    v44 = u(f(v0) * f(v10) + f(v44));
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
                                    v14 = cvt_u32(f(v8));
                                    v15 = mul_hi_u(v0, v14);
                                    {
                                        uint b_at = (v39 * 560u + 176u) >> 2;
                                        v8 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    {
                                        uint b_at = (v39 * 560u + 192u) >> 2;
                                        v9 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v16 = v0 * v14;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v15)) ? 1u : 0u;
                                    s6 = c_out;
                                    s7 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v16 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v15 = 0x0u - v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v15 = (s6 & 1u) != 0u ? v16 : v15;
                                    v16 = mul_hi_u(v15, v14);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v1)) ? 1u : 0u;
                                    s8 = c_out;
                                    s9 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v16 > v14) ? 1u : 0u;
                                    if (exec_lo != 0u) v15 = v14 - v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v14 > 0xffffffffu - v16) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v14 = v14 + v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v14 = (s6 & 1u) != 0u ? v15 : v14;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v0)) ? 1u : 0u;
                                    s10 = c_out;
                                    s11 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v6 = u(1.0 / f(v6));
                                    v17 = u(1.0 / f(v3));
                                    v2 = u(f(v8) + f(v2));
                                    v2 = u(f(v10) * f(v9) + f(v2));
                                    v2 = cvt_u32(f(v2));
                                    v7 = mul_hi_u(v7, v2);
                                    v8 = v7 * v1;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 > v2) ? 1u : 0u;
                                    if (exec_lo != 0u) v9 = v2 - v8;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v9 >= v1) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v2 >= v8) ? 1u : 0u;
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
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v7, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v7 = 0x0u + v7 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v7, (s6 & 1u)) != 0u) ? 1u
                                        : 0u;
                                    if (exec_lo != 0u) v7 = 0xffffffffu + v7 + (s6 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v7 = (s8 & 1u) != 0u ? v7 : 0xffffffffu;
                                    v8 = mul_hi_u(v14, v7);
                                    v9 = v8 * v0;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v9 > v7) ? 1u : 0u;
                                    if (exec_lo != 0u) v10 = v7 - v9;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v10 >= v0) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v7 >= v9) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v1 = v7 * v1;
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v8, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v8 = 0x0u + v8 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v8, (s0 & 1u)) != 0u) ? 1u
                                        : 0u;
                                    if (exec_lo != 0u) v8 = 0xffffffffu + v8 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v8 = (s10 & 1u) != 0u ? v8 : 0xffffffffu;
                                    v0 = v8 * v0;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v0 > v7) ? 1u : 0u;
                                    if (exec_lo != 0u) v0 = v7 - v0;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v1 > v2) ? 1u : 0u;
                                    if (exec_lo != 0u) v2 = v2 - v1;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v1 = u(float(v0));
                                    v2 = u(float(v2));
                                    v45 = u(f(v1) * f(v6));
                                    v44 = u(f(v2) * f(v17));
                                    v6 = u(f(v6) * f(v1) + f(v6));
                                    v17 = u(f(v17) * f(v2) + f(v17));
                                }
                            }
                            exec_lo = s4;
                            if (exec_lo != 0u) {
                                v9 = u(f(v41) * f(v36));
                                v8 = u(f(v29) * f(v53));
                                v15 = u(f(v40) * f(v53));
                                v9 = u(f(v37) * -f(v40) + f(v9));
                                v8 = u(f(v37) * f(v28) + f(v8));
                                v16 = u(f(v9) * f(v29));
                                v9 = u(f(v42) * f(v37));
                                v10 = u(f(v4) * f(v36) + f(v8));
                                v14 = u(f(v29) * f(v42));
                                v15 = u(f(v36) * -f(v42) + f(v15));
                                v7 = u(1.0 / f(v10));
                                v3 = u(f(v17) - f(v44));
                                v2 = 0x3f7ffffeu;
                                v16 = u(f(v28) * f(v15) + f(v16));
                                v9 = u(f(v53) * -f(v41) + f(v9));
                                v14 = u(f(v41) * f(v28) + f(v14));
                                v12 = u(float(int(v12)));
                                v16 = u(f(v4) * f(v9) + f(v16));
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
                                v9 = u(f(v48) * f(v7));
                                v14 = u(f(v40) * f(v4) + f(v14));
                                v4 = u(float(int(v13)));
                                v4 = u(f(0x3a800000u) * f(v4));
                                v8 = u(f(v9) * f(v16));
                                v7 = u(f(v7) * f(v14));
                                v9 = u(f(0x3a800000u) * f(v12));
                                v6 = u(f(v6) - f(v45));
                                v39 = u(f(0x3dcccccdu) * f(v8));
                                v43 = u(f(0x3dcccccdu) * f(v7));
                                v47 = 0x3f800000u;
                                v44 = u(f(v9) * f(v3) + f(v44));
                                v45 = u(f(v4) * f(v6) + f(v45));
                                v0 = u(f(s7) * f(v5));
                                v4 = s7;
                                v3 = s0;
                                v1 = s2;
                                v3 = u(f(s4) - f(v3));
                                v1 = u(f(s6) - f(v1));
                            }
                            {
                                uint c_out = exec_lo != 0u && (f(s8) >= f(v2)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v2 = s1;
                                v2 = u(f(s5) - f(v2));
                                v0 = u(clamp(-f(s3) * f(v4) + f(v0), 0.0, 1.0));
                                v50 = u(f(v3) * f(v0) + f(s0));
                                v51 = u(f(v2) * f(v0) + f(s1));
                                v52 = u(f(v1) * f(v0) + f(s2));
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
                                    v20 = u(f(v0) * f(v20));
                                    v21 = u(f(v21) * f(v1));
                                    v22 = u(f(v22) * f(v2));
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
    pfx_position = float4(f(v32), f(v34), 0.5 * (f(v35) - f(v55)), f(v35));
    if (exec_lo != 0u) {
        v0 = 0x0u;
    }
    attr4 = float4(f(v51), f(v52), f(v23), f(v0));
    attr3 = float4(f(v36), f(v37), f(v53), f(v50));
    attr2 = float4(f(v20), f(v21), f(v22), f(v47));
    attr1 = float4(f(v44), f(v45), f(v43), f(v39));
    attr0 = float4(f(v40), f(v41), f(v42), f(v48));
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
    attr4 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxVsOut o;
    o.position = pfx_position;
    o.draw_index = draw_index;
    o.loc0 = attr0;
    o.loc1 = attr1;
    o.loc2 = attr2;
    o.loc3 = attr3;
    o.loc4 = attr4;
    return o;
}
