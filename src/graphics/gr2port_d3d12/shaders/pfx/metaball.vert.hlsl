// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/metaball.vert.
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
    if (exec_lo != 0u) {
        v0 = u(float(int(v12)));
        v1 = 0x3a800000u;
        v7 = u(2.0 * f(v10) + -1.0);
        v3 = u(2.0 * f(v9) + -1.0);
        v2 = u(2.0 * f(v8) + -1.0);
        v8 = u(float(int(v13)));
    }
    vcc_hi = 0x0u;
    s40 = 0x3f800000u;
    s32 = PfxWord(vertex_constants, uint(64));
    s33 = PfxWord(vertex_constants, uint(65));
    s34 = PfxWord(vertex_constants, uint(66));
    s35 = PfxWord(vertex_constants, uint(67));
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
    s14 = PfxWord(vertex_constants, uint(92));
    s15 = PfxWord(vertex_constants, uint(93));
    if (exec_lo != 0u) {
        v0 = u(f(s34) * f(v0));
        v8 = u(f(s35) * f(v8));
        v0 = u(f(v1) * f(v0) + f(s32));
        v1 = u(f(v1) * f(v8) + f(s33));
        {
            float4 t_out = PfxSampleLod(displacement, SMP_LINEAR_REPEAT, float2(f(v0), f(v1)), 0.0);
            v8 = u(t_out.x);
        }
        v0 = u(f(s26) * f(v7));
        v9 = u(f(s25) * f(v7));
        v0 = u(f(s22) * f(v3) + f(v0));
        v1 = u(f(s24) * f(v7));
        v0 = u(f(s18) * f(v2) + f(v0));
        v9 = u(f(s21) * f(v3) + f(v9));
        v11 = s28;
        v12 = s30;
        v1 = u(f(s20) * f(v3) + f(v1));
        v3 = s29;
        v1 = u(f(s16) * f(v2) + f(v1));
        v2 = u(f(s17) * f(v2) + f(v9));
        v8 = u(f(s15) * f(v8));
        v10 = u(f(v8) * f(v0) + f(v6));
        v7 = u(f(v8) * f(v2) + f(v5));
        v11 = u(f(s24) * f(v10) + f(v11));
        v3 = u(f(s25) * f(v10) + f(v3));
        v12 = u(f(s26) * f(v10) + f(v12));
        v15 = u(f(s20) * f(v7) + f(v11));
        v9 = u(f(v8) * f(v1) + f(v4));
        v8 = u(f(s21) * f(v7) + f(v3));
        v12 = u(f(s22) * f(v7) + f(v12));
        v15 = u(f(s16) * f(v9) + f(v15));
        v8 = u(f(s17) * f(v9) + f(v8));
        v9 = u(f(s18) * f(v9) + f(v12));
    }
    bool again_1 = false;
    do {
        again_1 = false;
        scc = vcc_hi < s14 ? 1u : 0u;
        if (!(scc == 0u)) {
            vcc_lo = vcc_hi * 0x10u;
            {
                uint r_out = vcc_lo + 0x110u;
                scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x110u) ^ int(r_out))) < 0 ? 1u : 0u;
                s4 = r_out;
            }
            {
                uint r_out = vcc_hi + 0x1u;
                scc = ((int(vcc_hi) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0 ? 1u : 0u;
                vcc_hi = r_out;
            }
            s0 = PfxWord(vertex_constants, uint((s4 >> 2) + 0u));
            s1 = PfxWord(vertex_constants, uint((s4 >> 2) + 1u));
            s2 = PfxWord(vertex_constants, uint((s4 >> 2) + 2u));
            s3 = PfxWord(vertex_constants, uint((s4 >> 2) + 3u));
            if (exec_lo != 0u) {
                v3 = u(f(s0) - f(v15));
                v12 = u(f(v3) * f(v3));
                v10 = u(f(s1) - f(v8));
                v11 = u(f(s2) - f(v9));
                v12 = u(f(v10) * f(v10) + f(v12));
                v13 = u(f(v11) * f(v11) + f(v12));
                v12 = u(sqrt(f(v13)));
                v12 = u(clamp(-f(s3) * f(v12) + 1.0, 0.0, 1.0));
                v13 = u(1.0 / sqrt(f(v13)));
                v13 = u(f(v12) * f(v13));
                v1 = u(f(v3) * -f(v13) + f(v1));
                v2 = u(f(v10) * -f(v13) + f(v2));
                v0 = u(f(v11) * -f(v13) + f(v0));
                v15 = u(f(v3) * f(v12) + f(v15));
                v8 = u(f(v10) * f(v12) + f(v8));
                v9 = u(f(v11) * f(v12) + f(v9));
            }
            if (true) { pc = 1; again_1 = true; }
        }
    } while (again_1);
    if (exec_lo != 0u) {
        v11 = s40;
        v3 = u(f(v1) * f(v1));
        v3 = u(f(v2) * f(v2) + f(v3));
        v3 = u(f(v0) * f(v0) + f(v3));
        v3 = u(1.0 / sqrt(f(v3)));
        v1 = u(f(v3) * f(v1));
        v2 = u(f(v3) * f(v2));
        v0 = u(f(v3) * f(v0));
        v3 = 0x0u;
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
        v11 = u(f(s8) * f(v9) + f(v12));
        v12 = u(f(s9) * f(v9) + f(v13));
        v10 = u(f(s10) * f(v9) + f(v10));
        v14 = u(f(s11) * f(v9) + f(v14));
        v11 = u(f(s4) * f(v8) + f(v11));
        v12 = u(f(s5) * f(v8) + f(v12));
        v10 = u(f(s6) * f(v8) + f(v10));
        v14 = u(f(s7) * f(v8) + f(v14));
        v9 = u(f(s0) * f(v15) + f(v11));
        v12 = u(f(s1) * f(v15) + f(v12));
        v10 = u(f(s2) * f(v15) + f(v10));
        v14 = u(f(s3) * f(v15) + f(v14));
    }
    pfx_position = float4(f(v9), f(v12), 0.5 * (f(v14) - f(v10)), f(v14));
    if (exec_lo != 0u) {
        v8 = s30;
        v15 = s45;
        v10 = s46;
        v11 = s28;
        v12 = s29;
        v13 = s44;
        v7 = u(f(s26) * f(v6) + f(v8));
        v8 = u(f(s41) * f(v6) + f(v15));
        v15 = u(f(s42) * f(v6) + f(v10));
        v10 = u(f(s24) * f(v6) + f(v11));
        v11 = u(f(s25) * f(v6) + f(v12));
        v13 = u(f(s40) * f(v6) + f(v13));
        v7 = u(f(s22) * f(v5) + f(v7));
        v8 = u(f(s37) * f(v5) + f(v8));
        v15 = u(f(s38) * f(v5) + f(v15));
        v10 = u(f(s20) * f(v5) + f(v10));
        v11 = u(f(s21) * f(v5) + f(v11));
        v13 = u(f(s36) * f(v5) + f(v13));
        v5 = u(f(v4) * f(s18) + f(v7));
        v6 = u(f(v4) * f(s33) + f(v8));
        v7 = u(f(v4) * f(s34) + f(v15));
        v8 = u(f(v4) * f(s16) + f(v10));
        v11 = u(f(s17) * f(v4) + f(v11));
        v13 = u(f(s32) * f(v4) + f(v13));
    }
    attr2 = float4(f(v5), f(v3), f(v3), f(v3));
    attr1 = float4(f(v6), f(v7), f(v8), f(v11));
    attr0 = float4(f(v1), f(v2), f(v0), f(v13));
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
