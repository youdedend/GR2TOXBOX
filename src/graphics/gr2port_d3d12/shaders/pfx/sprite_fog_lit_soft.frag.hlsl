// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/sprite_fog_lit_soft.frag.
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
static const uint table_1f24[32] = {
    0x0u, 0x41000000u, 0x40000000u, 0x41200000u, 0x41400000u, 0x40800000u,
    0x41600000u, 0x40c00000u, 0x40400000u, 0x41300000u, 0x3f800000u, 0x41100000u,
    0x41700000u, 0x40e00000u, 0x41500000u, 0x40a00000u, 0x0u, 0x0u,
    0x3f800000u, 0x0u, 0x3f800000u, 0x0u, 0x0u, 0x0u,
    0x3f800000u, 0x3f800000u, 0x0u, 0x0u, 0x0u, 0x3f800000u,
    0x0u, 0x0u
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
static float4 attr7;
static float4 attr8;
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
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u, v36 = 0u, v37 = 0u, v38 = 0u, v39 = 0u;
    uint v40 = 0u, v41 = 0u, v42 = 0u, v43 = 0u, v44 = 0u, v45 = 0u, v46 = 0u, v47 = 0u;
    uint v48 = 0u, v49 = 0u, v50 = 0u, v51 = 0u, v52 = 0u, v53 = 0u, v54 = 0u, v55 = 0u;
    uint v56 = 0u, v57 = 0u, v58 = 0u, v59 = 0u, v60 = 0u, v61 = 0u, v62 = 0u, v63 = 0u;
    uint v64 = 0u, v65 = 0u, v66 = 0u, v67 = 0u, v68 = 0u, v69 = 0u, v70 = 0u, v71 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s8 = 0u, s9 = 0u;
    uint s10 = 0u, s11 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u;
    uint s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u;
    uint s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u;
    uint s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u, s40 = 0u, s41 = 0u;
    uint s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s46 = 0u, s47 = 0u, s48 = 0u, s49 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef material = material_address;
    ArenaRef point_lights = point_lights_address;
    ArenaRef fog = fog_address;
    ArenaRef light = light_address;
    ArenaRef light_grid = light_grid_address;
    ArenaRef draw_block = ArenaAdd(draws_address, draw_index * 1192u);
    uint texture0 = PfxWord(draw_block, uint(88));
    uint texture1 = PfxWord(draw_block, uint(89));
    uint texture2 = PfxWord(draw_block, uint(90));
    uint texture3 = PfxWord(draw_block, uint(91));
    float2 target_size = float2(PfxTexSize(depth_texture));
    v2 = u(pfx_frag_coord.x * f(PfxWord(draw_block, uint(64))) / target_size.x);
    v3 = u(pfx_frag_coord.y * f(PfxWord(draw_block, uint(65))) / target_size.y);
    v4 = u(1.0 - pfx_frag_coord.z);
    m0 = s14;
    s48 = exec_lo;
    s49 = 0u;
    exec_lo = exec_lo;
    scc = 1u;
    if (exec_lo != 0u) {
        v7 = u(attr8.y);
        v6 = u(attr8.z);
    }
    s32 = PfxWord(draw_block, uint(84));
    s33 = PfxWord(draw_block, uint(85));
    s34 = PfxWord(draw_block, uint(86));
    s35 = PfxWord(draw_block, uint(87));
    if (exec_lo != 0u) {
        v71 = u(attr2.x);
        v63 = u(attr2.y);
        v54 = abs_diff(s35, 0x0u) + v7;
        {
            uint b_at = (v54 * 560u + 528u) >> 2;
            v7 = PfxWord(material, uint(b_at + 0u));
        }
        v68 = u(attr6.w);
        v69 = u(attr8.x);
        v70 = abs_diff(v7, 0x0u) + v6;
        {
            uint b_at = (v70 * 560u + 508u) >> 2;
            v6 = PfxWord(material, uint(b_at + 0u));
        }
        {
            uint b_at = (v70 * 560u + 16u) >> 2;
            v46 = PfxWord(material, uint(b_at + 0u));
            v47 = PfxWord(material, uint(b_at + 1u));
            v48 = PfxWord(material, uint(b_at + 2u));
            v49 = PfxWord(material, uint(b_at + 3u));
        }
        {
            uint b_at = (v70 * 560u + 112u) >> 2;
            v66 = PfxWord(material, uint(b_at + 0u));
            v67 = PfxWord(material, uint(b_at + 1u));
        }
        {
            uint b_at = (v70 * 560u + 96u) >> 2;
            v58 = PfxWord(material, uint(b_at + 0u));
            v59 = PfxWord(material, uint(b_at + 1u));
            v60 = PfxWord(material, uint(b_at + 2u));
        }
        {
            uint b_at = (v70 * 560u) >> 2;
            v64 = PfxWord(material, uint(b_at + 0u));
            v65 = PfxWord(material, uint(b_at + 1u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (0x0u < v6) ? 1u : 0u;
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
            v6 = abs_diff(v6, 0x0u) + v69;
            v7 = v6 >> (0xbu & 31u);
            v7 = v7 << (0x6u & 31u);
            v7 = u(float(v7));
            v8 = u(clamp(max(0.0, f(v68)), 0.0, 1.0));
            v9 = 0x7ffu & v6;
            v6 = u(f(v8) * f(0x427c0000u) + f(v7));
            v8 = u(float(v9));
            v9 = 0x3a000000u;
        }
        vcc_hi = 0x39800000u;
        if (exec_lo != 0u) {
            v7 = 0x3a800000u;
        }
        vcc_lo = 0x3a000000u;
        if (exec_lo != 0u) {
            v7 = u(clamp(f(v7) * f(v6) + f(vcc_lo), 0.0, 1.0));
            v6 = u(clamp(f(v9) * f(v8) + f(vcc_hi), 0.0, 1.0));
            {
                float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v6),
                    f(v7)), 0.0);
                v66 = u(t_out.x);
                v67 = u(t_out.y);
            }
        }
    }
    exec_lo = s14;
    s14 = 0x34000000u;
    {
        uint c_out = exec_lo != 0u && (f(s14) > f(v67)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v6 = u(med3(0.0, f(v67), 2.0));
        v6 = u(-1.0 + f(v6));
        v67 = (vcc_lo & 1u) != 0u ? 0x0u : v6;
        v6 = 0x3f800000u;
    }
    vcc_lo = s_bfe_u(s34, 0x10003u);
    scc = vcc_lo != 0u ? 1u : 0u;
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v7 = 0x3f800000u;
        v8 = 0x3f800000u;
        v9 = 0x3f800000u;
        v10 = 0x3f800000u;
        v11 = 0x3f800000u;
        v12 = 0x3f800000u;
        v13 = 0x3f800000u;
        v14 = 0x3f800000u;
        v15 = 0x3f800000u;
        v16 = 0x3f800000u;
        v17 = 0x3f800000u;
        v18 = 0x3f800000u;
        v19 = 0x3f800000u;
        v20 = 0x3f800000u;
        v21 = 0x3f800000u;
        v22 = 0x3f800000u;
        v23 = 0x3f800000u;
        v24 = 0x3f800000u;
        v25 = 0x3f800000u;
        v26 = 0x3f800000u;
        v27 = 0x3f800000u;
        v28 = 0x3f800000u;
        v29 = 0x3f800000u;
        v30 = 0x3f800000u;
        v31 = 0x3f800000u;
        v32 = 0x3f800000u;
        v33 = 0x3f800000u;
        v34 = 0x3f800000u;
        v35 = 0x3f800000u;
        v36 = 0x3f800000u;
        v37 = 0x3f800000u;
        v38 = 0x3f800000u;
        v39 = 0x3f800000u;
        v40 = 0x3f800000u;
        v41 = 0x3f800000u;
        v42 = 0x3f800000u;
        v43 = 0x3f800000u;
        v44 = 0x3f800000u;
        v45 = 0x3f800000u;
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v6 = bfe_u(v5, 0x8u, 0x1u);
            v62 = (0x1u & v6) | (~0x1u & v71);
            v61 = 0x0u;
            v6 = 0x3f800000u;
            v7 = 0x3f800000u;
            v8 = 0x3f800000u;
            {
                float4 t_out = PfxSampleBias(texture0, SMP_LINEAR_REPEAT, float2(f(v62), f(v63)), f(v61));
                v9 = u(t_out.x);
            }
        }
    } else {
        if (exec_lo != 0u) {
            v6 = bfe_u(v5, 0x8u, 0x1u);
            v7 = (0x1u & v6) | (~0x1u & v71);
            v6 = 0x0u;
            v8 = v63;
            {
                float4 t_out = PfxSampleBias(texture0, SMP_LINEAR_REPEAT, float2(f(v7), f(v8)), f(v6));
                v6 = u(t_out.x);
                v7 = u(t_out.y);
                v8 = u(t_out.z);
                v9 = u(t_out.w);
            }
        }
    }
    if (exec_lo != 0u) {
        v10 = u(f(0x3e59b3d0u) * f(v6));
        v12 = u(f(v7) * f(0x3f371759u) + f(v10));
    }
    vcc_lo = s_bfe_u(s34, 0x10002u);
    scc = vcc_lo != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v12 = u(f(v8) * f(0x3d93dd98u) + f(v12));
        {
            uint b_at = (v54 * 560u) >> 2;
            v18 = PfxWord(material, uint(b_at + 0u));
            v19 = PfxWord(material, uint(b_at + 1u));
            v20 = PfxWord(material, uint(b_at + 2u));
            v21 = PfxWord(material, uint(b_at + 3u));
        }
        v41 = u(2.0 * f(v6) + -1.0);
        v11 = u(attr3.x);
        v40 = u(2.0 * f(v7) + -1.0);
        v14 = u(attr3.y);
    }
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v38 = u(f(v9) * f(v12));
        v11 = u(f(v41) * f(v19) + f(v11));
        v14 = u(f(v40) * f(v19) + f(v14));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v10 = bfe_u(v5, 0x8u, 0x1u);
            v13 = (0x1u & v10) | (~0x1u & v11);
            v12 = 0x0u;
            v10 = 0x3f800000u;
            v11 = 0x3f800000u;
            {
                float4 t_out = PfxSampleBias(texture1, SMP_LINEAR_REPEAT, float2(f(v13), f(v14)), f(v12));
                v13 = u(t_out.x);
            }
            v12 = 0x3f800000u;
        }
    } else {
        if (exec_lo != 0u) {
            v10 = bfe_u(v5, 0x8u, 0x1u);
            v11 = (0x1u & v10) | (~0x1u & v11);
            v10 = 0x0u;
            v12 = v14;
            {
                float4 t_out = PfxSampleBias(texture1, SMP_LINEAR_REPEAT, float2(f(v11), f(v12)), f(v10));
                v10 = u(t_out.x);
                v11 = u(t_out.y);
                v12 = u(t_out.z);
                v13 = u(t_out.w);
            }
        }
    }
    if (exec_lo != 0u) {
        v16 = u(f(0x3e59b3d0u) * f(v10));
        v16 = u(f(v11) * f(0x3f371759u) + f(v16));
        v15 = u(attr4.x);
        v17 = u(attr4.y);
        {
            uint b_at = (v54 * 560u + 16u) >> 2;
            v50 = PfxWord(material, uint(b_at + 0u));
            v51 = PfxWord(material, uint(b_at + 1u));
            v52 = PfxWord(material, uint(b_at + 2u));
            v53 = PfxWord(material, uint(b_at + 3u));
        }
    }
    vcc_lo = s_bfe_u(s34, 0x10001u);
    scc = vcc_lo != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v16 = u(f(v12) * f(0x3d93dd98u) + f(v16));
        v14 = u(f(v20) * f(v41) + f(v15));
        v19 = u(2.0 * f(v10) + -1.0);
    }
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v17 = u(f(v40) * f(v20) + f(v17));
        v20 = u(2.0 * f(v11) + -1.0);
        v39 = u(f(v13) * f(v16));
        v18 = u(f(v52) * f(v20) + f(v17));
        v14 = u(f(v19) * f(v52) + f(v14));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v15 = bfe_u(v5, 0x8u, 0x1u);
            v17 = (0x1u & v15) | (~0x1u & v14);
            v16 = 0x0u;
            v14 = 0x3f800000u;
            v15 = 0x3f800000u;
            {
                float4 t_out = PfxSampleBias(texture2, SMP_LINEAR_REPEAT, float2(f(v17), f(v18)), f(v16));
                v17 = u(t_out.x);
            }
            v16 = 0x3f800000u;
        }
    } else {
        if (exec_lo != 0u) {
            v15 = bfe_u(v5, 0x8u, 0x1u);
            v15 = (0x1u & v15) | (~0x1u & v14);
            v14 = 0x0u;
            v16 = v18;
            {
                float4 t_out = PfxSampleBias(texture2, SMP_LINEAR_REPEAT, float2(f(v15), f(v16)), f(v14));
                v14 = u(t_out.x);
                v15 = u(t_out.y);
                v16 = u(t_out.z);
                v17 = u(t_out.w);
            }
        }
    }
    if (exec_lo != 0u) {
        v51 = u(attr5.x);
        v50 = u(attr5.y);
        v18 = u(f(0x3e59b3d0u) * f(v14));
        v18 = u(f(v15) * f(0x3f371759u) + f(v18));
        {
            uint b_at = (v54 * 560u + 32u) >> 2;
            v54 = PfxWord(material, uint(b_at + 0u));
            v55 = PfxWord(material, uint(b_at + 1u));
            v56 = PfxWord(material, uint(b_at + 2u));
            v57 = PfxWord(material, uint(b_at + 3u));
        }
    }
    {
        uint r_out = s34 & 0x1u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v51 = u(f(v41) * f(v21) + f(v51));
        v50 = u(f(v40) * f(v21) + f(v50));
        v21 = u(2.0 * f(v14) + -1.0);
        v41 = u(2.0 * f(v15) + -1.0);
        v18 = u(f(v16) * f(0x3d93dd98u) + f(v18));
    }
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v51 = u(f(v19) * f(v53) + f(v51));
        v50 = u(f(v20) * f(v53) + f(v50));
        v40 = u(f(v17) * f(v18));
        v52 = u(f(v57) * f(v41) + f(v50));
        v51 = u(f(v21) * f(v57) + f(v51));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v5 = bfe_u(v5, 0x8u, 0x1u);
            v51 = (0x1u & v5) | (~0x1u & v51);
            v50 = 0x0u;
            v18 = 0x3f800000u;
            v19 = 0x3f800000u;
            v20 = 0x3f800000u;
            {
                float4 t_out = PfxSampleBias(texture3, SMP_LINEAR_REPEAT, float2(f(v51), f(v52)), f(v50));
                v21 = u(t_out.x);
            }
        }
    } else {
        if (exec_lo != 0u) {
            v5 = bfe_u(v5, 0x8u, 0x1u);
            v19 = (0x1u & v5) | (~0x1u & v51);
            v18 = 0x0u;
            v20 = v52;
            {
                float4 t_out = PfxSampleBias(texture3, SMP_LINEAR_REPEAT, float2(f(v19), f(v20)), f(v18));
                v18 = u(t_out.x);
                v19 = u(t_out.y);
                v20 = u(t_out.z);
                v21 = u(t_out.w);
            }
        }
    }
    vcc_lo = s_bfe_u(s32, 0x3000fu);
    scc = vcc_lo != 0u ? 1u : 0u;
    s15 = m0;
    m0 = vcc_lo;
    vcc_hi = 0x4u * vcc_lo;
    vcc_lo = s_bfe_u(s33, 0x3001bu);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    if (exec_lo != 0u) {
        v5 = u(f(0x3e59b3d0u) * f(v18));
        v5 = u(f(v19) * f(0x3f371759u) + f(v5));
        v5 = u(f(v20) * f(0x3d93dd98u) + f(v5));
        v41 = u(f(v21) * f(v5));
        switch (m0) {
            case 0u: v50 = v38;
            break;
            case 1u: v50 = v39;
            break;
            case 2u: v50 = v40;
            break;
            case 3u: v50 = v41;
            break;
            case 4u: v50 = v42;
            break;
            case 5u: v50 = v43;
            break;
            case 6u: v50 = v44;
            break;
            case 7u: v50 = v45;
            break;
            default: v50 = 0u;
            break;
        }
    }
    m0 = s15;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s15 = r_out;
    }
    vcc_lo = s_bfe_u(s32, 0x3000cu);
    scc = vcc_lo != 0u ? 1u : 0u;
    s16 = table_1f24[(s15 >> 2) + 0u];
    s17 = table_1f24[(s15 >> 2) + 1u];
    s18 = table_1f24[(s15 >> 2) + 2u];
    s19 = table_1f24[(s15 >> 2) + 3u];
    s15 = m0;
    s15 = s15;
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v54 = v9;
            break;
            case 4u: v54 = v13;
            break;
            case 8u: v54 = v17;
            break;
            case 12u: v54 = v21;
            break;
            case 16u: v54 = v25;
            break;
            case 20u: v54 = v29;
            break;
            case 24u: v54 = v33;
            break;
            case 28u: v54 = v37;
            break;
            default: v54 = 0u;
            break;
        }
    }
    vcc_hi = 0x4u * vcc_lo;
    if (exec_lo != 0u) {
        v57 = s17;
        switch (m0) {
            case 0u: v52 = v6;
            break;
            case 4u: v52 = v10;
            break;
            case 8u: v52 = v14;
            break;
            case 12u: v52 = v18;
            break;
            case 16u: v52 = v22;
            break;
            case 20u: v52 = v26;
            break;
            case 24u: v52 = v30;
            break;
            case 28u: v52 = v34;
            break;
            default: v52 = 0u;
            break;
        }
        v57 = u(f(v54) * f(s17) + -f(v57));
        v54 = s16;
        v54 = u(f(s16) * f(v52) + -f(v54));
        v61 = u(1.0 - f(s16));
        switch (m0) {
            case 0u: v53 = v7;
            break;
            case 4u: v53 = v11;
            break;
            case 8u: v53 = v15;
            break;
            case 12u: v53 = v19;
            break;
            case 16u: v53 = v23;
            break;
            case 20u: v53 = v27;
            break;
            case 24u: v53 = v31;
            break;
            case 28u: v53 = v35;
            break;
            default: v53 = 0u;
            break;
        }
        v55 = u(f(s16) * f(v53) + f(v61));
        v56 = u(1.0 + f(v57));
        v53 = u(1.0 - f(s18));
        v51 = u(1.0 + f(v54));
        switch (m0) {
            case 0u: v5 = v8;
            break;
            case 4u: v5 = v12;
            break;
            case 8u: v5 = v16;
            break;
            case 12u: v5 = v20;
            break;
            case 16u: v5 = v24;
            break;
            case 20u: v5 = v28;
            break;
            case 24u: v5 = v32;
            break;
            case 28u: v5 = v36;
            break;
            default: v5 = 0u;
            break;
        }
    }
    m0 = vcc_lo;
    vcc_lo = s_bfe_u(s33, 0x30018u);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v42 = v38;
            break;
            case 1u: v42 = v39;
            break;
            case 2u: v42 = v40;
            break;
            case 3u: v42 = v41;
            break;
            case 4u: v42 = v42;
            break;
            case 5u: v42 = v43;
            break;
            case 6u: v42 = v44;
            break;
            case 7u: v42 = v45;
            break;
            default: v42 = 0u;
            break;
        }
    }
    m0 = s15;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s15 = r_out;
    }
    s20 = table_1f24[(s15 >> 2) + 0u];
    s21 = table_1f24[(s15 >> 2) + 1u];
    s22 = table_1f24[(s15 >> 2) + 2u];
    s23 = table_1f24[(s15 >> 2) + 3u];
    vcc_lo = s_bfe_u(s33, 0x30015u);
    scc = vcc_lo != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v52 = u(f(s18) * f(v50));
    }
    scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
    s15 = m0;
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        v54 = s21;
        v62 = s20;
        switch (m0) {
            case 0u: v57 = v6;
            break;
            case 4u: v57 = v10;
            break;
            case 8u: v57 = v14;
            break;
            case 12u: v57 = v18;
            break;
            case 16u: v57 = v22;
            break;
            case 20u: v57 = v26;
            break;
            case 24u: v57 = v30;
            break;
            case 28u: v57 = v34;
            break;
            default: v57 = 0u;
            break;
        }
        v62 = u(f(s20) * f(v57) + -f(v62));
        v57 = u(f(s22) * f(v42));
        v61 = u(f(s16) * f(v5) + f(v61));
        v51 = u(-f(s18) * f(v51) + f(v51));
        v5 = u(f(v53) * f(v55) + f(v52));
        switch (m0) {
            case 0u: v55 = v8;
            break;
            case 4u: v55 = v12;
            break;
            case 8u: v55 = v16;
            break;
            case 12u: v55 = v20;
            break;
            case 16u: v55 = v24;
            break;
            case 20u: v55 = v28;
            break;
            case 24u: v55 = v32;
            break;
            case 28u: v55 = v36;
            break;
            default: v55 = 0u;
            break;
        }
        v51 = u(f(s18) * f(v50) + f(v51));
        v50 = u(f(v53) * f(v56) + f(v52));
        switch (m0) {
            case 0u: v56 = v7;
            break;
            case 4u: v56 = v11;
            break;
            case 8u: v56 = v15;
            break;
            case 12u: v56 = v19;
            break;
            case 16u: v56 = v23;
            break;
            case 20u: v56 = v27;
            break;
            case 24u: v56 = v31;
            break;
            case 28u: v56 = v35;
            break;
            default: v56 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v22 = v9;
            break;
            case 4u: v22 = v13;
            break;
            case 8u: v22 = v17;
            break;
            case 12u: v22 = v21;
            break;
            case 16u: v22 = v25;
            break;
            case 20u: v22 = v29;
            break;
            case 24u: v22 = v33;
            break;
            case 28u: v22 = v37;
            break;
            default: v22 = 0u;
            break;
        }
        v54 = u(f(v22) * f(s21) + -f(v54));
        v25 = u(1.0 - f(s22));
        v23 = u(1.0 + f(v54));
        v54 = u(1.0 + f(v62));
        v54 = u(-f(s22) * f(v54) + f(v54));
        v22 = u(f(v53) * f(v61) + f(v52));
        v23 = u(f(v25) * f(v23) + f(v57));
        v42 = u(f(v42) * f(s22) + f(v54));
        v54 = u(1.0 - f(s20));
        v53 = u(f(s20) * f(v56) + f(v54));
        v54 = u(f(s20) * f(v55) + f(v54));
        v52 = u(f(v25) * f(v53) + f(v57));
    }
    m0 = s15;
    if (exec_lo != 0u) {
        v57 = u(f(v54) * f(v25) + f(v57));
    }
    if (!(scc == 0u)) {
        scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v55 = 0x3f800000u;
            }
            scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v54 = 0x3f800000u;
                v24 = 0x3f800000u;
                v25 = 0x3f800000u;
            }
            if (!(scc != 0u)) {
                if (exec_lo != 0u) {
                    v55 = u(f(v51) * f(v42));
                    v54 = u(f(v5) * f(v52));
                    v24 = u(f(v22) * f(v57));
                    v25 = u(f(v50) * f(v23));
                }
            }
        } else {
            if (exec_lo != 0u) {
                v55 = u(f(v51) * f(v50) + f(v42));
                v54 = u(f(v5) * f(v50) + f(v52));
                v24 = u(f(v22) * f(v50) + f(v57));
                v25 = u(f(v50) + f(v23));
            }
        }
    } else {
        if (exec_lo != 0u) {
            v25 = u(1.0 - f(v50));
            v55 = u(f(v51) * f(v50));
            v54 = u(f(v5) * f(v50));
            v24 = u(f(v22) * f(v50));
            v55 = u(f(v25) * f(v42) + f(v55));
            v54 = u(f(v25) * f(v52) + f(v54));
            v24 = u(f(v25) * f(v57) + f(v24));
            v25 = u(f(v23) * f(v25) + f(v50));
        }
    }
    vcc_lo = s_bfe_u(s32, 0x30009u);
    scc = vcc_lo != 0u ? 1u : 0u;
    s15 = m0;
    m0 = vcc_lo;
    vcc_hi = 0x4u * vcc_lo;
    vcc_lo = s_bfe_u(s33, 0x30012u);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    if (exec_lo != 0u) {
        v22 = u(clamp(max(0.0, f(v55)), 0.0, 1.0));
        v23 = u(clamp(max(0.0, f(v54)), 0.0, 1.0));
        v24 = u(clamp(max(0.0, f(v24)), 0.0, 1.0));
        v25 = u(clamp(max(0.0, f(v25)), 0.0, 1.0));
        v5 = u(f(0x3e59b3d0u) * f(v22));
        v5 = u(f(v23) * f(0x3f371759u) + f(v5));
        v5 = u(f(v24) * f(0x3d93dd98u) + f(v5));
        v42 = u(f(v25) * f(v5));
        switch (m0) {
            case 0u: v50 = v38;
            break;
            case 1u: v50 = v39;
            break;
            case 2u: v50 = v40;
            break;
            case 3u: v50 = v41;
            break;
            case 4u: v50 = v42;
            break;
            case 5u: v50 = v43;
            break;
            case 6u: v50 = v44;
            break;
            case 7u: v50 = v45;
            break;
            default: v50 = 0u;
            break;
        }
    }
    m0 = s15;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s15 = r_out;
    }
    vcc_lo = s_bfe_u(s32, 0x30006u);
    scc = vcc_lo != 0u ? 1u : 0u;
    s16 = table_1f24[(s15 >> 2) + 0u];
    s17 = table_1f24[(s15 >> 2) + 1u];
    s18 = table_1f24[(s15 >> 2) + 2u];
    s19 = table_1f24[(s15 >> 2) + 3u];
    s15 = m0;
    s15 = s15;
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v54 = v9;
            break;
            case 4u: v54 = v13;
            break;
            case 8u: v54 = v17;
            break;
            case 12u: v54 = v21;
            break;
            case 16u: v54 = v25;
            break;
            case 20u: v54 = v29;
            break;
            case 24u: v54 = v33;
            break;
            case 28u: v54 = v37;
            break;
            default: v54 = 0u;
            break;
        }
    }
    vcc_hi = 0x4u * vcc_lo;
    if (exec_lo != 0u) {
        v57 = s17;
        switch (m0) {
            case 0u: v52 = v6;
            break;
            case 4u: v52 = v10;
            break;
            case 8u: v52 = v14;
            break;
            case 12u: v52 = v18;
            break;
            case 16u: v52 = v22;
            break;
            case 20u: v52 = v26;
            break;
            case 24u: v52 = v30;
            break;
            case 28u: v52 = v34;
            break;
            default: v52 = 0u;
            break;
        }
        v57 = u(f(v54) * f(s17) + -f(v57));
        v54 = s16;
        v54 = u(f(s16) * f(v52) + -f(v54));
        v61 = u(1.0 - f(s16));
        switch (m0) {
            case 0u: v53 = v7;
            break;
            case 4u: v53 = v11;
            break;
            case 8u: v53 = v15;
            break;
            case 12u: v53 = v19;
            break;
            case 16u: v53 = v23;
            break;
            case 20u: v53 = v27;
            break;
            case 24u: v53 = v31;
            break;
            case 28u: v53 = v35;
            break;
            default: v53 = 0u;
            break;
        }
        v55 = u(f(s16) * f(v53) + f(v61));
        v56 = u(1.0 + f(v57));
        v53 = u(1.0 - f(s18));
        v51 = u(1.0 + f(v54));
        switch (m0) {
            case 0u: v5 = v8;
            break;
            case 4u: v5 = v12;
            break;
            case 8u: v5 = v16;
            break;
            case 12u: v5 = v20;
            break;
            case 16u: v5 = v24;
            break;
            case 20u: v5 = v28;
            break;
            case 24u: v5 = v32;
            break;
            case 28u: v5 = v36;
            break;
            default: v5 = 0u;
            break;
        }
    }
    m0 = vcc_lo;
    vcc_lo = s_bfe_u(s33, 0x3000fu);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v43 = v38;
            break;
            case 1u: v43 = v39;
            break;
            case 2u: v43 = v40;
            break;
            case 3u: v43 = v41;
            break;
            case 4u: v43 = v42;
            break;
            case 5u: v43 = v43;
            break;
            case 6u: v43 = v44;
            break;
            case 7u: v43 = v45;
            break;
            default: v43 = 0u;
            break;
        }
    }
    m0 = s15;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s15 = r_out;
    }
    s20 = table_1f24[(s15 >> 2) + 0u];
    s21 = table_1f24[(s15 >> 2) + 1u];
    s22 = table_1f24[(s15 >> 2) + 2u];
    s23 = table_1f24[(s15 >> 2) + 3u];
    vcc_lo = s_bfe_u(s33, 0x3000cu);
    scc = vcc_lo != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v52 = u(f(s18) * f(v50));
    }
    scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
    s15 = m0;
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        v54 = s21;
        v62 = s20;
        switch (m0) {
            case 0u: v57 = v6;
            break;
            case 4u: v57 = v10;
            break;
            case 8u: v57 = v14;
            break;
            case 12u: v57 = v18;
            break;
            case 16u: v57 = v22;
            break;
            case 20u: v57 = v26;
            break;
            case 24u: v57 = v30;
            break;
            case 28u: v57 = v34;
            break;
            default: v57 = 0u;
            break;
        }
        v62 = u(f(s20) * f(v57) + -f(v62));
        v57 = u(f(s22) * f(v43));
        v61 = u(f(s16) * f(v5) + f(v61));
        v51 = u(-f(s18) * f(v51) + f(v51));
        v5 = u(f(v53) * f(v55) + f(v52));
        switch (m0) {
            case 0u: v55 = v8;
            break;
            case 4u: v55 = v12;
            break;
            case 8u: v55 = v16;
            break;
            case 12u: v55 = v20;
            break;
            case 16u: v55 = v24;
            break;
            case 20u: v55 = v28;
            break;
            case 24u: v55 = v32;
            break;
            case 28u: v55 = v36;
            break;
            default: v55 = 0u;
            break;
        }
        v51 = u(f(s18) * f(v50) + f(v51));
        v50 = u(f(v53) * f(v56) + f(v52));
        switch (m0) {
            case 0u: v56 = v7;
            break;
            case 4u: v56 = v11;
            break;
            case 8u: v56 = v15;
            break;
            case 12u: v56 = v19;
            break;
            case 16u: v56 = v23;
            break;
            case 20u: v56 = v27;
            break;
            case 24u: v56 = v31;
            break;
            case 28u: v56 = v35;
            break;
            default: v56 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v26 = v9;
            break;
            case 4u: v26 = v13;
            break;
            case 8u: v26 = v17;
            break;
            case 12u: v26 = v21;
            break;
            case 16u: v26 = v25;
            break;
            case 20u: v26 = v29;
            break;
            case 24u: v26 = v33;
            break;
            case 28u: v26 = v37;
            break;
            default: v26 = 0u;
            break;
        }
        v54 = u(f(v26) * f(s21) + -f(v54));
        v29 = u(1.0 - f(s22));
        v27 = u(1.0 + f(v54));
        v54 = u(1.0 + f(v62));
        v54 = u(-f(s22) * f(v54) + f(v54));
        v26 = u(f(v53) * f(v61) + f(v52));
        v27 = u(f(v29) * f(v27) + f(v57));
        v43 = u(f(v43) * f(s22) + f(v54));
        v54 = u(1.0 - f(s20));
        v53 = u(f(s20) * f(v56) + f(v54));
        v54 = u(f(s20) * f(v55) + f(v54));
        v52 = u(f(v29) * f(v53) + f(v57));
    }
    m0 = s15;
    if (exec_lo != 0u) {
        v57 = u(f(v54) * f(v29) + f(v57));
    }
    if (!(scc == 0u)) {
        scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v55 = 0x3f800000u;
            }
            scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v54 = 0x3f800000u;
                v28 = 0x3f800000u;
                v29 = 0x3f800000u;
            }
            if (!(scc != 0u)) {
                if (exec_lo != 0u) {
                    v55 = u(f(v51) * f(v43));
                    v54 = u(f(v5) * f(v52));
                    v28 = u(f(v26) * f(v57));
                    v29 = u(f(v50) * f(v27));
                }
            }
        } else {
            if (exec_lo != 0u) {
                v55 = u(f(v51) * f(v50) + f(v43));
                v54 = u(f(v5) * f(v50) + f(v52));
                v28 = u(f(v26) * f(v50) + f(v57));
                v29 = u(f(v50) + f(v27));
            }
        }
    } else {
        if (exec_lo != 0u) {
            v29 = u(1.0 - f(v50));
            v55 = u(f(v51) * f(v50));
            v54 = u(f(v5) * f(v50));
            v28 = u(f(v26) * f(v50));
            v55 = u(f(v29) * f(v43) + f(v55));
            v54 = u(f(v29) * f(v52) + f(v54));
            v28 = u(f(v29) * f(v57) + f(v28));
            v29 = u(f(v27) * f(v29) + f(v50));
        }
    }
    vcc_lo = s_bfe_u(s32, 0x30003u);
    scc = vcc_lo != 0u ? 1u : 0u;
    s15 = m0;
    m0 = vcc_lo;
    vcc_hi = 0x4u * vcc_lo;
    vcc_lo = s_bfe_u(s33, 0x30009u);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    if (exec_lo != 0u) {
        v26 = u(clamp(max(0.0, f(v55)), 0.0, 1.0));
        v5 = u(f(0x3e59b3d0u) * f(v26));
        v27 = u(clamp(max(0.0, f(v54)), 0.0, 1.0));
        v5 = u(f(v27) * f(0x3f371759u) + f(v5));
        v28 = u(clamp(max(0.0, f(v28)), 0.0, 1.0));
        v29 = u(clamp(max(0.0, f(v29)), 0.0, 1.0));
        v5 = u(f(v28) * f(0x3d93dd98u) + f(v5));
        v43 = u(f(v29) * f(v5));
        switch (m0) {
            case 0u: v5 = v38;
            break;
            case 1u: v5 = v39;
            break;
            case 2u: v5 = v40;
            break;
            case 3u: v5 = v41;
            break;
            case 4u: v5 = v42;
            break;
            case 5u: v5 = v43;
            break;
            case 6u: v5 = v44;
            break;
            case 7u: v5 = v45;
            break;
            default: v5 = 0u;
            break;
        }
    }
    m0 = s15;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s15 = r_out;
    }
    {
        uint r_out = s32 & 0x7u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    s16 = table_1f24[(s15 >> 2) + 0u];
    s17 = table_1f24[(s15 >> 2) + 1u];
    s18 = table_1f24[(s15 >> 2) + 2u];
    s19 = table_1f24[(s15 >> 2) + 3u];
    s15 = m0;
    s15 = s15;
    m0 = vcc_hi;
    vcc_hi = 0x4u * vcc_lo;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v55 = v6;
            break;
            case 4u: v55 = v10;
            break;
            case 8u: v55 = v14;
            break;
            case 12u: v55 = v18;
            break;
            case 16u: v55 = v22;
            break;
            case 20u: v55 = v26;
            break;
            case 24u: v55 = v30;
            break;
            case 28u: v55 = v34;
            break;
            default: v55 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v53 = v9;
            break;
            case 4u: v53 = v13;
            break;
            case 8u: v53 = v17;
            break;
            case 12u: v53 = v21;
            break;
            case 16u: v53 = v25;
            break;
            case 20u: v53 = v29;
            break;
            case 24u: v53 = v33;
            break;
            case 28u: v53 = v37;
            break;
            default: v53 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v52 = v7;
            break;
            case 4u: v52 = v11;
            break;
            case 8u: v52 = v15;
            break;
            case 12u: v52 = v19;
            break;
            case 16u: v52 = v23;
            break;
            case 20u: v52 = v27;
            break;
            case 24u: v52 = v31;
            break;
            case 28u: v52 = v35;
            break;
            default: v52 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v51 = v8;
            break;
            case 4u: v51 = v12;
            break;
            case 8u: v51 = v16;
            break;
            case 12u: v51 = v20;
            break;
            case 16u: v51 = v24;
            break;
            case 20u: v51 = v28;
            break;
            case 24u: v51 = v32;
            break;
            case 28u: v51 = v36;
            break;
            default: v51 = 0u;
            break;
        }
    }
    m0 = vcc_lo;
    vcc_lo = s_bfe_u(s33, 0x30006u);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v44 = v38;
            break;
            case 1u: v44 = v39;
            break;
            case 2u: v44 = v40;
            break;
            case 3u: v44 = v41;
            break;
            case 4u: v44 = v42;
            break;
            case 5u: v44 = v43;
            break;
            case 6u: v44 = v44;
            break;
            case 7u: v44 = v45;
            break;
            default: v44 = 0u;
            break;
        }
    }
    m0 = s15;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s15 = r_out;
    }
    s20 = table_1f24[(s15 >> 2) + 0u];
    s21 = table_1f24[(s15 >> 2) + 1u];
    s22 = table_1f24[(s15 >> 2) + 2u];
    s23 = table_1f24[(s15 >> 2) + 3u];
    vcc_lo = s_bfe_u(s33, 0x30003u);
    scc = vcc_lo != 0u ? 1u : 0u;
    scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
    s15 = m0;
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v54 = v6;
            break;
            case 4u: v54 = v10;
            break;
            case 8u: v54 = v14;
            break;
            case 12u: v54 = v18;
            break;
            case 16u: v54 = v22;
            break;
            case 20u: v54 = v26;
            break;
            case 24u: v54 = v30;
            break;
            case 28u: v54 = v34;
            break;
            default: v54 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v50 = v7;
            break;
            case 4u: v50 = v11;
            break;
            case 8u: v50 = v15;
            break;
            case 12u: v50 = v19;
            break;
            case 16u: v50 = v23;
            break;
            case 20u: v50 = v27;
            break;
            case 24u: v50 = v31;
            break;
            case 28u: v50 = v35;
            break;
            default: v50 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v45 = v8;
            break;
            case 4u: v45 = v12;
            break;
            case 8u: v45 = v16;
            break;
            case 12u: v45 = v20;
            break;
            case 16u: v45 = v24;
            break;
            case 20u: v45 = v28;
            break;
            case 24u: v45 = v32;
            break;
            case 28u: v45 = v36;
            break;
            default: v45 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v32 = v9;
            break;
            case 4u: v32 = v13;
            break;
            case 8u: v32 = v17;
            break;
            case 12u: v32 = v21;
            break;
            case 16u: v32 = v25;
            break;
            case 20u: v32 = v29;
            break;
            case 24u: v32 = v33;
            break;
            case 28u: v32 = v37;
            break;
            default: v32 = 0u;
            break;
        }
        v33 = s16;
        v35 = s20;
        v33 = u(f(s16) * f(v55) + -f(v33));
        v35 = u(f(s20) * f(v54) + -f(v35));
        v34 = s17;
        v36 = s21;
        v31 = u(1.0 - f(s16));
        v34 = u(f(v53) * f(s17) + -f(v34));
        v55 = u(1.0 - f(s20));
        v36 = u(f(v32) * f(s21) + -f(v36));
        v37 = u(1.0 + f(v33));
        v53 = u(1.0 + f(v35));
        v32 = u(f(s18) * f(v5));
        v52 = u(f(s16) * f(v52) + f(v31));
        v33 = u(1.0 - f(s18));
        v50 = u(f(s20) * f(v50) + f(v55));
        v35 = u(1.0 - f(s22));
        v54 = u(1.0 + f(v36));
        v31 = u(f(s16) * f(v51) + f(v31));
        v51 = u(1.0 + f(v34));
        v34 = u(f(s22) * f(v44));
        v55 = u(f(s20) * f(v45) + f(v55));
        v45 = u(-f(s18) * f(v37) + f(v37));
        v37 = u(-f(s22) * f(v53) + f(v53));
        v30 = u(f(v33) * f(v52) + f(v32));
        v31 = u(f(v33) * f(v31) + f(v32));
        v36 = u(f(v35) * f(v55) + f(v34));
    }
    m0 = s15;
    if (exec_lo != 0u) {
        v32 = u(f(v51) * f(v33) + f(v32));
        v33 = u(f(v35) * f(v50) + f(v34));
        v34 = u(f(v54) * f(v35) + f(v34));
        v45 = u(f(s18) * f(v5) + f(v45));
        v37 = u(f(s22) * f(v44) + f(v37));
    }
    if (!(scc == 0u)) {
        scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v50 = 0x3f800000u;
            }
            scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v44 = 0x3f800000u;
                v35 = 0x3f800000u;
                v5 = 0x3f800000u;
            }
            if (!(scc != 0u)) {
                if (exec_lo != 0u) {
                    v50 = u(f(v45) * f(v37));
                    v44 = u(f(v30) * f(v33));
                    v35 = u(f(v31) * f(v36));
                    v5 = u(f(v32) * f(v34));
                }
            }
        } else {
            if (exec_lo != 0u) {
                v50 = u(f(v45) * f(v32) + f(v37));
                v44 = u(f(v30) * f(v32) + f(v33));
                v35 = u(f(v31) * f(v32) + f(v36));
                v5 = u(f(v32) + f(v34));
            }
        }
    } else {
        if (exec_lo != 0u) {
            v5 = u(1.0 - f(v32));
            v50 = u(f(v45) * f(v32));
            v44 = u(f(v30) * f(v32));
            v35 = u(f(v31) * f(v32));
            v50 = u(f(v5) * f(v37) + f(v50));
            v44 = u(f(v5) * f(v33) + f(v44));
            v35 = u(f(v5) * f(v36) + f(v35));
            v5 = u(f(v34) * f(v5) + f(v32));
        }
    }
    if (exec_lo != 0u) {
        v30 = u(clamp(max(0.0, f(v50)), 0.0, 1.0));
        v32 = u(f(0x3e59b3d0u) * f(v30));
        v31 = u(clamp(max(0.0, f(v44)), 0.0, 1.0));
        v33 = u(f(v31) * f(0x3f371759u) + f(v32));
        v32 = u(clamp(max(0.0, f(v35)), 0.0, 1.0));
    }
    vcc_hi = s_bfe_u(s32, 0x3001bu);
    scc = vcc_hi != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v34 = u(f(v32) * f(0x3d93dd98u) + f(v33));
        v33 = u(clamp(max(0.0, f(v5)), 0.0, 1.0));
    }
    scc = vcc_hi < 0x7u ? 1u : 0u;
    if (exec_lo != 0u) {
        v44 = u(f(v33) * f(v34));
        v34 = 0x3f800000u;
        v35 = 0x3f800000u;
        v36 = 0x3f800000u;
        v37 = 0x3f800000u;
        v45 = 0x3f800000u;
        v50 = 0x3f800000u;
        v51 = 0x3f800000u;
        v55 = 0x3f800000u;
    }
    if (!(scc == 0u)) {
        vcc_lo = s_bfe_u(s34, 0x1001eu);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
            v50 = u(float(vcc_lo));
        }
        vcc_lo = 0x4u * vcc_hi;
        s15 = m0;
        m0 = vcc_hi;
        if (exec_lo != 0u) {
            switch (m0) {
                case 0u: v5 = v38;
                break;
                case 1u: v5 = v39;
                break;
                case 2u: v5 = v40;
                break;
                case 3u: v5 = v41;
                break;
                case 4u: v5 = v42;
                break;
                case 5u: v5 = v43;
                break;
                case 6u: v5 = v44;
                break;
                case 7u: v5 = v45;
                break;
                default: v5 = 0u;
                break;
            }
        }
        m0 = vcc_lo;
        vcc_lo = s_bfe_u(s34, 0x1001fu);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
            v55 = u(f(v5) * f(v50));
            v53 = u(float(vcc_lo));
        }
        s15 = s15;
        if (exec_lo != 0u) {
            switch (m0) {
                case 0u: v50 = v6;
                break;
                case 4u: v50 = v10;
                break;
                case 8u: v50 = v14;
                break;
                case 12u: v50 = v18;
                break;
                case 16u: v50 = v22;
                break;
                case 20u: v50 = v26;
                break;
                case 24u: v50 = v30;
                break;
                case 28u: v50 = v34;
                break;
                default: v50 = 0u;
                break;
            }
            switch (m0) {
                case 0u: v51 = v7;
                break;
                case 4u: v51 = v11;
                break;
                case 8u: v51 = v15;
                break;
                case 12u: v51 = v19;
                break;
                case 16u: v51 = v23;
                break;
                case 20u: v51 = v27;
                break;
                case 24u: v51 = v31;
                break;
                case 28u: v51 = v35;
                break;
                default: v51 = 0u;
                break;
            }
            switch (m0) {
                case 0u: v52 = v8;
                break;
                case 4u: v52 = v12;
                break;
                case 8u: v52 = v16;
                break;
                case 12u: v52 = v20;
                break;
                case 16u: v52 = v24;
                break;
                case 20u: v52 = v28;
                break;
                case 24u: v52 = v32;
                break;
                case 28u: v52 = v36;
                break;
                default: v52 = 0u;
                break;
            }
            v50 = u(f(v50) * f(v53) + f(v55));
            v51 = u(f(v53) * f(v51) + f(v55));
        }
        m0 = s15;
        if (exec_lo != 0u) {
            v55 = u(f(v52) * f(v53) + f(v55));
        }
    }
    if (exec_lo != 0u) {
        v54 = 0x3f800000u;
    }
    vcc_hi = s_bfe_u(s32, 0x30018u);
    scc = vcc_hi != 0u ? 1u : 0u;
    scc = vcc_hi < 0x7u ? 1u : 0u;
    if (!(scc == 0u)) {
        vcc_lo = 0x4u * vcc_hi;
        s15 = m0;
        m0 = vcc_lo;
        vcc_lo = s_bfe_u(s34, 0x1001du);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
            v53 = u(float(vcc_lo));
        }
        vcc_lo = s_bfe_u(s34, 0x1001cu);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
            switch (m0) {
                case 0u: v5 = v9;
                break;
                case 4u: v5 = v13;
                break;
                case 8u: v5 = v17;
                break;
                case 12u: v5 = v21;
                break;
                case 16u: v5 = v25;
                break;
                case 20u: v5 = v29;
                break;
                case 24u: v5 = v33;
                break;
                case 28u: v5 = v37;
                break;
                default: v5 = 0u;
                break;
            }
        }
        m0 = vcc_hi;
        if (exec_lo != 0u) {
            v54 = u(f(v5) * f(v53));
            v53 = u(float(vcc_lo));
        }
        s15 = s15;
        if (exec_lo != 0u) {
            switch (m0) {
                case 0u: v38 = v38;
                break;
                case 1u: v38 = v39;
                break;
                case 2u: v38 = v40;
                break;
                case 3u: v38 = v41;
                break;
                case 4u: v38 = v42;
                break;
                case 5u: v38 = v43;
                break;
                case 6u: v38 = v44;
                break;
                case 7u: v38 = v45;
                break;
                default: v38 = 0u;
                break;
            }
        }
        m0 = s15;
        if (exec_lo != 0u) {
            v54 = u(f(v38) * f(v53) + f(v54));
        }
    }
    {
        uint c_out = exec_lo != 0u && (f(s14) > f(v54)) ? 1u : 0u;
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
        uint m_out = ((s48 & 1u) & (~(vcc_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        s48 = m_out;
        s49 = 0u;
    }
    if (!(scc == 0u)) {
        exec_lo = s48;
        scc = 1u;
        vcc_lo = s_bfe_u(s32, 0x30015u);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
            v39 = u(attr2.z);
            v38 = u(attr2.w);
        }
        scc = vcc_lo < 0x7u ? 1u : 0u;
        if (exec_lo != 0u) {
            v41 = v39;
            v40 = v38;
            v5 = 0x0u;
        }
        if (!(scc == 0u)) {
            vcc_lo = 0x4u * vcc_lo;
            s14 = m0;
            m0 = vcc_lo;
            if (exec_lo != 0u) {
                switch (m0) {
                    case 0u: v6 = v6;
                    break;
                    case 4u: v6 = v10;
                    break;
                    case 8u: v6 = v14;
                    break;
                    case 12u: v6 = v18;
                    break;
                    case 16u: v6 = v22;
                    break;
                    case 20u: v6 = v26;
                    break;
                    case 24u: v6 = v30;
                    break;
                    case 28u: v6 = v34;
                    break;
                    default: v6 = 0u;
                    break;
                }
                switch (m0) {
                    case 0u: v7 = v7;
                    break;
                    case 4u: v7 = v11;
                    break;
                    case 8u: v7 = v15;
                    break;
                    case 12u: v7 = v19;
                    break;
                    case 16u: v7 = v23;
                    break;
                    case 20u: v7 = v27;
                    break;
                    case 24u: v7 = v31;
                    break;
                    case 28u: v7 = v35;
                    break;
                    default: v7 = 0u;
                    break;
                }
                v41 = u(2.0 * f(v6) + -1.0);
                v40 = u(2.0 * f(v7) + -1.0);
                switch (m0) {
                    case 0u: v5 = v8;
                    break;
                    case 4u: v5 = v12;
                    break;
                    case 8u: v5 = v16;
                    break;
                    case 12u: v5 = v20;
                    break;
                    case 16u: v5 = v24;
                    break;
                    case 20u: v5 = v28;
                    break;
                    case 24u: v5 = v32;
                    break;
                    case 28u: v5 = v36;
                    break;
                    default: v5 = 0u;
                    break;
                }
                switch (m0) {
                    case 0u: v8 = v9;
                    break;
                    case 4u: v8 = v13;
                    break;
                    case 8u: v8 = v17;
                    break;
                    case 12u: v8 = v21;
                    break;
                    case 16u: v8 = v25;
                    break;
                    case 20u: v8 = v29;
                    break;
                    case 24u: v8 = v33;
                    break;
                    case 28u: v8 = v37;
                    break;
                    default: v8 = 0u;
                    break;
                }
            }
            m0 = s14;
        }
        if (exec_lo != 0u) {
            v6 = u(med3(0.0, f(v66), 2.0));
        }
        vcc_lo = 0x34000000u;
        if (exec_lo != 0u) {
            v6 = u(-1.0 + f(v6));
        }
        {
            uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v66)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v6 = (vcc_lo & 1u) != 0u ? 0x0u : v6;
        }
        {
            uint c_out = exec_lo != 0u && (f(v6) != 0.0) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        s16 = PfxWord(light, uint(0));
        s17 = PfxWord(light, uint(1));
        s18 = PfxWord(light, uint(2));
        s19 = PfxWord(light, uint(3));
        if (exec_lo != 0u) {
            v7 = s16;
            v6 = s17;
            v8 = s18;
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
                v8 = u(clamp(max(0.0, f(s16)), 0.0, 1.0));
                v10 = u(med3(-1.0, f(v67), 1.0));
                v6 = u(f(0x3e59b3d0u) * f(v8));
                v7 = u(clamp(max(0.0, f(s17)), 0.0, 1.0));
            }
            {
                uint c_out = exec_lo != 0u && (0.0 < f(v10)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v9 = u(f(v7) * f(0x3f371759u) + f(v6));
                v6 = u(clamp(max(0.0, f(s18)), 0.0, 1.0));
            }
            s16 = 0x3d93dd98u;
            if (exec_lo != 0u) {
                v9 = u(clamp(f(s16) * f(v6) + f(v9), 0.0, 1.0));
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
                if (exec_lo != 0u) {
                    v11 = u(1.0 - f(v9));
                    v12 = u(1.0 / f(v11));
                }
                vcc_lo = 0x34000000u;
                if (exec_lo != 0u) {
                    v10 = u(f(v12) * f(v10));
                }
                {
                    uint c_out = exec_lo != 0u && (f(vcc_lo) < f(v11)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v10 = (vcc_lo & 1u) != 0u ? v10 : 0x0u;
                    v9 = u(f(v10) + f(v9));
                }
            }
            {
                uint m_out = ((s16 & 1u) & (~(exec_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                exec_lo = m_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v11 = u(1.0 / f(v9));
                }
                vcc_lo = 0x34000000u;
                if (exec_lo != 0u) {
                    v10 = u(f(v11) * f(v10));
                }
                {
                    uint c_out = exec_lo != 0u && (f(vcc_lo) < f(v9)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v10 = (vcc_lo & 1u) != 0u ? v10 : 0x0u;
                    v9 = u(f(v10) + f(v9));
                }
            }
            exec_lo = s16;
            if (exec_lo != 0u) {
                v10 = u(f(0xbdeaa4bau) * f(v8));
                v12 = u(f(v7) * f(0xbec556d2u) + f(v10));
                v11 = u(0.5 * f(v8));
                v10 = u(f(v7) * f(0xbee886beu) + f(v11));
                v12 = u(0.5 * f(v6) + f(v12));
                v7 = u(f(v12) * f(0xbeefadf3u) + f(v9));
                v10 = u(f(v6) * f(0xbd3bca10u) + f(v10));
                v6 = u(f(v10) * f(0xbe3fd1ddu) + f(v7));
                v7 = u(f(v12) * f(0x3fc9930cu) + f(v9));
                v8 = u(f(v10) * f(0x3f97c06eu) + f(v9));
            }
        }
        exec_lo = s14;
        if (exec_lo != 0u) {
            v9 = u(attr1.y);
            v10 = 0x3e22f983u;
        }
        vcc_lo = 0x3e7ffe10u;
        if (exec_lo != 0u) {
            v10 = u(fma(f(v9), f(v10), f(vcc_lo)));
            v10 = u(frac(f(v10)));
            v9 = u(f(0x3e22f983u) * f(v9));
            v10 = u(sin(6.283185307 * f(v10)));
            v11 = u(frac(f(v9)));
            v9 = u(f(v41) * f(v10));
            v11 = u(sin(6.283185307 * f(v11)));
        }
        s16 = PfxWord(light, uint(4));
        s17 = PfxWord(light, uint(5));
        s18 = PfxWord(light, uint(6));
        s19 = PfxWord(light, uint(7));
        s20 = PfxWord(light, uint(8));
        s21 = PfxWord(light, uint(9));
        s22 = PfxWord(light, uint(10));
        s23 = PfxWord(light, uint(11));
        if (exec_lo != 0u) {
            v15 = u(f(v41) * f(v11));
            v9 = u(f(v11) * -f(v40) + f(v9));
            v11 = u(f(v9) * f(v9));
            v15 = u(f(v10) * f(v40) + f(v15));
            v10 = u(f(v15) * f(v15) + f(v11));
        }
        s32 = PfxWord(draw_block, uint(64));
        s33 = PfxWord(draw_block, uint(65));
        if (exec_lo != 0u) {
            v5 = u(f(v5) * f(v5) + f(v10));
            v5 = u(1.0 - f(v5));
            v14 = u(2.0 * f(v4) + -1.0);
            v12 = s23;
            v11 = s22;
            v10 = u(f(v5) * f(v5) + f(v10));
            v4 = u(1.0 / sqrt(f(v10)));
            v13 = u(f(s23) - f(v11));
            v12 = u(f(s22) * f(v14) + f(v12));
            v18 = u(-f(v9) * f(v4));
            v11 = u(1.0 / f(v12));
            v12 = u(1.0 / f(v13));
            v9 = u(f(s16) * f(v18));
            v19 = u(f(v4) * f(v15));
            v11 = u(f(v11) - f(v12));
            v10 = u(1.0 / f(s33));
            v20 = u(f(v4) * f(v5));
            v4 = u(log2(f(v11)));
            v5 = u(f(v3) * f(v10));
            v10 = u(1.0 / f(s32));
            v9 = u(f(s17) * f(v19) + f(v9));
            v11 = u(floor(f(v4)));
            v3 = u(f(0x42100000u) * f(v5));
            v4 = u(f(v2) * f(v10));
        }
        s40 = PfxWord(draw_block, uint(16));
        s41 = PfxWord(draw_block, uint(17));
        s42 = PfxWord(draw_block, uint(18));
        s43 = PfxWord(draw_block, uint(19));
        s44 = PfxWord(draw_block, uint(20));
        s45 = PfxWord(draw_block, uint(21));
        s46 = PfxWord(draw_block, uint(22));
        s47 = PfxWord(draw_block, uint(23));
        s28 = PfxWord(draw_block, uint(24));
        s29 = PfxWord(draw_block, uint(25));
        s30 = PfxWord(draw_block, uint(26));
        s31 = PfxWord(draw_block, uint(27));
        s38 = PfxWord(light, uint(12));
        if (exec_lo != 0u) {
            v9 = u(f(s18) * f(v20) + f(v9));
            v9 = u(max(0.0, f(v9)));
            v10 = cvt_u32(f(v11));
            v11 = cvt_u32(f(v3));
            v2 = u(f(0x42700000u) * f(v4));
            v3 = u(0.5 * f(v9) + 0.5);
            v9 = uint(max(min(int(0x0u), int(v10)), min(max(int(0x0u), int(v10)), int(0x7u))));
            v10 = 0x3cu * v11;
            v2 = cvt_u32(f(v2));
        }
        vcc_lo = 0x870u;
        if (exec_lo != 0u) {
            v3 = u(f(v3) * f(v3));
            v9 = vcc_lo * v9;
        }
        {
            uint c_out = exec_lo != 0u && (v2 > 0xffffffffu - v10) ? 1u : 0u;
            if (exec_lo != 0u) v10 = v2 + v10;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v2 = u(f(0x3e747645u) * f(v3));
        }
        {
            uint c_out = exec_lo != 0u && (v10 > 0xffffffffu - v9) ? 1u : 0u;
            if (exec_lo != 0u) v3 = v10 + v9;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v24 = u(med3(-1.0, f(v67), 1.0));
            v21 = u(f(v7) * f(v2));
            v22 = u(f(v6) * f(v2));
            v23 = u(f(v8) * f(v2));
            v25 = 0x30u * v3;
        }
        {
            uint c_out = exec_lo != 0u && (0.0 < f(v24)) ? 1u : 0u;
            s32 = c_out;
            s33 = 0u;
        }
        if (exec_lo != 0u) {
            v15 = u(attr7.x);
            v16 = u(attr7.y);
            v17 = u(attr7.z);
        }
        {
            uint c_out = exec_lo != 0u && (f(v67) != 0.0) ? 1u : 0u;
            s36 = c_out;
            s37 = 0u;
        }
        s35 = 0x0u;
        bool again_52 = false;
        do {
            again_52 = false;
            scc = s35 < s38 ? 1u : 0u;
            vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
            vcc_hi = 0u;
            {
                uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((exec_lo & 1u) & (vcc_lo & 1u));
                scc = m_out != 0u ? 1u : 0u;
                exec_lo = m_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v2 = abs_diff(s35, 0x0u) + v25;
                    v2 = v2 << (0x2u & 31u);
                    {
                        uint b_at = (v2) >> 2;
                        v9 = PfxWord(light_grid, uint(b_at + 0u));
                    }
                }
                {
                    uint c_out = exec_lo != 0u && (0xffffffffu != v9) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                {
                    uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u) & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    vcc_lo = m_out;
                    vcc_hi = 0u;
                }
                {
                    uint m_out = ((exec_lo & 1u) & (vcc_lo & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    exec_lo = m_out;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v3 = 0x30u * v9;
                        v2 = uint(int(v3) >> (0x4u & 31u));
                        v2 = abs_diff(0x1u, 0x0u) + v2;
                        v3 = 0xfu & v3;
                        {
                            uint b_at = (v2 * 16u + v3) >> 2;
                            v6 = PfxWord(point_lights, uint(b_at + 0u));
                            v7 = PfxWord(point_lights, uint(b_at + 1u));
                            v8 = PfxWord(point_lights, uint(b_at + 2u));
                        }
                    }
                    {
                        uint s_in = (s36 & 1u);
                        uint s_old = exec_lo;
                        exec_lo = (s_in & exec_lo);
                        scc = exec_lo != 0u ? 1u : 0u;
                        s24 = s_old;
                        s25 = 0u;
                    }
                    if (!(exec_lo == 0u)) {
                        if (exec_lo != 0u) {
                            v6 = u(clamp(max(0.0, f(v6)), 0.0, 1.0));
                            v3 = u(f(0x3e59b3d0u) * f(v6));
                            v2 = u(clamp(max(0.0, f(v7)), 0.0, 1.0));
                            v7 = u(f(v2) * f(0x3f371759u) + f(v3));
                            v3 = u(clamp(max(0.0, f(v8)), 0.0, 1.0));
                        }
                        vcc_lo = 0x3d93dd98u;
                        if (exec_lo != 0u) {
                            v7 = u(clamp(f(vcc_lo) * f(v3) + f(v7), 0.0, 1.0));
                        }
                        {
                            uint s_in = (s32 & 1u);
                            uint s_old = exec_lo;
                            exec_lo = (s_in & exec_lo);
                            scc = exec_lo != 0u ? 1u : 0u;
                            s26 = s_old;
                            s27 = 0u;
                        }
                        if (!(exec_lo == 0u)) {
                            if (exec_lo != 0u) {
                                v8 = u(1.0 - f(v7));
                                v10 = u(1.0 / f(v8));
                            }
                            vcc_lo = 0x34000000u;
                            if (exec_lo != 0u) {
                                v10 = u(f(v10) * f(v24));
                            }
                            {
                                uint c_out = exec_lo != 0u && (f(vcc_lo) < f(v8)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v8 = (vcc_lo & 1u) != 0u ? v10 : 0x0u;
                                v8 = u(f(v8) + f(v7));
                            }
                        }
                        {
                            uint m_out = ((s26 & 1u) & (~(exec_lo & 1u) & 1u));
                            scc = m_out != 0u ? 1u : 0u;
                            exec_lo = m_out;
                        }
                        if (!(exec_lo == 0u)) {
                            if (exec_lo != 0u) {
                                v8 = u(1.0 / f(v7));
                            }
                            vcc_lo = 0x34000000u;
                            if (exec_lo != 0u) {
                                v8 = u(f(v8) * f(v24));
                            }
                            {
                                uint c_out = exec_lo != 0u && (f(vcc_lo) < f(v7)) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v8 = (vcc_lo & 1u) != 0u ? v8 : 0x0u;
                                v8 = u(f(v8) + f(v7));
                            }
                        }
                        exec_lo = s26;
                        if (exec_lo != 0u) {
                            v7 = u(f(0xbdeaa4bau) * f(v6));
                            v11 = u(f(v2) * f(0xbec556d2u) + f(v7));
                            v10 = u(0.5 * f(v6));
                            v7 = u(f(v2) * f(0xbee886beu) + f(v10));
                            v11 = u(0.5 * f(v3) + f(v11));
                            v2 = u(f(v11) * f(0xbeefadf3u) + f(v8));
                            v3 = u(f(v3) * f(0xbd3bca10u) + f(v7));
                            v7 = u(f(v3) * f(0xbe3fd1ddu) + f(v2));
                            v6 = u(f(v11) * f(0x3fc9930cu) + f(v8));
                            v8 = u(f(v3) * f(0x3f97c06eu) + f(v8));
                        }
                    }
                    exec_lo = s24;
                    if (exec_lo != 0u) {
                        v3 = 0x30u * v9;
                        v2 = uint(int(v3) >> (0x4u & 31u));
                        v3 = 0xfu & v3;
                        v12 = abs_diff(0x1u, 0x0u) + v2;
                        v13 = v3;
                        {
                            uint b_at = (v2 * 16u + v3) >> 2;
                            v9 = PfxWord(point_lights, uint(b_at + 0u));
                            v10 = PfxWord(point_lights, uint(b_at + 1u));
                            v11 = PfxWord(point_lights, uint(b_at + 2u));
                        }
                        {
                            uint b_at = (v12 * 16u + v13 + 12u) >> 2;
                            v27 = PfxWord(point_lights, uint(b_at + 0u));
                        }
                        {
                            uint b_at = (v2 * 16u + v3 + 12u) >> 2;
                            v26 = PfxWord(point_lights, uint(b_at + 0u));
                        }
                        v12 = abs_diff(0x2u, 0x0u) + v2;
                        {
                            uint b_at = (v12 * 16u + v13) >> 2;
                            v2 = PfxWord(point_lights, uint(b_at + 0u));
                        }
                    }
                    {
                        uint r_out = s35 + 0x1u;
                        scc = ((int(s35) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0 ? 1u : 0u;
                        s35 = r_out;
                    }
                    if (exec_lo != 0u) {
                        v9 = u(f(v9) - f(v15));
                        v12 = u(f(v9) * f(v9));
                        v3 = u(f(v10) - f(v16));
                        v10 = u(f(v11) - f(v17));
                        v12 = u(f(v3) * f(v3) + f(v12));
                        v12 = u(f(v10) * f(v10) + f(v12));
                        v11 = u(1.0 / sqrt(f(v12)));
                        v9 = u(f(v11) * f(v9));
                        v12 = u(sqrt(f(v12)));
                        v13 = u(f(s40) * f(v9));
                        v3 = u(f(v11) * f(v3));
                        v12 = u(f(v12) - f(v27));
                        v26 = u(f(v26) - f(v27));
                        v10 = u(f(v11) * f(v10));
                        v27 = u(f(s44) * f(v9));
                        v11 = u(max(0.0, f(v12)));
                        v12 = u(1.0 / f(v26));
                        v13 = u(f(s41) * f(v3) + f(v13));
                        v26 = u(f(s28) * f(v9));
                        v11 = u(f(v12) * f(v11));
                        v13 = u(f(s42) * f(v10) + f(v13));
                        v27 = u(f(s45) * f(v3) + f(v27));
                        v12 = u(f(v18) * f(v13));
                        v9 = u(min(1.0, f(v11)));
                        v27 = u(f(s46) * f(v10) + f(v27));
                        v26 = u(f(s29) * f(v3) + f(v26));
                        v9 = u(log2(abs(f(v9))));
                        v12 = u(f(v27) * f(v19) + f(v12));
                        v26 = u(f(s30) * f(v10) + f(v26));
                        v2 = u(f(v2) * f(v9));
                        v12 = u(f(v26) * f(v20) + f(v12));
                        v3 = u(max(0.0, -f(v12)));
                        v2 = u(exp2(f(v2)));
                        v3 = u(f(v3) * -f(v2) + f(v3));
                        v2 = u(f(0x3ea2f983u) * f(v3));
                        v21 = u(f(v2) * f(v6) + f(v21));
                        v22 = u(f(v2) * f(v7) + f(v22));
                        v23 = u(f(v2) * f(v8) + f(v23));
                    }
                    if (true) { pc = 52; again_52 = true; }
                }
            }
        } while (again_52);
        exec_lo = s14;
        if (exec_lo != 0u) {
            v7 = u(attr0.x);
        }
        s24 = PfxWord(draw_block, uint(68));
        s25 = PfxWord(draw_block, uint(69));
        s26 = PfxWord(draw_block, uint(70));
        s27 = PfxWord(draw_block, uint(71));
        s28 = PfxWord(draw_block, uint(72));
        s29 = PfxWord(draw_block, uint(73));
        s30 = PfxWord(draw_block, uint(74));
        s31 = PfxWord(draw_block, uint(75));
        if (exec_lo != 0u) {
            v6 = u(attr0.y);
            v3 = u(attr0.z);
            v7 = u(f(v7) * f(v50));
            v6 = u(f(v6) * f(v51));
            v3 = u(f(v3) * f(v55));
            v2 = u(attr0.w);
        }
        {
            uint c_out = exec_lo != 0u && (f(s29) > 0.0) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v7 = u(f(v7) * f(v21));
            v8 = u(f(v6) * f(v22));
            v9 = u(f(v3) * f(v23));
            v10 = u(f(v2) * f(v54));
            v11 = 0x3f800000u;
        }
        if (!((vcc_lo & 1u) == 0u)) {
            vcc_hi = 0x34000000u;
            vcc_lo = 0x3e99999au;
            if (exec_lo != 0u) {
                v3 = vcc_lo;
                {
                    uint b_at = (v70 * 560u + 32u) >> 2;
                    v6 = PfxWord(material, uint(b_at + 0u));
                }
                {
                    uint b_at = (v70 * 560u + 488u) >> 2;
                    v2 = PfxWord(material, uint(b_at + 0u));
                }
            }
            {
                uint c_out = exec_lo != 0u && (f(vcc_hi) > f(v6)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v11 = (vcc_lo & 1u) != 0u ? v3 : v6;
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
                s14 = s_old;
                s15 = 0u;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v2 = abs_diff(v2, 0x0u) + v69;
                    v3 = v2 >> (0xbu & 31u);
                    v3 = v3 << (0x6u & 31u);
                    v3 = u(float(v3));
                    v6 = u(clamp(max(0.0, f(v68)), 0.0, 1.0));
                    v11 = 0x7ffu & v2;
                    v2 = u(f(v6) * f(0x427c0000u) + f(v3));
                    v6 = u(float(v11));
                    v11 = 0x3a000000u;
                }
                vcc_hi = 0x39800000u;
                if (exec_lo != 0u) {
                    v3 = 0x3a800000u;
                }
                vcc_lo = 0x3a000000u;
                if (exec_lo != 0u) {
                    v3 = u(clamp(f(v3) * f(v2) + f(vcc_lo), 0.0, 1.0));
                    v2 = u(clamp(f(v11) * f(v6) + f(vcc_hi), 0.0, 1.0));
                    {
                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v2), f(v3)), 0.0);
                        v11 = u(t_out.x);
                    }
                }
            }
            exec_lo = s14;
        }
        if (exec_lo != 0u) {
            {
                uint b_at = (v70 * 560u + 480u) >> 2;
                v2 = PfxWord(material, uint(b_at + 0u));
            }
        }
        {
            uint c_out = exec_lo != 0u && (0x0u < v2) ? 1u : 0u;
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
                v2 = abs_diff(v2, 0x0u) + v69;
                v3 = v2 >> (0xbu & 31u);
                v3 = v3 << (0x6u & 31u);
                v3 = u(float(v3));
                v6 = u(clamp(max(0.0, f(v68)), 0.0, 1.0));
                v12 = 0x7ffu & v2;
                v2 = u(f(v6) * f(0x427c0000u) + f(v3));
                v6 = u(float(v12));
                v12 = 0x3a000000u;
            }
            vcc_hi = 0x39800000u;
            if (exec_lo != 0u) {
                v3 = 0x3a800000u;
            }
            vcc_lo = 0x3a000000u;
            if (exec_lo != 0u) {
                v3 = u(clamp(f(v3) * f(v2) + f(vcc_lo), 0.0, 1.0));
                v2 = u(clamp(f(v12) * f(v6) + f(vcc_hi), 0.0, 1.0));
                {
                    float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v2), f(v3)), 0.0);
                    v64 = u(t_out.x);
                    v65 = u(t_out.y);
                }
            }
        }
        exec_lo = s14;
        if (exec_lo != 0u) {
            v2 = u(f(0x3c23d70au) * f(v64));
        }
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v64)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v6 = (vcc_lo & 1u) != 0u ? 0xbf800000u : v2;
            {
                uint b_at = (v70 * 560u + 484u) >> 2;
                v2 = PfxWord(material, uint(b_at + 0u));
            }
        }
        {
            uint c_out = exec_lo != 0u && (0x0u < v2) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v2 = abs_diff(v2, 0x0u) + v69;
                v3 = v2 >> (0xbu & 31u);
                v3 = v3 << (0x6u & 31u);
                v3 = u(float(v3));
                v12 = u(clamp(max(0.0, f(v68)), 0.0, 1.0));
                v13 = 0x7ffu & v2;
                v2 = u(f(v12) * f(0x427c0000u) + f(v3));
                v12 = u(float(v13));
                v13 = 0x3a000000u;
            }
            vcc_hi = 0x39800000u;
            if (exec_lo != 0u) {
                v3 = 0x3a800000u;
            }
            vcc_lo = 0x3a000000u;
            if (exec_lo != 0u) {
                v3 = u(clamp(f(v3) * f(v2) + f(vcc_lo), 0.0, 1.0));
                v2 = u(clamp(f(v13) * f(v12) + f(vcc_hi), 0.0, 1.0));
                {
                    float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v2), f(v3)), 0.0);
                    v46 = u(t_out.x);
                    v47 = u(t_out.y);
                    v48 = u(t_out.z);
                    v49 = u(t_out.w);
                }
            }
        }
        exec_lo = s14;
        if (exec_lo != 0u) {
            v2 = u(min(f(v46), f(v48)));
        }
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (!(f(v2) < f(vcc_lo))) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v2 = u(attr1.x);
            v13 = v10;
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
                v3 = u(attr1.w);
                v3 = u(f(s26) * f(v3));
                v12 = u(1.0 / f(v2));
                v12 = u(f(v3) * f(v12));
                v3 = u(f(v71) * f(v12));
                v12 = u(f(v63) * f(v12));
                v23 = u(f(0x3e800000u) * f(v3));
                v22 = u(f(0x3e800000u) * f(v12));
                v13 = u(f(0x3b000000u) * f(v3));
                v19 = u(f(0x3b000000u) * f(v12));
                v24 = u(f(0x41b92023u) * f(v23));
                v20 = u(f(0x41b92023u) * f(v13));
                v21 = u(f(0x3e000000u) * f(v3));
                v18 = u(f(0x3e000000u) * f(v12));
                v26 = u(f(0x41b92023u) * f(v22));
                v25 = u(f(0x41b92023u) * f(v19));
                v22 = u(f(v22) * f(0x402a91b9u) + f(v24));
                v27 = u(f(v19) * f(0x402a91b9u) + f(v20));
                v24 = u(f(0x41b92023u) * f(v21));
                v20 = u(f(0x3d800000u) * f(v3));
                v19 = u(f(0x3d800000u) * f(v12));
                v23 = u(f(v23) * f(0x402a91b9u) + f(v26));
                v26 = u(f(v13) * f(0x402a91b9u) + f(v25));
                v25 = u(f(0x41b92023u) * f(v18));
                v13 = 0x43800000u;
                v22 = u(f(v13) * f(v22) + f(0x33d6bf95u));
                v28 = u(f(v13) * f(v27) + f(0x33d6bf95u));
                v31 = u(f(v18) * f(0x402a91b9u) + f(v24));
                v29 = u(f(0x41b92023u) * f(v20));
                v18 = u(f(0x3d000000u) * f(v3));
                v27 = u(f(0x3d000000u) * f(v12));
                v24 = u(f(v13) * f(v23) + f(0x33d6bf95u));
                v26 = u(f(v13) * f(v26) + f(0x33d6bf95u));
                v23 = u(f(v21) * f(0x402a91b9u) + f(v25));
                v34 = u(f(0x41b92023u) * f(v19));
                v30 = u(1.0 / f(v22));
                v21 = u(1.0 / f(v28));
                v25 = u(f(v13) * f(v31) + f(0x33d6bf95u));
                v32 = u(f(v19) * f(0x402a91b9u) + f(v29));
                v29 = u(f(0x41b92023u) * f(v18));
                v31 = u(f(0x3c800000u) * f(v3));
                v19 = u(f(0x3c800000u) * f(v12));
                v35 = u(1.0 / f(v24));
                v33 = u(1.0 / f(v26));
                v23 = u(f(v13) * f(v23) + f(0x33d6bf95u));
                v20 = u(f(v20) * f(0x402a91b9u) + f(v34));
                v40 = u(f(0x41b92023u) * f(v27));
                v34 = u(f(0x4ceb79a3u) * f(v30));
                v37 = u(f(0x4ceb79a3u) * f(v21));
                v30 = u(1.0 / f(v25));
                v21 = u(f(v13) * f(v32) + f(0x33d6bf95u));
                v44 = u(f(v27) * f(0x402a91b9u) + f(v29));
                v27 = u(f(0x41b92023u) * f(v31));
                v29 = u(f(0x3c000000u) * f(v3));
                v32 = u(f(0x3c000000u) * f(v12));
                v35 = u(f(0x4ceb79a3u) * f(v35));
                v36 = u(f(0x4ceb79a3u) * f(v33));
                v33 = u(1.0 / f(v23));
                v20 = u(f(v13) * f(v20) + f(0x33d6bf95u));
                v50 = u(f(v18) * f(0x402a91b9u) + f(v40));
                v40 = u(f(0x41b92023u) * f(v19));
                v34 = u(frac(abs(f(v34))));
                v41 = u(frac(abs(f(v37))));
                v42 = u(f(0x4ceb79a3u) * f(v30));
                v43 = u(1.0 / f(v21));
                v18 = u(f(v13) * f(v44) + f(0x33d6bf95u));
                v45 = u(f(v19) * f(0x402a91b9u) + f(v27));
                v44 = u(f(0x41b92023u) * f(v29));
                v27 = u(f(0x3b800000u) * f(v3));
                v30 = u(f(0x3b800000u) * f(v12));
                v35 = u(frac(abs(f(v35))));
                v36 = u(frac(abs(f(v36))));
                v37 = u(f(0x4ceb79a3u) * f(v33));
                v33 = u(1.0 / f(v20));
                v19 = u(f(v13) * f(v50) + f(0x33d6bf95u));
                v40 = u(f(v31) * f(0x402a91b9u) + f(v40));
                v31 = u(f(0x41b92023u) * f(v32));
                v34 = u(f(v34) * abs(f(v22)));
                v41 = u(f(v41) * abs(f(v28)));
                v42 = u(frac(abs(f(v42))));
                v43 = u(f(0x4ceb79a3u) * f(v43));
                v28 = u(1.0 / f(v18));
                v22 = u(f(v13) * f(v45) + f(0x33d6bf95u));
                v44 = u(f(v32) * f(0x402a91b9u) + f(v44));
                v32 = u(f(0x41b92023u) * f(v27));
                v35 = u(f(v35) * abs(f(v24)));
                v36 = u(f(v36) * abs(f(v26)));
                v37 = u(frac(abs(f(v37))));
                v33 = u(f(0x4ceb79a3u) * f(v33));
                v26 = u(1.0 / f(v19));
                v24 = u(f(v13) * f(v40) + f(0x33d6bf95u));
                v40 = u(f(v29) * f(0x402a91b9u) + f(v31));
                v29 = u(f(0x41b92023u) * f(v30));
                v31 = u(frac(f(v34)));
                v34 = u(frac(f(v41)));
                v41 = u(f(v42) * abs(f(v25)));
                v42 = u(frac(abs(f(v43))));
                v43 = u(f(0x4ceb79a3u) * f(v28));
                v28 = u(1.0 / f(v22));
                v25 = u(f(v13) * f(v44) + f(0x33d6bf95u));
                v30 = u(f(v30) * f(0x402a91b9u) + f(v32));
                v32 = u(frac(f(v35)));
                v35 = u(frac(f(v36)));
                v36 = u(f(v37) * abs(f(v23)));
                v33 = u(frac(abs(f(v33))));
                v37 = u(f(0x4ceb79a3u) * f(v26));
                v26 = u(1.0 / f(v24));
                v23 = u(f(v13) * f(v40) + f(0x33d6bf95u));
                v27 = u(f(v27) * f(0x402a91b9u) + f(v29));
                v29 = u(f(v31) * f(0x3c000000u) + f(v34));
                v31 = u(frac(f(v41)));
                v34 = u(f(v42) * abs(f(v21)));
                v40 = u(frac(abs(f(v43))));
                v41 = u(f(0x4ceb79a3u) * f(v28));
                v28 = u(1.0 / f(v25));
                v21 = u(f(v13) * f(v30) + f(0x33d6bf95u));
                v30 = u(f(v32) * f(0x3c000000u) + f(v35));
                v32 = u(frac(f(v36)));
                v33 = u(f(v33) * abs(f(v20)));
                v35 = u(frac(abs(f(v37))));
                v26 = u(f(0x4ceb79a3u) * f(v26));
                v20 = u(1.0 / f(v23));
                v13 = u(f(v13) * f(v27) + f(0x33d6bf95u));
                v27 = u(f(v31) * f(0x3c800000u) + f(v29));
                v29 = u(frac(f(v34)));
                v31 = u(f(v40) * abs(f(v18)));
                v34 = u(frac(abs(f(v41))));
                v28 = u(f(0x4ceb79a3u) * f(v28));
                v18 = u(1.0 / f(v21));
                v30 = u(f(v32) * f(0x3c800000u) + f(v30));
                v32 = u(frac(f(v33)));
                v33 = u(f(v35) * abs(f(v19)));
                v26 = u(frac(abs(f(v26))));
                v20 = u(f(0x4ceb79a3u) * f(v20));
                v19 = u(1.0 / f(v13));
                v27 = u(f(v29) * f(0x3d000000u) + f(v27));
                v29 = u(frac(f(v31)));
                v22 = u(f(v34) * abs(f(v22)));
                v28 = u(frac(abs(f(v28))));
                v18 = u(f(0x4ceb79a3u) * f(v18));
                v30 = u(f(v32) * f(0x3d000000u) + f(v30));
                v31 = u(frac(f(v33)));
                v24 = u(f(v26) * abs(f(v24)));
                v20 = u(frac(abs(f(v20))));
                v19 = u(f(0x4ceb79a3u) * f(v19));
                v26 = u(f(v29) * f(0x3d800000u) + f(v27));
                v22 = u(frac(f(v22)));
                v25 = u(f(v28) * abs(f(v25)));
                v18 = u(frac(abs(f(v18))));
                v27 = u(f(v31) * f(0x3d800000u) + f(v30));
                v24 = u(frac(f(v24)));
                v20 = u(f(v20) * abs(f(v23)));
                v19 = u(frac(abs(f(v19))));
                v22 = u(f(v22) * f(0x3e000000u) + f(v26));
                v23 = u(frac(f(v25)));
                v18 = u(f(v18) * abs(f(v21)));
                v21 = u(f(v24) * f(0x3e000000u) + f(v27));
                v20 = u(frac(f(v20)));
                v13 = u(f(v19) * abs(f(v13)));
                v22 = u(f(v23) * f(0x3e800000u) + f(v22));
                v18 = u(frac(f(v18)));
                v19 = u(f(v20) * f(0x3e800000u) + f(v21));
                v13 = u(frac(f(v13)));
                v22 = u(0.5 * f(v18) + f(v22));
                v19 = u(0.5 * f(v13) + f(v19));
                v20 = u(f(v10) * f(v22));
                v13 = u(f(v10) * f(v19));
                v20 = u(log2(abs(f(v20))));
                v13 = u(log2(abs(f(v13))));
                v20 = u(f(v20) * f(v49));
                v13 = u(f(v13) * f(v49));
                v20 = u(exp2(f(v20)));
                v13 = u(exp2(f(v13)));
                v20 = u(f(v20) * f(v48));
                v13 = u(f(v13) * f(v48));
                v20 = u(min(f(v20), f(v13)));
                v13 = 0x0u;
            }
            {
                uint c_out = exec_lo != 0u && (!(f(v20) < f(v6))) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
                exec_lo = c_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v20 = u(f(v12) * f(v19));
                    v21 = u(frac(f(v20)));
                    v20 = u(f(v3) * f(v22));
                    v21 = u(f(v12) * f(v19) + -f(v21));
                    v20 = u(frac(f(v20)));
                    v19 = u(f(0x3e800000u) * f(v21));
                    v20 = u(f(v3) * f(v22) + -f(v20));
                    v18 = u((frac(abs(f(v19)))) * 4.0);
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v21)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v12 = u(f(0x3e800000u) * f(v20));
                    v18 = (vcc_lo & 1u) != 0u ? (v18 ^ 0x80000000u) : v18;
                    v12 = u((frac(abs(f(v12)))) * 4.0);
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v20)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v3 = cvt_i32(f(v18));
                    v12 = (vcc_lo & 1u) != 0u ? (v12 ^ 0x80000000u) : v12;
                    v3 = v3 << (0x2u & 31u);
                    v12 = cvt_i32(f(v12));
                    v3 = abs_diff(v12, 0x0u) + v3;
                    v3 = v3 << (0x2u & 31u);
                    {
                        uint o_at = (v3 + 0u) >> 2;
                        v3 = table_1f24[o_at + 0u];
                    }
                    v12 = u(log2(abs(f(v10))));
                    v12 = u(f(v12) * f(v47));
                    v12 = u(exp2(f(v12)));
                    v12 = u(f(v12) * f(v46));
                    v3 = u(f(0x3d800000u) * f(v3));
                }
                {
                    uint c_out = exec_lo != 0u && (!(f(v12) < f(v3))) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                    exec_lo = c_out;
                }
                if (exec_lo != 0u) {
                    v13 = v10;
                }
            }
        }
        exec_lo = s14;
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v13)) ? 1u : 0u;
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
            uint m_out = ((s48 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s48 = m_out;
            s49 = 0u;
        }
        if (!(scc == 0u)) {
            exec_lo = s48;
            scc = 1u;
            if (exec_lo != 0u) {
                v3 = s24;
                v3 = u(f(s25) - f(v3));
                v3 = u(1.0 / f(v3));
                v12 = s25;
                {
                    float4 t_out = f(PfxWord(draw_block, uint(73))) == 0.0 ? float4(1.0, 1.0, 1.0, 1.0) : float4(1.0, 1.0, 1.0, 1.0) -
                        PfxSampleLod(depth_texture, SMP_POINT_CLAMP, float2(f(v4), f(v5)), 0.0);
                    v10 = u(t_out.x);
                }
                v12 = u(f(s24) * -f(v12));
                v12 = u(f(v12) * f(v3));
            }
            vcc_hi = s_bfe_u(s34, 0xe0004u);
            scc = vcc_hi != 0u ? 1u : 0u;
            scc = vcc_hi > 0x0u ? 1u : 0u;
            if (exec_lo != 0u) {
                v10 = u(-f(s25) * f(v3) + f(v10));
                v3 = u(1.0 / f(v10));
                v2 = u(f(v12) * f(v3) + -f(v2));
                v12 = u(clamp(f(v2) * f(v11), 0.0, 1.0));
                v3 = u(f(v13) * f(v12));
                v10 = v12;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v2 = u(clamp(max(0.0, f(v3)), 0.0, 1.0));
                }
                vcc_lo = s_bfe_u(s34, 0x40012u);
                scc = vcc_lo != 0u ? 1u : 0u;
                if (exec_lo != 0u) {
                    v10 = v12;
                    v11 = 0x3f800000u;
                }
                if (!(scc == 0u)) {
                    scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        if (exec_lo != 0u) {
                            v2 = v12;
                        }
                        scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
                        if (exec_lo != 0u) {
                            v10 = 0x3f800000u;
                            v11 = v3;
                        }
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v2 = 0x0u;
                            }
                            scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v10 = v12;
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
                            v0 = u(f(v39) * f(v39));
                            v0 = u(f(v38) * f(v38) + f(v0));
                            v2 = u(clamp(sqrt(f(v0)), 0.0, 1.0));
                            v11 = v3;
                        }
                    }
                }
                if (exec_lo != 0u) {
                    v0 = abs_diff(vcc_hi, 0x0u) + v69;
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
                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                        v0 = u(t_out.x);
                        v1 = u(t_out.y);
                        v2 = u(t_out.z);
                        v3 = u(t_out.w);
                    }
                    v7 = u(f(v0) * f(v7));
                    v8 = u(f(v1) * f(v8));
                    v9 = u(f(v2) * f(v9));
                    v3 = u(f(v11) * f(v3));
                }
            }
            if (exec_lo != 0u) {
                v0 = u(f(v10) * f(v3));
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
                uint m_out = ((s48 & 1u) & (~(vcc_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s48 = m_out;
                s49 = 0u;
            }
            if (!(scc == 0u)) {
                exec_lo = s48;
                scc = 1u;
                {
                    uint c_out = exec_lo != 0u && (0.0 < f(v6)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                s0 = PfxWord(draw_block, uint(76));
                s1 = PfxWord(draw_block, uint(77));
                s2 = PfxWord(draw_block, uint(78));
                s3 = PfxWord(draw_block, uint(79));
                if (exec_lo != 0u) {
                    v0 = u(f(s3) * f(v0));
                    v10 = v0;
                }
                {
                    uint s_in = (vcc_lo & 1u);
                    uint s_old = exec_lo;
                    exec_lo = (s_in & exec_lo);
                    scc = exec_lo != 0u ? 1u : 0u;
                    s12 = s_old;
                    s13 = 0u;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v10 = 0x0u;
                    }
                    {
                        uint c_out = exec_lo != 0u && (!(f(v0) < f(v6))) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    vcc_lo = 0x3f7ffffeu;
                    {
                        uint c_out = exec_lo != 0u && (f(vcc_lo) <= f(v65)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v10 = (vcc_lo & 1u) != 0u ? 0x3f800000u : v0;
                    }
                }
                exec_lo = s12;
                vcc_lo = 0x34000000u;
                {
                    uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v10)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                {
                    uint m_out = ((vcc_lo & 1u) & (s12 & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    vcc_lo = m_out;
                    vcc_hi = 0u;
                }
                {
                    uint m_out = ((s48 & 1u) & (~(vcc_lo & 1u) & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    s48 = m_out;
                    s49 = 0u;
                }
                if (!(scc == 0u)) {
                    exec_lo = s48;
                    scc = 1u;
                    if (exec_lo != 0u) {
                        {
                            uint b_at = (v70 * 560u + 504u) >> 2;
                            v0 = PfxWord(material, uint(b_at + 0u));
                        }
                    }
                    {
                        uint c_out = exec_lo != 0u && (0x0u < v0) ? 1u : 0u;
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
                            v0 = abs_diff(v0, 0x0u) + v69;
                            v1 = v0 >> (0xbu & 31u);
                            v1 = v1 << (0x6u & 31u);
                            v1 = u(float(v1));
                            v2 = u(clamp(max(0.0, f(v68)), 0.0, 1.0));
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
                                float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                                v58 = u(t_out.x);
                                v59 = u(t_out.y);
                                v60 = u(t_out.z);
                            }
                        }
                    }
                    s32 = PfxWord(fog, uint(0));
                    s33 = PfxWord(fog, uint(1));
                    s34 = PfxWord(fog, uint(2));
                    s35 = PfxWord(fog, uint(3));
                    s36 = PfxWord(fog, uint(4));
                    s37 = PfxWord(fog, uint(5));
                    s38 = PfxWord(fog, uint(6));
                    s39 = PfxWord(fog, uint(7));
                    exec_lo = s20;
                    s8 = PfxWord(fog, uint(20));
                    s9 = PfxWord(fog, uint(21));
                    s10 = PfxWord(fog, uint(22));
                    s11 = PfxWord(fog, uint(23));
                    s12 = PfxWord(fog, uint(24));
                    s13 = PfxWord(fog, uint(25));
                    s14 = PfxWord(fog, uint(26));
                    s15 = PfxWord(fog, uint(27));
                    s16 = PfxWord(fog, uint(28));
                    s17 = PfxWord(fog, uint(29));
                    s18 = PfxWord(fog, uint(30));
                    s19 = PfxWord(fog, uint(31));
                    s20 = PfxWord(fog, uint(32));
                    s21 = PfxWord(fog, uint(33));
                    s22 = PfxWord(fog, uint(34));
                    s23 = PfxWord(fog, uint(35));
                    s24 = PfxWord(fog, uint(12));
                    s25 = PfxWord(fog, uint(13));
                    s26 = PfxWord(fog, uint(14));
                    s27 = PfxWord(fog, uint(15));
                    s30 = PfxWord(fog, uint(8));
                    s31 = PfxWord(fog, uint(9));
                    s4 = PfxWord(fog, uint(10));
                    s5 = 0x34000000u;
                    {
                        uint c_out = exec_lo != 0u && (f(s5) > f(v58)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v12 = (vcc_lo & 1u) != 0u ? 0x3f800000u : v58;
                    }
                    {
                        uint c_out = exec_lo != 0u && (f(s5) > f(v59)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v11 = (vcc_lo & 1u) != 0u ? 0x3f800000u : v59;
                        v0 = s33;
                        v0 = u(f(s32) * f(v14) + f(v0));
                        v0 = u(1.0 / f(v0));
                        v0 = u(f(v0) - f(s34));
                        v0 = u(max(0.0, f(v0)));
                        v0 = u(clamp(f(s35) * f(v0), 0.0, 1.0));
                        v6 = u(sqrt(f(v0)));
                        {
                            float4 t_out = PfxSample3DLod(fog_texture, SMP_LINEAR_CLAMP, float3(f(v4), f(v5), f(v6)), 0.0);
                            v0 = u(t_out.x);
                            v1 = u(t_out.y);
                            v2 = u(t_out.z);
                            v3 = u(t_out.w);
                        }
                        v5 = s21;
                        v4 = s20;
                        v6 = u(f(s16) * f(v17) + f(v4));
                        v5 = u(f(s17) * f(v17) + f(v5));
                        v14 = s22;
                        v5 = u(f(s13) * f(v16) + f(v5));
                        v6 = u(f(s12) * f(v16) + f(v6));
                        v5 = u(f(s9) * f(v15) + f(v5));
                        v6 = u(f(s8) * f(v15) + f(v6));
                        v14 = u(f(s18) * f(v17) + f(v14));
                        v13 = u(max(f(s25), f(v5)));
                        v4 = u(min(f(s25), f(v5)));
                        v6 = u(f(s24) - f(v6));
                        v14 = u(f(s14) * f(v16) + f(v14));
                        v13 = u(f(v13) - f(v4));
                        v6 = u(f(v6) * f(v6));
                        v16 = u(f(s25) - f(v5));
                        v14 = u(f(s10) * f(v15) + f(v14));
                        v5 = u(1.0 / f(v13));
                        v14 = u(f(s26) - f(v14));
                        v6 = u(f(v16) * f(v16) + f(v6));
                        v13 = u(f(s30) * f(v5));
                        v6 = u(f(v14) * f(v14) + f(v6));
                        v13 = u(clamp(f(v4) * -f(v5) + f(v13), 0.0, 1.0));
                        v5 = u(sqrt(f(v6)));
                        v4 = u(f(v5) * f(v13));
                        v4 = u(min(f(s4), f(v4)));
                        v4 = u(-f(s31) * f(v4));
                        v4 = u(f(0x3fb8aa3bu) * f(v4));
                        v6 = u(exp2(f(v4)));
                    }
                    {
                        uint c_out = exec_lo != 0u && (f(s5) > f(v60)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v4 = (vcc_lo & 1u) != 0u ? 0x3f800000u : v60;
                        v5 = u(f(s39) * f(v4));
                        v4 = u(1.0 - f(s28));
                        v4 = u(clamp(f(v4) * f(v10), 0.0, 1.0));
                    }
                    vcc_lo = 0xbf317218u;
                    if (exec_lo != 0u) {
                        v13 = u(min(f(v3), f(v6)));
                        v14 = u(f(v7) * f(v13));
                        v3 = u(log2(f(v13)));
                        v15 = u(f(v8) * f(v13));
                        v8 = u(f(v9) * f(v13));
                        v3 = u(clamp(f(vcc_lo) * f(v3), 0.0, 1.0));
                        v14 = u(f(v12) * f(v0) + f(v14));
                        v15 = u(f(v12) * f(v1) + f(v15));
                        v8 = u(f(v12) * f(v2) + f(v8));
                        v6 = u(f(s36) * f(v11) + -f(v14));
                        v3 = u(f(v5) * f(v3));
                        v5 = u(f(s37) * f(v11) + -f(v15));
                        v7 = u(f(s38) * f(v11) + -f(v8));
                        v14 = u(f(v6) * f(v3) + f(v14));
                        v15 = u(f(v5) * f(v3) + f(v15));
                        v8 = u(f(v7) * f(v3) + f(v8));
                        v0 = u(f(v10) * f(v14));
                        v1 = u(f(v10) * f(v15));
                        v2 = u(f(v10) * f(v8));
                        v0 = packHalf2x16(float2(f(v0), f(v1)));
                        v1 = packHalf2x16(float2(f(v2), f(v4)));
                    }
                    exec_lo = s48;
                    if (exec_lo == 0u) discard;
                    color0 = float4(unpackHalf2x16(v0), unpackHalf2x16(v1));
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
    attr4 = inp.loc4;
    attr5 = inp.loc5;
    attr6 = inp.loc6;
    attr7 = inp.loc8;
    attr8 = inp.loc10;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    return o;
}
