// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/character_glass_skinned.vert.
#include "common/pfx_common.hlsli"
cbuffer SimplePfxDrawRoot : register(b1) {
    uint2 draws_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define draws_address ArenaMake(draws_words.x, draws_words.y)
cbuffer CharacterGlassTextures : register(b2) {
    uint shadow_map;
    uint last_shadow_map;
    uint2 cg_tex_pad;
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
struct PfxVsOut {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
    float4 loc1 : TEXCOORD1;
    float4 loc2 : TEXCOORD2;
    float4 loc3 : TEXCOORD3;
    float4 loc4 : TEXCOORD4;
    float4 loc5 : TEXCOORD5;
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
    uint v72 = 0u, v73 = 0u, v74 = 0u, v75 = 0u, v76 = 0u, v77 = 0u, v78 = 0u, v79 = 0u;
    uint v80 = 0u, v81 = 0u, v82 = 0u, v83 = 0u;
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u;
    uint s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u;
    uint s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u;
    uint s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u;
    uint s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s46 = 0u, s47 = 0u;
    uint s48 = 0u, s49 = 0u, s50 = 0u, s51 = 0u, s52 = 0u, s53 = 0u, s54 = 0u, s55 = 0u;
    uint s56 = 0u, s57 = 0u, s58 = 0u, s59 = 0u, s60 = 0u, s61 = 0u, s62 = 0u, s63 = 0u;
    uint s64 = 0u, s65 = 0u, s66 = 0u, s67 = 0u, s68 = 0u, s69 = 0u, s70 = 0u, s71 = 0u;
    uint s72 = 0u, s73 = 0u, s74 = 0u, s75 = 0u, s76 = 0u, s77 = 0u, s78 = 0u, s79 = 0u;
    uint s80 = 0u, s81 = 0u, s82 = 0u, s83 = 0u, s84 = 0u, s85 = 0u, s86 = 0u, s87 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    draw_index = uint(pfx_base_instance);
    ArenaRef vertex_constants = ArenaAdd(draws_address, draw_index * 560u);
    EnemyMesh mesh = LoadEnemyMesh(ArenaAdd(draws_address, draw_index * 560u + 432u));
    ArenaRef palette = mesh.palette;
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
    s8 = PfxWord(vertex_constants, uint(16));
    s9 = PfxWord(vertex_constants, uint(17));
    s10 = PfxWord(vertex_constants, uint(18));
    s11 = PfxWord(vertex_constants, uint(19));
    s12 = PfxWord(vertex_constants, uint(20));
    s13 = PfxWord(vertex_constants, uint(21));
    s14 = PfxWord(vertex_constants, uint(22));
    s15 = PfxWord(vertex_constants, uint(23));
    s16 = PfxWord(vertex_constants, uint(24));
    s17 = PfxWord(vertex_constants, uint(25));
    s18 = PfxWord(vertex_constants, uint(26));
    s19 = PfxWord(vertex_constants, uint(27));
    s20 = PfxWord(vertex_constants, uint(28));
    s21 = PfxWord(vertex_constants, uint(29));
    s22 = PfxWord(vertex_constants, uint(30));
    s23 = PfxWord(vertex_constants, uint(31));
    s24 = PfxWord(vertex_constants, uint(0));
    s25 = PfxWord(vertex_constants, uint(1));
    s26 = PfxWord(vertex_constants, uint(2));
    s27 = PfxWord(vertex_constants, uint(3));
    s28 = PfxWord(vertex_constants, uint(4));
    s29 = PfxWord(vertex_constants, uint(5));
    s30 = PfxWord(vertex_constants, uint(6));
    s31 = PfxWord(vertex_constants, uint(7));
    s32 = PfxWord(vertex_constants, uint(8));
    s33 = PfxWord(vertex_constants, uint(9));
    s34 = PfxWord(vertex_constants, uint(10));
    s35 = PfxWord(vertex_constants, uint(11));
    s36 = PfxWord(vertex_constants, uint(12));
    s37 = PfxWord(vertex_constants, uint(13));
    s38 = PfxWord(vertex_constants, uint(14));
    s39 = PfxWord(vertex_constants, uint(15));
    s40 = PfxWord(vertex_constants, uint(64));
    s41 = PfxWord(vertex_constants, uint(65));
    s42 = PfxWord(vertex_constants, uint(66));
    s43 = PfxWord(vertex_constants, uint(67));
    s44 = PfxWord(vertex_constants, uint(68));
    s45 = PfxWord(vertex_constants, uint(69));
    s46 = PfxWord(vertex_constants, uint(70));
    s47 = PfxWord(vertex_constants, uint(71));
    s48 = PfxWord(vertex_constants, uint(72));
    s49 = PfxWord(vertex_constants, uint(73));
    s50 = PfxWord(vertex_constants, uint(74));
    s51 = PfxWord(vertex_constants, uint(75));
    s52 = PfxWord(vertex_constants, uint(76));
    s53 = PfxWord(vertex_constants, uint(77));
    s54 = PfxWord(vertex_constants, uint(78));
    s55 = PfxWord(vertex_constants, uint(79));
    s56 = PfxWord(vertex_constants, uint(48));
    s57 = PfxWord(vertex_constants, uint(49));
    s58 = PfxWord(vertex_constants, uint(50));
    s59 = PfxWord(vertex_constants, uint(51));
    s60 = PfxWord(vertex_constants, uint(52));
    s61 = PfxWord(vertex_constants, uint(53));
    s62 = PfxWord(vertex_constants, uint(54));
    s63 = PfxWord(vertex_constants, uint(55));
    s64 = PfxWord(vertex_constants, uint(56));
    s65 = PfxWord(vertex_constants, uint(57));
    s66 = PfxWord(vertex_constants, uint(58));
    s67 = PfxWord(vertex_constants, uint(59));
    s68 = PfxWord(vertex_constants, uint(60));
    s69 = PfxWord(vertex_constants, uint(61));
    s70 = PfxWord(vertex_constants, uint(62));
    s71 = PfxWord(vertex_constants, uint(63));
    s72 = PfxWord(vertex_constants, uint(32));
    s73 = PfxWord(vertex_constants, uint(33));
    s74 = PfxWord(vertex_constants, uint(34));
    s75 = PfxWord(vertex_constants, uint(35));
    s76 = PfxWord(vertex_constants, uint(36));
    s77 = PfxWord(vertex_constants, uint(37));
    s78 = PfxWord(vertex_constants, uint(38));
    s79 = PfxWord(vertex_constants, uint(39));
    s80 = PfxWord(vertex_constants, uint(40));
    s81 = PfxWord(vertex_constants, uint(41));
    s82 = PfxWord(vertex_constants, uint(42));
    s83 = PfxWord(vertex_constants, uint(43));
    s84 = PfxWord(vertex_constants, uint(44));
    s85 = PfxWord(vertex_constants, uint(45));
    s86 = PfxWord(vertex_constants, uint(46));
    s87 = PfxWord(vertex_constants, uint(47));
    if (exec_lo != 0u) {
        v78 = u(2.0 * f(v8) + -1.0);
        v77 = u(2.0 * f(v9) + -1.0);
        v76 = u(2.0 * f(v10) + -1.0);
        v7 = u(float(int(v12)));
        v8 = u(float(int(v13)));
        v7 = u(f(0x3a800000u) * f(v7));
        v8 = u(f(0x3a800000u) * f(v8));
        v81 = s21;
        v80 = s22;
        v79 = s23;
        v82 = s20;
        v10 = s86;
        v68 = s68;
        v13 = s71;
        v74 = s38;
        v15 = s69;
        v71 = s53;
        v11 = s85;
        v75 = s37;
        v69 = s55;
        v70 = s54;
        v12 = s84;
        v73 = s36;
        v9 = s87;
        v72 = s52;
        v14 = s70;
        v60 = u(f(v60) * f(v20));
        v63 = u(f(v20) * f(v63));
        v83 = u(f(v20) * f(v61));
        v61 = u(f(v64) * f(v21) + f(v60));
        v64 = u(f(v20) * f(v59));
        v63 = u(f(v21) * f(v67) + f(v63));
        v60 = u(f(v20) * f(v62));
        v62 = u(f(v56) * f(v20));
        v56 = u(f(v20) * f(v57));
        v40 = u(f(v40) * f(v20));
        v43 = u(f(v20) * f(v43));
        v83 = u(f(v21) * f(v65) + f(v83));
        v61 = u(f(v22) * f(v52) + f(v61));
        v63 = u(f(v22) * f(v55) + f(v63));
        v62 = u(f(v21) * f(v48) + f(v62));
        v64 = u(f(v21) * f(v51) + f(v64));
        v52 = u(f(v20) * f(v58));
        v60 = u(f(v21) * f(v66) + f(v60));
        v83 = u(f(v22) * f(v53) + f(v83));
        v56 = u(f(v21) * f(v49) + f(v56));
        v61 = u(f(v23) * f(v44) + f(v61));
        v44 = u(f(v20) * f(v41));
        v63 = u(f(v23) * f(v47) + f(v63));
        v62 = u(f(v22) * f(v36) + f(v62));
        v64 = u(f(v22) * f(v39) + f(v64));
        v40 = u(f(v21) * f(v32) + f(v40));
        v43 = u(f(v21) * f(v35) + f(v43));
        v20 = u(f(v20) * f(v42));
        v63 = u(f(v61) * f(v4) + f(v63));
        v83 = u(f(v23) * f(v45) + f(v83));
        v60 = u(f(v22) * f(v54) + f(v60));
        v62 = u(f(v23) * f(v24) + f(v62));
        v64 = u(f(v23) * f(v27) + f(v64));
        v56 = u(f(v22) * f(v37) + f(v56));
        v52 = u(f(v21) * f(v50) + f(v52));
        v40 = u(f(v22) * f(v28) + f(v40));
        v43 = u(f(v22) * f(v31) + f(v43));
        v44 = u(f(v21) * f(v33) + f(v44));
        v63 = u(f(v83) * f(v5) + f(v63));
        v60 = u(f(v23) * f(v46) + f(v60));
        v64 = u(f(v62) * f(v4) + f(v64));
        v56 = u(f(v23) * f(v25) + f(v56));
        v52 = u(f(v22) * f(v38) + f(v52));
        v40 = u(f(v23) * f(v0) + f(v40));
        v43 = u(f(v23) * f(v3) + f(v43));
        v44 = u(f(v22) * f(v29) + f(v44));
        v20 = u(f(v21) * f(v34) + f(v20));
        v63 = u(f(v60) * f(v6) + f(v63));
        v64 = u(f(v56) * f(v5) + f(v64));
        v52 = u(f(v23) * f(v26) + f(v52));
        v43 = u(f(v40) * f(v4) + f(v43));
        v44 = u(f(v23) * f(v1) + f(v44));
        v20 = u(f(v22) * f(v30) + f(v20));
        v2 = u(f(v2) * f(v23) + f(v20));
        v82 = u(f(s16) * f(v63) + f(v82));
        v64 = u(f(v52) * f(v6) + f(v64));
        v43 = u(f(v44) * f(v5) + f(v43));
        v81 = u(f(s17) * f(v63) + f(v81));
        v80 = u(f(s18) * f(v63) + f(v80));
        v79 = u(f(s19) * f(v63) + f(v79));
        v82 = u(f(s12) * f(v64) + f(v82));
        v43 = u(f(v2) * f(v6) + f(v43));
        v81 = u(f(s13) * f(v64) + f(v81));
        v80 = u(f(s14) * f(v64) + f(v80));
        v79 = u(f(s15) * f(v64) + f(v79));
        v82 = u(f(s8) * f(v43) + f(v82));
        v81 = u(f(s9) * f(v43) + f(v81));
        v80 = u(f(s10) * f(v43) + f(v80));
        v79 = u(f(s11) * f(v43) + f(v79));
    }
    pfx_position = float4(f(v82), f(v81), 0.5 * (f(v79) - f(v80)), f(v79));
    if (exec_lo != 0u) {
        v0 = u(f(v78) * f(v61));
        v1 = u(f(v16) * f(v61));
        v3 = u(f(v78) * f(v62));
        v4 = u(f(v16) * f(v62));
        v0 = u(f(v83) * f(v77) + f(v0));
        v1 = u(f(v83) * f(v17) + f(v1));
        v23 = u(f(v78) * f(v40));
        v5 = u(f(v16) * f(v40));
        v0 = u(f(v60) * f(v76) + f(v0));
        v3 = u(f(v56) * f(v77) + f(v3));
        v1 = u(f(v60) * f(v18) + f(v1));
        v4 = u(f(v56) * f(v17) + f(v4));
        v6 = u(f(s32) * f(v0));
        v25 = u(f(v77) * f(v44) + f(v23));
        v22 = u(f(s32) * f(v1));
        v20 = u(f(v18) * f(v52) + f(v4));
        v3 = u(f(v52) * f(v76) + f(v3));
        v5 = u(f(v44) * f(v17) + f(v5));
        v4 = u(f(s33) * f(v0));
        v0 = u(f(s34) * f(v0));
        v34 = u(f(s28) * f(v20) + f(v22));
        v21 = u(f(v18) * f(v2) + f(v5));
        v18 = u(f(s33) * f(v1));
        v6 = u(f(s28) * f(v3) + f(v6));
        v25 = u(f(v2) * f(v76) + f(v25));
        v35 = u(f(s29) * f(v20) + f(v18));
        v22 = u(f(s34) * f(v1));
        v6 = u(f(s24) * f(v25) + f(v6));
        v4 = u(f(s29) * f(v3) + f(v4));
        v0 = u(f(s30) * f(v3) + f(v0));
        v34 = u(f(s24) * f(v21) + f(v34));
        v1 = u(f(v6) * f(v6));
        v16 = u(f(s25) * f(v25) + f(v4));
        v2 = u(f(v34) * f(v34));
        v5 = u(f(s30) * f(v20) + f(v22));
        v0 = u(f(s26) * f(v25) + f(v0));
        v35 = u(f(s25) * f(v21) + f(v35));
        v18 = u(f(v0) * f(0x3dcccccdu) + f(v63));
        v1 = u(f(v16) * f(v16) + f(v1));
        v2 = u(f(v35) * f(v35) + f(v2));
        v5 = u(f(s26) * f(v21) + f(v5));
        v3 = u(f(v16) * f(0x3dcccccdu) + f(v64));
        v4 = u(f(s82) * f(v18) + f(v10));
        v24 = u(f(s83) * f(v18) + f(v9));
        v75 = u(f(s33) * f(v63) + f(v75));
        v74 = u(f(s34) * f(v63) + f(v74));
        v1 = u(f(v0) * f(v0) + f(v1));
        v73 = u(f(s32) * f(v63) + f(v73));
        v72 = u(f(s48) * f(v18) + f(v72));
        v71 = u(f(s49) * f(v18) + f(v71));
        v70 = u(f(s50) * f(v18) + f(v70));
        v69 = u(f(s51) * f(v18) + f(v69));
        v68 = u(f(s64) * f(v18) + f(v68));
        v15 = u(f(s65) * f(v18) + f(v15));
        v14 = u(f(s66) * f(v18) + f(v14));
        v13 = u(f(s67) * f(v18) + f(v13));
        v12 = u(f(s80) * f(v18) + f(v12));
        v11 = u(f(s81) * f(v18) + f(v11));
        v2 = u(f(v5) * f(v5) + f(v2));
        v9 = u(1.0 / sqrt(f(v1)));
        v1 = u(f(v6) * f(0x3dcccccdu) + f(v43));
        v75 = u(f(s29) * f(v64) + f(v75));
        v74 = u(f(s30) * f(v64) + f(v74));
        v73 = u(f(s28) * f(v64) + f(v73));
        v72 = u(f(s44) * f(v3) + f(v72));
        v71 = u(f(s45) * f(v3) + f(v71));
        v70 = u(f(s46) * f(v3) + f(v70));
        v69 = u(f(s47) * f(v3) + f(v69));
        v68 = u(f(s60) * f(v3) + f(v68));
        v15 = u(f(s61) * f(v3) + f(v15));
        v14 = u(f(s62) * f(v3) + f(v14));
        v13 = u(f(s63) * f(v3) + f(v13));
        v12 = u(f(s76) * f(v3) + f(v12));
        v11 = u(f(s77) * f(v3) + f(v11));
        v4 = u(f(s78) * f(v3) + f(v4));
        v24 = u(f(s79) * f(v3) + f(v24));
        v3 = u(1.0 / sqrt(f(v2)));
        v6 = u(f(v9) * f(v6));
        v16 = u(f(v9) * f(v16));
        v9 = u(f(v9) * f(v0));
        v23 = u(f(s74) * f(v1) + f(v4));
        v2 = u(f(v3) * f(v34));
        v4 = u(f(v3) * f(v35));
        v3 = u(f(v3) * f(v5));
        v75 = u(f(s25) * f(v43) + f(v75));
        v74 = u(f(s26) * f(v43) + f(v74));
        v73 = u(f(s24) * f(v43) + f(v73));
        v72 = u(f(s40) * f(v1) + f(v72));
        v71 = u(f(s41) * f(v1) + f(v71));
        v70 = u(f(s42) * f(v1) + f(v70));
        v69 = u(f(s43) * f(v1) + f(v69));
        v68 = u(f(s56) * f(v1) + f(v68));
        v15 = u(f(s57) * f(v1) + f(v15));
        v14 = u(f(s58) * f(v1) + f(v14));
        v13 = u(f(s59) * f(v1) + f(v13));
        v12 = u(f(s72) * f(v1) + f(v12));
        v11 = u(f(s73) * f(v1) + f(v11));
        v24 = u(f(s75) * f(v1) + f(v24));
    }
    attr5 = float4(f(v75), f(v74), f(v7), f(v8));
    attr4 = float4(f(v6), f(v16), f(v9), f(v73));
    attr3 = float4(f(v72), f(v71), f(v70), f(v69));
    attr2 = float4(f(v68), f(v15), f(v14), f(v13));
    attr1 = float4(f(v12), f(v11), f(v23), f(v24));
    attr0 = float4(f(v2), f(v4), f(v3), f(v19));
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
    return o;
}
