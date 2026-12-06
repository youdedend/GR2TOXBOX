// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/model.vert.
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
static float4 attr5;
static float4 attr6;
static float4 attr7;
static float4 attr8;
static float4 attr9;
static float4 attr10;
struct PfxVsOut {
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
    uint v56 = 0u, v57 = 0u, v58 = 0u, v59 = 0u, v60 = 0u, v61 = 0u, v62 = 0u, v63 = 0u;
    uint v64 = 0u, v65 = 0u, v66 = 0u, v67 = 0u, v68 = 0u, v69 = 0u, v70 = 0u;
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
    const float4 mesh_color = PfxMeshColor(mesh, pfx_vertex_index);
    v4 = u(mesh_color.x);
    v5 = u(mesh_color.y);
    v6 = u(mesh_color.z);
    v7 = u(mesh_color.w);
    const float3 mesh_position = PfxMeshPosition(mesh, pfx_vertex_index);
    v8 = u(mesh_position.x);
    v9 = u(mesh_position.y);
    v10 = u(mesh_position.z);
    const float3 mesh_normal = PfxMeshNormal(mesh, pfx_vertex_index);
    v12 = u(mesh_normal.x);
    v13 = u(mesh_normal.y);
    v14 = u(mesh_normal.z);
    const float4 mesh_tangent = PfxMeshTangent(mesh, pfx_vertex_index);
    v16 = u(mesh_tangent.x);
    v17 = u(mesh_tangent.y);
    v18 = u(mesh_tangent.z);
    v19 = u(mesh_tangent.w);
    const int2 mesh_texcoord = PfxMeshTexcoord(mesh, mesh.texcoord, pfx_vertex_index);
    v20 = uint(mesh_texcoord.x);
    v21 = uint(mesh_texcoord.y);
    if (exec_lo != 0u) {
        v22 = 0x0u;
        v37 = 0x0u;
        v48 = 0x0u;
        v59 = 0x0u;
        v60 = 0x0u;
        v25 = 0x0u;
        v34 = 0x0u;
        v35 = 0x0u;
        v63 = 0x0u;
        v64 = 0x0u;
        v65 = 0x0u;
        v66 = 0x0u;
        v23 = 0x0u;
        v70 = 0x0u;
        v52 = 0x0u;
        v53 = 0x0u;
        v54 = 0x0u;
        v61 = 0x0u;
        v56 = 0x0u;
        v57 = 0x0u;
    }
    s14 = PfxWord(draw_block, uint(80));
    if (exec_lo != 0u) {
        v58 = 0x0u;
        v55 = 0x0u;
        v38 = 0x0u;
        v39 = 0x0u;
        v24 = 0x0u;
        v62 = 0x0u;
        v42 = 0x0u;
        v67 = 0x0u;
        v68 = 0x0u;
        v69 = 0x0u;
        v43 = 0x0u;
        v15 = 0x0u;
        v40 = 0x0u;
        v50 = 0x0u;
        v49 = 0x0u;
        v51 = 0x0u;
        v41 = abs_diff(s14, 0x0u) + v3;
        {
            uint b_at = (v41 * 64u + 16u) >> 2;
            v26 = PfxWord(particle, uint(b_at + 0u));
            v27 = PfxWord(particle, uint(b_at + 1u));
            v28 = PfxWord(particle, uint(b_at + 2u));
            v29 = PfxWord(particle, uint(b_at + 3u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (!(f(v29) <= 0.0)) ? 1u : 0u;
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
                uint b_at = (v41 * 64u + 48u) >> 2;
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
            if (exec_lo != 0u) v11 = s3 + v1;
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
                v26 = u(float(v11));
                v3 = u(f(v26) + f(v3));
                v3 = cvt_u32(f(v3));
                v3 = 0xc6395u ^ v3;
                v26 = u(float(v3));
                v3 = u(f(0x3b800000u) * f(v26));
                v26 = u(f(0x3ac01c14u) * f(v26));
                v26 = u(frac(abs(f(v26))));
                v26 = u(f(0x402a91b9u) * f(v26));
            }
            {
                uint c_out = exec_lo != 0u && (0.0 > f(v3)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v3 = (vcc_lo & 1u) != 0u ? (v26 ^ 0x80000000u) : v26;
                v26 = u(-1.0 + f(s16));
                v3 = u(f(v3) * f(v26));
                v26 = 0x3ec01c14u;
                v3 = u(f(v26) * -f(v3) + f(s17));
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
                v44 = 0xffffffu & v0;
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v44) ? 1u : 0u;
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
                        uint b_at = (v44 * 128u + 40u) >> 2;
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
                        v26 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                        {
                            uint b_at = (v44 * 128u + 32u) >> 2;
                            v45 = PfxWord(emitter, uint(b_at + 0u));
                        }
                        {
                            uint b_at = (v45 * 256u + 160u) >> 2;
                            v0 = PfxWord(description, uint(b_at + 0u));
                            v1 = PfxWord(description, uint(b_at + 1u));
                            v2 = PfxWord(description, uint(b_at + 2u));
                            v3 = PfxWord(description, uint(b_at + 3u));
                        }
                        {
                            uint b_at = (v45 * 256u + 144u) >> 2;
                            v30 = PfxWord(description, uint(b_at + 0u));
                            v31 = PfxWord(description, uint(b_at + 1u));
                            v32 = PfxWord(description, uint(b_at + 2u));
                            v33 = PfxWord(description, uint(b_at + 3u));
                        }
                        v0 = u(f(v3) - f(v33));
                        v0 = u(f(v26) * f(v0));
                        v0 = u(f(v0) * f(0x3ec01c14u) + f(v33));
                        v47 = u(f(v0) - f(v29));
                        v0 = u(1.0 / f(v0));
                        v46 = u(f(v0) * f(v47));
                    }
                    {
                        uint c_out = exec_lo != 0u && (!(f(v46) < 0.0)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    if (!(exec_lo == 0u)) {
                        {
                            uint c_out = exec_lo != 0u && (!(f(v46) > 1.0)) ? 1u : 0u;
                            vcc_lo = c_out;
                            vcc_hi = 0u;
                            exec_lo = c_out;
                        }
                        if (!(exec_lo == 0u)) {
                            {
                                uint c_out = exec_lo != 0u && (0xd80u > 0xffffffffu - v11) ? 1u
                                    : 0u;
                                if (exec_lo != 0u) v0 = 0xd80u + v11;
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
                                v3 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v44 * 128u + 36u) >> 2;
                                    v42 = PfxWord(emitter, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v42 * 192u + 180u) >> 2;
                                    v0 = PfxWord(effect, uint(b_at + 0u));
                                }
                                v43 = v0 << (0x6u & 31u);
                                v48 = abs_diff(s3, 0x0u) + v43;
                                {
                                    uint b_at = (v48 * 560u + 496u) >> 2;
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
                                    v2 = abs_diff(v0, 0x0u) + v43;
                                    v15 = 0x3a000000u;
                                    v0 = 0x7ffu & v2;
                                    v2 = v2 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v0;
                                    v1 = u(float(v1));
                                    v0 = u(float(v0));
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v15) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v15) * f(v0) + f(vcc_lo), 0.0, 1.0));
                                    v15 = v2 << (0x6u & 31u);
                                    v2 = u(f(v1) - f(v0));
                                    v1 = u(float(v15));
                                    v15 = u(clamp(max(0.0, f(v46)), 0.0, 1.0));
                                    v1 = u(f(v15) * f(0x427c0000u) + f(v1));
                                    v15 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v15) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v48 * 560u + 512u) >> 2;
                                        v15 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v15) * f(v2));
                                    v0 = u(f(v3) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v38 = u(t_out.x);
                                        v39 = u(t_out.y);
                                        v40 = u(t_out.z);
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
                                        uint b_at = (v48 * 560u + 112u) >> 2;
                                        v22 = PfxWord(material, uint(b_at + 0u));
                                        v23 = PfxWord(material, uint(b_at + 1u));
                                        v24 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 96u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    v15 = u(f(v22) - f(v0));
                                    v38 = u(f(v15) * f(v3) + f(v0));
                                    v0 = u(f(v24) - f(v2));
                                    v40 = u(f(v0) * f(v3) + f(v2));
                                    v0 = u(f(v23) - f(v1));
                                    v39 = u(f(v0) * f(v3) + f(v1));
                                }
                            }
                            exec_lo = s20;
                            {
                                uint c_out = exec_lo != 0u && (0x4d2u > 0xffffffffu - v11) ? 1u
                                    : 0u;
                                if (exec_lo != 0u) v0 = 0x4d2u + v11;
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
                                v15 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v48 * 560u + 500u) >> 2;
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
                                    v2 = abs_diff(v0, 0x0u) + v43;
                                    v3 = 0x3a000000u;
                                    v0 = 0x7ffu & v2;
                                    v2 = v2 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v0;
                                    v1 = u(float(v1));
                                    v0 = u(float(v0));
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v3) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v3) * f(v0) + f(vcc_lo), 0.0, 1.0));
                                    v3 = v2 << (0x6u & 31u);
                                    v2 = u(f(v1) - f(v0));
                                    v1 = u(float(v3));
                                    v3 = u(clamp(max(0.0, f(v46)), 0.0, 1.0));
                                    v1 = u(f(v3) * f(0x427c0000u) + f(v1));
                                    v3 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v3) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v48 * 560u + 516u) >> 2;
                                        v3 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v3) * f(v2));
                                    v0 = u(f(v15) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v0 = u(t_out.x);
                                        v1 = u(t_out.y);
                                        v2 = u(t_out.z);
                                        v3 = u(t_out.w);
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
                                        uint b_at = (v48 * 560u + 80u) >> 2;
                                        v26 = PfxWord(material, uint(b_at + 0u));
                                        v27 = PfxWord(material, uint(b_at + 1u));
                                        v28 = PfxWord(material, uint(b_at + 2u));
                                        v29 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 64u) >> 2;
                                        v22 = PfxWord(material, uint(b_at + 0u));
                                        v23 = PfxWord(material, uint(b_at + 1u));
                                        v24 = PfxWord(material, uint(b_at + 2u));
                                        v25 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v2 = u(f(v29) - f(v25));
                                    v0 = u(f(v26) - f(v22));
                                    v1 = u(f(v27) - f(v23));
                                    v0 = u(f(v0) * f(v15) + f(v22));
                                    v1 = u(f(v1) * f(v15) + f(v23));
                                    v3 = u(f(v2) * f(v15) + f(v25));
                                    v2 = u(f(v28) - f(v24));
                                    v2 = u(f(v2) * f(v15) + f(v24));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v45 * 256u + 12u) >> 2;
                                    v15 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v44 * 128u) >> 2;
                                    v34 = PfxWord(emitter, uint(b_at + 0u));
                                    v35 = PfxWord(emitter, uint(b_at + 1u));
                                    v36 = PfxWord(emitter, uint(b_at + 2u));
                                    v37 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v15 = 0x100u & v15;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v15) ? 1u : 0u;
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
                                    v39 = u(f(v37) * f(v39));
                                    v37 = 0x3f800000u;
                                    {
                                        uint b_at = (v44 * 128u + 96u) >> 2;
                                        v22 = PfxWord(emitter, uint(b_at + 0u));
                                        v23 = PfxWord(emitter, uint(b_at + 1u));
                                    }
                                    v38 = u(f(v38) * f(v23));
                                    v40 = u(f(v40) * f(v23));
                                }
                            }
                            exec_lo = vcc_lo;
                            {
                                uint c_out = exec_lo != 0u && (0x1a57u > 0xffffffffu - v11) ?
                                    1u : 0u;
                                if (exec_lo != 0u) v15 = 0x1a57u + v11;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v15 = 0xc6395u ^ v15;
                                v22 = u(float(v15));
                                v15 = u(f(0x3b800000u) * f(v22));
                                v22 = u(f(0x3ac01c14u) * f(v22));
                                v22 = u(frac(abs(f(v22))));
                                v22 = u(f(0x402a91b9u) * f(v22));
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 > f(v15)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v15 = (vcc_lo & 1u) != 0u ? (v22 ^ 0x80000000u) : v22;
                                v15 = u(f(0x3ec01c14u) * f(v15));
                                {
                                    uint b_at = (v48 * 560u + 504u) >> 2;
                                    v22 = PfxWord(material, uint(b_at + 0u));
                                }
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v22) ? 1u : 0u;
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
                                    v24 = abs_diff(v22, 0x0u) + v43;
                                    v25 = 0x3a000000u;
                                    v22 = 0x7ffu & v24;
                                    v24 = v24 >> (0xbu & 31u);
                                    v23 = abs_diff(0x1u, 0x0u) + v22;
                                    v23 = u(float(v23));
                                    v22 = u(float(v22));
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v23 = u(clamp(f(v25) * f(v23) + f(vcc_lo), 0.0, 1.0));
                                    v22 = u(clamp(f(v25) * f(v22) + f(vcc_lo), 0.0, 1.0));
                                    v25 = v24 << (0x6u & 31u);
                                    v24 = u(f(v23) - f(v22));
                                    v23 = u(float(v25));
                                    v25 = u(clamp(max(0.0, f(v46)), 0.0, 1.0));
                                    v23 = u(f(v25) * f(0x427c0000u) + f(v23));
                                    v25 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v23 = u(clamp(f(v25) * f(v23) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v48 * 560u + 520u) >> 2;
                                        v25 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v24 = u(f(v25) * f(v24));
                                    v22 = u(f(v15) * f(v24) + f(v22));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v22), f(v23)), 0.0);
                                        v22 = u(t_out.x);
                                        v23 = u(t_out.y);
                                        v24 = u(t_out.z);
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
                                    uint c_out = exec_lo != 0u && (0x2656u > 0xffffffffu - v11)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v22 = 0x2656u + v11;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v22 = 0xc6395u ^ v22;
                                    v23 = u(float(v22));
                                    v22 = u(f(0x3b800000u) * f(v23));
                                    v23 = u(f(0x3ac01c14u) * f(v23));
                                    v23 = u(frac(abs(f(v23))));
                                    v23 = u(f(0x402a91b9u) * f(v23));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v22)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v22 = (vcc_lo & 1u) != 0u ? (v23 ^ 0x80000000u) : v23;
                                    v49 = u(f(0x3ec01c14u) * f(v22));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x12ceu > 0xffffffffu - v11)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v22 = 0x12ceu + v11;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v22 = 0xc6395u ^ v22;
                                    v23 = u(float(v22));
                                    v22 = u(f(0x3b800000u) * f(v23));
                                    v23 = u(f(0x3ac01c14u) * f(v23));
                                    v23 = u(frac(abs(f(v23))));
                                    v23 = u(f(0x402a91b9u) * f(v23));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v22)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v22 = (vcc_lo & 1u) != 0u ? (v23 ^ 0x80000000u) : v23;
                                    v50 = u(f(0x3ec01c14u) * f(v22));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0xe9fu > 0xffffffffu - v11)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v22 = 0xe9fu + v11;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v22 = 0xc6395u ^ v22;
                                    v23 = u(float(v22));
                                    v22 = u(f(0x3b800000u) * f(v23));
                                    v23 = u(f(0x3ac01c14u) * f(v23));
                                    v23 = u(frac(abs(f(v23))));
                                    v23 = u(f(0x402a91b9u) * f(v23));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v22)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v22 = (vcc_lo & 1u) != 0u ? (v23 ^ 0x80000000u) : v23;
                                    v51 = u(f(0x3ec01c14u) * f(v22));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1a9eu > 0xffffffffu - v11)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v22 = 0x1a9eu + v11;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v22 = 0xc6395u ^ v22;
                                    v23 = u(float(v22));
                                    v22 = u(f(0x3b800000u) * f(v23));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v22)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v23 = u(f(0x3ac01c14u) * f(v23));
                                    v23 = u(frac(abs(f(v23))));
                                    v30 = u(f(0x402a91b9u) * f(v23));
                                    v30 = (vcc_lo & 1u) != 0u ? (v30 ^ 0x80000000u) : v30;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x166fu > 0xffffffffu - v11)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v31 = 0x166fu + v11;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v31 = 0xc6395u ^ v31;
                                    v31 = u(float(v31));
                                    v32 = u(f(0x3ac01c14u) * f(v31));
                                    v32 = u(frac(abs(f(v32))));
                                    v32 = u(f(0x402a91b9u) * f(v32));
                                    v31 = u(f(0x3b800000u) * f(v31));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v31)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v53 = (vcc_lo & 1u) != 0u ? (v32 ^ 0x80000000u) : v32;
                                    v52 = u(f(0x3ec01c14u) * f(v30));
                                    {
                                        uint b_at = (v48 * 560u + 144u) >> 2;
                                        v22 = PfxWord(material, uint(b_at + 0u));
                                        v23 = PfxWord(material, uint(b_at + 1u));
                                        v24 = PfxWord(material, uint(b_at + 2u));
                                        v25 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 128u) >> 2;
                                        v26 = PfxWord(material, uint(b_at + 0u));
                                        v27 = PfxWord(material, uint(b_at + 1u));
                                        v28 = PfxWord(material, uint(b_at + 2u));
                                        v29 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 160u) >> 2;
                                        v30 = PfxWord(material, uint(b_at + 0u));
                                        v31 = PfxWord(material, uint(b_at + 1u));
                                        v32 = PfxWord(material, uint(b_at + 2u));
                                        v33 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v53 = u(f(0x3ec01c14u) * f(v53));
                                    v25 = u(f(v25) - f(v24));
                                    v24 = u(f(v50) * f(v25) + f(v24));
                                    v29 = u(f(v29) - f(v28));
                                    v27 = u(f(v27) - f(v26));
                                    v23 = u(f(v23) - f(v22));
                                    v23 = u(f(v23) * f(v51) + f(v22));
                                    v28 = u(f(v49) * f(v29) + f(v28));
                                    v26 = u(f(v15) * f(v27) + f(v26));
                                    v15 = u(f(v33) - f(v32));
                                    v32 = u(f(v52) * f(v15) + f(v32));
                                    v22 = u(f(v47) * f(v28) + f(v26));
                                    v23 = u(f(v24) * f(v47) + f(v23));
                                    v24 = u(f(v31) - f(v30));
                                    v30 = u(f(v53) * f(v24) + f(v30));
                                    v24 = u(f(v47) * f(v32) + f(v30));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                v26 = 0x3c8ef921u;
                                v25 = u(f(0x3c8ef921u) * f(v23));
                                v23 = u(f(v26) * f(v23) + f(0x3fc90fdbu));
                                v23 = u(f(0x3e22f983u) * f(v23));
                                v23 = u(frac(f(v23)));
                                v15 = u(f(v26) * f(v24) + f(0x3fc90fdbu));
                                v24 = u(f(0x3c8ef921u) * f(v24));
                                v24 = u(f(0x3e22f983u) * f(v24));
                                v27 = u(frac(f(v24)));
                                v24 = u(f(0x3c8ef921u) * f(v22));
                                v22 = u(f(v26) * f(v22) + f(0x3fc90fdbu));
                                v22 = u(f(0x3e22f983u) * f(v22));
                                v22 = u(frac(f(v22)));
                                v15 = u(f(0x3e22f983u) * f(v15));
                                v15 = u(frac(f(v15)));
                                v59 = u(sin(6.283185307 * f(v22)));
                                v56 = u(sin(6.283185307 * f(v23)));
                                v23 = u(f(0x3e22f983u) * f(v25));
                                v23 = u(frac(f(v23)));
                                v15 = u(sin(6.283185307 * f(v15)));
                                {
                                    uint b_at = (v45 * 256u + 196u) >> 2;
                                    v22 = PfxWord(description, uint(b_at + 0u));
                                }
                                v58 = u(sin(6.283185307 * f(v23)));
                                v23 = u(f(0x3e22f983u) * f(v24));
                                v23 = u(frac(f(v23)));
                                v60 = u(sin(6.283185307 * f(v23)));
                                v57 = u(sin(6.283185307 * f(v27)));
                                {
                                    uint b_at = (v41 * 64u + 32u) >> 2;
                                    v26 = PfxWord(particle, uint(b_at + 0u));
                                    v27 = PfxWord(particle, uint(b_at + 1u));
                                    v28 = PfxWord(particle, uint(b_at + 2u));
                                    v29 = PfxWord(particle, uint(b_at + 3u));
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
                                v62 = 0xffu & v22;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x5u != v62) ? 1u : 0u;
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
                                    uint c_out = exec_lo != 0u && (0x2u != v62) ? 1u : 0u;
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
                                        uint c_out = exec_lo != 0u && (0x3u != v62) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v49 = 0x0u;
                                        v50 = 0x0u;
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
                                            v22 = u(f(v26) * f(v26));
                                            v22 = u(f(v27) * f(v27) + f(v22));
                                            v22 = u(f(v28) * f(v28) + f(v22));
                                            v23 = u(1.0 / sqrt(f(v22)));
                                            v22 = u(f(v23) * f(v27));
                                        }
                                        vcc_lo = 0x3f7fff58u;
                                        {
                                            uint c_out = exec_lo != 0u && (!(f(v22) >=
                                                f(vcc_lo))) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!(exec_lo == 0u)) {
                                            if (exec_lo != 0u) {
                                                v49 = 0x3f800000u;
                                            }
                                            vcc_lo = 0xbf7fff58u;
                                            if (exec_lo != 0u) {
                                                v51 = 0x0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v22) <=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v24 = u(f(v23) * f(v28));
                                                    v22 = u(0.5 * f(v22) + 0.5);
                                                    v23 = u(-f(v26) * f(v23) + 0.0);
                                                    v30 = u(f(v24) * f(v24));
                                                    v51 = u(sqrt(f(v22)));
                                                    v22 = u(2.0 * f(v51));
                                                    v30 = u(f(v23) * f(v23) + f(v30));
                                                    v25 = u(sqrt(f(v30)));
                                                    v30 = u(1.0 / sqrt(f(v30)));
                                                    v22 = u(1.0 / f(v22));
                                                    v24 = u(f(v30) * f(v24));
                                                    v22 = u(f(v25) * f(v22));
                                                    v23 = u(f(v23) * f(v30));
                                                    v49 = u(f(v24) * f(v22));
                                                    v52 = u(f(v23) * f(v22));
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
                                        v22 = u(0.5 * f(v29));
                                        v22 = u(f(0x3e22f983u) * f(v22));
                                        v23 = u(frac(abs(f(v22))));
                                        v22 = u(frac(f(v22)));
                                        v22 = u(sin(6.283185307 * f(v22)));
                                        v49 = u(f(v26) * f(v22));
                                        v50 = u(f(v27) * f(v22));
                                        v51 = u(cos(6.283185307 * f(v23)));
                                        v23 = u(-f(v26) * f(v26) + 1.0);
                                        v23 = u(f(v27) * -f(v27) + f(v23));
                                        v23 = u(sqrt(f(v23)));
                                        v52 = u(f(v22) * f(v23));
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
                                    v23 = u(f(0x3c0efa35u) * f(v27));
                                    v23 = u(f(0x3e22f983u) * f(v23));
                                    v23 = u(frac(f(v23)));
                                    v24 = u(sin(6.283185307 * f(v23)));
                                    v23 = 0x3c0efa35u;
                                    v25 = u(f(v23) * f(v27) + f(0x3fc90fdbu));
                                    v30 = u(f(v23) * f(v26) + f(0x3fc90fdbu));
                                    v22 = u(f(0x3c0efa35u) * f(v26));
                                    v25 = u(f(0x3e22f983u) * f(v25));
                                    v30 = u(f(0x3e22f983u) * f(v30));
                                    v23 = u(f(v23) * f(v28) + f(0x3fc90fdbu));
                                    v22 = u(f(0x3e22f983u) * f(v22));
                                    v25 = u(frac(f(v25)));
                                    v31 = u(frac(f(v30)));
                                    v23 = u(f(0x3e22f983u) * f(v23));
                                    v22 = u(frac(f(v22)));
                                    v30 = u(sin(6.283185307 * f(v25)));
                                    v31 = u(sin(6.283185307 * f(v31)));
                                    v23 = u(frac(f(v23)));
                                    v22 = u(sin(6.283185307 * f(v22)));
                                    v23 = u(sin(6.283185307 * f(v23)));
                                    v25 = u(f(v30) * f(v22));
                                    v30 = u(f(v30) * f(v31));
                                    v31 = u(f(v24) * f(v31));
                                    v49 = u(f(v23) * f(v30));
                                    v22 = u(f(v24) * f(v22));
                                    v24 = u(f(0x3c0efa35u) * f(v28));
                                    v24 = u(f(0x3e22f983u) * f(v24));
                                    v24 = u(frac(f(v24)));
                                    v24 = u(sin(6.283185307 * f(v24)));
                                    v50 = u(f(v23) * f(v25));
                                    v52 = u(f(v23) * f(v31));
                                    v51 = u(f(v24) * f(v30));
                                    v49 = u(f(v22) * f(v24) + f(v49));
                                    v50 = u(f(v31) * f(v24) + f(v50));
                                    v52 = u(f(v25) * f(v24) + f(v52));
                                    v51 = u(f(v22) * f(v23) + f(v51));
                                }
                            }
                            exec_lo = s0;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v41 * 64u) >> 2;
                                    v22 = PfxWord(particle, uint(b_at + 0u));
                                    v23 = PfxWord(particle, uint(b_at + 1u));
                                    v24 = PfxWord(particle, uint(b_at + 2u));
                                    v25 = PfxWord(particle, uint(b_at + 3u));
                                }
                                {
                                    uint b_at = (v48 * 560u + 544u) >> 2;
                                    v53 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v45 * 256u + 72u) >> 2;
                                    v61 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v44 * 128u + 16u) >> 2;
                                    v30 = PfxWord(emitter, uint(b_at + 0u));
                                    v31 = PfxWord(emitter, uint(b_at + 1u));
                                    v32 = PfxWord(emitter, uint(b_at + 2u));
                                    v33 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v8 = u(f(v8) * f(v25));
                                v54 = u(f(v8) * f(v38));
                                v8 = u(f(v25) * f(v39));
                                v38 = u(f(v8) * f(v9));
                                v8 = u(f(v25) * f(v40));
                                v8 = u(f(v8) * f(v10));
                                v10 = u(f(v49) * f(v38));
                                v9 = u(f(v50) * f(v8));
                                v10 = u(f(v54) * -f(v50) + f(v10));
                                v39 = u(f(v52) * f(v54));
                                v10 = u(f(v8) * f(v51) + f(v10));
                                v9 = u(f(v38) * -f(v52) + f(v9));
                                v63 = u(-f(v49) * f(v8) + f(v39));
                                v9 = u(f(v54) * f(v51) + f(v9));
                                v63 = u(f(v38) * f(v51) + f(v63));
                                v55 = u(-f(v52) * f(v63));
                                v40 = u(f(v49) * f(v54));
                                v39 = u(f(v50) * f(v10) + f(v55));
                                v54 = u(f(v50) * f(v38) + f(v40));
                                v38 = u(-f(v49) * f(v10));
                                v38 = u(f(v9) * f(v52) + f(v38));
                                v38 = u(f(v63) * f(v51) + f(v38));
                                v39 = u(f(v9) * f(v51) + f(v39));
                                v9 = u(-f(v50) * f(v9));
                                v9 = u(f(v63) * f(v49) + f(v9));
                                v54 = u(f(v8) * f(v52) + f(v54));
                                v9 = u(f(v10) * f(v51) + f(v9));
                                v10 = u(f(v54) * f(v49) + f(v39));
                                v8 = u(f(v54) * f(v50) + f(v38));
                                v38 = 0x8u & v53;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v38) ? 1u : 0u;
                                s44 = c_out;
                                s45 = 0u;
                            }
                            if (exec_lo != 0u) {
                                v9 = u(f(v52) * f(v54) + f(v9));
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
                                    uint c_out = exec_lo != 0u && (0x1u == v61) ? 1u : 0u;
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
                                        v38 = u(f(v30) * f(v23));
                                        v39 = u(f(v24) * f(v31));
                                        v38 = u(f(v31) * -f(v22) + f(v38));
                                        v38 = u(f(v33) * f(v24) + f(v38));
                                        v39 = u(f(v32) * -f(v23) + f(v39));
                                        v39 = u(f(v33) * f(v22) + f(v39));
                                        v50 = u(f(v30) * f(v22));
                                        v22 = u(f(v22) * f(v32));
                                        v22 = u(f(v24) * -f(v30) + f(v22));
                                        v22 = u(f(v33) * f(v23) + f(v22));
                                        v49 = u(-f(v32) * f(v22));
                                        v40 = u(f(v31) * f(v38) + f(v49));
                                        v50 = u(f(v31) * f(v23) + f(v50));
                                        v23 = u(-f(v31) * f(v39));
                                        v23 = u(f(v22) * f(v30) + f(v23));
                                        v40 = u(f(v39) * f(v33) + f(v40));
                                        v50 = u(f(v32) * f(v24) + f(v50));
                                        v24 = u(-f(v30) * f(v38));
                                        v24 = u(f(v39) * f(v32) + f(v24));
                                        v24 = u(f(v22) * f(v33) + f(v24));
                                        v39 = u(f(v50) * f(v31) + f(v24));
                                        v24 = u(f(v33) * f(v38) + f(v23));
                                        v40 = u(f(v50) * f(v30) + f(v40));
                                        v24 = u(f(v32) * f(v50) + f(v24));
                                        v22 = u(f(v37) * f(v40) + f(v34));
                                        v23 = u(f(v37) * f(v39) + f(v35));
                                        v24 = u(f(v37) * f(v24) + f(v36));
                                        v25 = u(f(v25) * f(v37));
                                    }
                                }
                                exec_lo = vcc_lo;
                                s32 = PfxWord(draw_block, uint(0));
                                s33 = PfxWord(draw_block, uint(1));
                                s34 = PfxWord(draw_block, uint(2));
                                s35 = PfxWord(draw_block, uint(3));
                                s36 = PfxWord(draw_block, uint(4));
                                s37 = PfxWord(draw_block, uint(5));
                                s38 = PfxWord(draw_block, uint(6));
                                s39 = PfxWord(draw_block, uint(7));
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
                                s8 = PfxWord(draw_block, uint(8));
                                s9 = PfxWord(draw_block, uint(9));
                                s10 = PfxWord(draw_block, uint(10));
                                s11 = PfxWord(draw_block, uint(11));
                                if (exec_lo != 0u) {
                                    v10 = u(f(s35) + f(v10));
                                    v8 = u(f(s39) + f(v8));
                                    v10 = u(f(s32) * f(v22) + f(v10));
                                    v38 = u(f(s33) * f(v23) + f(v10));
                                    v9 = u(f(s11) + f(v9));
                                    v8 = u(f(s36) * f(v22) + f(v8));
                                    v39 = u(f(s37) * f(v23) + f(v8));
                                    v8 = s27;
                                    v38 = u(f(s34) * f(v24) + f(v38));
                                    v9 = u(f(s8) * f(v22) + f(v9));
                                    v10 = s19;
                                    v22 = s23;
                                    v8 = u(f(s24) * f(v38) + f(v8));
                                    v39 = u(f(s38) * f(v24) + f(v39));
                                    v9 = u(f(s9) * f(v23) + f(v9));
                                    v23 = s31;
                                    v24 = u(f(s10) * f(v24) + f(v9));
                                    v9 = u(1.0 / f(s2));
                                    v8 = u(f(s25) * f(v39) + f(v8));
                                    v10 = u(f(s16) * f(v38) + f(v10));
                                    v22 = u(f(s20) * f(v38) + f(v22));
                                    v23 = u(f(s28) * f(v38) + f(v23));
                                    v49 = u(f(s26) * f(v24) + f(v8));
                                    v9 = u(-f(s6) * f(v9));
                                    v40 = u(f(s17) * f(v39) + f(v10));
                                    v50 = u(f(s21) * f(v39) + f(v22));
                                    v51 = u(f(s29) * f(v39) + f(v23));
                                    v49 = u(2.0 * f(v9) + f(v49));
                                    v40 = u(f(s18) * f(v24) + f(v40));
                                    v50 = u(f(s22) * f(v24) + f(v50));
                                    v51 = u(f(s30) * f(v24) + f(v51));
                                }
                            }
                            {
                                uint m_out = ((s46 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v38 = u(f(v59) * f(v9));
                                    v39 = u(f(v59) * f(v8));
                                    v38 = u(f(v8) * -f(v60) + f(v38));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v61) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v39 = u(f(v9) * f(v60) + f(v39));
                                    v9 = u(f(v56) * f(v10));
                                    v9 = u(f(v58) * -f(v38) + f(v9));
                                    v22 = u(f(v15) * f(v9) + f(v22));
                                    v23 = u(f(v39) * f(v15) + f(v23));
                                    v24 = u(f(v56) * f(v38) + f(v24));
                                    v9 = u(-f(v9) * f(v57) + f(v23));
                                    v8 = u(f(v58) * f(v10) + f(v24));
                                    v10 = u(f(v57) * f(v39) + f(v22));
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
                                        v22 = u(f(v30) * f(v9));
                                        v23 = u(f(v31) * f(v8));
                                        v22 = u(f(v10) * -f(v31) + f(v22));
                                        v23 = u(f(v9) * -f(v32) + f(v23));
                                        v22 = u(f(v8) * f(v33) + f(v22));
                                        v23 = u(f(v10) * f(v33) + f(v23));
                                        v39 = u(f(v30) * f(v10));
                                        v10 = u(f(v32) * f(v10));
                                        v24 = u(-f(v30) * f(v8) + f(v10));
                                        v24 = u(f(v9) * f(v33) + f(v24));
                                        v10 = u(-f(v32) * f(v24));
                                        v38 = u(-f(v30) * f(v22));
                                        v10 = u(f(v22) * f(v31) + f(v10));
                                        v39 = u(f(v9) * f(v31) + f(v39));
                                        v9 = u(f(v32) * f(v23) + f(v38));
                                        v10 = u(f(v23) * f(v33) + f(v10));
                                        v23 = u(-f(v31) * f(v23));
                                        v39 = u(f(v8) * f(v32) + f(v39));
                                        v8 = u(f(v30) * f(v24) + f(v23));
                                        v9 = u(f(v24) * f(v33) + f(v9));
                                        v8 = u(f(v22) * f(v33) + f(v8));
                                        v10 = u(f(v39) * f(v30) + f(v10));
                                        v9 = u(f(v31) * f(v39) + f(v9));
                                        v8 = u(f(v32) * f(v39) + f(v8));
                                        v10 = u(f(v37) * f(v10) + f(v34));
                                        v9 = u(f(v37) * f(v9) + f(v35));
                                        v8 = u(f(v37) * f(v8) + f(v36));
                                        v25 = u(f(v25) * f(v37));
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
                                s8 = PfxWord(draw_block, uint(8));
                                s9 = PfxWord(draw_block, uint(9));
                                s10 = PfxWord(draw_block, uint(10));
                                s11 = PfxWord(draw_block, uint(11));
                                if (exec_lo != 0u) {
                                    v22 = s35;
                                    v22 = u(f(s32) * f(v10) + f(v22));
                                    v38 = u(f(s33) * f(v9) + f(v22));
                                    v22 = s39;
                                    v22 = u(f(s36) * f(v10) + f(v22));
                                    v24 = s11;
                                    v39 = u(f(s37) * f(v9) + f(v22));
                                    v22 = s23;
                                    v23 = s19;
                                    v38 = u(f(s34) * f(v8) + f(v38));
                                    v24 = u(f(s8) * f(v10) + f(v24));
                                    v10 = s27;
                                    v23 = u(f(s16) * f(v38) + f(v23));
                                    v39 = u(f(s38) * f(v8) + f(v39));
                                    v24 = u(f(s9) * f(v9) + f(v24));
                                    v9 = u(f(s20) * f(v38) + f(v22));
                                    v22 = s31;
                                    v10 = u(f(s24) * f(v38) + f(v10));
                                    v22 = u(f(s28) * f(v38) + f(v22));
                                    v49 = u(f(s25) * f(v39) + f(v10));
                                    v51 = u(f(s29) * f(v39) + f(v22));
                                    v23 = u(f(s17) * f(v39) + f(v23));
                                    v24 = u(f(s10) * f(v8) + f(v24));
                                    v9 = u(f(s21) * f(v39) + f(v9));
                                    v40 = u(f(s18) * f(v24) + f(v23));
                                    v50 = u(f(s22) * f(v24) + f(v9));
                                    v49 = u(f(s26) * f(v24) + f(v49));
                                    v51 = u(f(s30) * f(v24) + f(v51));
                                }
                                vcc_lo = vcc_lo;
                                vcc_hi = vcc_hi;
                                if (!((vcc_lo & 1u) == 0u)) {
                                    if (exec_lo != 0u) {
                                        v8 = u(1.0 / f(s2));
                                        v8 = u(-f(s6) * f(v8));
                                        v49 = u(2.0 * f(v8) + f(v49));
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
                                        v8 = s3;
                                        v9 = s7;
                                        v10 = s11;
                                        v8 = u(f(s0) * f(v40) + f(v8));
                                        v9 = u(f(s4) * f(v40) + f(v9));
                                        v10 = u(f(s8) * f(v40) + f(v10));
                                        v38 = u(f(s1) * f(v50) + f(v8));
                                        v39 = u(f(s5) * f(v50) + f(v9));
                                        v24 = u(f(s9) * f(v50) + f(v10));
                                        v38 = u(f(s2) * f(v49) + f(v38));
                                        v39 = u(f(s6) * f(v49) + f(v39));
                                        v24 = u(f(s10) * f(v49) + f(v24));
                                    }
                                }
                            }
                            exec_lo = s46;
                            if (exec_lo != 0u) {
                                v10 = u(2.0 * f(v12) + -1.0);
                                v9 = u(2.0 * f(v13) + -1.0);
                                v8 = u(2.0 * f(v14) + -1.0);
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
                                        uint c_out = exec_lo != 0u && (0x2u != v62) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v62) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v53 = 0x0u;
                                            v12 = 0x0u;
                                            v55 = 0x0u;
                                            v54 = 0x3f800000u;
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
                                                v23 = u(f(v26) * f(v26));
                                                v23 = u(f(v27) * f(v27) + f(v23));
                                                v23 = u(f(v28) * f(v28) + f(v23));
                                                v23 = u(1.0 / sqrt(f(v23)));
                                                v34 = u(f(v23) * f(v27));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v34) >=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v53 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v54 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v34) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v13 = u(0.5 * f(v34) + 0.5);
                                                        v54 = u(sqrt(f(v13)));
                                                        v22 = u(2.0 * f(v54));
                                                        v14 = u(-f(v26) * f(v23) + 0.0);
                                                        v34 = u(1.0 / f(v22));
                                                        v22 = u(f(v23) * f(v28));
                                                        v13 = u(f(v22) * f(v22));
                                                        v13 = u(f(v14) * f(v14) + f(v13));
                                                        v23 = u(sqrt(f(v13)));
                                                        v23 = u(f(v23) * f(v34));
                                                        v34 = u(1.0 / sqrt(f(v13)));
                                                        v22 = u(f(v34) * f(v22));
                                                        v34 = u(f(v14) * f(v34));
                                                        v53 = u(f(v22) * f(v23));
                                                        v55 = u(f(v34) * f(v23));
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
                                            v12 = u(0.5 * f(v29));
                                            v12 = u(f(0x3e22f983u) * f(v12));
                                            v22 = u(-f(v26) * f(v26) + 1.0);
                                            v22 = u(f(v27) * -f(v27) + f(v22));
                                            v22 = u(sqrt(f(v22)));
                                            v13 = u(frac(abs(f(v12))));
                                            v12 = u(frac(f(v12)));
                                            v12 = u(sin(6.283185307 * f(v12)));
                                            v53 = u(f(v26) * f(v12));
                                            v55 = u(f(v12) * f(v22));
                                            v12 = u(f(v27) * f(v12));
                                            v54 = u(cos(6.283185307 * f(v13)));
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
                                        v13 = u(f(0x3c0efa35u) * f(v27));
                                        v13 = u(f(0x3e22f983u) * f(v13));
                                        v12 = u(f(0x3c0efa35u) * f(v26));
                                        v13 = u(frac(f(v13)));
                                        v12 = u(f(0x3e22f983u) * f(v12));
                                        v12 = u(frac(f(v12)));
                                        v12 = u(sin(6.283185307 * f(v12)));
                                        v14 = u(sin(6.283185307 * f(v13)));
                                        v13 = 0x3c0efa35u;
                                        v22 = u(f(v13) * f(v27) + f(0x3fc90fdbu));
                                        v23 = u(f(v13) * f(v26) + f(0x3fc90fdbu));
                                        v22 = u(f(0x3e22f983u) * f(v22));
                                        v23 = u(f(0x3e22f983u) * f(v23));
                                        v13 = u(f(v13) * f(v28) + f(0x3fc90fdbu));
                                        v22 = u(frac(f(v22)));
                                        v34 = u(frac(f(v23)));
                                        v13 = u(f(0x3e22f983u) * f(v13));
                                        v23 = u(sin(6.283185307 * f(v22)));
                                        v34 = u(sin(6.283185307 * f(v34)));
                                        v13 = u(frac(f(v13)));
                                        v13 = u(sin(6.283185307 * f(v13)));
                                        v22 = u(f(v23) * f(v12));
                                        v23 = u(f(v23) * f(v34));
                                        v35 = u(f(v14) * f(v34));
                                        v53 = u(f(v13) * f(v23));
                                        v34 = u(f(v14) * f(v12));
                                        v12 = u(f(0x3c0efa35u) * f(v28));
                                        v12 = u(f(0x3e22f983u) * f(v12));
                                        v12 = u(frac(f(v12)));
                                        v14 = u(sin(6.283185307 * f(v12)));
                                        v12 = u(f(v13) * f(v22));
                                        v55 = u(f(v13) * f(v35));
                                        v54 = u(f(v14) * f(v23));
                                        v53 = u(f(v34) * f(v14) + f(v53));
                                        v12 = u(f(v35) * f(v14) + f(v12));
                                        v55 = u(f(v22) * f(v14) + f(v55));
                                        v54 = u(f(v34) * f(v13) + f(v54));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v23 = u(f(v53) * f(v9));
                                    v34 = u(f(v12) * f(v8));
                                    v23 = u(f(v10) * -f(v12) + f(v23));
                                    v34 = u(f(v9) * -f(v55) + f(v34));
                                    v23 = u(f(v8) * f(v54) + f(v23));
                                    v34 = u(f(v10) * f(v54) + f(v34));
                                    v35 = u(f(v53) * f(v10));
                                    v10 = u(f(v55) * f(v10));
                                    v10 = u(f(v8) * -f(v53) + f(v10));
                                    v10 = u(f(v9) * f(v54) + f(v10));
                                    v36 = u(-f(v53) * f(v23));
                                    v37 = u(f(v12) * f(v9) + f(v35));
                                    v9 = u(-f(v12) * f(v34));
                                    v36 = u(f(v34) * f(v55) + f(v36));
                                    v9 = u(f(v10) * f(v53) + f(v9));
                                    v37 = u(f(v8) * f(v55) + f(v37));
                                    v36 = u(f(v10) * f(v54) + f(v36));
                                    v10 = u(-f(v55) * f(v10));
                                    v10 = u(f(v23) * f(v12) + f(v10));
                                    v52 = u(f(v54) * f(v34) + f(v10));
                                    v54 = u(f(v54) * f(v23) + f(v9));
                                    v52 = u(f(v53) * f(v37) + f(v52));
                                    v53 = u(f(v37) * f(v12) + f(v36));
                                    v54 = u(f(v55) * f(v37) + f(v54));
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
                                        uint c_out = exec_lo != 0u && (0x2u != v62) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v62) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v53 = 0x0u;
                                            v12 = 0x0u;
                                            v52 = 0x0u;
                                            v54 = 0x3f800000u;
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
                                                v23 = u(f(v26) * f(v26));
                                                v23 = u(f(v27) * f(v27) + f(v23));
                                                v23 = u(f(v28) * f(v28) + f(v23));
                                                v23 = u(1.0 / sqrt(f(v23)));
                                                v34 = u(f(v23) * f(v27));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v34) >=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v53 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v54 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v34) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v13 = u(0.5 * f(v34) + 0.5);
                                                        v54 = u(sqrt(f(v13)));
                                                        v22 = u(2.0 * f(v54));
                                                        v14 = u(-f(v26) * f(v23) + 0.0);
                                                        v34 = u(1.0 / f(v22));
                                                        v22 = u(f(v23) * f(v28));
                                                        v13 = u(f(v22) * f(v22));
                                                        v13 = u(f(v14) * f(v14) + f(v13));
                                                        v23 = u(sqrt(f(v13)));
                                                        v23 = u(f(v23) * f(v34));
                                                        v34 = u(1.0 / sqrt(f(v13)));
                                                        v22 = u(f(v34) * f(v22));
                                                        v34 = u(f(v14) * f(v34));
                                                        v53 = u(f(v22) * f(v23));
                                                        v52 = u(f(v34) * f(v23));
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
                                            v12 = u(0.5 * f(v29));
                                            v12 = u(f(0x3e22f983u) * f(v12));
                                            v22 = u(-f(v26) * f(v26) + 1.0);
                                            v22 = u(f(v27) * -f(v27) + f(v22));
                                            v22 = u(sqrt(f(v22)));
                                            v13 = u(frac(abs(f(v12))));
                                            v12 = u(frac(f(v12)));
                                            v12 = u(sin(6.283185307 * f(v12)));
                                            v53 = u(f(v26) * f(v12));
                                            v52 = u(f(v12) * f(v22));
                                            v12 = u(f(v27) * f(v12));
                                            v54 = u(cos(6.283185307 * f(v13)));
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
                                        v13 = u(f(0x3c0efa35u) * f(v27));
                                        v13 = u(f(0x3e22f983u) * f(v13));
                                        v12 = u(f(0x3c0efa35u) * f(v26));
                                        v13 = u(frac(f(v13)));
                                        v12 = u(f(0x3e22f983u) * f(v12));
                                        v12 = u(frac(f(v12)));
                                        v12 = u(sin(6.283185307 * f(v12)));
                                        v14 = u(sin(6.283185307 * f(v13)));
                                        v13 = 0x3c0efa35u;
                                        v22 = u(f(v13) * f(v27) + f(0x3fc90fdbu));
                                        v23 = u(f(v13) * f(v26) + f(0x3fc90fdbu));
                                        v22 = u(f(0x3e22f983u) * f(v22));
                                        v23 = u(f(0x3e22f983u) * f(v23));
                                        v13 = u(f(v13) * f(v28) + f(0x3fc90fdbu));
                                        v22 = u(frac(f(v22)));
                                        v34 = u(frac(f(v23)));
                                        v13 = u(f(0x3e22f983u) * f(v13));
                                        v23 = u(sin(6.283185307 * f(v22)));
                                        v34 = u(sin(6.283185307 * f(v34)));
                                        v13 = u(frac(f(v13)));
                                        v13 = u(sin(6.283185307 * f(v13)));
                                        v22 = u(f(v23) * f(v12));
                                        v23 = u(f(v23) * f(v34));
                                        v35 = u(f(v14) * f(v34));
                                        v53 = u(f(v13) * f(v23));
                                        v34 = u(f(v14) * f(v12));
                                        v12 = u(f(0x3c0efa35u) * f(v28));
                                        v12 = u(f(0x3e22f983u) * f(v12));
                                        v12 = u(frac(f(v12)));
                                        v14 = u(sin(6.283185307 * f(v12)));
                                        v12 = u(f(v13) * f(v22));
                                        v52 = u(f(v13) * f(v35));
                                        v54 = u(f(v14) * f(v23));
                                        v53 = u(f(v34) * f(v14) + f(v53));
                                        v12 = u(f(v35) * f(v14) + f(v12));
                                        v52 = u(f(v22) * f(v14) + f(v52));
                                        v54 = u(f(v34) * f(v13) + f(v54));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v23 = u(f(v12) * f(v8));
                                    v34 = u(f(v53) * f(v9));
                                    v23 = u(f(v9) * -f(v52) + f(v23));
                                    v23 = u(f(v10) * f(v54) + f(v23));
                                    v34 = u(f(v10) * -f(v12) + f(v34));
                                    v35 = u(-f(v12) * f(v23));
                                    v37 = u(f(v53) * f(v10));
                                    v10 = u(f(v52) * f(v10));
                                    v10 = u(f(v8) * -f(v53) + f(v10));
                                    v34 = u(f(v8) * f(v54) + f(v34));
                                    v10 = u(f(v9) * f(v54) + f(v10));
                                    v36 = u(-f(v53) * f(v34));
                                    v35 = u(f(v10) * f(v53) + f(v35));
                                    v37 = u(f(v9) * f(v12) + f(v37));
                                    v9 = u(-f(v52) * f(v10));
                                    v35 = u(f(v34) * f(v54) + f(v35));
                                    v37 = u(f(v8) * f(v52) + f(v37));
                                    v8 = u(f(v52) * f(v23) + f(v36));
                                    v9 = u(f(v34) * f(v12) + f(v9));
                                    v35 = u(f(v52) * f(v37) + f(v35));
                                    v8 = u(f(v10) * f(v54) + f(v8));
                                    v9 = u(f(v23) * f(v54) + f(v9));
                                    v13 = u(f(v59) * f(v35));
                                    v8 = u(f(v12) * f(v37) + f(v8));
                                    v12 = u(f(v37) * f(v53) + f(v9));
                                    v9 = u(f(v56) * f(v12));
                                    v14 = u(f(v59) * f(v8));
                                    v13 = u(f(v8) * -f(v60) + f(v13));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v61) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v9 = u(f(v58) * -f(v13) + f(v9));
                                    v14 = u(f(v35) * f(v60) + f(v14));
                                    v23 = u(f(v9) * f(v15));
                                    v35 = u(f(v15) * f(v14));
                                    v8 = u(f(v13) * f(v56));
                                    v23 = u(f(v14) * f(v57) + f(v23));
                                    v35 = u(f(v57) * -f(v9) + f(v35));
                                    v8 = u(f(v12) * f(v58) + f(v8));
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
                                        v10 = u(f(v23) * f(v32));
                                        v13 = u(f(v30) * f(v35));
                                        v14 = u(f(v8) * f(v31));
                                        v12 = u(-f(v23) * f(v31) + f(v13));
                                        v10 = u(f(v8) * -f(v30) + f(v10));
                                        v14 = u(f(v32) * -f(v35) + f(v14));
                                        v13 = u(f(v23) * f(v33) + f(v14));
                                        v10 = u(f(v33) * f(v35) + f(v10));
                                        v12 = u(f(v33) * f(v8) + f(v12));
                                        v14 = u(f(v30) * f(v23));
                                        v23 = u(-f(v32) * f(v10));
                                        v22 = u(-f(v30) * f(v12));
                                        v34 = u(f(v35) * f(v31) + f(v14));
                                        v23 = u(f(v12) * f(v31) + f(v23));
                                        v22 = u(f(v13) * f(v32) + f(v22));
                                        v23 = u(f(v13) * f(v33) + f(v23));
                                        v13 = u(-f(v31) * f(v13));
                                        v13 = u(f(v10) * f(v30) + f(v13));
                                        v34 = u(f(v32) * f(v8) + f(v34));
                                        v22 = u(f(v10) * f(v33) + f(v22));
                                        v13 = u(f(v12) * f(v33) + f(v13));
                                        v35 = u(f(v34) * f(v31) + f(v22));
                                        v8 = u(f(v34) * f(v32) + f(v13));
                                        v23 = u(f(v34) * f(v30) + f(v23));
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
                                    v12 = u(f(s0) * f(v23));
                                    v13 = u(f(s4) * f(v23));
                                    v12 = u(f(s1) * f(v35) + f(v12));
                                    v22 = u(f(s5) * f(v35) + f(v13));
                                    v10 = u(f(s8) * f(v23));
                                    v12 = u(f(s2) * f(v8) + f(v12));
                                    v13 = u(f(v12) * f(v12));
                                    v22 = u(f(s6) * f(v8) + f(v22));
                                    v10 = u(f(s9) * f(v35) + f(v10));
                                    v9 = u(f(v22) * f(v22) + f(v13));
                                    v10 = u(f(s10) * f(v8) + f(v10));
                                    v9 = u(f(v10) * f(v10) + f(v9));
                                    v9 = u(1.0 / sqrt(f(v9)));
                                    v52 = u(f(v9) * f(v12));
                                    v53 = u(f(v9) * f(v22));
                                    v54 = u(f(v9) * f(v10));
                                }
                            }
                            exec_lo = s16;
                            if (exec_lo != 0u) {
                                v55 = v19;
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
                                        uint c_out = exec_lo != 0u && (0x2u != v62) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v62) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v10 = 0x0u;
                                            v8 = 0x0u;
                                            v22 = 0x0u;
                                            v23 = 0x3f800000u;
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
                                                v13 = u(f(v26) * f(v26));
                                                v13 = u(f(v27) * f(v27) + f(v13));
                                                v13 = u(f(v28) * f(v28) + f(v13));
                                                v14 = u(1.0 / sqrt(f(v13)));
                                                v13 = u(f(v14) * f(v27));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v13) >=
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
                                                    v23 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v13) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v12 = u(-f(v26) * f(v14) + 0.0);
                                                        v10 = u(f(v14) * f(v28));
                                                        v9 = u(f(v10) * f(v10));
                                                        v9 = u(f(v12) * f(v12) + f(v9));
                                                        v14 = u(1.0 / sqrt(f(v9)));
                                                        v9 = u(sqrt(f(v9)));
                                                        v10 = u(f(v14) * f(v10));
                                                        v14 = u(f(v12) * f(v14));
                                                        v12 = u(0.5 * f(v13) + 0.5);
                                                        v23 = u(sqrt(f(v12)));
                                                        v13 = u(2.0 * f(v23));
                                                        v13 = u(1.0 / f(v13));
                                                        v9 = u(f(v9) * f(v13));
                                                        v10 = u(f(v10) * f(v9));
                                                        v22 = u(f(v14) * f(v9));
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
                                            v8 = u(0.5 * f(v29));
                                            v9 = u(f(0x3e22f983u) * f(v8));
                                            v10 = u(-f(v26) * f(v26) + 1.0);
                                            v8 = u(frac(f(v9)));
                                            v10 = u(f(v27) * -f(v27) + f(v10));
                                            v8 = u(sin(6.283185307 * f(v8)));
                                            v13 = u(sqrt(f(v10)));
                                            v12 = u(frac(abs(f(v9))));
                                            v10 = u(f(v26) * f(v8));
                                            v22 = u(f(v8) * f(v13));
                                            v8 = u(f(v27) * f(v8));
                                            v23 = u(cos(6.283185307 * f(v12)));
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
                                        v9 = 0x3c0efa35u;
                                        v10 = u(f(v9) * f(v27) + f(0x3fc90fdbu));
                                        v10 = u(f(0x3e22f983u) * f(v10));
                                        v12 = u(frac(f(v10)));
                                        v8 = u(f(v9) * f(v26) + f(0x3fc90fdbu));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v9 = u(f(v9) * f(v28) + f(0x3fc90fdbu));
                                        v10 = u(frac(f(v8)));
                                        v8 = u(sin(6.283185307 * f(v12)));
                                        v12 = u(f(0x3c0efa35u) * f(v26));
                                        v13 = u(f(0x3e22f983u) * f(v12));
                                        v12 = u(f(0x3e22f983u) * f(v9));
                                        v9 = u(frac(f(v13)));
                                        v13 = u(f(0x3c0efa35u) * f(v27));
                                        v13 = u(f(0x3e22f983u) * f(v13));
                                        v13 = u(frac(f(v13)));
                                        v10 = u(sin(6.283185307 * f(v10)));
                                        v12 = u(frac(f(v12)));
                                        v14 = u(sin(6.283185307 * f(v13)));
                                        v13 = u(sin(6.283185307 * f(v9)));
                                        v12 = u(sin(6.283185307 * f(v12)));
                                        v9 = u(f(v8) * f(v13));
                                        v13 = u(f(v14) * f(v13));
                                        v14 = u(f(v14) * f(v10));
                                        v10 = u(f(v8) * f(v10));
                                        v8 = u(f(0x3c0efa35u) * f(v28));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v8 = u(frac(f(v8)));
                                        v19 = u(sin(6.283185307 * f(v8)));
                                        v8 = u(f(v12) * f(v9));
                                        v22 = u(f(v12) * f(v14));
                                        v23 = u(f(v19) * f(v10));
                                        v10 = u(f(v12) * f(v10));
                                        v10 = u(f(v13) * f(v19) + f(v10));
                                        v8 = u(f(v14) * f(v19) + f(v8));
                                        v22 = u(f(v9) * f(v19) + f(v22));
                                        v23 = u(f(v13) * f(v12) + f(v23));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v15 = u(f(v16) * f(v22));
                                    v13 = u(f(v10) * f(v17));
                                    v14 = u(f(v8) * f(v18));
                                    v15 = u(f(v18) * -f(v10) + f(v15));
                                    v13 = u(f(v8) * -f(v16) + f(v13));
                                    v14 = u(f(v17) * -f(v22) + f(v14));
                                    v15 = u(f(v17) * f(v23) + f(v15));
                                    v13 = u(f(v18) * f(v23) + f(v13));
                                    v14 = u(f(v23) * f(v16) + f(v14));
                                    v19 = u(f(v16) * f(v10));
                                    v19 = u(f(v17) * f(v8) + f(v19));
                                    v17 = u(-f(v10) * f(v13));
                                    v17 = u(f(v14) * f(v22) + f(v17));
                                    v57 = u(f(v23) * f(v15) + f(v17));
                                    v19 = u(f(v18) * f(v22) + f(v19));
                                    v18 = u(-f(v22) * f(v15));
                                    v18 = u(f(v13) * f(v8) + f(v18));
                                    v56 = u(f(v23) * f(v14) + f(v18));
                                    v56 = u(f(v10) * f(v19) + f(v56));
                                    v57 = u(f(v8) * f(v19) + f(v57));
                                    v8 = u(-f(v8) * f(v14));
                                    v8 = u(f(v15) * f(v10) + f(v8));
                                    v58 = u(f(v23) * f(v13) + f(v8));
                                    v58 = u(f(v22) * f(v19) + f(v58));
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
                                        uint c_out = exec_lo != 0u && (0x2u != v62) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v62) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = 0x0u;
                                            v8 = 0x0u;
                                            v10 = 0x0u;
                                            v29 = 0x3f800000u;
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
                                                v13 = u(f(v26) * f(v26));
                                                v13 = u(f(v27) * f(v27) + f(v13));
                                                v13 = u(f(v28) * f(v28) + f(v13));
                                                v14 = u(1.0 / sqrt(f(v13)));
                                                v13 = u(f(v14) * f(v27));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v13) >=
                                                    f(vcc_lo))) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                                exec_lo = c_out;
                                            }
                                            if (!(exec_lo == 0u)) {
                                                if (exec_lo != 0u) {
                                                    v9 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v29 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v13) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v12 = u(-f(v26) * f(v14) + 0.0);
                                                        v10 = u(f(v14) * f(v28));
                                                        v9 = u(f(v10) * f(v10));
                                                        v9 = u(f(v12) * f(v12) + f(v9));
                                                        v14 = u(1.0 / sqrt(f(v9)));
                                                        v9 = u(sqrt(f(v9)));
                                                        v10 = u(f(v14) * f(v10));
                                                        v14 = u(f(v12) * f(v14));
                                                        v12 = u(0.5 * f(v13) + 0.5);
                                                        v29 = u(sqrt(f(v12)));
                                                        v13 = u(2.0 * f(v29));
                                                        v13 = u(1.0 / f(v13));
                                                        v13 = u(f(v9) * f(v13));
                                                        v9 = u(f(v10) * f(v13));
                                                        v10 = u(f(v14) * f(v13));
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
                                            v8 = u(0.5 * f(v29));
                                            v9 = u(f(0x3e22f983u) * f(v8));
                                            v10 = u(-f(v26) * f(v26) + 1.0);
                                            v8 = u(frac(f(v9)));
                                            v10 = u(f(v27) * -f(v27) + f(v10));
                                            v8 = u(sin(6.283185307 * f(v8)));
                                            v10 = u(sqrt(f(v10)));
                                            v12 = u(frac(abs(f(v9))));
                                            v9 = u(f(v26) * f(v8));
                                            v10 = u(f(v8) * f(v10));
                                            v8 = u(f(v27) * f(v8));
                                            v29 = u(cos(6.283185307 * f(v12)));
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
                                        v9 = 0x3c0efa35u;
                                        v10 = u(f(v9) * f(v27) + f(0x3fc90fdbu));
                                        v10 = u(f(0x3e22f983u) * f(v10));
                                        v12 = u(frac(f(v10)));
                                        v8 = u(f(v9) * f(v26) + f(0x3fc90fdbu));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v9 = u(f(v9) * f(v28) + f(0x3fc90fdbu));
                                        v10 = u(frac(f(v8)));
                                        v8 = u(sin(6.283185307 * f(v12)));
                                        v12 = u(f(0x3c0efa35u) * f(v26));
                                        v13 = u(f(0x3e22f983u) * f(v12));
                                        v12 = u(f(0x3e22f983u) * f(v9));
                                        v9 = u(frac(f(v13)));
                                        v13 = u(f(0x3c0efa35u) * f(v27));
                                        v13 = u(f(0x3e22f983u) * f(v13));
                                        v13 = u(frac(f(v13)));
                                        v10 = u(sin(6.283185307 * f(v10)));
                                        v12 = u(frac(f(v12)));
                                        v14 = u(sin(6.283185307 * f(v13)));
                                        v13 = u(sin(6.283185307 * f(v9)));
                                        v19 = u(f(v8) * f(v10));
                                        v12 = u(sin(6.283185307 * f(v12)));
                                        v9 = u(f(v8) * f(v13));
                                        v8 = u(f(0x3c0efa35u) * f(v28));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v8 = u(frac(f(v8)));
                                        v23 = u(sin(6.283185307 * f(v8)));
                                        v13 = u(f(v14) * f(v13));
                                        v14 = u(f(v14) * f(v10));
                                        v8 = u(f(v12) * f(v9));
                                        v10 = u(f(v12) * f(v14));
                                        v29 = u(f(v23) * f(v19));
                                        v8 = u(f(v14) * f(v23) + f(v8));
                                        v10 = u(f(v9) * f(v23) + f(v10));
                                        v9 = u(f(v12) * f(v19));
                                        v9 = u(f(v13) * f(v23) + f(v9));
                                        v29 = u(f(v13) * f(v12) + f(v29));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v13 = u(f(v8) * f(v18));
                                    v19 = u(f(v16) * f(v10));
                                    v14 = u(f(v9) * f(v17));
                                    v13 = u(f(v17) * -f(v10) + f(v13));
                                    v23 = u(-f(v9) * f(v18) + f(v19));
                                    v19 = u(-f(v16) * f(v8) + f(v14));
                                    v13 = u(f(v29) * f(v16) + f(v13));
                                    v16 = u(f(v16) * f(v9));
                                    v23 = u(f(v17) * f(v29) + f(v23));
                                    v19 = u(f(v18) * f(v29) + f(v19));
                                    v22 = u(-f(v9) * f(v19));
                                    v16 = u(f(v17) * f(v8) + f(v16));
                                    v17 = u(-f(v8) * f(v13));
                                    v17 = u(f(v23) * f(v9) + f(v17));
                                    v17 = u(f(v19) * f(v29) + f(v17));
                                    v16 = u(f(v18) * f(v10) + f(v16));
                                    v22 = u(f(v13) * f(v10) + f(v22));
                                    v17 = u(f(v10) * f(v16) + f(v17));
                                    v10 = u(-f(v10) * f(v23));
                                    v10 = u(f(v19) * f(v8) + f(v10));
                                    v18 = u(f(v29) * f(v13) + f(v10));
                                    v22 = u(f(v23) * f(v29) + f(v22));
                                    v10 = u(f(v59) * f(v17));
                                    v22 = u(f(v8) * f(v16) + f(v22));
                                    v18 = u(f(v9) * f(v16) + f(v18));
                                    v8 = u(f(v56) * f(v18));
                                    v9 = u(f(v59) * f(v22));
                                    v10 = u(f(v22) * -f(v60) + f(v10));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v61) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v8 = u(f(v58) * -f(v10) + f(v8));
                                    v9 = u(f(v17) * f(v60) + f(v9));
                                    v16 = u(f(v15) * f(v9));
                                    v19 = u(f(v10) * f(v56));
                                    v10 = u(f(v8) * f(v15));
                                    v10 = u(f(v9) * f(v57) + f(v10));
                                    v16 = u(f(v57) * -f(v8) + f(v16));
                                    v19 = u(f(v18) * f(v58) + f(v19));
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
                                        v15 = u(f(v10) * f(v32));
                                        v13 = u(f(v30) * f(v16));
                                        v14 = u(f(v19) * f(v31));
                                        v12 = u(-f(v10) * f(v31) + f(v13));
                                        v15 = u(f(v19) * -f(v30) + f(v15));
                                        v14 = u(f(v32) * -f(v16) + f(v14));
                                        v8 = u(f(v16) * f(v33) + f(v15));
                                        v13 = u(f(v10) * f(v33) + f(v14));
                                        v12 = u(f(v33) * f(v19) + f(v12));
                                        v15 = u(-f(v32) * f(v8));
                                        v17 = u(f(v30) * f(v10));
                                        v14 = u(-f(v30) * f(v12));
                                        v10 = u(-f(v31) * f(v13));
                                        v9 = u(f(v31) * f(v12) + f(v15));
                                        v15 = u(f(v30) * f(v8) + f(v10));
                                        v17 = u(f(v31) * f(v16) + f(v17));
                                        v14 = u(f(v13) * f(v32) + f(v14));
                                        v9 = u(f(v13) * f(v33) + f(v9));
                                        v17 = u(f(v32) * f(v19) + f(v17));
                                        v14 = u(f(v8) * f(v33) + f(v14));
                                        v15 = u(f(v12) * f(v33) + f(v15));
                                        v10 = u(f(v30) * f(v17) + f(v9));
                                        v16 = u(f(v17) * f(v31) + f(v14));
                                        v19 = u(f(v17) * f(v32) + f(v15));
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
                                    v12 = u(f(s0) * f(v10));
                                    v14 = u(f(s4) * f(v10));
                                    v12 = u(f(s1) * f(v16) + f(v12));
                                    v10 = u(f(s8) * f(v10));
                                    v12 = u(f(s2) * f(v19) + f(v12));
                                    v14 = u(f(s5) * f(v16) + f(v14));
                                    v13 = u(f(v12) * f(v12));
                                    v14 = u(f(s6) * f(v19) + f(v14));
                                    v10 = u(f(s9) * f(v16) + f(v10));
                                    v8 = u(f(v14) * f(v14) + f(v13));
                                    v10 = u(f(s10) * f(v19) + f(v10));
                                    v8 = u(f(v10) * f(v10) + f(v8));
                                    v9 = u(1.0 / sqrt(f(v8)));
                                    v56 = u(f(v9) * f(v12));
                                    v57 = u(f(v9) * f(v14));
                                    v58 = u(f(v9) * f(v10));
                                }
                            }
                            exec_lo = s16;
                            {
                                uint c_out = exec_lo != 0u && (0x1a8eu > 0xffffffffu - v11) ?
                                    1u : 0u;
                                if (exec_lo != 0u) v8 = 0x1a8eu + v11;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v8 = 0xc6395u ^ v8;
                                v8 = u(float(v8));
                                v9 = u(clamp(1.0 - f(v46), 0.0, 1.0));
                                v62 = u(log2(abs(f(v9))));
                                v61 = u(log2(abs(f(v46))));
                                v59 = u(f(0x3b800000u) * f(v8));
                                v8 = u(f(0x3ac01c14u) * f(v8));
                                v8 = u(frac(abs(f(v8))));
                                v60 = u(f(0x402a91b9u) * f(v8));
                                {
                                    uint b_at = (v48 * 560u + 464u) >> 2;
                                    v18 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v48 * 560u + 480u) >> 2;
                                    v16 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v48 * 560u + 176u) >> 2;
                                    v12 = PfxWord(material, uint(b_at + 0u));
                                    v13 = PfxWord(material, uint(b_at + 1u));
                                    v14 = PfxWord(material, uint(b_at + 2u));
                                    v15 = PfxWord(material, uint(b_at + 3u));
                                }
                                {
                                    uint b_at = (v48 * 560u + 192u) >> 2;
                                    v8 = PfxWord(material, uint(b_at + 0u));
                                    v9 = PfxWord(material, uint(b_at + 1u));
                                    v10 = PfxWord(material, uint(b_at + 2u));
                                    v11 = PfxWord(material, uint(b_at + 3u));
                                }
                                v17 = u(f(v61) * f(v18));
                                v17 = u(exp2(f(v17)));
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 <= f(v18)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v18 = u(f(v62) * -f(v18));
                                v18 = u(exp2(f(v18)));
                                v18 = u(1.0 - f(v18));
                                v17 = (vcc_lo & 1u) != 0u ? v17 : v18;
                                v18 = bfe_u(v16, 0x2u, 0x1u);
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u < v18) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v22 = (vcc_lo & 1u) != 0u ? v47 : v17;
                                v17 = bfe_u(v16, 0x6u, 0x2u);
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v17) ? 1u : 0u;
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
                                    uint c_out = exec_lo != 0u && (0.0 > f(v59)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v8 = (vcc_lo & 1u) != 0u ? (v60 ^ 0x80000000u) : v60;
                                    v8 = u(f(0x3ec01c14u) * f(v8));
                                    {
                                        uint b_at = (v48 * 560u + 400u) >> 2;
                                        v34 = PfxWord(material, uint(b_at + 0u));
                                        v35 = PfxWord(material, uint(b_at + 1u));
                                        v36 = PfxWord(material, uint(b_at + 2u));
                                        v37 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 272u) >> 2;
                                        v30 = PfxWord(material, uint(b_at + 0u));
                                        v31 = PfxWord(material, uint(b_at + 1u));
                                        v32 = PfxWord(material, uint(b_at + 2u));
                                        v33 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 336u) >> 2;
                                        v26 = PfxWord(material, uint(b_at + 0u));
                                        v27 = PfxWord(material, uint(b_at + 1u));
                                        v28 = PfxWord(material, uint(b_at + 2u));
                                        v29 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 208u) >> 2;
                                        v16 = PfxWord(material, uint(b_at + 0u));
                                        v17 = PfxWord(material, uint(b_at + 1u));
                                        v18 = PfxWord(material, uint(b_at + 2u));
                                        v19 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v12 = u(f(v34) - f(v30));
                                    v26 = u(f(v26) - f(v16));
                                    v27 = u(f(v27) - f(v17));
                                    v34 = u(f(v36) - f(v32));
                                    v28 = u(f(v28) - f(v18));
                                    v23 = u(f(v37) - f(v33));
                                    v12 = u(f(v12) * f(v8) + f(v30));
                                    v30 = u(f(v29) - f(v19));
                                    v29 = u(f(v35) - f(v31));
                                    v16 = u(f(v8) * f(v26) + f(v16));
                                    v31 = u(f(v8) * f(v29) + f(v31));
                                    v17 = u(f(v8) * f(v27) + f(v17));
                                    v32 = u(f(v8) * f(v34) + f(v32));
                                    v18 = u(f(v8) * f(v28) + f(v18));
                                    v33 = u(f(v8) * f(v23) + f(v33));
                                    v19 = u(f(v8) * f(v30) + f(v19));
                                    v34 = u(f(v22) * f(v12) + f(v16));
                                    v35 = u(f(v22) * f(v31) + f(v17));
                                    v27 = u(f(v22) * f(v32) + f(v18));
                                    v26 = u(f(v22) * f(v33) + f(v19));
                                }
                            }
                            {
                                uint m_out = ((s4 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v17 = bfe_u(v16, 0x1u, 0x1u);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x0u != v17) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v17 = bfe_u(v16, 0x8u, 0x8u);
                                    v16 = bfe_u(v16, 0x10u, 0x8u);
                                    v18 = 0x0u;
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
                                        uint c_out = exec_lo != 0u && (0.0 > f(v59)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v19 = v17 * v16;
                                        v18 = (vcc_lo & 1u) != 0u ? (v60 ^ 0x80000000u) : v60;
                                        v19 = u(float(v19));
                                        v18 = u(f(v19) * f(v18));
                                        v18 = u(f(0x3ec01c14u) * f(v18));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v12 = u(f(v12) + f(v18));
                                    v12 = u(f(v8) * f(v22) + f(v12));
                                    v8 = u(float(v17));
                                    v18 = u(1.0 / f(v8));
                                    v18 = u(f(0x4f800000u) * f(v18));
                                    v18 = cvt_u32(f(v18));
                                    v19 = mul_hi_u(v17, v18);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v19)) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v19 = v17 * v18;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v19 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v22 = 0x0u - v19;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v19 = (s0 & 1u) != 0u ? v19 : v22;
                                    v22 = mul_hi_u(v19, v18);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v22 > v18) ? 1u : 0u;
                                    if (exec_lo != 0u) v19 = v18 - v22;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v18 > 0xffffffffu - v22) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v18 = v18 + v22;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v18 = (s0 & 1u) != 0u ? v19 : v18;
                                    v12 = cvt_u32(f(v12));
                                    v22 = mul_hi_u(v18, v12);
                                    v18 = v22 * v17;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v18 > v12) ? 1u : 0u;
                                    if (exec_lo != 0u) v19 = v12 - v18;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v12 >= v18) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v18 = u(float(v16));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v19 >= v17) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v19 = u(1.0 / f(v18));
                                    v19 = u(f(0x4f800000u) * f(v19));
                                    v19 = cvt_u32(f(v19));
                                    v23 = mul_hi_u(v16, v19);
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v22, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v22 = 0x0u + v22 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v22, (s0 & 1u)) != 0u) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v22 = 0xffffffffu + v22 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v23)) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v23 = v16 * v19;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v23 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v26 = 0x0u - v23;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v23 = (s0 & 1u) != 0u ? v23 : v26;
                                    v26 = mul_hi_u(v23, v19);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v17)) ? 1u : 0u;
                                    s2 = c_out;
                                    s3 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v26 > v19) ? 1u : 0u;
                                    if (exec_lo != 0u) v23 = v19 - v26;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v19 > 0xffffffffu - v26) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v26 = v19 + v26;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v19 = (s2 & 1u) != 0u ? v22 : 0xffffffffu;
                                    v22 = (s0 & 1u) != 0u ? v23 : v26;
                                    v23 = mul_hi_u(v22, v19);
                                    v22 = v23 * v16;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v22 > v19) ? 1u : 0u;
                                    if (exec_lo != 0u) v26 = v19 - v22;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v26 >= v16) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v19 >= v22) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v16)) ? 1u : 0u;
                                    s2 = c_out;
                                    s3 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v22 = v19 * v17;
                                    v26 = u(1.0 / f(v18));
                                    v27 = u(1.0 / f(v8));
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v23, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v8 = 0x0u + v23 + (vcc_lo & 1u);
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
                                    v8 = (s2 & 1u) != 0u ? v8 : 0xffffffffu;
                                    v8 = v8 * v16;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 > v19) ? 1u : 0u;
                                    if (exec_lo != 0u) v8 = v19 - v8;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v22 > v12) ? 1u : 0u;
                                    if (exec_lo != 0u) v16 = v12 - v22;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v12 = u(float(v8));
                                    v16 = u(float(v16));
                                    v35 = u(f(v26) * f(v12));
                                    v34 = u(f(v27) * f(v16));
                                    v26 = u(f(v12) * f(v26) + f(v26));
                                    v27 = u(f(v16) * f(v27) + f(v27));
                                }
                            }
                            exec_lo = s4;
                            if (exec_lo != 0u) {
                                v16 = u(f(v27) - f(v34));
                                v19 = u(float(int(v20)));
                                v18 = u(float(int(v21)));
                                v36 = u(f(0x3a800000u) * f(v19));
                                v37 = u(f(0x3a800000u) * f(v18));
                                v17 = u(f(v26) - f(v35));
                                v34 = u(f(v36) * f(v16) + f(v34));
                                v35 = u(f(v37) * f(v17) + f(v35));
                                {
                                    uint b_at = (v48 * 560u + 468u) >> 2;
                                    v16 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v48 * 560u + 484u) >> 2;
                                    v8 = PfxWord(material, uint(b_at + 0u));
                                }
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 <= f(v16)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v12 = u(f(v61) * f(v16));
                                v16 = u(f(v62) * -f(v16));
                                v16 = u(exp2(f(v16)));
                                v16 = u(1.0 - f(v16));
                                v12 = u(exp2(f(v12)));
                                v12 = (vcc_lo & 1u) != 0u ? v12 : v16;
                                v16 = bfe_u(v8, 0x2u, 0x1u);
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u < v16) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v16 = bfe_u(v8, 0x6u, 0x2u);
                                v12 = (vcc_lo & 1u) != 0u ? v47 : v12;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v16) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                                exec_lo = c_out;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v59)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v8 = (vcc_lo & 1u) != 0u ? (v60 ^ 0x80000000u) : v60;
                                    v8 = u(f(0x3ec01c14u) * f(v8));
                                    {
                                        uint b_at = (v48 * 560u + 352u) >> 2;
                                        v20 = PfxWord(material, uint(b_at + 0u));
                                        v21 = PfxWord(material, uint(b_at + 1u));
                                        v22 = PfxWord(material, uint(b_at + 2u));
                                        v23 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 224u) >> 2;
                                        v16 = PfxWord(material, uint(b_at + 0u));
                                        v17 = PfxWord(material, uint(b_at + 1u));
                                        v18 = PfxWord(material, uint(b_at + 2u));
                                        v19 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 416u) >> 2;
                                        v30 = PfxWord(material, uint(b_at + 0u));
                                        v31 = PfxWord(material, uint(b_at + 1u));
                                        v32 = PfxWord(material, uint(b_at + 2u));
                                        v33 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 288u) >> 2;
                                        v26 = PfxWord(material, uint(b_at + 0u));
                                        v27 = PfxWord(material, uint(b_at + 1u));
                                        v28 = PfxWord(material, uint(b_at + 2u));
                                        v29 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v22 = u(f(v22) - f(v18));
                                    v18 = u(f(v8) * f(v22) + f(v18));
                                    v9 = u(f(v30) - f(v26));
                                    v13 = u(f(v20) - f(v16));
                                    v30 = u(f(v32) - f(v28));
                                    v20 = u(f(v33) - f(v29));
                                    v23 = u(f(v23) - f(v19));
                                    v9 = u(f(v9) * f(v8) + f(v26));
                                    v63 = u(f(v13) * f(v8) + f(v16));
                                    v16 = u(f(v31) - f(v27));
                                    v27 = u(f(v8) * f(v16) + f(v27));
                                    v28 = u(f(v8) * f(v30) + f(v28));
                                    v29 = u(f(v8) * f(v20) + f(v29));
                                    v19 = u(f(v8) * f(v23) + f(v19));
                                    v13 = u(f(v12) * f(v28) + f(v18));
                                    v18 = u(f(v21) - f(v17));
                                    v17 = u(f(v8) * f(v18) + f(v17));
                                    v64 = u(f(v12) * f(v27) + f(v17));
                                    v63 = u(f(v9) * f(v12) + f(v63));
                                    v19 = u(f(v29) * f(v12) + f(v19));
                                }
                            }
                            {
                                uint m_out = ((s4 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v16 = bfe_u(v8, 0x1u, 0x1u);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x0u != v16) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v16 = bfe_u(v8, 0x8u, 0x8u);
                                    v8 = bfe_u(v8, 0x10u, 0x8u);
                                    v17 = 0x0u;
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
                                        uint c_out = exec_lo != 0u && (0.0 > f(v59)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v18 = v16 * v8;
                                        v17 = (vcc_lo & 1u) != 0u ? (v60 ^ 0x80000000u) : v60;
                                        v18 = u(float(v18));
                                        v17 = u(f(v18) * f(v17));
                                        v17 = u(f(0x3ec01c14u) * f(v17));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v13 = u(f(v13) + f(v17));
                                    v13 = u(f(v9) * f(v12) + f(v13));
                                    v12 = u(float(v16));
                                    v9 = cvt_u32(f(v13));
                                    v13 = u(1.0 / f(v12));
                                    v13 = u(f(0x4f800000u) * f(v13));
                                    v13 = cvt_u32(f(v13));
                                    v17 = mul_hi_u(v16, v13);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v17)) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v17 = v16 * v13;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v17 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v18 = 0x0u - v17;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v17 = (s0 & 1u) != 0u ? v17 : v18;
                                    v18 = mul_hi_u(v17, v13);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v18 > v13) ? 1u : 0u;
                                    if (exec_lo != 0u) v17 = v13 - v18;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v13 > 0xffffffffu - v18) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v13 = v13 + v18;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v13 = (s0 & 1u) != 0u ? v17 : v13;
                                    v18 = mul_hi_u(v13, v9);
                                    v13 = v18 * v16;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v13 > v9) ? 1u : 0u;
                                    if (exec_lo != 0u) v17 = v9 - v13;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v9 >= v13) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v13 = u(float(v8));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v17 >= v16) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v17 = u(1.0 / f(v13));
                                    v17 = u(f(0x4f800000u) * f(v17));
                                    v17 = cvt_u32(f(v17));
                                    v19 = mul_hi_u(v8, v17);
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v18, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v18 = 0x0u + v18 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v18, (s0 & 1u)) != 0u) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v18 = 0xffffffffu + v18 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v19)) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v19 = v8 * v17;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v19 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v20 = 0x0u - v19;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v19 = (s0 & 1u) != 0u ? v19 : v20;
                                    v20 = mul_hi_u(v19, v17);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v16)) ? 1u : 0u;
                                    s2 = c_out;
                                    s3 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v20 > v17) ? 1u : 0u;
                                    if (exec_lo != 0u) v19 = v17 - v20;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v17 > 0xffffffffu - v20) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v20 = v17 + v20;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v17 = (s2 & 1u) != 0u ? v18 : 0xffffffffu;
                                    v18 = (s0 & 1u) != 0u ? v19 : v20;
                                    v18 = mul_hi_u(v18, v17);
                                    v19 = v18 * v8;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v19 > v17) ? 1u : 0u;
                                    if (exec_lo != 0u) v20 = v17 - v19;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v20 >= v8) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v17 >= v19) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v8)) ? 1u : 0u;
                                    s2 = c_out;
                                    s3 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v16 = v17 * v16;
                                    v19 = u(1.0 / f(v13));
                                    v13 = u(1.0 / f(v12));
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v18, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v18 = 0x0u + v18 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v18, (s0 & 1u)) != 0u) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v18 = 0xffffffffu + v18 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v18 = (s2 & 1u) != 0u ? v18 : 0xffffffffu;
                                    v8 = v18 * v8;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 > v17) ? 1u : 0u;
                                    if (exec_lo != 0u) v8 = v17 - v8;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v16 > v9) ? 1u : 0u;
                                    if (exec_lo != 0u) v16 = v9 - v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v9 = u(float(v8));
                                    v17 = u(float(v16));
                                    v64 = u(f(v19) * f(v9));
                                    v63 = u(f(v13) * f(v17));
                                    v19 = u(f(v9) * f(v19) + f(v19));
                                    v13 = u(f(v17) * f(v13) + f(v13));
                                }
                            }
                            exec_lo = s4;
                            if (exec_lo != 0u) {
                                v12 = u(f(v13) - f(v63));
                                v9 = u(f(v19) - f(v64));
                                v63 = u(f(v36) * f(v12) + f(v63));
                                v64 = u(f(v37) * f(v9) + f(v64));
                                {
                                    uint b_at = (v48 * 560u + 472u) >> 2;
                                    v12 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v48 * 560u + 488u) >> 2;
                                    v8 = PfxWord(material, uint(b_at + 0u));
                                }
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 <= f(v12)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v9 = u(f(v61) * f(v12));
                                v12 = u(f(v62) * -f(v12));
                                v12 = u(exp2(f(v12)));
                                v12 = u(1.0 - f(v12));
                                v9 = u(exp2(f(v9)));
                                v9 = (vcc_lo & 1u) != 0u ? v9 : v12;
                                v12 = bfe_u(v8, 0x2u, 0x1u);
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u < v12) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v12 = bfe_u(v8, 0x6u, 0x2u);
                                v9 = (vcc_lo & 1u) != 0u ? v47 : v9;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v12) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                                exec_lo = c_out;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v59)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v8 = (vcc_lo & 1u) != 0u ? (v60 ^ 0x80000000u) : v60;
                                    v8 = u(f(0x3ec01c14u) * f(v8));
                                    {
                                        uint b_at = (v48 * 560u + 432u) >> 2;
                                        v30 = PfxWord(material, uint(b_at + 0u));
                                        v31 = PfxWord(material, uint(b_at + 1u));
                                        v32 = PfxWord(material, uint(b_at + 2u));
                                        v33 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 304u) >> 2;
                                        v26 = PfxWord(material, uint(b_at + 0u));
                                        v27 = PfxWord(material, uint(b_at + 1u));
                                        v28 = PfxWord(material, uint(b_at + 2u));
                                        v29 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 368u) >> 2;
                                        v20 = PfxWord(material, uint(b_at + 0u));
                                        v21 = PfxWord(material, uint(b_at + 1u));
                                        v22 = PfxWord(material, uint(b_at + 2u));
                                        v23 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 240u) >> 2;
                                        v16 = PfxWord(material, uint(b_at + 0u));
                                        v17 = PfxWord(material, uint(b_at + 1u));
                                        v18 = PfxWord(material, uint(b_at + 2u));
                                        v19 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v12 = u(f(v30) - f(v26));
                                    v10 = u(f(v20) - f(v16));
                                    v13 = u(f(v31) - f(v27));
                                    v14 = u(f(v32) - f(v28));
                                    v65 = u(f(v10) * f(v8) + f(v16));
                                    v16 = u(f(v33) - f(v29));
                                    v26 = u(f(v8) * f(v12) + f(v26));
                                    v27 = u(f(v8) * f(v13) + f(v27));
                                    v28 = u(f(v8) * f(v14) + f(v28));
                                    v29 = u(f(v8) * f(v16) + f(v29));
                                    v16 = u(f(v23) - f(v19));
                                    v13 = u(f(v16) * f(v8) + f(v19));
                                    v19 = u(f(v22) - f(v18));
                                    v18 = u(f(v8) * f(v19) + f(v18));
                                    v19 = u(f(v21) - f(v17));
                                    v17 = u(f(v8) * f(v19) + f(v17));
                                    v66 = u(f(v9) * f(v27) + f(v17));
                                    v65 = u(f(v26) * f(v9) + f(v65));
                                    v18 = u(f(v28) * f(v9) + f(v18));
                                    v13 = u(f(v29) * f(v9) + f(v13));
                                }
                            }
                            {
                                uint m_out = ((s4 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v12 = bfe_u(v8, 0x1u, 0x1u);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x0u != v12) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v12 = bfe_u(v8, 0x8u, 0x8u);
                                    v8 = bfe_u(v8, 0x10u, 0x8u);
                                    v13 = 0x0u;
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
                                        uint c_out = exec_lo != 0u && (0.0 > f(v59)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v16 = v12 * v8;
                                        v13 = (vcc_lo & 1u) != 0u ? (v60 ^ 0x80000000u) : v60;
                                        v16 = u(float(v16));
                                        v13 = u(f(v16) * f(v13));
                                        v13 = u(f(0x3ec01c14u) * f(v13));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v13 = u(f(v14) + f(v13));
                                    v13 = u(f(v10) * f(v9) + f(v13));
                                    v10 = u(float(v12));
                                    v9 = cvt_u32(f(v13));
                                    v13 = u(1.0 / f(v10));
                                    v13 = u(f(0x4f800000u) * f(v13));
                                    v13 = cvt_u32(f(v13));
                                    v14 = mul_hi_u(v12, v13);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v14)) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v14 = v12 * v13;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v14 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v16 = 0x0u - v14;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v14 = (s0 & 1u) != 0u ? v14 : v16;
                                    v16 = mul_hi_u(v14, v13);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v16 > v13) ? 1u : 0u;
                                    if (exec_lo != 0u) v14 = v13 - v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v13 > 0xffffffffu - v16) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v13 = v13 + v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v13 = (s0 & 1u) != 0u ? v14 : v13;
                                    v16 = mul_hi_u(v13, v9);
                                    v13 = v16 * v12;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v13 > v9) ? 1u : 0u;
                                    if (exec_lo != 0u) v14 = v9 - v13;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v9 >= v13) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v13 = u(float(v8));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v14 >= v12) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v14 = u(1.0 / f(v13));
                                    v14 = u(f(0x4f800000u) * f(v14));
                                    v14 = cvt_u32(f(v14));
                                    v17 = mul_hi_u(v8, v14);
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v16, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v16 = 0x0u + v16 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v16, (s0 & 1u)) != 0u) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v16 = 0xffffffffu + v16 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v17)) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v17 = v8 * v14;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v17 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v18 = 0x0u - v17;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v17 = (s0 & 1u) != 0u ? v17 : v18;
                                    v18 = mul_hi_u(v17, v14);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v12)) ? 1u : 0u;
                                    s2 = c_out;
                                    s3 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v18 > v14) ? 1u : 0u;
                                    if (exec_lo != 0u) v17 = v14 - v18;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v14 > 0xffffffffu - v18) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v18 = v14 + v18;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v14 = (s2 & 1u) != 0u ? v16 : 0xffffffffu;
                                    v16 = (s0 & 1u) != 0u ? v17 : v18;
                                    v17 = mul_hi_u(v16, v14);
                                    v16 = v17 * v8;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v16 > v14) ? 1u : 0u;
                                    if (exec_lo != 0u) v18 = v14 - v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v18 >= v8) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v14 >= v16) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v8)) ? 1u : 0u;
                                    s2 = c_out;
                                    s3 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v16 = v14 * v12;
                                    v13 = u(1.0 / f(v13));
                                    v12 = u(1.0 / f(v10));
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v17, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v10 = 0x0u + v17 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v10, (s0 & 1u)) != 0u) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v10 = 0xffffffffu + v10 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v10 = (s2 & 1u) != 0u ? v10 : 0xffffffffu;
                                    v8 = v10 * v8;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 > v14) ? 1u : 0u;
                                    if (exec_lo != 0u) v8 = v14 - v8;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v16 > v9) ? 1u : 0u;
                                    if (exec_lo != 0u) v10 = v9 - v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v9 = u(float(v8));
                                    v14 = u(float(v10));
                                    v66 = u(f(v13) * f(v9));
                                    v65 = u(f(v12) * f(v14));
                                    v18 = u(f(v12) * f(v14) + f(v12));
                                    v13 = u(f(v9) * f(v13) + f(v13));
                                }
                            }
                            exec_lo = s4;
                            if (exec_lo != 0u) {
                                v9 = u(f(v13) - f(v66));
                                v12 = u(f(v18) - f(v65));
                                v65 = u(f(v36) * f(v12) + f(v65));
                                v66 = u(f(v37) * f(v9) + f(v66));
                                {
                                    uint b_at = (v48 * 560u + 476u) >> 2;
                                    v9 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v48 * 560u + 492u) >> 2;
                                    v8 = PfxWord(material, uint(b_at + 0u));
                                }
                                v10 = u(f(v62) * -f(v9));
                                v10 = u(exp2(f(v10)));
                                v12 = u(f(v61) * f(v9));
                                v10 = u(1.0 - f(v10));
                                v12 = u(exp2(f(v12)));
                            }
                            {
                                uint c_out = exec_lo != 0u && (0.0 <= f(v9)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v9 = (vcc_lo & 1u) != 0u ? v12 : v10;
                                v10 = bfe_u(v8, 0x2u, 0x1u);
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u < v10) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v26 = (vcc_lo & 1u) != 0u ? v47 : v9;
                                v9 = bfe_u(v8, 0x6u, 0x2u);
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v9) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                                exec_lo = c_out;
                            }
                            if (!(exec_lo == 0u)) {
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v59)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v8 = (vcc_lo & 1u) != 0u ? (v60 ^ 0x80000000u) : v60;
                                    v27 = u(f(0x3ec01c14u) * f(v8));
                                    {
                                        uint b_at = (v48 * 560u + 448u) >> 2;
                                        v16 = PfxWord(material, uint(b_at + 0u));
                                        v17 = PfxWord(material, uint(b_at + 1u));
                                        v18 = PfxWord(material, uint(b_at + 2u));
                                        v19 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 320u) >> 2;
                                        v8 = PfxWord(material, uint(b_at + 0u));
                                        v9 = PfxWord(material, uint(b_at + 1u));
                                        v10 = PfxWord(material, uint(b_at + 2u));
                                        v11 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 384u) >> 2;
                                        v20 = PfxWord(material, uint(b_at + 0u));
                                        v21 = PfxWord(material, uint(b_at + 1u));
                                        v22 = PfxWord(material, uint(b_at + 2u));
                                        v23 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v48 * 560u + 256u) >> 2;
                                        v12 = PfxWord(material, uint(b_at + 0u));
                                        v13 = PfxWord(material, uint(b_at + 1u));
                                        v14 = PfxWord(material, uint(b_at + 2u));
                                        v15 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v16 = u(f(v16) - f(v8));
                                    v20 = u(f(v20) - f(v12));
                                    v17 = u(f(v17) - f(v9));
                                    v21 = u(f(v21) - f(v13));
                                    v18 = u(f(v18) - f(v10));
                                    v22 = u(f(v22) - f(v14));
                                    v19 = u(f(v19) - f(v11));
                                    v8 = u(f(v27) * f(v16) + f(v8));
                                    v16 = u(f(v23) - f(v15));
                                    v23 = u(f(v20) * f(v27) + f(v12));
                                    v9 = u(f(v27) * f(v17) + f(v9));
                                    v13 = u(f(v27) * f(v21) + f(v13));
                                    v10 = u(f(v27) * f(v18) + f(v10));
                                    v14 = u(f(v27) * f(v22) + f(v14));
                                    v11 = u(f(v27) * f(v19) + f(v11));
                                    v15 = u(f(v27) * f(v16) + f(v15));
                                    v70 = u(f(v26) * f(v9) + f(v13));
                                    v12 = u(f(v26) * f(v11) + f(v15));
                                    v23 = u(f(v8) * f(v26) + f(v23));
                                    v14 = u(f(v10) * f(v26) + f(v14));
                                }
                            }
                            {
                                uint m_out = ((s4 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v9 = bfe_u(v8, 0x1u, 0x1u);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x0u != v9) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v9 = bfe_u(v8, 0x8u, 0x8u);
                                    v8 = bfe_u(v8, 0x10u, 0x8u);
                                    v10 = 0x0u;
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
                                        uint c_out = exec_lo != 0u && (0.0 > f(v59)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v10 = v9 * v8;
                                        v12 = (vcc_lo & 1u) != 0u ? (v60 ^ 0x80000000u) : v60;
                                        v10 = u(float(v10));
                                        v10 = u(f(v10) * f(v12));
                                        v10 = u(f(0x3ec01c14u) * f(v10));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v10 = u(f(v15) + f(v10));
                                    v10 = u(f(v11) * f(v26) + f(v10));
                                    v11 = u(float(v9));
                                    v12 = u(1.0 / f(v11));
                                    v12 = u(f(0x4f800000u) * f(v12));
                                    v12 = cvt_u32(f(v12));
                                    v13 = mul_hi_u(v9, v12);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v13)) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v13 = v9 * v12;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v13 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v14 = 0x0u - v13;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v13 = (s0 & 1u) != 0u ? v13 : v14;
                                    v14 = mul_hi_u(v13, v12);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v14 > v12) ? 1u : 0u;
                                    if (exec_lo != 0u) v13 = v12 - v14;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v12 > 0xffffffffu - v14) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v12 = v12 + v14;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v12 = (s0 & 1u) != 0u ? v13 : v12;
                                    v10 = cvt_u32(f(v10));
                                    v14 = mul_hi_u(v12, v10);
                                    v12 = v14 * v9;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v12 > v10) ? 1u : 0u;
                                    if (exec_lo != 0u) v13 = v10 - v12;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v10 >= v12) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v12 = u(float(v8));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v13 >= v9) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v13 = u(1.0 / f(v12));
                                    v13 = u(f(0x4f800000u) * f(v13));
                                    v13 = cvt_u32(f(v13));
                                    v15 = mul_hi_u(v8, v13);
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v14, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v14 = 0x0u + v14 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v14, (s0 & 1u)) != 0u) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v14 = 0xffffffffu + v14 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v15)) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v15 = v8 * v13;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v15 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v16 = 0x0u - v15;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v15 = (s0 & 1u) != 0u ? v15 : v16;
                                    v16 = mul_hi_u(v15, v13);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v9)) ? 1u : 0u;
                                    s2 = c_out;
                                    s3 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v16 > v13) ? 1u : 0u;
                                    if (exec_lo != 0u) v15 = v13 - v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v13 > 0xffffffffu - v16) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v16 = v13 + v16;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v13 = (s2 & 1u) != 0u ? v14 : 0xffffffffu;
                                    v14 = (s0 & 1u) != 0u ? v15 : v16;
                                    v15 = mul_hi_u(v14, v13);
                                    v14 = v15 * v8;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v14 > v13) ? 1u : 0u;
                                    if (exec_lo != 0u) v16 = v13 - v14;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v16 >= v8) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v13 >= v14) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v8)) ? 1u : 0u;
                                    s2 = c_out;
                                    s3 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v14 = v13 * v9;
                                    v12 = u(1.0 / f(v12));
                                    v9 = u(1.0 / f(v11));
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v15, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v11 = 0x0u + v15 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v11, (s0 & 1u)) != 0u) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v11 = 0xffffffffu + v11 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v11 = (s2 & 1u) != 0u ? v11 : 0xffffffffu;
                                    v8 = v11 * v8;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 > v13) ? 1u : 0u;
                                    if (exec_lo != 0u) v8 = v13 - v8;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v14 > v10) ? 1u : 0u;
                                    if (exec_lo != 0u) v11 = v10 - v14;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v10 = u(float(v8));
                                    v11 = u(float(v11));
                                    v70 = u(f(v12) * f(v10));
                                    v23 = u(f(v9) * f(v11));
                                    v14 = u(f(v9) * f(v11) + f(v9));
                                    v12 = u(f(v10) * f(v12) + f(v12));
                                }
                            }
                            exec_lo = s4;
                            {
                                uint c_out = exec_lo != 0u && (0x8000u > 0xffffffffu - v43) ?
                                    1u : 0u;
                                if (exec_lo != 0u) v15 = 0x8000u + v43;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v22 = u(f(v4) * f(v0));
                                v0 = u(f(v14) - f(v23));
                                v48 = u(f(v6) * f(v2));
                                v59 = u(f(v7) * f(v3));
                                v60 = (v24 ^ 0x80000000u);
                                v61 = v46;
                                v62 = 0x3f800000u;
                                v67 = v44;
                                v68 = v45;
                                v69 = v41;
                                v23 = u(f(v36) * f(v0) + f(v23));
                                v0 = u(f(v12) - f(v70));
                                v70 = u(f(v37) * f(v0) + f(v70));
                                v0 = 0x3f7ffffeu;
                                v37 = u(f(v5) * f(v1));
                            }
                            s0 = PfxWord(draw_block, uint(76));
                            {
                                uint c_out = exec_lo != 0u && (f(s0) >= f(v0)) ? 1u : 0u;
                                s0 = c_out;
                                s1 = 0u;
                            }
                            vcc_lo = s0;
                            vcc_hi = s1;
                            if (!((vcc_lo & 1u) == 0u)) {
                                if (exec_lo != 0u) {
                                    v0 = v44 << (0x4u & 31u);
                                    {
                                        uint b_at = (v0) >> 2;
                                        v0 = PfxWord(color, uint(b_at + 0u));
                                        v1 = PfxWord(color, uint(b_at + 1u));
                                        v2 = PfxWord(color, uint(b_at + 2u));
                                    }
                                    v22 = u(f(v0) * f(v22));
                                    v37 = u(f(v37) * f(v1));
                                    v48 = u(f(v48) * f(v2));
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
    pfx_position = float4(f(v40), f(v50), 0.5 * (f(v51) - f(v49)), f(v51));
    if (exec_lo != 0u) {
        v0 = 0x0u;
    }
    attr10 = float4(f(v43), f(v43), f(v15), f(v0));
    attr9 = float4(f(v42), f(v67), f(v68), f(v69));
    attr8 = float4(f(v38), f(v39), f(v24), f(v62));
    attr7 = float4(f(v56), f(v57), f(v58), f(v55));
    attr6 = float4(f(v52), f(v53), f(v54), f(v61));
    attr5 = float4(f(v23), f(v70), f(v0), f(v0));
    attr4 = float4(f(v65), f(v66), f(v0), f(v0));
    attr3 = float4(f(v63), f(v64), f(v0), f(v0));
    attr2 = float4(f(v34), f(v35), f(v0), f(v0));
    attr1 = float4(f(v60), f(v0), f(v0), f(v25));
    attr0 = float4(f(v22), f(v37), f(v48), f(v59));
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
    attr5 = float4(0.0, 0.0, 0.0, 0.0);
    attr6 = float4(0.0, 0.0, 0.0, 0.0);
    attr7 = float4(0.0, 0.0, 0.0, 0.0);
    attr8 = float4(0.0, 0.0, 0.0, 0.0);
    attr9 = float4(0.0, 0.0, 0.0, 0.0);
    attr10 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxVsOut o;
    o.position = pfx_position;
    o.draw_index = draw_index;
    o.loc0 = attr0;
    o.loc1 = attr1;
    o.loc2 = attr2;
    o.loc3 = attr3;
    o.loc4 = attr4;
    o.loc5 = attr5;
    o.loc6 = attr6;
    o.loc7 = attr7;
    o.loc8 = attr8;
    o.loc9 = attr9;
    o.loc10 = attr10;
    return o;
}
