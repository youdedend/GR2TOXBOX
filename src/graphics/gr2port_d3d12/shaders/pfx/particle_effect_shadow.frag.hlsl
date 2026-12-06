// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_effect_shadow.frag.
#include "common/pfx_common.hlsli"
cbuffer ParticleDrawPfxRoot : register(b1) {
    uint2 pfx_frame_words;
    uint pfx_base_instance;
    uint pfx_first_vertex;
};
#define pfx_frame_packet ArenaMake(pfx_frame_words.x, pfx_frame_words.y)
cbuffer ParticleDrawPassTextures : register(b2) {
    uint curve_texture;
    uint depth_texture;
    uint fog_texture;
    uint background_texture;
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
    float4 loc5 : TEXCOORD5;
    nointerpolation float4 loc6 : TEXCOORD6;
};
struct PfxPsOut {
    float4 color0 : SV_Target0;
    float depth : SV_Depth;
};
void PfxProgram() {
    ArenaRef draws_address = PfxLoadRef(pfx_frame_packet, 0u);
    ArenaRef particle_address = PfxLoadRef(pfx_frame_packet, 8u);
    ArenaRef emitter_address = PfxLoadRef(pfx_frame_packet, 16u);
    ArenaRef effect_address = PfxLoadRef(pfx_frame_packet, 24u);
    ArenaRef description_address = PfxLoadRef(pfx_frame_packet, 32u);
    ArenaRef material_address = PfxLoadRef(pfx_frame_packet, 40u);
    ArenaRef color_address = PfxLoadRef(pfx_frame_packet, 48u);
    ArenaRef light_address = PfxLoadRef(pfx_frame_packet, 56u);
    ArenaRef fog_address = PfxLoadRef(pfx_frame_packet, 64u);
    ArenaRef instance_address = PfxLoadRef(pfx_frame_packet, 72u);
    ArenaRef point_lights_address = PfxLoadRef(pfx_frame_packet, 80u);
    ArenaRef light_grid_address = PfxLoadRef(pfx_frame_packet, 88u);
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u, v36 = 0u, v37 = 0u, v38 = 0u, v39 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s3 = 0u, s8 = 0u, s9 = 0u, s10 = 0u, s11 = 0u;
    uint s12 = 0u, s13 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u;
    uint s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u;
    uint s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u;
    uint s36 = 0u, s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s48 = 0u;
    uint s49 = 0u, s50 = 0u, s51 = 0u, s52 = 0u, s53 = 0u, s54 = 0u, s55 = 0u, s56 = 0u;
    uint s57 = 0u, s58 = 0u, s59 = 0u, s64 = 0u, s65 = 0u, s66 = 0u, s67 = 0u, s68 = 0u;
    uint s69 = 0u, s70 = 0u, s71 = 0u, s72 = 0u, s73 = 0u, s74 = 0u, s75 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef material = material_address;
    ArenaRef draw_block = ArenaAdd(draws_address, draw_index * 1192u);
    ArenaRef pixel_constants = ArenaAdd(draws_address, draw_index * 1192u + 880u);
    uint color_map1 = PfxWord(draw_block, uint(292));
    uint color_map2 = PfxWord(draw_block, uint(293));
    uint color_map3 = PfxWord(draw_block, uint(294));
    uint color_map4 = PfxWord(draw_block, uint(295));
    uint texture0 = PfxWord(draw_block, uint(88));
    uint texture1 = PfxWord(draw_block, uint(89));
    uint texture2 = PfxWord(draw_block, uint(90));
    uint texture3 = PfxWord(draw_block, uint(91));
    float2 target_size = float2(PfxTexSize(depth_texture));
    v2 = u(pfx_frag_coord.x * f(PfxWord(draw_block, uint(64))) / target_size.x);
    v3 = u(pfx_frag_coord.y * f(PfxWord(draw_block, uint(65))) / target_size.y);
    v4 = u(1.0 - pfx_frag_coord.z);
    if (exec_lo != 0u) {
        v17 = 0x3f800000u;
    }
    m0 = s12;
    if (exec_lo != 0u) {
        v7 = u(attr2.x);
        v8 = u(f(v7) * f(v7));
        v6 = u(attr2.y);
    }
    s48 = PfxWord(pixel_constants, uint(64));
    s49 = PfxWord(pixel_constants, uint(65));
    s50 = PfxWord(pixel_constants, uint(66));
    s51 = PfxWord(pixel_constants, uint(67));
    if (exec_lo != 0u) {
        v5 = u(attr2.z);
        v8 = u(f(v6) * f(v6) + f(v8));
    }
    s66 = PfxWord(pixel_constants, uint(59));
    if (exec_lo != 0u) {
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
        v18 = u(f(v6) * f(v8));
        v21 = u(f(v5) * f(v8));
    }
    if (!(scc == 0u)) {
        s12 = PfxWord(pixel_constants, uint(38));
        s13 = PfxWord(pixel_constants, uint(39));
        if (exec_lo != 0u) {
            v5 = s12;
            v5 = u(f(s13) - f(v5));
            v5 = u(1.0 / f(v5));
            v6 = u(abs(f(v21)) * f(v5));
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
        v30 = u(attr4.z);
        v6 = s33;
        v29 = u(attr4.y);
        v5 = s32;
        v6 = u(f(s35) * f(v30) + f(v6));
        v6 = (v6 ^ 0x80000000u);
        v5 = u(f(s34) * f(v29) + f(v5));
        {
            float4 t_out = PfxSampleLod(color_map1, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
            v5 = u(t_out.x);
            v6 = u(t_out.y);
            v7 = u(t_out.z);
            v8 = u(t_out.w);
        }
    }
    s12 = PfxWord(pixel_constants, uint(0));
    s13 = PfxWord(pixel_constants, uint(1));
    s14 = PfxWord(pixel_constants, uint(2));
    s15 = PfxWord(pixel_constants, uint(3));
    s16 = PfxWord(pixel_constants, uint(4));
    s17 = PfxWord(pixel_constants, uint(5));
    s18 = PfxWord(pixel_constants, uint(6));
    s19 = PfxWord(pixel_constants, uint(7));
    s20 = PfxWord(pixel_constants, uint(8));
    s21 = PfxWord(pixel_constants, uint(9));
    s22 = PfxWord(pixel_constants, uint(10));
    s23 = PfxWord(pixel_constants, uint(11));
    s24 = PfxWord(pixel_constants, uint(12));
    s25 = PfxWord(pixel_constants, uint(13));
    s26 = PfxWord(pixel_constants, uint(14));
    s27 = PfxWord(pixel_constants, uint(15));
    if (exec_lo != 0u) {
        v13 = u(attr1.x);
        v19 = u(attr1.w);
        v9 = u(f(v13) * f(v13));
        v12 = u(attr1.y);
    }
    {
        uint c_out = exec_lo != 0u && (0.0 < f(v19)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v14 = u(f(v12) * f(v12) + f(v9));
        v10 = u(attr1.z);
        v15 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
    }
    {
        uint c_out = exec_lo != 0u && (0.0 > f(v19)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v16 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
        v14 = u(f(v10) * f(v10) + f(v14));
    }
    scc = int(0x0u) < int(s16) ? 1u : 0u;
    s68 = PfxWord(pixel_constants, uint(40));
    s69 = PfxWord(pixel_constants, uint(41));
    s70 = PfxWord(pixel_constants, uint(42));
    s71 = PfxWord(pixel_constants, uint(43));
    s72 = PfxWord(pixel_constants, uint(44));
    s73 = PfxWord(pixel_constants, uint(45));
    s74 = PfxWord(pixel_constants, uint(46));
    s75 = PfxWord(pixel_constants, uint(47));
    s67 = PfxWord(pixel_constants, uint(52));
    s52 = PfxWord(pixel_constants, uint(48));
    s53 = PfxWord(pixel_constants, uint(49));
    s54 = PfxWord(pixel_constants, uint(50));
    s55 = PfxWord(pixel_constants, uint(51));
    s36 = PfxWord(pixel_constants, uint(37));
    s12 = scc != 0u ? (exec_lo & 1u) : 0u;
    s13 = 0u;
    scc = int(s16) < int(0xdu) ? 1u : 0u;
    if (exec_lo != 0u) {
        v14 = u(1.0 / sqrt(f(v14)));
    }
    {
        uint c_out = exec_lo != 0u && (v16 > v15) ? 1u : 0u;
        if (exec_lo != 0u) v15 = v15 - v16;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v11 = u(attr2.w);
        v9 = u(attr3.x);
        v23 = u(f(v13) * f(v14));
        v22 = u(f(v12) * f(v14));
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    {
        uint m_out = ((s12 & 1u) & (vcc_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v24 = u(f(v10) * f(v14));
        v31 = u(float(int(v15)));
        v25 = u(f(0x42c80000u) * f(v11));
        v26 = u(f(0x42c80000u) * f(v9));
        v28 = u(f(0x3c23d70au) * f(v2));
        v27 = u(f(0x3c23d70au) * f(v3));
    }
    vcc_lo = vcc_lo;
    vcc_hi = vcc_hi;
    if (!((vcc_lo & 1u) == 0u)) {
        if (exec_lo != 0u) {
            v5 = u(log2(abs(f(v5))));
            v6 = u(log2(abs(f(v6))));
            v7 = u(log2(abs(f(v7))));
            v5 = u(f(s28) * f(v5));
            v6 = u(f(s28) * f(v6));
            v7 = u(f(s28) * f(v7));
            v5 = u(exp2(f(v5)));
            v6 = u(exp2(f(v6)));
            v7 = u(exp2(f(v7)));
        }
        scc = int(s16) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s20) * f(v5));
            v6 = u(f(s20) * f(v6));
            v5 = u(f(s20) * f(v7));
            v7 = u(f(s24) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(s48) + f(v9));
                v10 = u(f(s49) + f(v6));
                v13 = u(f(s50) + f(v5));
            }
            scc = int(s16) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v14 = v8;
                v15 = v10;
                v16 = v13;
                v33 = u(1.0 + f(v7));
                v11 = 0x0u;
                v12 = 0x0u;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v32 = u(f(s48) * f(v9));
                    v34 = u(f(s49) * f(v6));
                    v35 = u(f(s50) * f(v5));
                }
                scc = int(s16) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v14 = v32;
                    v15 = v34;
                    v16 = v35;
                    v33 = v7;
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v14 = v9;
                    }
                    scc = int(s16) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v15 = v6;
                        v16 = v5;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s16) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v14 = v8;
                            }
                            scc = int(s16) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v15 = v10;
                                v16 = v13;
                                v33 = 0x3f800000u;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v14 = v32;
                                }
                                scc = int(s16) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v15 = v34;
                                    v16 = v35;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v14 = v9;
                                    }
                                    scc = int(s16) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v15 = v6;
                                        v16 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s16) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s16) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s16) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v14 = 0x3f800000u;
                                                    }
                                                    scc = int(s16) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v15 = 0x3f800000u;
                                                        v16 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v33 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                            v14 = s48;
                                                            v15 = s49;
                                                            v16 = s50;
                                                        }
                                                    }
                                                } else {
                                                    if (exec_lo != 0u) {
                                                        v7 = u(f(0x3e87b6feu) * f(v9));
                                                        v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                        v33 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                    v33 = u(1.0 + f(v5));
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
                                                v33 = u(1.0 + f(v5));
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
                                v33 = 0x3f800000u;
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
                v33 = u(1.0 - f(v7));
                v14 = u(f(v9) * f(v7));
                v15 = u(f(v6) * f(v7));
                v16 = u(f(v5) * f(v7));
                v11 = 0x0u;
                v12 = 0x0u;
                v14 = u(f(s48) * f(v33) + f(v14));
                v15 = u(f(s49) * f(v33) + f(v15));
                v16 = u(f(s50) * f(v33) + f(v16));
                v33 = u(f(v7) * f(v7) + f(v33));
            }
        }
    } else {
        scc = int(s16) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            scc = int(s16) != int(0xeu) ? 1u : 0u;
            if (!(scc == 0u)) {
                scc = int(s16) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s16) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        if (exec_lo != 0u) {
                            v11 = 0x0u;
                        }
                        scc = int(s16) != int(0x11u) ? 1u : 0u;
                        if (exec_lo != 0u) {
                            v12 = 0x0u;
                            v14 = s48;
                            v15 = s49;
                            v16 = s50;
                            v33 = 0x3f800000u;
                        }
                        if (!(scc == 0u)) {
                            scc = int(s16) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s16) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    scc = int(s16) != int(0x14u) ? 1u : 0u;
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
                                            v6 = u(log2(abs(f(v6))));
                                            v8 = u(log2(abs(f(v5))));
                                            v6 = u(f(s28) * f(v6));
                                            v5 = u(exp2(f(v6)));
                                            v6 = u(f(s28) * f(v8));
                                            v6 = u(exp2(f(v6)));
                                            v6 = u(f(0x3e87b6feu) * f(v6));
                                            v5 = u(f(v5) * f(0x3f2b9479u) + f(v6));
                                            v6 = u(log2(abs(f(v7))));
                                            v6 = u(f(s28) * f(v6));
                                            v6 = u(exp2(f(v6)));
                                            v5 = u(f(v6) * f(0x3d834271u) + f(v5));
                                            v6 = s20;
                                            v6 = u(f(s66) * f(v6));
                                            v6 = u(f(s24) * f(v6));
                                            v6 = u(f(v6) * f(v17));
                                            v33 = u(f(v6) * f(v5));
                                            v5 = s36;
                                            v5 = u(f(s52) + f(v5));
                                            v6 = u(f(s54) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v33) < f(v6)) ? 1u
                                                : 0u;
                                            s42 = c_out;
                                            s43 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v33)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s68;
                                            v6 = s69;
                                            v7 = s70;
                                            v8 = s72;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s42 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s73;
                                            v10 = s74;
                                            v32 = 0x0u;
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
                                                v17 = s36;
                                                v17 = u(f(s53) + f(v17));
                                                v32 = u(f(s55) + f(v17));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v33) < f(v32))
                                                    ? 1u : 0u;
                                                s42 = c_out;
                                                s43 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v17) <=
                                                    f(v33)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v32 = 0x1u;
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
                                            s66 = 0x3f800000u;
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
                                                v13 = 0x3u * v32;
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
                                            s66 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v13 = 0x3u;
                                            }
                                            m0 = s16;
                                        }
                                        exec_lo = s12;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s20) * f(v28) + f(v25));
                                        v6 = u(f(s20) * f(v27) + f(v26));
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map1, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(s24) * f(v17));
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
                            } else {
                                if (exec_lo != 0u) {
                                    v5 = u(log2(abs(f(v5))));
                                    v6 = u(log2(abs(f(v6))));
                                    v5 = u(f(s28) * f(v5));
                                    v6 = u(f(s28) * f(v6));
                                    v5 = u(exp2(f(v5)));
                                    v6 = u(exp2(f(v6)));
                                    v5 = u(f(s20) * f(v5));
                                    v6 = u(f(s20) * f(v6));
                                    v29 = u(2.0 * f(v5) + f(v29));
                                    v30 = u(2.0 * f(v6) + f(v30));
                                    v29 = u(-1.0 + f(v29));
                                    v30 = u(-1.0 + f(v30));
                                }
                            }
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v8 = u(2.0 * f(v5) + -1.0);
                            v9 = u(f(v8) * f(v8));
                            v6 = u(2.0 * f(v6) + -1.0);
                            v5 = u(2.0 * f(v7) + -1.0);
                            v9 = u(f(v6) * f(v6) + f(v9));
                            v9 = u(f(v5) * f(v5) + f(v9));
                            v7 = u(1.0 / sqrt(f(v9)));
                            v7 = u(f(s20) * f(v7));
                            v11 = u(f(v18) * f(v24));
                            v10 = u(f(v21) * f(v23));
                            v8 = u(f(v7) * f(v8));
                            v11 = u(f(v22) * -f(v21) + f(v11));
                            v10 = u(f(v24) * -f(v20) + f(v10));
                            v9 = u(f(v23) * f(v8));
                            v6 = u(f(v7) * f(v6));
                            v11 = u(f(v19) * f(v11));
                            v8 = u(f(v22) * f(v8));
                            v10 = u(f(v19) * f(v10));
                            v5 = u(f(v7) * f(v5));
                            v9 = u(f(v6) * f(v11) + f(v9));
                            v8 = u(f(v6) * f(v10) + f(v8));
                            v9 = u(f(v5) * f(v20) + f(v9));
                            v8 = u(f(v5) * f(v18) + f(v8));
                            v6 = u(f(s67) * f(v9) + f(v2));
                            v7 = u(f(s67) * -f(v8) + f(v3));
                            v5 = u(f(s14) * f(v6));
                            v6 = u(f(s15) * f(v7));
                            {
                                float4 t_out = true ? float4(1.0, 1.0, 1.0, 1.0) :
                                    PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v14 = u(t_out.x);
                                v15 = u(t_out.y);
                                v16 = u(t_out.z);
                            }
                            v11 = 0x0u;
                            v12 = 0x0u;
                            v33 = 0x3f800000u;
                        }
                    }
                } else {
                    if (exec_lo != 0u) {
                        v9 = u(2.0 * f(v5) + -1.0);
                        v8 = u(f(v9) * f(v9));
                        v5 = u(2.0 * f(v6) + -1.0);
                        v7 = u(2.0 * f(v7) + -1.0);
                        v8 = u(f(v5) * f(v5) + f(v8));
                        v8 = u(f(v7) * f(v7) + f(v8));
                        v6 = u(1.0 / sqrt(f(v8)));
                        v8 = u(f(s20) * f(v6));
                        v11 = u(f(v18) * f(v24));
                        v6 = u(f(v8) * f(v9));
                        v13 = u(f(v21) * f(v23));
                        v11 = u(f(v22) * -f(v21) + f(v11));
                        v10 = u(f(v23) * f(v6));
                        v5 = u(f(v8) * f(v5));
                        v12 = u(f(v31) * f(v11));
                        v9 = u(f(v20) * f(v22));
                        v13 = u(f(v24) * -f(v20) + f(v13));
                        v14 = u(f(v12) * f(v5) + f(v10));
                        v7 = u(f(v8) * f(v7));
                        v8 = u(f(v22) * f(v6));
                        v11 = u(f(v31) * f(v13));
                        v9 = u(f(v23) * -f(v18) + f(v9));
                        v6 = u(f(v24) * f(v6));
                        v12 = u(f(v31) * f(v9));
                        v14 = u(f(v7) * f(v20) + f(v14));
                        v8 = u(f(v5) * f(v11) + f(v8));
                        v9 = u(f(v14) * f(v14));
                        v8 = u(f(v7) * f(v18) + f(v8));
                        v6 = u(f(v5) * f(v12) + f(v6));
                        v5 = u(f(v8) * f(v8) + f(v9));
                        v6 = u(f(v7) * f(v21) + f(v6));
                        v5 = u(f(v6) * f(v6) + f(v5));
                        v7 = u(1.0 / sqrt(f(v5)));
                        v20 = u(f(v7) * f(v14));
                        v18 = u(f(v7) * f(v8));
                        v21 = u(f(v7) * f(v6));
                        v11 = 0x0u;
                        v12 = 0x0u;
                        v14 = s48;
                        v15 = s49;
                        v16 = s50;
                        v33 = 0x3f800000u;
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v5 = u(log2(abs(f(v5))));
                    v6 = u(log2(abs(f(v6))));
                    v5 = u(f(s28) * f(v5));
                    v6 = u(f(s28) * f(v6));
                    v5 = u(exp2(f(v5)));
                    v6 = u(exp2(f(v6)));
                    v5 = u(f(s20) * f(v5));
                    v6 = u(f(s20) * f(v6));
                    v5 = u(2.0 * f(v5) + f(v29));
                    v6 = u(2.0 * f(v6) + f(v30));
                    v11 = u(-1.0 + f(v5));
                    v12 = u(-1.0 + f(v6));
                    v14 = s48;
                    v15 = s49;
                    v16 = s50;
                    v33 = 0x3f800000u;
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s28) * f(v5));
                v6 = s75;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s20) * f(v6));
                v4 = u(f(s75) + f(v4));
                v11 = 0x0u;
                v12 = 0x0u;
                v14 = s48;
                v15 = s49;
                v16 = s50;
                v33 = 0x3f800000u;
                v4 = u(f(v5) * f(v6) + f(v4));
            }
        }
    }
    if (exec_lo != 0u) {
        v6 = u(f(v12) + f(v30));
    }
    s56 = PfxWord(pixel_constants, uint(24));
    s57 = PfxWord(pixel_constants, uint(25));
    s58 = PfxWord(pixel_constants, uint(26));
    s59 = PfxWord(pixel_constants, uint(27));
    if (exec_lo != 0u) {
        v5 = u(f(v11) + f(v29));
    }
    scc = int(0x0u) < int(s17) ? 1u : 0u;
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
    s12 = scc != 0u ? (exec_lo & 1u) : 0u;
    s13 = 0u;
    scc = int(s17) < int(0xdu) ? 1u : 0u;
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
            v6 = u(log2(abs(f(v6))));
            v7 = u(log2(abs(f(v7))));
            v5 = u(f(s29) * f(v5));
            v6 = u(f(s29) * f(v6));
            v7 = u(f(s29) * f(v7));
            v5 = u(exp2(f(v5)));
            v6 = u(exp2(f(v6)));
            v7 = u(exp2(f(v7)));
        }
        scc = int(s17) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s21) * f(v5));
            v6 = u(f(s21) * f(v6));
            v5 = u(f(s21) * f(v7));
            v7 = u(f(s25) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v14) + f(v9));
                v10 = u(f(v15) + f(v6));
                v36 = u(f(v16) + f(v5));
            }
            scc = int(s17) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v11 = v8;
                v12 = v10;
                v13 = v36;
                v32 = u(f(v33) + f(v7));
                v34 = 0x0u;
                v35 = 0x0u;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v37 = u(f(v14) * f(v9));
                    v38 = u(f(v15) * f(v6));
                    v39 = u(f(v16) * f(v5));
                }
                scc = int(s17) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v11 = v37;
                    v12 = v38;
                    v13 = v39;
                    v32 = u(f(v33) * f(v7));
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v11 = v9;
                    }
                    scc = int(s17) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v12 = v6;
                        v13 = v5;
                        v32 = v7;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s17) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v11 = v8;
                            }
                            scc = int(s17) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v12 = v10;
                                v13 = v36;
                                v32 = v33;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v11 = v37;
                                }
                                scc = int(s17) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v12 = v38;
                                    v13 = v39;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v11 = v9;
                                    }
                                    scc = int(s17) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v12 = v6;
                                        v13 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s17) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s17) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s17) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v11 = 0x3f800000u;
                                                    }
                                                    scc = int(s17) != int(0xcu) ? 1u : 0u;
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
                                                        v32 = u(f(v33) * f(v5));
                                                        v11 = v14;
                                                        v12 = v15;
                                                        v13 = v16;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(v9) * f(0x3e87b6feu) + f(v33));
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
                                                v32 = u(f(v5) * f(v5) + f(v33));
                                                v11 = v14;
                                                v12 = v15;
                                                v13 = v16;
                                                v32 = u(f(v5) * -f(v33) + f(v32));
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
                                v32 = v33;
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
                v34 = 0x0u;
                v35 = 0x0u;
                v11 = u(f(v14) * f(v8) + f(v11));
                v12 = u(f(v15) * f(v8) + f(v12));
                v13 = u(f(v16) * f(v8) + f(v13));
                v32 = u(f(v33) * f(v8) + f(v32));
            }
        }
    } else {
        scc = int(s17) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            scc = int(s17) != int(0xeu) ? 1u : 0u;
            if (!(scc == 0u)) {
                scc = int(s17) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s17) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        if (exec_lo != 0u) {
                            v34 = 0x0u;
                        }
                        scc = int(s17) != int(0x11u) ? 1u : 0u;
                        if (exec_lo != 0u) {
                            v35 = 0x0u;
                            v11 = v14;
                            v12 = v15;
                            v13 = v16;
                            v32 = v33;
                        }
                        if (!(scc == 0u)) {
                            scc = int(s17) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s17) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    scc = int(s17) != int(0x14u) ? 1u : 0u;
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v36 = 0x0u;
                                        }
                                        s12 = exec_lo;
                                        s13 = 0u;
                                        s16 = exec_lo;
                                        s17 = 0u;
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v36) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v6 = u(log2(abs(f(v6))));
                                            v6 = u(f(s29) * f(v6));
                                            v6 = u(exp2(f(v6)));
                                            v5 = u(log2(abs(f(v5))));
                                            v5 = u(f(s29) * f(v5));
                                            v5 = u(exp2(f(v5)));
                                            v5 = u(f(0x3e87b6feu) * f(v5));
                                            v5 = u(f(v6) * f(0x3f2b9479u) + f(v5));
                                            v6 = u(log2(abs(f(v7))));
                                            v6 = u(f(s29) * f(v6));
                                            v6 = u(exp2(f(v6)));
                                            v5 = u(f(v6) * f(0x3d834271u) + f(v5));
                                            v6 = s25;
                                            v6 = u(f(s21) * f(v6));
                                            v6 = u(f(v6) * f(v33));
                                            v6 = u(f(s66) * f(v6));
                                            v6 = u(f(v6) * f(v17));
                                            v32 = u(f(v6) * f(v5));
                                            v5 = s36;
                                            v5 = u(f(s52) + f(v5));
                                            v6 = u(f(s54) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v32) < f(v6)) ? 1u
                                                : 0u;
                                            s20 = c_out;
                                            s21 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v32)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s68;
                                            v6 = s69;
                                            v7 = s70;
                                            v8 = s72;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s20 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s73;
                                            v10 = s74;
                                            v14 = 0x0u;
                                            v36 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v36) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = s36;
                                                v14 = u(f(s53) + f(v14));
                                                v15 = u(f(s55) + f(v14));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v32) < f(v15))
                                                    ? 1u : 0u;
                                                s20 = c_out;
                                                s21 = 0u;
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
                                            s66 = 0x3f800000u;
                                            {
                                                uint m_out = ((s16 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s16 = m_out;
                                                s17 = 0u;
                                            }
                                        }
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v36) ? 1u : 0u;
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
                                            bool again_92 = false;
                                            do {
                                                again_92 = false;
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
                                                        default: v13 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s20;
                                                if (scc != 0u) { pc = 92; again_92 = true; }
                                            } while (again_92);
                                            exec_lo = s16;
                                            if (exec_lo != 0u) {
                                                v17 = 0x3f800000u;
                                            }
                                            s66 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v36 = 0x3u;
                                            }
                                            m0 = s28;
                                        }
                                        exec_lo = s12;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s21) * f(v28) + f(v25));
                                        v6 = u(f(s21) * f(v27) + f(v26));
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map2, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(s25) * f(v33));
                                        v6 = u(f(v6) * f(v17));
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
                            } else {
                                if (exec_lo != 0u) {
                                    v5 = u(log2(abs(f(v5))));
                                    v6 = u(log2(abs(f(v6))));
                                    v5 = u(f(s29) * f(v5));
                                    v6 = u(f(s29) * f(v6));
                                    v5 = u(exp2(f(v5)));
                                    v6 = u(exp2(f(v6)));
                                    v5 = u(f(s21) * f(v5));
                                    v6 = u(f(s21) * f(v6));
                                    v29 = u(2.0 * f(v5) + f(v29));
                                    v30 = u(2.0 * f(v6) + f(v30));
                                    v29 = u(-1.0 + f(v29));
                                    v30 = u(-1.0 + f(v30));
                                }
                            }
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v8 = u(2.0 * f(v5) + -1.0);
                            v9 = u(f(v8) * f(v8));
                            v6 = u(2.0 * f(v6) + -1.0);
                            v5 = u(2.0 * f(v7) + -1.0);
                            v9 = u(f(v6) * f(v6) + f(v9));
                            v9 = u(f(v5) * f(v5) + f(v9));
                            v7 = u(1.0 / sqrt(f(v9)));
                            v7 = u(f(s21) * f(v7));
                            v11 = u(f(v18) * f(v24));
                            v10 = u(f(v21) * f(v23));
                            v8 = u(f(v7) * f(v8));
                            v11 = u(f(v22) * -f(v21) + f(v11));
                            v10 = u(f(v24) * -f(v20) + f(v10));
                            v9 = u(f(v23) * f(v8));
                            v6 = u(f(v7) * f(v6));
                            v11 = u(f(v19) * f(v11));
                            v8 = u(f(v22) * f(v8));
                            v10 = u(f(v19) * f(v10));
                            v5 = u(f(v7) * f(v5));
                            v9 = u(f(v6) * f(v11) + f(v9));
                            v8 = u(f(v6) * f(v10) + f(v8));
                            v9 = u(f(v5) * f(v20) + f(v9));
                            v8 = u(f(v5) * f(v18) + f(v8));
                            v6 = u(f(s67) * f(v9) + f(v2));
                            v7 = u(f(s67) * -f(v8) + f(v3));
                            v5 = u(f(s14) * f(v6));
                            v6 = u(f(s15) * f(v7));
                            {
                                float4 t_out = true ? float4(1.0, 1.0, 1.0, 1.0) :
                                    PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v11 = u(t_out.x);
                                v12 = u(t_out.y);
                                v13 = u(t_out.z);
                            }
                            v34 = 0x0u;
                            v35 = 0x0u;
                            v32 = 0x3f800000u;
                        }
                    }
                } else {
                    if (exec_lo != 0u) {
                        v5 = u(2.0 * f(v5) + -1.0);
                        v8 = u(f(v5) * f(v5));
                        v6 = u(2.0 * f(v6) + -1.0);
                        v7 = u(2.0 * f(v7) + -1.0);
                        v8 = u(f(v6) * f(v6) + f(v8));
                        v8 = u(f(v7) * f(v7) + f(v8));
                        v8 = u(1.0 / sqrt(f(v8)));
                        v10 = u(f(s21) * f(v8));
                        v9 = u(f(v10) * f(v5));
                        v5 = u(f(v10) * f(v7));
                        v7 = u(f(v10) * f(v6));
                        v10 = u(f(v18) * f(v24));
                        v10 = u(f(v22) * -f(v21) + f(v10));
                        v10 = u(f(v31) * f(v10));
                        v6 = u(f(v23) * f(v9));
                        v8 = u(f(v22) * f(v9));
                        v6 = u(f(v7) * f(v10) + f(v6));
                        v10 = u(f(v21) * f(v23));
                        v10 = u(f(v24) * -f(v20) + f(v10));
                        v10 = u(f(v31) * f(v10));
                        v12 = u(f(v24) * f(v9));
                        v6 = u(f(v5) * f(v20) + f(v6));
                        v8 = u(f(v7) * f(v10) + f(v8));
                        v10 = u(f(v20) * f(v22));
                        v10 = u(f(v23) * -f(v18) + f(v10));
                        v10 = u(f(v31) * f(v10));
                        v9 = u(f(v6) * f(v6));
                        v8 = u(f(v5) * f(v18) + f(v8));
                        v12 = u(f(v7) * f(v10) + f(v12));
                        v7 = u(f(v8) * f(v8) + f(v9));
                        v12 = u(f(v5) * f(v21) + f(v12));
                        v7 = u(f(v12) * f(v12) + f(v7));
                        v7 = u(1.0 / sqrt(f(v7)));
                        v20 = u(f(v7) * f(v6));
                        v18 = u(f(v7) * f(v8));
                        v21 = u(f(v7) * f(v12));
                        v34 = 0x0u;
                        v35 = 0x0u;
                        v11 = v14;
                        v12 = v15;
                        v13 = v16;
                        v32 = v33;
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v5 = u(log2(abs(f(v5))));
                    v6 = u(log2(abs(f(v6))));
                    v5 = u(f(s29) * f(v5));
                    v6 = u(f(s29) * f(v6));
                    v5 = u(exp2(f(v5)));
                    v6 = u(exp2(f(v6)));
                    v5 = u(f(s21) * f(v5));
                    v6 = u(f(s21) * f(v6));
                    v5 = u(2.0 * f(v5) + f(v29));
                    v6 = u(2.0 * f(v6) + f(v30));
                    v34 = u(-1.0 + f(v5));
                    v35 = u(-1.0 + f(v6));
                    v11 = v14;
                    v12 = v15;
                    v13 = v16;
                    v32 = v33;
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s29) * f(v5));
                v6 = s75;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s21) * f(v6));
                v4 = u(f(s75) + f(v4));
                v34 = 0x0u;
                v35 = 0x0u;
                v11 = v14;
                v12 = v15;
                v13 = v16;
                v32 = v33;
                v4 = u(f(v5) * f(v6) + f(v4));
            }
        }
    }
    if (exec_lo != 0u) {
        v6 = u(f(v35) + f(v30));
    }
    s56 = PfxWord(pixel_constants, uint(28));
    s57 = PfxWord(pixel_constants, uint(29));
    s58 = PfxWord(pixel_constants, uint(30));
    s59 = PfxWord(pixel_constants, uint(31));
    if (exec_lo != 0u) {
        v5 = u(f(v34) + f(v29));
    }
    scc = int(0x0u) < int(s18) ? 1u : 0u;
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
    s12 = scc != 0u ? (exec_lo & 1u) : 0u;
    s13 = 0u;
    scc = int(s18) < int(0xdu) ? 1u : 0u;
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
            v6 = u(log2(abs(f(v6))));
            v7 = u(log2(abs(f(v7))));
            v5 = u(f(s30) * f(v5));
            v6 = u(f(s30) * f(v6));
            v7 = u(f(s30) * f(v7));
            v5 = u(exp2(f(v5)));
            v6 = u(exp2(f(v6)));
            v7 = u(exp2(f(v7)));
        }
        scc = int(s18) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s22) * f(v5));
            v6 = u(f(s22) * f(v6));
            v5 = u(f(s22) * f(v7));
            v7 = u(f(s26) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v11) + f(v9));
                v10 = u(f(v12) + f(v6));
                v35 = u(f(v13) + f(v5));
            }
            scc = int(s18) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v14 = v8;
                v15 = v10;
                v16 = v35;
                v31 = u(f(v32) + f(v7));
                v34 = 0x0u;
                v33 = 0x0u;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v36 = u(f(v11) * f(v9));
                    v37 = u(f(v12) * f(v6));
                    v38 = u(f(v13) * f(v5));
                }
                scc = int(s18) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v14 = v36;
                    v15 = v37;
                    v16 = v38;
                    v31 = u(f(v32) * f(v7));
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v14 = v9;
                    }
                    scc = int(s18) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v15 = v6;
                        v16 = v5;
                        v31 = v7;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s18) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v14 = v8;
                            }
                            scc = int(s18) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v15 = v10;
                                v16 = v35;
                                v31 = v32;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v14 = v36;
                                }
                                scc = int(s18) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v15 = v37;
                                    v16 = v38;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v14 = v9;
                                    }
                                    scc = int(s18) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v15 = v6;
                                        v16 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s18) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s18) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s18) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v14 = 0x3f800000u;
                                                    }
                                                    scc = int(s18) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v15 = 0x3f800000u;
                                                        v16 = 0x3f800000u;
                                                        v31 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v31 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                        v31 = u(f(v32) * f(v5));
                                                        v14 = v11;
                                                        v15 = v12;
                                                        v16 = v13;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(v9) * f(0x3e87b6feu) + f(v32));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v31 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                v31 = u(f(v5) * f(v5) + f(v32));
                                                v14 = v11;
                                                v15 = v12;
                                                v16 = v13;
                                                v31 = u(f(v5) * -f(v32) + f(v31));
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
                                v31 = v32;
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
                v31 = u(f(v7) * f(v7));
                v34 = 0x0u;
                v33 = 0x0u;
                v14 = u(f(v11) * f(v8) + f(v14));
                v15 = u(f(v12) * f(v8) + f(v15));
                v16 = u(f(v13) * f(v8) + f(v16));
                v31 = u(f(v32) * f(v8) + f(v31));
            }
        }
    } else {
        scc = int(s18) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            scc = int(s18) != int(0xeu) ? 1u : 0u;
            if (!(scc == 0u)) {
                scc = int(s18) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s18) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        if (exec_lo != 0u) {
                            v34 = 0x0u;
                        }
                        scc = int(s18) != int(0x11u) ? 1u : 0u;
                        if (exec_lo != 0u) {
                            v33 = 0x0u;
                            v14 = v11;
                            v15 = v12;
                            v16 = v13;
                            v31 = v32;
                        }
                        if (!(scc == 0u)) {
                            scc = int(s18) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s18) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    scc = int(s18) != int(0x14u) ? 1u : 0u;
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v35 = 0x0u;
                                        }
                                        s12 = exec_lo;
                                        s13 = 0u;
                                        s16 = exec_lo;
                                        s17 = 0u;
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v35) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v6 = u(log2(abs(f(v6))));
                                            v6 = u(f(s30) * f(v6));
                                            v6 = u(exp2(f(v6)));
                                            v5 = u(log2(abs(f(v5))));
                                            v5 = u(f(s30) * f(v5));
                                            v5 = u(exp2(f(v5)));
                                            v5 = u(f(0x3e87b6feu) * f(v5));
                                            v5 = u(f(v6) * f(0x3f2b9479u) + f(v5));
                                            v6 = u(log2(abs(f(v7))));
                                            v6 = u(f(s30) * f(v6));
                                            v6 = u(exp2(f(v6)));
                                            v5 = u(f(v6) * f(0x3d834271u) + f(v5));
                                            v6 = s26;
                                            v6 = u(f(s22) * f(v6));
                                            v6 = u(f(v6) * f(v32));
                                            v6 = u(f(s66) * f(v6));
                                            v6 = u(f(v6) * f(v17));
                                            v31 = u(f(v6) * f(v5));
                                            v5 = s36;
                                            v5 = u(f(s52) + f(v5));
                                            v6 = u(f(s54) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v31) < f(v6)) ? 1u
                                                : 0u;
                                            s20 = c_out;
                                            s21 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v31)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s68;
                                            v6 = s69;
                                            v7 = s70;
                                            v8 = s72;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s20 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s73;
                                            v10 = s74;
                                            v11 = 0x0u;
                                            v35 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v35) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v11 = s36;
                                                v11 = u(f(s53) + f(v11));
                                                v12 = u(f(s55) + f(v11));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v31) < f(v12))
                                                    ? 1u : 0u;
                                                s20 = c_out;
                                                s21 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v11) <=
                                                    f(v31)) ? 1u : 0u;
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
                                            s66 = 0x3f800000u;
                                            {
                                                uint m_out = ((s16 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s16 = m_out;
                                                s17 = 0u;
                                            }
                                        }
                                        exec_lo = s16;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v35) ? 1u : 0u;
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
                                            bool again_145 = false;
                                            do {
                                                again_145 = false;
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
                                                        default: v16 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s20;
                                                if (scc != 0u) { pc = 145; again_145 = true; }
                                            } while (again_145);
                                            exec_lo = s16;
                                            if (exec_lo != 0u) {
                                                v17 = 0x3f800000u;
                                            }
                                            s66 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v35 = 0x3u;
                                            }
                                            m0 = s18;
                                        }
                                        exec_lo = s12;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s22) * f(v28) + f(v25));
                                        v6 = u(f(s22) * f(v27) + f(v26));
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map3, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(s26) * f(v32));
                                        v6 = u(f(v6) * f(v17));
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
                            } else {
                                if (exec_lo != 0u) {
                                    v5 = u(log2(abs(f(v5))));
                                    v6 = u(log2(abs(f(v6))));
                                    v5 = u(f(s30) * f(v5));
                                    v6 = u(f(s30) * f(v6));
                                    v5 = u(exp2(f(v5)));
                                    v6 = u(exp2(f(v6)));
                                    v5 = u(f(s22) * f(v5));
                                    v6 = u(f(s22) * f(v6));
                                    v29 = u(2.0 * f(v5) + f(v29));
                                    v30 = u(2.0 * f(v6) + f(v30));
                                    v29 = u(-1.0 + f(v29));
                                    v30 = u(-1.0 + f(v30));
                                }
                            }
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v8 = u(2.0 * f(v5) + -1.0);
                            v9 = u(f(v8) * f(v8));
                            v6 = u(2.0 * f(v6) + -1.0);
                            v5 = u(2.0 * f(v7) + -1.0);
                            v9 = u(f(v6) * f(v6) + f(v9));
                            v9 = u(f(v5) * f(v5) + f(v9));
                            v7 = u(1.0 / sqrt(f(v9)));
                            v7 = u(f(s22) * f(v7));
                            v11 = u(f(v18) * f(v24));
                            v10 = u(f(v21) * f(v23));
                            v8 = u(f(v7) * f(v8));
                            v11 = u(f(v22) * -f(v21) + f(v11));
                            v10 = u(f(v24) * -f(v20) + f(v10));
                            v9 = u(f(v23) * f(v8));
                            v6 = u(f(v7) * f(v6));
                            v11 = u(f(v19) * f(v11));
                            v8 = u(f(v22) * f(v8));
                            v10 = u(f(v19) * f(v10));
                            v5 = u(f(v7) * f(v5));
                            v9 = u(f(v6) * f(v11) + f(v9));
                            v8 = u(f(v6) * f(v10) + f(v8));
                            v9 = u(f(v5) * f(v20) + f(v9));
                            v8 = u(f(v5) * f(v18) + f(v8));
                            v6 = u(f(s67) * f(v9) + f(v2));
                            v7 = u(f(s67) * -f(v8) + f(v3));
                            v5 = u(f(s14) * f(v6));
                            v6 = u(f(s15) * f(v7));
                            {
                                float4 t_out = true ? float4(1.0, 1.0, 1.0, 1.0) :
                                    PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v14 = u(t_out.x);
                                v15 = u(t_out.y);
                                v16 = u(t_out.z);
                            }
                            v34 = 0x0u;
                            v33 = 0x0u;
                            v31 = 0x3f800000u;
                        }
                    }
                } else {
                    if (exec_lo != 0u) {
                        v5 = u(2.0 * f(v5) + -1.0);
                        v8 = u(f(v5) * f(v5));
                        v6 = u(2.0 * f(v6) + -1.0);
                        v7 = u(2.0 * f(v7) + -1.0);
                        v8 = u(f(v6) * f(v6) + f(v8));
                        v8 = u(f(v7) * f(v7) + f(v8));
                        v8 = u(1.0 / sqrt(f(v8)));
                        v10 = u(f(s22) * f(v8));
                        v9 = u(f(v10) * f(v5));
                        v5 = u(f(v10) * f(v7));
                        v7 = u(f(v10) * f(v6));
                        v10 = u(f(v18) * f(v24));
                        v10 = u(f(v22) * -f(v21) + f(v10));
                        v10 = u(f(v31) * f(v10));
                        v6 = u(f(v23) * f(v9));
                        v8 = u(f(v22) * f(v9));
                        v6 = u(f(v7) * f(v10) + f(v6));
                        v10 = u(f(v21) * f(v23));
                        v10 = u(f(v24) * -f(v20) + f(v10));
                        v10 = u(f(v31) * f(v10));
                        v15 = u(f(v24) * f(v9));
                        v6 = u(f(v5) * f(v20) + f(v6));
                        v8 = u(f(v7) * f(v10) + f(v8));
                        v10 = u(f(v20) * f(v22));
                        v10 = u(f(v23) * -f(v18) + f(v10));
                        v10 = u(f(v31) * f(v10));
                        v9 = u(f(v6) * f(v6));
                        v8 = u(f(v5) * f(v18) + f(v8));
                        v15 = u(f(v7) * f(v10) + f(v15));
                        v7 = u(f(v8) * f(v8) + f(v9));
                        v15 = u(f(v5) * f(v21) + f(v15));
                        v7 = u(f(v15) * f(v15) + f(v7));
                        v7 = u(1.0 / sqrt(f(v7)));
                        v20 = u(f(v7) * f(v6));
                        v18 = u(f(v7) * f(v8));
                        v21 = u(f(v7) * f(v15));
                        v34 = 0x0u;
                        v33 = 0x0u;
                        v14 = v11;
                        v15 = v12;
                        v16 = v13;
                        v31 = v32;
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v5 = u(log2(abs(f(v5))));
                    v6 = u(log2(abs(f(v6))));
                    v5 = u(f(s30) * f(v5));
                    v6 = u(f(s30) * f(v6));
                    v5 = u(exp2(f(v5)));
                    v6 = u(exp2(f(v6)));
                    v5 = u(f(s22) * f(v5));
                    v6 = u(f(s22) * f(v6));
                    v5 = u(2.0 * f(v5) + f(v29));
                    v6 = u(2.0 * f(v6) + f(v30));
                    v34 = u(-1.0 + f(v5));
                    v33 = u(-1.0 + f(v6));
                    v14 = v11;
                    v15 = v12;
                    v16 = v13;
                    v31 = v32;
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s30) * f(v5));
                v6 = s75;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s22) * f(v6));
                v4 = u(f(s75) + f(v4));
                v34 = 0x0u;
                v33 = 0x0u;
                v14 = v11;
                v15 = v12;
                v16 = v13;
                v31 = v32;
                v4 = u(f(v5) * f(v6) + f(v4));
            }
        }
    }
    if (exec_lo != 0u) {
        v6 = u(f(v33) + f(v30));
    }
    s56 = PfxWord(pixel_constants, uint(32));
    s57 = PfxWord(pixel_constants, uint(33));
    s58 = PfxWord(pixel_constants, uint(34));
    s59 = PfxWord(pixel_constants, uint(35));
    if (exec_lo != 0u) {
        v5 = u(f(v34) + f(v29));
    }
    scc = int(0x0u) < int(s19) ? 1u : 0u;
    if (exec_lo != 0u) {
        v8 = s57;
        v7 = s56;
        v8 = u(f(s59) * f(v6) + f(v8));
        v6 = (v8 ^ 0x80000000u);
        v5 = u(f(s58) * f(v5) + f(v7));
        {
            float4 t_out = PfxSampleLod(color_map4, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
            v5 = u(t_out.x);
            v6 = u(t_out.y);
            v7 = u(t_out.z);
            v8 = u(t_out.w);
        }
    }
    s12 = scc != 0u ? (exec_lo & 1u) : 0u;
    s13 = 0u;
    scc = int(s19) < int(0xdu) ? 1u : 0u;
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
            v6 = u(log2(abs(f(v6))));
            v7 = u(log2(abs(f(v7))));
            v5 = u(f(s31) * f(v5));
            v6 = u(f(s31) * f(v6));
            v7 = u(f(s31) * f(v7));
            v5 = u(exp2(f(v5)));
            v6 = u(exp2(f(v6)));
            v7 = u(exp2(f(v7)));
        }
        scc = int(s19) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s23) * f(v5));
            v6 = u(f(s23) * f(v6));
            v5 = u(f(s23) * f(v7));
            v7 = u(f(s27) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v14) + f(v9));
                v10 = u(f(v15) + f(v6));
                v18 = u(f(v16) + f(v5));
            }
            scc = int(s19) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v11 = v8;
                v12 = v10;
                v13 = v18;
                v29 = u(f(v31) + f(v7));
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v19 = u(f(v14) * f(v9));
                    v20 = u(f(v15) * f(v6));
                    v21 = u(f(v16) * f(v5));
                }
                scc = int(s19) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v11 = v19;
                    v12 = v20;
                    v13 = v21;
                    v29 = u(f(v31) * f(v7));
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v11 = v9;
                    }
                    scc = int(s19) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v12 = v6;
                        v13 = v5;
                        v29 = v7;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s19) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v11 = v8;
                            }
                            scc = int(s19) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v12 = v10;
                                v13 = v18;
                                v29 = v31;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v11 = v19;
                                }
                                scc = int(s19) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v12 = v20;
                                    v13 = v21;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v11 = v9;
                                    }
                                    scc = int(s19) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v12 = v6;
                                        v13 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s19) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s19) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s19) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v11 = 0x3f800000u;
                                                    }
                                                    scc = int(s19) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v12 = 0x3f800000u;
                                                        v13 = 0x3f800000u;
                                                        v29 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v29 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                        v29 = u(f(v31) * f(v5));
                                                        v11 = v14;
                                                        v12 = v15;
                                                        v13 = v16;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(v9) * f(0x3e87b6feu) + f(v31));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v29 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                v29 = u(f(v5) * f(v5) + f(v31));
                                                v11 = v14;
                                                v12 = v15;
                                                v13 = v16;
                                                v29 = u(f(v5) * -f(v31) + f(v29));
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
                                v29 = v31;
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
                v29 = u(f(v7) * f(v7));
                v11 = u(f(v14) * f(v8) + f(v11));
                v12 = u(f(v15) * f(v8) + f(v12));
                v13 = u(f(v16) * f(v8) + f(v13));
                v29 = u(f(v31) * f(v8) + f(v29));
            }
        }
    } else {
        scc = int(s19) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v11 = v14;
            }
            scc = int(s19) != int(0xeu) ? 1u : 0u;
            if (exec_lo != 0u) {
                v12 = v15;
                v13 = v16;
                v29 = v31;
            }
            if (!(scc == 0u)) {
                scc = int(s19) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s19) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s19) != int(0x11u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            scc = int(s19) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s19) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    scc = int(s19) != int(0x14u) ? 1u : 0u;
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v30 = 0x0u;
                                        }
                                        s10 = exec_lo;
                                        s11 = 0u;
                                        s12 = exec_lo;
                                        s13 = 0u;
                                        exec_lo = s12;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v30) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = u(log2(abs(f(v5))));
                                            v8 = u(f(s31) * f(v5));
                                            v9 = u(log2(abs(f(v6))));
                                            v5 = s27;
                                            v6 = u(exp2(f(v8)));
                                            v8 = u(f(s31) * f(v9));
                                            v7 = u(log2(abs(f(v7))));
                                            v5 = u(f(s23) * f(v5));
                                            v6 = u(f(0x3e87b6feu) * f(v6));
                                            v8 = u(exp2(f(v8)));
                                            v7 = u(f(s31) * f(v7));
                                            v5 = u(f(v5) * f(v31));
                                            v6 = u(f(v8) * f(0x3f2b9479u) + f(v6));
                                            v7 = u(exp2(f(v7)));
                                            v8 = u(f(s66) * f(v5));
                                            v5 = s36;
                                            v6 = u(f(v7) * f(0x3d834271u) + f(v6));
                                            v7 = u(f(v8) * f(v17));
                                            v5 = u(f(s52) + f(v5));
                                            v29 = u(f(v7) * f(v6));
                                            v6 = u(f(s54) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v29) < f(v6)) ? 1u
                                                : 0u;
                                            s14 = c_out;
                                            s15 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v29)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s68;
                                            v6 = s69;
                                            v7 = s70;
                                            v8 = s72;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s14 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s73;
                                            v10 = s74;
                                            v14 = 0x0u;
                                            v30 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s12;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v30) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = s36;
                                                v14 = u(f(s53) + f(v14));
                                                v15 = u(f(s55) + f(v14));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v29) < f(v15))
                                                    ? 1u : 0u;
                                                s14 = c_out;
                                                s15 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v14) <=
                                                    f(v29)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v14 = 0x1u;
                                                v17 = 0x3f800000u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) & (s14 & 1u));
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
                                            s66 = 0x3f800000u;
                                            {
                                                uint m_out = ((s12 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s12 = m_out;
                                                s13 = 0u;
                                            }
                                        }
                                        exec_lo = s12;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v30) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = 0x3u * v14;
                                            }
                                            s18 = m0;
                                            s12 = exec_lo;
                                            s13 = 0u;
                                            s14 = exec_lo;
                                            s15 = 0u;
                                            bool again_198 = false;
                                            do {
                                                again_198 = false;
                                                s19 = v14;
                                                {
                                                    uint c_out = exec_lo != 0u && (s19 == v14)
                                                        ? 1u : 0u;
                                                    s16 = c_out;
                                                    s17 = 0u;
                                                    exec_lo = c_out;
                                                }
                                                m0 = s19;
                                                {
                                                    uint m_out = ((s14 & 1u) & (~(s16 & 1u) & 1u));
                                                    scc = m_out != 0u ? 1u : 0u;
                                                    s14 = m_out;
                                                    s15 = 0u;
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
                                                        default: v13 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s14;
                                                if (scc != 0u) { pc = 198; again_198 = true; }
                                            } while (again_198);
                                            exec_lo = s12;
                                            if (exec_lo != 0u) {
                                                v17 = 0x3f800000u;
                                            }
                                            s66 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v30 = 0x3u;
                                            }
                                            m0 = s18;
                                        }
                                        exec_lo = s10;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s23) * f(v28) + f(v25));
                                        v6 = u(f(s23) * f(v27) + f(v26));
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map4, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(s27) * f(v31));
                                        v6 = u(f(v6) * f(v17));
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
                        }
                    } else {
                        if (exec_lo != 0u) {
                            v8 = u(2.0 * f(v5) + -1.0);
                            v9 = u(f(v8) * f(v8));
                            v6 = u(2.0 * f(v6) + -1.0);
                            v5 = u(2.0 * f(v7) + -1.0);
                            v9 = u(f(v6) * f(v6) + f(v9));
                            v9 = u(f(v5) * f(v5) + f(v9));
                            v7 = u(1.0 / sqrt(f(v9)));
                            v7 = u(f(s23) * f(v7));
                            v10 = u(f(v18) * f(v24));
                            v9 = u(f(v21) * f(v23));
                            v8 = u(f(v7) * f(v8));
                            v10 = u(f(v22) * -f(v21) + f(v10));
                            v9 = u(f(v24) * -f(v20) + f(v9));
                            v11 = u(f(v23) * f(v8));
                            v6 = u(f(v7) * f(v6));
                            v10 = u(f(v19) * f(v10));
                            v8 = u(f(v22) * f(v8));
                            v9 = u(f(v19) * f(v9));
                            v5 = u(f(v7) * f(v5));
                            v11 = u(f(v6) * f(v10) + f(v11));
                            v8 = u(f(v6) * f(v9) + f(v8));
                            v11 = u(f(v5) * f(v20) + f(v11));
                            v8 = u(f(v5) * f(v18) + f(v8));
                            v6 = u(f(s67) * f(v11) + f(v2));
                            v7 = u(f(s67) * -f(v8) + f(v3));
                            v5 = u(f(s14) * f(v6));
                            v6 = u(f(s15) * f(v7));
                            {
                                float4 t_out = true ? float4(1.0, 1.0, 1.0, 1.0) :
                                    PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v11 = u(t_out.x);
                                v12 = u(t_out.y);
                                v13 = u(t_out.z);
                            }
                            v29 = 0x3f800000u;
                        }
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s31) * f(v5));
                v6 = s75;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s23) * f(v6));
                v4 = u(f(s75) + f(v4));
                v11 = v14;
                v12 = v15;
                v13 = v16;
                v29 = v31;
                v4 = u(f(v5) * f(v6) + f(v4));
            }
        }
    }
    if (exec_lo != 0u) {
        v5 = u(attr0.w);
        v5 = u(f(s66) * f(v5));
        v5 = u(f(v5) * f(v17));
        v6 = u(clamp(max(0.0, f(v29)), 0.0, 1.0));
    }
    {
        uint r_out = s51 & 0x400u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v8 = u(f(v5) * f(v6));
    }
    if (!(scc == 0u)) {
        {
            uint c_out = exec_lo != 0u && (f(s36) <= f(v8)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v8 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
        }
    }
    {
        uint r_out = s51 & 0x100u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (!(scc == 0u)) {
        {
            uint c_out = exec_lo != 0u && (f(s36) >= f(v8)) ? 1u : 0u;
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
            v5 = cvt_u32(f(v2));
            v6 = cvt_u32(f(v3));
            v7 = 0x0u;
            {
                float4 t_out = float4(1.0, 1.0, 1.0, 1.0) - PfxFetch(depth_texture, int2((float2(int2(int(v5), int(v6))) + 0.5) * (target_size /
                    float2(f(PfxWord(draw_block, uint(64))), f(PfxWord(draw_block, uint(65)))))), int(v7));
                v5 = u(t_out.x);
            }
        }
        s16 = PfxWord(pixel_constants, uint(60));
        s17 = PfxWord(pixel_constants, uint(61));
        if (exec_lo != 0u) {
            v3 = u(2.0 * f(v4) + -1.0);
        }
        s18 = PfxWord(pixel_constants, uint(43));
        if (exec_lo != 0u) {
            v2 = s17;
            v3 = u(f(s16) * f(v3) + f(v2));
            v3 = u(1.0 / -f(v3));
            v5 = u(2.0 * f(v5) + -1.0);
            v2 = u(f(s16) * f(v5) + f(v2));
            v2 = u(1.0 / f(v2));
            v2 = u(f(v2) - f(v3));
        }
        {
            uint c_out = exec_lo != 0u && (f(s18) > f(v2)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s8 = s_old;
            s9 = 0u;
        }
        if (!(exec_lo == 0u)) {
            {
                uint c_out = exec_lo != 0u && (0.0 >= f(v2)) ? 1u : 0u;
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
                v2 = u(f(v2) * f(v8));
                v3 = u(1.0 / f(s18));
                v8 = u(f(v2) * f(v3));
            }
        }
        exec_lo = s8;
    }
    s8 = PfxWord(pixel_constants, uint(36));
    if (exec_lo != 0u) {
        v3 = u(attr0.x);
        v2 = u(attr0.y);
        v0 = u(attr0.z);
    }
    s0 = PfxWord(draw_block, uint(76));
    s1 = PfxWord(draw_block, uint(77));
    s2 = PfxWord(draw_block, uint(78));
    s3 = PfxWord(draw_block, uint(79));
    if (exec_lo != 0u) {
        v1 = u(f(s8) * f(v3));
        v3 = u(clamp(max(0.0, f(v11)), 0.0, 1.0));
        v2 = u(f(s8) * f(v2));
        v5 = u(clamp(max(0.0, f(v12)), 0.0, 1.0));
        v0 = u(f(s8) * f(v0));
        v6 = u(clamp(max(0.0, f(v13)), 0.0, 1.0));
        v1 = u(f(v1) * f(v3));
        v2 = u(f(v2) * f(v5));
        v3 = u(f(v0) * f(v6));
        v0 = u(f(v1) * f(v8));
        v1 = u(f(v2) * f(v8));
        v2 = u(f(v3) * f(v8));
        v3 = u(f(s3) * f(v8));
        v0 = packHalf2x16(float2(f(v0), f(v1)));
        v1 = packHalf2x16(float2(f(v2), f(v3)));
    }
    exec_lo = s64;
    if (exec_lo != 0u) {
        v2 = 0x0u;
    }
    if (exec_lo == 0u) discard;
    pfx_frag_depth = 1.0 - f(v4);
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
    attr2 = inp.loc3;
    attr3 = inp.loc4;
    attr4 = inp.loc5;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    o.depth = pfx_frag_depth;
    return o;
}
