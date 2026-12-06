// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/metaball_skinned.vert.
#include "common/pfx_common.hlsli"
cbuffer SimplePfxDrawRoot : register(b1) {
    uint2 draws_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define draws_address ArenaMake(draws_words.x, draws_words.y)
static uint pfx_vertex_index;
static uint pfx_instance_index;
static uint draw_index;
static float4 pfx_position;
static float4 attr0;
static float4 attr1;
static float4 attr2;
struct PfxVsOut {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
    float4 loc1 : TEXCOORD1;
    float4 loc2 : TEXCOORD2;
};
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u, v36 = 0u, v37 = 0u, v38 = 0u, v39 = 0u;
    uint v40 = 0u, v41 = 0u, v42 = 0u, v43 = 0u, v44 = 0u, v45 = 0u, v46 = 0u, v47 = 0u;
    uint v48 = 0u, v49 = 0u, v50 = 0u, v51 = 0u, v52 = 0u, v53 = 0u, v54 = 0u, v55 = 0u;
    uint v56 = 0u, v57 = 0u, v58 = 0u, v59 = 0u, v60 = 0u, v61 = 0u, v62 = 0u, v63 = 0u;
    uint v64 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u;
    uint s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u;
    uint s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u;
    uint s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u;
    uint s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s46 = 0u, s47 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    draw_index = uint(pfx_base_instance);
    ArenaRef vertex_constants = ArenaAdd(draws_address, draw_index * 512u);
    EffectMesh mesh = LoadEffectMesh(ArenaAdd(draws_address, draw_index * 512u + 432u));
    uint displacement = mesh.displacement;
    pfx_position = float4(0.0, 0.0, 0.0, 0.0);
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
    ArenaRef palette = mesh.palette;
    ArenaRef mesh_skin = ArenaAdd(mesh.skin, pfx_vertex_index * 16u);
    const float2 mesh_weights01 = unpackHalf2x16(PfxWord(mesh_skin, uint(0)));
    const float2 mesh_weights23 = unpackHalf2x16(PfxWord(mesh_skin, uint(1)));
    v16 = u(mesh_weights01.x);
    v17 = u(mesh_weights01.y);
    v18 = u(mesh_weights23.x);
    v19 = u(mesh_weights23.y);
    v20 = uint(int(bfe_i(uint(PfxWord(mesh_skin, uint(2))), uint(0), uint(16))));
    v21 = uint(int(bfe_i(uint(PfxWord(mesh_skin, uint(2))), uint(16), uint(16))));
    v22 = uint(int(bfe_i(uint(PfxWord(mesh_skin, uint(3))), uint(0), uint(16))));
    v23 = uint(int(bfe_i(uint(PfxWord(mesh_skin, uint(3))), uint(16), uint(16))));
    if (exec_lo != 0u) {
        v0 = 0x30u * v20;
        v14 = uint(int(v0) >> (0x4u & 31u));
        v1 = 0x30u * v21;
    }
    {
        uint c_out = exec_lo != 0u && (0x2u > 0xffffffffu - v14) ? 1u : 0u;
        if (exec_lo != 0u) v27 = 0x2u + v14;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v28 = 0xfu & v0;
        v20 = uint(int(v1) >> (0x4u & 31u));
        v0 = 0x30u * v22;
    }
    {
        uint c_out = exec_lo != 0u && (0x2u > 0xffffffffu - v20) ? 1u : 0u;
        if (exec_lo != 0u) v21 = 0x2u + v20;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v22 = 0xfu & v1;
        v1 = uint(int(v0) >> (0x4u & 31u));
        v7 = 0x30u * v23;
    }
    {
        uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v14) ? 1u : 0u;
        if (exec_lo != 0u) v25 = 0x1u + v14;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v26 = v28;
    }
    {
        uint c_out = exec_lo != 0u && (0x2u > 0xffffffffu - v1) ? 1u : 0u;
        if (exec_lo != 0u) v2 = 0x2u + v1;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v3 = 0xfu & v0;
        v0 = uint(int(v7) >> (0x4u & 31u));
    }
    {
        uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v20) ? 1u : 0u;
        if (exec_lo != 0u) v23 = 0x1u + v20;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v24 = v22;
        v15 = v28;
        v29 = v3;
    }
    s24 = PfxWord(vertex_constants, uint(64));
    s25 = PfxWord(vertex_constants, uint(65));
    s26 = PfxWord(vertex_constants, uint(66));
    s27 = PfxWord(vertex_constants, uint(67));
    if (exec_lo != 0u) {
        {
            uint b_at = (v27 * 16u + v28) >> 2;
            v60 = PfxWord(palette, uint(b_at + 0u));
            v61 = PfxWord(palette, uint(b_at + 1u));
            v62 = PfxWord(palette, uint(b_at + 2u));
            v63 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v21 * 16u + v22) >> 2;
            v52 = PfxWord(palette, uint(b_at + 0u));
            v53 = PfxWord(palette, uint(b_at + 1u));
            v54 = PfxWord(palette, uint(b_at + 2u));
            v55 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v25 * 16u + v26) >> 2;
            v56 = PfxWord(palette, uint(b_at + 0u));
            v57 = PfxWord(palette, uint(b_at + 1u));
            v58 = PfxWord(palette, uint(b_at + 2u));
            v59 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v2 * 16u + v3) >> 2;
            v36 = PfxWord(palette, uint(b_at + 0u));
            v37 = PfxWord(palette, uint(b_at + 1u));
            v38 = PfxWord(palette, uint(b_at + 2u));
            v39 = PfxWord(palette, uint(b_at + 3u));
        }
        v28 = abs_diff(0x1u, 0x0u) + v1;
        v21 = v22;
        {
            uint b_at = (v23 * 16u + v24) >> 2;
            v44 = PfxWord(palette, uint(b_at + 0u));
            v45 = PfxWord(palette, uint(b_at + 1u));
            v46 = PfxWord(palette, uint(b_at + 2u));
            v47 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v14 * 16u + v15) >> 2;
            v48 = PfxWord(palette, uint(b_at + 0u));
            v49 = PfxWord(palette, uint(b_at + 1u));
            v50 = PfxWord(palette, uint(b_at + 2u));
            v51 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v28 * 16u + v29) >> 2;
            v28 = PfxWord(palette, uint(b_at + 0u));
            v29 = PfxWord(palette, uint(b_at + 1u));
            v30 = PfxWord(palette, uint(b_at + 2u));
            v31 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v20 * 16u + v21) >> 2;
            v40 = PfxWord(palette, uint(b_at + 0u));
            v41 = PfxWord(palette, uint(b_at + 1u));
            v42 = PfxWord(palette, uint(b_at + 2u));
            v43 = PfxWord(palette, uint(b_at + 3u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (0x2u > 0xffffffffu - v0) ? 1u : 0u;
        if (exec_lo != 0u) v14 = 0x2u + v0;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v15 = 0xfu & v7;
        v20 = abs_diff(0x1u, 0x0u) + v0;
        v21 = v15;
        v2 = v3;
        {
            uint b_at = (v14 * 16u + v15) >> 2;
            v24 = PfxWord(palette, uint(b_at + 0u));
            v25 = PfxWord(palette, uint(b_at + 1u));
            v26 = PfxWord(palette, uint(b_at + 2u));
            v27 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v20 * 16u + v21) >> 2;
            v20 = PfxWord(palette, uint(b_at + 0u));
            v21 = PfxWord(palette, uint(b_at + 1u));
            v22 = PfxWord(palette, uint(b_at + 2u));
            v23 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v1 * 16u + v2) >> 2;
            v32 = PfxWord(palette, uint(b_at + 0u));
            v33 = PfxWord(palette, uint(b_at + 1u));
            v34 = PfxWord(palette, uint(b_at + 2u));
            v35 = PfxWord(palette, uint(b_at + 3u));
        }
        v1 = v15;
        {
            uint b_at = (v0 * 16u + v1) >> 2;
            v0 = PfxWord(palette, uint(b_at + 0u));
            v1 = PfxWord(palette, uint(b_at + 1u));
            v2 = PfxWord(palette, uint(b_at + 2u));
            v3 = PfxWord(palette, uint(b_at + 3u));
        }
        v7 = u(float(int(v12)));
        v11 = u(float(int(v13)));
        v13 = 0x3a800000u;
    }
    s32 = PfxWord(vertex_constants, uint(16));
    s33 = PfxWord(vertex_constants, uint(17));
    s34 = PfxWord(vertex_constants, uint(18));
    s35 = PfxWord(vertex_constants, uint(19));
    s36 = PfxWord(vertex_constants, uint(20));
    s37 = PfxWord(vertex_constants, uint(21));
    s38 = PfxWord(vertex_constants, uint(22));
    s39 = PfxWord(vertex_constants, uint(23));
    s40 = PfxWord(vertex_constants, uint(24));
    s41 = PfxWord(vertex_constants, uint(25));
    s42 = PfxWord(vertex_constants, uint(26));
    s43 = PfxWord(vertex_constants, uint(27));
    s44 = PfxWord(vertex_constants, uint(28));
    s45 = PfxWord(vertex_constants, uint(29));
    s46 = PfxWord(vertex_constants, uint(30));
    s47 = PfxWord(vertex_constants, uint(31));
    s28 = PfxWord(vertex_constants, uint(92));
    s29 = PfxWord(vertex_constants, uint(93));
    if (exec_lo != 0u) {
        v10 = u(2.0 * f(v10) + -1.0);
    }
    vcc_hi = 0x0u;
    s14 = 0x3f800000u;
    if (exec_lo != 0u) {
        v7 = u(f(s26) * f(v7));
        v12 = u(f(s27) * f(v11));
        v11 = u(f(v13) * f(v7) + f(s24));
        v12 = u(f(v13) * f(v12) + f(s25));
        {
            float4 t_out = PfxSampleLod(displacement, SMP_LINEAR_REPEAT, float2(f(v11), f(v12)), 0.0);
            v11 = u(t_out.x);
        }
        v13 = u(2.0 * f(v8) + -1.0);
        v12 = u(2.0 * f(v9) + -1.0);
        v9 = s44;
        v8 = s45;
        v7 = s46;
        v14 = u(f(v60) * f(v16));
        v60 = u(f(v16) * f(v61));
        v56 = u(f(v56) * f(v16));
        v14 = u(f(v17) * f(v52) + f(v14));
        v48 = u(f(v48) * f(v16));
        v14 = u(f(v18) * f(v36) + f(v14));
        v36 = u(f(v16) * f(v62));
        v60 = u(f(v17) * f(v53) + f(v60));
        v56 = u(f(v17) * f(v44) + f(v56));
        v44 = u(f(v16) * f(v57));
        v15 = u(f(v16) * f(v58));
        v64 = u(f(v16) * f(v63));
        v14 = u(f(v19) * f(v24) + f(v14));
        v60 = u(f(v18) * f(v37) + f(v60));
        v36 = u(f(v17) * f(v54) + f(v36));
        v56 = u(f(v18) * f(v28) + f(v56));
        v44 = u(f(v17) * f(v45) + f(v44));
        v45 = u(f(v16) * f(v49));
        v48 = u(f(v17) * f(v40) + f(v48));
        v28 = u(f(v13) * f(v14));
        v24 = u(f(v38) * f(v18) + f(v36));
        v49 = u(f(v55) * f(v17) + f(v64));
        v60 = u(f(v19) * f(v25) + f(v60));
        v25 = u(f(v16) * f(v59));
        v56 = u(f(v19) * f(v20) + f(v56));
        v20 = u(f(v16) * f(v50));
        v44 = u(f(v18) * f(v29) + f(v44));
        v15 = u(f(v17) * f(v46) + f(v15));
        v48 = u(f(v18) * f(v32) + f(v48));
        v45 = u(f(v17) * f(v41) + f(v45));
        v32 = u(f(v12) * f(v60) + f(v28));
        v24 = u(f(v19) * f(v26) + f(v24));
        v26 = u(f(v13) * f(v56));
        v44 = u(f(v19) * f(v21) + f(v44));
        v21 = u(f(v16) * f(v51));
        v15 = u(f(v18) * f(v30) + f(v15));
        v48 = u(f(v19) * f(v0) + f(v48));
        v45 = u(f(v18) * f(v33) + f(v45));
        v20 = u(f(v17) * f(v42) + f(v20));
        v49 = u(f(v18) * f(v39) + f(v49));
        v25 = u(f(v17) * f(v47) + f(v25));
        v16 = u(f(v22) * f(v19) + f(v15));
        v13 = u(f(v13) * f(v48));
        v32 = u(f(v24) * f(v10) + f(v32));
        v26 = u(f(v44) * f(v12) + f(v26));
        v45 = u(f(v19) * f(v1) + f(v45));
        v20 = u(f(v18) * f(v34) + f(v20));
        v49 = u(f(v19) * f(v27) + f(v49));
        v25 = u(f(v18) * f(v31) + f(v25));
        v21 = u(f(v17) * f(v43) + f(v21));
        v15 = u(f(s42) * f(v32));
        v26 = u(f(v16) * f(v10) + f(v26));
        v13 = u(f(v45) * f(v12) + f(v13));
        v20 = u(f(v19) * f(v2) + f(v20));
        v49 = u(f(v14) * f(v4) + f(v49));
        v25 = u(f(v19) * f(v23) + f(v25));
        v21 = u(f(v18) * f(v35) + f(v21));
        v12 = u(f(v10) * f(v20) + f(v13));
        v10 = u(f(s41) * f(v32));
        v15 = u(f(s38) * f(v26) + f(v15));
        v49 = u(f(v60) * f(v5) + f(v49));
        v25 = u(f(v56) * f(v4) + f(v25));
        v21 = u(f(v19) * f(v3) + f(v21));
        v3 = u(f(s34) * f(v12) + f(v15));
        v11 = u(f(s29) * f(v11));
        v15 = u(f(s40) * f(v32));
        v49 = u(f(v24) * f(v6) + f(v49));
        v10 = u(f(s37) * f(v26) + f(v10));
        v25 = u(f(v44) * f(v5) + f(v25));
        v21 = u(f(v48) * f(v4) + f(v21));
        v14 = u(f(v11) * f(v3) + f(v49));
        v0 = u(f(s36) * f(v26) + f(v15));
        v10 = u(f(s33) * f(v12) + f(v10));
        v25 = u(f(v16) * f(v6) + f(v25));
        v21 = u(f(v45) * f(v5) + f(v21));
        v1 = u(f(s40) * f(v14) + f(v9));
        v5 = u(f(v11) * f(v10) + f(v25));
        v2 = u(f(s42) * f(v14) + f(v7));
        v0 = u(f(s32) * f(v12) + f(v0));
        v21 = u(f(v20) * f(v6) + f(v21));
        v6 = u(f(s41) * f(v14) + f(v8));
        v9 = u(f(v11) * f(v0) + f(v21));
        v7 = u(f(s37) * f(v5) + f(v6));
        v1 = u(f(s36) * f(v5) + f(v1));
        v2 = u(f(s38) * f(v5) + f(v2));
        v1 = u(f(s32) * f(v9) + f(v1));
        v7 = u(f(s33) * f(v9) + f(v7));
        v2 = u(f(s34) * f(v9) + f(v2));
    }
    bool again_1 = false;
    do {
        again_1 = false;
        scc = vcc_hi < s28 ? 1u : 0u;
        if (!(scc == 0u)) {
            vcc_lo = vcc_hi * 0x10u;
            {
                uint r_out = vcc_lo + 0x110u;
                scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x110u) ^ int(r_out))) < 0 ? 1u : 0u;
                s5 = r_out;
            }
            {
                uint r_out = vcc_hi + 0x1u;
                scc = ((int(vcc_hi) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0 ? 1u : 0u;
                vcc_hi = r_out;
            }
            s0 = PfxWord(vertex_constants, uint((s5 >> 2) + 0u));
            s1 = PfxWord(vertex_constants, uint((s5 >> 2) + 1u));
            s2 = PfxWord(vertex_constants, uint((s5 >> 2) + 2u));
            s3 = PfxWord(vertex_constants, uint((s5 >> 2) + 3u));
            if (exec_lo != 0u) {
                v5 = u(f(s0) - f(v1));
                v12 = u(f(v5) * f(v5));
                v6 = u(f(s1) - f(v7));
                v11 = u(f(s2) - f(v2));
                v12 = u(f(v6) * f(v6) + f(v12));
                v13 = u(f(v11) * f(v11) + f(v12));
                v12 = u(sqrt(f(v13)));
                v12 = u(clamp(-f(s3) * f(v12) + 1.0, 0.0, 1.0));
                v13 = u(1.0 / sqrt(f(v13)));
                v13 = u(f(v12) * f(v13));
                v0 = u(f(v5) * -f(v13) + f(v0));
                v10 = u(f(v6) * -f(v13) + f(v10));
                v3 = u(f(v11) * -f(v13) + f(v3));
                v1 = u(f(v5) * f(v12) + f(v1));
                v7 = u(f(v6) * f(v12) + f(v7));
                v2 = u(f(v11) * f(v12) + f(v2));
            }
            if (true) { pc = 1; again_1 = true; }
        }
    } while (again_1);
    if (exec_lo != 0u) {
        v11 = s14;
        v5 = u(f(v0) * f(v0));
        v5 = u(f(v10) * f(v10) + f(v5));
        v5 = u(f(v3) * f(v3) + f(v5));
        v6 = u(1.0 / sqrt(f(v5)));
        v4 = u(f(v6) * f(v0));
        v5 = u(f(v6) * f(v10));
        v3 = u(f(v6) * f(v3));
        v6 = 0x0u;
    }
    s0 = PfxWord(vertex_constants, uint(0));
    s1 = PfxWord(vertex_constants, uint(1));
    s2 = PfxWord(vertex_constants, uint(2));
    s3 = PfxWord(vertex_constants, uint(3));
    s4 = PfxWord(vertex_constants, uint(4));
    s5 = PfxWord(vertex_constants, uint(5));
    s6 = PfxWord(vertex_constants, uint(6));
    s7 = PfxWord(vertex_constants, uint(7));
    s8 = PfxWord(vertex_constants, uint(8));
    s9 = PfxWord(vertex_constants, uint(9));
    s10 = PfxWord(vertex_constants, uint(10));
    s11 = PfxWord(vertex_constants, uint(11));
    s12 = PfxWord(vertex_constants, uint(12));
    s13 = PfxWord(vertex_constants, uint(13));
    s14 = PfxWord(vertex_constants, uint(14));
    s15 = PfxWord(vertex_constants, uint(15));
    s16 = PfxWord(vertex_constants, uint(32));
    s17 = PfxWord(vertex_constants, uint(33));
    s18 = PfxWord(vertex_constants, uint(34));
    s19 = PfxWord(vertex_constants, uint(35));
    s20 = PfxWord(vertex_constants, uint(36));
    s21 = PfxWord(vertex_constants, uint(37));
    s22 = PfxWord(vertex_constants, uint(38));
    s23 = PfxWord(vertex_constants, uint(39));
    s24 = PfxWord(vertex_constants, uint(40));
    s25 = PfxWord(vertex_constants, uint(41));
    s26 = PfxWord(vertex_constants, uint(42));
    s27 = PfxWord(vertex_constants, uint(43));
    s28 = PfxWord(vertex_constants, uint(44));
    s29 = PfxWord(vertex_constants, uint(45));
    s30 = PfxWord(vertex_constants, uint(46));
    s31 = PfxWord(vertex_constants, uint(47));
    s32 = PfxWord(vertex_constants, uint(48));
    s33 = PfxWord(vertex_constants, uint(49));
    s34 = PfxWord(vertex_constants, uint(50));
    s35 = PfxWord(vertex_constants, uint(51));
    s36 = PfxWord(vertex_constants, uint(52));
    s37 = PfxWord(vertex_constants, uint(53));
    s38 = PfxWord(vertex_constants, uint(54));
    s39 = PfxWord(vertex_constants, uint(55));
    s40 = PfxWord(vertex_constants, uint(56));
    s41 = PfxWord(vertex_constants, uint(57));
    s42 = PfxWord(vertex_constants, uint(58));
    s43 = PfxWord(vertex_constants, uint(59));
    s44 = PfxWord(vertex_constants, uint(60));
    s45 = PfxWord(vertex_constants, uint(61));
    s46 = PfxWord(vertex_constants, uint(62));
    s47 = PfxWord(vertex_constants, uint(63));
    if (exec_lo != 0u) {
        v12 = u(f(s12) * f(v11));
        v13 = u(f(s13) * f(v11));
        v10 = u(f(s14) * f(v11));
        v14 = u(f(s15) * f(v11));
        v11 = u(f(s8) * f(v2) + f(v12));
        v12 = u(f(s9) * f(v2) + f(v13));
        v10 = u(f(s10) * f(v2) + f(v10));
        v14 = u(f(s11) * f(v2) + f(v14));
        v11 = u(f(s4) * f(v7) + f(v11));
        v12 = u(f(s5) * f(v7) + f(v12));
        v10 = u(f(s6) * f(v7) + f(v10));
        v14 = u(f(s7) * f(v7) + f(v14));
        v9 = u(f(s0) * f(v1) + f(v11));
        v12 = u(f(s1) * f(v1) + f(v12));
        v10 = u(f(s2) * f(v1) + f(v10));
        v14 = u(f(s3) * f(v1) + f(v14));
    }
    pfx_position = float4(f(v9), f(v12), 0.5 * (f(v14) - f(v10)), f(v14));
    if (exec_lo != 0u) {
        v8 = s30;
        v0 = s45;
        v1 = s46;
        v11 = s28;
        v2 = s29;
        v13 = s44;
        v7 = u(f(s26) * f(v49) + f(v8));
        v8 = u(f(s41) * f(v49) + f(v0));
        v0 = u(f(s42) * f(v49) + f(v1));
        v1 = u(f(s24) * f(v49) + f(v11));
        v11 = u(f(s25) * f(v49) + f(v2));
        v13 = u(f(s40) * f(v49) + f(v13));
        v2 = u(f(s20) * f(v25) + f(v1));
        v7 = u(f(s22) * f(v25) + f(v7));
        v8 = u(f(s37) * f(v25) + f(v8));
        v0 = u(f(s38) * f(v25) + f(v0));
        v11 = u(f(s21) * f(v25) + f(v11));
        v13 = u(f(s36) * f(v25) + f(v13));
        v1 = u(f(s18) * f(v21) + f(v7));
        v7 = u(f(s33) * f(v21) + f(v8));
        v8 = u(f(s34) * f(v21) + f(v0));
        v0 = u(f(s16) * f(v21) + f(v2));
        v11 = u(f(s17) * f(v21) + f(v11));
        v13 = u(f(s32) * f(v21) + f(v13));
    }
    attr2 = float4(f(v1), f(v6), f(v6), f(v6));
    attr1 = float4(f(v7), f(v8), f(v0), f(v11));
    attr0 = float4(f(v4), f(v5), f(v3), f(v13));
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
    PfxProgram();
    PfxVsOut o;
    o.position = pfx_position;
    o.draw_index = draw_index;
    o.loc0 = attr0;
    o.loc1 = attr1;
    o.loc2 = attr2;
    return o;
}
