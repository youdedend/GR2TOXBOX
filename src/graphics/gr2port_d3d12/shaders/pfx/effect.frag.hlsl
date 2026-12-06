// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/effect.frag.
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
cbuffer EffectWaterPassTextures : register(b2) {
    uint depth_texture;
    uint background_texture;
    uint shadow_map;
    uint last_shadow_map;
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
static float4 color0;
struct PfxPsIn {
    float4 position : SV_Position;
    nointerpolation uint draw_index : TEXCOORD15;
    float4 loc0 : TEXCOORD0;
    float4 loc1 : TEXCOORD1;
    float4 loc2 : TEXCOORD2;
    float4 loc3 : TEXCOORD3;
    float4 loc4 : TEXCOORD4;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
    float depth : SV_Depth;
};
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u, v36 = 0u, v37 = 0u, v38 = 0u, v39 = 0u;
    uint v40 = 0u, v41 = 0u;
    uint s0 = 0u, s4 = 0u, s5 = 0u, s10 = 0u, s11 = 0u, s12 = 0u, s13 = 0u, s14 = 0u;
    uint s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u;
    uint s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u;
    uint s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u, s36 = 0u, s40 = 0u, s41 = 0u, s42 = 0u;
    uint s43 = 0u, s44 = 0u, s45 = 0u, s48 = 0u, s49 = 0u, s50 = 0u, s51 = 0u, s52 = 0u;
    uint s53 = 0u, s54 = 0u, s55 = 0u, s56 = 0u, s57 = 0u, s58 = 0u, s59 = 0u, s64 = 0u;
    uint s65 = 0u, s66 = 0u, s67 = 0u, s68 = 0u, s69 = 0u, s70 = 0u, s71 = 0u, s72 = 0u;
    uint s73 = 0u, s74 = 0u, s75 = 0u, s76 = 0u, s77 = 0u, s78 = 0u, s79 = 0u, s80 = 0u;
    uint s81 = 0u, s82 = 0u, s83 = 0u, s84 = 0u, s85 = 0u, s86 = 0u, s87 = 0u, s88 = 0u;
    uint s89 = 0u, s90 = 0u, s91 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef draw = ArenaAdd(draws_address, draw_index * 784u);
    ArenaRef pixel_constants = ArenaAdd(draw, 416u);
    EffectMesh mesh = LoadEffectMesh(ArenaAdd(draw, 704u));
    ArenaRef lights = lights_address;
    uint reflection = mesh.reflection;
    ArenaRef point_lights = point_lights_address;
    ArenaRef light_grid = light_grid_address;
    uint color_map0 = mesh.color_maps[0];
    uint color_map1 = mesh.color_maps[1];
    uint color_map2 = mesh.color_maps[2];
    uint color_map3 = mesh.color_maps[3];
    uint color_map4 = mesh.color_maps[4];
    const float2 game_size = float2(f(PfxWord(pixel_constants, uint(0))), f(PfxWord(pixel_constants, uint(1))));
    const float2 target_size = float2(PfxTexSize(depth_texture));
    const float2 fetch_scale = target_size / game_size;
    v2 = u(pfx_frag_coord.x * game_size.x / target_size.x);
    v3 = u(pfx_frag_coord.y * game_size.y / target_size.y);
    v4 = u(1.0 - pfx_frag_coord.z);
    if (exec_lo != 0u) {
        v17 = 0x3f800000u;
    }
    m0 = s12;
    if (exec_lo != 0u) {
        v7 = u(attr2.x);
    }
    s48 = PfxWord(pixel_constants, uint(64));
    s49 = PfxWord(pixel_constants, uint(65));
    s50 = PfxWord(pixel_constants, uint(66));
    s51 = PfxWord(pixel_constants, uint(67));
    if (exec_lo != 0u) {
        v8 = u(f(v7) * f(v7));
        v6 = u(attr2.y);
        v5 = u(attr2.z);
    }
    s67 = PfxWord(pixel_constants, uint(59));
    if (exec_lo != 0u) {
        v8 = u(f(v6) * f(v6) + f(v8));
        v8 = u(f(v5) * f(v5) + f(v8));
        v8 = u(1.0 / sqrt(f(v8)));
    }
    {
        uint r_out = s51 & 0x200u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    s64 = exec_lo;
    s65 = 0u;
    if (exec_lo != 0u) {
        v20 = u(f(v7) * f(v8));
        v19 = u(f(v6) * f(v8));
        v18 = u(f(v5) * f(v8));
    }
    if (!(scc == 0u)) {
        s12 = PfxWord(pixel_constants, uint(38));
        s13 = PfxWord(pixel_constants, uint(39));
        if (exec_lo != 0u) {
            v5 = s12;
            v5 = u(f(s13) - f(v5));
            v5 = u(1.0 / f(v5));
            v6 = u(abs(f(v18)) * f(v5));
            v6 = u(clamp(-f(s12) * f(v5) + f(v6), 0.0, 1.0));
            v5 = u(f(v6) * f(v6));
            v6 = u(f(v6) * f(v5));
            v17 = u(f(0x40400000u) * f(v5));
            v17 = u(-2.0 * f(v6) + f(v17));
        }
    }
    s28 = PfxWord(pixel_constants, uint(16));
    s29 = PfxWord(pixel_constants, uint(17));
    s30 = PfxWord(pixel_constants, uint(18));
    s31 = PfxWord(pixel_constants, uint(19));
    s32 = PfxWord(pixel_constants, uint(20));
    s33 = PfxWord(pixel_constants, uint(21));
    s34 = PfxWord(pixel_constants, uint(22));
    s35 = PfxWord(pixel_constants, uint(23));
    if (exec_lo != 0u) {
        v33 = u(attr4.z);
        v32 = u(attr4.y);
        v6 = s33;
        v5 = s32;
        v6 = u(f(s35) * f(v33) + f(v6));
        v6 = (v6 ^ 0x80000000u);
        v5 = u(f(s34) * f(v32) + f(v5));
        {
            float4 t_out = PfxSampleLod(color_map0, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
            v5 = u(t_out.x);
            v6 = u(t_out.y);
            v7 = u(t_out.z);
            v8 = u(t_out.w);
        }
    }
    {
        uint r_out = s51 & 0x10000000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    s68 = PfxWord(pixel_constants, uint(0));
    s69 = PfxWord(pixel_constants, uint(1));
    s70 = PfxWord(pixel_constants, uint(2));
    s71 = PfxWord(pixel_constants, uint(3));
    s72 = PfxWord(pixel_constants, uint(4));
    s73 = PfxWord(pixel_constants, uint(5));
    s74 = PfxWord(pixel_constants, uint(6));
    s75 = PfxWord(pixel_constants, uint(7));
    s76 = PfxWord(pixel_constants, uint(8));
    s77 = PfxWord(pixel_constants, uint(9));
    s78 = PfxWord(pixel_constants, uint(10));
    s79 = PfxWord(pixel_constants, uint(11));
    s80 = PfxWord(pixel_constants, uint(12));
    s81 = PfxWord(pixel_constants, uint(13));
    s82 = PfxWord(pixel_constants, uint(14));
    s83 = PfxWord(pixel_constants, uint(15));
    scc = int(vcc_lo) != int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v13 = u(attr1.x);
        v26 = u(attr1.w);
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    if (exec_lo != 0u) {
        v12 = u(f(v13) * f(v13));
        v11 = u(attr1.y);
        v10 = u(attr1.z);
    }
    s84 = PfxWord(pixel_constants, uint(40));
    s85 = PfxWord(pixel_constants, uint(41));
    s86 = PfxWord(pixel_constants, uint(42));
    s87 = PfxWord(pixel_constants, uint(43));
    s88 = PfxWord(pixel_constants, uint(44));
    s89 = PfxWord(pixel_constants, uint(45));
    s90 = PfxWord(pixel_constants, uint(46));
    s91 = PfxWord(pixel_constants, uint(47));
    s36 = PfxWord(pixel_constants, uint(52));
    s52 = PfxWord(pixel_constants, uint(48));
    s53 = PfxWord(pixel_constants, uint(49));
    s54 = PfxWord(pixel_constants, uint(50));
    s55 = PfxWord(pixel_constants, uint(51));
    s66 = PfxWord(pixel_constants, uint(37));
    scc = int(0x0u) < int(s72) ? 1u : 0u;
    if (exec_lo != 0u) {
        v12 = u(f(v11) * f(v11) + f(v12));
        v14 = u(f(v10) * f(v10) + f(v12));
    }
    s12 = scc != 0u ? (exec_lo & 1u) : 0u;
    s13 = 0u;
    scc = int(s72) < int(0xdu) ? 1u : 0u;
    if (exec_lo != 0u) {
        v14 = u(1.0 / sqrt(f(v14)));
        v12 = u(attr2.w);
        v9 = u(attr3.x);
        v23 = u(f(v13) * f(v14));
        v24 = u(f(v11) * f(v14));
        v25 = u(f(v10) * f(v14));
        v28 = u(f(0x42c80000u) * f(v12));
        v29 = u(f(0x42c80000u) * f(v9));
        v31 = u(f(0x3c23d70au) * f(v2));
        v30 = u(f(0x3c23d70au) * f(v3));
        v9 = (vcc_lo & 1u) != 0u ? v5 : v6;
        v6 = (vcc_lo & 1u) != 0u ? v5 : v7;
    }
    {
        uint c_out = exec_lo != 0u && (0.0 < f(v26)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v7 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
    }
    {
        uint c_out = exec_lo != 0u && (0.0 > f(v26)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v10 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
    }
    {
        uint c_out = exec_lo != 0u && (v10 > v7) ? 1u : 0u;
        if (exec_lo != 0u) v7 = v7 - v10;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v27 = u(float(int(v7)));
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    {
        uint m_out = ((s12 & 1u) & (vcc_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (!((vcc_lo & 1u) == 0u)) {
        if (exec_lo != 0u) {
            v5 = u(log2(abs(f(v5))));
            v7 = u(log2(abs(f(v9))));
            v6 = u(log2(abs(f(v6))));
            v5 = u(f(s28) * f(v5));
            v7 = u(f(s28) * f(v7));
            v6 = u(f(s28) * f(v6));
            v5 = u(exp2(f(v5)));
            v7 = u(exp2(f(v7)));
            v10 = u(exp2(f(v6)));
        }
        scc = int(s72) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s76) * f(v5));
            v6 = u(f(s76) * f(v7));
            v5 = u(f(s76) * f(v10));
            v7 = u(f(s80) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(s48) + f(v9));
                v10 = u(f(s49) + f(v6));
                v13 = u(f(s50) + f(v5));
            }
            scc = int(s72) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v14 = v8;
                v15 = v10;
                v16 = v13;
                v35 = u(1.0 + f(v7));
                v22 = 0x0u;
                v21 = v4;
                v11 = 0x0u;
                v12 = 0x0u;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v34 = u(f(s48) * f(v9));
                    v36 = u(f(s49) * f(v6));
                    v37 = u(f(s50) * f(v5));
                }
                scc = int(s72) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v14 = v34;
                    v15 = v36;
                    v16 = v37;
                    v35 = v7;
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v14 = v9;
                    }
                    scc = int(s72) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v15 = v6;
                        v16 = v5;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s72) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v14 = v8;
                            }
                            scc = int(s72) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v15 = v10;
                                v16 = v13;
                                v35 = 0x3f800000u;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v14 = v34;
                                }
                                scc = int(s72) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v15 = v36;
                                    v16 = v37;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v14 = v9;
                                    }
                                    scc = int(s72) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v15 = v6;
                                        v16 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s72) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s72) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s72) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v14 = 0x3f800000u;
                                                    }
                                                    scc = int(s72) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v15 = 0x3f800000u;
                                                        v16 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v35 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                            v14 = s48;
                                                            v15 = s49;
                                                            v16 = s50;
                                                        }
                                                    }
                                                } else {
                                                    if (exec_lo != 0u) {
                                                        v7 = u(f(0x3e87b6feu) * f(v9));
                                                        v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                        v35 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                        v14 = s48;
                                                        v15 = s49;
                                                        v16 = s50;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(0x3e87b6feu) * f(v9));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                    v35 = u(1.0 + f(v5));
                                                    v14 = s48;
                                                    v15 = s49;
                                                    v16 = s50;
                                                }
                                            }
                                        } else {
                                            if (exec_lo != 0u) {
                                                v7 = u(f(0x3e87b6feu) * f(v9));
                                                v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                v5 = u(f(v5) * f(v5) + -f(v5));
                                                v35 = u(1.0 + f(v5));
                                                v14 = s48;
                                                v15 = s49;
                                                v16 = s50;
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v8 = u(1.0 - f(v7));
                                v14 = u(f(v9) * f(v7));
                                v15 = u(f(v6) * f(v7));
                                v16 = u(f(v5) * f(v7));
                                v35 = 0x3f800000u;
                                v14 = u(f(s48) * f(v8) + f(v14));
                                v15 = u(f(s49) * f(v8) + f(v15));
                                v16 = u(f(s50) * f(v8) + f(v16));
                            }
                        }
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v35 = u(1.0 - f(v7));
                v14 = u(f(v9) * f(v7));
                v15 = u(f(v6) * f(v7));
                v16 = u(f(v5) * f(v7));
                v22 = 0x0u;
                v21 = v4;
                v11 = 0x0u;
                v12 = 0x0u;
                v14 = u(f(s48) * f(v35) + f(v14));
                v15 = u(f(s49) * f(v35) + f(v15));
                v16 = u(f(s50) * f(v35) + f(v16));
                v35 = u(f(v7) * f(v7) + f(v35));
            }
        }
    } else {
        scc = int(s72) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            scc = int(s72) != int(0xeu) ? 1u : 0u;
            if (!(scc == 0u)) {
                scc = int(s72) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s72) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s72) != int(0x11u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            scc = int(s72) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s72) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v22 = 0x0u;
                                    }
                                    scc = int(s72) != int(0x14u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v21 = v4;
                                        v11 = 0x0u;
                                        v12 = 0x0u;
                                        v14 = s48;
                                        v15 = s49;
                                        v16 = s50;
                                        v35 = 0x3f800000u;
                                    }
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v13 = 0x0u;
                                        }
                                        s12 = exec_lo;
                                        s13 = 0u;
                                        s40 = exec_lo;
                                        s41 = 0u;
                                        exec_lo = s40;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v13) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = u(log2(abs(f(v5))));
                                            v5 = u(f(s28) * f(v5));
                                            v8 = u(log2(abs(f(v9))));
                                            v7 = u(exp2(f(v5)));
                                            v8 = u(f(s28) * f(v8));
                                            v9 = u(log2(abs(f(v6))));
                                            v5 = s76;
                                            v6 = u(f(0x3e87b6feu) * f(v7));
                                            v7 = u(exp2(f(v8)));
                                            v8 = u(f(s28) * f(v9));
                                            v5 = u(f(s67) * f(v5));
                                            v6 = u(f(v7) * f(0x3f2b9479u) + f(v6));
                                            v7 = u(exp2(f(v8)));
                                            v8 = u(f(s80) * f(v5));
                                            v5 = s66;
                                            v6 = u(f(v7) * f(0x3d834271u) + f(v6));
                                            v7 = u(f(v8) * f(v17));
                                            v5 = u(f(s52) + f(v5));
                                            v35 = u(f(v7) * f(v6));
                                            v6 = u(f(s54) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v35) < f(v6)) ? 1u
                                                : 0u;
                                            s42 = c_out;
                                            s43 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v35)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s84;
                                            v6 = s85;
                                            v7 = s86;
                                            v8 = s88;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s42 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s89;
                                            v10 = s90;
                                            v34 = 0x0u;
                                            v13 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s40;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v13) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v17 = s66;
                                                v17 = u(f(s53) + f(v17));
                                                v34 = u(f(s55) + f(v17));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v35) < f(v34))
                                                    ? 1u : 0u;
                                                s42 = c_out;
                                                s43 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v17) <=
                                                    f(v35)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v34 = 0x1u;
                                                v17 = 0x3f800000u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) & (s42 & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                vcc_lo = m_out;
                                                vcc_hi = 0u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u)
                                                    & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                vcc_lo = m_out;
                                                vcc_hi = 0u;
                                            }
                                            s67 = 0x3f800000u;
                                            {
                                                uint m_out = ((s40 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s40 = m_out;
                                                s41 = 0u;
                                            }
                                        }
                                        exec_lo = s40;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v13) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v13 = 0x3u * v34;
                                            }
                                            s16 = m0;
                                            s40 = exec_lo;
                                            s41 = 0u;
                                            s42 = exec_lo;
                                            s43 = 0u;
                                            bool again_39 = false;
                                            do {
                                                again_39 = false;
                                                s20 = v13;
                                                {
                                                    uint c_out = exec_lo != 0u && (s20 == v13)
                                                        ? 1u : 0u;
                                                    s44 = c_out;
                                                    s45 = 0u;
                                                    exec_lo = c_out;
                                                }
                                                m0 = s20;
                                                {
                                                    uint m_out = ((s42 & 1u) & (~(s44 & 1u) & 1u));
                                                    scc = m_out != 0u ? 1u : 0u;
                                                    s42 = m_out;
                                                    s43 = 0u;
                                                }
                                                if (exec_lo != 0u) {
                                                    switch (m0) {
                                                        case 0u: v14 = v5;
                                                        break;
                                                        case 1u: v14 = v6;
                                                        break;
                                                        case 2u: v14 = v7;
                                                        break;
                                                        case 3u: v14 = v8;
                                                        break;
                                                        case 4u: v14 = v9;
                                                        break;
                                                        case 5u: v14 = v10;
                                                        break;
                                                        case 6u: v14 = v11;
                                                        break;
                                                        case 7u: v14 = v12;
                                                        break;
                                                        case 8u: v14 = v13;
                                                        break;
                                                        case 9u: v14 = v14;
                                                        break;
                                                        case 10u: v14 = v15;
                                                        break;
                                                        case 11u: v14 = v16;
                                                        break;
                                                        case 12u: v14 = v17;
                                                        break;
                                                        case 13u: v14 = v18;
                                                        break;
                                                        case 14u: v14 = v19;
                                                        break;
                                                        case 15u: v14 = v20;
                                                        break;
                                                        case 16u: v14 = v21;
                                                        break;
                                                        case 17u: v14 = v22;
                                                        break;
                                                        case 18u: v14 = v23;
                                                        break;
                                                        case 19u: v14 = v24;
                                                        break;
                                                        case 20u: v14 = v25;
                                                        break;
                                                        case 21u: v14 = v26;
                                                        break;
                                                        case 22u: v14 = v27;
                                                        break;
                                                        case 23u: v14 = v28;
                                                        break;
                                                        case 24u: v14 = v29;
                                                        break;
                                                        case 25u: v14 = v30;
                                                        break;
                                                        case 26u: v14 = v31;
                                                        break;
                                                        case 27u: v14 = v32;
                                                        break;
                                                        case 28u: v14 = v33;
                                                        break;
                                                        case 29u: v14 = v34;
                                                        break;
                                                        case 30u: v14 = v35;
                                                        break;
                                                        case 31u: v14 = v36;
                                                        break;
                                                        case 32u: v14 = v37;
                                                        break;
                                                        case 33u: v14 = v38;
                                                        break;
                                                        case 34u: v14 = v39;
                                                        break;
                                                        case 35u: v14 = v40;
                                                        break;
                                                        case 36u: v14 = v41;
                                                        break;
                                                        default: v14 = 0u;
                                                        break;
                                                    }
                                                    switch (m0) {
                                                        case 0u: v15 = v6;
                                                        break;
                                                        case 1u: v15 = v7;
                                                        break;
                                                        case 2u: v15 = v8;
                                                        break;
                                                        case 3u: v15 = v9;
                                                        break;
                                                        case 4u: v15 = v10;
                                                        break;
                                                        case 5u: v15 = v11;
                                                        break;
                                                        case 6u: v15 = v12;
                                                        break;
                                                        case 7u: v15 = v13;
                                                        break;
                                                        case 8u: v15 = v14;
                                                        break;
                                                        case 9u: v15 = v15;
                                                        break;
                                                        case 10u: v15 = v16;
                                                        break;
                                                        case 11u: v15 = v17;
                                                        break;
                                                        case 12u: v15 = v18;
                                                        break;
                                                        case 13u: v15 = v19;
                                                        break;
                                                        case 14u: v15 = v20;
                                                        break;
                                                        case 15u: v15 = v21;
                                                        break;
                                                        case 16u: v15 = v22;
                                                        break;
                                                        case 17u: v15 = v23;
                                                        break;
                                                        case 18u: v15 = v24;
                                                        break;
                                                        case 19u: v15 = v25;
                                                        break;
                                                        case 20u: v15 = v26;
                                                        break;
                                                        case 21u: v15 = v27;
                                                        break;
                                                        case 22u: v15 = v28;
                                                        break;
                                                        case 23u: v15 = v29;
                                                        break;
                                                        case 24u: v15 = v30;
                                                        break;
                                                        case 25u: v15 = v31;
                                                        break;
                                                        case 26u: v15 = v32;
                                                        break;
                                                        case 27u: v15 = v33;
                                                        break;
                                                        case 28u: v15 = v34;
                                                        break;
                                                        case 29u: v15 = v35;
                                                        break;
                                                        case 30u: v15 = v36;
                                                        break;
                                                        case 31u: v15 = v37;
                                                        break;
                                                        case 32u: v15 = v38;
                                                        break;
                                                        case 33u: v15 = v39;
                                                        break;
                                                        case 34u: v15 = v40;
                                                        break;
                                                        case 35u: v15 = v41;
                                                        break;
                                                        default: v15 = 0u;
                                                        break;
                                                    }
                                                    switch (m0) {
                                                        case 0u: v16 = v7;
                                                        break;
                                                        case 1u: v16 = v8;
                                                        break;
                                                        case 2u: v16 = v9;
                                                        break;
                                                        case 3u: v16 = v10;
                                                        break;
                                                        case 4u: v16 = v11;
                                                        break;
                                                        case 5u: v16 = v12;
                                                        break;
                                                        case 6u: v16 = v13;
                                                        break;
                                                        case 7u: v16 = v14;
                                                        break;
                                                        case 8u: v16 = v15;
                                                        break;
                                                        case 9u: v16 = v16;
                                                        break;
                                                        case 10u: v16 = v17;
                                                        break;
                                                        case 11u: v16 = v18;
                                                        break;
                                                        case 12u: v16 = v19;
                                                        break;
                                                        case 13u: v16 = v20;
                                                        break;
                                                        case 14u: v16 = v21;
                                                        break;
                                                        case 15u: v16 = v22;
                                                        break;
                                                        case 16u: v16 = v23;
                                                        break;
                                                        case 17u: v16 = v24;
                                                        break;
                                                        case 18u: v16 = v25;
                                                        break;
                                                        case 19u: v16 = v26;
                                                        break;
                                                        case 20u: v16 = v27;
                                                        break;
                                                        case 21u: v16 = v28;
                                                        break;
                                                        case 22u: v16 = v29;
                                                        break;
                                                        case 23u: v16 = v30;
                                                        break;
                                                        case 24u: v16 = v31;
                                                        break;
                                                        case 25u: v16 = v32;
                                                        break;
                                                        case 26u: v16 = v33;
                                                        break;
                                                        case 27u: v16 = v34;
                                                        break;
                                                        case 28u: v16 = v35;
                                                        break;
                                                        case 29u: v16 = v36;
                                                        break;
                                                        case 30u: v16 = v37;
                                                        break;
                                                        case 31u: v16 = v38;
                                                        break;
                                                        case 32u: v16 = v39;
                                                        break;
                                                        case 33u: v16 = v40;
                                                        break;
                                                        case 34u: v16 = v41;
                                                        break;
                                                        default: v16 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s42;
                                                if (scc != 0u) { pc = 39; again_39 = true; }
                                            } while (again_39);
                                            exec_lo = s40;
                                            if (exec_lo != 0u) {
                                                v17 = 0x3f800000u;
                                            }
                                            s67 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v13 = 0x3u;
                                            }
                                            m0 = s16;
                                        }
                                        exec_lo = s12;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s76) * f(v31) + f(v28));
                                        v6 = u(f(s76) * f(v30) + f(v29));
                                        v7 = u(f(s80) * f(v17));
                                        v17 = 0x3f800000u;
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map0, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v22 = 0x0u;
                                        v21 = v4;
                                        v11 = 0x0u;
                                        v12 = 0x0u;
                                        v14 = s48;
                                        v15 = s49;
                                        v16 = s50;
                                        v35 = 0x3f800000u;
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (f(v7) <= f(v5)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    {
                                        uint s_in = (vcc_lo & 1u);
                                        uint s_old = exec_lo;
                                        exec_lo = (s_in & exec_lo);
                                        scc = exec_lo != 0u ? 1u : 0u;
                                        vcc_lo = s_old;
                                        vcc_hi = 0u;
                                    }
                                    {
                                        uint m_out = ((s64 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        s64 = m_out;
                                        s65 = 0u;
                                    }
                                    if (scc == 0u) {
                                        exec_lo = 0u;
                                        if (exec_lo == 0u) discard;
                                        pfx_frag_depth = 1.0 - 0.0;
                                        return;
                                    }
                                    exec_lo = vcc_lo;
                                }
                            } else {
                                if (exec_lo != 0u) {
                                    v5 = u(log2(abs(f(v5))));
                                    v6 = u(log2(abs(f(v9))));
                                    v5 = u(f(s28) * f(v5));
                                    v6 = u(f(s28) * f(v6));
                                    v5 = u(exp2(f(v5)));
                                    v6 = u(exp2(f(v6)));
                                    v5 = u(f(s76) * f(v5));
                                    v6 = u(f(s76) * f(v6));
                                    v32 = u(2.0 * f(v5) + f(v32));
                                    v33 = u(2.0 * f(v6) + f(v33));
                                    v32 = u(-1.0 + f(v32));
                                    v33 = u(-1.0 + f(v33));
                                    v22 = 0x0u;
                                    v21 = v4;
                                    v11 = 0x0u;
                                    v12 = 0x0u;
                                    v14 = s48;
                                    v15 = s49;
                                    v16 = s50;
                                    v35 = 0x3f800000u;
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v5 = u(log2(abs(f(v5))));
                                v5 = u(f(s28) * f(v5));
                                v5 = u(exp2(f(v5)));
                                v22 = u(f(s76) * f(v5));
                                v21 = v4;
                                v11 = 0x0u;
                                v12 = 0x0u;
                                v14 = s48;
                                v15 = s49;
                                v16 = s50;
                                v35 = 0x3f800000u;
                            }
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v8 = u(2.0 * f(v5) + -1.0);
                            v10 = u(f(v8) * f(v8));
                            v7 = u(2.0 * f(v9) + -1.0);
                            v5 = u(2.0 * f(v6) + -1.0);
                            v10 = u(f(v7) * f(v7) + f(v10));
                            v10 = u(f(v5) * f(v5) + f(v10));
                            v6 = u(1.0 / sqrt(f(v10)));
                            v6 = u(f(s76) * f(v6));
                            v11 = u(f(v19) * f(v25));
                            v10 = u(f(v18) * f(v23));
                            v8 = u(f(v6) * f(v8));
                            v11 = u(f(v24) * -f(v18) + f(v11));
                            v10 = u(f(v25) * -f(v20) + f(v10));
                            v9 = u(f(v23) * f(v8));
                            v7 = u(f(v6) * f(v7));
                            v11 = u(f(v26) * f(v11));
                            v8 = u(f(v24) * f(v8));
                            v10 = u(f(v26) * f(v10));
                            v5 = u(f(v6) * f(v5));
                            v9 = u(f(v7) * f(v11) + f(v9));
                            v8 = u(f(v7) * f(v10) + f(v8));
                            v9 = u(f(v5) * f(v20) + f(v9));
                            v8 = u(f(v5) * f(v19) + f(v8));
                            v6 = u(f(s36) * f(v9) + f(v2));
                            v7 = u(f(s36) * -f(v8) + f(v3));
                            v5 = u(f(s70) * f(v6));
                            v6 = u(f(s71) * f(v7));
                            {
                                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v14 = u(t_out.x);
                                v15 = u(t_out.y);
                                v16 = u(t_out.z);
                            }
                            v22 = 0x0u;
                            v21 = v4;
                            v11 = 0x0u;
                            v12 = 0x0u;
                            v35 = 0x3f800000u;
                        }
                    }
                } else {
                    if (exec_lo != 0u) {
                        v10 = u(2.0 * f(v5) + -1.0);
                        v8 = u(f(v10) * f(v10));
                        v5 = u(2.0 * f(v9) + -1.0);
                        v7 = u(2.0 * f(v6) + -1.0);
                        v8 = u(f(v5) * f(v5) + f(v8));
                        v8 = u(f(v7) * f(v7) + f(v8));
                        v6 = u(1.0 / sqrt(f(v8)));
                        v8 = u(f(s76) * f(v6));
                        v11 = u(f(v19) * f(v25));
                        v6 = u(f(v8) * f(v10));
                        v13 = u(f(v18) * f(v23));
                        v11 = u(f(v24) * -f(v18) + f(v11));
                        v10 = u(f(v23) * f(v6));
                        v5 = u(f(v8) * f(v5));
                        v12 = u(f(v27) * f(v11));
                        v9 = u(f(v20) * f(v24));
                        v13 = u(f(v25) * -f(v20) + f(v13));
                        v14 = u(f(v12) * f(v5) + f(v10));
                        v7 = u(f(v8) * f(v7));
                        v8 = u(f(v24) * f(v6));
                        v11 = u(f(v27) * f(v13));
                        v9 = u(f(v23) * -f(v19) + f(v9));
                        v6 = u(f(v25) * f(v6));
                        v12 = u(f(v27) * f(v9));
                        v14 = u(f(v7) * f(v20) + f(v14));
                        v8 = u(f(v5) * f(v11) + f(v8));
                        v9 = u(f(v14) * f(v14));
                        v8 = u(f(v7) * f(v19) + f(v8));
                        v6 = u(f(v5) * f(v12) + f(v6));
                        v5 = u(f(v8) * f(v8) + f(v9));
                        v6 = u(f(v7) * f(v18) + f(v6));
                        v5 = u(f(v6) * f(v6) + f(v5));
                        v7 = u(1.0 / sqrt(f(v5)));
                        v20 = u(f(v7) * f(v14));
                        v19 = u(f(v7) * f(v8));
                        v18 = u(f(v7) * f(v6));
                        v22 = 0x0u;
                        v21 = v4;
                        v11 = 0x0u;
                        v12 = 0x0u;
                        v14 = s48;
                        v15 = s49;
                        v16 = s50;
                        v35 = 0x3f800000u;
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v5 = u(log2(abs(f(v5))));
                    v6 = u(log2(abs(f(v9))));
                    v5 = u(f(s28) * f(v5));
                    v6 = u(f(s28) * f(v6));
                    v5 = u(exp2(f(v5)));
                    v6 = u(exp2(f(v6)));
                    v5 = u(f(s76) * f(v5));
                    v6 = u(f(s76) * f(v6));
                    v5 = u(2.0 * f(v5) + f(v32));
                    v6 = u(2.0 * f(v6) + f(v33));
                    v11 = u(-1.0 + f(v5));
                    v12 = u(-1.0 + f(v6));
                    v22 = 0x0u;
                    v21 = v4;
                    v14 = s48;
                    v15 = s49;
                    v16 = s50;
                    v35 = 0x3f800000u;
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s28) * f(v5));
                v6 = s91;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s76) * f(v6));
                v21 = u(f(s91) + f(v4));
                v22 = 0x0u;
                v11 = 0x0u;
                v12 = 0x0u;
                v14 = s48;
                v15 = s49;
                v16 = s50;
                v35 = 0x3f800000u;
                v21 = u(f(v5) * f(v6) + f(v21));
            }
        }
    }
    if (exec_lo != 0u) {
        v6 = u(f(v12) + f(v33));
    }
    s56 = PfxWord(pixel_constants, uint(24));
    s57 = PfxWord(pixel_constants, uint(25));
    s58 = PfxWord(pixel_constants, uint(26));
    s59 = PfxWord(pixel_constants, uint(27));
    if (exec_lo != 0u) {
        v5 = u(f(v11) + f(v32));
    }
    {
        uint r_out = s51 & 0x20000000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    scc = int(vcc_lo) != int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v8 = s57;
        v7 = s56;
        v8 = u(f(s59) * f(v6) + f(v8));
        v6 = (v8 ^ 0x80000000u);
        v5 = u(f(s58) * f(v5) + f(v7));
        {
            float4 t_out = PfxSampleLod(color_map1, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
            v5 = u(t_out.x);
            v6 = u(t_out.y);
            v7 = u(t_out.z);
            v8 = u(t_out.w);
        }
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    scc = int(0x0u) < int(s73) ? 1u : 0u;
    s12 = scc != 0u ? (exec_lo & 1u) : 0u;
    s13 = 0u;
    scc = int(s73) < int(0xdu) ? 1u : 0u;
    if (exec_lo != 0u) {
        v9 = (vcc_lo & 1u) != 0u ? v5 : v6;
        v6 = (vcc_lo & 1u) != 0u ? v5 : v7;
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    {
        uint m_out = ((s12 & 1u) & (vcc_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (!((vcc_lo & 1u) == 0u)) {
        if (exec_lo != 0u) {
            v5 = u(log2(abs(f(v5))));
            v7 = u(log2(abs(f(v9))));
            v6 = u(log2(abs(f(v6))));
            v5 = u(f(s29) * f(v5));
            v7 = u(f(s29) * f(v7));
            v6 = u(f(s29) * f(v6));
            v5 = u(exp2(f(v5)));
            v7 = u(exp2(f(v7)));
            v10 = u(exp2(f(v6)));
        }
        scc = int(s73) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s77) * f(v5));
            v6 = u(f(s77) * f(v7));
            v5 = u(f(s77) * f(v10));
            v7 = u(f(s81) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v14) + f(v9));
                v10 = u(f(v15) + f(v6));
                v38 = u(f(v16) + f(v5));
            }
            scc = int(s73) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v11 = v8;
                v12 = v10;
                v13 = v38;
                v34 = u(f(v35) + f(v7));
                v36 = 0x0u;
                v37 = 0x0u;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v39 = u(f(v14) * f(v9));
                    v40 = u(f(v15) * f(v6));
                    v41 = u(f(v16) * f(v5));
                }
                scc = int(s73) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v11 = v39;
                    v12 = v40;
                    v13 = v41;
                    v34 = u(f(v35) * f(v7));
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v11 = v9;
                    }
                    scc = int(s73) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v12 = v6;
                        v13 = v5;
                        v34 = v7;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s73) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v11 = v8;
                            }
                            scc = int(s73) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v12 = v10;
                                v13 = v38;
                                v34 = v35;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v11 = v39;
                                }
                                scc = int(s73) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v12 = v40;
                                    v13 = v41;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v11 = v9;
                                    }
                                    scc = int(s73) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v12 = v6;
                                        v13 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s73) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s73) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s73) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v11 = 0x3f800000u;
                                                    }
                                                    scc = int(s73) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v12 = 0x3f800000u;
                                                        v13 = 0x3f800000u;
                                                        v34 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v34 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                            v11 = v14;
                                                            v12 = v15;
                                                            v13 = v16;
                                                        }
                                                    }
                                                } else {
                                                    if (exec_lo != 0u) {
                                                        v7 = u(f(0x3e87b6feu) * f(v9));
                                                        v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                        v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                        v34 = u(f(v35) * f(v5));
                                                        v11 = v14;
                                                        v12 = v15;
                                                        v13 = v16;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(v9) * f(0x3e87b6feu) + f(v35));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v34 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                    v11 = v14;
                                                    v12 = v15;
                                                    v13 = v16;
                                                }
                                            }
                                        } else {
                                            if (exec_lo != 0u) {
                                                v7 = u(f(0x3e87b6feu) * f(v9));
                                                v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                v34 = u(f(v5) * f(v5) + f(v35));
                                                v11 = v14;
                                                v12 = v15;
                                                v13 = v16;
                                                v34 = u(f(v5) * -f(v35) + f(v34));
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v8 = u(1.0 - f(v7));
                                v11 = u(f(v9) * f(v7));
                                v12 = u(f(v6) * f(v7));
                                v13 = u(f(v5) * f(v7));
                                v34 = v35;
                                v11 = u(f(v14) * f(v8) + f(v11));
                                v12 = u(f(v15) * f(v8) + f(v12));
                                v13 = u(f(v16) * f(v8) + f(v13));
                            }
                        }
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v8 = u(1.0 - f(v7));
                v11 = u(f(v9) * f(v7));
                v12 = u(f(v6) * f(v7));
                v13 = u(f(v5) * f(v7));
                v34 = u(f(v7) * f(v7));
                v36 = 0x0u;
                v37 = 0x0u;
                v11 = u(f(v14) * f(v8) + f(v11));
                v12 = u(f(v15) * f(v8) + f(v12));
                v13 = u(f(v16) * f(v8) + f(v13));
                v34 = u(f(v35) * f(v8) + f(v34));
            }
        }
    } else {
        scc = int(s73) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            scc = int(s73) != int(0xeu) ? 1u : 0u;
            if (!(scc == 0u)) {
                scc = int(s73) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s73) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s73) != int(0x11u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            scc = int(s73) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s73) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v36 = 0x0u;
                                    }
                                    scc = int(s73) != int(0x14u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v37 = 0x0u;
                                        v11 = v14;
                                        v12 = v15;
                                        v13 = v16;
                                        v34 = v35;
                                    }
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v38 = 0x0u;
                                        }
                                        s12 = exec_lo;
                                        s13 = 0u;
                                        s16 = exec_lo;
                                        s17 = 0u;
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v38) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = u(log2(abs(f(v5))));
                                            v7 = u(f(s29) * f(v5));
                                            v8 = u(log2(abs(f(v9))));
                                            v5 = s81;
                                            v7 = u(exp2(f(v7)));
                                            v8 = u(f(s29) * f(v8));
                                            v6 = u(log2(abs(f(v6))));
                                            v5 = u(f(s77) * f(v5));
                                            v7 = u(f(0x3e87b6feu) * f(v7));
                                            v8 = u(exp2(f(v8)));
                                            v6 = u(f(s29) * f(v6));
                                            v5 = u(f(v5) * f(v35));
                                            v7 = u(f(v8) * f(0x3f2b9479u) + f(v7));
                                            v6 = u(exp2(f(v6)));
                                            v8 = u(f(s67) * f(v5));
                                            v5 = s66;
                                            v6 = u(f(v6) * f(0x3d834271u) + f(v7));
                                            v7 = u(f(v8) * f(v17));
                                            v5 = u(f(s52) + f(v5));
                                            v34 = u(f(v7) * f(v6));
                                            v6 = u(f(s54) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v34) < f(v6)) ? 1u
                                                : 0u;
                                            s20 = c_out;
                                            s21 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v34)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s84;
                                            v6 = s85;
                                            v7 = s86;
                                            v8 = s88;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s20 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s89;
                                            v10 = s90;
                                            v14 = 0x0u;
                                            v38 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v38) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = s66;
                                                v14 = u(f(s53) + f(v14));
                                                v15 = u(f(s55) + f(v14));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v34) < f(v15))
                                                    ? 1u : 0u;
                                                s20 = c_out;
                                                s21 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v14) <=
                                                    f(v34)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v14 = 0x1u;
                                                v17 = 0x3f800000u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) & (s20 & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                vcc_lo = m_out;
                                                vcc_hi = 0u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u)
                                                    & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                vcc_lo = m_out;
                                                vcc_hi = 0u;
                                            }
                                            s67 = 0x3f800000u;
                                            {
                                                uint m_out = ((s16 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s16 = m_out;
                                                s17 = 0u;
                                            }
                                        }
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v38) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = 0x3u * v14;
                                            }
                                            s28 = m0;
                                            s16 = exec_lo;
                                            s17 = 0u;
                                            s20 = exec_lo;
                                            s21 = 0u;
                                            bool again_94 = false;
                                            do {
                                                again_94 = false;
                                                s29 = v14;
                                                {
                                                    uint c_out = exec_lo != 0u && (s29 == v14)
                                                        ? 1u : 0u;
                                                    s24 = c_out;
                                                    s25 = 0u;
                                                    exec_lo = c_out;
                                                }
                                                m0 = s29;
                                                {
                                                    uint m_out = ((s20 & 1u) & (~(s24 & 1u) & 1u));
                                                    scc = m_out != 0u ? 1u : 0u;
                                                    s20 = m_out;
                                                    s21 = 0u;
                                                }
                                                if (exec_lo != 0u) {
                                                    switch (m0) {
                                                        case 0u: v11 = v5;
                                                        break;
                                                        case 1u: v11 = v6;
                                                        break;
                                                        case 2u: v11 = v7;
                                                        break;
                                                        case 3u: v11 = v8;
                                                        break;
                                                        case 4u: v11 = v9;
                                                        break;
                                                        case 5u: v11 = v10;
                                                        break;
                                                        case 6u: v11 = v11;
                                                        break;
                                                        case 7u: v11 = v12;
                                                        break;
                                                        case 8u: v11 = v13;
                                                        break;
                                                        case 9u: v11 = v14;
                                                        break;
                                                        case 10u: v11 = v15;
                                                        break;
                                                        case 11u: v11 = v16;
                                                        break;
                                                        case 12u: v11 = v17;
                                                        break;
                                                        case 13u: v11 = v18;
                                                        break;
                                                        case 14u: v11 = v19;
                                                        break;
                                                        case 15u: v11 = v20;
                                                        break;
                                                        case 16u: v11 = v21;
                                                        break;
                                                        case 17u: v11 = v22;
                                                        break;
                                                        case 18u: v11 = v23;
                                                        break;
                                                        case 19u: v11 = v24;
                                                        break;
                                                        case 20u: v11 = v25;
                                                        break;
                                                        case 21u: v11 = v26;
                                                        break;
                                                        case 22u: v11 = v27;
                                                        break;
                                                        case 23u: v11 = v28;
                                                        break;
                                                        case 24u: v11 = v29;
                                                        break;
                                                        case 25u: v11 = v30;
                                                        break;
                                                        case 26u: v11 = v31;
                                                        break;
                                                        case 27u: v11 = v32;
                                                        break;
                                                        case 28u: v11 = v33;
                                                        break;
                                                        case 29u: v11 = v34;
                                                        break;
                                                        case 30u: v11 = v35;
                                                        break;
                                                        case 31u: v11 = v36;
                                                        break;
                                                        case 32u: v11 = v37;
                                                        break;
                                                        case 33u: v11 = v38;
                                                        break;
                                                        case 34u: v11 = v39;
                                                        break;
                                                        case 35u: v11 = v40;
                                                        break;
                                                        case 36u: v11 = v41;
                                                        break;
                                                        default: v11 = 0u;
                                                        break;
                                                    }
                                                    switch (m0) {
                                                        case 0u: v12 = v6;
                                                        break;
                                                        case 1u: v12 = v7;
                                                        break;
                                                        case 2u: v12 = v8;
                                                        break;
                                                        case 3u: v12 = v9;
                                                        break;
                                                        case 4u: v12 = v10;
                                                        break;
                                                        case 5u: v12 = v11;
                                                        break;
                                                        case 6u: v12 = v12;
                                                        break;
                                                        case 7u: v12 = v13;
                                                        break;
                                                        case 8u: v12 = v14;
                                                        break;
                                                        case 9u: v12 = v15;
                                                        break;
                                                        case 10u: v12 = v16;
                                                        break;
                                                        case 11u: v12 = v17;
                                                        break;
                                                        case 12u: v12 = v18;
                                                        break;
                                                        case 13u: v12 = v19;
                                                        break;
                                                        case 14u: v12 = v20;
                                                        break;
                                                        case 15u: v12 = v21;
                                                        break;
                                                        case 16u: v12 = v22;
                                                        break;
                                                        case 17u: v12 = v23;
                                                        break;
                                                        case 18u: v12 = v24;
                                                        break;
                                                        case 19u: v12 = v25;
                                                        break;
                                                        case 20u: v12 = v26;
                                                        break;
                                                        case 21u: v12 = v27;
                                                        break;
                                                        case 22u: v12 = v28;
                                                        break;
                                                        case 23u: v12 = v29;
                                                        break;
                                                        case 24u: v12 = v30;
                                                        break;
                                                        case 25u: v12 = v31;
                                                        break;
                                                        case 26u: v12 = v32;
                                                        break;
                                                        case 27u: v12 = v33;
                                                        break;
                                                        case 28u: v12 = v34;
                                                        break;
                                                        case 29u: v12 = v35;
                                                        break;
                                                        case 30u: v12 = v36;
                                                        break;
                                                        case 31u: v12 = v37;
                                                        break;
                                                        case 32u: v12 = v38;
                                                        break;
                                                        case 33u: v12 = v39;
                                                        break;
                                                        case 34u: v12 = v40;
                                                        break;
                                                        case 35u: v12 = v41;
                                                        break;
                                                        default: v12 = 0u;
                                                        break;
                                                    }
                                                    switch (m0) {
                                                        case 0u: v13 = v7;
                                                        break;
                                                        case 1u: v13 = v8;
                                                        break;
                                                        case 2u: v13 = v9;
                                                        break;
                                                        case 3u: v13 = v10;
                                                        break;
                                                        case 4u: v13 = v11;
                                                        break;
                                                        case 5u: v13 = v12;
                                                        break;
                                                        case 6u: v13 = v13;
                                                        break;
                                                        case 7u: v13 = v14;
                                                        break;
                                                        case 8u: v13 = v15;
                                                        break;
                                                        case 9u: v13 = v16;
                                                        break;
                                                        case 10u: v13 = v17;
                                                        break;
                                                        case 11u: v13 = v18;
                                                        break;
                                                        case 12u: v13 = v19;
                                                        break;
                                                        case 13u: v13 = v20;
                                                        break;
                                                        case 14u: v13 = v21;
                                                        break;
                                                        case 15u: v13 = v22;
                                                        break;
                                                        case 16u: v13 = v23;
                                                        break;
                                                        case 17u: v13 = v24;
                                                        break;
                                                        case 18u: v13 = v25;
                                                        break;
                                                        case 19u: v13 = v26;
                                                        break;
                                                        case 20u: v13 = v27;
                                                        break;
                                                        case 21u: v13 = v28;
                                                        break;
                                                        case 22u: v13 = v29;
                                                        break;
                                                        case 23u: v13 = v30;
                                                        break;
                                                        case 24u: v13 = v31;
                                                        break;
                                                        case 25u: v13 = v32;
                                                        break;
                                                        case 26u: v13 = v33;
                                                        break;
                                                        case 27u: v13 = v34;
                                                        break;
                                                        case 28u: v13 = v35;
                                                        break;
                                                        case 29u: v13 = v36;
                                                        break;
                                                        case 30u: v13 = v37;
                                                        break;
                                                        case 31u: v13 = v38;
                                                        break;
                                                        case 32u: v13 = v39;
                                                        break;
                                                        case 33u: v13 = v40;
                                                        break;
                                                        case 34u: v13 = v41;
                                                        break;
                                                        default: v13 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s20;
                                                if (scc != 0u) { pc = 94; again_94 = true; }
                                            } while (again_94);
                                            exec_lo = s16;
                                            if (exec_lo != 0u) {
                                                v17 = 0x3f800000u;
                                            }
                                            s67 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v38 = 0x3u;
                                            }
                                            m0 = s28;
                                        }
                                        exec_lo = s12;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s77) * f(v31) + f(v28));
                                        v6 = u(f(s77) * f(v30) + f(v29));
                                        v7 = u(f(s81) * f(v35));
                                        v36 = 0x0u;
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map1, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(v7) * f(v17));
                                        v17 = 0x3f800000u;
                                        v37 = 0x0u;
                                        v11 = v14;
                                        v12 = v15;
                                        v13 = v16;
                                        v34 = v35;
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (f(v6) <= f(v5)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    {
                                        uint s_in = (vcc_lo & 1u);
                                        uint s_old = exec_lo;
                                        exec_lo = (s_in & exec_lo);
                                        scc = exec_lo != 0u ? 1u : 0u;
                                        vcc_lo = s_old;
                                        vcc_hi = 0u;
                                    }
                                    {
                                        uint m_out = ((s64 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        s64 = m_out;
                                        s65 = 0u;
                                    }
                                    if (scc == 0u) {
                                        exec_lo = 0u;
                                        if (exec_lo == 0u) discard;
                                        pfx_frag_depth = 1.0 - 0.0;
                                        return;
                                    }
                                    exec_lo = vcc_lo;
                                }
                            } else {
                                if (exec_lo != 0u) {
                                    v5 = u(log2(abs(f(v5))));
                                    v6 = u(log2(abs(f(v9))));
                                    v5 = u(f(s29) * f(v5));
                                    v6 = u(f(s29) * f(v6));
                                    v5 = u(exp2(f(v5)));
                                    v6 = u(exp2(f(v6)));
                                    v5 = u(f(s77) * f(v5));
                                    v6 = u(f(s77) * f(v6));
                                    v32 = u(2.0 * f(v5) + f(v32));
                                    v33 = u(2.0 * f(v6) + f(v33));
                                    v32 = u(-1.0 + f(v32));
                                    v33 = u(-1.0 + f(v33));
                                    v36 = 0x0u;
                                    v37 = 0x0u;
                                    v11 = v14;
                                    v12 = v15;
                                    v13 = v16;
                                    v34 = v35;
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v5 = u(log2(abs(f(v5))));
                                v5 = u(f(s29) * f(v5));
                                v5 = u(exp2(f(v5)));
                                v22 = u(f(s77) * f(v5));
                                v36 = 0x0u;
                                v37 = 0x0u;
                                v11 = v14;
                                v12 = v15;
                                v13 = v16;
                                v34 = v35;
                            }
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v8 = u(2.0 * f(v5) + -1.0);
                            v10 = u(f(v8) * f(v8));
                            v7 = u(2.0 * f(v9) + -1.0);
                            v5 = u(2.0 * f(v6) + -1.0);
                            v10 = u(f(v7) * f(v7) + f(v10));
                            v10 = u(f(v5) * f(v5) + f(v10));
                            v6 = u(1.0 / sqrt(f(v10)));
                            v6 = u(f(s77) * f(v6));
                            v11 = u(f(v19) * f(v25));
                            v10 = u(f(v18) * f(v23));
                            v8 = u(f(v6) * f(v8));
                            v11 = u(f(v24) * -f(v18) + f(v11));
                            v10 = u(f(v25) * -f(v20) + f(v10));
                            v9 = u(f(v23) * f(v8));
                            v7 = u(f(v6) * f(v7));
                            v11 = u(f(v26) * f(v11));
                            v8 = u(f(v24) * f(v8));
                            v10 = u(f(v26) * f(v10));
                            v5 = u(f(v6) * f(v5));
                            v9 = u(f(v7) * f(v11) + f(v9));
                            v8 = u(f(v7) * f(v10) + f(v8));
                            v9 = u(f(v5) * f(v20) + f(v9));
                            v8 = u(f(v5) * f(v19) + f(v8));
                            v6 = u(f(s36) * f(v9) + f(v2));
                            v7 = u(f(s36) * -f(v8) + f(v3));
                            v5 = u(f(s70) * f(v6));
                            v6 = u(f(s71) * f(v7));
                            {
                                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v11 = u(t_out.x);
                                v12 = u(t_out.y);
                                v13 = u(t_out.z);
                            }
                            v36 = 0x0u;
                            v37 = 0x0u;
                            v34 = 0x3f800000u;
                        }
                    }
                } else {
                    if (exec_lo != 0u) {
                        v10 = u(2.0 * f(v5) + -1.0);
                        v8 = u(f(v10) * f(v10));
                        v5 = u(2.0 * f(v9) + -1.0);
                        v7 = u(2.0 * f(v6) + -1.0);
                        v8 = u(f(v5) * f(v5) + f(v8));
                        v8 = u(f(v7) * f(v7) + f(v8));
                        v6 = u(1.0 / sqrt(f(v8)));
                        v8 = u(f(s77) * f(v6));
                        v11 = u(f(v19) * f(v25));
                        v6 = u(f(v8) * f(v10));
                        v13 = u(f(v18) * f(v23));
                        v11 = u(f(v24) * -f(v18) + f(v11));
                        v10 = u(f(v23) * f(v6));
                        v5 = u(f(v8) * f(v5));
                        v12 = u(f(v27) * f(v11));
                        v9 = u(f(v20) * f(v24));
                        v13 = u(f(v25) * -f(v20) + f(v13));
                        v34 = u(f(v12) * f(v5) + f(v10));
                        v7 = u(f(v8) * f(v7));
                        v8 = u(f(v24) * f(v6));
                        v11 = u(f(v27) * f(v13));
                        v9 = u(f(v23) * -f(v19) + f(v9));
                        v6 = u(f(v25) * f(v6));
                        v12 = u(f(v27) * f(v9));
                        v34 = u(f(v7) * f(v20) + f(v34));
                        v8 = u(f(v5) * f(v11) + f(v8));
                        v9 = u(f(v34) * f(v34));
                        v8 = u(f(v7) * f(v19) + f(v8));
                        v6 = u(f(v5) * f(v12) + f(v6));
                        v5 = u(f(v8) * f(v8) + f(v9));
                        v6 = u(f(v7) * f(v18) + f(v6));
                        v5 = u(f(v6) * f(v6) + f(v5));
                        v7 = u(1.0 / sqrt(f(v5)));
                        v20 = u(f(v7) * f(v34));
                        v19 = u(f(v7) * f(v8));
                        v18 = u(f(v7) * f(v6));
                        v36 = 0x0u;
                        v37 = 0x0u;
                        v11 = v14;
                        v12 = v15;
                        v13 = v16;
                        v34 = v35;
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v5 = u(log2(abs(f(v5))));
                    v6 = u(log2(abs(f(v9))));
                    v5 = u(f(s29) * f(v5));
                    v6 = u(f(s29) * f(v6));
                    v5 = u(exp2(f(v5)));
                    v6 = u(exp2(f(v6)));
                    v5 = u(f(s77) * f(v5));
                    v6 = u(f(s77) * f(v6));
                    v5 = u(2.0 * f(v5) + f(v32));
                    v6 = u(2.0 * f(v6) + f(v33));
                    v36 = u(-1.0 + f(v5));
                    v37 = u(-1.0 + f(v6));
                    v11 = v14;
                    v12 = v15;
                    v13 = v16;
                    v34 = v35;
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s29) * f(v5));
                v6 = s91;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s77) * f(v6));
                v21 = u(f(s91) + f(v21));
                v36 = 0x0u;
                v37 = 0x0u;
                v11 = v14;
                v12 = v15;
                v13 = v16;
                v34 = v35;
                v21 = u(f(v5) * f(v6) + f(v21));
            }
        }
    }
    if (exec_lo != 0u) {
        v6 = u(f(v37) + f(v33));
    }
    s56 = PfxWord(pixel_constants, uint(28));
    s57 = PfxWord(pixel_constants, uint(29));
    s58 = PfxWord(pixel_constants, uint(30));
    s59 = PfxWord(pixel_constants, uint(31));
    if (exec_lo != 0u) {
        v5 = u(f(v36) + f(v32));
    }
    {
        uint r_out = s51 & 0x40000000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    scc = int(vcc_lo) != int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v8 = s57;
        v7 = s56;
        v8 = u(f(s59) * f(v6) + f(v8));
        v6 = (v8 ^ 0x80000000u);
        v5 = u(f(s58) * f(v5) + f(v7));
        {
            float4 t_out = PfxSampleLod(color_map2, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
            v5 = u(t_out.x);
            v6 = u(t_out.y);
            v7 = u(t_out.z);
            v8 = u(t_out.w);
        }
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    scc = int(0x0u) < int(s74) ? 1u : 0u;
    s12 = scc != 0u ? (exec_lo & 1u) : 0u;
    s13 = 0u;
    scc = int(s74) < int(0xdu) ? 1u : 0u;
    if (exec_lo != 0u) {
        v9 = (vcc_lo & 1u) != 0u ? v5 : v6;
        v6 = (vcc_lo & 1u) != 0u ? v5 : v7;
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    {
        uint m_out = ((s12 & 1u) & (vcc_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (!((vcc_lo & 1u) == 0u)) {
        if (exec_lo != 0u) {
            v5 = u(log2(abs(f(v5))));
            v7 = u(log2(abs(f(v9))));
            v6 = u(log2(abs(f(v6))));
            v5 = u(f(s30) * f(v5));
            v7 = u(f(s30) * f(v7));
            v6 = u(f(s30) * f(v6));
            v5 = u(exp2(f(v5)));
            v7 = u(exp2(f(v7)));
            v10 = u(exp2(f(v6)));
        }
        scc = int(s74) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s78) * f(v5));
            v6 = u(f(s78) * f(v7));
            v5 = u(f(s78) * f(v10));
            v7 = u(f(s82) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v11) + f(v9));
                v10 = u(f(v12) + f(v6));
                v38 = u(f(v13) + f(v5));
            }
            scc = int(s74) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v14 = v8;
                v15 = v10;
                v16 = v38;
                v35 = u(f(v34) + f(v7));
                v36 = 0x0u;
                v37 = 0x0u;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v39 = u(f(v11) * f(v9));
                    v40 = u(f(v12) * f(v6));
                    v41 = u(f(v13) * f(v5));
                }
                scc = int(s74) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v14 = v39;
                    v15 = v40;
                    v16 = v41;
                    v35 = u(f(v34) * f(v7));
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v14 = v9;
                    }
                    scc = int(s74) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v15 = v6;
                        v16 = v5;
                        v35 = v7;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s74) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v14 = v8;
                            }
                            scc = int(s74) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v15 = v10;
                                v16 = v38;
                                v35 = v34;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v14 = v39;
                                }
                                scc = int(s74) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v15 = v40;
                                    v16 = v41;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v14 = v9;
                                    }
                                    scc = int(s74) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v15 = v6;
                                        v16 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s74) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s74) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s74) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v14 = 0x3f800000u;
                                                    }
                                                    scc = int(s74) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v15 = 0x3f800000u;
                                                        v16 = 0x3f800000u;
                                                        v35 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v35 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                            v14 = v11;
                                                            v15 = v12;
                                                            v16 = v13;
                                                        }
                                                    }
                                                } else {
                                                    if (exec_lo != 0u) {
                                                        v7 = u(f(0x3e87b6feu) * f(v9));
                                                        v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                        v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                        v35 = u(f(v34) * f(v5));
                                                        v14 = v11;
                                                        v15 = v12;
                                                        v16 = v13;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(v9) * f(0x3e87b6feu) + f(v34));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v35 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                    v14 = v11;
                                                    v15 = v12;
                                                    v16 = v13;
                                                }
                                            }
                                        } else {
                                            if (exec_lo != 0u) {
                                                v7 = u(f(0x3e87b6feu) * f(v9));
                                                v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                v35 = u(f(v5) * f(v5) + f(v34));
                                                v14 = v11;
                                                v15 = v12;
                                                v16 = v13;
                                                v35 = u(f(v5) * -f(v34) + f(v35));
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v8 = u(1.0 - f(v7));
                                v14 = u(f(v9) * f(v7));
                                v15 = u(f(v6) * f(v7));
                                v16 = u(f(v5) * f(v7));
                                v35 = v34;
                                v14 = u(f(v11) * f(v8) + f(v14));
                                v15 = u(f(v12) * f(v8) + f(v15));
                                v16 = u(f(v13) * f(v8) + f(v16));
                            }
                        }
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v8 = u(1.0 - f(v7));
                v14 = u(f(v9) * f(v7));
                v15 = u(f(v6) * f(v7));
                v16 = u(f(v5) * f(v7));
                v35 = u(f(v7) * f(v7));
                v36 = 0x0u;
                v37 = 0x0u;
                v14 = u(f(v11) * f(v8) + f(v14));
                v15 = u(f(v12) * f(v8) + f(v15));
                v16 = u(f(v13) * f(v8) + f(v16));
                v35 = u(f(v34) * f(v8) + f(v35));
            }
        }
    } else {
        scc = int(s74) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            scc = int(s74) != int(0xeu) ? 1u : 0u;
            if (!(scc == 0u)) {
                scc = int(s74) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s74) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s74) != int(0x11u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            scc = int(s74) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s74) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v36 = 0x0u;
                                    }
                                    scc = int(s74) != int(0x14u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v37 = 0x0u;
                                        v14 = v11;
                                        v15 = v12;
                                        v16 = v13;
                                        v35 = v34;
                                    }
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v38 = 0x0u;
                                        }
                                        s12 = exec_lo;
                                        s13 = 0u;
                                        s16 = exec_lo;
                                        s17 = 0u;
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v38) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = u(log2(abs(f(v5))));
                                            v7 = u(f(s30) * f(v5));
                                            v8 = u(log2(abs(f(v9))));
                                            v5 = s82;
                                            v7 = u(exp2(f(v7)));
                                            v8 = u(f(s30) * f(v8));
                                            v6 = u(log2(abs(f(v6))));
                                            v5 = u(f(s78) * f(v5));
                                            v7 = u(f(0x3e87b6feu) * f(v7));
                                            v8 = u(exp2(f(v8)));
                                            v6 = u(f(s30) * f(v6));
                                            v5 = u(f(v5) * f(v34));
                                            v7 = u(f(v8) * f(0x3f2b9479u) + f(v7));
                                            v6 = u(exp2(f(v6)));
                                            v8 = u(f(s67) * f(v5));
                                            v5 = s66;
                                            v6 = u(f(v6) * f(0x3d834271u) + f(v7));
                                            v7 = u(f(v8) * f(v17));
                                            v5 = u(f(s52) + f(v5));
                                            v35 = u(f(v7) * f(v6));
                                            v6 = u(f(s54) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v35) < f(v6)) ? 1u
                                                : 0u;
                                            s20 = c_out;
                                            s21 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v35)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s84;
                                            v6 = s85;
                                            v7 = s86;
                                            v8 = s88;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s20 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s89;
                                            v10 = s90;
                                            v11 = 0x0u;
                                            v38 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v38) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v11 = s66;
                                                v11 = u(f(s53) + f(v11));
                                                v12 = u(f(s55) + f(v11));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v35) < f(v12))
                                                    ? 1u : 0u;
                                                s20 = c_out;
                                                s21 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v11) <=
                                                    f(v35)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v11 = 0x1u;
                                                v17 = 0x3f800000u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) & (s20 & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                vcc_lo = m_out;
                                                vcc_hi = 0u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u)
                                                    & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                vcc_lo = m_out;
                                                vcc_hi = 0u;
                                            }
                                            s67 = 0x3f800000u;
                                            {
                                                uint m_out = ((s16 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s16 = m_out;
                                                s17 = 0u;
                                            }
                                        }
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v38) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v11 = 0x3u * v11;
                                            }
                                            s18 = m0;
                                            s16 = exec_lo;
                                            s17 = 0u;
                                            s20 = exec_lo;
                                            s21 = 0u;
                                            bool again_149 = false;
                                            do {
                                                again_149 = false;
                                                s22 = v11;
                                                {
                                                    uint c_out = exec_lo != 0u && (s22 == v11)
                                                        ? 1u : 0u;
                                                    s24 = c_out;
                                                    s25 = 0u;
                                                    exec_lo = c_out;
                                                }
                                                m0 = s22;
                                                {
                                                    uint m_out = ((s20 & 1u) & (~(s24 & 1u) & 1u));
                                                    scc = m_out != 0u ? 1u : 0u;
                                                    s20 = m_out;
                                                    s21 = 0u;
                                                }
                                                if (exec_lo != 0u) {
                                                    switch (m0) {
                                                        case 0u: v14 = v5;
                                                        break;
                                                        case 1u: v14 = v6;
                                                        break;
                                                        case 2u: v14 = v7;
                                                        break;
                                                        case 3u: v14 = v8;
                                                        break;
                                                        case 4u: v14 = v9;
                                                        break;
                                                        case 5u: v14 = v10;
                                                        break;
                                                        case 6u: v14 = v11;
                                                        break;
                                                        case 7u: v14 = v12;
                                                        break;
                                                        case 8u: v14 = v13;
                                                        break;
                                                        case 9u: v14 = v14;
                                                        break;
                                                        case 10u: v14 = v15;
                                                        break;
                                                        case 11u: v14 = v16;
                                                        break;
                                                        case 12u: v14 = v17;
                                                        break;
                                                        case 13u: v14 = v18;
                                                        break;
                                                        case 14u: v14 = v19;
                                                        break;
                                                        case 15u: v14 = v20;
                                                        break;
                                                        case 16u: v14 = v21;
                                                        break;
                                                        case 17u: v14 = v22;
                                                        break;
                                                        case 18u: v14 = v23;
                                                        break;
                                                        case 19u: v14 = v24;
                                                        break;
                                                        case 20u: v14 = v25;
                                                        break;
                                                        case 21u: v14 = v26;
                                                        break;
                                                        case 22u: v14 = v27;
                                                        break;
                                                        case 23u: v14 = v28;
                                                        break;
                                                        case 24u: v14 = v29;
                                                        break;
                                                        case 25u: v14 = v30;
                                                        break;
                                                        case 26u: v14 = v31;
                                                        break;
                                                        case 27u: v14 = v32;
                                                        break;
                                                        case 28u: v14 = v33;
                                                        break;
                                                        case 29u: v14 = v34;
                                                        break;
                                                        case 30u: v14 = v35;
                                                        break;
                                                        case 31u: v14 = v36;
                                                        break;
                                                        case 32u: v14 = v37;
                                                        break;
                                                        case 33u: v14 = v38;
                                                        break;
                                                        case 34u: v14 = v39;
                                                        break;
                                                        case 35u: v14 = v40;
                                                        break;
                                                        case 36u: v14 = v41;
                                                        break;
                                                        default: v14 = 0u;
                                                        break;
                                                    }
                                                    switch (m0) {
                                                        case 0u: v15 = v6;
                                                        break;
                                                        case 1u: v15 = v7;
                                                        break;
                                                        case 2u: v15 = v8;
                                                        break;
                                                        case 3u: v15 = v9;
                                                        break;
                                                        case 4u: v15 = v10;
                                                        break;
                                                        case 5u: v15 = v11;
                                                        break;
                                                        case 6u: v15 = v12;
                                                        break;
                                                        case 7u: v15 = v13;
                                                        break;
                                                        case 8u: v15 = v14;
                                                        break;
                                                        case 9u: v15 = v15;
                                                        break;
                                                        case 10u: v15 = v16;
                                                        break;
                                                        case 11u: v15 = v17;
                                                        break;
                                                        case 12u: v15 = v18;
                                                        break;
                                                        case 13u: v15 = v19;
                                                        break;
                                                        case 14u: v15 = v20;
                                                        break;
                                                        case 15u: v15 = v21;
                                                        break;
                                                        case 16u: v15 = v22;
                                                        break;
                                                        case 17u: v15 = v23;
                                                        break;
                                                        case 18u: v15 = v24;
                                                        break;
                                                        case 19u: v15 = v25;
                                                        break;
                                                        case 20u: v15 = v26;
                                                        break;
                                                        case 21u: v15 = v27;
                                                        break;
                                                        case 22u: v15 = v28;
                                                        break;
                                                        case 23u: v15 = v29;
                                                        break;
                                                        case 24u: v15 = v30;
                                                        break;
                                                        case 25u: v15 = v31;
                                                        break;
                                                        case 26u: v15 = v32;
                                                        break;
                                                        case 27u: v15 = v33;
                                                        break;
                                                        case 28u: v15 = v34;
                                                        break;
                                                        case 29u: v15 = v35;
                                                        break;
                                                        case 30u: v15 = v36;
                                                        break;
                                                        case 31u: v15 = v37;
                                                        break;
                                                        case 32u: v15 = v38;
                                                        break;
                                                        case 33u: v15 = v39;
                                                        break;
                                                        case 34u: v15 = v40;
                                                        break;
                                                        case 35u: v15 = v41;
                                                        break;
                                                        default: v15 = 0u;
                                                        break;
                                                    }
                                                    switch (m0) {
                                                        case 0u: v16 = v7;
                                                        break;
                                                        case 1u: v16 = v8;
                                                        break;
                                                        case 2u: v16 = v9;
                                                        break;
                                                        case 3u: v16 = v10;
                                                        break;
                                                        case 4u: v16 = v11;
                                                        break;
                                                        case 5u: v16 = v12;
                                                        break;
                                                        case 6u: v16 = v13;
                                                        break;
                                                        case 7u: v16 = v14;
                                                        break;
                                                        case 8u: v16 = v15;
                                                        break;
                                                        case 9u: v16 = v16;
                                                        break;
                                                        case 10u: v16 = v17;
                                                        break;
                                                        case 11u: v16 = v18;
                                                        break;
                                                        case 12u: v16 = v19;
                                                        break;
                                                        case 13u: v16 = v20;
                                                        break;
                                                        case 14u: v16 = v21;
                                                        break;
                                                        case 15u: v16 = v22;
                                                        break;
                                                        case 16u: v16 = v23;
                                                        break;
                                                        case 17u: v16 = v24;
                                                        break;
                                                        case 18u: v16 = v25;
                                                        break;
                                                        case 19u: v16 = v26;
                                                        break;
                                                        case 20u: v16 = v27;
                                                        break;
                                                        case 21u: v16 = v28;
                                                        break;
                                                        case 22u: v16 = v29;
                                                        break;
                                                        case 23u: v16 = v30;
                                                        break;
                                                        case 24u: v16 = v31;
                                                        break;
                                                        case 25u: v16 = v32;
                                                        break;
                                                        case 26u: v16 = v33;
                                                        break;
                                                        case 27u: v16 = v34;
                                                        break;
                                                        case 28u: v16 = v35;
                                                        break;
                                                        case 29u: v16 = v36;
                                                        break;
                                                        case 30u: v16 = v37;
                                                        break;
                                                        case 31u: v16 = v38;
                                                        break;
                                                        case 32u: v16 = v39;
                                                        break;
                                                        case 33u: v16 = v40;
                                                        break;
                                                        case 34u: v16 = v41;
                                                        break;
                                                        default: v16 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s20;
                                                if (scc != 0u) { pc = 149; again_149 = true; }
                                            } while (again_149);
                                            exec_lo = s16;
                                            if (exec_lo != 0u) {
                                                v17 = 0x3f800000u;
                                            }
                                            s67 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v38 = 0x3u;
                                            }
                                            m0 = s18;
                                        }
                                        exec_lo = s12;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s78) * f(v31) + f(v28));
                                        v6 = u(f(s78) * f(v30) + f(v29));
                                        v7 = u(f(s82) * f(v34));
                                        v36 = 0x0u;
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map2, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(v7) * f(v17));
                                        v17 = 0x3f800000u;
                                        v37 = 0x0u;
                                        v14 = v11;
                                        v15 = v12;
                                        v16 = v13;
                                        v35 = v34;
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (f(v6) <= f(v5)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    {
                                        uint s_in = (vcc_lo & 1u);
                                        uint s_old = exec_lo;
                                        exec_lo = (s_in & exec_lo);
                                        scc = exec_lo != 0u ? 1u : 0u;
                                        vcc_lo = s_old;
                                        vcc_hi = 0u;
                                    }
                                    {
                                        uint m_out = ((s64 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        s64 = m_out;
                                        s65 = 0u;
                                    }
                                    if (scc == 0u) {
                                        exec_lo = 0u;
                                        if (exec_lo == 0u) discard;
                                        pfx_frag_depth = 1.0 - 0.0;
                                        return;
                                    }
                                    exec_lo = vcc_lo;
                                }
                            } else {
                                if (exec_lo != 0u) {
                                    v5 = u(log2(abs(f(v5))));
                                    v6 = u(log2(abs(f(v9))));
                                    v5 = u(f(s30) * f(v5));
                                    v6 = u(f(s30) * f(v6));
                                    v5 = u(exp2(f(v5)));
                                    v6 = u(exp2(f(v6)));
                                    v5 = u(f(s78) * f(v5));
                                    v6 = u(f(s78) * f(v6));
                                    v32 = u(2.0 * f(v5) + f(v32));
                                    v33 = u(2.0 * f(v6) + f(v33));
                                    v32 = u(-1.0 + f(v32));
                                    v33 = u(-1.0 + f(v33));
                                    v36 = 0x0u;
                                    v37 = 0x0u;
                                    v14 = v11;
                                    v15 = v12;
                                    v16 = v13;
                                    v35 = v34;
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v5 = u(log2(abs(f(v5))));
                                v5 = u(f(s30) * f(v5));
                                v5 = u(exp2(f(v5)));
                                v22 = u(f(s78) * f(v5));
                                v36 = 0x0u;
                                v37 = 0x0u;
                                v14 = v11;
                                v15 = v12;
                                v16 = v13;
                                v35 = v34;
                            }
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v8 = u(2.0 * f(v5) + -1.0);
                            v10 = u(f(v8) * f(v8));
                            v7 = u(2.0 * f(v9) + -1.0);
                            v5 = u(2.0 * f(v6) + -1.0);
                            v10 = u(f(v7) * f(v7) + f(v10));
                            v10 = u(f(v5) * f(v5) + f(v10));
                            v6 = u(1.0 / sqrt(f(v10)));
                            v6 = u(f(s78) * f(v6));
                            v11 = u(f(v19) * f(v25));
                            v10 = u(f(v18) * f(v23));
                            v8 = u(f(v6) * f(v8));
                            v11 = u(f(v24) * -f(v18) + f(v11));
                            v10 = u(f(v25) * -f(v20) + f(v10));
                            v9 = u(f(v23) * f(v8));
                            v7 = u(f(v6) * f(v7));
                            v11 = u(f(v26) * f(v11));
                            v8 = u(f(v24) * f(v8));
                            v10 = u(f(v26) * f(v10));
                            v5 = u(f(v6) * f(v5));
                            v9 = u(f(v7) * f(v11) + f(v9));
                            v8 = u(f(v7) * f(v10) + f(v8));
                            v9 = u(f(v5) * f(v20) + f(v9));
                            v8 = u(f(v5) * f(v19) + f(v8));
                            v6 = u(f(s36) * f(v9) + f(v2));
                            v7 = u(f(s36) * -f(v8) + f(v3));
                            v5 = u(f(s70) * f(v6));
                            v6 = u(f(s71) * f(v7));
                            {
                                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v14 = u(t_out.x);
                                v15 = u(t_out.y);
                                v16 = u(t_out.z);
                            }
                            v36 = 0x0u;
                            v37 = 0x0u;
                            v35 = 0x3f800000u;
                        }
                    }
                } else {
                    if (exec_lo != 0u) {
                        v10 = u(2.0 * f(v5) + -1.0);
                        v8 = u(f(v10) * f(v10));
                        v5 = u(2.0 * f(v9) + -1.0);
                        v7 = u(2.0 * f(v6) + -1.0);
                        v8 = u(f(v5) * f(v5) + f(v8));
                        v8 = u(f(v7) * f(v7) + f(v8));
                        v6 = u(1.0 / sqrt(f(v8)));
                        v8 = u(f(s78) * f(v6));
                        v14 = u(f(v19) * f(v25));
                        v6 = u(f(v8) * f(v10));
                        v16 = u(f(v18) * f(v23));
                        v14 = u(f(v24) * -f(v18) + f(v14));
                        v10 = u(f(v23) * f(v6));
                        v5 = u(f(v8) * f(v5));
                        v15 = u(f(v27) * f(v14));
                        v9 = u(f(v20) * f(v24));
                        v16 = u(f(v25) * -f(v20) + f(v16));
                        v35 = u(f(v15) * f(v5) + f(v10));
                        v7 = u(f(v8) * f(v7));
                        v8 = u(f(v24) * f(v6));
                        v14 = u(f(v27) * f(v16));
                        v9 = u(f(v23) * -f(v19) + f(v9));
                        v6 = u(f(v25) * f(v6));
                        v15 = u(f(v27) * f(v9));
                        v35 = u(f(v7) * f(v20) + f(v35));
                        v8 = u(f(v5) * f(v14) + f(v8));
                        v9 = u(f(v35) * f(v35));
                        v8 = u(f(v7) * f(v19) + f(v8));
                        v6 = u(f(v5) * f(v15) + f(v6));
                        v5 = u(f(v8) * f(v8) + f(v9));
                        v6 = u(f(v7) * f(v18) + f(v6));
                        v5 = u(f(v6) * f(v6) + f(v5));
                        v7 = u(1.0 / sqrt(f(v5)));
                        v20 = u(f(v7) * f(v35));
                        v19 = u(f(v7) * f(v8));
                        v18 = u(f(v7) * f(v6));
                        v36 = 0x0u;
                        v37 = 0x0u;
                        v14 = v11;
                        v15 = v12;
                        v16 = v13;
                        v35 = v34;
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v5 = u(log2(abs(f(v5))));
                    v6 = u(log2(abs(f(v9))));
                    v5 = u(f(s30) * f(v5));
                    v6 = u(f(s30) * f(v6));
                    v5 = u(exp2(f(v5)));
                    v6 = u(exp2(f(v6)));
                    v5 = u(f(s78) * f(v5));
                    v6 = u(f(s78) * f(v6));
                    v5 = u(2.0 * f(v5) + f(v32));
                    v6 = u(2.0 * f(v6) + f(v33));
                    v36 = u(-1.0 + f(v5));
                    v37 = u(-1.0 + f(v6));
                    v14 = v11;
                    v15 = v12;
                    v16 = v13;
                    v35 = v34;
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s30) * f(v5));
                v6 = s91;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s78) * f(v6));
                v21 = u(f(s91) + f(v21));
                v36 = 0x0u;
                v37 = 0x0u;
                v14 = v11;
                v15 = v12;
                v16 = v13;
                v35 = v34;
                v21 = u(f(v5) * f(v6) + f(v21));
            }
        }
    }
    if (exec_lo != 0u) {
        v6 = u(f(v37) + f(v33));
    }
    s56 = PfxWord(pixel_constants, uint(32));
    s57 = PfxWord(pixel_constants, uint(33));
    s58 = PfxWord(pixel_constants, uint(34));
    s59 = PfxWord(pixel_constants, uint(35));
    if (exec_lo != 0u) {
        v5 = u(f(v36) + f(v32));
    }
    {
        uint r_out = s51 & 0x80000000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    scc = int(vcc_lo) != int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v8 = s57;
        v7 = s56;
        v8 = u(f(s59) * f(v6) + f(v8));
        v6 = (v8 ^ 0x80000000u);
        v5 = u(f(s58) * f(v5) + f(v7));
        {
            float4 t_out = PfxSampleLod(color_map3, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
            v5 = u(t_out.x);
            v6 = u(t_out.y);
            v7 = u(t_out.z);
            v8 = u(t_out.w);
        }
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    scc = int(0x0u) < int(s75) ? 1u : 0u;
    s12 = scc != 0u ? (exec_lo & 1u) : 0u;
    s13 = 0u;
    scc = int(s75) < int(0xdu) ? 1u : 0u;
    if (exec_lo != 0u) {
        v9 = (vcc_lo & 1u) != 0u ? v5 : v6;
        v6 = (vcc_lo & 1u) != 0u ? v5 : v7;
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    {
        uint m_out = ((s12 & 1u) & (vcc_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (!((vcc_lo & 1u) == 0u)) {
        if (exec_lo != 0u) {
            v5 = u(log2(abs(f(v5))));
            v7 = u(log2(abs(f(v9))));
            v6 = u(log2(abs(f(v6))));
            v5 = u(f(s31) * f(v5));
            v7 = u(f(s31) * f(v7));
            v6 = u(f(s31) * f(v6));
            v5 = u(exp2(f(v5)));
            v7 = u(exp2(f(v7)));
            v10 = u(exp2(f(v6)));
        }
        scc = int(s75) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s79) * f(v5));
            v6 = u(f(s79) * f(v7));
            v5 = u(f(s79) * f(v10));
            v7 = u(f(s83) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v14) + f(v9));
                v10 = u(f(v15) + f(v6));
                v23 = u(f(v16) + f(v5));
            }
            scc = int(s75) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v11 = v8;
                v12 = v10;
                v13 = v23;
                v32 = u(f(v35) + f(v7));
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v24 = u(f(v14) * f(v9));
                    v25 = u(f(v15) * f(v6));
                    v26 = u(f(v16) * f(v5));
                }
                scc = int(s75) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v11 = v24;
                    v12 = v25;
                    v13 = v26;
                    v32 = u(f(v35) * f(v7));
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v11 = v9;
                    }
                    scc = int(s75) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v12 = v6;
                        v13 = v5;
                        v32 = v7;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s75) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v11 = v8;
                            }
                            scc = int(s75) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v12 = v10;
                                v13 = v23;
                                v32 = v35;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v11 = v24;
                                }
                                scc = int(s75) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v12 = v25;
                                    v13 = v26;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v11 = v9;
                                    }
                                    scc = int(s75) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v12 = v6;
                                        v13 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s75) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s75) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s75) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v11 = 0x3f800000u;
                                                    }
                                                    scc = int(s75) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v12 = 0x3f800000u;
                                                        v13 = 0x3f800000u;
                                                        v32 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v32 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                            v11 = v14;
                                                            v12 = v15;
                                                            v13 = v16;
                                                        }
                                                    }
                                                } else {
                                                    if (exec_lo != 0u) {
                                                        v7 = u(f(0x3e87b6feu) * f(v9));
                                                        v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                        v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                        v32 = u(f(v35) * f(v5));
                                                        v11 = v14;
                                                        v12 = v15;
                                                        v13 = v16;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(v9) * f(0x3e87b6feu) + f(v35));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v32 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                    v11 = v14;
                                                    v12 = v15;
                                                    v13 = v16;
                                                }
                                            }
                                        } else {
                                            if (exec_lo != 0u) {
                                                v7 = u(f(0x3e87b6feu) * f(v9));
                                                v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                v32 = u(f(v5) * f(v5) + f(v35));
                                                v11 = v14;
                                                v12 = v15;
                                                v13 = v16;
                                                v32 = u(f(v5) * -f(v35) + f(v32));
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v8 = u(1.0 - f(v7));
                                v11 = u(f(v9) * f(v7));
                                v12 = u(f(v6) * f(v7));
                                v13 = u(f(v5) * f(v7));
                                v32 = v35;
                                v11 = u(f(v14) * f(v8) + f(v11));
                                v12 = u(f(v15) * f(v8) + f(v12));
                                v13 = u(f(v16) * f(v8) + f(v13));
                            }
                        }
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v8 = u(1.0 - f(v7));
                v11 = u(f(v9) * f(v7));
                v12 = u(f(v6) * f(v7));
                v13 = u(f(v5) * f(v7));
                v32 = u(f(v7) * f(v7));
                v11 = u(f(v14) * f(v8) + f(v11));
                v12 = u(f(v15) * f(v8) + f(v12));
                v13 = u(f(v16) * f(v8) + f(v13));
                v32 = u(f(v35) * f(v8) + f(v32));
            }
        }
    } else {
        scc = int(s75) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v11 = v14;
            }
            scc = int(s75) != int(0xeu) ? 1u : 0u;
            if (exec_lo != 0u) {
                v12 = v15;
                v13 = v16;
                v32 = v35;
            }
            if (!(scc == 0u)) {
                scc = int(s75) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s75) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s75) != int(0x11u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            scc = int(s75) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s75) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    scc = int(s75) != int(0x14u) ? 1u : 0u;
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v33 = 0x0u;
                                        }
                                        s10 = exec_lo;
                                        s11 = 0u;
                                        s12 = exec_lo;
                                        s13 = 0u;
                                        exec_lo = s12;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v33) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = u(log2(abs(f(v5))));
                                            v7 = u(f(s31) * f(v5));
                                            v8 = u(log2(abs(f(v9))));
                                            v5 = s83;
                                            v7 = u(exp2(f(v7)));
                                            v8 = u(f(s31) * f(v8));
                                            v6 = u(log2(abs(f(v6))));
                                            v5 = u(f(s79) * f(v5));
                                            v7 = u(f(0x3e87b6feu) * f(v7));
                                            v8 = u(exp2(f(v8)));
                                            v6 = u(f(s31) * f(v6));
                                            v5 = u(f(v5) * f(v35));
                                            v7 = u(f(v8) * f(0x3f2b9479u) + f(v7));
                                            v6 = u(exp2(f(v6)));
                                            v8 = u(f(s67) * f(v5));
                                            v5 = s66;
                                            v6 = u(f(v6) * f(0x3d834271u) + f(v7));
                                            v7 = u(f(v8) * f(v17));
                                            v5 = u(f(s52) + f(v5));
                                            v32 = u(f(v7) * f(v6));
                                            v6 = u(f(s54) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v32) < f(v6)) ? 1u
                                                : 0u;
                                            s16 = c_out;
                                            s17 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v32)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s84;
                                            v6 = s85;
                                            v7 = s86;
                                            v8 = s88;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s16 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s89;
                                            v10 = s90;
                                            v14 = 0x0u;
                                            v33 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s12;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v33) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = s66;
                                                v14 = u(f(s53) + f(v14));
                                                v15 = u(f(s55) + f(v14));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v32) < f(v15))
                                                    ? 1u : 0u;
                                                s16 = c_out;
                                                s17 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v14) <=
                                                    f(v32)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v14 = 0x1u;
                                                v17 = 0x3f800000u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) & (s16 & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                vcc_lo = m_out;
                                                vcc_hi = 0u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u)
                                                    & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                vcc_lo = m_out;
                                                vcc_hi = 0u;
                                            }
                                            s67 = 0x3f800000u;
                                            {
                                                uint m_out = ((s12 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s12 = m_out;
                                                s13 = 0u;
                                            }
                                        }
                                        exec_lo = s12;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v33) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = 0x3u * v14;
                                            }
                                            s20 = m0;
                                            s12 = exec_lo;
                                            s13 = 0u;
                                            s16 = exec_lo;
                                            s17 = 0u;
                                            bool again_204 = false;
                                            do {
                                                again_204 = false;
                                                s21 = v14;
                                                {
                                                    uint c_out = exec_lo != 0u && (s21 == v14)
                                                        ? 1u : 0u;
                                                    s18 = c_out;
                                                    s19 = 0u;
                                                    exec_lo = c_out;
                                                }
                                                m0 = s21;
                                                {
                                                    uint m_out = ((s16 & 1u) & (~(s18 & 1u) & 1u));
                                                    scc = m_out != 0u ? 1u : 0u;
                                                    s16 = m_out;
                                                    s17 = 0u;
                                                }
                                                if (exec_lo != 0u) {
                                                    switch (m0) {
                                                        case 0u: v11 = v5;
                                                        break;
                                                        case 1u: v11 = v6;
                                                        break;
                                                        case 2u: v11 = v7;
                                                        break;
                                                        case 3u: v11 = v8;
                                                        break;
                                                        case 4u: v11 = v9;
                                                        break;
                                                        case 5u: v11 = v10;
                                                        break;
                                                        case 6u: v11 = v11;
                                                        break;
                                                        case 7u: v11 = v12;
                                                        break;
                                                        case 8u: v11 = v13;
                                                        break;
                                                        case 9u: v11 = v14;
                                                        break;
                                                        case 10u: v11 = v15;
                                                        break;
                                                        case 11u: v11 = v16;
                                                        break;
                                                        case 12u: v11 = v17;
                                                        break;
                                                        case 13u: v11 = v18;
                                                        break;
                                                        case 14u: v11 = v19;
                                                        break;
                                                        case 15u: v11 = v20;
                                                        break;
                                                        case 16u: v11 = v21;
                                                        break;
                                                        case 17u: v11 = v22;
                                                        break;
                                                        case 18u: v11 = v23;
                                                        break;
                                                        case 19u: v11 = v24;
                                                        break;
                                                        case 20u: v11 = v25;
                                                        break;
                                                        case 21u: v11 = v26;
                                                        break;
                                                        case 22u: v11 = v27;
                                                        break;
                                                        case 23u: v11 = v28;
                                                        break;
                                                        case 24u: v11 = v29;
                                                        break;
                                                        case 25u: v11 = v30;
                                                        break;
                                                        case 26u: v11 = v31;
                                                        break;
                                                        case 27u: v11 = v32;
                                                        break;
                                                        case 28u: v11 = v33;
                                                        break;
                                                        case 29u: v11 = v34;
                                                        break;
                                                        case 30u: v11 = v35;
                                                        break;
                                                        case 31u: v11 = v36;
                                                        break;
                                                        case 32u: v11 = v37;
                                                        break;
                                                        case 33u: v11 = v38;
                                                        break;
                                                        case 34u: v11 = v39;
                                                        break;
                                                        case 35u: v11 = v40;
                                                        break;
                                                        case 36u: v11 = v41;
                                                        break;
                                                        default: v11 = 0u;
                                                        break;
                                                    }
                                                    switch (m0) {
                                                        case 0u: v12 = v6;
                                                        break;
                                                        case 1u: v12 = v7;
                                                        break;
                                                        case 2u: v12 = v8;
                                                        break;
                                                        case 3u: v12 = v9;
                                                        break;
                                                        case 4u: v12 = v10;
                                                        break;
                                                        case 5u: v12 = v11;
                                                        break;
                                                        case 6u: v12 = v12;
                                                        break;
                                                        case 7u: v12 = v13;
                                                        break;
                                                        case 8u: v12 = v14;
                                                        break;
                                                        case 9u: v12 = v15;
                                                        break;
                                                        case 10u: v12 = v16;
                                                        break;
                                                        case 11u: v12 = v17;
                                                        break;
                                                        case 12u: v12 = v18;
                                                        break;
                                                        case 13u: v12 = v19;
                                                        break;
                                                        case 14u: v12 = v20;
                                                        break;
                                                        case 15u: v12 = v21;
                                                        break;
                                                        case 16u: v12 = v22;
                                                        break;
                                                        case 17u: v12 = v23;
                                                        break;
                                                        case 18u: v12 = v24;
                                                        break;
                                                        case 19u: v12 = v25;
                                                        break;
                                                        case 20u: v12 = v26;
                                                        break;
                                                        case 21u: v12 = v27;
                                                        break;
                                                        case 22u: v12 = v28;
                                                        break;
                                                        case 23u: v12 = v29;
                                                        break;
                                                        case 24u: v12 = v30;
                                                        break;
                                                        case 25u: v12 = v31;
                                                        break;
                                                        case 26u: v12 = v32;
                                                        break;
                                                        case 27u: v12 = v33;
                                                        break;
                                                        case 28u: v12 = v34;
                                                        break;
                                                        case 29u: v12 = v35;
                                                        break;
                                                        case 30u: v12 = v36;
                                                        break;
                                                        case 31u: v12 = v37;
                                                        break;
                                                        case 32u: v12 = v38;
                                                        break;
                                                        case 33u: v12 = v39;
                                                        break;
                                                        case 34u: v12 = v40;
                                                        break;
                                                        case 35u: v12 = v41;
                                                        break;
                                                        default: v12 = 0u;
                                                        break;
                                                    }
                                                    switch (m0) {
                                                        case 0u: v13 = v7;
                                                        break;
                                                        case 1u: v13 = v8;
                                                        break;
                                                        case 2u: v13 = v9;
                                                        break;
                                                        case 3u: v13 = v10;
                                                        break;
                                                        case 4u: v13 = v11;
                                                        break;
                                                        case 5u: v13 = v12;
                                                        break;
                                                        case 6u: v13 = v13;
                                                        break;
                                                        case 7u: v13 = v14;
                                                        break;
                                                        case 8u: v13 = v15;
                                                        break;
                                                        case 9u: v13 = v16;
                                                        break;
                                                        case 10u: v13 = v17;
                                                        break;
                                                        case 11u: v13 = v18;
                                                        break;
                                                        case 12u: v13 = v19;
                                                        break;
                                                        case 13u: v13 = v20;
                                                        break;
                                                        case 14u: v13 = v21;
                                                        break;
                                                        case 15u: v13 = v22;
                                                        break;
                                                        case 16u: v13 = v23;
                                                        break;
                                                        case 17u: v13 = v24;
                                                        break;
                                                        case 18u: v13 = v25;
                                                        break;
                                                        case 19u: v13 = v26;
                                                        break;
                                                        case 20u: v13 = v27;
                                                        break;
                                                        case 21u: v13 = v28;
                                                        break;
                                                        case 22u: v13 = v29;
                                                        break;
                                                        case 23u: v13 = v30;
                                                        break;
                                                        case 24u: v13 = v31;
                                                        break;
                                                        case 25u: v13 = v32;
                                                        break;
                                                        case 26u: v13 = v33;
                                                        break;
                                                        case 27u: v13 = v34;
                                                        break;
                                                        case 28u: v13 = v35;
                                                        break;
                                                        case 29u: v13 = v36;
                                                        break;
                                                        case 30u: v13 = v37;
                                                        break;
                                                        case 31u: v13 = v38;
                                                        break;
                                                        case 32u: v13 = v39;
                                                        break;
                                                        case 33u: v13 = v40;
                                                        break;
                                                        case 34u: v13 = v41;
                                                        break;
                                                        default: v13 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s16;
                                                if (scc != 0u) { pc = 204; again_204 = true; }
                                            } while (again_204);
                                            exec_lo = s12;
                                            if (exec_lo != 0u) {
                                                v17 = 0x3f800000u;
                                            }
                                            s67 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v33 = 0x3u;
                                            }
                                            m0 = s20;
                                        }
                                        exec_lo = s10;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s79) * f(v31) + f(v28));
                                        v6 = u(f(s79) * f(v30) + f(v29));
                                        v7 = u(f(s83) * f(v35));
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map3, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(v7) * f(v17));
                                        v17 = 0x3f800000u;
                                    }
                                    {
                                        uint c_out = exec_lo != 0u && (f(v6) <= f(v5)) ? 1u : 0u;
                                        vcc_lo = c_out;
                                        vcc_hi = 0u;
                                    }
                                    {
                                        uint s_in = (vcc_lo & 1u);
                                        uint s_old = exec_lo;
                                        exec_lo = (s_in & exec_lo);
                                        scc = exec_lo != 0u ? 1u : 0u;
                                        vcc_lo = s_old;
                                        vcc_hi = 0u;
                                    }
                                    {
                                        uint m_out = ((s64 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        s64 = m_out;
                                        s65 = 0u;
                                    }
                                    if (scc == 0u) {
                                        exec_lo = 0u;
                                        if (exec_lo == 0u) discard;
                                        pfx_frag_depth = 1.0 - 0.0;
                                        return;
                                    }
                                    exec_lo = vcc_lo;
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v5 = u(log2(abs(f(v5))));
                                v5 = u(f(s31) * f(v5));
                                v5 = u(exp2(f(v5)));
                                v22 = u(f(s79) * f(v5));
                            }
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v8 = u(2.0 * f(v5) + -1.0);
                            v10 = u(f(v8) * f(v8));
                            v7 = u(2.0 * f(v9) + -1.0);
                            v5 = u(2.0 * f(v6) + -1.0);
                            v10 = u(f(v7) * f(v7) + f(v10));
                            v10 = u(f(v5) * f(v5) + f(v10));
                            v6 = u(1.0 / sqrt(f(v10)));
                            v6 = u(f(s79) * f(v6));
                            v9 = u(f(v19) * f(v25));
                            v10 = u(f(v18) * f(v23));
                            v8 = u(f(v6) * f(v8));
                            v9 = u(f(v24) * -f(v18) + f(v9));
                            v10 = u(f(v25) * -f(v20) + f(v10));
                            v11 = u(f(v23) * f(v8));
                            v7 = u(f(v6) * f(v7));
                            v9 = u(f(v26) * f(v9));
                            v8 = u(f(v24) * f(v8));
                            v10 = u(f(v26) * f(v10));
                            v5 = u(f(v6) * f(v5));
                            v11 = u(f(v7) * f(v9) + f(v11));
                            v8 = u(f(v7) * f(v10) + f(v8));
                            v11 = u(f(v5) * f(v20) + f(v11));
                            v8 = u(f(v5) * f(v19) + f(v8));
                            v6 = u(f(s36) * f(v11) + f(v2));
                            v7 = u(f(s36) * -f(v8) + f(v3));
                            v5 = u(f(s70) * f(v6));
                            v6 = u(f(s71) * f(v7));
                            {
                                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v11 = u(t_out.x);
                                v12 = u(t_out.y);
                                v13 = u(t_out.z);
                            }
                            v32 = 0x3f800000u;
                        }
                    }
                } else {
                    if (exec_lo != 0u) {
                        v10 = u(2.0 * f(v5) + -1.0);
                        v8 = u(f(v10) * f(v10));
                        v5 = u(2.0 * f(v9) + -1.0);
                        v7 = u(2.0 * f(v6) + -1.0);
                        v8 = u(f(v5) * f(v5) + f(v8));
                        v8 = u(f(v7) * f(v7) + f(v8));
                        v6 = u(1.0 / sqrt(f(v8)));
                        v8 = u(f(s79) * f(v6));
                        v14 = u(f(v19) * f(v25));
                        v6 = u(f(v8) * f(v10));
                        v16 = u(f(v18) * f(v23));
                        v14 = u(f(v24) * -f(v18) + f(v14));
                        v10 = u(f(v23) * f(v6));
                        v5 = u(f(v8) * f(v5));
                        v15 = u(f(v27) * f(v14));
                        v9 = u(f(v20) * f(v24));
                        v16 = u(f(v25) * -f(v20) + f(v16));
                        v26 = u(f(v15) * f(v5) + f(v10));
                        v7 = u(f(v8) * f(v7));
                        v8 = u(f(v24) * f(v6));
                        v14 = u(f(v27) * f(v16));
                        v9 = u(f(v23) * -f(v19) + f(v9));
                        v6 = u(f(v25) * f(v6));
                        v15 = u(f(v27) * f(v9));
                        v26 = u(f(v7) * f(v20) + f(v26));
                        v8 = u(f(v5) * f(v14) + f(v8));
                        v9 = u(f(v26) * f(v26));
                        v8 = u(f(v7) * f(v19) + f(v8));
                        v6 = u(f(v5) * f(v15) + f(v6));
                        v5 = u(f(v8) * f(v8) + f(v9));
                        v6 = u(f(v7) * f(v18) + f(v6));
                        v5 = u(f(v6) * f(v6) + f(v5));
                        v7 = u(1.0 / sqrt(f(v5)));
                        v20 = u(f(v7) * f(v26));
                        v19 = u(f(v7) * f(v8));
                        v18 = u(f(v7) * f(v6));
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s31) * f(v5));
                v6 = s91;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s79) * f(v6));
                v21 = u(f(s91) + f(v21));
                v11 = v14;
                v12 = v15;
                v13 = v16;
                v32 = v35;
                v21 = u(f(v5) * f(v6) + f(v21));
            }
        }
    }
    if (exec_lo != 0u) {
        v7 = u(attr0.x);
        v8 = u(clamp(max(0.0, f(v11)), 0.0, 1.0));
        v6 = u(attr0.y);
        v9 = u(clamp(max(0.0, f(v12)), 0.0, 1.0));
        v5 = u(attr0.z);
        v10 = u(clamp(max(0.0, f(v13)), 0.0, 1.0));
    }
    {
        uint r_out = s51 & 0x20u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v16 = u(f(v7) * f(v8));
        v14 = u(f(v6) * f(v9));
        v15 = u(f(v5) * f(v10));
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v6 = u(2.0 * f(v4) + -1.0);
        }
        s12 = PfxWord(pixel_constants, uint(60));
        s13 = PfxWord(pixel_constants, uint(61));
        s16 = PfxWord(pixel_constants, uint(52));
        s17 = PfxWord(pixel_constants, uint(53));
        s18 = PfxWord(pixel_constants, uint(54));
        s19 = PfxWord(pixel_constants, uint(55));
        s20 = PfxWord(pixel_constants, uint(56));
        s21 = PfxWord(pixel_constants, uint(57));
        s22 = PfxWord(pixel_constants, uint(58));
        s23 = PfxWord(pixel_constants, uint(59));
        s10 = PfxWord(pixel_constants, uint(68));
        s11 = PfxWord(pixel_constants, uint(69));
        if (exec_lo != 0u) {
            v4 = u(f(s71) * f(v3));
            v5 = u(f(0x42100000u) * f(v4));
            v4 = u(f(s70) * f(v2));
            v9 = s13;
            v7 = s12;
            v8 = u(f(s13) - f(v7));
            v9 = u(f(s12) * f(v6) + f(v9));
            v7 = u(1.0 / f(v9));
            v8 = u(1.0 / f(v8));
            v6 = u(f(s20) * f(s20));
            v8 = u(f(v7) - f(v8));
            v7 = u(f(s20) * f(v20));
            v6 = u(f(s21) * f(s21) + f(v6));
            v8 = u(log2(f(v8)));
            v11 = u(f(v19) * f(s21) + f(v7));
            v6 = u(f(s22) * f(s22) + f(v6));
            v10 = u(floor(f(v8)));
            v9 = u(1.0 / sqrt(f(v6)));
            v11 = u(f(s22) * f(v18) + f(v11));
            v6 = cvt_u32(f(v10));
            v5 = cvt_u32(f(v5));
            v7 = u(f(0x42700000u) * f(v4));
            v4 = u(f(v9) * f(v11));
            v23 = u(0.5 * f(s11));
            v24 = u(0.5 * -f(s11) + 1.0);
            v6 = uint(max(min(int(0x0u), int(v6)), min(max(int(0x0u), int(v6)), int(0x7u))));
            v8 = 0x3cu * v5;
            v9 = cvt_u32(f(v7));
            v7 = u(f(v24) * -f(v4) + f(v23));
        }
        vcc_lo = 0x870u;
        if (exec_lo != 0u) {
            v5 = vcc_lo * v6;
        }
        {
            uint c_out = exec_lo != 0u && (v9 > 0xffffffffu - v8) ? 1u : 0u;
            if (exec_lo != 0u) v6 = v9 + v8;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v35 = u(max(0.0, f(v7)));
            v8 = u(max(0.0, f(v4)));
        }
        {
            uint c_out = exec_lo != 0u && (v6 > 0xffffffffu - v5) ? 1u : 0u;
            if (exec_lo != 0u) v4 = v6 + v5;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v35 = u(f(v8) * f(v22) + f(v35));
            v30 = 0x30u * v4;
            v31 = u(f(s17) * f(v35));
            v29 = u(f(s18) * f(v35));
            v25 = u(f(s19) * f(v35));
            v26 = u(attr3.z);
            v27 = u(attr3.w);
            v28 = u(attr4.x);
        }
        s24 = 0x0u;
        s26 = exec_lo;
        s27 = 0u;
        bool again_220 = false;
        do {
            again_220 = false;
            scc = s24 < s10 ? 1u : 0u;
            vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
            vcc_hi = 0u;
            {
                uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((exec_lo & 1u) & (vcc_lo & 1u));
                scc = m_out != 0u ? 1u : 0u;
                exec_lo = m_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v4 = abs_diff(s24, 0x0u) + v30;
                    v4 = v4 << (0x2u & 31u);
                    {
                        uint b_at = (v4) >> 2;
                        v4 = PfxWord(light_grid, uint(b_at + 0u));
                    }
                }
                {
                    uint c_out = exec_lo != 0u && (0xffffffffu != v4) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                {
                    uint m_out = ((vcc_lo & 1u) | (~(exec_lo & 1u) & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    vcc_lo = m_out;
                    vcc_hi = 0u;
                }
                {
                    uint m_out = ((exec_lo & 1u) & (vcc_lo & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    exec_lo = m_out;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v4 = 0x30u * v4;
                        v10 = uint(int(v4) >> (0x4u & 31u));
                        v11 = 0xfu & v4;
                        v4 = abs_diff(0x1u, 0x0u) + v10;
                        v5 = v11;
                        {
                            uint b_at = (v10 * 16u + v11) >> 2;
                            v7 = PfxWord(point_lights, uint(b_at + 0u));
                            v8 = PfxWord(point_lights, uint(b_at + 1u));
                            v9 = PfxWord(point_lights, uint(b_at + 2u));
                        }
                        {
                            uint b_at = (v4 * 16u + v5 + 12u) >> 2;
                            v34 = PfxWord(point_lights, uint(b_at + 0u));
                        }
                        {
                            uint b_at = (v10 * 16u + v11 + 12u) >> 2;
                            v33 = PfxWord(point_lights, uint(b_at + 0u));
                        }
                        v12 = abs_diff(0x2u, 0x0u) + v10;
                        v13 = v11;
                        {
                            uint b_at = (v12 * 16u + v13) >> 2;
                            v10 = PfxWord(point_lights, uint(b_at + 0u));
                        }
                        {
                            uint b_at = (v4 * 16u + v5) >> 2;
                            v4 = PfxWord(point_lights, uint(b_at + 0u));
                            v5 = PfxWord(point_lights, uint(b_at + 1u));
                            v6 = PfxWord(point_lights, uint(b_at + 2u));
                        }
                    }
                    {
                        uint r_out = s24 + 0x1u;
                        scc = ((int(s24) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0 ? 1u : 0u;
                        s24 = r_out;
                    }
                    if (exec_lo != 0u) {
                        v11 = u(f(v7) - f(v26));
                        v12 = u(f(v11) * f(v11));
                        v8 = u(f(v8) - f(v27));
                        v7 = u(f(v9) - f(v28));
                        v12 = u(f(v8) * f(v8) + f(v12));
                        v9 = u(f(v7) * f(v7) + f(v12));
                        v12 = u(sqrt(f(v9)));
                        v12 = u(f(v12) - f(v34));
                        v13 = u(f(v33) - f(v34));
                        v12 = u(max(0.0, f(v12)));
                        v13 = u(1.0 / f(v13));
                        v12 = u(f(v13) * f(v12));
                        v13 = u(f(v20) * f(v11));
                        v12 = u(min(1.0, f(v12)));
                        v9 = u(1.0 / sqrt(f(v9)));
                        v13 = u(f(v8) * f(v19) + f(v13));
                        v11 = u(log2(abs(f(v12))));
                        v9 = u(f(v24) * f(v9));
                        v13 = u(f(v7) * f(v18) + f(v13));
                        v8 = u(f(v10) * f(v11));
                        v7 = u(f(v9) * f(v13) + f(v23));
                        v8 = u(exp2(f(v8)));
                        v7 = u(max(0.0, f(v7)));
                        v7 = u(f(v7) * -f(v8) + f(v7));
                        v35 = u(f(v35) + f(v7));
                        v31 = u(f(v7) * f(v4) + f(v31));
                        v29 = u(f(v7) * f(v5) + f(v29));
                        v25 = u(f(v7) * f(v6) + f(v25));
                    }
                    if (true) { pc = 220; again_220 = true; }
                }
            }
        } while (again_220);
        s4 = PfxWord(pixel_constants, uint(62));
        exec_lo = s26;
        if (exec_lo != 0u) {
            v4 = u(max(0.0, f(v31)));
            v5 = u(max(0.0, f(v29)));
        }
        {
            uint c_out = exec_lo != 0u && (1.0 < f(s4)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v6 = u(max(0.0, f(v25)));
        }
        if (!((vcc_lo & 1u) == 0u)) {
            if (exec_lo != 0u) {
                v7 = u(f(0x3e991687u) * f(v16));
                v7 = u(f(v14) * f(0x3f1645a2u) + f(v7));
                v7 = u(f(v15) * f(0x3de978d5u) + f(v7));
                v8 = u(f(s4) * f(v35));
                v7 = u(f(v8) * f(v7));
                v9 = u(f(0xbe2cca2eu) * f(v16));
                v7 = u(floor(f(v7)));
                v8 = u(1.0 / f(s4));
                v11 = u(f(v14) * f(0xbea99ae9u) + f(v9));
                v10 = u(0.5 * f(v16));
                v7 = u(f(v7) * f(v8));
                v10 = u(f(v14) * f(0xbed65e89u) + f(v10));
            }
            vcc_lo = 0x3eb0331eu;
            if (exec_lo != 0u) {
                v11 = u(0.5 * f(v15) + f(v11));
                v9 = u(f(vcc_lo) * -f(v11) + f(v7));
                v10 = u(f(v15) * f(0xbda685dbu) + f(v10));
            }
            s4 = 0x3fe2d0e5u;
            vcc_hi = 0x3fb374bcu;
            vcc_lo = 0x3f36d1e1u;
            if (exec_lo != 0u) {
                v9 = u(clamp(f(vcc_lo) * -f(v10) + f(v9), 0.0, 1.0));
                v10 = u(clamp(f(vcc_hi) * f(v10) + f(v7), 0.0, 1.0));
                v7 = u(clamp(f(s4) * f(v11) + f(v7), 0.0, 1.0));
                v14 = u(f(v5) * f(v9));
                v16 = u(f(v4) * f(v10));
                v15 = u(f(v6) * f(v7));
            }
        } else {
            if (exec_lo != 0u) {
                v7 = u(f(v16) * f(v35));
                v8 = u(f(v14) * f(v35));
                v9 = u(f(v15) * f(v35));
                v16 = u(f(v7) * f(v4));
                v14 = u(f(v8) * f(v5));
                v15 = u(f(v9) * f(v6));
            }
        }
    }
    if (exec_lo != 0u) {
        v0 = u(attr0.w);
        v1 = u(clamp(max(0.0, f(v32)), 0.0, 1.0));
        v0 = u(f(v0) * f(v1));
        v0 = u(f(s67) * f(v0));
    }
    {
        uint r_out = s51 & 0x400u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v4 = u(f(v0) * f(v17));
    }
    if (!(scc == 0u)) {
        {
            uint c_out = exec_lo != 0u && (f(s66) <= f(v4)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v4 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
        }
    }
    {
        uint r_out = s51 & 0x100u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (!(scc == 0u)) {
        {
            uint c_out = exec_lo != 0u && (f(s66) >= f(v4)) ? 1u : 0u;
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
            uint m_out = ((s64 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s64 = m_out;
            s65 = 0u;
        }
        if (scc == 0u) {
            exec_lo = 0u;
            if (exec_lo == 0u) discard;
            pfx_frag_depth = 1.0 - 0.0;
            return;
        }
    }
    {
        uint r_out = s51 & 0x8000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v0 = cvt_u32(f(v2));
            v1 = cvt_u32(f(v3));
            v2 = 0x0u;
        }
        s12 = PfxWord(pixel_constants, uint(60));
        s13 = PfxWord(pixel_constants, uint(61));
        s14 = PfxWord(pixel_constants, uint(43));
        if (exec_lo != 0u) {
            {
                float4 t_out = float4(1.0, 1.0, 1.0, 1.0) - PfxFetch(depth_texture, int2((float2(int2(int(v0), int(v1))) + 0.5) * fetch_scale), int(v2));
                v2 = u(t_out.x);
            }
            v1 = u(2.0 * f(v21) + -1.0);
            v0 = s13;
            v1 = u(f(s12) * f(v1) + f(v0));
            v1 = u(1.0 / f(v1));
            v2 = u(2.0 * f(v2) + -1.0);
            v0 = u(f(s12) * f(v2) + f(v0));
            v0 = u(1.0 / f(v0));
            v0 = u(f(v0) - f(v1));
        }
        {
            uint c_out = exec_lo != 0u && (f(s14) > f(v0)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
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
            {
                uint c_out = exec_lo != 0u && (0.0 >= f(v0)) ? 1u : 0u;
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
                uint m_out = ((s64 & 1u) & (~(vcc_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s64 = m_out;
                s65 = 0u;
            }
            if (scc == 0u) {
                exec_lo = 0u;
                if (exec_lo == 0u) discard;
                pfx_frag_depth = 1.0 - 0.0;
                return;
            }
            if (exec_lo != 0u) {
                v0 = u(f(v0) * f(v4));
                v1 = u(1.0 / f(s14));
                v4 = u(f(v0) * f(v1));
            }
        }
        exec_lo = s4;
    }
    s0 = PfxWord(pixel_constants, uint(36));
    if (exec_lo != 0u) {
        v0 = u(f(s0) * f(v16));
        v1 = u(f(s0) * f(v14));
        v2 = u(f(s0) * f(v15));
        v0 = u(f(v4) * f(v0));
        v1 = u(f(v4) * f(v1));
        v2 = u(f(v4) * f(v2));
        v0 = packHalf2x16(float2(f(v0), f(v1)));
        v1 = packHalf2x16(float2(f(v2), f(v4)));
    }
    exec_lo = s64;
    if (exec_lo != 0u) {
        v2 = 0x0u;
    }
    if (exec_lo == 0u) discard;
    pfx_frag_depth = 1.0 - f(v21);
    if (exec_lo == 0u) discard;
    color0 = float4(unpackHalf2x16(v0), unpackHalf2x16(v1));
    return;
    exec_lo = 0u;
    if (exec_lo == 0u) discard;
    pfx_frag_depth = 1.0 - 0.0;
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
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    o.depth = pfx_frag_depth;
    return o;
}
