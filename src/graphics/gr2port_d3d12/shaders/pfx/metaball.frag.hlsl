// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/metaball.frag.
#include "common/pfx_common.hlsli"
cbuffer SimplePfxDrawRoot : register(b1) {
    uint2 draws_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define draws_address ArenaMake(draws_words.x, draws_words.y)
static float4 pfx_frag_coord;
static float pfx_frag_depth;
static bool pfx_front_facing;
static uint draw_index;
static float4 attr0;
static float4 attr1;
static float4 attr2;
static float4 color0;
static float4 color1;
static float4 color2;
static float4 color3;
struct PfxPsIn {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
    float4 loc1 : TEXCOORD1;
    float4 loc2 : TEXCOORD2;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
    float4 color1 : SV_Target1;
    float4 color2 : SV_Target2;
    float4 color3 : SV_Target3;
};
void game_main() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef pixel_constants = ArenaAdd(draws_address, draw_index * 512u + 384u);
    v2 = u(pfx_frag_coord.x);
    v3 = u(pfx_frag_coord.y);
    v4 = u(1.0 - pfx_frag_coord.z);
    if (exec_lo != 0u) {
        v2 = u(f(0x3d9df94au) * f(v2));
        v2 = u(f(v3) * f(0x3c118d6bu) + f(v2));
        v2 = u(f(v4) * f(v2));
        v3 = 0x43800000u;
        v2 = u(f(v3) * f(v2) + f(0x33d6bf95u));
        v3 = u(1.0 / f(v2));
        v3 = u(f(0x4ceb79a3u) * f(v3));
        v3 = u(frac(abs(f(v3))));
        v2 = u(f(v3) * abs(f(v2)));
    }
    s5 = PfxWord(pixel_constants, uint(8));
    if (exec_lo != 0u) {
        v2 = u(frac(f(v2)));
    }
    {
        uint c_out = exec_lo != 0u && (f(s5) < f(v2)) ? 1u : 0u;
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
        uint m_out = ((exec_lo & 1u) & (~(vcc_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (!(scc == 0u)) {
        exec_lo = vcc_lo;
        m0 = s4;
        if (exec_lo != 0u) {
            v3 = u(attr0.w);
            v5 = u(attr1.x);
            v2 = u(attr1.y);
            v4 = u(attr1.z);
            v2 = u(1.0 / f(v2));
            v6 = u(f(v3) * f(v2));
            v3 = u(attr2.x);
            v3 = u(1.0 / f(v3));
            v6 = u(f(v3) * -f(v4) + f(v6));
            v4 = u(attr0.z);
        }
        s0 = PfxWord(pixel_constants, uint(0));
        s1 = PfxWord(pixel_constants, uint(1));
        s2 = PfxWord(pixel_constants, uint(2));
        s3 = PfxWord(pixel_constants, uint(3));
        s4 = PfxWord(pixel_constants, uint(4));
        s5 = PfxWord(pixel_constants, uint(5));
        s6 = PfxWord(pixel_constants, uint(6));
        s7 = PfxWord(pixel_constants, uint(7));
        if (exec_lo != 0u) {
            v2 = u(f(v5) * f(v2));
            v5 = u(attr1.w);
            v2 = u(f(v3) * -f(v5) + f(v2));
            v5 = u(attr0.x);
            v0 = u(f(v5) * f(v5));
            v3 = u(attr0.y);
            v0 = u(f(v3) * f(v3) + f(v0));
            v0 = u(f(v4) * f(v4) + f(v0));
            v2 = packHalf2x16(float2(f(v6), f(v2)));
            v6 = u(1.0 / sqrt(f(v0)));
            v0 = u(f(v5) * f(v6));
            v1 = u(f(v3) * f(v6));
            v3 = u(-f(v4) * f(v6));
            v4 = u(f(v0) * f(v0));
            v4 = u(f(v1) * f(v1) + f(v4));
            v4 = u(max(f(0x358637bdu), f(v4)));
            v3 = u(0.5 * f(v3) + 0.5);
            v4 = u(1.0 / sqrt(f(v4)));
            v3 = u(sqrt(abs(f(v3))));
            v4 = u(f(v4) * f(v3));
            v3 = u(f(v4) * f(v1));
            v4 = u(f(v4) * f(v0));
            v0 = s7;
            v1 = s1;
            v0 = packHalf2x16(float2(f(s6), f(v0)));
            v3 = packHalf2x16(float2(f(v4), f(v3)));
            v4 = s5;
            v4 = packHalf2x16(float2(f(s4), f(v4)));
            v1 = packHalf2x16(float2(f(s0), f(v1)));
            v5 = packHalf2x16(float2(f(s2), 0.0));
        }
        if (exec_lo == 0u) discard;
        color3 = float4(unpackHalf2x16(v2), unpackHalf2x16(0u));
        if (exec_lo == 0u) discard;
        color2 = float4(unpackHalf2x16(v4), unpackHalf2x16(v0));
        if (exec_lo == 0u) discard;
        color1 = float4(unpackHalf2x16(v3), unpackHalf2x16(0u));
        if (exec_lo == 0u) discard;
        color0 = float4(unpackHalf2x16(v1), unpackHalf2x16(v5));
        return;
    }
    exec_lo = 0u;
    if (exec_lo == 0u) discard;
    color3 = float4(unpackHalf2x16(0u), unpackHalf2x16(0u));
    return;
}
// The mask of the metaballs' pixels, where the game writes velocity.
void PfxProgram() {
    game_main();
    color3 = float4(1.0, 1.0, 1.0, 1.0);
}

PfxPsOut main(PfxPsIn inp) {
    pfx_frag_coord = inp.position;
    pfx_frag_depth = inp.position.z;
    pfx_front_facing = true;
    draw_index = inp.draw_index;
    attr0 = inp.loc0;
    attr1 = inp.loc1;
    attr2 = inp.loc2;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    color1 = float4(0.0, 0.0, 0.0, 0.0);
    color2 = float4(0.0, 0.0, 0.0, 0.0);
    color3 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    o.color1 = color1;
    o.color2 = color2;
    o.color3 = color3;
    return o;
}
