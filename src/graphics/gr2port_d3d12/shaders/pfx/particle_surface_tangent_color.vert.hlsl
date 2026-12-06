// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_surface_tangent_color.vert.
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
    uint v56 = 0u, v57 = 0u, v58 = 0u, v59 = 0u, v60 = 0u;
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
    const float4 mesh_color = PfxMeshColor(mesh, pfx_vertex_index);
    v20 = u(mesh_color.x);
    v21 = u(mesh_color.y);
    v22 = u(mesh_color.z);
    v23 = u(mesh_color.w);
    if (exec_lo != 0u) {
        v27 = 0x0u;
        v40 = 0x0u;
        v41 = 0x0u;
        v57 = 0x0u;
        v44 = 0x0u;
        v45 = 0x0u;
        v46 = 0x0u;
        v52 = 0x0u;
        v48 = 0x0u;
        v49 = 0x0u;
        v47 = 0x0u;
        v43 = 0x0u;
        v24 = 0x0u;
        v25 = 0x0u;
        v26 = 0x0u;
        v51 = 0x0u;
        v54 = 0x0u;
        v55 = 0x0u;
        v56 = 0x0u;
        v36 = 0x0u;
    }
    s14 = PfxWord(draw_block, uint(80));
    if (exec_lo != 0u) {
        v38 = 0x0u;
        v59 = 0x0u;
        v39 = 0x0u;
        v50 = abs_diff(s14, 0x0u) + v3;
        {
            uint b_at = (v50 * 64u + 16u) >> 2;
            v28 = PfxWord(particle, uint(b_at + 0u));
            v29 = PfxWord(particle, uint(b_at + 1u));
            v30 = PfxWord(particle, uint(b_at + 2u));
            v31 = PfxWord(particle, uint(b_at + 3u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (!(f(v31) <= 0.0)) ? 1u : 0u;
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
                uint b_at = (v50 * 64u + 48u) >> 2;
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
                            v53 = PfxWord(emitter, uint(b_at + 0u));
                        }
                        {
                            uint b_at = (v53 * 256u + 160u) >> 2;
                            v0 = PfxWord(description, uint(b_at + 0u));
                            v1 = PfxWord(description, uint(b_at + 1u));
                            v2 = PfxWord(description, uint(b_at + 2u));
                            v3 = PfxWord(description, uint(b_at + 3u));
                        }
                        {
                            uint b_at = (v53 * 256u + 144u) >> 2;
                            v32 = PfxWord(description, uint(b_at + 0u));
                            v33 = PfxWord(description, uint(b_at + 1u));
                            v34 = PfxWord(description, uint(b_at + 2u));
                            v35 = PfxWord(description, uint(b_at + 3u));
                        }
                        v0 = u(f(v3) - f(v35));
                        v0 = u(f(v14) * f(v0));
                        v0 = u(f(v0) * f(0x3ec01c14u) + f(v35));
                        v14 = u(f(v0) - f(v31));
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
                                v28 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v11 * 128u + 36u) >> 2;
                                    v0 = PfxWord(emitter, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v0 * 192u + 180u) >> 2;
                                    v0 = PfxWord(effect, uint(b_at + 0u));
                                }
                                v31 = v0 << (0x6u & 31u);
                                v43 = abs_diff(s3, 0x0u) + v31;
                                {
                                    uint b_at = (v43 * 560u + 500u) >> 2;
                                    v1 = PfxWord(material, uint(b_at + 0u));
                                }
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v1) ? 1u : 0u;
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
                                    v0 = abs_diff(v1, 0x0u) + v31;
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
                                        uint b_at = (v43 * 560u + 516u) >> 2;
                                        v3 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v3) * f(v2));
                                    v0 = u(f(v28) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v24 = u(t_out.x);
                                        v25 = u(t_out.y);
                                        v26 = u(t_out.z);
                                        v27 = u(t_out.w);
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
                                        uint b_at = (v43 * 560u + 80u) >> 2;
                                        v24 = PfxWord(material, uint(b_at + 0u));
                                        v25 = PfxWord(material, uint(b_at + 1u));
                                        v26 = PfxWord(material, uint(b_at + 2u));
                                        v27 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v43 * 560u + 64u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v24 = u(f(v24) - f(v0));
                                    v25 = u(f(v25) - f(v1));
                                    v26 = u(f(v26) - f(v2));
                                    v27 = u(f(v27) - f(v3));
                                    v24 = u(f(v24) * f(v28) + f(v0));
                                    v25 = u(f(v25) * f(v28) + f(v1));
                                    v26 = u(f(v26) * f(v28) + f(v2));
                                    v27 = u(f(v27) * f(v28) + f(v3));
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
                                    uint b_at = (v43 * 560u + 496u) >> 2;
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
                                    v0 = abs_diff(v0, 0x0u) + v31;
                                    v28 = 0x7ffu & v0;
                                    v29 = v0 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v28;
                                    v28 = u(float(v28));
                                    v1 = u(float(v1));
                                    v2 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v2) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v2) * f(v28) + f(vcc_lo), 0.0, 1.0));
                                    v28 = v29 << (0x6u & 31u);
                                    v28 = u(float(v28));
                                    v2 = u(f(v1) - f(v0));
                                    v1 = u(clamp(max(0.0, f(v15)), 0.0, 1.0));
                                    v1 = u(f(v1) * f(0x427c0000u) + f(v28));
                                    v28 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v28) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v43 * 560u + 512u) >> 2;
                                        v28 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v28) * f(v2));
                                    v0 = u(f(v3) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v40 = u(t_out.x);
                                        v41 = u(t_out.y);
                                        v42 = u(t_out.z);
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
                                        uint b_at = (v43 * 560u + 112u) >> 2;
                                        v28 = PfxWord(material, uint(b_at + 0u));
                                        v29 = PfxWord(material, uint(b_at + 1u));
                                        v30 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    {
                                        uint b_at = (v43 * 560u + 96u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    v28 = u(f(v28) - f(v0));
                                    v29 = u(f(v29) - f(v1));
                                    v30 = u(f(v30) - f(v2));
                                    v40 = u(f(v28) * f(v3) + f(v0));
                                    v41 = u(f(v29) * f(v3) + f(v1));
                                    v42 = u(f(v30) * f(v3) + f(v2));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v53 * 256u + 12u) >> 2;
                                    v0 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v11 * 128u) >> 2;
                                    v32 = PfxWord(emitter, uint(b_at + 0u));
                                    v33 = PfxWord(emitter, uint(b_at + 1u));
                                    v34 = PfxWord(emitter, uint(b_at + 2u));
                                    v35 = PfxWord(emitter, uint(b_at + 3u));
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
                                    v41 = u(f(v35) * f(v41));
                                    v35 = 0x3f800000u;
                                    {
                                        uint b_at = (v11 * 128u + 96u) >> 2;
                                        v0 = PfxWord(emitter, uint(b_at + 0u));
                                        v1 = PfxWord(emitter, uint(b_at + 1u));
                                    }
                                    v40 = u(f(v40) * f(v1));
                                    v42 = u(f(v42) * f(v1));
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
                                v44 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v43 * 560u + 504u) >> 2;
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
                                    v0 = abs_diff(v0, 0x0u) + v31;
                                    v3 = 0x7ffu & v0;
                                    v28 = v0 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v3;
                                    v3 = u(float(v3));
                                    v1 = u(float(v1));
                                    v2 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v2) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v2) * f(v3) + f(vcc_lo), 0.0, 1.0));
                                    v3 = v28 << (0x6u & 31u);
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
                                        uint b_at = (v43 * 560u + 520u) >> 2;
                                        v3 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v3) * f(v2));
                                    v0 = u(f(v44) * f(v2) + f(v0));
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
                                    v45 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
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
                                    v46 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0xe9fu > 0xffffffffu - v7) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v47 = 0xe9fu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v47 = 0xc6395u ^ v47;
                                    {
                                        uint b_at = (v43 * 560u + 128u) >> 2;
                                        v36 = PfxWord(material, uint(b_at + 0u));
                                        v37 = PfxWord(material, uint(b_at + 1u));
                                        v38 = PfxWord(material, uint(b_at + 2u));
                                        v39 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v43 * 560u + 144u) >> 2;
                                        v28 = PfxWord(material, uint(b_at + 0u));
                                        v29 = PfxWord(material, uint(b_at + 1u));
                                        v30 = PfxWord(material, uint(b_at + 2u));
                                        v31 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v43 * 560u + 160u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v47 = u(float(v47));
                                    v48 = u(f(0x3b800000u) * f(v47));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v48)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v47 = u(f(0x3ac01c14u) * f(v47));
                                    v47 = u(frac(abs(f(v47))));
                                    v47 = u(f(0x402a91b9u) * f(v47));
                                    v47 = (vcc_lo & 1u) != 0u ? (v47 ^ 0x80000000u) : v47;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1a9eu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v48 = 0x1a9eu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v48 = 0xc6395u ^ v48;
                                    v48 = u(float(v48));
                                    v49 = u(f(0x3b800000u) * f(v48));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v49)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v48 = u(f(0x3ac01c14u) * f(v48));
                                    v48 = u(frac(abs(f(v48))));
                                    v48 = u(f(0x402a91b9u) * f(v48));
                                    v48 = (vcc_lo & 1u) != 0u ? (v48 ^ 0x80000000u) : v48;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x166fu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v49 = 0x166fu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v49 = 0xc6395u ^ v49;
                                    v49 = u(float(v49));
                                    v51 = u(f(0x3ac01c14u) * f(v49));
                                    v51 = u(frac(abs(f(v51))));
                                    v49 = u(f(0x3b800000u) * f(v49));
                                    v51 = u(f(0x402a91b9u) * f(v51));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v49)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v51 = (vcc_lo & 1u) != 0u ? (v51 ^ 0x80000000u) : v51;
                                    v49 = u(f(0x3ec01c14u) * f(v45));
                                    v45 = u(f(0x3ec01c14u) * f(v46));
                                    v46 = u(f(0x3ec01c14u) * f(v47));
                                    v47 = u(f(0x3ec01c14u) * f(v48));
                                    v48 = u(f(0x3ec01c14u) * f(v51));
                                    v39 = u(f(v39) - f(v38));
                                    v37 = u(f(v37) - f(v36));
                                    v31 = u(f(v31) - f(v30));
                                    v29 = u(f(v29) - f(v28));
                                    v3 = u(f(v3) - f(v2));
                                    v1 = u(f(v1) - f(v0));
                                    v38 = u(f(v49) * f(v39) + f(v38));
                                    v36 = u(f(v44) * f(v37) + f(v36));
                                    v30 = u(f(v45) * f(v31) + f(v30));
                                    v28 = u(f(v46) * f(v29) + f(v28));
                                    v2 = u(f(v47) * f(v3) + f(v2));
                                    v3 = u(f(v1) * f(v48) + f(v0));
                                    v0 = u(f(v14) * f(v38) + f(v36));
                                    v1 = u(f(v14) * f(v30) + f(v28));
                                    v2 = u(f(v14) * f(v2) + f(v3));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                v28 = 0x3c8ef921u;
                                v29 = u(f(v28) * f(v0) + f(0x3fc90fdbu));
                                v29 = u(f(0x3e22f983u) * f(v29));
                                v29 = u(frac(f(v29)));
                                v3 = u(f(v28) * f(v1) + f(0x3fc90fdbu));
                                v0 = u(f(0x3c8ef921u) * f(v0));
                                v1 = u(f(0x3c8ef921u) * f(v1));
                                v3 = u(f(0x3e22f983u) * f(v3));
                                v1 = u(f(0x3e22f983u) * f(v1));
                                v30 = u(f(0x3c8ef921u) * f(v2));
                                v3 = u(frac(f(v3)));
                                v1 = u(frac(f(v1)));
                                v28 = u(f(v28) * f(v2) + f(0x3fc90fdbu));
                                v2 = u(f(0x3e22f983u) * f(v0));
                                v2 = u(frac(f(v2)));
                                v0 = u(f(0x3e22f983u) * f(v30));
                                v28 = u(f(0x3e22f983u) * f(v28));
                                v30 = u(frac(f(v28)));
                                v28 = u(frac(f(v0)));
                                v48 = u(sin(6.283185307 * f(v29)));
                                v44 = u(sin(6.283185307 * f(v3)));
                                v46 = u(sin(6.283185307 * f(v30)));
                                v49 = u(sin(6.283185307 * f(v2)));
                                v45 = u(sin(6.283185307 * f(v1)));
                                v47 = u(sin(6.283185307 * f(v28)));
                                {
                                    uint b_at = (v53 * 256u + 196u) >> 2;
                                    v29 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v50 * 64u + 32u) >> 2;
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
                                v51 = 0xffu & v29;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x5u != v51) ? 1u : 0u;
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
                                    uint c_out = exec_lo != 0u && (0x2u != v51) ? 1u : 0u;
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
                                        uint c_out = exec_lo != 0u && (0x3u != v51) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v54 = 0x0u;
                                        v52 = 0x0u;
                                        v56 = 0x0u;
                                        v55 = 0x3f800000u;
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
                                            v28 = u(f(v0) * f(v0));
                                            v28 = u(f(v1) * f(v1) + f(v28));
                                            v28 = u(f(v2) * f(v2) + f(v28));
                                            v29 = u(1.0 / sqrt(f(v28)));
                                            v30 = u(f(v29) * f(v1));
                                        }
                                        vcc_lo = 0x3f7fff58u;
                                        {
                                            uint c_out = exec_lo != 0u && (!(f(v30) >=
                                                f(vcc_lo))) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!(exec_lo == 0u)) {
                                            if (exec_lo != 0u) {
                                                v54 = 0x3f800000u;
                                            }
                                            vcc_lo = 0xbf7fff58u;
                                            if (exec_lo != 0u) {
                                                v55 = 0x0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v30) <=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v28 = u(f(v29) * f(v2));
                                                    v30 = u(0.5 * f(v30) + 0.5);
                                                    v29 = u(-f(v0) * f(v29) + 0.0);
                                                    v31 = u(f(v28) * f(v28));
                                                    v55 = u(sqrt(f(v30)));
                                                    v36 = u(2.0 * f(v55));
                                                    v31 = u(f(v29) * f(v29) + f(v31));
                                                    v30 = u(1.0 / sqrt(f(v31)));
                                                    v31 = u(sqrt(f(v31)));
                                                    v36 = u(1.0 / f(v36));
                                                    v28 = u(f(v30) * f(v28));
                                                    v31 = u(f(v31) * f(v36));
                                                    v29 = u(f(v29) * f(v30));
                                                    v54 = u(f(v28) * f(v31));
                                                    v56 = u(f(v29) * f(v31));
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
                                        v28 = u(0.5 * f(v3));
                                        v29 = u(f(0x3e22f983u) * f(v28));
                                        v30 = u(-f(v0) * f(v0) + 1.0);
                                        v28 = u(frac(f(v29)));
                                        v30 = u(f(v1) * -f(v1) + f(v30));
                                        v28 = u(sin(6.283185307 * f(v28)));
                                        v30 = u(sqrt(f(v30)));
                                        v29 = u(frac(abs(f(v29))));
                                        v54 = u(f(v0) * f(v28));
                                        v52 = u(f(v1) * f(v28));
                                        v56 = u(f(v28) * f(v30));
                                        v55 = u(cos(6.283185307 * f(v29)));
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
                                    v31 = 0x3c0efa35u;
                                    v29 = u(f(v31) * f(v1) + f(0x3fc90fdbu));
                                    v30 = u(f(v31) * f(v0) + f(0x3fc90fdbu));
                                    v36 = u(f(0x3c0efa35u) * f(v1));
                                    v28 = u(f(0x3c0efa35u) * f(v0));
                                    v29 = u(f(0x3e22f983u) * f(v29));
                                    v30 = u(f(0x3e22f983u) * f(v30));
                                    v31 = u(f(v31) * f(v2) + f(0x3fc90fdbu));
                                    v36 = u(f(0x3e22f983u) * f(v36));
                                    v39 = u(f(0x3e22f983u) * f(v28));
                                    v28 = u(f(0x3c0efa35u) * f(v2));
                                    v29 = u(frac(f(v29)));
                                    v30 = u(frac(f(v30)));
                                    v37 = u(f(0x3e22f983u) * f(v31));
                                    v38 = u(frac(f(v36)));
                                    v39 = u(frac(f(v39)));
                                    v28 = u(f(0x3e22f983u) * f(v28));
                                    v31 = u(sin(6.283185307 * f(v29)));
                                    v36 = u(sin(6.283185307 * f(v30)));
                                    v29 = u(frac(f(v37)));
                                    v37 = u(sin(6.283185307 * f(v38)));
                                    v38 = u(sin(6.283185307 * f(v39)));
                                    v39 = u(frac(f(v28)));
                                    v30 = u(f(v31) * f(v36));
                                    v28 = u(sin(6.283185307 * f(v29)));
                                    v29 = u(sin(6.283185307 * f(v39)));
                                    v31 = u(f(v31) * f(v38));
                                    v36 = u(f(v37) * f(v36));
                                    v54 = u(f(v28) * f(v30));
                                    v37 = u(f(v37) * f(v38));
                                    v52 = u(f(v28) * f(v31));
                                    v56 = u(f(v28) * f(v36));
                                    v55 = u(f(v29) * f(v30));
                                    v54 = u(f(v37) * f(v29) + f(v54));
                                    v52 = u(f(v36) * f(v29) + f(v52));
                                    v56 = u(f(v31) * f(v29) + f(v56));
                                    v55 = u(f(v37) * f(v28) + f(v55));
                                }
                            }
                            exec_lo = s0;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v50 * 64u) >> 2;
                                    v36 = PfxWord(particle, uint(b_at + 0u));
                                    v37 = PfxWord(particle, uint(b_at + 1u));
                                    v38 = PfxWord(particle, uint(b_at + 2u));
                                    v39 = PfxWord(particle, uint(b_at + 3u));
                                }
                                {
                                    uint b_at = (v43 * 560u + 544u) >> 2;
                                    v57 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v53 * 256u + 72u) >> 2;
                                    v50 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v11 * 128u + 16u) >> 2;
                                    v28 = PfxWord(emitter, uint(b_at + 0u));
                                    v29 = PfxWord(emitter, uint(b_at + 1u));
                                    v30 = PfxWord(emitter, uint(b_at + 2u));
                                    v31 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v4 = u(f(v4) * f(v39));
                                v42 = u(f(v39) * f(v42));
                                v39 = u(f(v39) * f(v41));
                                v41 = u(f(v4) * f(v40));
                                v4 = u(f(v42) * f(v6));
                                v40 = u(f(v39) * f(v5));
                                v39 = u(f(v56) * f(v41));
                                v42 = u(f(v54) * f(v40));
                                v53 = u(f(v52) * f(v4));
                                v6 = u(-f(v54) * f(v4) + f(v39));
                                v39 = u(-f(v52) * f(v41) + f(v42));
                                v53 = u(f(v40) * -f(v56) + f(v53));
                                v42 = u(f(v55) * f(v41) + f(v53));
                                v6 = u(f(v40) * f(v55) + f(v6));
                                v39 = u(f(v4) * f(v55) + f(v39));
                                v59 = u(-f(v56) * f(v6));
                                v60 = u(f(v54) * f(v41));
                                v58 = u(-f(v54) * f(v39));
                                v41 = u(-f(v52) * f(v42));
                                v53 = 0x8u & v57;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v53) ? 1u : 0u;
                                s44 = c_out;
                                s45 = 0u;
                            }
                            if (exec_lo != 0u) {
                                v59 = u(f(v39) * f(v52) + f(v59));
                                v60 = u(f(v40) * f(v52) + f(v60));
                                v40 = u(f(v56) * f(v42) + f(v58));
                                v41 = u(f(v6) * f(v54) + f(v41));
                                v59 = u(f(v42) * f(v55) + f(v59));
                                v60 = u(f(v4) * f(v56) + f(v60));
                                v40 = u(f(v6) * f(v55) + f(v40));
                                v6 = u(f(v55) * f(v39) + f(v41));
                                v39 = u(f(v60) * f(v52) + f(v40));
                                v59 = u(f(v54) * f(v60) + f(v59));
                                v6 = u(f(v56) * f(v60) + f(v6));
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
                                    uint c_out = exec_lo != 0u && (0x1u == v50) ? 1u : 0u;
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
                                        v41 = u(f(v36) * f(v30));
                                        v42 = u(f(v28) * f(v37));
                                        v52 = u(f(v38) * f(v29));
                                        v40 = u(-f(v28) * f(v38) + f(v41));
                                        v41 = u(-f(v36) * f(v29) + f(v42));
                                        v52 = u(f(v30) * -f(v37) + f(v52));
                                        v42 = u(f(v36) * f(v31) + f(v52));
                                        v40 = u(f(v31) * f(v37) + f(v40));
                                        v41 = u(f(v31) * f(v38) + f(v41));
                                        v52 = u(-f(v30) * f(v40));
                                        v54 = u(f(v28) * f(v36));
                                        v53 = u(-f(v28) * f(v41));
                                        v36 = u(-f(v29) * f(v42));
                                        v52 = u(f(v41) * f(v29) + f(v52));
                                        v54 = u(f(v29) * f(v37) + f(v54));
                                        v37 = u(f(v30) * f(v42) + f(v53));
                                        v36 = u(f(v40) * f(v28) + f(v36));
                                        v52 = u(f(v42) * f(v31) + f(v52));
                                        v54 = u(f(v30) * f(v38) + f(v54));
                                        v38 = u(f(v31) * f(v41) + f(v36));
                                        v37 = u(f(v40) * f(v31) + f(v37));
                                        v52 = u(f(v54) * f(v28) + f(v52));
                                        v37 = u(f(v29) * f(v54) + f(v37));
                                        v38 = u(f(v30) * f(v54) + f(v38));
                                        v36 = u(f(v35) * f(v52) + f(v32));
                                        v37 = u(f(v35) * f(v37) + f(v33));
                                        v38 = u(f(v35) * f(v38) + f(v34));
                                    }
                                }
                                exec_lo = vcc_lo;
                                if (exec_lo != 0u) {
                                    v32 = u(1.0 / f(s2));
                                    v34 = u(-f(s6) * f(v32));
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
                                    v4 = u(f(s35) + f(v59));
                                    v32 = u(f(s39) + f(v39));
                                    v4 = u(f(s32) * f(v36) + f(v4));
                                    v39 = u(f(s36) * f(v36) + f(v32));
                                    v6 = u(f(s11) + f(v6));
                                    v4 = u(f(s33) * f(v37) + f(v4));
                                    v33 = s27;
                                    v4 = u(f(s34) * f(v38) + f(v4));
                                    v39 = u(f(s37) * f(v37) + f(v39));
                                    v6 = u(f(s8) * f(v36) + f(v6));
                                    v32 = u(f(s38) * f(v38) + f(v39));
                                    v39 = u(f(s9) * f(v37) + f(v6));
                                    v37 = s19;
                                    v36 = s23;
                                    v6 = s31;
                                    v33 = u(f(s24) * f(v4) + f(v33));
                                    v35 = u(f(s25) * f(v32) + f(v33));
                                    v33 = u(f(s10) * f(v38) + f(v39));
                                    v38 = u(f(s20) * f(v4) + f(v36));
                                    v37 = u(f(s16) * f(v4) + f(v37));
                                    v6 = u(f(s28) * f(v4) + f(v6));
                                    v59 = u(f(s26) * f(v33) + f(v35));
                                    v39 = u(f(s29) * f(v32) + f(v6));
                                    v37 = u(f(s17) * f(v32) + f(v37));
                                    v38 = u(f(s21) * f(v32) + f(v38));
                                    v36 = u(f(s18) * f(v33) + f(v37));
                                    v59 = u(2.0 * f(v34) + f(v59));
                                    v38 = u(f(s22) * f(v33) + f(v38));
                                    v39 = u(f(s30) * f(v33) + f(v39));
                                }
                            }
                            {
                                uint m_out = ((s46 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v40 = u(f(v48) * f(v6));
                                    v52 = u(f(v44) * f(v59));
                                    v40 = u(f(v39) * -f(v49) + f(v40));
                                    v39 = u(f(v48) * f(v39));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v50) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v52 = u(f(v45) * -f(v40) + f(v52));
                                    v39 = u(f(v6) * f(v49) + f(v39));
                                    v42 = u(f(v52) * f(v46) + f(v36));
                                    v36 = u(f(v46) * f(v39) + f(v37));
                                    v38 = u(f(v44) * f(v40) + f(v38));
                                    v6 = u(f(v45) * f(v59) + f(v38));
                                    v42 = u(f(v39) * f(v47) + f(v42));
                                    v36 = u(f(v47) * -f(v52) + f(v36));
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
                                        v38 = u(f(v30) * f(v42));
                                        v39 = u(f(v28) * f(v36));
                                        v40 = u(f(v29) * f(v6));
                                        v4 = u(-f(v28) * f(v6) + f(v38));
                                        v38 = u(-f(v29) * f(v42) + f(v39));
                                        v40 = u(f(v36) * -f(v30) + f(v40));
                                        v39 = u(f(v31) * f(v42) + f(v40));
                                        v4 = u(f(v36) * f(v31) + f(v4));
                                        v38 = u(f(v6) * f(v31) + f(v38));
                                        v40 = u(-f(v30) * f(v4));
                                        v42 = u(f(v28) * f(v42));
                                        v41 = u(-f(v28) * f(v38));
                                        v37 = u(-f(v29) * f(v39));
                                        v40 = u(f(v38) * f(v29) + f(v40));
                                        v42 = u(f(v36) * f(v29) + f(v42));
                                        v36 = u(f(v28) * f(v4) + f(v37));
                                        v41 = u(f(v39) * f(v30) + f(v41));
                                        v40 = u(f(v39) * f(v31) + f(v40));
                                        v42 = u(f(v6) * f(v30) + f(v42));
                                        v41 = u(f(v4) * f(v31) + f(v41));
                                        v36 = u(f(v38) * f(v31) + f(v36));
                                        v6 = u(f(v42) * f(v30) + f(v36));
                                        v40 = u(f(v42) * f(v28) + f(v40));
                                        v41 = u(f(v29) * f(v42) + f(v41));
                                        v42 = u(f(v35) * f(v40) + f(v32));
                                        v36 = u(f(v35) * f(v41) + f(v33));
                                        v6 = u(f(v35) * f(v6) + f(v34));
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
                                    v32 = s39;
                                    v4 = u(f(s32) * f(v42) + f(v4));
                                    v38 = s11;
                                    v4 = u(f(s33) * f(v36) + f(v4));
                                    v32 = u(f(s36) * f(v42) + f(v32));
                                    v34 = s19;
                                    v37 = s23;
                                    v35 = s27;
                                    v39 = s31;
                                    v4 = u(f(s34) * f(v6) + f(v4));
                                    v32 = u(f(s37) * f(v36) + f(v32));
                                    v38 = u(f(s8) * f(v42) + f(v38));
                                    v33 = u(f(s9) * f(v36) + f(v38));
                                    v34 = u(f(s16) * f(v4) + f(v34));
                                    v32 = u(f(s38) * f(v6) + f(v32));
                                    v37 = u(f(s20) * f(v4) + f(v37));
                                    v35 = u(f(s24) * f(v4) + f(v35));
                                    v39 = u(f(s28) * f(v4) + f(v39));
                                    v36 = u(f(s17) * f(v32) + f(v34));
                                    v59 = u(f(s25) * f(v32) + f(v35));
                                    v33 = u(f(s10) * f(v6) + f(v33));
                                    v37 = u(f(s21) * f(v32) + f(v37));
                                    v39 = u(f(s29) * f(v32) + f(v39));
                                    v38 = u(f(s22) * f(v33) + f(v37));
                                    v36 = u(f(s18) * f(v33) + f(v36));
                                    v59 = u(f(s26) * f(v33) + f(v59));
                                    v39 = u(f(s30) * f(v33) + f(v39));
                                }
                                vcc_lo = vcc_lo;
                                vcc_hi = vcc_hi;
                                if (!((vcc_lo & 1u) == 0u)) {
                                    if (exec_lo != 0u) {
                                        v4 = u(1.0 / f(s2));
                                        v4 = u(-f(s6) * f(v4));
                                        v59 = u(2.0 * f(v4) + f(v59));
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
                                        v32 = s7;
                                        v4 = s11;
                                        v33 = u(f(s8) * f(v36) + f(v4));
                                        v6 = u(f(s0) * f(v36) + f(v6));
                                        v32 = u(f(s4) * f(v36) + f(v32));
                                        v4 = u(f(s1) * f(v38) + f(v6));
                                        v32 = u(f(s5) * f(v38) + f(v32));
                                        v33 = u(f(s9) * f(v38) + f(v33));
                                        v4 = u(f(s2) * f(v59) + f(v4));
                                        v32 = u(f(s6) * f(v59) + f(v32));
                                        v33 = u(f(s10) * f(v59) + f(v33));
                                    }
                                }
                            }
                            exec_lo = s46;
                            if (exec_lo != 0u) {
                                v34 = u(2.0 * f(v8) + -1.0);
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
                                        uint c_out = exec_lo != 0u && (0x2u != v51) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v51) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v10 = 0x0u;
                                            v56 = 0x0u;
                                            v58 = 0x0u;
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
                                                v40 = u(f(v0) * f(v0));
                                                v40 = u(f(v1) * f(v1) + f(v40));
                                                v40 = u(f(v2) * f(v2) + f(v40));
                                                v40 = u(1.0 / sqrt(f(v40)));
                                                v41 = u(f(v40) * f(v1));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v41) >=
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
                                                    uint c_out = exec_lo != 0u && (!(f(v41) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v10 = u(f(v40) * f(v2));
                                                        v35 = u(0.5 * f(v41) + 0.5);
                                                        v40 = u(-f(v0) * f(v40) + 0.0);
                                                        v42 = u(f(v10) * f(v10));
                                                        v9 = u(sqrt(f(v35)));
                                                        v52 = u(2.0 * f(v9));
                                                        v42 = u(f(v40) * f(v40) + f(v42));
                                                        v41 = u(1.0 / sqrt(f(v42)));
                                                        v42 = u(sqrt(f(v42)));
                                                        v52 = u(1.0 / f(v52));
                                                        v10 = u(f(v41) * f(v10));
                                                        v42 = u(f(v42) * f(v52));
                                                        v40 = u(f(v40) * f(v41));
                                                        v10 = u(f(v10) * f(v42));
                                                        v58 = u(f(v40) * f(v42));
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
                                            v40 = u(-f(v0) * f(v0) + 1.0);
                                            v10 = u(frac(f(v9)));
                                            v40 = u(f(v1) * -f(v1) + f(v40));
                                            v35 = u(sin(6.283185307 * f(v10)));
                                            v40 = u(sqrt(f(v40)));
                                            v41 = u(frac(abs(f(v9))));
                                            v10 = u(f(v0) * f(v35));
                                            v56 = u(f(v1) * f(v35));
                                            v58 = u(f(v35) * f(v40));
                                            v9 = u(cos(6.283185307 * f(v41)));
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
                                        v40 = 0x3c0efa35u;
                                        v10 = u(f(v40) * f(v1) + f(0x3fc90fdbu));
                                        v35 = u(f(v40) * f(v0) + f(0x3fc90fdbu));
                                        v41 = u(f(0x3c0efa35u) * f(v1));
                                        v9 = u(f(0x3c0efa35u) * f(v0));
                                        v10 = u(f(0x3e22f983u) * f(v10));
                                        v35 = u(f(0x3e22f983u) * f(v35));
                                        v40 = u(f(v40) * f(v2) + f(0x3fc90fdbu));
                                        v41 = u(f(0x3e22f983u) * f(v41));
                                        v42 = u(f(0x3e22f983u) * f(v9));
                                        v9 = u(f(0x3c0efa35u) * f(v2));
                                        v10 = u(frac(f(v10)));
                                        v35 = u(frac(f(v35)));
                                        v40 = u(f(0x3e22f983u) * f(v40));
                                        v41 = u(frac(f(v41)));
                                        v53 = u(frac(f(v42)));
                                        v9 = u(f(0x3e22f983u) * f(v9));
                                        v10 = u(sin(6.283185307 * f(v10)));
                                        v42 = u(sin(6.283185307 * f(v35)));
                                        v35 = u(frac(f(v40)));
                                        v52 = u(sin(6.283185307 * f(v41)));
                                        v53 = u(sin(6.283185307 * f(v53)));
                                        v40 = u(frac(f(v9)));
                                        v9 = u(f(v10) * f(v42));
                                        v35 = u(sin(6.283185307 * f(v35)));
                                        v40 = u(sin(6.283185307 * f(v40)));
                                        v41 = u(f(v10) * f(v53));
                                        v42 = u(f(v52) * f(v42));
                                        v10 = u(f(v35) * f(v9));
                                        v52 = u(f(v52) * f(v53));
                                        v56 = u(f(v35) * f(v41));
                                        v58 = u(f(v35) * f(v42));
                                        v9 = u(f(v40) * f(v9));
                                        v10 = u(f(v52) * f(v40) + f(v10));
                                        v56 = u(f(v42) * f(v40) + f(v56));
                                        v58 = u(f(v41) * f(v40) + f(v58));
                                        v9 = u(f(v52) * f(v35) + f(v9));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v41 = u(f(v58) * f(v34));
                                    v52 = u(f(v10) * f(v8));
                                    v53 = u(f(v56) * f(v6));
                                    v40 = u(-f(v10) * f(v6) + f(v41));
                                    v41 = u(-f(v56) * f(v34) + f(v52));
                                    v53 = u(f(v8) * -f(v58) + f(v53));
                                    v52 = u(f(v9) * f(v34) + f(v53));
                                    v40 = u(f(v8) * f(v9) + f(v40));
                                    v41 = u(f(v6) * f(v9) + f(v41));
                                    v53 = u(-f(v58) * f(v40));
                                    v55 = u(f(v10) * f(v34));
                                    v54 = u(-f(v10) * f(v41));
                                    v34 = u(-f(v56) * f(v52));
                                    v53 = u(f(v41) * f(v56) + f(v53));
                                    v55 = u(f(v8) * f(v56) + f(v55));
                                    v8 = u(f(v58) * f(v52) + f(v54));
                                    v34 = u(f(v40) * f(v10) + f(v34));
                                    v57 = u(f(v9) * f(v41) + f(v34));
                                    v53 = u(f(v52) * f(v9) + f(v53));
                                    v55 = u(f(v6) * f(v58) + f(v55));
                                    v8 = u(f(v40) * f(v9) + f(v8));
                                    v40 = u(f(v55) * f(v10) + f(v53));
                                    v41 = u(f(v55) * f(v56) + f(v8));
                                    v57 = u(f(v58) * f(v55) + f(v57));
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
                                        uint c_out = exec_lo != 0u && (0x2u != v51) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v51) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v10 = 0x0u;
                                            v57 = 0x0u;
                                            v58 = 0x0u;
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
                                                v41 = u(f(v0) * f(v0));
                                                v41 = u(f(v1) * f(v1) + f(v41));
                                                v41 = u(f(v2) * f(v2) + f(v41));
                                                v41 = u(1.0 / sqrt(f(v41)));
                                                v42 = u(f(v41) * f(v1));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v42) >=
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
                                                    uint c_out = exec_lo != 0u && (!(f(v42) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v10 = u(f(v41) * f(v2));
                                                        v35 = u(0.5 * f(v42) + 0.5);
                                                        v40 = u(-f(v0) * f(v41) + 0.0);
                                                        v42 = u(f(v10) * f(v10));
                                                        v9 = u(sqrt(f(v35)));
                                                        v52 = u(2.0 * f(v9));
                                                        v42 = u(f(v40) * f(v40) + f(v42));
                                                        v41 = u(1.0 / sqrt(f(v42)));
                                                        v42 = u(sqrt(f(v42)));
                                                        v52 = u(1.0 / f(v52));
                                                        v10 = u(f(v41) * f(v10));
                                                        v42 = u(f(v42) * f(v52));
                                                        v40 = u(f(v40) * f(v41));
                                                        v10 = u(f(v10) * f(v42));
                                                        v58 = u(f(v40) * f(v42));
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
                                            v40 = u(-f(v0) * f(v0) + 1.0);
                                            v10 = u(frac(f(v9)));
                                            v40 = u(f(v1) * -f(v1) + f(v40));
                                            v35 = u(sin(6.283185307 * f(v10)));
                                            v40 = u(sqrt(f(v40)));
                                            v41 = u(frac(abs(f(v9))));
                                            v10 = u(f(v0) * f(v35));
                                            v57 = u(f(v1) * f(v35));
                                            v58 = u(f(v35) * f(v40));
                                            v9 = u(cos(6.283185307 * f(v41)));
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
                                        v40 = 0x3c0efa35u;
                                        v10 = u(f(v40) * f(v1) + f(0x3fc90fdbu));
                                        v35 = u(f(v40) * f(v0) + f(0x3fc90fdbu));
                                        v41 = u(f(0x3c0efa35u) * f(v1));
                                        v9 = u(f(0x3c0efa35u) * f(v0));
                                        v10 = u(f(0x3e22f983u) * f(v10));
                                        v35 = u(f(0x3e22f983u) * f(v35));
                                        v40 = u(f(v40) * f(v2) + f(0x3fc90fdbu));
                                        v41 = u(f(0x3e22f983u) * f(v41));
                                        v42 = u(f(0x3e22f983u) * f(v9));
                                        v9 = u(f(0x3c0efa35u) * f(v2));
                                        v10 = u(frac(f(v10)));
                                        v35 = u(frac(f(v35)));
                                        v40 = u(f(0x3e22f983u) * f(v40));
                                        v41 = u(frac(f(v41)));
                                        v53 = u(frac(f(v42)));
                                        v9 = u(f(0x3e22f983u) * f(v9));
                                        v10 = u(sin(6.283185307 * f(v10)));
                                        v42 = u(sin(6.283185307 * f(v35)));
                                        v35 = u(frac(f(v40)));
                                        v52 = u(sin(6.283185307 * f(v41)));
                                        v53 = u(sin(6.283185307 * f(v53)));
                                        v40 = u(frac(f(v9)));
                                        v9 = u(f(v10) * f(v42));
                                        v35 = u(sin(6.283185307 * f(v35)));
                                        v40 = u(sin(6.283185307 * f(v40)));
                                        v41 = u(f(v10) * f(v53));
                                        v42 = u(f(v52) * f(v42));
                                        v10 = u(f(v35) * f(v9));
                                        v52 = u(f(v52) * f(v53));
                                        v57 = u(f(v35) * f(v41));
                                        v58 = u(f(v35) * f(v42));
                                        v9 = u(f(v40) * f(v9));
                                        v10 = u(f(v52) * f(v40) + f(v10));
                                        v57 = u(f(v42) * f(v40) + f(v57));
                                        v58 = u(f(v41) * f(v40) + f(v58));
                                        v9 = u(f(v52) * f(v35) + f(v9));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v41 = u(f(v57) * f(v6));
                                    v52 = u(f(v58) * f(v34));
                                    v54 = u(f(v10) * f(v8));
                                    v41 = u(f(v8) * -f(v58) + f(v41));
                                    v42 = u(-f(v10) * f(v6) + f(v52));
                                    v41 = u(f(v34) * f(v9) + f(v41));
                                    v54 = u(f(v34) * -f(v57) + f(v54));
                                    v55 = u(-f(v57) * f(v41));
                                    v52 = u(f(v9) * f(v6) + f(v54));
                                    v54 = u(f(v10) * f(v34));
                                    v42 = u(f(v8) * f(v9) + f(v42));
                                    v53 = u(-f(v10) * f(v52));
                                    v56 = u(-f(v58) * f(v42));
                                    v55 = u(f(v42) * f(v10) + f(v55));
                                    v54 = u(f(v8) * f(v57) + f(v54));
                                    v55 = u(f(v52) * f(v9) + f(v55));
                                    v54 = u(f(v6) * f(v58) + f(v54));
                                    v6 = u(f(v58) * f(v41) + f(v53));
                                    v56 = u(f(v52) * f(v57) + f(v56));
                                    v55 = u(f(v58) * f(v54) + f(v55));
                                    v6 = u(f(v42) * f(v9) + f(v6));
                                    v56 = u(f(v41) * f(v9) + f(v56));
                                    v41 = u(f(v48) * f(v55));
                                    v34 = u(f(v54) * f(v57) + f(v6));
                                    v56 = u(f(v10) * f(v54) + f(v56));
                                    v10 = u(f(v44) * f(v56));
                                    v6 = u(f(v48) * f(v34));
                                    v41 = u(f(v34) * -f(v49) + f(v41));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v50) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v10 = u(f(v45) * -f(v41) + f(v10));
                                    v6 = u(f(v55) * f(v49) + f(v6));
                                    v9 = u(f(v10) * f(v46));
                                    v8 = u(f(v46) * f(v6));
                                    v52 = u(f(v41) * f(v44));
                                    v9 = u(f(v6) * f(v47) + f(v9));
                                    v8 = u(f(v47) * -f(v10) + f(v8));
                                    v52 = u(f(v56) * f(v45) + f(v52));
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
                                        v34 = u(f(v9) * f(v30));
                                        v35 = u(f(v28) * f(v8));
                                        v40 = u(f(v52) * f(v29));
                                        v10 = u(-f(v28) * f(v52) + f(v34));
                                        v34 = u(-f(v9) * f(v29) + f(v35));
                                        v40 = u(f(v30) * -f(v8) + f(v40));
                                        v35 = u(f(v9) * f(v31) + f(v40));
                                        v10 = u(f(v31) * f(v8) + f(v10));
                                        v34 = u(f(v31) * f(v52) + f(v34));
                                        v40 = u(-f(v30) * f(v10));
                                        v42 = u(f(v28) * f(v9));
                                        v41 = u(-f(v28) * f(v34));
                                        v9 = u(-f(v29) * f(v35));
                                        v40 = u(f(v34) * f(v29) + f(v40));
                                        v42 = u(f(v29) * f(v8) + f(v42));
                                        v8 = u(f(v30) * f(v35) + f(v41));
                                        v41 = u(f(v28) * f(v10) + f(v9));
                                        v40 = u(f(v35) * f(v31) + f(v40));
                                        v42 = u(f(v30) * f(v52) + f(v42));
                                        v8 = u(f(v10) * f(v31) + f(v8));
                                        v41 = u(f(v34) * f(v31) + f(v41));
                                        v9 = u(f(v28) * f(v42) + f(v40));
                                        v52 = u(f(v42) * f(v30) + f(v41));
                                        v8 = u(f(v29) * f(v42) + f(v8));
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
                                    v35 = u(f(s4) * f(v9));
                                    v10 = u(f(s1) * f(v8) + f(v10));
                                    v9 = u(f(s8) * f(v9));
                                    v10 = u(f(s2) * f(v52) + f(v10));
                                    v35 = u(f(s5) * f(v8) + f(v35));
                                    v34 = u(f(v10) * f(v10));
                                    v35 = u(f(s6) * f(v52) + f(v35));
                                    v9 = u(f(s9) * f(v8) + f(v9));
                                    v8 = u(f(v35) * f(v35) + f(v34));
                                    v9 = u(f(s10) * f(v52) + f(v9));
                                    v8 = u(f(v9) * f(v9) + f(v8));
                                    v8 = u(1.0 / sqrt(f(v8)));
                                    v40 = u(f(v8) * f(v10));
                                    v41 = u(f(v8) * f(v35));
                                    v57 = u(f(v8) * f(v9));
                                }
                            }
                            exec_lo = s16;
                            if (exec_lo != 0u) {
                                v52 = v19;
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
                                        uint c_out = exec_lo != 0u && (0x2u != v51) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v51) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v6 = 0x0u;
                                            v29 = 0x0u;
                                            v9 = 0x0u;
                                            v30 = 0x3f800000u;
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
                                                    v30 = 0x0u;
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
                                                        v30 = u(sqrt(f(v2)));
                                                        v9 = u(2.0 * f(v30));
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
                                            v29 = u(f(v1) * f(v2));
                                            v9 = u(f(v2) * f(v8));
                                            v30 = u(cos(6.283185307 * f(v10)));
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
                                        v29 = u(f(v0) * f(v8));
                                        v9 = u(f(v0) * f(v3));
                                        v30 = u(f(v1) * f(v2));
                                        v6 = u(f(v10) * f(v1) + f(v6));
                                        v29 = u(f(v3) * f(v1) + f(v29));
                                        v9 = u(f(v8) * f(v1) + f(v9));
                                        v30 = u(f(v10) * f(v0) + f(v30));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v1 = u(f(v16) * f(v9));
                                    v2 = u(f(v6) * f(v17));
                                    v10 = u(f(v29) * f(v18));
                                    v0 = u(-f(v6) * f(v18) + f(v1));
                                    v1 = u(-f(v16) * f(v29) + f(v2));
                                    v10 = u(f(v17) * -f(v9) + f(v10));
                                    v2 = u(f(v16) * f(v30) + f(v10));
                                    v0 = u(f(v17) * f(v30) + f(v0));
                                    v1 = u(f(v18) * f(v30) + f(v1));
                                    v28 = u(-f(v9) * f(v0));
                                    v16 = u(f(v16) * f(v6));
                                    v19 = u(-f(v6) * f(v1));
                                    v10 = u(-f(v29) * f(v2));
                                    v28 = u(f(v1) * f(v29) + f(v28));
                                    v16 = u(f(v17) * f(v29) + f(v16));
                                    v17 = u(f(v9) * f(v2) + f(v19));
                                    v10 = u(f(v0) * f(v6) + f(v10));
                                    v28 = u(f(v2) * f(v30) + f(v28));
                                    v16 = u(f(v18) * f(v9) + f(v16));
                                    v17 = u(f(v0) * f(v30) + f(v17));
                                    v10 = u(f(v1) * f(v30) + f(v10));
                                    v44 = u(f(v16) * f(v6) + f(v28));
                                    v45 = u(f(v16) * f(v29) + f(v17));
                                    v46 = u(f(v16) * f(v9) + f(v10));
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
                                        uint c_out = exec_lo != 0u && (0x2u != v51) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v51) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v6 = 0x0u;
                                            v51 = 0x0u;
                                            v9 = 0x0u;
                                            v53 = 0x3f800000u;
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
                                                    v53 = 0x0u;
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
                                                        v53 = u(sqrt(f(v2)));
                                                        v9 = u(2.0 * f(v53));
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
                                            v51 = u(f(v1) * f(v2));
                                            v9 = u(f(v2) * f(v8));
                                            v53 = u(cos(6.283185307 * f(v10)));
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
                                        v51 = u(f(v0) * f(v8));
                                        v9 = u(f(v0) * f(v3));
                                        v53 = u(f(v1) * f(v2));
                                        v6 = u(f(v10) * f(v1) + f(v6));
                                        v51 = u(f(v3) * f(v1) + f(v51));
                                        v9 = u(f(v8) * f(v1) + f(v9));
                                        v53 = u(f(v10) * f(v0) + f(v53));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v0 = u(f(v51) * f(v18));
                                    v2 = u(f(v16) * f(v9));
                                    v19 = u(f(v6) * f(v17));
                                    v0 = u(f(v17) * -f(v9) + f(v0));
                                    v1 = u(-f(v6) * f(v18) + f(v2));
                                    v0 = u(f(v53) * f(v16) + f(v0));
                                    v19 = u(f(v51) * -f(v16) + f(v19));
                                    v10 = u(-f(v51) * f(v0));
                                    v2 = u(f(v53) * f(v18) + f(v19));
                                    v34 = u(f(v16) * f(v6));
                                    v1 = u(f(v17) * f(v53) + f(v1));
                                    v35 = u(f(v6) * f(v1) + f(v10));
                                    v10 = u(-f(v6) * f(v2));
                                    v16 = u(-f(v9) * f(v1));
                                    v34 = u(f(v17) * f(v51) + f(v34));
                                    v35 = u(f(v2) * f(v53) + f(v35));
                                    v2 = u(f(v51) * f(v2) + f(v16));
                                    v34 = u(f(v18) * f(v9) + f(v34));
                                    v10 = u(f(v0) * f(v9) + f(v10));
                                    v35 = u(f(v9) * f(v34) + f(v35));
                                    v10 = u(f(v1) * f(v53) + f(v10));
                                    v2 = u(f(v0) * f(v53) + f(v2));
                                    v1 = u(f(v48) * f(v35));
                                    v0 = u(f(v34) * f(v6) + f(v2));
                                    v10 = u(f(v51) * f(v34) + f(v10));
                                    v3 = u(f(v44) * f(v0));
                                    v2 = u(f(v48) * f(v10));
                                    v1 = u(f(v10) * -f(v49) + f(v1));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v50) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v3 = u(f(v45) * -f(v1) + f(v3));
                                    v2 = u(f(v35) * f(v49) + f(v2));
                                    v17 = u(f(v3) * f(v46));
                                    v18 = u(f(v46) * f(v2));
                                    v19 = u(f(v1) * f(v44));
                                    v17 = u(f(v2) * f(v47) + f(v17));
                                    v18 = u(f(v47) * -f(v3) + f(v18));
                                    v19 = u(f(v0) * f(v45) + f(v19));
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
                                        v6 = u(f(v17) * f(v30));
                                        v8 = u(f(v28) * f(v18));
                                        v9 = u(f(v19) * f(v29));
                                        v3 = u(-f(v28) * f(v19) + f(v6));
                                        v6 = u(-f(v17) * f(v29) + f(v8));
                                        v9 = u(f(v30) * -f(v18) + f(v9));
                                        v8 = u(f(v17) * f(v31) + f(v9));
                                        v3 = u(f(v31) * f(v18) + f(v3));
                                        v6 = u(f(v31) * f(v19) + f(v6));
                                        v9 = u(-f(v30) * f(v3));
                                        v16 = u(f(v28) * f(v17));
                                        v10 = u(-f(v28) * f(v6));
                                        v2 = u(-f(v29) * f(v8));
                                        v1 = u(f(v30) * f(v8) + f(v10));
                                        v10 = u(f(v28) * f(v3) + f(v2));
                                        v9 = u(f(v6) * f(v29) + f(v9));
                                        v16 = u(f(v29) * f(v18) + f(v16));
                                        v9 = u(f(v8) * f(v31) + f(v9));
                                        v16 = u(f(v30) * f(v19) + f(v16));
                                        v1 = u(f(v3) * f(v31) + f(v1));
                                        v10 = u(f(v6) * f(v31) + f(v10));
                                        v17 = u(f(v28) * f(v16) + f(v9));
                                        v18 = u(f(v16) * f(v29) + f(v1));
                                        v19 = u(f(v16) * f(v30) + f(v10));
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
                                    v44 = u(f(v1) * f(v3));
                                    v45 = u(f(v1) * f(v8));
                                    v46 = u(f(v1) * f(v2));
                                }
                            }
                            exec_lo = s16;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v43 * 560u + 464u) >> 2;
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
                                    uint b_at = (v43 * 560u + 480u) >> 2;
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
                                        uint b_at = (v43 * 560u + 400u) >> 2;
                                        v28 = PfxWord(material, uint(b_at + 0u));
                                        v29 = PfxWord(material, uint(b_at + 1u));
                                        v30 = PfxWord(material, uint(b_at + 2u));
                                        v31 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v43 * 560u + 272u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v43 * 560u + 336u) >> 2;
                                        v14 = PfxWord(material, uint(b_at + 0u));
                                        v15 = PfxWord(material, uint(b_at + 1u));
                                        v16 = PfxWord(material, uint(b_at + 2u));
                                        v17 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v43 * 560u + 208u) >> 2;
                                        v6 = PfxWord(material, uint(b_at + 0u));
                                        v7 = PfxWord(material, uint(b_at + 1u));
                                        v8 = PfxWord(material, uint(b_at + 2u));
                                        v9 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v28 = u(f(v28) - f(v0));
                                    v34 = u(f(v14) - f(v6));
                                    v19 = u(f(v29) - f(v1));
                                    v14 = u(f(v15) - f(v7));
                                    v15 = u(f(v30) - f(v2));
                                    v16 = u(f(v16) - f(v8));
                                    v29 = u(f(v31) - f(v3));
                                    v17 = u(f(v17) - f(v9));
                                    v48 = u(f(v34) * f(v18) + f(v6));
                                    v0 = u(f(v18) * f(v28) + f(v0));
                                    v1 = u(f(v18) * f(v19) + f(v1));
                                    v7 = u(f(v18) * f(v14) + f(v7));
                                    v2 = u(f(v18) * f(v15) + f(v2));
                                    v8 = u(f(v18) * f(v16) + f(v8));
                                    v3 = u(f(v18) * f(v29) + f(v3));
                                    v9 = u(f(v18) * f(v17) + f(v9));
                                    v49 = u(f(v10) * f(v1) + f(v7));
                                    v17 = u(f(v10) * f(v2) + f(v8));
                                    v6 = u(f(v10) * f(v3) + f(v9));
                                    v48 = u(f(v0) * f(v10) + f(v48));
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
                                        uint b_at = (v43 * 560u + 176u) >> 2;
                                        v8 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    {
                                        uint b_at = (v43 * 560u + 192u) >> 2;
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
                                    v49 = u(f(v1) * f(v6));
                                    v48 = u(f(v2) * f(v17));
                                    v6 = u(f(v6) * f(v1) + f(v6));
                                    v17 = u(f(v17) * f(v2) + f(v17));
                                }
                            }
                            exec_lo = s4;
                            if (exec_lo != 0u) {
                                v9 = u(f(v45) * f(v40));
                                v8 = u(f(v33) * f(v57));
                                v15 = u(f(v44) * f(v57));
                                v9 = u(f(v41) * -f(v44) + f(v9));
                                v8 = u(f(v41) * f(v32) + f(v8));
                                v16 = u(f(v9) * f(v33));
                                v9 = u(f(v46) * f(v41));
                                v10 = u(f(v4) * f(v40) + f(v8));
                                v14 = u(f(v33) * f(v46));
                                v15 = u(f(v40) * -f(v46) + f(v15));
                                v7 = u(1.0 / f(v10));
                                v3 = u(f(v17) - f(v48));
                                v2 = 0x3f7ffffeu;
                                v16 = u(f(v32) * f(v15) + f(v16));
                                v9 = u(f(v57) * -f(v45) + f(v9));
                                v14 = u(f(v45) * f(v32) + f(v14));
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
                                v9 = u(f(v52) * f(v7));
                                v14 = u(f(v44) * f(v4) + f(v14));
                                v4 = u(float(int(v13)));
                                v4 = u(f(0x3a800000u) * f(v4));
                                v8 = u(f(v9) * f(v16));
                                v7 = u(f(v7) * f(v14));
                                v9 = u(f(0x3a800000u) * f(v12));
                                v6 = u(f(v6) - f(v49));
                                v43 = u(f(0x3dcccccdu) * f(v8));
                                v47 = u(f(0x3dcccccdu) * f(v7));
                                v24 = u(f(v20) * f(v24));
                                v25 = u(f(v25) * f(v21));
                                v26 = u(f(v26) * f(v22));
                                v51 = v23;
                                v48 = u(f(v9) * f(v3) + f(v48));
                                v49 = u(f(v4) * f(v6) + f(v49));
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
                                v54 = u(f(v3) * f(v0) + f(s0));
                                v55 = u(f(v2) * f(v0) + f(s1));
                                v56 = u(f(v1) * f(v0) + f(s2));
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
                                    v24 = u(f(v0) * f(v24));
                                    v25 = u(f(v25) * f(v1));
                                    v26 = u(f(v26) * f(v2));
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
    pfx_position = float4(f(v36), f(v38), 0.5 * (f(v39) - f(v59)), f(v39));
    if (exec_lo != 0u) {
        v0 = 0x0u;
    }
    attr4 = float4(f(v55), f(v56), f(v27), f(v0));
    attr3 = float4(f(v40), f(v41), f(v57), f(v54));
    attr2 = float4(f(v24), f(v25), f(v26), f(v51));
    attr1 = float4(f(v48), f(v49), f(v47), f(v43));
    attr0 = float4(f(v44), f(v45), f(v46), f(v52));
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
