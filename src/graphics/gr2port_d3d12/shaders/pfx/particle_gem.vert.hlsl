// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_gem.vert.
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
    uint v48 = 0u, v49 = 0u, v50 = 0u, v51 = 0u;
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
        v35 = 0x0u;
        v44 = 0x0u;
        v45 = 0x0u;
        v50 = 0x0u;
        v37 = 0x0u;
        v38 = 0x0u;
        v39 = 0x0u;
        v47 = 0x0u;
        v15 = 0x0u;
        v36 = 0x0u;
        v31 = 0x0u;
        v28 = 0x0u;
        v29 = 0x0u;
        v30 = 0x0u;
        v33 = 0x0u;
        v32 = 0x0u;
        v34 = 0x0u;
    }
    s14 = PfxWord(draw_block, uint(80));
    if (exec_lo != 0u) {
        v42 = abs_diff(s14, 0x0u) + v3;
        {
            uint b_at = (v42 * 64u + 16u) >> 2;
            v20 = PfxWord(particle, uint(b_at + 0u));
            v21 = PfxWord(particle, uint(b_at + 1u));
            v22 = PfxWord(particle, uint(b_at + 2u));
            v23 = PfxWord(particle, uint(b_at + 3u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (!(f(v23) <= 0.0)) ? 1u : 0u;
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
                uint b_at = (v42 * 64u + 48u) >> 2;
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
                v48 = 0xffffffu & v0;
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v48) ? 1u : 0u;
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
                        uint b_at = (v48 * 128u + 40u) >> 2;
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
                        v11 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                        {
                            uint b_at = (v48 * 128u + 32u) >> 2;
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
                            v24 = PfxWord(description, uint(b_at + 0u));
                            v25 = PfxWord(description, uint(b_at + 1u));
                            v26 = PfxWord(description, uint(b_at + 2u));
                            v27 = PfxWord(description, uint(b_at + 3u));
                        }
                        v0 = u(f(v3) - f(v27));
                        v0 = u(f(v11) * f(v0));
                        v0 = u(f(v0) * f(0x3ec01c14u) + f(v27));
                        v11 = u(f(v0) - f(v23));
                        v0 = u(1.0 / f(v0));
                        v14 = u(f(v0) * f(v11));
                    }
                    {
                        uint c_out = exec_lo != 0u && (!(f(v14) < 0.0)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    if (!(exec_lo == 0u)) {
                        {
                            uint c_out = exec_lo != 0u && (!(f(v14) > 1.0)) ? 1u : 0u;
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
                                v15 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v48 * 128u + 36u) >> 2;
                                    v0 = PfxWord(emitter, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v0 * 192u + 180u) >> 2;
                                    v0 = PfxWord(effect, uint(b_at + 0u));
                                }
                                v28 = v0 << (0x6u & 31u);
                                v36 = abs_diff(s3, 0x0u) + v28;
                                {
                                    uint b_at = (v36 * 560u + 500u) >> 2;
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
                                    v0 = abs_diff(v0, 0x0u) + v28;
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
                                    v1 = u(clamp(max(0.0, f(v14)), 0.0, 1.0));
                                    v1 = u(f(v1) * f(0x427c0000u) + f(v3));
                                    v3 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v3) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v36 * 560u + 516u) >> 2;
                                        v3 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v3) * f(v2));
                                    v0 = u(f(v15) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v35 = u(t_out.w);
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
                                        uint b_at = (v36 * 560u + 80u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v36 * 560u + 64u) >> 2;
                                        v20 = PfxWord(material, uint(b_at + 0u));
                                        v21 = PfxWord(material, uint(b_at + 1u));
                                        v22 = PfxWord(material, uint(b_at + 2u));
                                        v23 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v0 = u(f(v3) - f(v23));
                                    v35 = u(f(v0) * f(v15) + f(v23));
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
                                    uint b_at = (v36 * 560u + 496u) >> 2;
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
                                    v0 = abs_diff(v0, 0x0u) + v28;
                                    v15 = 0x7ffu & v0;
                                    v20 = v0 >> (0xbu & 31u);
                                    v1 = abs_diff(0x1u, 0x0u) + v15;
                                    v15 = u(float(v15));
                                    v1 = u(float(v1));
                                    v2 = 0x3a000000u;
                                }
                                vcc_lo = 0x39800000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v2) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    v0 = u(clamp(f(v2) * f(v15) + f(vcc_lo), 0.0, 1.0));
                                    v15 = v20 << (0x6u & 31u);
                                    v15 = u(float(v15));
                                    v2 = u(f(v1) - f(v0));
                                    v1 = u(clamp(max(0.0, f(v14)), 0.0, 1.0));
                                    v1 = u(f(v1) * f(0x427c0000u) + f(v15));
                                    v15 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v15) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v36 * 560u + 512u) >> 2;
                                        v15 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v15) * f(v2));
                                    v0 = u(f(v3) * f(v2) + f(v0));
                                    {
                                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                        v32 = u(t_out.x);
                                        v33 = u(t_out.y);
                                        v34 = u(t_out.z);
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
                                        uint b_at = (v36 * 560u + 112u) >> 2;
                                        v20 = PfxWord(material, uint(b_at + 0u));
                                        v21 = PfxWord(material, uint(b_at + 1u));
                                        v22 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    {
                                        uint b_at = (v36 * 560u + 96u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                    }
                                    v15 = u(f(v20) - f(v0));
                                    v20 = u(f(v21) - f(v1));
                                    v21 = u(f(v22) - f(v2));
                                    v32 = u(f(v15) * f(v3) + f(v0));
                                    v33 = u(f(v20) * f(v3) + f(v1));
                                    v34 = u(f(v21) * f(v3) + f(v2));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v49 * 256u + 12u) >> 2;
                                    v0 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v48 * 128u) >> 2;
                                    v24 = PfxWord(emitter, uint(b_at + 0u));
                                    v25 = PfxWord(emitter, uint(b_at + 1u));
                                    v26 = PfxWord(emitter, uint(b_at + 2u));
                                    v27 = PfxWord(emitter, uint(b_at + 3u));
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
                                    v33 = u(f(v27) * f(v33));
                                    v27 = 0x3f800000u;
                                    {
                                        uint b_at = (v48 * 128u + 96u) >> 2;
                                        v0 = PfxWord(emitter, uint(b_at + 0u));
                                        v1 = PfxWord(emitter, uint(b_at + 1u));
                                    }
                                    v32 = u(f(v32) * f(v1));
                                    v34 = u(f(v34) * f(v1));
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
                                v15 = u(f(0x3ec01c14u) * f(v0));
                                {
                                    uint b_at = (v36 * 560u + 504u) >> 2;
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
                                    v0 = abs_diff(v0, 0x0u) + v28;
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
                                    v1 = u(clamp(max(0.0, f(v14)), 0.0, 1.0));
                                    v1 = u(f(v1) * f(0x427c0000u) + f(v3));
                                    v3 = 0x3a800000u;
                                }
                                vcc_lo = 0x3a000000u;
                                if (exec_lo != 0u) {
                                    v1 = u(clamp(f(v3) * f(v1) + f(vcc_lo), 0.0, 1.0));
                                    {
                                        uint b_at = (v36 * 560u + 520u) >> 2;
                                        v3 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v2 = u(f(v3) * f(v2));
                                    v0 = u(f(v15) * f(v2) + f(v0));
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
                                    v37 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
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
                                    v38 = (vcc_lo & 1u) != 0u ? (v1 ^ 0x80000000u) : v1;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0xe9fu > 0xffffffffu - v7) ?
                                        1u : 0u;
                                    if (exec_lo != 0u) v39 = 0xe9fu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v39 = 0xc6395u ^ v39;
                                    {
                                        uint b_at = (v36 * 560u + 128u) >> 2;
                                        v28 = PfxWord(material, uint(b_at + 0u));
                                        v29 = PfxWord(material, uint(b_at + 1u));
                                        v30 = PfxWord(material, uint(b_at + 2u));
                                        v31 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v36 * 560u + 144u) >> 2;
                                        v20 = PfxWord(material, uint(b_at + 0u));
                                        v21 = PfxWord(material, uint(b_at + 1u));
                                        v22 = PfxWord(material, uint(b_at + 2u));
                                        v23 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v36 * 560u + 160u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v39 = u(float(v39));
                                    v40 = u(f(0x3b800000u) * f(v39));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v40)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v39 = u(f(0x3ac01c14u) * f(v39));
                                    v39 = u(frac(abs(f(v39))));
                                    v39 = u(f(0x402a91b9u) * f(v39));
                                    v39 = (vcc_lo & 1u) != 0u ? (v39 ^ 0x80000000u) : v39;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1a9eu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v40 = 0x1a9eu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v40 = 0xc6395u ^ v40;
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
                                    uint c_out = exec_lo != 0u && (0x166fu > 0xffffffffu - v7)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v41 = 0x166fu + v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v41 = 0xc6395u ^ v41;
                                    v41 = u(float(v41));
                                    v43 = u(f(0x3ac01c14u) * f(v41));
                                    v43 = u(frac(abs(f(v43))));
                                    v41 = u(f(0x3b800000u) * f(v41));
                                    v43 = u(f(0x402a91b9u) * f(v43));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v41)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v43 = (vcc_lo & 1u) != 0u ? (v43 ^ 0x80000000u) : v43;
                                    v41 = u(f(0x3ec01c14u) * f(v37));
                                    v37 = u(f(0x3ec01c14u) * f(v38));
                                    v38 = u(f(0x3ec01c14u) * f(v39));
                                    v39 = u(f(0x3ec01c14u) * f(v40));
                                    v40 = u(f(0x3ec01c14u) * f(v43));
                                    v31 = u(f(v31) - f(v30));
                                    v29 = u(f(v29) - f(v28));
                                    v23 = u(f(v23) - f(v22));
                                    v21 = u(f(v21) - f(v20));
                                    v3 = u(f(v3) - f(v2));
                                    v1 = u(f(v1) - f(v0));
                                    v30 = u(f(v41) * f(v31) + f(v30));
                                    v28 = u(f(v15) * f(v29) + f(v28));
                                    v22 = u(f(v37) * f(v23) + f(v22));
                                    v20 = u(f(v38) * f(v21) + f(v20));
                                    v2 = u(f(v39) * f(v3) + f(v2));
                                    v3 = u(f(v1) * f(v40) + f(v0));
                                    v0 = u(f(v11) * f(v30) + f(v28));
                                    v1 = u(f(v11) * f(v22) + f(v20));
                                    v2 = u(f(v11) * f(v2) + f(v3));
                                }
                            }
                            exec_lo = s20;
                            if (exec_lo != 0u) {
                                v20 = 0x3c8ef921u;
                                v3 = u(f(v20) * f(v0) + f(0x3fc90fdbu));
                                v0 = u(f(0x3c8ef921u) * f(v0));
                                v3 = u(f(0x3e22f983u) * f(v3));
                                v0 = u(f(0x3e22f983u) * f(v0));
                                v3 = u(frac(f(v3)));
                                v0 = u(frac(f(v0)));
                                v15 = u(f(v20) * f(v1) + f(0x3fc90fdbu));
                                v20 = u(f(v20) * f(v2) + f(0x3fc90fdbu));
                                v20 = u(f(0x3e22f983u) * f(v20));
                                v20 = u(frac(f(v20)));
                                v1 = u(f(0x3c8ef921u) * f(v1));
                                v2 = u(f(0x3c8ef921u) * f(v2));
                                v1 = u(f(0x3e22f983u) * f(v1));
                                v2 = u(f(0x3e22f983u) * f(v2));
                                v1 = u(frac(f(v1)));
                                v2 = u(frac(f(v2)));
                                v15 = u(f(0x3e22f983u) * f(v15));
                                v15 = u(frac(f(v15)));
                                v40 = u(sin(6.283185307 * f(v3)));
                                v15 = u(sin(6.283185307 * f(v15)));
                                v38 = u(sin(6.283185307 * f(v20)));
                                v41 = u(sin(6.283185307 * f(v0)));
                                v37 = u(sin(6.283185307 * f(v1)));
                                v39 = u(sin(6.283185307 * f(v2)));
                                {
                                    uint b_at = (v49 * 256u + 196u) >> 2;
                                    v20 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v42 * 64u + 32u) >> 2;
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
                                v43 = 0xffu & v20;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x5u != v43) ? 1u : 0u;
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
                                    uint c_out = exec_lo != 0u && (0x2u != v43) ? 1u : 0u;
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
                                        uint c_out = exec_lo != 0u && (0x3u != v43) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    if (exec_lo != 0u) {
                                        v45 = 0x0u;
                                        v44 = 0x0u;
                                        v47 = 0x0u;
                                        v46 = 0x3f800000u;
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
                                            v20 = u(f(v0) * f(v0));
                                            v20 = u(f(v1) * f(v1) + f(v20));
                                            v20 = u(f(v2) * f(v2) + f(v20));
                                            v21 = u(1.0 / sqrt(f(v20)));
                                            v22 = u(f(v21) * f(v1));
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
                                                v45 = 0x3f800000u;
                                            }
                                            vcc_lo = 0xbf7fff58u;
                                            if (exec_lo != 0u) {
                                                v46 = 0x0u;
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
                                                    v20 = u(f(v21) * f(v2));
                                                    v22 = u(0.5 * f(v22) + 0.5);
                                                    v21 = u(-f(v0) * f(v21) + 0.0);
                                                    v23 = u(f(v20) * f(v20));
                                                    v46 = u(sqrt(f(v22)));
                                                    v28 = u(2.0 * f(v46));
                                                    v23 = u(f(v21) * f(v21) + f(v23));
                                                    v22 = u(1.0 / sqrt(f(v23)));
                                                    v23 = u(sqrt(f(v23)));
                                                    v28 = u(1.0 / f(v28));
                                                    v20 = u(f(v22) * f(v20));
                                                    v23 = u(f(v23) * f(v28));
                                                    v21 = u(f(v21) * f(v22));
                                                    v45 = u(f(v20) * f(v23));
                                                    v47 = u(f(v21) * f(v23));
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
                                        v20 = u(0.5 * f(v3));
                                        v21 = u(f(0x3e22f983u) * f(v20));
                                        v22 = u(-f(v0) * f(v0) + 1.0);
                                        v20 = u(frac(f(v21)));
                                        v22 = u(f(v1) * -f(v1) + f(v22));
                                        v20 = u(sin(6.283185307 * f(v20)));
                                        v22 = u(sqrt(f(v22)));
                                        v21 = u(frac(abs(f(v21))));
                                        v45 = u(f(v0) * f(v20));
                                        v44 = u(f(v1) * f(v20));
                                        v47 = u(f(v20) * f(v22));
                                        v46 = u(cos(6.283185307 * f(v21)));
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
                                    v23 = 0x3c0efa35u;
                                    v21 = u(f(v23) * f(v1) + f(0x3fc90fdbu));
                                    v22 = u(f(v23) * f(v0) + f(0x3fc90fdbu));
                                    v28 = u(f(0x3c0efa35u) * f(v1));
                                    v20 = u(f(0x3c0efa35u) * f(v0));
                                    v21 = u(f(0x3e22f983u) * f(v21));
                                    v22 = u(f(0x3e22f983u) * f(v22));
                                    v23 = u(f(v23) * f(v2) + f(0x3fc90fdbu));
                                    v28 = u(f(0x3e22f983u) * f(v28));
                                    v31 = u(f(0x3e22f983u) * f(v20));
                                    v20 = u(f(0x3c0efa35u) * f(v2));
                                    v21 = u(frac(f(v21)));
                                    v22 = u(frac(f(v22)));
                                    v29 = u(f(0x3e22f983u) * f(v23));
                                    v30 = u(frac(f(v28)));
                                    v31 = u(frac(f(v31)));
                                    v20 = u(f(0x3e22f983u) * f(v20));
                                    v23 = u(sin(6.283185307 * f(v21)));
                                    v28 = u(sin(6.283185307 * f(v22)));
                                    v21 = u(frac(f(v29)));
                                    v29 = u(sin(6.283185307 * f(v30)));
                                    v30 = u(sin(6.283185307 * f(v31)));
                                    v31 = u(frac(f(v20)));
                                    v22 = u(f(v23) * f(v28));
                                    v20 = u(sin(6.283185307 * f(v21)));
                                    v21 = u(sin(6.283185307 * f(v31)));
                                    v23 = u(f(v23) * f(v30));
                                    v28 = u(f(v29) * f(v28));
                                    v45 = u(f(v20) * f(v22));
                                    v29 = u(f(v29) * f(v30));
                                    v44 = u(f(v20) * f(v23));
                                    v47 = u(f(v20) * f(v28));
                                    v46 = u(f(v21) * f(v22));
                                    v45 = u(f(v29) * f(v21) + f(v45));
                                    v44 = u(f(v28) * f(v21) + f(v44));
                                    v47 = u(f(v23) * f(v21) + f(v47));
                                    v46 = u(f(v29) * f(v20) + f(v46));
                                }
                            }
                            exec_lo = s0;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v42 * 64u) >> 2;
                                    v28 = PfxWord(particle, uint(b_at + 0u));
                                    v29 = PfxWord(particle, uint(b_at + 1u));
                                    v30 = PfxWord(particle, uint(b_at + 2u));
                                    v31 = PfxWord(particle, uint(b_at + 3u));
                                }
                                {
                                    uint b_at = (v36 * 560u + 544u) >> 2;
                                    v50 = PfxWord(material, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v49 * 256u + 72u) >> 2;
                                    v42 = PfxWord(description, uint(b_at + 0u));
                                }
                                {
                                    uint b_at = (v48 * 128u + 16u) >> 2;
                                    v20 = PfxWord(emitter, uint(b_at + 0u));
                                    v21 = PfxWord(emitter, uint(b_at + 1u));
                                    v22 = PfxWord(emitter, uint(b_at + 2u));
                                    v23 = PfxWord(emitter, uint(b_at + 3u));
                                }
                                v4 = u(f(v4) * f(v31));
                                v34 = u(f(v31) * f(v34));
                                v31 = u(f(v31) * f(v33));
                                v32 = u(f(v4) * f(v32));
                                v4 = u(f(v34) * f(v6));
                                v31 = u(f(v31) * f(v5));
                                v6 = u(f(v47) * f(v32));
                                v33 = u(f(v45) * f(v31));
                                v34 = u(f(v44) * f(v4));
                                v5 = u(-f(v45) * f(v4) + f(v6));
                                v6 = u(-f(v44) * f(v32) + f(v33));
                                v34 = u(f(v31) * -f(v47) + f(v34));
                                v33 = u(f(v46) * f(v32) + f(v34));
                                v5 = u(f(v31) * f(v46) + f(v5));
                                v6 = u(f(v4) * f(v46) + f(v6));
                                v49 = u(-f(v47) * f(v5));
                                v51 = u(f(v45) * f(v32));
                                v48 = u(-f(v45) * f(v6));
                                v32 = u(-f(v44) * f(v33));
                                v34 = 0x8u & v50;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x0u != v34) ? 1u : 0u;
                                s44 = c_out;
                                s45 = 0u;
                            }
                            if (exec_lo != 0u) {
                                v49 = u(f(v6) * f(v44) + f(v49));
                                v51 = u(f(v31) * f(v44) + f(v51));
                                v31 = u(f(v47) * f(v33) + f(v48));
                                v32 = u(f(v5) * f(v45) + f(v32));
                                v49 = u(f(v33) * f(v46) + f(v49));
                                v51 = u(f(v4) * f(v47) + f(v51));
                                v31 = u(f(v5) * f(v46) + f(v31));
                                v5 = u(f(v46) * f(v6) + f(v32));
                                v6 = u(f(v51) * f(v44) + f(v31));
                                v49 = u(f(v45) * f(v51) + f(v49));
                                v5 = u(f(v47) * f(v51) + f(v5));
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
                                    uint c_out = exec_lo != 0u && (0x1u == v42) ? 1u : 0u;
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
                                        v32 = u(f(v28) * f(v22));
                                        v33 = u(f(v20) * f(v29));
                                        v34 = u(f(v30) * f(v21));
                                        v31 = u(-f(v20) * f(v30) + f(v32));
                                        v32 = u(-f(v28) * f(v21) + f(v33));
                                        v34 = u(f(v22) * -f(v29) + f(v34));
                                        v33 = u(f(v28) * f(v23) + f(v34));
                                        v31 = u(f(v23) * f(v29) + f(v31));
                                        v32 = u(f(v23) * f(v30) + f(v32));
                                        v34 = u(-f(v22) * f(v31));
                                        v45 = u(f(v20) * f(v28));
                                        v44 = u(-f(v20) * f(v32));
                                        v28 = u(-f(v21) * f(v33));
                                        v34 = u(f(v32) * f(v21) + f(v34));
                                        v45 = u(f(v21) * f(v29) + f(v45));
                                        v29 = u(f(v22) * f(v33) + f(v44));
                                        v28 = u(f(v31) * f(v20) + f(v28));
                                        v34 = u(f(v33) * f(v23) + f(v34));
                                        v45 = u(f(v22) * f(v30) + f(v45));
                                        v30 = u(f(v23) * f(v32) + f(v28));
                                        v29 = u(f(v31) * f(v23) + f(v29));
                                        v34 = u(f(v45) * f(v20) + f(v34));
                                        v29 = u(f(v21) * f(v45) + f(v29));
                                        v30 = u(f(v22) * f(v45) + f(v30));
                                        v28 = u(f(v27) * f(v34) + f(v24));
                                        v29 = u(f(v27) * f(v29) + f(v25));
                                        v30 = u(f(v27) * f(v30) + f(v26));
                                    }
                                }
                                exec_lo = vcc_lo;
                                if (exec_lo != 0u) {
                                    v24 = u(1.0 / f(s2));
                                    v24 = u(-f(s6) * f(v24));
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
                                    v4 = u(f(s35) + f(v49));
                                    v6 = u(f(s39) + f(v6));
                                    v4 = u(f(s32) * f(v28) + f(v4));
                                    v31 = u(f(s33) * f(v29) + f(v4));
                                    v4 = u(f(s36) * f(v28) + f(v6));
                                    v6 = u(f(s11) + f(v5));
                                    v5 = s27;
                                    v31 = u(f(s34) * f(v30) + f(v31));
                                    v4 = u(f(s37) * f(v29) + f(v4));
                                    v6 = u(f(s8) * f(v28) + f(v6));
                                    v28 = u(f(s38) * f(v30) + f(v4));
                                    v29 = u(f(s9) * f(v29) + f(v6));
                                    v25 = s19;
                                    v6 = s23;
                                    v4 = s31;
                                    v5 = u(f(s24) * f(v31) + f(v5));
                                    v5 = u(f(s25) * f(v28) + f(v5));
                                    v29 = u(f(s10) * f(v30) + f(v29));
                                    v25 = u(f(s16) * f(v31) + f(v25));
                                    v6 = u(f(s20) * f(v31) + f(v6));
                                    v4 = u(f(s28) * f(v31) + f(v4));
                                    v32 = u(f(s26) * f(v29) + f(v5));
                                    v30 = u(f(s17) * f(v28) + f(v25));
                                    v33 = u(f(s21) * f(v28) + f(v6));
                                    v34 = u(f(s29) * f(v28) + f(v4));
                                    v32 = u(2.0 * f(v24) + f(v32));
                                    v30 = u(f(s18) * f(v29) + f(v30));
                                    v33 = u(f(s22) * f(v29) + f(v33));
                                    v34 = u(f(s30) * f(v29) + f(v34));
                                }
                            }
                            {
                                uint m_out = ((s46 & 1u) & (~(exec_lo & 1u) & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                exec_lo = m_out;
                            }
                            if (!(exec_lo == 0u)) {
                                if (exec_lo != 0u) {
                                    v31 = u(f(v40) * f(v5));
                                    v32 = u(f(v15) * f(v49));
                                    v33 = u(f(v40) * f(v6));
                                    v31 = u(f(v6) * -f(v41) + f(v31));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v42) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v32 = u(f(v37) * -f(v31) + f(v32));
                                    v33 = u(f(v5) * f(v41) + f(v33));
                                    v6 = u(f(v32) * f(v38) + f(v28));
                                    v5 = u(f(v38) * f(v33) + f(v29));
                                    v30 = u(f(v15) * f(v31) + f(v30));
                                    v4 = u(f(v37) * f(v49) + f(v30));
                                    v6 = u(f(v33) * f(v39) + f(v6));
                                    v5 = u(f(v39) * -f(v32) + f(v5));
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
                                        v29 = u(f(v22) * f(v6));
                                        v30 = u(f(v20) * f(v5));
                                        v31 = u(f(v21) * f(v4));
                                        v28 = u(-f(v20) * f(v4) + f(v29));
                                        v29 = u(-f(v21) * f(v6) + f(v30));
                                        v31 = u(f(v5) * -f(v22) + f(v31));
                                        v30 = u(f(v23) * f(v6) + f(v31));
                                        v28 = u(f(v5) * f(v23) + f(v28));
                                        v29 = u(f(v4) * f(v23) + f(v29));
                                        v31 = u(-f(v22) * f(v28));
                                        v33 = u(f(v20) * f(v6));
                                        v32 = u(-f(v20) * f(v29));
                                        v6 = u(-f(v21) * f(v30));
                                        v31 = u(f(v29) * f(v21) + f(v31));
                                        v33 = u(f(v5) * f(v21) + f(v33));
                                        v5 = u(f(v22) * f(v30) + f(v32));
                                        v6 = u(f(v28) * f(v20) + f(v6));
                                        v31 = u(f(v30) * f(v23) + f(v31));
                                        v33 = u(f(v4) * f(v22) + f(v33));
                                        v4 = u(f(v23) * f(v29) + f(v6));
                                        v5 = u(f(v28) * f(v23) + f(v5));
                                        v31 = u(f(v33) * f(v20) + f(v31));
                                        v5 = u(f(v21) * f(v33) + f(v5));
                                        v4 = u(f(v22) * f(v33) + f(v4));
                                        v6 = u(f(v27) * f(v31) + f(v24));
                                        v5 = u(f(v27) * f(v5) + f(v25));
                                        v4 = u(f(v27) * f(v4) + f(v26));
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
                                    v25 = s35;
                                    v26 = s39;
                                    v25 = u(f(s32) * f(v6) + f(v25));
                                    v31 = u(f(s33) * f(v5) + f(v25));
                                    v29 = s11;
                                    v26 = u(f(s36) * f(v6) + f(v26));
                                    v28 = u(f(s37) * f(v5) + f(v26));
                                    v24 = s19;
                                    v26 = s23;
                                    v25 = s27;
                                    v31 = u(f(s34) * f(v4) + f(v31));
                                    v29 = u(f(s8) * f(v6) + f(v29));
                                    v6 = s31;
                                    v24 = u(f(s16) * f(v31) + f(v24));
                                    v28 = u(f(s38) * f(v4) + f(v28));
                                    v29 = u(f(s9) * f(v5) + f(v29));
                                    v5 = u(f(s24) * f(v31) + f(v25));
                                    v26 = u(f(s20) * f(v31) + f(v26));
                                    v6 = u(f(s28) * f(v31) + f(v6));
                                    v30 = u(f(s17) * f(v28) + f(v24));
                                    v34 = u(f(s29) * f(v28) + f(v6));
                                    v29 = u(f(s10) * f(v4) + f(v29));
                                    v26 = u(f(s21) * f(v28) + f(v26));
                                    v5 = u(f(s25) * f(v28) + f(v5));
                                    v33 = u(f(s22) * f(v29) + f(v26));
                                    v32 = u(f(s26) * f(v29) + f(v5));
                                    v30 = u(f(s18) * f(v29) + f(v30));
                                    v34 = u(f(s30) * f(v29) + f(v34));
                                }
                                vcc_lo = vcc_lo;
                                vcc_hi = vcc_hi;
                                if (!((vcc_lo & 1u) == 0u)) {
                                    if (exec_lo != 0u) {
                                        v4 = u(1.0 / f(s2));
                                        v4 = u(-f(s6) * f(v4));
                                        v32 = u(2.0 * f(v4) + f(v32));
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
                                        v5 = s3;
                                        v6 = s7;
                                        v4 = s11;
                                        v5 = u(f(s0) * f(v30) + f(v5));
                                        v6 = u(f(s4) * f(v30) + f(v6));
                                        v4 = u(f(s8) * f(v30) + f(v4));
                                        v31 = u(f(s1) * f(v33) + f(v5));
                                        v28 = u(f(s5) * f(v33) + f(v6));
                                        v29 = u(f(s9) * f(v33) + f(v4));
                                        v31 = u(f(s2) * f(v32) + f(v31));
                                        v28 = u(f(s6) * f(v32) + f(v28));
                                        v29 = u(f(s10) * f(v32) + f(v29));
                                    }
                                }
                            }
                            exec_lo = s46;
                            if (exec_lo != 0u) {
                                v6 = u(2.0 * f(v8) + -1.0);
                                v5 = u(2.0 * f(v9) + -1.0);
                                v4 = u(2.0 * f(v10) + -1.0);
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
                                        uint c_out = exec_lo != 0u && (0x2u != v43) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v43) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = 0x0u;
                                            v47 = 0x0u;
                                            v48 = 0x0u;
                                            v8 = 0x3f800000u;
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
                                                v25 = u(f(v0) * f(v0));
                                                v25 = u(f(v1) * f(v1) + f(v25));
                                                v25 = u(f(v2) * f(v2) + f(v25));
                                                v25 = u(1.0 / sqrt(f(v25)));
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
                                                    v9 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v8 = 0x0u;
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
                                                        v9 = u(f(v25) * f(v2));
                                                        v10 = u(0.5 * f(v26) + 0.5);
                                                        v24 = u(-f(v0) * f(v25) + 0.0);
                                                        v26 = u(f(v9) * f(v9));
                                                        v8 = u(sqrt(f(v10)));
                                                        v27 = u(2.0 * f(v8));
                                                        v26 = u(f(v24) * f(v24) + f(v26));
                                                        v25 = u(1.0 / sqrt(f(v26)));
                                                        v26 = u(sqrt(f(v26)));
                                                        v27 = u(1.0 / f(v27));
                                                        v9 = u(f(v25) * f(v9));
                                                        v26 = u(f(v26) * f(v27));
                                                        v24 = u(f(v24) * f(v25));
                                                        v9 = u(f(v9) * f(v26));
                                                        v48 = u(f(v24) * f(v26));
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
                                            v8 = u(0.5 * f(v3));
                                            v8 = u(f(0x3e22f983u) * f(v8));
                                            v24 = u(-f(v0) * f(v0) + 1.0);
                                            v9 = u(frac(f(v8)));
                                            v24 = u(f(v1) * -f(v1) + f(v24));
                                            v10 = u(sin(6.283185307 * f(v9)));
                                            v24 = u(sqrt(f(v24)));
                                            v25 = u(frac(abs(f(v8))));
                                            v9 = u(f(v0) * f(v10));
                                            v47 = u(f(v1) * f(v10));
                                            v48 = u(f(v10) * f(v24));
                                            v8 = u(cos(6.283185307 * f(v25)));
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
                                        v24 = 0x3c0efa35u;
                                        v9 = u(f(v24) * f(v1) + f(0x3fc90fdbu));
                                        v10 = u(f(v24) * f(v0) + f(0x3fc90fdbu));
                                        v25 = u(f(0x3c0efa35u) * f(v1));
                                        v8 = u(f(0x3c0efa35u) * f(v0));
                                        v9 = u(f(0x3e22f983u) * f(v9));
                                        v10 = u(f(0x3e22f983u) * f(v10));
                                        v24 = u(f(v24) * f(v2) + f(0x3fc90fdbu));
                                        v25 = u(f(0x3e22f983u) * f(v25));
                                        v26 = u(f(0x3e22f983u) * f(v8));
                                        v8 = u(f(0x3c0efa35u) * f(v2));
                                        v9 = u(frac(f(v9)));
                                        v10 = u(frac(f(v10)));
                                        v24 = u(f(0x3e22f983u) * f(v24));
                                        v25 = u(frac(f(v25)));
                                        v44 = u(frac(f(v26)));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v9 = u(sin(6.283185307 * f(v9)));
                                        v26 = u(sin(6.283185307 * f(v10)));
                                        v10 = u(frac(f(v24)));
                                        v27 = u(sin(6.283185307 * f(v25)));
                                        v44 = u(sin(6.283185307 * f(v44)));
                                        v24 = u(frac(f(v8)));
                                        v8 = u(f(v9) * f(v26));
                                        v10 = u(sin(6.283185307 * f(v10)));
                                        v24 = u(sin(6.283185307 * f(v24)));
                                        v25 = u(f(v9) * f(v44));
                                        v26 = u(f(v27) * f(v26));
                                        v9 = u(f(v10) * f(v8));
                                        v27 = u(f(v27) * f(v44));
                                        v47 = u(f(v10) * f(v25));
                                        v48 = u(f(v10) * f(v26));
                                        v8 = u(f(v24) * f(v8));
                                        v9 = u(f(v27) * f(v24) + f(v9));
                                        v47 = u(f(v26) * f(v24) + f(v47));
                                        v48 = u(f(v25) * f(v24) + f(v48));
                                        v8 = u(f(v27) * f(v10) + f(v8));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v26 = u(f(v48) * f(v6));
                                    v27 = u(f(v9) * f(v5));
                                    v44 = u(f(v47) * f(v4));
                                    v25 = u(-f(v9) * f(v4) + f(v26));
                                    v26 = u(-f(v47) * f(v6) + f(v27));
                                    v44 = u(f(v5) * -f(v48) + f(v44));
                                    v27 = u(f(v8) * f(v6) + f(v44));
                                    v25 = u(f(v5) * f(v8) + f(v25));
                                    v26 = u(f(v4) * f(v8) + f(v26));
                                    v44 = u(-f(v48) * f(v25));
                                    v46 = u(f(v9) * f(v6));
                                    v45 = u(-f(v9) * f(v26));
                                    v6 = u(-f(v47) * f(v27));
                                    v44 = u(f(v26) * f(v47) + f(v44));
                                    v46 = u(f(v5) * f(v47) + f(v46));
                                    v5 = u(f(v48) * f(v27) + f(v45));
                                    v6 = u(f(v25) * f(v9) + f(v6));
                                    v50 = u(f(v8) * f(v26) + f(v6));
                                    v44 = u(f(v27) * f(v8) + f(v44));
                                    v46 = u(f(v4) * f(v48) + f(v46));
                                    v5 = u(f(v25) * f(v8) + f(v5));
                                    v45 = u(f(v46) * f(v47) + f(v5));
                                    v44 = u(f(v9) * f(v46) + f(v44));
                                    v50 = u(f(v48) * f(v46) + f(v50));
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
                                        uint c_out = exec_lo != 0u && (0x2u != v43) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v43) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = 0x0u;
                                            v48 = 0x0u;
                                            v49 = 0x0u;
                                            v8 = 0x3f800000u;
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
                                                v25 = u(f(v0) * f(v0));
                                                v25 = u(f(v1) * f(v1) + f(v25));
                                                v25 = u(f(v2) * f(v2) + f(v25));
                                                v25 = u(1.0 / sqrt(f(v25)));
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
                                                    v9 = 0x3f800000u;
                                                }
                                                vcc_lo = 0xbf7fff58u;
                                                if (exec_lo != 0u) {
                                                    v8 = 0x0u;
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
                                                        v9 = u(f(v25) * f(v2));
                                                        v10 = u(0.5 * f(v26) + 0.5);
                                                        v24 = u(-f(v0) * f(v25) + 0.0);
                                                        v26 = u(f(v9) * f(v9));
                                                        v8 = u(sqrt(f(v10)));
                                                        v27 = u(2.0 * f(v8));
                                                        v26 = u(f(v24) * f(v24) + f(v26));
                                                        v25 = u(1.0 / sqrt(f(v26)));
                                                        v26 = u(sqrt(f(v26)));
                                                        v27 = u(1.0 / f(v27));
                                                        v9 = u(f(v25) * f(v9));
                                                        v26 = u(f(v26) * f(v27));
                                                        v24 = u(f(v24) * f(v25));
                                                        v9 = u(f(v9) * f(v26));
                                                        v49 = u(f(v24) * f(v26));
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
                                            v8 = u(0.5 * f(v3));
                                            v8 = u(f(0x3e22f983u) * f(v8));
                                            v24 = u(-f(v0) * f(v0) + 1.0);
                                            v9 = u(frac(f(v8)));
                                            v24 = u(f(v1) * -f(v1) + f(v24));
                                            v10 = u(sin(6.283185307 * f(v9)));
                                            v24 = u(sqrt(f(v24)));
                                            v25 = u(frac(abs(f(v8))));
                                            v9 = u(f(v0) * f(v10));
                                            v48 = u(f(v1) * f(v10));
                                            v49 = u(f(v10) * f(v24));
                                            v8 = u(cos(6.283185307 * f(v25)));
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
                                        v24 = 0x3c0efa35u;
                                        v9 = u(f(v24) * f(v1) + f(0x3fc90fdbu));
                                        v10 = u(f(v24) * f(v0) + f(0x3fc90fdbu));
                                        v25 = u(f(0x3c0efa35u) * f(v1));
                                        v8 = u(f(0x3c0efa35u) * f(v0));
                                        v9 = u(f(0x3e22f983u) * f(v9));
                                        v10 = u(f(0x3e22f983u) * f(v10));
                                        v24 = u(f(v24) * f(v2) + f(0x3fc90fdbu));
                                        v25 = u(f(0x3e22f983u) * f(v25));
                                        v26 = u(f(0x3e22f983u) * f(v8));
                                        v8 = u(f(0x3c0efa35u) * f(v2));
                                        v9 = u(frac(f(v9)));
                                        v10 = u(frac(f(v10)));
                                        v24 = u(f(0x3e22f983u) * f(v24));
                                        v25 = u(frac(f(v25)));
                                        v44 = u(frac(f(v26)));
                                        v8 = u(f(0x3e22f983u) * f(v8));
                                        v9 = u(sin(6.283185307 * f(v9)));
                                        v26 = u(sin(6.283185307 * f(v10)));
                                        v10 = u(frac(f(v24)));
                                        v27 = u(sin(6.283185307 * f(v25)));
                                        v44 = u(sin(6.283185307 * f(v44)));
                                        v24 = u(frac(f(v8)));
                                        v8 = u(f(v9) * f(v26));
                                        v10 = u(sin(6.283185307 * f(v10)));
                                        v24 = u(sin(6.283185307 * f(v24)));
                                        v25 = u(f(v9) * f(v44));
                                        v26 = u(f(v27) * f(v26));
                                        v9 = u(f(v10) * f(v8));
                                        v27 = u(f(v27) * f(v44));
                                        v48 = u(f(v10) * f(v25));
                                        v49 = u(f(v10) * f(v26));
                                        v8 = u(f(v24) * f(v8));
                                        v9 = u(f(v27) * f(v24) + f(v9));
                                        v48 = u(f(v26) * f(v24) + f(v48));
                                        v49 = u(f(v25) * f(v24) + f(v49));
                                        v8 = u(f(v27) * f(v10) + f(v8));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v25 = u(f(v48) * f(v4));
                                    v27 = u(f(v49) * f(v6));
                                    v45 = u(f(v9) * f(v5));
                                    v25 = u(f(v5) * -f(v49) + f(v25));
                                    v26 = u(-f(v9) * f(v4) + f(v27));
                                    v25 = u(f(v6) * f(v8) + f(v25));
                                    v45 = u(f(v6) * -f(v48) + f(v45));
                                    v46 = u(-f(v48) * f(v25));
                                    v27 = u(f(v8) * f(v4) + f(v45));
                                    v45 = u(f(v9) * f(v6));
                                    v26 = u(f(v5) * f(v8) + f(v26));
                                    v44 = u(-f(v9) * f(v27));
                                    v47 = u(-f(v49) * f(v26));
                                    v46 = u(f(v26) * f(v9) + f(v46));
                                    v45 = u(f(v5) * f(v48) + f(v45));
                                    v46 = u(f(v27) * f(v8) + f(v46));
                                    v45 = u(f(v4) * f(v49) + f(v45));
                                    v4 = u(f(v49) * f(v25) + f(v44));
                                    v47 = u(f(v27) * f(v48) + f(v47));
                                    v46 = u(f(v49) * f(v45) + f(v46));
                                    v4 = u(f(v26) * f(v8) + f(v4));
                                    v47 = u(f(v25) * f(v8) + f(v47));
                                    v6 = u(f(v40) * f(v46));
                                    v8 = u(f(v45) * f(v48) + f(v4));
                                    v47 = u(f(v9) * f(v45) + f(v47));
                                    v4 = u(f(v15) * f(v47));
                                    v10 = u(f(v40) * f(v8));
                                    v6 = u(f(v8) * -f(v41) + f(v6));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v42) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v4 = u(f(v37) * -f(v6) + f(v4));
                                    v10 = u(f(v46) * f(v41) + f(v10));
                                    v27 = u(f(v4) * f(v38));
                                    v5 = u(f(v38) * f(v10));
                                    v44 = u(f(v6) * f(v15));
                                    v27 = u(f(v10) * f(v39) + f(v27));
                                    v5 = u(f(v39) * -f(v4) + f(v5));
                                    v44 = u(f(v47) * f(v37) + f(v44));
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
                                        v9 = u(f(v27) * f(v22));
                                        v10 = u(f(v20) * f(v5));
                                        v24 = u(f(v44) * f(v21));
                                        v8 = u(-f(v20) * f(v44) + f(v9));
                                        v9 = u(-f(v27) * f(v21) + f(v10));
                                        v24 = u(f(v22) * -f(v5) + f(v24));
                                        v10 = u(f(v27) * f(v23) + f(v24));
                                        v8 = u(f(v23) * f(v5) + f(v8));
                                        v9 = u(f(v23) * f(v44) + f(v9));
                                        v24 = u(-f(v22) * f(v8));
                                        v26 = u(f(v20) * f(v27));
                                        v25 = u(-f(v20) * f(v9));
                                        v6 = u(-f(v21) * f(v10));
                                        v24 = u(f(v9) * f(v21) + f(v24));
                                        v26 = u(f(v21) * f(v5) + f(v26));
                                        v5 = u(f(v22) * f(v10) + f(v25));
                                        v25 = u(f(v20) * f(v8) + f(v6));
                                        v24 = u(f(v10) * f(v23) + f(v24));
                                        v26 = u(f(v22) * f(v44) + f(v26));
                                        v5 = u(f(v8) * f(v23) + f(v5));
                                        v25 = u(f(v9) * f(v23) + f(v25));
                                        v27 = u(f(v20) * f(v26) + f(v24));
                                        v44 = u(f(v26) * f(v22) + f(v25));
                                        v5 = u(f(v21) * f(v26) + f(v5));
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
                                    v8 = u(f(s0) * f(v27));
                                    v10 = u(f(s4) * f(v27));
                                    v8 = u(f(s1) * f(v5) + f(v8));
                                    v6 = u(f(s8) * f(v27));
                                    v8 = u(f(s2) * f(v44) + f(v8));
                                    v10 = u(f(s5) * f(v5) + f(v10));
                                    v9 = u(f(v8) * f(v8));
                                    v10 = u(f(s6) * f(v44) + f(v10));
                                    v6 = u(f(s9) * f(v5) + f(v6));
                                    v5 = u(f(v10) * f(v10) + f(v9));
                                    v6 = u(f(s10) * f(v44) + f(v6));
                                    v5 = u(f(v6) * f(v6) + f(v5));
                                    v5 = u(1.0 / sqrt(f(v5)));
                                    v44 = u(f(v5) * f(v8));
                                    v45 = u(f(v5) * f(v10));
                                    v50 = u(f(v5) * f(v6));
                                }
                            }
                            exec_lo = s16;
                            if (exec_lo != 0u) {
                                v47 = v19;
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
                                        uint c_out = exec_lo != 0u && (0x2u != v43) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v43) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v4 = 0x0u;
                                            v19 = 0x0u;
                                            v6 = 0x0u;
                                            v20 = 0x3f800000u;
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
                                                v8 = u(f(v0) * f(v0));
                                                v8 = u(f(v1) * f(v1) + f(v8));
                                                v8 = u(f(v2) * f(v2) + f(v8));
                                                v8 = u(1.0 / sqrt(f(v8)));
                                                v9 = u(f(v8) * f(v1));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v9) >=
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
                                                    v20 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v9) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v1 = u(f(v8) * f(v2));
                                                        v2 = u(0.5 * f(v9) + 0.5);
                                                        v0 = u(-f(v0) * f(v8) + 0.0);
                                                        v4 = u(f(v1) * f(v1));
                                                        v20 = u(sqrt(f(v2)));
                                                        v6 = u(2.0 * f(v20));
                                                        v4 = u(f(v0) * f(v0) + f(v4));
                                                        v2 = u(1.0 / sqrt(f(v4)));
                                                        v4 = u(sqrt(f(v4)));
                                                        v6 = u(1.0 / f(v6));
                                                        v1 = u(f(v2) * f(v1));
                                                        v6 = u(f(v4) * f(v6));
                                                        v0 = u(f(v0) * f(v2));
                                                        v4 = u(f(v1) * f(v6));
                                                        v6 = u(f(v0) * f(v6));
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
                                            v4 = u(-f(v0) * f(v0) + 1.0);
                                            v2 = u(frac(f(v3)));
                                            v4 = u(f(v1) * -f(v1) + f(v4));
                                            v2 = u(sin(6.283185307 * f(v2)));
                                            v5 = u(sqrt(f(v4)));
                                            v8 = u(frac(abs(f(v3))));
                                            v4 = u(f(v0) * f(v2));
                                            v19 = u(f(v1) * f(v2));
                                            v6 = u(f(v2) * f(v5));
                                            v20 = u(cos(6.283185307 * f(v8)));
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
                                        v8 = u(f(v3) * f(v1) + f(0x3fc90fdbu));
                                        v6 = u(f(v3) * f(v0) + f(0x3fc90fdbu));
                                        v4 = u(f(0x3c0efa35u) * f(v1));
                                        v5 = u(f(0x3c0efa35u) * f(v0));
                                        v0 = u(f(0x3e22f983u) * f(v8));
                                        v1 = u(f(0x3e22f983u) * f(v6));
                                        v3 = u(f(v3) * f(v2) + f(0x3fc90fdbu));
                                        v4 = u(f(0x3e22f983u) * f(v4));
                                        v5 = u(f(0x3e22f983u) * f(v5));
                                        v2 = u(f(0x3c0efa35u) * f(v2));
                                        v0 = u(frac(f(v0)));
                                        v1 = u(frac(f(v1)));
                                        v6 = u(f(0x3e22f983u) * f(v3));
                                        v8 = u(frac(f(v4)));
                                        v5 = u(frac(f(v5)));
                                        v2 = u(f(0x3e22f983u) * f(v2));
                                        v3 = u(sin(6.283185307 * f(v0)));
                                        v4 = u(sin(6.283185307 * f(v1)));
                                        v0 = u(frac(f(v6)));
                                        v6 = u(sin(6.283185307 * f(v8)));
                                        v8 = u(sin(6.283185307 * f(v5)));
                                        v1 = u(frac(f(v2)));
                                        v2 = u(f(v3) * f(v4));
                                        v0 = u(sin(6.283185307 * f(v0)));
                                        v1 = u(sin(6.283185307 * f(v1)));
                                        v5 = u(f(v3) * f(v8));
                                        v3 = u(f(v6) * f(v4));
                                        v4 = u(f(v0) * f(v2));
                                        v8 = u(f(v6) * f(v8));
                                        v19 = u(f(v0) * f(v5));
                                        v6 = u(f(v0) * f(v3));
                                        v20 = u(f(v1) * f(v2));
                                        v4 = u(f(v8) * f(v1) + f(v4));
                                        v19 = u(f(v3) * f(v1) + f(v19));
                                        v6 = u(f(v5) * f(v1) + f(v6));
                                        v20 = u(f(v8) * f(v0) + f(v20));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v1 = u(f(v16) * f(v6));
                                    v2 = u(f(v4) * f(v17));
                                    v8 = u(f(v19) * f(v18));
                                    v0 = u(-f(v4) * f(v18) + f(v1));
                                    v1 = u(-f(v16) * f(v19) + f(v2));
                                    v8 = u(f(v17) * -f(v6) + f(v8));
                                    v2 = u(f(v16) * f(v20) + f(v8));
                                    v0 = u(f(v17) * f(v20) + f(v0));
                                    v1 = u(f(v18) * f(v20) + f(v1));
                                    v9 = u(-f(v6) * f(v0));
                                    v15 = u(f(v16) * f(v4));
                                    v10 = u(-f(v4) * f(v1));
                                    v8 = u(-f(v19) * f(v2));
                                    v16 = u(f(v19) * f(v1) + f(v9));
                                    v9 = u(f(v19) * f(v17) + f(v15));
                                    v10 = u(f(v2) * f(v6) + f(v10));
                                    v8 = u(f(v0) * f(v4) + f(v8));
                                    v16 = u(f(v2) * f(v20) + f(v16));
                                    v9 = u(f(v18) * f(v6) + f(v9));
                                    v10 = u(f(v0) * f(v20) + f(v10));
                                    v8 = u(f(v1) * f(v20) + f(v8));
                                    v37 = u(f(v9) * f(v4) + f(v16));
                                    v38 = u(f(v9) * f(v19) + f(v10));
                                    v39 = u(f(v9) * f(v6) + f(v8));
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
                                        uint c_out = exec_lo != 0u && (0x2u != v43) ? 1u : 0u;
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
                                            uint c_out = exec_lo != 0u && (0x3u != v43) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v4 = 0x0u;
                                            v24 = 0x0u;
                                            v6 = 0x0u;
                                            v25 = 0x3f800000u;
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
                                                v8 = u(f(v0) * f(v0));
                                                v8 = u(f(v1) * f(v1) + f(v8));
                                                v8 = u(f(v2) * f(v2) + f(v8));
                                                v8 = u(1.0 / sqrt(f(v8)));
                                                v9 = u(f(v8) * f(v1));
                                            }
                                            vcc_lo = 0x3f7fff58u;
                                            {
                                                uint c_out = exec_lo != 0u && (!(f(v9) >=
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
                                                    v25 = 0x0u;
                                                }
                                                {
                                                    uint c_out = exec_lo != 0u && (!(f(v9) <=
                                                        f(vcc_lo))) ? 1u : 0u;
                                                    vcc_lo = c_out;
                                                    vcc_hi = 0u;
                                                    exec_lo = c_out;
                                                }
                                                if (!(exec_lo == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v1 = u(f(v8) * f(v2));
                                                        v2 = u(0.5 * f(v9) + 0.5);
                                                        v0 = u(-f(v0) * f(v8) + 0.0);
                                                        v4 = u(f(v1) * f(v1));
                                                        v25 = u(sqrt(f(v2)));
                                                        v6 = u(2.0 * f(v25));
                                                        v4 = u(f(v0) * f(v0) + f(v4));
                                                        v2 = u(1.0 / sqrt(f(v4)));
                                                        v4 = u(sqrt(f(v4)));
                                                        v6 = u(1.0 / f(v6));
                                                        v1 = u(f(v2) * f(v1));
                                                        v6 = u(f(v4) * f(v6));
                                                        v0 = u(f(v0) * f(v2));
                                                        v4 = u(f(v1) * f(v6));
                                                        v6 = u(f(v0) * f(v6));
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
                                            v4 = u(-f(v0) * f(v0) + 1.0);
                                            v2 = u(frac(f(v3)));
                                            v4 = u(f(v1) * -f(v1) + f(v4));
                                            v2 = u(sin(6.283185307 * f(v2)));
                                            v5 = u(sqrt(f(v4)));
                                            v8 = u(frac(abs(f(v3))));
                                            v4 = u(f(v0) * f(v2));
                                            v24 = u(f(v1) * f(v2));
                                            v6 = u(f(v2) * f(v5));
                                            v25 = u(cos(6.283185307 * f(v8)));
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
                                        v8 = u(f(v3) * f(v1) + f(0x3fc90fdbu));
                                        v6 = u(f(v3) * f(v0) + f(0x3fc90fdbu));
                                        v4 = u(f(0x3c0efa35u) * f(v1));
                                        v5 = u(f(0x3c0efa35u) * f(v0));
                                        v0 = u(f(0x3e22f983u) * f(v8));
                                        v1 = u(f(0x3e22f983u) * f(v6));
                                        v3 = u(f(v3) * f(v2) + f(0x3fc90fdbu));
                                        v4 = u(f(0x3e22f983u) * f(v4));
                                        v5 = u(f(0x3e22f983u) * f(v5));
                                        v2 = u(f(0x3c0efa35u) * f(v2));
                                        v0 = u(frac(f(v0)));
                                        v1 = u(frac(f(v1)));
                                        v6 = u(f(0x3e22f983u) * f(v3));
                                        v8 = u(frac(f(v4)));
                                        v5 = u(frac(f(v5)));
                                        v2 = u(f(0x3e22f983u) * f(v2));
                                        v3 = u(sin(6.283185307 * f(v0)));
                                        v4 = u(sin(6.283185307 * f(v1)));
                                        v0 = u(frac(f(v6)));
                                        v6 = u(sin(6.283185307 * f(v8)));
                                        v8 = u(sin(6.283185307 * f(v5)));
                                        v1 = u(frac(f(v2)));
                                        v2 = u(f(v3) * f(v4));
                                        v0 = u(sin(6.283185307 * f(v0)));
                                        v1 = u(sin(6.283185307 * f(v1)));
                                        v5 = u(f(v3) * f(v8));
                                        v3 = u(f(v6) * f(v4));
                                        v4 = u(f(v0) * f(v2));
                                        v8 = u(f(v6) * f(v8));
                                        v24 = u(f(v0) * f(v5));
                                        v6 = u(f(v0) * f(v3));
                                        v25 = u(f(v1) * f(v2));
                                        v4 = u(f(v8) * f(v1) + f(v4));
                                        v24 = u(f(v3) * f(v1) + f(v24));
                                        v6 = u(f(v5) * f(v1) + f(v6));
                                        v25 = u(f(v8) * f(v0) + f(v25));
                                    }
                                }
                                exec_lo = s0;
                                if (exec_lo != 0u) {
                                    v0 = u(f(v24) * f(v18));
                                    v2 = u(f(v16) * f(v6));
                                    v9 = u(f(v4) * f(v17));
                                    v0 = u(f(v17) * -f(v6) + f(v0));
                                    v1 = u(-f(v4) * f(v18) + f(v2));
                                    v0 = u(f(v25) * f(v16) + f(v0));
                                    v9 = u(f(v24) * -f(v16) + f(v9));
                                    v8 = u(-f(v24) * f(v0));
                                    v2 = u(f(v25) * f(v18) + f(v9));
                                    v19 = u(f(v16) * f(v4));
                                    v1 = u(f(v17) * f(v25) + f(v1));
                                    v10 = u(f(v4) * f(v1) + f(v8));
                                    v16 = u(-f(v4) * f(v2));
                                    v9 = u(-f(v6) * f(v1));
                                    v19 = u(f(v17) * f(v24) + f(v19));
                                    v8 = u(f(v6) * f(v0) + f(v16));
                                    v10 = u(f(v2) * f(v25) + f(v10));
                                    v2 = u(f(v24) * f(v2) + f(v9));
                                    v19 = u(f(v18) * f(v6) + f(v19));
                                    v10 = u(f(v6) * f(v19) + f(v10));
                                    v8 = u(f(v1) * f(v25) + f(v8));
                                    v2 = u(f(v0) * f(v25) + f(v2));
                                    v1 = u(f(v40) * f(v10));
                                    v0 = u(f(v19) * f(v4) + f(v2));
                                    v8 = u(f(v24) * f(v19) + f(v8));
                                    v3 = u(f(v15) * f(v0));
                                    v2 = u(f(v40) * f(v8));
                                    v1 = u(f(v8) * -f(v41) + f(v1));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0x1u == v42) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v3 = u(f(v37) * -f(v1) + f(v3));
                                    v2 = u(f(v10) * f(v41) + f(v2));
                                    v10 = u(f(v3) * f(v38));
                                    v16 = u(f(v38) * f(v2));
                                    v15 = u(f(v1) * f(v15));
                                    v10 = u(f(v2) * f(v39) + f(v10));
                                    v16 = u(f(v39) * -f(v3) + f(v16));
                                    v15 = u(f(v0) * f(v37) + f(v15));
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
                                        v4 = u(f(v10) * f(v22));
                                        v5 = u(f(v20) * f(v16));
                                        v6 = u(f(v15) * f(v21));
                                        v3 = u(-f(v20) * f(v15) + f(v4));
                                        v4 = u(-f(v10) * f(v21) + f(v5));
                                        v6 = u(f(v22) * -f(v16) + f(v6));
                                        v5 = u(f(v10) * f(v23) + f(v6));
                                        v3 = u(f(v23) * f(v16) + f(v3));
                                        v4 = u(f(v23) * f(v15) + f(v4));
                                        v6 = u(-f(v22) * f(v3));
                                        v9 = u(f(v20) * f(v10));
                                        v8 = u(-f(v20) * f(v4));
                                        v2 = u(-f(v21) * f(v5));
                                        v1 = u(f(v22) * f(v5) + f(v8));
                                        v8 = u(f(v20) * f(v3) + f(v2));
                                        v6 = u(f(v4) * f(v21) + f(v6));
                                        v9 = u(f(v21) * f(v16) + f(v9));
                                        v6 = u(f(v5) * f(v23) + f(v6));
                                        v9 = u(f(v22) * f(v15) + f(v9));
                                        v1 = u(f(v3) * f(v23) + f(v1));
                                        v8 = u(f(v4) * f(v23) + f(v8));
                                        v10 = u(f(v20) * f(v9) + f(v6));
                                        v16 = u(f(v9) * f(v21) + f(v1));
                                        v15 = u(f(v9) * f(v22) + f(v8));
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
                                    v3 = u(f(s0) * f(v10));
                                    v5 = u(f(s4) * f(v10));
                                    v3 = u(f(s1) * f(v16) + f(v3));
                                    v2 = u(f(s8) * f(v10));
                                    v3 = u(f(s2) * f(v15) + f(v3));
                                    v5 = u(f(s5) * f(v16) + f(v5));
                                    v4 = u(f(v3) * f(v3));
                                    v5 = u(f(s6) * f(v15) + f(v5));
                                    v2 = u(f(s9) * f(v16) + f(v2));
                                    v1 = u(f(v5) * f(v5) + f(v4));
                                    v2 = u(f(s10) * f(v15) + f(v2));
                                    v1 = u(f(v2) * f(v2) + f(v1));
                                    v1 = u(1.0 / sqrt(f(v1)));
                                    v37 = u(f(v1) * f(v3));
                                    v38 = u(f(v1) * f(v5));
                                    v39 = u(f(v1) * f(v2));
                                }
                            }
                            exec_lo = s16;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v36 * 560u + 464u) >> 2;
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
                                v1 = u(log2(abs(f(v14))));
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
                                    v1 = u(clamp(1.0 - f(v14), 0.0, 1.0));
                                    v1 = u(log2(abs(f(v1))));
                                    v0 = u(-f(v0) * f(v1));
                                    v0 = u(exp2(f(v0)));
                                    v0 = u(1.0 - f(v0));
                                }
                            }
                            exec_lo = vcc_lo;
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v36 * 560u + 480u) >> 2;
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
                                v18 = (vcc_lo & 1u) != 0u ? v11 : v0;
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
                                    v19 = u(f(0x3ec01c14u) * f(v0));
                                    {
                                        uint b_at = (v36 * 560u + 400u) >> 2;
                                        v14 = PfxWord(material, uint(b_at + 0u));
                                        v15 = PfxWord(material, uint(b_at + 1u));
                                        v16 = PfxWord(material, uint(b_at + 2u));
                                        v17 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v36 * 560u + 272u) >> 2;
                                        v0 = PfxWord(material, uint(b_at + 0u));
                                        v1 = PfxWord(material, uint(b_at + 1u));
                                        v2 = PfxWord(material, uint(b_at + 2u));
                                        v3 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v36 * 560u + 336u) >> 2;
                                        v8 = PfxWord(material, uint(b_at + 0u));
                                        v9 = PfxWord(material, uint(b_at + 1u));
                                        v10 = PfxWord(material, uint(b_at + 2u));
                                        v11 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    {
                                        uint b_at = (v36 * 560u + 208u) >> 2;
                                        v4 = PfxWord(material, uint(b_at + 0u));
                                        v5 = PfxWord(material, uint(b_at + 1u));
                                        v6 = PfxWord(material, uint(b_at + 2u));
                                        v7 = PfxWord(material, uint(b_at + 3u));
                                    }
                                    v20 = u(f(v14) - f(v0));
                                    v21 = u(f(v8) - f(v4));
                                    v14 = u(f(v15) - f(v1));
                                    v8 = u(f(v9) - f(v5));
                                    v9 = u(f(v16) - f(v2));
                                    v10 = u(f(v10) - f(v6));
                                    v15 = u(f(v17) - f(v3));
                                    v11 = u(f(v11) - f(v7));
                                    v0 = u(f(v19) * f(v20) + f(v0));
                                    v4 = u(f(v19) * f(v21) + f(v4));
                                    v1 = u(f(v19) * f(v14) + f(v1));
                                    v5 = u(f(v19) * f(v8) + f(v5));
                                    v2 = u(f(v19) * f(v9) + f(v2));
                                    v6 = u(f(v19) * f(v10) + f(v6));
                                    v3 = u(f(v19) * f(v15) + f(v3));
                                    v7 = u(f(v19) * f(v11) + f(v7));
                                    v15 = u(f(v18) * f(v0) + f(v4));
                                    v36 = u(f(v18) * f(v1) + f(v5));
                                    v4 = u(f(v18) * f(v2) + f(v6));
                                    v9 = u(f(v18) * f(v3) + f(v7));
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
                                    v4 = u(1.0 / f(v3));
                                    v4 = u(f(0x4f800000u) * f(v4));
                                    v4 = cvt_u32(f(v4));
                                    v5 = v1 * v4;
                                    v6 = mul_hi_u(v1, v4);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v5 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v7 = 0x0u - v5;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v6)) ? 1u : 0u;
                                    s6 = c_out;
                                    s7 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v5 = (s6 & 1u) != 0u ? v5 : v7;
                                    v6 = mul_hi_u(v5, v4);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v6 > v4) ? 1u : 0u;
                                    if (exec_lo != 0u) v5 = v4 - v6;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v4 > 0xffffffffu - v6) ? 1u : 0u;
                                    if (exec_lo != 0u) v6 = v4 + v6;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v4 = u(float(v0));
                                    v5 = (s6 & 1u) != 0u ? v5 : v6;
                                    v6 = u(1.0 / f(v4));
                                    v6 = u(f(0x4f800000u) * f(v6));
                                    v8 = cvt_u32(f(v6));
                                    v9 = mul_hi_u(v0, v8);
                                    {
                                        uint b_at = (v36 * 560u + 176u) >> 2;
                                        v6 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    {
                                        uint b_at = (v36 * 560u + 192u) >> 2;
                                        v7 = PfxWord(material, uint(b_at + 0u));
                                    }
                                    v10 = v0 * v8;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v9)) ? 1u : 0u;
                                    s6 = c_out;
                                    s7 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v10 > 0x0u) ? 1u : 0u;
                                    if (exec_lo != 0u) v9 = 0x0u - v10;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v9 = (s6 & 1u) != 0u ? v10 : v9;
                                    v10 = mul_hi_u(v9, v8);
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v1)) ? 1u : 0u;
                                    s8 = c_out;
                                    s9 = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v10 > v8) ? 1u : 0u;
                                    if (exec_lo != 0u) v9 = v8 - v10;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 > 0xffffffffu - v10) ? 1u
                                        : 0u;
                                    if (exec_lo != 0u) v8 = v8 + v10;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v8 = (s6 & 1u) != 0u ? v9 : v8;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (int(0x0u) != int(v0)) ? 1u : 0u;
                                    s10 = c_out;
                                    s11 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v9 = u(1.0 / f(v4));
                                    v4 = u(1.0 / f(v3));
                                    v2 = u(f(v6) + f(v2));
                                    v2 = u(f(v18) * f(v7) + f(v2));
                                    v2 = cvt_u32(f(v2));
                                    v5 = mul_hi_u(v5, v2);
                                    v6 = v5 * v1;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v6 > v2) ? 1u : 0u;
                                    if (exec_lo != 0u) v7 = v2 - v6;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v7 >= v1) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v2 >= v6) ? 1u : 0u;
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
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v5, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v5 = 0x0u + v5 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v5, (s6 & 1u)) != 0u) ? 1u
                                        : 0u;
                                    if (exec_lo != 0u) v5 = 0xffffffffu + v5 + (s6 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v5 = (s8 & 1u) != 0u ? v5 : 0xffffffffu;
                                    v6 = mul_hi_u(v8, v5);
                                    v7 = v6 * v0;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v7 > v5) ? 1u : 0u;
                                    if (exec_lo != 0u) v8 = v5 - v7;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v8 >= v0) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v5 >= v7) ? 1u : 0u;
                                    s0 = c_out;
                                    s1 = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v1 = v5 * v1;
                                }
                                {
                                    uint m_out = ((s0 & 1u) & (vcc_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0x0u, v6, (vcc_lo & 1u)) != 0u)
                                        ? 1u : 0u;
                                    if (exec_lo != 0u) v6 = 0x0u + v6 + (vcc_lo & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v6, (s0 & 1u)) != 0u) ? 1u
                                        : 0u;
                                    if (exec_lo != 0u) v6 = 0xffffffffu + v6 + (s0 & 1u);
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v6 = (s10 & 1u) != 0u ? v6 : 0xffffffffu;
                                    v0 = v6 * v0;
                                }
                                {
                                    uint c_out = exec_lo != 0u && (v0 > v5) ? 1u : 0u;
                                    if (exec_lo != 0u) v0 = v5 - v0;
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
                                    v5 = u(float(v2));
                                    v36 = u(f(v1) * f(v9));
                                    v15 = u(f(v5) * f(v4));
                                    v9 = u(f(v9) * f(v1) + f(v9));
                                    v4 = u(f(v4) * f(v5) + f(v4));
                                }
                            }
                            exec_lo = s4;
                            if (exec_lo != 0u) {
                                v3 = u(float(int(v12)));
                                v5 = u(float(int(v13)));
                                v3 = u(f(0x3a800000u) * f(v3));
                                v4 = u(f(v4) - f(v15));
                                v5 = u(f(0x3a800000u) * f(v5));
                                v1 = u(f(v9) - f(v36));
                                v15 = u(f(v3) * f(v4) + f(v15));
                                v36 = u(f(v5) * f(v1) + f(v36));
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
    pfx_position = float4(f(v30), f(v33), 0.5 * (f(v34) - f(v32)), f(v34));
    if (exec_lo != 0u) {
        v0 = 0x0u;
    }
    attr3 = float4(f(v35), f(v0), f(v0), f(v0));
    attr2 = float4(f(v28), f(v29), f(v15), f(v36));
    attr1 = float4(f(v44), f(v45), f(v50), f(v31));
    attr0 = float4(f(v37), f(v38), f(v39), f(v47));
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
