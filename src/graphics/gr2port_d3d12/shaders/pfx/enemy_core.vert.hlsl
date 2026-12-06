// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/enemy_core.vert.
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
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u;
    uint s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u;
    uint s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u;
    uint s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u;
    uint s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u;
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
    if (exec_lo != 0u) {
        v7 = u(2.0 * f(v10) + -1.0);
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
    s0 = PfxWord(vertex_constants, uint(32));
    s1 = PfxWord(vertex_constants, uint(33));
    s2 = PfxWord(vertex_constants, uint(34));
    s3 = PfxWord(vertex_constants, uint(35));
    if (exec_lo != 0u) {
        v3 = u(2.0 * f(v9) + -1.0);
        v0 = u(float(int(v12)));
        v1 = u(float(int(v13)));
        v2 = u(2.0 * f(v8) + -1.0);
        v0 = u(f(0x3a800000u) * f(v0));
        v1 = u(f(0x3a800000u) * f(v1));
        v9 = s20;
        v10 = s21;
        v11 = s22;
        v8 = s23;
        v9 = u(f(s16) * f(v6) + f(v9));
        v10 = u(f(s17) * f(v6) + f(v10));
        v11 = u(f(s18) * f(v6) + f(v11));
        v8 = u(f(s19) * f(v6) + f(v8));
        v9 = u(f(s12) * f(v5) + f(v9));
        v10 = u(f(s13) * f(v5) + f(v10));
        v11 = u(f(s14) * f(v5) + f(v11));
        v8 = u(f(s15) * f(v5) + f(v8));
        v9 = u(f(s8) * f(v4) + f(v9));
        v10 = u(f(s9) * f(v4) + f(v10));
        v11 = u(f(s10) * f(v4) + f(v11));
        v8 = u(f(s11) * f(v4) + f(v8));
    }
    pfx_position = float4(f(v9), f(v10), 0.5 * (f(v8) - f(v11)), f(v8));
    if (exec_lo != 0u) {
        v12 = u(f(s32) * f(v18));
        v13 = u(f(s33) * f(v18));
        v12 = u(f(s28) * f(v17) + f(v12));
        v8 = u(f(v16) * f(s24) + f(v12));
        v12 = u(f(s34) * f(v18));
        v13 = u(f(s29) * f(v17) + f(v13));
        v18 = u(f(v8) * f(v8));
        v9 = u(f(v16) * f(s25) + f(v13));
        v13 = s37;
        v14 = s38;
        v12 = u(f(s30) * f(v17) + f(v12));
        v17 = s36;
        v15 = u(f(s33) * f(v6) + f(v13));
        v14 = u(f(s34) * f(v6) + f(v14));
        v17 = u(f(s32) * f(v6) + f(v17));
        v6 = u(f(v16) * f(s26) + f(v12));
        v18 = u(f(v9) * f(v9) + f(v18));
        v13 = u(f(s32) * f(v7));
        v12 = u(f(s33) * f(v7));
        v7 = u(f(s34) * f(v7));
        v15 = u(f(s29) * f(v5) + f(v15));
        v14 = u(f(s30) * f(v5) + f(v14));
        v17 = u(f(s28) * f(v5) + f(v17));
        v5 = u(f(v6) * f(v6) + f(v18));
        v16 = u(f(v4) * f(s25) + f(v15));
        v15 = u(f(s30) * f(v3) + f(v7));
        v14 = u(f(s26) * f(v4) + f(v14));
        v13 = u(f(s28) * f(v3) + f(v13));
        v12 = u(f(s29) * f(v3) + f(v12));
        v3 = u(1.0 / sqrt(f(v5)));
        v17 = u(f(s24) * f(v4) + f(v17));
        v4 = u(f(s1) - f(v16));
        v5 = u(f(s2) - f(v14));
        v7 = u(f(s0) - f(v17));
        v14 = u(f(v3) * f(v9));
        v13 = u(f(s24) * f(v2) + f(v13));
        v12 = u(f(s25) * f(v2) + f(v12));
        v15 = u(f(s26) * f(v2) + f(v15));
        v2 = u(f(v3) * f(v8));
        v3 = u(f(v3) * f(v6));
    }
    attr2 = float4(f(v4), f(v5), f(v0), f(v1));
    attr1 = float4(f(v13), f(v12), f(v15), f(v7));
    attr0 = float4(f(v2), f(v14), f(v3), f(v19));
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
