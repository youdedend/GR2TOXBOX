// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/enemy_core_skinned.vert.
#include "common/pfx_common.hlsli"
cbuffer EnemyDrawRoot : register(b1) {
    uint2 draws_words;
    uint2 point_lights_words;
    uint2 light_grid_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define draws_address ArenaMake(draws_words.x, draws_words.y)
#define point_lights_address ArenaMake(point_lights_words.x, point_lights_words.y)
#define light_grid_address ArenaMake(light_grid_words.x, light_grid_words.y)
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
    uint v64 = 0u, v65 = 0u, v66 = 0u, v67 = 0u, v68 = 0u, v69 = 0u, v70 = 0u, v71 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u;
    uint s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u;
    uint s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u, s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u;
    uint s44 = 0u, s45 = 0u, s46 = 0u, s47 = 0u, s48 = 0u, s49 = 0u, s50 = 0u, s51 = 0u;
    uint s52 = 0u, s53 = 0u, s54 = 0u, s55 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    draw_index = uint(pfx_base_instance);
    ArenaRef vertex_constants = ArenaAdd(draws_address, draw_index * 896u);
    EnemyMesh mesh = LoadEnemyMesh(ArenaAdd(draws_address, draw_index * 896u + 768u));
    ArenaRef palette = mesh.palette;
    uint displacement = mesh.displacement;
    pfx_position = float4(0.0, 0.0, 0.0, 0.0);
    const uint4 input0 = PfxEnemyElement(mesh, mesh.elements[0], pfx_vertex_index);
    v4 = input0.x;
    v5 = input0.y;
    v6 = input0.z;
    const uint4 input1 = PfxEnemyElement(mesh, mesh.elements[2], pfx_vertex_index);
    v8 = input1.x;
    v9 = input1.y;
    v10 = input1.z;
    const uint4 input2 = PfxEnemyElement(mesh, mesh.elements[8], pfx_vertex_index);
    v12 = input2.x;
    v13 = input2.y;
    const uint4 input3 = PfxEnemyElement(mesh, mesh.elements[14], pfx_vertex_index);
    v16 = input3.x;
    v17 = input3.y;
    v18 = input3.z;
    v19 = input3.w;
    const uint4 input4 = PfxEnemySkin(mesh, 1u, pfx_vertex_index);
    v20 = input4.x;
    v21 = input4.y;
    v22 = input4.z;
    v23 = input4.w;
    const uint4 input5 = PfxEnemySkin(mesh, 7u, pfx_vertex_index);
    v24 = input5.x;
    v25 = input5.y;
    v26 = input5.z;
    v27 = input5.w;
    if (exec_lo != 0u) {
        v1 = 0x30u * v24;
        v28 = uint(int(v1) >> (0x4u & 31u));
        v0 = 0x30u * v25;
    }
    {
        uint c_out = exec_lo != 0u && (0x2u > 0xffffffffu - v28) ? 1u : 0u;
        if (exec_lo != 0u) v29 = 0x2u + v28;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v30 = 0xfu & v1;
        v24 = uint(int(v0) >> (0x4u & 31u));
        v7 = 0x30u * v26;
    }
    {
        uint c_out = exec_lo != 0u && (0x2u > 0xffffffffu - v24) ? 1u : 0u;
        if (exec_lo != 0u) v25 = 0x2u + v24;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v26 = 0xfu & v0;
        v0 = uint(int(v7) >> (0x4u & 31u));
        v3 = 0x30u * v27;
        v1 = abs_diff(0x1u, 0x0u) + v28;
        v2 = v30;
        v14 = abs_diff(0x2u, 0x0u) + v0;
        v15 = 0xfu & v7;
        {
            uint b_at = (v29 * 16u + v30) >> 2;
            v60 = PfxWord(palette, uint(b_at + 0u));
            v61 = PfxWord(palette, uint(b_at + 1u));
            v62 = PfxWord(palette, uint(b_at + 2u));
            v63 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v25 * 16u + v26) >> 2;
            v64 = PfxWord(palette, uint(b_at + 0u));
            v65 = PfxWord(palette, uint(b_at + 1u));
            v66 = PfxWord(palette, uint(b_at + 2u));
            v67 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v1 * 16u + v2) >> 2;
            v56 = PfxWord(palette, uint(b_at + 0u));
            v57 = PfxWord(palette, uint(b_at + 1u));
            v58 = PfxWord(palette, uint(b_at + 2u));
            v59 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v14 * 16u + v15) >> 2;
            v52 = PfxWord(palette, uint(b_at + 0u));
            v53 = PfxWord(palette, uint(b_at + 1u));
            v54 = PfxWord(palette, uint(b_at + 2u));
            v55 = PfxWord(palette, uint(b_at + 3u));
        }
        v2 = uint(int(v3) >> (0x4u & 31u));
    }
    {
        uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v24) ? 1u : 0u;
        if (exec_lo != 0u) v31 = 0x1u + v24;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v32 = v26;
        v29 = v30;
        v68 = abs_diff(0x2u, 0x0u) + v2;
        v69 = 0xfu & v3;
        {
            uint b_at = (v31 * 16u + v32) >> 2;
            v48 = PfxWord(palette, uint(b_at + 0u));
            v49 = PfxWord(palette, uint(b_at + 1u));
            v50 = PfxWord(palette, uint(b_at + 2u));
            v51 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v28 * 16u + v29) >> 2;
            v40 = PfxWord(palette, uint(b_at + 0u));
            v41 = PfxWord(palette, uint(b_at + 1u));
            v42 = PfxWord(palette, uint(b_at + 2u));
            v43 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v68 * 16u + v69) >> 2;
            v44 = PfxWord(palette, uint(b_at + 0u));
            v45 = PfxWord(palette, uint(b_at + 1u));
            v46 = PfxWord(palette, uint(b_at + 2u));
            v47 = PfxWord(palette, uint(b_at + 3u));
        }
        v27 = abs_diff(0x1u, 0x0u) + v0;
        v28 = v15;
        v25 = v26;
        {
            uint b_at = (v27 * 16u + v28) >> 2;
            v36 = PfxWord(palette, uint(b_at + 0u));
            v37 = PfxWord(palette, uint(b_at + 1u));
            v38 = PfxWord(palette, uint(b_at + 2u));
            v39 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v24 * 16u + v25) >> 2;
            v32 = PfxWord(palette, uint(b_at + 0u));
            v33 = PfxWord(palette, uint(b_at + 1u));
            v34 = PfxWord(palette, uint(b_at + 2u));
            v35 = PfxWord(palette, uint(b_at + 3u));
        }
        v24 = abs_diff(0x1u, 0x0u) + v2;
        v25 = v69;
        v1 = v15;
        {
            uint b_at = (v24 * 16u + v25) >> 2;
            v24 = PfxWord(palette, uint(b_at + 0u));
            v25 = PfxWord(palette, uint(b_at + 1u));
            v26 = PfxWord(palette, uint(b_at + 2u));
            v27 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v0 * 16u + v1) >> 2;
            v28 = PfxWord(palette, uint(b_at + 0u));
            v29 = PfxWord(palette, uint(b_at + 1u));
            v30 = PfxWord(palette, uint(b_at + 2u));
            v31 = PfxWord(palette, uint(b_at + 3u));
        }
        v3 = v69;
        {
            uint b_at = (v2 * 16u + v3) >> 2;
            v0 = PfxWord(palette, uint(b_at + 0u));
            v1 = PfxWord(palette, uint(b_at + 1u));
            v2 = PfxWord(palette, uint(b_at + 2u));
            v3 = PfxWord(palette, uint(b_at + 3u));
        }
    }
    s40 = PfxWord(vertex_constants, uint(0));
    s41 = PfxWord(vertex_constants, uint(1));
    s42 = PfxWord(vertex_constants, uint(2));
    s43 = PfxWord(vertex_constants, uint(3));
    s44 = PfxWord(vertex_constants, uint(4));
    s45 = PfxWord(vertex_constants, uint(5));
    s46 = PfxWord(vertex_constants, uint(6));
    s47 = PfxWord(vertex_constants, uint(7));
    s48 = PfxWord(vertex_constants, uint(8));
    s49 = PfxWord(vertex_constants, uint(9));
    s50 = PfxWord(vertex_constants, uint(10));
    s51 = PfxWord(vertex_constants, uint(11));
    s52 = PfxWord(vertex_constants, uint(12));
    s53 = PfxWord(vertex_constants, uint(13));
    s54 = PfxWord(vertex_constants, uint(14));
    s55 = PfxWord(vertex_constants, uint(15));
    s24 = PfxWord(vertex_constants, uint(16));
    s25 = PfxWord(vertex_constants, uint(17));
    s26 = PfxWord(vertex_constants, uint(18));
    s27 = PfxWord(vertex_constants, uint(19));
    s28 = PfxWord(vertex_constants, uint(20));
    s29 = PfxWord(vertex_constants, uint(21));
    s30 = PfxWord(vertex_constants, uint(22));
    s31 = PfxWord(vertex_constants, uint(23));
    s32 = PfxWord(vertex_constants, uint(24));
    s33 = PfxWord(vertex_constants, uint(25));
    s34 = PfxWord(vertex_constants, uint(26));
    s35 = PfxWord(vertex_constants, uint(27));
    s36 = PfxWord(vertex_constants, uint(28));
    s37 = PfxWord(vertex_constants, uint(29));
    s38 = PfxWord(vertex_constants, uint(30));
    s39 = PfxWord(vertex_constants, uint(31));
    s0 = PfxWord(vertex_constants, uint(32));
    s1 = PfxWord(vertex_constants, uint(33));
    s2 = PfxWord(vertex_constants, uint(34));
    s3 = PfxWord(vertex_constants, uint(35));
    if (exec_lo != 0u) {
        v15 = u(2.0 * f(v8) + -1.0);
        v14 = u(2.0 * f(v9) + -1.0);
        v9 = u(2.0 * f(v10) + -1.0);
        v7 = u(float(int(v12)));
        v8 = u(float(int(v13)));
        v7 = u(f(0x3a800000u) * f(v7));
        v8 = u(f(0x3a800000u) * f(v8));
        v10 = u(f(s48) * f(v18));
        v11 = u(f(s49) * f(v18));
        v10 = u(f(s44) * f(v17) + f(v10));
        v13 = u(f(s50) * f(v18));
        v10 = u(f(s40) * f(v16) + f(v10));
        v11 = u(f(s45) * f(v17) + f(v11));
        v18 = u(f(v10) * f(v10));
        v12 = u(f(s46) * f(v17) + f(v13));
        v11 = u(f(s41) * f(v16) + f(v11));
        v18 = u(f(v11) * f(v11) + f(v18));
        v12 = u(f(s42) * f(v16) + f(v12));
        v18 = u(f(v12) * f(v12) + f(v18));
        v71 = u(1.0 / sqrt(f(v18)));
        v70 = s36;
        v69 = s37;
        v68 = s38;
        v18 = s39;
        v17 = s53;
        v16 = s54;
        v13 = s52;
        v10 = u(f(v71) * f(v10));
        v11 = u(f(v71) * f(v11));
        v12 = u(f(v71) * f(v12));
        v60 = u(f(v60) * f(v20));
        v63 = u(f(v20) * f(v63));
        v64 = u(f(v64) * f(v21) + f(v60));
        v71 = u(f(v20) * f(v61));
        v63 = u(f(v21) * f(v67) + f(v63));
        v60 = u(f(v20) * f(v62));
        v62 = u(f(v56) * f(v20));
        v56 = u(f(v20) * f(v57));
        v40 = u(f(v40) * f(v20));
        v43 = u(f(v20) * f(v43));
        v71 = u(f(v21) * f(v65) + f(v71));
        v65 = u(f(v20) * f(v59));
        v64 = u(f(v22) * f(v52) + f(v64));
        v63 = u(f(v22) * f(v55) + f(v63));
        v62 = u(f(v21) * f(v48) + f(v62));
        v65 = u(f(v21) * f(v51) + f(v65));
        v52 = u(f(v20) * f(v58));
        v60 = u(f(v21) * f(v66) + f(v60));
        v71 = u(f(v22) * f(v53) + f(v71));
        v56 = u(f(v21) * f(v49) + f(v56));
        v64 = u(f(v23) * f(v44) + f(v64));
        v44 = u(f(v20) * f(v41));
        v63 = u(f(v23) * f(v47) + f(v63));
        v62 = u(f(v22) * f(v36) + f(v62));
        v65 = u(f(v22) * f(v39) + f(v65));
        v40 = u(f(v21) * f(v32) + f(v40));
        v43 = u(f(v21) * f(v35) + f(v43));
        v36 = u(f(v4) * f(v64) + f(v63));
        v20 = u(f(v20) * f(v42));
        v71 = u(f(v23) * f(v45) + f(v71));
        v60 = u(f(v22) * f(v54) + f(v60));
        v62 = u(f(v23) * f(v24) + f(v62));
        v65 = u(f(v23) * f(v27) + f(v65));
        v56 = u(f(v22) * f(v37) + f(v56));
        v52 = u(f(v21) * f(v50) + f(v52));
        v40 = u(f(v22) * f(v28) + f(v40));
        v43 = u(f(v22) * f(v31) + f(v43));
        v44 = u(f(v21) * f(v33) + f(v44));
        v24 = u(f(v5) * f(v71) + f(v36));
        v27 = u(f(v4) * f(v62) + f(v65));
        v60 = u(f(v23) * f(v46) + f(v60));
        v56 = u(f(v23) * f(v25) + f(v56));
        v52 = u(f(v22) * f(v38) + f(v52));
        v40 = u(f(v23) * f(v0) + f(v40));
        v43 = u(f(v23) * f(v3) + f(v43));
        v44 = u(f(v22) * f(v29) + f(v44));
        v20 = u(f(v21) * f(v34) + f(v20));
        v0 = u(f(v4) * f(v40) + f(v43));
        v24 = u(f(v60) * f(v6) + f(v24));
        v27 = u(f(v56) * f(v5) + f(v27));
        v52 = u(f(v23) * f(v26) + f(v52));
        v44 = u(f(v23) * f(v1) + f(v44));
        v20 = u(f(v22) * f(v30) + f(v20));
        v2 = u(f(v2) * f(v23) + f(v20));
        v70 = u(f(s32) * f(v24) + f(v70));
        v27 = u(f(v52) * f(v6) + f(v27));
        v0 = u(f(v44) * f(v5) + f(v0));
        v69 = u(f(s33) * f(v24) + f(v69));
        v68 = u(f(s34) * f(v24) + f(v68));
        v18 = u(f(s35) * f(v24) + f(v18));
        v5 = u(f(v6) * f(v2) + f(v0));
        v70 = u(f(s28) * f(v27) + f(v70));
        v69 = u(f(s29) * f(v27) + f(v69));
        v68 = u(f(s30) * f(v27) + f(v68));
        v18 = u(f(s31) * f(v27) + f(v18));
        v70 = u(f(s24) * f(v5) + f(v70));
        v69 = u(f(s25) * f(v5) + f(v69));
        v68 = u(f(s26) * f(v5) + f(v68));
        v18 = u(f(s27) * f(v5) + f(v18));
    }
    pfx_position = float4(f(v70), f(v69), 0.5 * (f(v18) - f(v68)), f(v18));
    if (exec_lo != 0u) {
        v0 = u(f(v64) * f(v64));
        v1 = u(f(v62) * f(v62));
        v0 = u(f(v71) * f(v71) + f(v0));
        v22 = u(f(v64) * f(v15));
        v3 = u(f(v40) * f(v40));
        v0 = u(f(v60) * f(v60) + f(v0));
        v1 = u(f(v56) * f(v56) + f(v1));
        v4 = u(f(v71) * f(v14) + f(v22));
        v20 = u(f(v62) * f(v15));
        v0 = u(f(v63) * f(v63) + f(v0));
        v1 = u(f(v52) * f(v52) + f(v1));
        v3 = u(f(v44) * f(v44) + f(v3));
        v6 = u(1.0 / sqrt(f(v0)));
        v0 = u(f(v56) * f(v14) + f(v20));
        v20 = u(f(v2) * f(v2) + f(v3));
        v15 = u(f(v40) * f(v15));
        v4 = u(f(v9) * f(v60) + f(v4));
        v1 = u(f(v65) * f(v65) + f(v1));
        v3 = u(f(v6) * f(v4));
        v6 = u(1.0 / sqrt(f(v1)));
        v17 = u(f(s49) * f(v24) + f(v17));
        v16 = u(f(s50) * f(v24) + f(v16));
        v13 = u(f(s48) * f(v24) + f(v13));
        v0 = u(f(v9) * f(v52) + f(v0));
        v20 = u(f(v43) * f(v43) + f(v20));
        v15 = u(f(v14) * f(v44) + f(v15));
        v4 = u(f(s48) * f(v3));
        v0 = u(f(v6) * f(v0));
        v6 = u(1.0 / sqrt(f(v20)));
        v17 = u(f(s45) * f(v27) + f(v17));
        v16 = u(f(s46) * f(v27) + f(v16));
        v13 = u(f(s44) * f(v27) + f(v13));
        v15 = u(f(v9) * f(v2) + f(v15));
        v2 = u(f(s49) * f(v3));
        v9 = u(f(s50) * f(v3));
        v6 = u(f(v6) * f(v15));
        v17 = u(f(s41) * f(v5) + f(v17));
        v16 = u(f(s42) * f(v5) + f(v16));
        v13 = u(f(s40) * f(v5) + f(v13));
        v4 = u(f(s44) * f(v0) + f(v4));
        v2 = u(f(s45) * f(v0) + f(v2));
        v9 = u(f(s46) * f(v0) + f(v9));
        v1 = u(f(s1) - f(v17));
        v3 = u(f(s2) - f(v16));
        v5 = u(f(s0) - f(v13));
        v4 = u(f(s40) * f(v6) + f(v4));
        v2 = u(f(s41) * f(v6) + f(v2));
        v9 = u(f(s42) * f(v6) + f(v9));
    }
    attr2 = float4(f(v1), f(v3), f(v7), f(v8));
    attr1 = float4(f(v4), f(v2), f(v9), f(v5));
    attr0 = float4(f(v10), f(v11), f(v12), f(v19));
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
