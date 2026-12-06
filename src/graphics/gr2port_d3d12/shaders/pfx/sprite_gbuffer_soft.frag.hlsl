// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/sprite_gbuffer_soft.frag.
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
static const uint table_172c[32] = {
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
    float4 loc5 : TEXCOORD5;
    float4 loc6 : TEXCOORD6;
    float4 loc7 : TEXCOORD7;
    float4 loc8 : TEXCOORD8;
    float4 loc9 : TEXCOORD9;
    nointerpolation float4 loc10 : TEXCOORD10;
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
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u, v36 = 0u, v37 = 0u, v38 = 0u, v39 = 0u;
    uint v40 = 0u, v41 = 0u, v42 = 0u, v43 = 0u, v44 = 0u, v45 = 0u, v46 = 0u, v47 = 0u;
    uint v48 = 0u, v49 = 0u, v50 = 0u, v51 = 0u, v52 = 0u, v53 = 0u, v54 = 0u, v55 = 0u;
    uint v56 = 0u, v57 = 0u, v58 = 0u, v59 = 0u, v60 = 0u, v61 = 0u, v62 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s12 = 0u, s13 = 0u;
    uint s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u;
    uint s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s36 = 0u, s37 = 0u;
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
    s28 = PfxWord(draw_block, uint(84));
    s29 = PfxWord(draw_block, uint(85));
    s30 = PfxWord(draw_block, uint(86));
    s31 = PfxWord(draw_block, uint(87));
    m0 = s12;
    s36 = exec_lo;
    s37 = 0u;
    exec_lo = exec_lo;
    scc = 1u;
    if (exec_lo != 0u) {
        v5 = u(attr7.y);
        v60 = abs_diff(s31, 0x0u) + v5;
        {
            uint b_at = (v60 * 560u + 528u) >> 2;
            v45 = PfxWord(material, uint(b_at + 0u));
        }
        v46 = u(attr7.z);
        v58 = u(attr2.x);
        v55 = u(attr2.y);
        v5 = 0x3f800000u;
        v6 = 0x3f800000u;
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
        v59 = abs_diff(v45, 0x0u) + v46;
        {
            uint b_at = (v59 * 560u + 16u) >> 2;
            v45 = PfxWord(material, uint(b_at + 0u));
            v46 = PfxWord(material, uint(b_at + 1u));
            v47 = PfxWord(material, uint(b_at + 2u));
            v48 = PfxWord(material, uint(b_at + 3u));
        }
        {
            uint b_at = (v59 * 560u) >> 2;
            v56 = PfxWord(material, uint(b_at + 0u));
            v57 = PfxWord(material, uint(b_at + 1u));
        }
    }
    vcc_lo = s_bfe_u(s30, 0x10003u);
    scc = vcc_lo != 0u ? 1u : 0u;
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v5 = bfe_u(v4, 0x8u, 0x1u);
            v54 = (0x1u & v5) | (~0x1u & v58);
            v53 = 0x0u;
            v5 = 0x3f800000u;
            v6 = 0x3f800000u;
            {
                float4 t_out = PfxSampleBias(texture0, SMP_LINEAR_REPEAT, float2(f(v54), f(v55)), f(v53));
                v8 = u(t_out.x);
            }
            v7 = 0x3f800000u;
        }
    } else {
        if (exec_lo != 0u) {
            v5 = bfe_u(v4, 0x8u, 0x1u);
            v6 = (0x1u & v5) | (~0x1u & v58);
            v5 = 0x0u;
            v7 = v55;
            {
                float4 t_out = PfxSampleBias(texture0, SMP_LINEAR_REPEAT, float2(f(v6), f(v7)), f(v5));
                v5 = u(t_out.x);
                v6 = u(t_out.y);
                v7 = u(t_out.z);
                v8 = u(t_out.w);
            }
        }
    }
    if (exec_lo != 0u) {
        v9 = u(f(0x3e59b3d0u) * f(v5));
        v11 = u(f(v6) * f(0x3f371759u) + f(v9));
    }
    vcc_lo = s_bfe_u(s30, 0x10002u);
    scc = vcc_lo != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        {
            uint b_at = (v60 * 560u) >> 2;
            v17 = PfxWord(material, uint(b_at + 0u));
            v18 = PfxWord(material, uint(b_at + 1u));
            v19 = PfxWord(material, uint(b_at + 2u));
            v20 = PfxWord(material, uint(b_at + 3u));
        }
        v11 = u(f(v7) * f(0x3d93dd98u) + f(v11));
        v39 = u(2.0 * f(v5) + -1.0);
        v10 = u(attr3.x);
        v53 = u(2.0 * f(v6) + -1.0);
        v12 = u(attr3.y);
    }
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v37 = u(f(v8) * f(v11));
        v10 = u(f(v39) * f(v18) + f(v10));
        v12 = u(f(v53) * f(v18) + f(v12));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v9 = bfe_u(v4, 0x8u, 0x1u);
            v11 = (0x1u & v9) | (~0x1u & v10);
            v10 = 0x0u;
            v9 = 0x3f800000u;
            {
                float4 t_out = PfxSampleBias(texture1, SMP_LINEAR_REPEAT, float2(f(v11), f(v12)), f(v10));
                v12 = u(t_out.x);
            }
            v10 = 0x3f800000u;
            v11 = 0x3f800000u;
        }
    } else {
        if (exec_lo != 0u) {
            v9 = bfe_u(v4, 0x8u, 0x1u);
            v10 = (0x1u & v9) | (~0x1u & v10);
            v9 = 0x0u;
            v11 = v12;
            {
                float4 t_out = PfxSampleBias(texture1, SMP_LINEAR_REPEAT, float2(f(v10), f(v11)), f(v9));
                v9 = u(t_out.x);
                v10 = u(t_out.y);
                v11 = u(t_out.z);
                v12 = u(t_out.w);
            }
        }
    }
    if (exec_lo != 0u) {
        v15 = u(f(0x3e59b3d0u) * f(v9));
        v15 = u(f(v10) * f(0x3f371759u) + f(v15));
        v14 = u(attr4.x);
        {
            uint b_at = (v60 * 560u + 16u) >> 2;
            v49 = PfxWord(material, uint(b_at + 0u));
            v50 = PfxWord(material, uint(b_at + 1u));
            v51 = PfxWord(material, uint(b_at + 2u));
            v52 = PfxWord(material, uint(b_at + 3u));
        }
        v16 = u(attr4.y);
    }
    vcc_lo = s_bfe_u(s30, 0x10001u);
    scc = vcc_lo != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v15 = u(f(v11) * f(0x3d93dd98u) + f(v15));
        v13 = u(f(v19) * f(v39) + f(v14));
        v18 = u(2.0 * f(v9) + -1.0);
        v40 = u(2.0 * f(v10) + -1.0);
    }
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v16 = u(f(v53) * f(v19) + f(v16));
        v38 = u(f(v12) * f(v15));
        v13 = u(f(v18) * f(v51) + f(v13));
        v16 = u(f(v40) * f(v51) + f(v16));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v14 = bfe_u(v4, 0x8u, 0x1u);
            v15 = (0x1u & v14) | (~0x1u & v13);
            v14 = 0x0u;
            v13 = 0x3f800000u;
            {
                float4 t_out = PfxSampleBias(texture2, SMP_LINEAR_REPEAT, float2(f(v15), f(v16)), f(v14));
                v16 = u(t_out.x);
            }
            v14 = 0x3f800000u;
            v15 = 0x3f800000u;
        }
    } else {
        if (exec_lo != 0u) {
            v14 = bfe_u(v4, 0x8u, 0x1u);
            v14 = (0x1u & v14) | (~0x1u & v13);
            v13 = 0x0u;
            v15 = v16;
            {
                float4 t_out = PfxSampleBias(texture2, SMP_LINEAR_REPEAT, float2(f(v14), f(v15)), f(v13));
                v13 = u(t_out.x);
                v14 = u(t_out.y);
                v15 = u(t_out.z);
                v16 = u(t_out.w);
            }
        }
    }
    if (exec_lo != 0u) {
        v19 = u(attr5.x);
        v17 = u(f(0x3e59b3d0u) * f(v13));
        v50 = u(attr5.y);
        v49 = u(f(v20) * f(v39) + f(v19));
        v39 = u(f(v14) * f(0x3f371759u) + f(v17));
    }
    {
        uint r_out = s30 & 0x1u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v50 = u(f(v53) * f(v20) + f(v50));
        v51 = u(2.0 * f(v13) + -1.0);
        v39 = u(f(v15) * f(0x3d93dd98u) + f(v39));
    }
    scc = vcc_lo > 0x0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v49 = u(f(v18) * f(v52) + f(v49));
        {
            uint b_at = (v60 * 560u + 32u) >> 2;
            v17 = PfxWord(material, uint(b_at + 0u));
            v18 = PfxWord(material, uint(b_at + 1u));
            v19 = PfxWord(material, uint(b_at + 2u));
            v20 = PfxWord(material, uint(b_at + 3u));
        }
        v50 = u(f(v40) * f(v52) + f(v50));
        v40 = u(2.0 * f(v14) + -1.0);
        v39 = u(f(v16) * f(v39));
        v49 = u(f(v51) * f(v20) + f(v49));
        v20 = u(f(v20) * f(v40) + f(v50));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v4 = bfe_u(v4, 0x8u, 0x1u);
            v19 = (0x1u & v4) | (~0x1u & v49);
            v18 = 0x0u;
            v17 = 0x3f800000u;
            {
                float4 t_out = PfxSampleBias(texture3, SMP_LINEAR_REPEAT, float2(f(v19), f(v20)), f(v18));
                v20 = u(t_out.x);
            }
            v18 = 0x3f800000u;
            v19 = 0x3f800000u;
        }
    } else {
        if (exec_lo != 0u) {
            v4 = bfe_u(v4, 0x8u, 0x1u);
            v18 = (0x1u & v4) | (~0x1u & v49);
            v17 = 0x0u;
            v19 = v20;
            {
                float4 t_out = PfxSampleBias(texture3, SMP_LINEAR_REPEAT, float2(f(v18), f(v19)), f(v17));
                v17 = u(t_out.x);
                v18 = u(t_out.y);
                v19 = u(t_out.z);
                v20 = u(t_out.w);
            }
        }
    }
    vcc_lo = s_bfe_u(s28, 0x3000fu);
    scc = vcc_lo != 0u ? 1u : 0u;
    s12 = m0;
    m0 = vcc_lo;
    vcc_hi = 0x4u * vcc_lo;
    vcc_lo = s_bfe_u(s29, 0x3001bu);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    if (exec_lo != 0u) {
        v4 = u(f(0x3e59b3d0u) * f(v17));
        v4 = u(f(v18) * f(0x3f371759u) + f(v4));
        v4 = u(f(v19) * f(0x3d93dd98u) + f(v4));
        v40 = u(f(v20) * f(v4));
        switch (m0) {
            case 0u: v49 = v37;
            break;
            case 1u: v49 = v38;
            break;
            case 2u: v49 = v39;
            break;
            case 3u: v49 = v40;
            break;
            case 4u: v49 = v41;
            break;
            case 5u: v49 = v42;
            break;
            case 6u: v49 = v43;
            break;
            case 7u: v49 = v44;
            break;
            default: v49 = 0u;
            break;
        }
    }
    m0 = s12;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s12 = r_out;
    }
    vcc_lo = s_bfe_u(s28, 0x3000cu);
    scc = vcc_lo != 0u ? 1u : 0u;
    {
        uint o_at = s12 >> 2;
        s12 = table_172c[o_at + 0u];
        s13 = table_172c[o_at + 1u];
        s14 = table_172c[o_at + 2u];
        s15 = table_172c[o_at + 3u];
    }
    s20 = m0;
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v51 = v5;
            break;
            case 4u: v51 = v9;
            break;
            case 8u: v51 = v13;
            break;
            case 12u: v51 = v17;
            break;
            case 16u: v51 = v21;
            break;
            case 20u: v51 = v25;
            break;
            case 24u: v51 = v29;
            break;
            case 28u: v51 = v33;
            break;
            default: v51 = 0u;
            break;
        }
    }
    vcc_hi = 0x4u * vcc_lo;
    if (exec_lo != 0u) {
        v54 = s12;
        v54 = u(f(s12) * f(v51) + -f(v54));
        v54 = u(1.0 + f(v54));
        v61 = u(1.0 - f(s12));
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
            case 0u: v53 = v8;
            break;
            case 4u: v53 = v12;
            break;
            case 8u: v53 = v16;
            break;
            case 12u: v53 = v20;
            break;
            case 16u: v53 = v24;
            break;
            case 20u: v53 = v28;
            break;
            case 24u: v53 = v32;
            break;
            case 28u: v53 = v36;
            break;
            default: v53 = 0u;
            break;
        }
        v60 = s13;
        v60 = u(f(v53) * f(s13) + -f(v60));
        v53 = u(1.0 - f(s14));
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
    }
    m0 = vcc_lo;
    vcc_lo = s_bfe_u(s29, 0x30018u);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s21 = r_out;
    }
    s16 = table_172c[(s21 >> 2) + 0u];
    s17 = table_172c[(s21 >> 2) + 1u];
    s18 = table_172c[(s21 >> 2) + 2u];
    s19 = table_172c[(s21 >> 2) + 3u];
    vcc_lo = s_bfe_u(s29, 0x30015u);
    scc = vcc_lo != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v4 = v37;
            break;
            case 1u: v4 = v38;
            break;
            case 2u: v4 = v39;
            break;
            case 3u: v4 = v40;
            break;
            case 4u: v4 = v41;
            break;
            case 5u: v4 = v42;
            break;
            case 6u: v4 = v43;
            break;
            case 7u: v4 = v44;
            break;
            default: v4 = 0u;
            break;
        }
    }
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        v51 = u(f(s14) * f(v49));
        v50 = u(f(s12) * f(v50) + f(v61));
        v61 = u(f(s12) * f(v52) + f(v61));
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
        v41 = u(1.0 + f(v60));
        v60 = u(-f(s14) * f(v54) + f(v54));
        switch (m0) {
            case 0u: v54 = v5;
            break;
            case 4u: v54 = v9;
            break;
            case 8u: v54 = v13;
            break;
            case 12u: v54 = v17;
            break;
            case 16u: v54 = v21;
            break;
            case 20u: v54 = v25;
            break;
            case 24u: v54 = v29;
            break;
            case 28u: v54 = v33;
            break;
            default: v54 = 0u;
            break;
        }
    }
    scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
    s20 = s20;
    if (exec_lo != 0u) {
        v50 = u(f(v53) * f(v50) + f(v51));
        v41 = u(f(v53) * f(v41) + f(v51));
        v51 = u(f(v61) * f(v53) + f(v51));
        v61 = u(1.0 - f(s16));
        switch (m0) {
            case 0u: v53 = v6;
            break;
            case 4u: v53 = v10;
            break;
            case 8u: v53 = v14;
            break;
            case 12u: v53 = v18;
            break;
            case 16u: v53 = v22;
            break;
            case 20u: v53 = v26;
            break;
            case 24u: v53 = v30;
            break;
            case 28u: v53 = v34;
            break;
            default: v53 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v22 = v8;
            break;
            case 4u: v22 = v12;
            break;
            case 8u: v22 = v16;
            break;
            case 12u: v22 = v20;
            break;
            case 16u: v22 = v24;
            break;
            case 20u: v22 = v28;
            break;
            case 24u: v22 = v32;
            break;
            case 28u: v22 = v36;
            break;
            default: v22 = 0u;
            break;
        }
        v24 = s16;
        v24 = u(f(s16) * f(v54) + -f(v24));
        v54 = u(1.0 + f(v24));
        v23 = u(f(s18) * f(v4));
        v53 = u(f(s16) * f(v53) + f(v61));
        v24 = u(1.0 - f(s18));
        v62 = u(-f(s18) * f(v54) + f(v54));
        v61 = u(f(s16) * f(v52) + f(v61));
        v21 = u(f(v24) * f(v53) + f(v23));
    }
    m0 = s20;
    if (exec_lo != 0u) {
        v60 = u(f(s14) * f(v49) + f(v60));
        v49 = s17;
        v49 = u(f(v22) * f(s17) + -f(v49));
        v22 = u(1.0 + f(v49));
        v22 = u(f(v24) * f(v22) + f(v23));
        v23 = u(f(v61) * f(v24) + f(v23));
        v62 = u(f(s18) * f(v4) + f(v62));
    }
    if (!(scc == 0u)) {
        scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v24 = 0x3f800000u;
            }
            scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v52 = 0x3f800000u;
                v53 = 0x3f800000u;
                v54 = 0x3f800000u;
            }
            if (!(scc != 0u)) {
                if (exec_lo != 0u) {
                    v24 = u(f(v60) * f(v62));
                    v52 = u(f(v50) * f(v21));
                    v53 = u(f(v51) * f(v23));
                    v54 = u(f(v41) * f(v22));
                }
            }
        } else {
            if (exec_lo != 0u) {
                v24 = u(f(v60) * f(v41) + f(v62));
                v52 = u(f(v50) * f(v41) + f(v21));
                v53 = u(f(v51) * f(v41) + f(v23));
                v54 = u(f(v41) + f(v22));
            }
        }
    } else {
        if (exec_lo != 0u) {
            v49 = u(1.0 - f(v41));
            v24 = u(f(v60) * f(v41));
            v52 = u(f(v50) * f(v41));
            v53 = u(f(v51) * f(v41));
            v54 = u(f(v22) * f(v49) + f(v41));
            v24 = u(f(v49) * f(v62) + f(v24));
            v52 = u(f(v49) * f(v21) + f(v52));
            v53 = u(f(v49) * f(v23) + f(v53));
        }
    }
    vcc_lo = s_bfe_u(s28, 0x30009u);
    scc = vcc_lo != 0u ? 1u : 0u;
    s12 = m0;
    m0 = vcc_lo;
    if (exec_lo != 0u) {
        v21 = u(clamp(max(0.0, f(v24)), 0.0, 1.0));
    }
    vcc_hi = 0x4u * vcc_lo;
    vcc_lo = s_bfe_u(s29, 0x30012u);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    if (exec_lo != 0u) {
        v4 = u(f(0x3e59b3d0u) * f(v21));
        v22 = u(clamp(max(0.0, f(v52)), 0.0, 1.0));
        v23 = u(clamp(max(0.0, f(v53)), 0.0, 1.0));
        v24 = u(clamp(max(0.0, f(v54)), 0.0, 1.0));
        v4 = u(f(v22) * f(0x3f371759u) + f(v4));
        v4 = u(f(v23) * f(0x3d93dd98u) + f(v4));
        v41 = u(f(v24) * f(v4));
        switch (m0) {
            case 0u: v49 = v37;
            break;
            case 1u: v49 = v38;
            break;
            case 2u: v49 = v39;
            break;
            case 3u: v49 = v40;
            break;
            case 4u: v49 = v41;
            break;
            case 5u: v49 = v42;
            break;
            case 6u: v49 = v43;
            break;
            case 7u: v49 = v44;
            break;
            default: v49 = 0u;
            break;
        }
    }
    m0 = s12;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s12 = r_out;
    }
    vcc_lo = s_bfe_u(s28, 0x30006u);
    scc = vcc_lo != 0u ? 1u : 0u;
    {
        uint o_at = s12 >> 2;
        s12 = table_172c[o_at + 0u];
        s13 = table_172c[o_at + 1u];
        s14 = table_172c[o_at + 2u];
        s15 = table_172c[o_at + 3u];
    }
    s20 = m0;
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v51 = v5;
            break;
            case 4u: v51 = v9;
            break;
            case 8u: v51 = v13;
            break;
            case 12u: v51 = v17;
            break;
            case 16u: v51 = v21;
            break;
            case 20u: v51 = v25;
            break;
            case 24u: v51 = v29;
            break;
            case 28u: v51 = v33;
            break;
            default: v51 = 0u;
            break;
        }
    }
    vcc_hi = 0x4u * vcc_lo;
    if (exec_lo != 0u) {
        v54 = s12;
        v54 = u(f(s12) * f(v51) + -f(v54));
        v54 = u(1.0 + f(v54));
        v61 = u(1.0 - f(s12));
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
            case 0u: v53 = v8;
            break;
            case 4u: v53 = v12;
            break;
            case 8u: v53 = v16;
            break;
            case 12u: v53 = v20;
            break;
            case 16u: v53 = v24;
            break;
            case 20u: v53 = v28;
            break;
            case 24u: v53 = v32;
            break;
            case 28u: v53 = v36;
            break;
            default: v53 = 0u;
            break;
        }
        v60 = s13;
        v60 = u(f(v53) * f(s13) + -f(v60));
        v53 = u(1.0 - f(s14));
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
    }
    m0 = vcc_lo;
    vcc_lo = s_bfe_u(s29, 0x3000fu);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s21 = r_out;
    }
    s16 = table_172c[(s21 >> 2) + 0u];
    s17 = table_172c[(s21 >> 2) + 1u];
    s18 = table_172c[(s21 >> 2) + 2u];
    s19 = table_172c[(s21 >> 2) + 3u];
    vcc_lo = s_bfe_u(s29, 0x3000cu);
    scc = vcc_lo != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v4 = v37;
            break;
            case 1u: v4 = v38;
            break;
            case 2u: v4 = v39;
            break;
            case 3u: v4 = v40;
            break;
            case 4u: v4 = v41;
            break;
            case 5u: v4 = v42;
            break;
            case 6u: v4 = v43;
            break;
            case 7u: v4 = v44;
            break;
            default: v4 = 0u;
            break;
        }
    }
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        v51 = u(f(s14) * f(v49));
        v50 = u(f(s12) * f(v50) + f(v61));
        v61 = u(f(s12) * f(v52) + f(v61));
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
        v42 = u(1.0 + f(v60));
        v60 = u(-f(s14) * f(v54) + f(v54));
        switch (m0) {
            case 0u: v54 = v5;
            break;
            case 4u: v54 = v9;
            break;
            case 8u: v54 = v13;
            break;
            case 12u: v54 = v17;
            break;
            case 16u: v54 = v21;
            break;
            case 20u: v54 = v25;
            break;
            case 24u: v54 = v29;
            break;
            case 28u: v54 = v33;
            break;
            default: v54 = 0u;
            break;
        }
    }
    scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
    s20 = s20;
    if (exec_lo != 0u) {
        v50 = u(f(v53) * f(v50) + f(v51));
        v42 = u(f(v53) * f(v42) + f(v51));
        v51 = u(f(v61) * f(v53) + f(v51));
        v61 = u(1.0 - f(s16));
        switch (m0) {
            case 0u: v53 = v6;
            break;
            case 4u: v53 = v10;
            break;
            case 8u: v53 = v14;
            break;
            case 12u: v53 = v18;
            break;
            case 16u: v53 = v22;
            break;
            case 20u: v53 = v26;
            break;
            case 24u: v53 = v30;
            break;
            case 28u: v53 = v34;
            break;
            default: v53 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v26 = v8;
            break;
            case 4u: v26 = v12;
            break;
            case 8u: v26 = v16;
            break;
            case 12u: v26 = v20;
            break;
            case 16u: v26 = v24;
            break;
            case 20u: v26 = v28;
            break;
            case 24u: v26 = v32;
            break;
            case 28u: v26 = v36;
            break;
            default: v26 = 0u;
            break;
        }
        v28 = s16;
        v28 = u(f(s16) * f(v54) + -f(v28));
        v54 = u(1.0 + f(v28));
        v27 = u(f(s18) * f(v4));
        v53 = u(f(s16) * f(v53) + f(v61));
        v28 = u(1.0 - f(s18));
        v62 = u(-f(s18) * f(v54) + f(v54));
        v61 = u(f(s16) * f(v52) + f(v61));
        v25 = u(f(v28) * f(v53) + f(v27));
    }
    m0 = s20;
    if (exec_lo != 0u) {
        v60 = u(f(s14) * f(v49) + f(v60));
        v49 = s17;
        v49 = u(f(v26) * f(s17) + -f(v49));
        v26 = u(1.0 + f(v49));
        v26 = u(f(v28) * f(v26) + f(v27));
        v27 = u(f(v61) * f(v28) + f(v27));
        v62 = u(f(s18) * f(v4) + f(v62));
    }
    if (!(scc == 0u)) {
        scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v28 = 0x3f800000u;
            }
            scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v52 = 0x3f800000u;
                v53 = 0x3f800000u;
                v54 = 0x3f800000u;
            }
            if (!(scc != 0u)) {
                if (exec_lo != 0u) {
                    v28 = u(f(v60) * f(v62));
                    v52 = u(f(v50) * f(v25));
                    v53 = u(f(v51) * f(v27));
                    v54 = u(f(v42) * f(v26));
                }
            }
        } else {
            if (exec_lo != 0u) {
                v28 = u(f(v60) * f(v42) + f(v62));
                v52 = u(f(v50) * f(v42) + f(v25));
                v53 = u(f(v51) * f(v42) + f(v27));
                v54 = u(f(v42) + f(v26));
            }
        }
    } else {
        if (exec_lo != 0u) {
            v49 = u(1.0 - f(v42));
            v28 = u(f(v60) * f(v42));
            v52 = u(f(v50) * f(v42));
            v53 = u(f(v51) * f(v42));
            v54 = u(f(v26) * f(v49) + f(v42));
            v28 = u(f(v49) * f(v62) + f(v28));
            v52 = u(f(v49) * f(v25) + f(v52));
            v53 = u(f(v49) * f(v27) + f(v53));
        }
    }
    vcc_lo = s_bfe_u(s28, 0x30003u);
    scc = vcc_lo != 0u ? 1u : 0u;
    s12 = m0;
    m0 = vcc_lo;
    vcc_hi = 0x4u * vcc_lo;
    vcc_lo = s_bfe_u(s29, 0x30009u);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    if (exec_lo != 0u) {
        v25 = u(clamp(max(0.0, f(v28)), 0.0, 1.0));
        v4 = u(f(0x3e59b3d0u) * f(v25));
        v26 = u(clamp(max(0.0, f(v52)), 0.0, 1.0));
        v27 = u(clamp(max(0.0, f(v53)), 0.0, 1.0));
        v28 = u(clamp(max(0.0, f(v54)), 0.0, 1.0));
        v4 = u(f(v26) * f(0x3f371759u) + f(v4));
        v4 = u(f(v27) * f(0x3d93dd98u) + f(v4));
        v42 = u(f(v28) * f(v4));
        switch (m0) {
            case 0u: v49 = v37;
            break;
            case 1u: v49 = v38;
            break;
            case 2u: v49 = v39;
            break;
            case 3u: v49 = v40;
            break;
            case 4u: v49 = v41;
            break;
            case 5u: v49 = v42;
            break;
            case 6u: v49 = v43;
            break;
            case 7u: v49 = v44;
            break;
            default: v49 = 0u;
            break;
        }
    }
    m0 = s12;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s12 = r_out;
    }
    {
        uint r_out = s28 & 0x7u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    {
        uint o_at = s12 >> 2;
        s12 = table_172c[o_at + 0u];
        s13 = table_172c[o_at + 1u];
        s14 = table_172c[o_at + 2u];
        s15 = table_172c[o_at + 3u];
    }
    s20 = m0;
    m0 = vcc_hi;
    vcc_hi = 0x4u * vcc_lo;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v53 = v8;
            break;
            case 4u: v53 = v12;
            break;
            case 8u: v53 = v16;
            break;
            case 12u: v53 = v20;
            break;
            case 16u: v53 = v24;
            break;
            case 20u: v53 = v28;
            break;
            case 24u: v53 = v32;
            break;
            case 28u: v53 = v36;
            break;
            default: v53 = 0u;
            break;
        }
        v61 = u(1.0 - f(s12));
        v60 = s12;
        switch (m0) {
            case 0u: v52 = v5;
            break;
            case 4u: v52 = v9;
            break;
            case 8u: v52 = v13;
            break;
            case 12u: v52 = v17;
            break;
            case 16u: v52 = v21;
            break;
            case 20u: v52 = v25;
            break;
            case 24u: v52 = v29;
            break;
            case 28u: v52 = v33;
            break;
            default: v52 = 0u;
            break;
        }
        switch (m0) {
            case 0u: v51 = v6;
            break;
            case 4u: v51 = v10;
            break;
            case 8u: v51 = v14;
            break;
            case 12u: v51 = v18;
            break;
            case 16u: v51 = v22;
            break;
            case 20u: v51 = v26;
            break;
            case 24u: v51 = v30;
            break;
            case 28u: v51 = v34;
            break;
            default: v51 = 0u;
            break;
        }
        v51 = u(f(s12) * f(v51) + f(v61));
        v60 = u(f(s12) * f(v52) + -f(v60));
        v52 = u(1.0 - f(s14));
        v54 = s13;
        v54 = u(f(v53) * f(s13) + -f(v54));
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
    }
    m0 = vcc_lo;
    vcc_lo = s_bfe_u(s29, 0x30006u);
    scc = vcc_lo != 0u ? 1u : 0u;
    vcc_lo = vcc_lo * 0x10u;
    {
        uint r_out = vcc_lo + 0x40u;
        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x40u) ^ int(r_out))) < 0 ? 1u : 0u;
        s21 = r_out;
    }
    s16 = table_172c[(s21 >> 2) + 0u];
    s17 = table_172c[(s21 >> 2) + 1u];
    s18 = table_172c[(s21 >> 2) + 2u];
    s19 = table_172c[(s21 >> 2) + 3u];
    vcc_lo = s_bfe_u(s29, 0x30003u);
    scc = vcc_lo != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v4 = v37;
            break;
            case 1u: v4 = v38;
            break;
            case 2u: v4 = v39;
            break;
            case 3u: v4 = v40;
            break;
            case 4u: v4 = v41;
            break;
            case 5u: v4 = v42;
            break;
            case 6u: v4 = v43;
            break;
            case 7u: v4 = v44;
            break;
            default: v4 = 0u;
            break;
        }
    }
    m0 = vcc_hi;
    if (exec_lo != 0u) {
        switch (m0) {
            case 0u: v53 = v5;
            break;
            case 4u: v53 = v9;
            break;
            case 8u: v53 = v13;
            break;
            case 12u: v53 = v17;
            break;
            case 16u: v53 = v21;
            break;
            case 20u: v53 = v25;
            break;
            case 24u: v53 = v29;
            break;
            case 28u: v53 = v33;
            break;
            default: v53 = 0u;
            break;
        }
        v44 = u(1.0 + f(v60));
        v43 = u(1.0 + f(v54));
    }
    scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
    s20 = s20;
    if (exec_lo != 0u) {
        v61 = u(f(s12) * f(v50) + f(v61));
        v50 = u(f(s14) * f(v49));
        v44 = u(-f(s14) * f(v44) + f(v44));
        v43 = u(f(v52) * f(v43) + f(v50));
        v44 = u(f(s14) * f(v49) + f(v44));
        v49 = u(f(v52) * f(v51) + f(v50));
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
        v50 = u(f(v61) * f(v52) + f(v50));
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
        switch (m0) {
            case 0u: v30 = v8;
            break;
            case 4u: v30 = v12;
            break;
            case 8u: v30 = v16;
            break;
            case 12u: v30 = v20;
            break;
            case 16u: v30 = v24;
            break;
            case 20u: v30 = v28;
            break;
            case 24u: v30 = v32;
            break;
            case 28u: v30 = v36;
            break;
            default: v30 = 0u;
            break;
        }
        v31 = s16;
        v31 = u(f(s16) * f(v53) + -f(v31));
        v34 = s17;
        v35 = u(1.0 - f(s16));
        v34 = u(f(v30) * f(s17) + -f(v34));
        v33 = u(1.0 + f(v31));
        v31 = u(f(s18) * f(v4));
        v32 = u(1.0 - f(s18));
        v30 = u(1.0 + f(v34));
        v34 = u(f(s16) * f(v52) + f(v35));
        v35 = u(f(s16) * f(v51) + f(v35));
        v33 = u(-f(s18) * f(v33) + f(v33));
        v29 = u(f(v32) * f(v34) + f(v31));
        v30 = u(f(v32) * f(v30) + f(v31));
    }
    m0 = s20;
    if (exec_lo != 0u) {
        v31 = u(f(v35) * f(v32) + f(v31));
        v33 = u(f(s18) * f(v4) + f(v33));
    }
    if (!(scc == 0u)) {
        scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v35 = 0x3f800000u;
            }
            scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v34 = 0x3f800000u;
                v32 = 0x3f800000u;
                v4 = 0x3f800000u;
            }
            if (!(scc != 0u)) {
                if (exec_lo != 0u) {
                    v35 = u(f(v44) * f(v33));
                    v34 = u(f(v49) * f(v29));
                    v32 = u(f(v50) * f(v31));
                    v4 = u(f(v43) * f(v30));
                }
            }
        } else {
            if (exec_lo != 0u) {
                v35 = u(f(v44) * f(v43) + f(v33));
                v34 = u(f(v49) * f(v43) + f(v29));
                v32 = u(f(v50) * f(v43) + f(v31));
                v4 = u(f(v43) + f(v30));
            }
        }
    } else {
        if (exec_lo != 0u) {
            v4 = u(1.0 - f(v43));
            v35 = u(f(v44) * f(v43));
            v34 = u(f(v49) * f(v43));
            v32 = u(f(v50) * f(v43));
            v35 = u(f(v4) * f(v33) + f(v35));
            v34 = u(f(v4) * f(v29) + f(v34));
            v32 = u(f(v4) * f(v31) + f(v32));
            v4 = u(f(v30) * f(v4) + f(v43));
        }
    }
    if (exec_lo != 0u) {
        v29 = u(clamp(max(0.0, f(v35)), 0.0, 1.0));
        v31 = u(f(0x3e59b3d0u) * f(v29));
        v30 = u(clamp(max(0.0, f(v34)), 0.0, 1.0));
        v33 = u(f(v30) * f(0x3f371759u) + f(v31));
        v31 = u(clamp(max(0.0, f(v32)), 0.0, 1.0));
    }
    vcc_hi = s_bfe_u(s28, 0x3001bu);
    scc = vcc_hi != 0u ? 1u : 0u;
    if (exec_lo != 0u) {
        v33 = u(f(v31) * f(0x3d93dd98u) + f(v33));
        v32 = u(clamp(max(0.0, f(v4)), 0.0, 1.0));
    }
    scc = vcc_hi < 0x7u ? 1u : 0u;
    if (exec_lo != 0u) {
        v43 = u(f(v32) * f(v33));
        v33 = 0x3f800000u;
        v34 = 0x3f800000u;
        v35 = 0x3f800000u;
        v36 = 0x3f800000u;
        v44 = 0x3f800000u;
        v49 = 0x3f800000u;
        v50 = 0x3f800000u;
        v4 = 0x3f800000u;
    }
    if (!(scc == 0u)) {
        vcc_lo = s_bfe_u(s30, 0x1001eu);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
            v49 = u(float(vcc_lo));
        }
        vcc_lo = 0x4u * vcc_hi;
        s12 = m0;
        m0 = vcc_hi;
        if (exec_lo != 0u) {
            switch (m0) {
                case 0u: v4 = v37;
                break;
                case 1u: v4 = v38;
                break;
                case 2u: v4 = v39;
                break;
                case 3u: v4 = v40;
                break;
                case 4u: v4 = v41;
                break;
                case 5u: v4 = v42;
                break;
                case 6u: v4 = v43;
                break;
                case 7u: v4 = v44;
                break;
                default: v4 = 0u;
                break;
            }
        }
        m0 = vcc_lo;
        vcc_lo = s_bfe_u(s30, 0x1001fu);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
            v50 = u(f(v4) * f(v49));
            v52 = u(float(vcc_lo));
        }
        s12 = s12;
        if (exec_lo != 0u) {
            switch (m0) {
                case 0u: v49 = v5;
                break;
                case 4u: v49 = v9;
                break;
                case 8u: v49 = v13;
                break;
                case 12u: v49 = v17;
                break;
                case 16u: v49 = v21;
                break;
                case 20u: v49 = v25;
                break;
                case 24u: v49 = v29;
                break;
                case 28u: v49 = v33;
                break;
                default: v49 = 0u;
                break;
            }
            switch (m0) {
                case 0u: v51 = v6;
                break;
                case 4u: v51 = v10;
                break;
                case 8u: v51 = v14;
                break;
                case 12u: v51 = v18;
                break;
                case 16u: v51 = v22;
                break;
                case 20u: v51 = v26;
                break;
                case 24u: v51 = v30;
                break;
                case 28u: v51 = v34;
                break;
                default: v51 = 0u;
                break;
            }
            switch (m0) {
                case 0u: v4 = v7;
                break;
                case 4u: v4 = v11;
                break;
                case 8u: v4 = v15;
                break;
                case 12u: v4 = v19;
                break;
                case 16u: v4 = v23;
                break;
                case 20u: v4 = v27;
                break;
                case 24u: v4 = v31;
                break;
                case 28u: v4 = v35;
                break;
                default: v4 = 0u;
                break;
            }
            v49 = u(f(v49) * f(v52) + f(v50));
            v4 = u(f(v52) * f(v4) + f(v50));
        }
        m0 = s12;
        if (exec_lo != 0u) {
            v50 = u(f(v51) * f(v52) + f(v50));
        }
    }
    if (exec_lo != 0u) {
        v51 = 0x3f800000u;
    }
    vcc_hi = s_bfe_u(s28, 0x30018u);
    scc = vcc_hi != 0u ? 1u : 0u;
    scc = vcc_hi < 0x7u ? 1u : 0u;
    if (!(scc == 0u)) {
        vcc_lo = 0x4u * vcc_hi;
        s12 = m0;
        m0 = vcc_lo;
        vcc_lo = s_bfe_u(s30, 0x1001du);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
            v6 = u(float(vcc_lo));
        }
        vcc_lo = s_bfe_u(s30, 0x1001cu);
        scc = vcc_lo != 0u ? 1u : 0u;
        if (exec_lo != 0u) {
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
        m0 = vcc_hi;
        if (exec_lo != 0u) {
            v51 = u(f(v5) * f(v6));
            v6 = u(float(vcc_lo));
        }
        s12 = s12;
        if (exec_lo != 0u) {
            switch (m0) {
                case 0u: v7 = v37;
                break;
                case 1u: v7 = v38;
                break;
                case 2u: v7 = v39;
                break;
                case 3u: v7 = v40;
                break;
                case 4u: v7 = v41;
                break;
                case 5u: v7 = v42;
                break;
                case 6u: v7 = v43;
                break;
                case 7u: v7 = v44;
                break;
                default: v7 = 0u;
                break;
            }
        }
        m0 = s12;
        if (exec_lo != 0u) {
            v51 = u(f(v7) * f(v6) + f(v51));
        }
    }
    vcc_lo = 0x34000000u;
    {
        uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v51)) ? 1u : 0u;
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
        uint m_out = ((s36 & 1u) & (~(vcc_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        s36 = m_out;
        s37 = 0u;
    }
    if (!(scc == 0u)) {
        s12 = PfxWord(draw_block, uint(68));
        s13 = PfxWord(draw_block, uint(69));
        s14 = PfxWord(draw_block, uint(70));
        s15 = PfxWord(draw_block, uint(71));
        s16 = PfxWord(draw_block, uint(72));
        s17 = PfxWord(draw_block, uint(73));
        s18 = PfxWord(draw_block, uint(74));
        s19 = PfxWord(draw_block, uint(75));
        exec_lo = s36;
        scc = 1u;
        if (exec_lo != 0u) {
            v6 = u(attr0.x);
            v7 = u(attr0.y);
            v8 = u(attr0.z);
            v5 = u(attr0.w);
        }
        {
            uint c_out = exec_lo != 0u && (f(s17) > 0.0) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v6 = u(f(v6) * f(v49));
            v7 = u(f(v7) * f(v50));
            v8 = u(f(v8) * f(v4));
            v11 = u(f(v5) * f(v51));
            v13 = u(attr6.w);
            v9 = u(attr7.x);
            v12 = 0x3f800000u;
        }
        if (!((vcc_lo & 1u) == 0u)) {
            vcc_hi = 0x34000000u;
            vcc_lo = 0x3e99999au;
            if (exec_lo != 0u) {
                v5 = vcc_lo;
                {
                    uint b_at = (v59 * 560u + 32u) >> 2;
                    v10 = PfxWord(material, uint(b_at + 0u));
                }
                {
                    uint b_at = (v59 * 560u + 488u) >> 2;
                    v4 = PfxWord(material, uint(b_at + 0u));
                }
            }
            {
                uint c_out = exec_lo != 0u && (f(vcc_hi) > f(v10)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v12 = (vcc_lo & 1u) != 0u ? v5 : v10;
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v4) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            {
                uint s_in = (vcc_lo & 1u);
                uint s_old = exec_lo;
                exec_lo = (s_in & exec_lo);
                scc = exec_lo != 0u ? 1u : 0u;
                s18 = s_old;
                s19 = 0u;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v4 = abs_diff(v4, 0x0u) + v9;
                    v5 = v4 >> (0xbu & 31u);
                    v5 = v5 << (0x6u & 31u);
                    v5 = u(float(v5));
                    v10 = u(clamp(max(0.0, f(v13)), 0.0, 1.0));
                    v12 = 0x7ffu & v4;
                    v4 = u(f(v10) * f(0x427c0000u) + f(v5));
                    v10 = u(float(v12));
                    v12 = 0x3a000000u;
                }
                vcc_hi = 0x39800000u;
                if (exec_lo != 0u) {
                    v5 = 0x3a800000u;
                }
                vcc_lo = 0x3a000000u;
                if (exec_lo != 0u) {
                    v5 = u(clamp(f(v5) * f(v4) + f(vcc_lo), 0.0, 1.0));
                    v4 = u(clamp(f(v12) * f(v10) + f(vcc_hi), 0.0, 1.0));
                    {
                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                        v12 = u(t_out.x);
                    }
                }
            }
            exec_lo = s18;
        }
        if (exec_lo != 0u) {
            {
                uint b_at = (v59 * 560u + 480u) >> 2;
                v4 = PfxWord(material, uint(b_at + 0u));
            }
        }
        {
            uint c_out = exec_lo != 0u && (0x0u < v4) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s18 = s_old;
            s19 = 0u;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v4 = abs_diff(v4, 0x0u) + v9;
                v5 = v4 >> (0xbu & 31u);
                v5 = v5 << (0x6u & 31u);
                v5 = u(float(v5));
                v10 = u(clamp(max(0.0, f(v13)), 0.0, 1.0));
                v14 = 0x7ffu & v4;
                v4 = u(f(v10) * f(0x427c0000u) + f(v5));
                v10 = u(float(v14));
                v14 = 0x3a000000u;
            }
            vcc_hi = 0x39800000u;
            if (exec_lo != 0u) {
                v5 = 0x3a800000u;
            }
            vcc_lo = 0x3a000000u;
            if (exec_lo != 0u) {
                v5 = u(clamp(f(v5) * f(v4) + f(vcc_lo), 0.0, 1.0));
                v4 = u(clamp(f(v14) * f(v10) + f(vcc_hi), 0.0, 1.0));
                {
                    float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                    v56 = u(t_out.x);
                    v57 = u(t_out.y);
                }
            }
        }
        exec_lo = s18;
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v56)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v4 = u(f(0x3c23d70au) * f(v56));
            {
                uint b_at = (v59 * 560u + 484u) >> 2;
                v5 = PfxWord(material, uint(b_at + 0u));
            }
            v10 = (vcc_lo & 1u) != 0u ? 0xbf800000u : v4;
        }
        {
            uint c_out = exec_lo != 0u && (0x0u < v5) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v4 = abs_diff(v5, 0x0u) + v9;
                v5 = v4 >> (0xbu & 31u);
                v5 = v5 << (0x6u & 31u);
                v5 = u(float(v5));
                v13 = u(clamp(max(0.0, f(v13)), 0.0, 1.0));
                v14 = 0x7ffu & v4;
                v4 = u(f(v13) * f(0x427c0000u) + f(v5));
                v13 = u(float(v14));
                v14 = 0x3a000000u;
            }
            vcc_hi = 0x39800000u;
            if (exec_lo != 0u) {
                v5 = 0x3a800000u;
            }
            vcc_lo = 0x3a000000u;
            if (exec_lo != 0u) {
                v5 = u(clamp(f(v5) * f(v4) + f(vcc_lo), 0.0, 1.0));
                v4 = u(clamp(f(v14) * f(v13) + f(vcc_hi), 0.0, 1.0));
                {
                    float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v4), f(v5)), 0.0);
                    v45 = u(t_out.x);
                    v46 = u(t_out.y);
                    v47 = u(t_out.z);
                    v48 = u(t_out.w);
                }
            }
        }
        exec_lo = s18;
        if (exec_lo != 0u) {
            v4 = u(min(f(v45), f(v47)));
        }
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (!(f(v4) < f(vcc_lo))) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v13 = u(attr1.x);
            v14 = v11;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s18 = s_old;
            s19 = 0u;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v4 = u(attr1.w);
                v4 = u(f(s14) * f(v4));
                v5 = u(1.0 / f(v13));
                v5 = u(f(v4) * f(v5));
                v4 = u(f(v58) * f(v5));
                v5 = u(f(v55) * f(v5));
                v20 = u(f(0x3e800000u) * f(v4));
                v19 = u(f(0x3e800000u) * f(v5));
                v14 = u(f(0x3b000000u) * f(v4));
                v16 = u(f(0x3b000000u) * f(v5));
                v21 = u(f(0x41b92023u) * f(v20));
                v17 = u(f(0x41b92023u) * f(v14));
                v18 = u(f(0x3e000000u) * f(v4));
                v15 = u(f(0x3e000000u) * f(v5));
                v23 = u(f(0x41b92023u) * f(v19));
                v22 = u(f(0x41b92023u) * f(v16));
                v19 = u(f(v19) * f(0x402a91b9u) + f(v21));
                v24 = u(f(v16) * f(0x402a91b9u) + f(v17));
                v21 = u(f(0x41b92023u) * f(v18));
                v17 = u(f(0x3d800000u) * f(v4));
                v16 = u(f(0x3d800000u) * f(v5));
                v20 = u(f(v20) * f(0x402a91b9u) + f(v23));
                v23 = u(f(v14) * f(0x402a91b9u) + f(v22));
                v22 = u(f(0x41b92023u) * f(v15));
                v14 = 0x43800000u;
                v19 = u(f(v14) * f(v19) + f(0x33d6bf95u));
                v25 = u(f(v14) * f(v24) + f(0x33d6bf95u));
                v28 = u(f(v15) * f(0x402a91b9u) + f(v21));
                v26 = u(f(0x41b92023u) * f(v17));
                v15 = u(f(0x3d000000u) * f(v4));
                v24 = u(f(0x3d000000u) * f(v5));
                v21 = u(f(v14) * f(v20) + f(0x33d6bf95u));
                v23 = u(f(v14) * f(v23) + f(0x33d6bf95u));
                v20 = u(f(v18) * f(0x402a91b9u) + f(v22));
                v31 = u(f(0x41b92023u) * f(v16));
                v27 = u(1.0 / f(v19));
                v18 = u(1.0 / f(v25));
                v22 = u(f(v14) * f(v28) + f(0x33d6bf95u));
                v29 = u(f(v16) * f(0x402a91b9u) + f(v26));
                v26 = u(f(0x41b92023u) * f(v15));
                v28 = u(f(0x3c800000u) * f(v4));
                v16 = u(f(0x3c800000u) * f(v5));
                v32 = u(1.0 / f(v21));
                v30 = u(1.0 / f(v23));
                v20 = u(f(v14) * f(v20) + f(0x33d6bf95u));
                v17 = u(f(v17) * f(0x402a91b9u) + f(v31));
                v35 = u(f(0x41b92023u) * f(v24));
                v31 = u(f(0x4ceb79a3u) * f(v27));
                v34 = u(f(0x4ceb79a3u) * f(v18));
                v27 = u(1.0 / f(v22));
                v18 = u(f(v14) * f(v29) + f(0x33d6bf95u));
                v39 = u(f(v24) * f(0x402a91b9u) + f(v26));
                v24 = u(f(0x41b92023u) * f(v28));
                v26 = u(f(0x3c000000u) * f(v4));
                v29 = u(f(0x3c000000u) * f(v5));
                v32 = u(f(0x4ceb79a3u) * f(v32));
                v33 = u(f(0x4ceb79a3u) * f(v30));
                v30 = u(1.0 / f(v20));
                v17 = u(f(v14) * f(v17) + f(0x33d6bf95u));
                v41 = u(f(v15) * f(0x402a91b9u) + f(v35));
                v35 = u(f(0x41b92023u) * f(v16));
                v31 = u(frac(abs(f(v31))));
                v36 = u(frac(abs(f(v34))));
                v37 = u(f(0x4ceb79a3u) * f(v27));
                v38 = u(1.0 / f(v18));
                v15 = u(f(v14) * f(v39) + f(0x33d6bf95u));
                v40 = u(f(v16) * f(0x402a91b9u) + f(v24));
                v39 = u(f(0x41b92023u) * f(v26));
                v24 = u(f(0x3b800000u) * f(v4));
                v27 = u(f(0x3b800000u) * f(v5));
                v32 = u(frac(abs(f(v32))));
                v33 = u(frac(abs(f(v33))));
                v34 = u(f(0x4ceb79a3u) * f(v30));
                v30 = u(1.0 / f(v17));
                v16 = u(f(v14) * f(v41) + f(0x33d6bf95u));
                v35 = u(f(v28) * f(0x402a91b9u) + f(v35));
                v28 = u(f(0x41b92023u) * f(v29));
                v31 = u(f(v31) * abs(f(v19)));
                v36 = u(f(v36) * abs(f(v25)));
                v37 = u(frac(abs(f(v37))));
                v38 = u(f(0x4ceb79a3u) * f(v38));
                v25 = u(1.0 / f(v15));
                v19 = u(f(v14) * f(v40) + f(0x33d6bf95u));
                v39 = u(f(v29) * f(0x402a91b9u) + f(v39));
                v29 = u(f(0x41b92023u) * f(v24));
                v32 = u(f(v32) * abs(f(v21)));
                v33 = u(f(v33) * abs(f(v23)));
                v34 = u(frac(abs(f(v34))));
                v30 = u(f(0x4ceb79a3u) * f(v30));
                v23 = u(1.0 / f(v16));
                v21 = u(f(v14) * f(v35) + f(0x33d6bf95u));
                v35 = u(f(v26) * f(0x402a91b9u) + f(v28));
                v26 = u(f(0x41b92023u) * f(v27));
                v28 = u(frac(f(v31)));
                v31 = u(frac(f(v36)));
                v36 = u(f(v37) * abs(f(v22)));
                v37 = u(frac(abs(f(v38))));
                v38 = u(f(0x4ceb79a3u) * f(v25));
                v25 = u(1.0 / f(v19));
                v22 = u(f(v14) * f(v39) + f(0x33d6bf95u));
                v27 = u(f(v27) * f(0x402a91b9u) + f(v29));
                v29 = u(frac(f(v32)));
                v32 = u(frac(f(v33)));
                v33 = u(f(v34) * abs(f(v20)));
                v30 = u(frac(abs(f(v30))));
                v34 = u(f(0x4ceb79a3u) * f(v23));
                v23 = u(1.0 / f(v21));
                v20 = u(f(v14) * f(v35) + f(0x33d6bf95u));
                v24 = u(f(v24) * f(0x402a91b9u) + f(v26));
                v26 = u(f(v28) * f(0x3c000000u) + f(v31));
                v28 = u(frac(f(v36)));
                v31 = u(f(v37) * abs(f(v18)));
                v35 = u(frac(abs(f(v38))));
                v36 = u(f(0x4ceb79a3u) * f(v25));
                v25 = u(1.0 / f(v22));
                v18 = u(f(v14) * f(v27) + f(0x33d6bf95u));
                v27 = u(f(v29) * f(0x3c000000u) + f(v32));
                v29 = u(frac(f(v33)));
                v30 = u(f(v30) * abs(f(v17)));
                v32 = u(frac(abs(f(v34))));
                v23 = u(f(0x4ceb79a3u) * f(v23));
                v17 = u(1.0 / f(v20));
                v14 = u(f(v14) * f(v24) + f(0x33d6bf95u));
                v24 = u(f(v28) * f(0x3c800000u) + f(v26));
                v26 = u(frac(f(v31)));
                v28 = u(f(v35) * abs(f(v15)));
                v31 = u(frac(abs(f(v36))));
                v25 = u(f(0x4ceb79a3u) * f(v25));
                v15 = u(1.0 / f(v18));
                v27 = u(f(v29) * f(0x3c800000u) + f(v27));
                v29 = u(frac(f(v30)));
                v30 = u(f(v32) * abs(f(v16)));
                v23 = u(frac(abs(f(v23))));
                v17 = u(f(0x4ceb79a3u) * f(v17));
                v16 = u(1.0 / f(v14));
                v24 = u(f(v26) * f(0x3d000000u) + f(v24));
                v26 = u(frac(f(v28)));
                v19 = u(f(v31) * abs(f(v19)));
                v25 = u(frac(abs(f(v25))));
                v15 = u(f(0x4ceb79a3u) * f(v15));
                v27 = u(f(v29) * f(0x3d000000u) + f(v27));
                v28 = u(frac(f(v30)));
                v21 = u(f(v23) * abs(f(v21)));
                v17 = u(frac(abs(f(v17))));
                v16 = u(f(0x4ceb79a3u) * f(v16));
                v23 = u(f(v26) * f(0x3d800000u) + f(v24));
                v19 = u(frac(f(v19)));
                v22 = u(f(v25) * abs(f(v22)));
                v15 = u(frac(abs(f(v15))));
                v24 = u(f(v28) * f(0x3d800000u) + f(v27));
                v21 = u(frac(f(v21)));
                v17 = u(f(v17) * abs(f(v20)));
                v16 = u(frac(abs(f(v16))));
                v19 = u(f(v19) * f(0x3e000000u) + f(v23));
                v20 = u(frac(f(v22)));
                v15 = u(f(v15) * abs(f(v18)));
                v18 = u(f(v21) * f(0x3e000000u) + f(v24));
                v17 = u(frac(f(v17)));
                v14 = u(f(v16) * abs(f(v14)));
                v19 = u(f(v20) * f(0x3e800000u) + f(v19));
                v15 = u(frac(f(v15)));
                v16 = u(f(v17) * f(0x3e800000u) + f(v18));
                v14 = u(frac(f(v14)));
                v19 = u(0.5 * f(v15) + f(v19));
                v16 = u(0.5 * f(v14) + f(v16));
                v17 = u(f(v11) * f(v19));
                v14 = u(f(v11) * f(v16));
                v17 = u(log2(abs(f(v17))));
                v14 = u(log2(abs(f(v14))));
                v17 = u(f(v17) * f(v48));
                v14 = u(f(v14) * f(v48));
                v17 = u(exp2(f(v17)));
                v14 = u(exp2(f(v14)));
                v17 = u(f(v17) * f(v47));
                v14 = u(f(v14) * f(v47));
                v17 = u(min(f(v17), f(v14)));
                v14 = 0x0u;
            }
            {
                uint c_out = exec_lo != 0u && (!(f(v17) < f(v10))) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
                exec_lo = c_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v17 = u(f(v5) * f(v16));
                    v18 = u(frac(f(v17)));
                    v17 = u(f(v4) * f(v19));
                    v18 = u(f(v5) * f(v16) + -f(v18));
                    v17 = u(frac(f(v17)));
                    v16 = u(f(0x3e800000u) * f(v18));
                    v17 = u(f(v4) * f(v19) + -f(v17));
                    v15 = u((frac(abs(f(v16)))) * 4.0);
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v18)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v5 = u(f(0x3e800000u) * f(v17));
                    v15 = (vcc_lo & 1u) != 0u ? (v15 ^ 0x80000000u) : v15;
                    v5 = u((frac(abs(f(v5)))) * 4.0);
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v17)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v4 = cvt_i32(f(v15));
                    v5 = (vcc_lo & 1u) != 0u ? (v5 ^ 0x80000000u) : v5;
                    v4 = v4 << (0x2u & 31u);
                    v5 = cvt_i32(f(v5));
                    v4 = abs_diff(v5, 0x0u) + v4;
                    v4 = v4 << (0x2u & 31u);
                    {
                        uint o_at = (v4 + 0u) >> 2;
                        v4 = table_172c[o_at + 0u];
                    }
                    v5 = u(log2(abs(f(v11))));
                    v5 = u(f(v5) * f(v46));
                    v5 = u(exp2(f(v5)));
                    v5 = u(f(v5) * f(v45));
                    v4 = u(f(0x3d800000u) * f(v4));
                }
                {
                    uint c_out = exec_lo != 0u && (!(f(v5) < f(v4))) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                    exec_lo = c_out;
                }
                if (exec_lo != 0u) {
                    v14 = v11;
                }
            }
        }
        exec_lo = s18;
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v14)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((vcc_lo & 1u) & (s18 & 1u));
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
            s14 = PfxWord(draw_block, uint(64));
            s15 = PfxWord(draw_block, uint(65));
            exec_lo = s36;
            scc = 1u;
            if (exec_lo != 0u) {
                v4 = s12;
                v4 = u(f(s13) - f(v4));
                v11 = u(1.0 / f(v4));
            }
            vcc_hi = s_bfe_u(s30, 0xe0004u);
            scc = vcc_hi != 0u ? 1u : 0u;
            if (exec_lo != 0u) {
                v4 = u(1.0 / f(s14));
                v5 = u(1.0 / f(s15));
                v4 = u(f(v2) * f(v4));
                v5 = u(f(v3) * f(v5));
                {
                    float4 t_out = f(PfxWord(draw_block, uint(73))) == 0.0 ? float4(1.0, 1.0, 1.0, 1.0) : float4(1.0, 1.0, 1.0, 1.0) -
                        PfxSampleLod(depth_texture, SMP_POINT_CLAMP, float2(f(v4), f(v5)), 0.0);
                    v2 = u(t_out.x);
                }
                v3 = s13;
                v3 = u(f(s12) * -f(v3));
                v3 = u(f(v3) * f(v11));
            }
            scc = vcc_hi > 0x0u ? 1u : 0u;
            if (exec_lo != 0u) {
                v2 = u(-f(s13) * f(v11) + f(v2));
                v2 = u(1.0 / f(v2));
                v13 = u(f(v3) * f(v2) + -f(v13));
                v4 = u(clamp(f(v13) * f(v12), 0.0, 1.0));
                v2 = u(f(v14) * f(v4));
                v11 = v4;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v3 = u(clamp(max(0.0, f(v2)), 0.0, 1.0));
                }
                vcc_lo = s_bfe_u(s30, 0x40012u);
                scc = vcc_lo != 0u ? 1u : 0u;
                if (exec_lo != 0u) {
                    v11 = v4;
                    v12 = 0x3f800000u;
                }
                if (!(scc == 0u)) {
                    scc = int(vcc_lo) != int(0x1u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        if (exec_lo != 0u) {
                            v3 = v4;
                        }
                        scc = int(vcc_lo) != int(0x2u) ? 1u : 0u;
                        if (exec_lo != 0u) {
                            v11 = 0x3f800000u;
                            v12 = v2;
                        }
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v3 = 0x0u;
                            }
                            scc = int(vcc_lo) != int(0x3u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v11 = v4;
                            }
                            if (!(scc != 0u)) {
                                if (exec_lo != 0u) {
                                    v2 = u(attr3.z);
                                }
                                vcc_lo = 0x3a83126fu;
                                if (exec_lo != 0u) {
                                    v3 = u(clamp(f(vcc_lo) * f(v2), 0.0, 1.0));
                                }
                            }
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v4 = u(attr2.z);
                            v4 = u(f(v4) * f(v4));
                            v3 = u(attr2.w);
                            v4 = u(f(v3) * f(v3) + f(v4));
                            v3 = u(clamp(sqrt(f(v4)), 0.0, 1.0));
                            v12 = v2;
                        }
                    }
                }
                if (exec_lo != 0u) {
                    v2 = abs_diff(vcc_hi, 0x0u) + v9;
                    v4 = v2 >> (0xbu & 31u);
                    v4 = v4 << (0x6u & 31u);
                    v4 = u(float(v4));
                    v3 = u(clamp(max(0.0, f(v3)), 0.0, 1.0));
                    v5 = 0x7ffu & v2;
                    v2 = u(f(v3) * f(0x427c0000u) + f(v4));
                    v4 = u(float(v5));
                    v5 = 0x3a000000u;
                }
                vcc_hi = 0x39800000u;
                if (exec_lo != 0u) {
                    v3 = 0x3a800000u;
                }
                vcc_lo = 0x3a000000u;
                if (exec_lo != 0u) {
                    v3 = u(clamp(f(v3) * f(v2) + f(vcc_lo), 0.0, 1.0));
                    v2 = u(clamp(f(v5) * f(v4) + f(vcc_hi), 0.0, 1.0));
                    {
                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v2), f(v3)), 0.0);
                        v2 = u(t_out.x);
                        v3 = u(t_out.y);
                        v4 = u(t_out.z);
                        v5 = u(t_out.w);
                    }
                    v6 = u(f(v2) * f(v6));
                    v7 = u(f(v3) * f(v7));
                    v8 = u(f(v4) * f(v8));
                    v2 = u(f(v12) * f(v5));
                }
            }
            if (exec_lo != 0u) {
                v2 = u(f(v11) * f(v2));
            }
            vcc_lo = 0x34000000u;
            {
                uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v2)) ? 1u : 0u;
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
                uint m_out = ((s36 & 1u) & (~(vcc_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s36 = m_out;
                s37 = 0u;
            }
            if (!(scc == 0u)) {
                s0 = PfxWord(draw_block, uint(76));
                s1 = PfxWord(draw_block, uint(77));
                s2 = PfxWord(draw_block, uint(78));
                s3 = PfxWord(draw_block, uint(79));
                exec_lo = s36;
                scc = 1u;
                {
                    uint c_out = exec_lo != 0u && (0.0 < f(v10)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v3 = u(f(s3) * f(v2));
                    v2 = v3;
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
                        v2 = 0x0u;
                    }
                    {
                        uint c_out = exec_lo != 0u && (!(f(v3) < f(v10))) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    vcc_lo = 0x3f7ffffeu;
                    {
                        uint c_out = exec_lo != 0u && (f(vcc_lo) <= f(v57)) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v2 = (vcc_lo & 1u) != 0u ? 0x3f800000u : v3;
                    }
                }
                exec_lo = s4;
                vcc_lo = 0x34000000u;
                {
                    uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v2)) ? 1u : 0u;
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
                    uint m_out = ((s36 & 1u) & (~(vcc_lo & 1u) & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    s36 = m_out;
                    s37 = 0u;
                }
                if (!(scc == 0u)) {
                    exec_lo = s36;
                    scc = 1u;
                    if (exec_lo != 0u) {
                        v4 = u(attr6.x);
                        v5 = u(f(v4) * f(v4));
                        v3 = u(attr6.y);
                        v5 = u(f(v3) * f(v3) + f(v5));
                        v5 = u(max(f(0x358637bdu), f(v5)));
                        v0 = u(attr6.z);
                        v1 = u(1.0 / sqrt(f(v5)));
                        v5 = u(-0.5 * f(v0) + 0.5);
                        v0 = u(f(v1) * f(v4));
                        v4 = u(sqrt(abs(f(v5))));
                        v1 = u(f(v1) * f(v3));
                        v3 = u(1.0 - f(s16));
                        v0 = u(f(v0) * f(v4));
                        v1 = u(f(v1) * f(v4));
                        v3 = u(clamp(f(v3) * f(v2), 0.0, 1.0));
                        v4 = u(f(v2) * f(v8));
                        v5 = u(f(v2) * f(v6));
                        v2 = u(f(v2) * f(v7));
                        v0 = packHalf2x16(float2(f(v0), f(v1)));
                        v1 = packHalf2x16(float2(f(v4), f(v3)));
                        v2 = packHalf2x16(float2(f(v5), f(v2)));
                    }
                    exec_lo = s36;
                    if (exec_lo != 0u) {
                        v3 = 0x3c003c00u;
                        v4 = 0x2e663c00u;
                    }
                    if (exec_lo == 0u) discard;
                    color2 = float4(unpackHalf2x16(v3), unpackHalf2x16(v4));
                    if (exec_lo == 0u) discard;
                    color1 = float4(unpackHalf2x16(v0), unpackHalf2x16(0u));
                    if (exec_lo == 0u) discard;
                    color0 = float4(unpackHalf2x16(v2), unpackHalf2x16(v1));
                    return;
                }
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
    pfx_front_facing = true;
    draw_index = inp.draw_index;
    attr0 = inp.loc0;
    attr1 = inp.loc1;
    attr2 = inp.loc2;
    attr3 = inp.loc3;
    attr4 = inp.loc4;
    attr5 = inp.loc5;
    attr6 = inp.loc6;
    attr7 = inp.loc10;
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
