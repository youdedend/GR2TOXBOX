// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/water.vert.
#include "common/pfx_common.hlsli"
cbuffer EffectWaterDrawRoot : register(b1) {
    uint2 draws_words;
    uint2 lights_words;
    uint2 point_lights_words;
    uint2 light_grid_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define draws_address ArenaMake(draws_words.x, draws_words.y)
#define lights_address ArenaMake(lights_words.x, lights_words.y)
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
};
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u, s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u;
    uint s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u;
    uint s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u;
    uint s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u;
    uint s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s46 = 0u, s47 = 0u;
    uint s48 = 0u, s49 = 0u, s50 = 0u, s51 = 0u, s52 = 0u, s53 = 0u, s54 = 0u, s55 = 0u;
    uint s56 = 0u, s57 = 0u, s58 = 0u, s59 = 0u, s60 = 0u, s61 = 0u, s62 = 0u, s63 = 0u;
    uint s64 = 0u, s65 = 0u, s66 = 0u, s67 = 0u, s68 = 0u, s69 = 0u, s70 = 0u, s71 = 0u;
    uint s72 = 0u, s73 = 0u, s74 = 0u, s75 = 0u, s76 = 0u, s77 = 0u, s78 = 0u, s79 = 0u;
    uint s84 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    draw_index = uint(pfx_base_instance);
    ArenaRef draw = ArenaAdd(draws_address, draw_index * 1200u);
    ArenaRef vertex_constants = draw;
    EffectMesh mesh = LoadEffectMesh(ArenaAdd(draw, 1120u));
    uint displacement = mesh.displacement;
    pfx_position = float4(0.0, 0.0, 0.0, 0.0);
    const float3 mesh_position = PfxMeshPosition(mesh, pfx_vertex_index);
    v4 = u(mesh_position.x);
    v5 = u(mesh_position.y);
    v6 = u(mesh_position.z);
    const int2 mesh_texcoord0 = PfxMeshTexcoord(mesh, mesh.texcoord, pfx_vertex_index);
    v8 = uint(mesh_texcoord0.x);
    v9 = uint(mesh_texcoord0.y);
    const int2 mesh_texcoord1 = PfxMeshTexcoord(mesh, mesh.texcoord1, pfx_vertex_index);
    v12 = uint(mesh_texcoord1.x);
    v13 = uint(mesh_texcoord1.y);
    const float4 mesh_color = PfxMeshColor(mesh, pfx_vertex_index);
    v16 = u(mesh_color.x);
    v17 = u(mesh_color.y);
    v18 = u(mesh_color.z);
    v19 = u(mesh_color.w);
    const float3 mesh_normal = PfxMeshNormal(mesh, pfx_vertex_index);
    v20 = u(mesh_normal.x);
    v21 = u(mesh_normal.y);
    v22 = u(mesh_normal.z);
    const float4 mesh_tangent = PfxMeshTangent(mesh, pfx_vertex_index);
    v24 = u(mesh_tangent.x);
    v25 = u(mesh_tangent.y);
    v26 = u(mesh_tangent.z);
    v27 = u(mesh_tangent.w);
    if (exec_lo != 0u) {
        v10 = u(2.0 * f(v20) + -1.0);
        v11 = u(2.0 * f(v21) + -1.0);
        v14 = u(2.0 * f(v22) + -1.0);
    }
    s14 = PfxWord(vertex_constants, uint(150));
    {
        uint r_out = s14 & 0x2u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v0 = u(float(int(v12)));
            v2 = u(float(int(v13)));
            v1 = 0x3a800000u;
        }
        s16 = PfxWord(vertex_constants, uint(144));
        s17 = PfxWord(vertex_constants, uint(145));
        s18 = PfxWord(vertex_constants, uint(146));
        s19 = PfxWord(vertex_constants, uint(147));
        s15 = PfxWord(vertex_constants, uint(149));
        if (exec_lo != 0u) {
            v0 = u(f(s18) * f(v0));
            v2 = u(f(s19) * f(v2));
            v0 = u(f(v1) * f(v0) + f(s16));
            v1 = u(f(v1) * f(v2) + f(s17));
            {
                float4 t_out = PfxSampleLod(displacement, SMP_LINEAR_REPEAT, float2(f(v0), f(v1)), 0.0);
                v0 = u(t_out.x);
            }
            v0 = u(f(s15) * f(v0));
            v4 = u(f(v0) * f(v10) + f(v4));
            v5 = u(f(v0) * f(v11) + f(v5));
            v6 = u(f(v0) * f(v14) + f(v6));
        }
    }
    if (exec_lo != 0u) {
        v0 = 0x3f800000u;
    }
    {
        uint r_out = s14 & 0x1u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v1 = 0x3f800000u;
        v2 = 0x3f800000u;
        v3 = 0x3f800000u;
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v0 = u(clamp(max(0.0, f(v16)), 0.0, 1.0));
            v1 = u(clamp(max(0.0, f(v17)), 0.0, 1.0));
            v2 = u(clamp(max(0.0, f(v18)), 0.0, 1.0));
            v3 = u(clamp(max(0.0, f(v19)), 0.0, 1.0));
        }
    }
    if (exec_lo != 0u) {
        v7 = u(float(int(v8)));
        v9 = u(float(int(v9)));
        v7 = u(f(0x3a800000u) * f(v7));
        v9 = u(f(0x3a800000u) * f(v9));
    }
    s64 = PfxWord(vertex_constants, uint(80));
    s65 = PfxWord(vertex_constants, uint(81));
    s66 = PfxWord(vertex_constants, uint(82));
    s67 = PfxWord(vertex_constants, uint(83));
    s68 = PfxWord(vertex_constants, uint(84));
    s69 = PfxWord(vertex_constants, uint(85));
    s70 = PfxWord(vertex_constants, uint(86));
    s71 = PfxWord(vertex_constants, uint(87));
    s72 = PfxWord(vertex_constants, uint(88));
    s73 = PfxWord(vertex_constants, uint(89));
    s74 = PfxWord(vertex_constants, uint(90));
    s75 = PfxWord(vertex_constants, uint(91));
    s76 = PfxWord(vertex_constants, uint(92));
    s77 = PfxWord(vertex_constants, uint(93));
    s78 = PfxWord(vertex_constants, uint(94));
    s79 = PfxWord(vertex_constants, uint(95));
    s84 = PfxWord(vertex_constants, uint(148));
    s0 = PfxWord(vertex_constants, uint(48));
    s1 = PfxWord(vertex_constants, uint(49));
    s2 = PfxWord(vertex_constants, uint(50));
    s3 = PfxWord(vertex_constants, uint(51));
    s4 = PfxWord(vertex_constants, uint(52));
    s5 = PfxWord(vertex_constants, uint(53));
    s6 = PfxWord(vertex_constants, uint(54));
    s7 = PfxWord(vertex_constants, uint(55));
    s8 = PfxWord(vertex_constants, uint(56));
    s9 = PfxWord(vertex_constants, uint(57));
    s10 = PfxWord(vertex_constants, uint(58));
    s11 = PfxWord(vertex_constants, uint(59));
    s12 = PfxWord(vertex_constants, uint(60));
    s13 = PfxWord(vertex_constants, uint(61));
    s14 = PfxWord(vertex_constants, uint(62));
    s15 = PfxWord(vertex_constants, uint(63));
    s16 = PfxWord(vertex_constants, uint(0));
    s17 = PfxWord(vertex_constants, uint(1));
    s18 = PfxWord(vertex_constants, uint(2));
    s19 = PfxWord(vertex_constants, uint(3));
    s20 = PfxWord(vertex_constants, uint(4));
    s21 = PfxWord(vertex_constants, uint(5));
    s22 = PfxWord(vertex_constants, uint(6));
    s23 = PfxWord(vertex_constants, uint(7));
    s24 = PfxWord(vertex_constants, uint(8));
    s25 = PfxWord(vertex_constants, uint(9));
    s26 = PfxWord(vertex_constants, uint(10));
    s27 = PfxWord(vertex_constants, uint(11));
    s28 = PfxWord(vertex_constants, uint(12));
    s29 = PfxWord(vertex_constants, uint(13));
    s30 = PfxWord(vertex_constants, uint(14));
    s31 = PfxWord(vertex_constants, uint(15));
    s32 = PfxWord(vertex_constants, uint(128));
    s33 = PfxWord(vertex_constants, uint(129));
    s34 = PfxWord(vertex_constants, uint(130));
    s35 = PfxWord(vertex_constants, uint(131));
    s36 = PfxWord(vertex_constants, uint(132));
    s37 = PfxWord(vertex_constants, uint(133));
    s38 = PfxWord(vertex_constants, uint(134));
    s39 = PfxWord(vertex_constants, uint(135));
    s40 = PfxWord(vertex_constants, uint(136));
    s41 = PfxWord(vertex_constants, uint(137));
    s42 = PfxWord(vertex_constants, uint(138));
    s43 = PfxWord(vertex_constants, uint(139));
    s44 = PfxWord(vertex_constants, uint(140));
    s45 = PfxWord(vertex_constants, uint(141));
    s46 = PfxWord(vertex_constants, uint(142));
    s47 = PfxWord(vertex_constants, uint(143));
    s48 = PfxWord(vertex_constants, uint(112));
    s49 = PfxWord(vertex_constants, uint(113));
    s50 = PfxWord(vertex_constants, uint(114));
    s51 = PfxWord(vertex_constants, uint(115));
    s52 = PfxWord(vertex_constants, uint(116));
    s53 = PfxWord(vertex_constants, uint(117));
    s54 = PfxWord(vertex_constants, uint(118));
    s55 = PfxWord(vertex_constants, uint(119));
    s56 = PfxWord(vertex_constants, uint(120));
    s57 = PfxWord(vertex_constants, uint(121));
    s58 = PfxWord(vertex_constants, uint(122));
    s59 = PfxWord(vertex_constants, uint(123));
    s60 = PfxWord(vertex_constants, uint(124));
    s61 = PfxWord(vertex_constants, uint(125));
    s62 = PfxWord(vertex_constants, uint(126));
    s63 = PfxWord(vertex_constants, uint(127));
    if (exec_lo != 0u) {
        v8 = s78;
        v12 = u(f(s84) + f(v8));
        v13 = s76;
        v15 = s77;
        v8 = s79;
        v12 = u(f(s74) * f(v6) + f(v12));
        v13 = u(f(s72) * f(v6) + f(v13));
        v15 = u(f(s73) * f(v6) + f(v15));
        v8 = u(f(s75) * f(v6) + f(v8));
        v12 = u(f(s70) * f(v5) + f(v12));
        v13 = u(f(s68) * f(v5) + f(v13));
        v15 = u(f(s69) * f(v5) + f(v15));
        v8 = u(f(s71) * f(v5) + f(v8));
        v12 = u(f(s66) * f(v4) + f(v12));
        v13 = u(f(s64) * f(v4) + f(v13));
        v15 = u(f(s65) * f(v4) + f(v15));
        v8 = u(f(s67) * f(v4) + f(v8));
    }
    pfx_position = float4(f(v13), f(v15), 0.5 * (f(v8) - f(v12)), f(v8));
    s64 = PfxWord(vertex_constants, uint(96));
    s65 = PfxWord(vertex_constants, uint(97));
    s66 = PfxWord(vertex_constants, uint(98));
    s67 = PfxWord(vertex_constants, uint(99));
    s68 = PfxWord(vertex_constants, uint(100));
    s69 = PfxWord(vertex_constants, uint(101));
    s70 = PfxWord(vertex_constants, uint(102));
    s71 = PfxWord(vertex_constants, uint(103));
    s72 = PfxWord(vertex_constants, uint(104));
    s73 = PfxWord(vertex_constants, uint(105));
    s74 = PfxWord(vertex_constants, uint(106));
    s75 = PfxWord(vertex_constants, uint(107));
    s76 = PfxWord(vertex_constants, uint(108));
    s77 = PfxWord(vertex_constants, uint(109));
    s78 = PfxWord(vertex_constants, uint(110));
    s79 = PfxWord(vertex_constants, uint(111));
    if (exec_lo != 0u) {
        v16 = s14;
        v17 = u(f(v6) * f(s10) + f(v16));
        v16 = s12;
        v15 = u(f(s8) * f(v6) + f(v16));
        v16 = s13;
        v16 = u(f(s9) * f(v6) + f(v16));
        v18 = s46;
        v19 = s62;
        v20 = s63;
        v28 = u(f(v6) * f(s42) + f(v18));
        v34 = u(f(v6) * f(s58) + f(v19));
        v12 = u(f(v5) * f(s6) + f(v17));
        v17 = u(f(s10) * f(v14));
        v29 = u(f(s6) * f(v11) + f(v17));
        v17 = u(f(s8) * f(v14));
        v14 = u(f(s9) * f(v14));
        v14 = u(f(s5) * f(v11) + f(v14));
        v11 = u(f(s4) * f(v11) + f(v17));
        v13 = u(f(s0) * f(v10) + f(v11));
        v14 = u(f(s1) * f(v10) + f(v14));
        v29 = u(f(s2) * f(v10) + f(v29));
        v10 = u(f(v13) * f(v13));
        v10 = u(f(v14) * f(v14) + f(v10));
        v10 = u(f(v29) * f(v29) + f(v10));
        v30 = u(1.0 / sqrt(f(v10)));
        v31 = s76;
        v32 = s77;
        v31 = u(f(s72) * f(v6) + f(v31));
        v32 = u(f(s73) * f(v6) + f(v32));
        v33 = s78;
        v33 = u(f(s74) * f(v6) + f(v33));
        v10 = s44;
        v17 = s45;
        v35 = s79;
        v22 = u(f(s40) * f(v6) + f(v10));
        v23 = u(f(v6) * f(s41) + f(v17));
        v17 = u(f(v6) * f(s59) + f(v20));
        v35 = u(f(s75) * f(v6) + f(v35));
        v11 = u(f(v5) * f(s5) + f(v16));
        v16 = s28;
        v21 = u(f(s24) * f(v6) + f(v16));
        v16 = u(f(s4) * f(v5) + f(v15));
        v18 = u(f(s68) * f(v5) + f(v31));
        v19 = u(f(v5) * f(s69) + f(v32));
        v20 = u(f(v5) * f(s70) + f(v33));
        v33 = s30;
        v33 = u(f(s26) * f(v6) + f(v33));
        v21 = u(f(s20) * f(v5) + f(v21));
        v22 = u(f(s36) * f(v5) + f(v22));
        v23 = u(f(s37) * f(v5) + f(v23));
        v28 = u(f(s38) * f(v5) + f(v28));
        v34 = u(f(s54) * f(v5) + f(v34));
        v17 = u(f(s55) * f(v5) + f(v17));
        v35 = u(f(s71) * f(v5) + f(v35));
        v10 = u(f(v4) * f(s2) + f(v12));
        v15 = u(f(s0) * f(v4) + f(v16));
        v16 = u(f(s9) * f(v26));
        v16 = u(f(s5) * f(v25) + f(v16));
        v31 = u(f(v24) * f(s1) + f(v16));
        v12 = u(f(v30) * f(v13));
        v13 = u(f(v30) * f(v14));
        v14 = u(f(v30) * f(v29));
        v29 = u(f(s8) * f(v26));
        v29 = u(f(s4) * f(v25) + f(v29));
        v30 = u(f(s10) * f(v26));
        v29 = u(f(s0) * f(v24) + f(v29));
        v32 = u(f(v29) * f(v29));
        v30 = u(f(s6) * f(v25) + f(v30));
        v32 = u(f(v31) * f(v31) + f(v32));
        v30 = u(f(s2) * f(v24) + f(v30));
        v32 = u(f(v30) * f(v30) + f(v32));
        v32 = u(1.0 / sqrt(f(v32)));
        v25 = s47;
        v26 = s60;
        v24 = s61;
        v16 = u(f(v6) * f(s57) + f(v24));
        v25 = u(f(s43) * f(v6) + f(v25));
        v26 = u(f(s56) * f(v6) + f(v26));
        v25 = u(f(s39) * f(v5) + f(v25));
        v26 = u(f(s52) * f(v5) + f(v26));
        v16 = u(f(s53) * f(v5) + f(v16));
        v24 = u(f(v4) * f(s34) + f(v28));
        v28 = u(f(v4) * f(s49) + f(v16));
        v16 = u(f(v4) * f(s50) + f(v34));
        v29 = u(f(v32) * f(v29));
        v31 = u(f(v32) * f(v31));
        v30 = u(f(v32) * f(v30));
        v32 = s29;
        v32 = u(f(s25) * f(v6) + f(v32));
        v6 = u(f(v5) * f(s22) + f(v33));
        v32 = u(f(s21) * f(v5) + f(v32));
        v5 = 0x0u;
        v11 = u(f(s1) * f(v4) + f(v11));
        v21 = u(f(s16) * f(v4) + f(v21));
        v22 = u(f(s32) * f(v4) + f(v22));
        v23 = u(f(s33) * f(v4) + f(v23));
        v25 = u(f(s35) * f(v4) + f(v25));
        v26 = u(f(s48) * f(v4) + f(v26));
        v17 = u(f(s51) * f(v4) + f(v17));
        v18 = u(f(s64) * f(v4) + f(v18));
        v19 = u(f(s65) * f(v4) + f(v19));
        v20 = u(f(s66) * f(v4) + f(v20));
        v35 = u(f(s67) * f(v4) + f(v35));
        v32 = u(f(s17) * f(v4) + f(v32));
        v6 = u(f(s18) * f(v4) + f(v6));
    }
    attr7 = float4(f(v10), f(v7), f(v9), f(v5));
    attr6 = float4(f(v32), f(v6), f(v15), f(v11));
    attr5 = float4(f(v12), f(v13), f(v14), f(v21));
    attr4 = float4(f(v22), f(v23), f(v24), f(v25));
    attr3 = float4(f(v26), f(v28), f(v16), f(v17));
    attr2 = float4(f(v18), f(v19), f(v20), f(v35));
    attr1 = float4(f(v29), f(v31), f(v30), f(v27));
    attr0 = float4(f(v0), f(v1), f(v2), f(v3));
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
    return o;
}
