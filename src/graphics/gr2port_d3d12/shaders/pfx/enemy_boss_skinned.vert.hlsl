// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/enemy_boss_skinned.vert.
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
static float4 attr3;
static float4 attr4;
static float4 attr5;
static float4 attr6;
static float4 attr7;
static float4 attr8;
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
    uint v80 = 0u, v81 = 0u, v82 = 0u, v83 = 0u, v84 = 0u, v85 = 0u, v86 = 0u, v87 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u;
    uint s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u;
    uint s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u;
    uint s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u;
    uint s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    draw_index = uint(pfx_base_instance);
    ArenaRef vertex_constants = ArenaAdd(draws_address, draw_index * 896u);
    EnemyMesh mesh = LoadEnemyMesh(ArenaAdd(draws_address, draw_index * 896u + 768u));
    ArenaRef palette = mesh.palette;
    uint displacement = mesh.displacement;
    pfx_position = float4(0.0, 0.0, 0.0, 0.0);
    const uint4 input0 = PfxEnemyElement(mesh, mesh.elements[3], pfx_vertex_index);
    v4 = input0.x;
    v5 = input0.y;
    v6 = input0.z;
    v7 = input0.w;
    const uint4 input1 = PfxEnemyElement(mesh, mesh.elements[14], pfx_vertex_index);
    v8 = input1.x;
    v9 = input1.y;
    v10 = input1.z;
    v11 = input1.w;
    const uint4 input2 = PfxEnemyElement(mesh, mesh.elements[2], pfx_vertex_index);
    v12 = input2.x;
    v13 = input2.y;
    v14 = input2.z;
    const uint4 input3 = PfxEnemyElement(mesh, mesh.elements[0], pfx_vertex_index);
    v16 = input3.x;
    v17 = input3.y;
    v18 = input3.z;
    const uint4 input4 = PfxEnemyElement(mesh, mesh.elements[8], pfx_vertex_index);
    v20 = input4.x;
    v21 = input4.y;
    const uint4 input5 = PfxEnemyElement(mesh, mesh.elements[10], pfx_vertex_index);
    v24 = input5.x;
    v25 = input5.y;
    const uint4 input6 = PfxEnemyElement(mesh, mesh.elements[11], pfx_vertex_index);
    v28 = input6.x;
    v29 = input6.y;
    const uint4 input7 = PfxEnemyElement(mesh, mesh.elements[9], pfx_vertex_index);
    v32 = input7.x;
    v33 = input7.y;
    const uint4 input8 = PfxEnemyElement(mesh, mesh.elements[15], pfx_vertex_index);
    v36 = input8.x;
    v37 = input8.y;
    v38 = input8.z;
    v39 = input8.w;
    const uint4 input9 = PfxEnemySkin(mesh, 1u, pfx_vertex_index);
    v40 = input9.x;
    v41 = input9.y;
    v42 = input9.z;
    v43 = input9.w;
    const uint4 input10 = PfxEnemySkin(mesh, 7u, pfx_vertex_index);
    v44 = input10.x;
    v45 = input10.y;
    v46 = input10.z;
    v47 = input10.w;
    if (exec_lo != 0u) {
        v0 = 0x30u * v44;
        v26 = uint(int(v0) >> (0x4u & 31u));
        v49 = 0xfu & v0;
        v0 = 0x30u * v45;
        v1 = 0x30u * v46;
    }
    {
        uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v26) ? 1u : 0u;
        if (exec_lo != 0u) v48 = 0x1u + v26;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v5 = uint(int(v0) >> (0x4u & 31u));
        v31 = 0xfu & v0;
        v0 = uint(int(v1) >> (0x4u & 31u));
    }
    {
        uint c_out = exec_lo != 0u && (0x2u > 0xffffffffu - v26) ? 1u : 0u;
        if (exec_lo != 0u) v34 = 0x2u + v26;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v35 = v49;
        v27 = v49;
    }
    {
        uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v5) ? 1u : 0u;
        if (exec_lo != 0u) v30 = 0x1u + v5;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v2 = 0xfu & v1;
    }
    {
        uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v0) ? 1u : 0u;
        if (exec_lo != 0u) v1 = 0x1u + v0;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v3 = 0x30u * v47;
        v22 = abs_diff(0x2u, 0x0u) + v5;
        v23 = v31;
        v6 = v31;
        v15 = u(float(int(v32)));
        v19 = u(float(int(v33)));
        {
            uint b_at = (v48 * 16u + v49) >> 2;
            v84 = PfxWord(palette, uint(b_at + 0u));
            v85 = PfxWord(palette, uint(b_at + 1u));
            v86 = PfxWord(palette, uint(b_at + 2u));
            v87 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v34 * 16u + v35) >> 2;
            v80 = PfxWord(palette, uint(b_at + 0u));
            v81 = PfxWord(palette, uint(b_at + 1u));
            v82 = PfxWord(palette, uint(b_at + 2u));
            v83 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v26 * 16u + v27) >> 2;
            v76 = PfxWord(palette, uint(b_at + 0u));
            v77 = PfxWord(palette, uint(b_at + 1u));
            v78 = PfxWord(palette, uint(b_at + 2u));
            v79 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v30 * 16u + v31) >> 2;
            v72 = PfxWord(palette, uint(b_at + 0u));
            v73 = PfxWord(palette, uint(b_at + 1u));
            v74 = PfxWord(palette, uint(b_at + 2u));
            v75 = PfxWord(palette, uint(b_at + 3u));
        }
        v26 = abs_diff(0x2u, 0x0u) + v0;
        v27 = v2;
        {
            uint b_at = (v22 * 16u + v23) >> 2;
            v68 = PfxWord(palette, uint(b_at + 0u));
            v69 = PfxWord(palette, uint(b_at + 1u));
            v70 = PfxWord(palette, uint(b_at + 2u));
            v71 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v5 * 16u + v6) >> 2;
            v64 = PfxWord(palette, uint(b_at + 0u));
            v65 = PfxWord(palette, uint(b_at + 1u));
            v66 = PfxWord(palette, uint(b_at + 2u));
            v67 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v1 * 16u + v2) >> 2;
            v48 = PfxWord(palette, uint(b_at + 0u));
            v49 = PfxWord(palette, uint(b_at + 1u));
            v50 = PfxWord(palette, uint(b_at + 2u));
            v51 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v26 * 16u + v27) >> 2;
            v52 = PfxWord(palette, uint(b_at + 0u));
            v53 = PfxWord(palette, uint(b_at + 1u));
            v54 = PfxWord(palette, uint(b_at + 2u));
            v55 = PfxWord(palette, uint(b_at + 3u));
        }
        v5 = uint(int(v3) >> (0x4u & 31u));
        v23 = 0xfu & v3;
        v1 = v2;
        v22 = abs_diff(0x1u, 0x0u) + v5;
        v26 = abs_diff(0x2u, 0x0u) + v5;
        v27 = v23;
        v6 = v23;
        {
            uint b_at = (v0 * 16u + v1) >> 2;
            v56 = PfxWord(palette, uint(b_at + 0u));
            v57 = PfxWord(palette, uint(b_at + 1u));
            v58 = PfxWord(palette, uint(b_at + 2u));
            v59 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v22 * 16u + v23) >> 2;
            v0 = PfxWord(palette, uint(b_at + 0u));
            v1 = PfxWord(palette, uint(b_at + 1u));
            v2 = PfxWord(palette, uint(b_at + 2u));
            v3 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v26 * 16u + v27) >> 2;
            v44 = PfxWord(palette, uint(b_at + 0u));
            v45 = PfxWord(palette, uint(b_at + 1u));
            v46 = PfxWord(palette, uint(b_at + 2u));
            v47 = PfxWord(palette, uint(b_at + 3u));
        }
        {
            uint b_at = (v5 * 16u + v6) >> 2;
            v60 = PfxWord(palette, uint(b_at + 0u));
            v61 = PfxWord(palette, uint(b_at + 1u));
            v62 = PfxWord(palette, uint(b_at + 2u));
            v63 = PfxWord(palette, uint(b_at + 3u));
        }
    }
    s14 = PfxWord(vertex_constants, uint(65));
    if (exec_lo != 0u) {
        v5 = u(2.0 * f(v12) + -1.0);
        v6 = u(2.0 * f(v13) + -1.0);
        v12 = u(2.0 * f(v14) + -1.0);
        v13 = u(f(0x3a800000u) * f(v15));
        v14 = u(f(0x3a800000u) * f(v19));
    }
    {
        uint r_out = s14 & 0x4000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v22 = u(f(v84) * f(v40));
        v27 = u(f(v40) * f(v87));
        v23 = u(f(v80) * f(v40));
        v26 = u(f(v40) * f(v83));
        v15 = u(f(v76) * f(v40));
        v19 = u(f(v40) * f(v79));
        v30 = u(f(v40) * f(v85));
        v31 = u(f(v40) * f(v81));
        v32 = u(f(v40) * f(v77));
        v22 = u(f(v41) * f(v72) + f(v22));
        v27 = u(f(v41) * f(v75) + f(v27));
        v23 = u(f(v41) * f(v68) + f(v23));
        v26 = u(f(v41) * f(v71) + f(v26));
        v15 = u(f(v41) * f(v64) + f(v15));
        v19 = u(f(v41) * f(v67) + f(v19));
        v48 = u(f(v48) * f(v42) + f(v22));
        v51 = u(f(v51) * f(v42) + f(v27));
        v22 = u(f(v73) * f(v41) + f(v30));
        v27 = u(f(v40) * f(v86));
        v30 = u(f(v69) * f(v41) + f(v31));
        v31 = u(f(v40) * f(v82));
        v33 = u(f(v40) * f(v78));
        v23 = u(f(v42) * f(v52) + f(v23));
        v26 = u(f(v42) * f(v55) + f(v26));
        v15 = u(f(v42) * f(v56) + f(v15));
        v19 = u(f(v42) * f(v59) + f(v19));
        v32 = u(f(v41) * f(v65) + f(v32));
        v34 = u(f(v47) * f(v43) + f(v26));
        v26 = u(f(v63) * f(v43) + f(v19));
        v19 = u(f(v57) * f(v42) + f(v32));
        v48 = u(f(v43) * f(v0) + f(v48));
        v51 = u(f(v43) * f(v3) + f(v51));
        v22 = u(f(v42) * f(v49) + f(v22));
        v27 = u(f(v41) * f(v74) + f(v27));
        v23 = u(f(v43) * f(v44) + f(v23));
        v30 = u(f(v42) * f(v53) + f(v30));
        v31 = u(f(v41) * f(v70) + f(v31));
        v15 = u(f(v43) * f(v60) + f(v15));
        v33 = u(f(v41) * f(v66) + f(v33));
        v1 = u(f(v1) * f(v43) + f(v22));
        v0 = u(f(v50) * f(v42) + f(v27));
        v51 = u(f(v48) * f(v16) + f(v51));
        v34 = u(f(v23) * f(v16) + f(v34));
        v30 = u(f(v43) * f(v45) + f(v30));
        v31 = u(f(v42) * f(v54) + f(v31));
        v26 = u(f(v15) * f(v16) + f(v26));
        v19 = u(f(v43) * f(v61) + f(v19));
        v33 = u(f(v42) * f(v58) + f(v33));
        v51 = u(f(v1) * f(v17) + f(v51));
        v0 = u(f(v43) * f(v2) + f(v0));
        v34 = u(f(v30) * f(v17) + f(v34));
        v31 = u(f(v43) * f(v46) + f(v31));
        v26 = u(f(v19) * f(v17) + f(v26));
        v33 = u(f(v43) * f(v62) + f(v33));
        v22 = u(f(v18) * f(v31) + f(v34));
        v2 = u(f(v18) * f(v33) + f(v26));
        v51 = u(f(v0) * f(v18) + f(v51));
    }
    if (!(scc == 0u)) {
        s14 = PfxWord(vertex_constants, uint(60));
        s15 = PfxWord(vertex_constants, uint(61));
        s16 = PfxWord(vertex_constants, uint(48));
        s17 = PfxWord(vertex_constants, uint(49));
        s18 = PfxWord(vertex_constants, uint(50));
        s19 = PfxWord(vertex_constants, uint(51));
        s20 = PfxWord(vertex_constants, uint(52));
        s21 = PfxWord(vertex_constants, uint(53));
        s22 = PfxWord(vertex_constants, uint(54));
        s23 = PfxWord(vertex_constants, uint(55));
        s24 = PfxWord(vertex_constants, uint(64));
        if (exec_lo != 0u) {
            v1 = s14;
            v15 = s15;
            v0 = u(f(s20) * f(v14) + f(v1));
            v15 = u(f(s21) * f(v14) + f(v15));
            v1 = u(f(s17) * f(v13) + f(v15));
            v0 = u(f(s16) * f(v13) + f(v0));
            {
                float4 t_out = PfxSampleLod(displacement, SMP_LINEAR_REPEAT, float2(f(v0), f(v1)), 0.0);
                v0 = u(t_out.x);
            }
            v1 = u(f(s24) * f(v4));
            v0 = u(2.0 * f(v0) + -1.0);
            v0 = u(f(v1) * f(v0));
            v2 = u(f(v0) * f(v5) + f(v2));
            v51 = u(f(v0) * f(v6) + f(v51));
            v22 = u(f(v0) * f(v12) + f(v22));
        }
    }
    if (exec_lo != 0u) {
        v0 = u(float(int(v28)));
        v1 = u(float(int(v29)));
        v4 = u(float(int(v20)));
        v15 = u(float(int(v21)));
        v19 = u(float(int(v24)));
        v20 = u(float(int(v25)));
        v0 = u(f(0x3a800000u) * f(v0));
        v1 = u(f(0x3a800000u) * f(v1));
        v4 = u(f(0x3a800000u) * f(v4));
        v15 = u(f(0x3a800000u) * f(v15));
        v19 = u(f(0x3a800000u) * f(v19));
        v20 = u(f(0x3a800000u) * f(v20));
    }
    s0 = PfxWord(vertex_constants, uint(32));
    s1 = PfxWord(vertex_constants, uint(33));
    s2 = PfxWord(vertex_constants, uint(34));
    s3 = PfxWord(vertex_constants, uint(35));
    s4 = PfxWord(vertex_constants, uint(36));
    s5 = PfxWord(vertex_constants, uint(37));
    s6 = PfxWord(vertex_constants, uint(38));
    s7 = PfxWord(vertex_constants, uint(39));
    s8 = PfxWord(vertex_constants, uint(40));
    s9 = PfxWord(vertex_constants, uint(41));
    s10 = PfxWord(vertex_constants, uint(42));
    s11 = PfxWord(vertex_constants, uint(43));
    s12 = PfxWord(vertex_constants, uint(44));
    s13 = PfxWord(vertex_constants, uint(45));
    s14 = PfxWord(vertex_constants, uint(46));
    s15 = PfxWord(vertex_constants, uint(47));
    s16 = PfxWord(vertex_constants, uint(16));
    s17 = PfxWord(vertex_constants, uint(17));
    s18 = PfxWord(vertex_constants, uint(18));
    s19 = PfxWord(vertex_constants, uint(19));
    s20 = PfxWord(vertex_constants, uint(20));
    s21 = PfxWord(vertex_constants, uint(21));
    s22 = PfxWord(vertex_constants, uint(22));
    s23 = PfxWord(vertex_constants, uint(23));
    s24 = PfxWord(vertex_constants, uint(24));
    s25 = PfxWord(vertex_constants, uint(25));
    s26 = PfxWord(vertex_constants, uint(26));
    s27 = PfxWord(vertex_constants, uint(27));
    s28 = PfxWord(vertex_constants, uint(28));
    s29 = PfxWord(vertex_constants, uint(29));
    s30 = PfxWord(vertex_constants, uint(30));
    s31 = PfxWord(vertex_constants, uint(31));
    s40 = PfxWord(vertex_constants, uint(8));
    s41 = PfxWord(vertex_constants, uint(9));
    s42 = PfxWord(vertex_constants, uint(10));
    s43 = PfxWord(vertex_constants, uint(11));
    s32 = PfxWord(vertex_constants, uint(0));
    s33 = PfxWord(vertex_constants, uint(1));
    s34 = PfxWord(vertex_constants, uint(2));
    s35 = PfxWord(vertex_constants, uint(3));
    s36 = PfxWord(vertex_constants, uint(4));
    s37 = PfxWord(vertex_constants, uint(5));
    s38 = PfxWord(vertex_constants, uint(6));
    s39 = PfxWord(vertex_constants, uint(7));
    if (exec_lo != 0u) {
        v23 = s12;
        v24 = s13;
        v25 = s14;
        v21 = s15;
        v23 = u(f(s8) * f(v22) + f(v23));
        v24 = u(f(s9) * f(v22) + f(v24));
        v25 = u(f(s10) * f(v22) + f(v25));
        v21 = u(f(s11) * f(v22) + f(v21));
        v23 = u(f(s4) * f(v51) + f(v23));
        v24 = u(f(s5) * f(v51) + f(v24));
        v25 = u(f(s6) * f(v51) + f(v25));
        v21 = u(f(s7) * f(v51) + f(v21));
        v23 = u(f(s0) * f(v2) + f(v23));
        v24 = u(f(s1) * f(v2) + f(v24));
        v25 = u(f(s2) * f(v2) + f(v25));
        v21 = u(f(s3) * f(v2) + f(v21));
    }
    pfx_position = float4(f(v23), f(v24), 0.5 * (f(v21) - f(v25)), f(v21));
    if (exec_lo != 0u) {
        v3 = u(f(s24) * f(v12));
        v26 = u(f(s24) * f(v38));
        v28 = u(f(s24) * f(v10));
        v27 = u(f(s25) * f(v12));
        v29 = u(f(s20) * f(v37) + f(v26));
        v26 = u(f(s25) * f(v38));
        v34 = u(f(s25) * f(v10));
        v3 = u(f(s20) * f(v6) + f(v3));
        v28 = u(f(s20) * f(v9) + f(v28));
        v46 = u(f(s16) * f(v5) + f(v3));
        v32 = u(f(s26) * f(v12));
        v47 = u(f(v36) * f(s16) + f(v29));
        v3 = u(f(s21) * f(v37) + f(v26));
        v35 = u(f(s26) * f(v38));
        v48 = u(f(v8) * f(s16) + f(v28));
        v38 = u(f(s26) * f(v10));
        v27 = u(f(s21) * f(v6) + f(v27));
        v34 = u(f(s21) * f(v9) + f(v34));
        v31 = u(f(v46) * f(v46));
        v41 = u(f(v47) * f(v47));
        v49 = u(f(v36) * f(s17) + f(v3));
        v42 = u(f(v48) * f(v48));
        v26 = u(f(v8) * f(s17) + f(v34));
        v27 = u(f(s17) * f(v5) + f(v27));
        v32 = u(f(s22) * f(v6) + f(v32));
        v35 = u(f(s22) * f(v37) + f(v35));
        v38 = u(f(s22) * f(v9) + f(v38));
        v30 = u(f(s18) * f(v5) + f(v32));
        v29 = u(f(v36) * f(s18) + f(v35));
        v28 = u(f(v8) * f(s18) + f(v38));
        v38 = s29;
        v40 = s30;
        v43 = s28;
        v31 = u(f(v27) * f(v27) + f(v31));
        v41 = u(f(v49) * f(v49) + f(v41));
        v42 = u(f(v26) * f(v26) + f(v42));
        v37 = u(f(s42) * f(v12));
        v44 = u(f(s40) * f(v12));
        v45 = u(f(s41) * f(v12));
        v32 = u(f(v29) * f(v29) + f(v41));
        v35 = u(f(v28) * f(v28) + f(v42));
        v38 = u(f(s25) * f(v22) + f(v38));
        v40 = u(f(s26) * f(v22) + f(v40));
        v31 = u(f(v30) * f(v30) + f(v31));
        v43 = u(f(s24) * f(v22) + f(v43));
        v36 = u(f(v51) * f(s21) + f(v38));
        v33 = u(f(v51) * f(s22) + f(v40));
        v34 = u(1.0 / sqrt(f(v31)));
        v32 = u(1.0 / sqrt(f(v32)));
        v3 = u(1.0 / sqrt(f(v35)));
        v37 = u(f(s38) * f(v6) + f(v37));
        v44 = u(f(s36) * f(v6) + f(v44));
        v45 = u(f(s37) * f(v6) + f(v45));
        v43 = u(f(s20) * f(v51) + f(v43));
        v22 = u(f(s34) * f(v5) + f(v37));
        v31 = u(f(v34) * f(v46));
        v27 = u(f(v34) * f(v27));
        v30 = u(f(v34) * f(v30));
        v34 = u(f(v32) * f(v49));
        v29 = u(f(v32) * f(v29));
        v26 = u(f(v3) * f(v26));
        v36 = u(f(s17) * f(v2) + f(v36));
        v33 = u(f(s18) * f(v2) + f(v33));
        v44 = u(f(s32) * f(v5) + f(v44));
        v45 = u(f(s33) * f(v5) + f(v45));
        v43 = u(f(s16) * f(v2) + f(v43));
        v2 = u(f(v32) * f(v47));
        v32 = u(f(v3) * f(v48));
        v3 = u(f(v3) * f(v28));
    }
    attr8 = float4(f(v0), f(v1), f(v13), f(v14));
    attr7 = float4(f(v4), f(v15), f(v19), f(v20));
    attr6 = float4(f(v22), f(v16), f(v17), f(v18));
    attr5 = float4(f(v36), f(v33), f(v44), f(v45));
    attr4 = float4(f(v31), f(v27), f(v30), f(v43));
    attr3 = float4(f(v2), f(v34), f(v29), f(v39));
    attr2 = float4(f(v8), f(v9), f(v10), f(v11));
    attr1 = float4(f(v5), f(v6), f(v12), f(v7));
    attr0 = float4(f(v32), f(v26), f(v3), f(v11));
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
    return o;
}
