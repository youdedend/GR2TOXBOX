// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/enemy.vert.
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
    if (exec_lo != 0u) {
        v0 = u(float(int(v28)));
        v1 = u(float(int(v29)));
        v2 = u(2.0 * f(v12) + -1.0);
        v3 = u(2.0 * f(v13) + -1.0);
        v5 = u(2.0 * f(v14) + -1.0);
        v6 = u(f(0x3a800000u) * f(v0));
        v12 = u(f(0x3a800000u) * f(v1));
        v14 = v16;
        v22 = v17;
        v23 = v18;
    }
    s0 = PfxWord(vertex_constants, uint(65));
    {
        uint r_out = s0 & 0x4000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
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
            v13 = s15;
            v0 = u(f(s20) * f(v12) + f(v1));
            v13 = u(f(s21) * f(v12) + f(v13));
            v1 = u(f(s17) * f(v6) + f(v13));
            v0 = u(f(s16) * f(v6) + f(v0));
            {
                float4 t_out = PfxSampleLod(displacement, SMP_LINEAR_REPEAT, float2(f(v0), f(v1)), 0.0);
                v0 = u(t_out.x);
            }
            v1 = u(f(s24) * f(v4));
            v0 = u(2.0 * f(v0) + -1.0);
            v0 = u(f(v1) * f(v0));
            v14 = u(f(v2) * f(v0) + f(v16));
            v22 = u(f(v3) * f(v0) + f(v17));
            v23 = u(f(v5) * f(v0) + f(v18));
        }
    }
    if (exec_lo != 0u) {
        v0 = u(float(int(v20)));
        v1 = u(float(int(v21)));
        v4 = u(float(int(v24)));
        v13 = u(float(int(v25)));
        v0 = u(f(0x3a800000u) * f(v0));
        v1 = u(f(0x3a800000u) * f(v1));
        v4 = u(f(0x3a800000u) * f(v4));
        v13 = u(f(0x3a800000u) * f(v13));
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
        v19 = s12;
        v20 = s13;
        v21 = s14;
        v15 = s15;
        v19 = u(f(s8) * f(v23) + f(v19));
        v20 = u(f(s9) * f(v23) + f(v20));
        v21 = u(f(s10) * f(v23) + f(v21));
        v15 = u(f(s11) * f(v23) + f(v15));
        v19 = u(f(s4) * f(v22) + f(v19));
        v20 = u(f(s5) * f(v22) + f(v20));
        v21 = u(f(s6) * f(v22) + f(v21));
        v15 = u(f(s7) * f(v22) + f(v15));
        v19 = u(f(s0) * f(v14) + f(v19));
        v20 = u(f(s1) * f(v14) + f(v20));
        v21 = u(f(s2) * f(v14) + f(v21));
        v15 = u(f(s3) * f(v14) + f(v15));
    }
    pfx_position = float4(f(v19), f(v20), 0.5 * (f(v15) - f(v21)), f(v15));
    if (exec_lo != 0u) {
        v25 = u(f(s25) * f(v10));
        v27 = u(f(s26) * f(v10));
        v25 = u(f(s21) * f(v9) + f(v25));
        v26 = s28;
        v26 = u(f(s24) * f(v23) + f(v26));
        v24 = u(f(s42) * f(v5));
        v24 = u(f(s38) * f(v3) + f(v24));
        v31 = u(f(v8) * f(s17) + f(v25));
        v25 = u(f(s22) * f(v9) + f(v27));
        v20 = u(f(v8) * f(s18) + f(v25));
        v25 = s30;
        v29 = u(f(s41) * f(v5));
        v30 = u(f(s20) * f(v22) + f(v26));
        v29 = u(f(s37) * f(v3) + f(v29));
        v19 = u(f(s34) * f(v2) + f(v24));
        v24 = s29;
        v24 = u(f(s25) * f(v23) + f(v24));
        v24 = u(f(s21) * f(v22) + f(v24));
        v21 = u(f(v14) * f(s17) + f(v24));
        v24 = u(f(v23) * f(s26) + f(v25));
        v25 = u(f(s24) * f(v5));
        v25 = u(f(s20) * f(v3) + f(v25));
        v25 = u(f(s16) * f(v2) + f(v25));
        v23 = u(f(s40) * f(v5));
        v24 = u(f(s22) * f(v22) + f(v24));
        v22 = u(f(s26) * f(v5));
        v26 = u(f(s22) * f(v3) + f(v22));
        v22 = u(f(s25) * f(v5));
        v27 = u(f(s21) * f(v3) + f(v22));
        v22 = u(f(v25) * f(v25));
        v27 = u(f(s17) * f(v2) + f(v27));
        v22 = u(f(v27) * f(v27) + f(v22));
        v26 = u(f(s18) * f(v2) + f(v26));
        v22 = u(f(v26) * f(v26) + f(v22));
        v28 = u(1.0 / sqrt(f(v22)));
        v23 = u(f(s36) * f(v3) + f(v23));
        v22 = u(f(v14) * f(s18) + f(v24));
        v24 = u(f(v28) * f(v25));
        v25 = u(f(v28) * f(v27));
        v27 = u(f(s24) * f(v10));
        v27 = u(f(s20) * f(v9) + f(v27));
        v27 = u(f(s16) * f(v8) + f(v27));
        v26 = u(f(v28) * f(v26));
        v28 = u(f(v27) * f(v27));
        v28 = u(f(v31) * f(v31) + f(v28));
        v28 = u(f(v20) * f(v20) + f(v28));
        v28 = u(1.0 / sqrt(f(v28)));
        v27 = u(f(v28) * f(v27));
        v23 = u(f(s32) * f(v2) + f(v23));
        v29 = u(f(s33) * f(v2) + f(v29));
        v30 = u(f(s16) * f(v14) + f(v30));
        v14 = u(f(v28) * f(v31));
        v31 = u(f(v28) * f(v20));
        v28 = 0x0u;
    }
    attr7 = float4(f(v6), f(v12), f(v28), f(v28));
    attr6 = float4(f(v0), f(v1), f(v4), f(v13));
    attr5 = float4(f(v19), f(v16), f(v17), f(v18));
    attr4 = float4(f(v21), f(v22), f(v23), f(v29));
    attr3 = float4(f(v24), f(v25), f(v26), f(v30));
    attr2 = float4(f(v8), f(v9), f(v10), f(v11));
    attr1 = float4(f(v2), f(v3), f(v5), f(v7));
    attr0 = float4(f(v27), f(v14), f(v31), f(v11));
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
