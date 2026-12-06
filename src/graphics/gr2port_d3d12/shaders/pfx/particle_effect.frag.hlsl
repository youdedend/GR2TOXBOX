// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/particle_effect.frag.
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
static float4 attr5;
static float4 attr6;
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
    uint v40 = 0u, v41 = 0u, v42 = 0u;
    uint s0 = 0u, s1 = 0u, s2 = 0u, s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u, s8 = 0u;
    uint s9 = 0u, s10 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u;
    uint s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u;
    uint s30 = 0u, s32 = 0u, s33 = 0u, s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u;
    uint s39 = 0u, s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s46 = 0u;
    uint s47 = 0u, s48 = 0u, s49 = 0u, s52 = 0u, s53 = 0u, s54 = 0u, s55 = 0u, s56 = 0u;
    uint s57 = 0u, s58 = 0u, s59 = 0u, s60 = 0u, s61 = 0u, s62 = 0u, s63 = 0u, s68 = 0u;
    uint s69 = 0u, s70 = 0u, s71 = 0u, s72 = 0u, s73 = 0u, s74 = 0u, s75 = 0u, s76 = 0u;
    uint s77 = 0u, s78 = 0u, s79 = 0u, s80 = 0u, s81 = 0u, s82 = 0u, s83 = 0u, s84 = 0u;
    uint s85 = 0u, s86 = 0u, s87 = 0u, s88 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef material = material_address;
    ArenaRef point_lights = point_lights_address;
    ArenaRef light_grid = light_grid_address;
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
        v18 = 0x3f800000u;
    }
    m0 = s16;
    if (exec_lo != 0u) {
        v6 = u(attr3.x);
    }
    s52 = PfxWord(pixel_constants, uint(64));
    s53 = PfxWord(pixel_constants, uint(65));
    s54 = PfxWord(pixel_constants, uint(66));
    s55 = PfxWord(pixel_constants, uint(67));
    if (exec_lo != 0u) {
        v7 = u(f(v6) * f(v6));
        v5 = u(attr3.y);
        v17 = u(attr3.z);
    }
    s71 = PfxWord(pixel_constants, uint(59));
    if (exec_lo != 0u) {
        v7 = u(f(v5) * f(v5) + f(v7));
        v7 = u(f(v17) * f(v17) + f(v7));
        v7 = u(1.0 / sqrt(f(v7)));
    }
    {
        uint r_out = s55 & 0x200u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    s68 = exec_lo;
    s69 = 0u;
    if (exec_lo != 0u) {
        v22 = u(f(v6) * f(v7));
        v20 = u(f(v5) * f(v7));
        v19 = u(f(v17) * f(v7));
    }
    if (!(scc == 0u)) {
        s16 = PfxWord(pixel_constants, uint(38));
        s17 = PfxWord(pixel_constants, uint(39));
        if (exec_lo != 0u) {
            v5 = s16;
            v5 = u(f(s17) - f(v5));
            v5 = u(1.0 / f(v5));
            v6 = u(abs(f(v19)) * f(v5));
            v6 = u(clamp(-f(s16) * f(v5) + f(v6), 0.0, 1.0));
            v5 = u(f(v6) * f(v6));
            v6 = u(f(v6) * f(v5));
            v18 = u(f(0x40400000u) * f(v5));
            v18 = u(-2.0 * f(v6) + f(v18));
        }
    }
    s32 = PfxWord(pixel_constants, uint(16));
    s33 = PfxWord(pixel_constants, uint(17));
    s34 = PfxWord(pixel_constants, uint(18));
    s35 = PfxWord(pixel_constants, uint(19));
    s36 = PfxWord(pixel_constants, uint(20));
    s37 = PfxWord(pixel_constants, uint(21));
    s38 = PfxWord(pixel_constants, uint(22));
    s39 = PfxWord(pixel_constants, uint(23));
    if (exec_lo != 0u) {
        v34 = u(attr5.z);
        v33 = u(attr5.y);
        v6 = s37;
        v5 = s36;
        v6 = u(f(s39) * f(v34) + f(v6));
        v6 = (v6 ^ 0x80000000u);
        v5 = u(f(s38) * f(v33) + f(v5));
        {
            float4 t_out = PfxSampleLod(color_map1, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
            v5 = u(t_out.x);
            v6 = u(t_out.y);
            v7 = u(t_out.z);
            v8 = u(t_out.w);
        }
    }
    {
        uint r_out = s55 & 0x10000000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    s72 = PfxWord(pixel_constants, uint(0));
    s73 = PfxWord(pixel_constants, uint(1));
    s74 = PfxWord(pixel_constants, uint(2));
    s75 = PfxWord(pixel_constants, uint(3));
    s76 = PfxWord(pixel_constants, uint(4));
    s77 = PfxWord(pixel_constants, uint(5));
    s78 = PfxWord(pixel_constants, uint(6));
    s79 = PfxWord(pixel_constants, uint(7));
    s80 = PfxWord(pixel_constants, uint(8));
    s81 = PfxWord(pixel_constants, uint(9));
    s82 = PfxWord(pixel_constants, uint(10));
    s83 = PfxWord(pixel_constants, uint(11));
    s84 = PfxWord(pixel_constants, uint(12));
    s85 = PfxWord(pixel_constants, uint(13));
    s86 = PfxWord(pixel_constants, uint(14));
    s87 = PfxWord(pixel_constants, uint(15));
    scc = int(vcc_lo) != int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v13 = u(attr1.x);
        v27 = u(attr1.w);
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    if (exec_lo != 0u) {
        v12 = u(f(v13) * f(v13));
        v11 = u(attr1.y);
        v10 = u(attr1.z);
    }
    s36 = PfxWord(pixel_constants, uint(40));
    s37 = PfxWord(pixel_constants, uint(41));
    s38 = PfxWord(pixel_constants, uint(42));
    s39 = PfxWord(pixel_constants, uint(43));
    s40 = PfxWord(pixel_constants, uint(44));
    s41 = PfxWord(pixel_constants, uint(45));
    s42 = PfxWord(pixel_constants, uint(46));
    s43 = PfxWord(pixel_constants, uint(47));
    s88 = PfxWord(pixel_constants, uint(52));
    s56 = PfxWord(pixel_constants, uint(48));
    s57 = PfxWord(pixel_constants, uint(49));
    s58 = PfxWord(pixel_constants, uint(50));
    s59 = PfxWord(pixel_constants, uint(51));
    s70 = PfxWord(pixel_constants, uint(37));
    scc = int(0x0u) < int(s76) ? 1u : 0u;
    if (exec_lo != 0u) {
        v12 = u(f(v11) * f(v11) + f(v12));
        v14 = u(f(v10) * f(v10) + f(v12));
    }
    s16 = scc != 0u ? (exec_lo & 1u) : 0u;
    s17 = 0u;
    scc = int(s76) < int(0xdu) ? 1u : 0u;
    if (exec_lo != 0u) {
        v14 = u(1.0 / sqrt(f(v14)));
        v12 = u(attr3.w);
        v9 = u(attr4.x);
        v24 = u(f(v13) * f(v14));
        v25 = u(f(v11) * f(v14));
        v26 = u(f(v10) * f(v14));
        v29 = u(f(0x42c80000u) * f(v12));
        v30 = u(f(0x42c80000u) * f(v9));
        v32 = u(f(0x3c23d70au) * f(v2));
        v31 = u(f(0x3c23d70au) * f(v3));
        v9 = (vcc_lo & 1u) != 0u ? v5 : v6;
        v6 = (vcc_lo & 1u) != 0u ? v5 : v7;
    }
    {
        uint c_out = exec_lo != 0u && (0.0 < f(v27)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v7 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
    }
    {
        uint c_out = exec_lo != 0u && (0.0 > f(v27)) ? 1u : 0u;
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
        v28 = u(float(int(v7)));
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    {
        uint m_out = ((s16 & 1u) & (vcc_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (!((vcc_lo & 1u) == 0u)) {
        if (exec_lo != 0u) {
            v5 = u(log2(abs(f(v5))));
            v7 = u(log2(abs(f(v9))));
            v6 = u(log2(abs(f(v6))));
            v5 = u(f(s32) * f(v5));
            v7 = u(f(s32) * f(v7));
            v6 = u(f(s32) * f(v6));
            v5 = u(exp2(f(v5)));
            v7 = u(exp2(f(v7)));
            v10 = u(exp2(f(v6)));
        }
        scc = int(s76) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s80) * f(v5));
            v6 = u(f(s80) * f(v7));
            v5 = u(f(s80) * f(v10));
            v7 = u(f(s84) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(s52) + f(v9));
                v10 = u(f(s53) + f(v6));
                v13 = u(f(s54) + f(v5));
            }
            scc = int(s76) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v14 = v8;
                v15 = v10;
                v16 = v13;
                v36 = u(1.0 + f(v7));
                v23 = 0x0u;
                v21 = v4;
                v11 = 0x0u;
                v12 = 0x0u;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v35 = u(f(s52) * f(v9));
                    v37 = u(f(s53) * f(v6));
                    v38 = u(f(s54) * f(v5));
                }
                scc = int(s76) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v14 = v35;
                    v15 = v37;
                    v16 = v38;
                    v36 = v7;
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v14 = v9;
                    }
                    scc = int(s76) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v15 = v6;
                        v16 = v5;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s76) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v14 = v8;
                            }
                            scc = int(s76) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v15 = v10;
                                v16 = v13;
                                v36 = 0x3f800000u;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v14 = v35;
                                }
                                scc = int(s76) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v15 = v37;
                                    v16 = v38;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v14 = v9;
                                    }
                                    scc = int(s76) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v15 = v6;
                                        v16 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s76) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s76) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s76) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v14 = 0x3f800000u;
                                                    }
                                                    scc = int(s76) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v15 = 0x3f800000u;
                                                        v16 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v36 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                            v14 = s52;
                                                            v15 = s53;
                                                            v16 = s54;
                                                        }
                                                    }
                                                } else {
                                                    if (exec_lo != 0u) {
                                                        v7 = u(f(0x3e87b6feu) * f(v9));
                                                        v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                        v36 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                        v14 = s52;
                                                        v15 = s53;
                                                        v16 = s54;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(0x3e87b6feu) * f(v9));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                    v36 = u(1.0 + f(v5));
                                                    v14 = s52;
                                                    v15 = s53;
                                                    v16 = s54;
                                                }
                                            }
                                        } else {
                                            if (exec_lo != 0u) {
                                                v7 = u(f(0x3e87b6feu) * f(v9));
                                                v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                v5 = u(f(v5) * f(0x3d834271u) + f(v6));
                                                v5 = u(f(v5) * f(v5) + -f(v5));
                                                v36 = u(1.0 + f(v5));
                                                v14 = s52;
                                                v15 = s53;
                                                v16 = s54;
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
                                v36 = 0x3f800000u;
                                v14 = u(f(s52) * f(v8) + f(v14));
                                v15 = u(f(s53) * f(v8) + f(v15));
                                v16 = u(f(s54) * f(v8) + f(v16));
                            }
                        }
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v36 = u(1.0 - f(v7));
                v14 = u(f(v9) * f(v7));
                v15 = u(f(v6) * f(v7));
                v16 = u(f(v5) * f(v7));
                v23 = 0x0u;
                v21 = v4;
                v11 = 0x0u;
                v12 = 0x0u;
                v14 = u(f(s52) * f(v36) + f(v14));
                v15 = u(f(s53) * f(v36) + f(v15));
                v16 = u(f(s54) * f(v36) + f(v16));
                v36 = u(f(v7) * f(v7) + f(v36));
            }
        }
    } else {
        scc = int(s76) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            scc = int(s76) != int(0xeu) ? 1u : 0u;
            if (!(scc == 0u)) {
                scc = int(s76) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s76) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s76) != int(0x11u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            scc = int(s76) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s76) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v23 = 0x0u;
                                    }
                                    scc = int(s76) != int(0x14u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v21 = v4;
                                        v11 = 0x0u;
                                        v12 = 0x0u;
                                        v14 = s52;
                                        v15 = s53;
                                        v16 = s54;
                                        v36 = 0x3f800000u;
                                    }
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v13 = 0x0u;
                                        }
                                        s16 = exec_lo;
                                        s17 = 0u;
                                        s44 = exec_lo;
                                        s45 = 0u;
                                        exec_lo = s44;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v13) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = u(log2(abs(f(v5))));
                                            v5 = u(f(s32) * f(v5));
                                            v8 = u(log2(abs(f(v9))));
                                            v7 = u(exp2(f(v5)));
                                            v8 = u(f(s32) * f(v8));
                                            v9 = u(log2(abs(f(v6))));
                                            v5 = s80;
                                            v6 = u(f(0x3e87b6feu) * f(v7));
                                            v7 = u(exp2(f(v8)));
                                            v8 = u(f(s32) * f(v9));
                                            v5 = u(f(s71) * f(v5));
                                            v6 = u(f(v7) * f(0x3f2b9479u) + f(v6));
                                            v7 = u(exp2(f(v8)));
                                            v8 = u(f(s84) * f(v5));
                                            v5 = s70;
                                            v6 = u(f(v7) * f(0x3d834271u) + f(v6));
                                            v7 = u(f(v8) * f(v18));
                                            v5 = u(f(s56) + f(v5));
                                            v36 = u(f(v7) * f(v6));
                                            v6 = u(f(s58) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v36) < f(v6)) ? 1u
                                                : 0u;
                                            s46 = c_out;
                                            s47 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v36)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s36;
                                            v6 = s37;
                                            v7 = s38;
                                            v8 = s40;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s46 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s41;
                                            v10 = s42;
                                            v35 = 0x0u;
                                            v13 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s44;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v13) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v18 = s70;
                                                v18 = u(f(s57) + f(v18));
                                                v35 = u(f(s59) + f(v18));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v36) < f(v35))
                                                    ? 1u : 0u;
                                                s46 = c_out;
                                                s47 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v18) <=
                                                    f(v36)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v35 = 0x1u;
                                                v18 = 0x3f800000u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) & (s46 & 1u));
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
                                            s71 = 0x3f800000u;
                                            {
                                                uint m_out = ((s44 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s44 = m_out;
                                                s45 = 0u;
                                            }
                                        }
                                        exec_lo = s44;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v13) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v13 = 0x3u * v35;
                                            }
                                            s20 = m0;
                                            s44 = exec_lo;
                                            s45 = 0u;
                                            s46 = exec_lo;
                                            s47 = 0u;
                                            bool again_39 = false;
                                            do {
                                                again_39 = false;
                                                s24 = v13;
                                                {
                                                    uint c_out = exec_lo != 0u && (s24 == v13)
                                                        ? 1u : 0u;
                                                    s48 = c_out;
                                                    s49 = 0u;
                                                    exec_lo = c_out;
                                                }
                                                m0 = s24;
                                                {
                                                    uint m_out = ((s46 & 1u) & (~(s48 & 1u) & 1u));
                                                    scc = m_out != 0u ? 1u : 0u;
                                                    s46 = m_out;
                                                    s47 = 0u;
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
                                                        case 37u: v14 = v42;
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
                                                        case 36u: v15 = v42;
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
                                                        case 35u: v16 = v42;
                                                        break;
                                                        default: v16 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s46;
                                                if (scc != 0u) { pc = 39; again_39 = true; }
                                            } while (again_39);
                                            exec_lo = s44;
                                            if (exec_lo != 0u) {
                                                v18 = 0x3f800000u;
                                            }
                                            s71 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v13 = 0x3u;
                                            }
                                            m0 = s20;
                                        }
                                        exec_lo = s16;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s80) * f(v32) + f(v29));
                                        v6 = u(f(s80) * f(v31) + f(v30));
                                        v7 = u(f(s84) * f(v18));
                                        v18 = 0x3f800000u;
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map1, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v23 = 0x0u;
                                        v21 = v4;
                                        v11 = 0x0u;
                                        v12 = 0x0u;
                                        v14 = s52;
                                        v15 = s53;
                                        v16 = s54;
                                        v36 = 0x3f800000u;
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
                                        uint m_out = ((s68 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        s68 = m_out;
                                        s69 = 0u;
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
                                    v5 = u(f(s32) * f(v5));
                                    v6 = u(f(s32) * f(v6));
                                    v5 = u(exp2(f(v5)));
                                    v6 = u(exp2(f(v6)));
                                    v5 = u(f(s80) * f(v5));
                                    v6 = u(f(s80) * f(v6));
                                    v33 = u(2.0 * f(v5) + f(v33));
                                    v34 = u(2.0 * f(v6) + f(v34));
                                    v33 = u(-1.0 + f(v33));
                                    v34 = u(-1.0 + f(v34));
                                    v23 = 0x0u;
                                    v21 = v4;
                                    v11 = 0x0u;
                                    v12 = 0x0u;
                                    v14 = s52;
                                    v15 = s53;
                                    v16 = s54;
                                    v36 = 0x3f800000u;
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v5 = u(log2(abs(f(v5))));
                                v5 = u(f(s32) * f(v5));
                                v5 = u(exp2(f(v5)));
                                v23 = u(f(s80) * f(v5));
                                v21 = v4;
                                v11 = 0x0u;
                                v12 = 0x0u;
                                v14 = s52;
                                v15 = s53;
                                v16 = s54;
                                v36 = 0x3f800000u;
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
                            v6 = u(f(s80) * f(v6));
                            v11 = u(f(v20) * f(v26));
                            v10 = u(f(v19) * f(v24));
                            v8 = u(f(v6) * f(v8));
                            v11 = u(f(v25) * -f(v19) + f(v11));
                            v10 = u(f(v26) * -f(v22) + f(v10));
                            v9 = u(f(v24) * f(v8));
                            v7 = u(f(v6) * f(v7));
                            v11 = u(f(v27) * f(v11));
                            v8 = u(f(v25) * f(v8));
                            v10 = u(f(v27) * f(v10));
                            v5 = u(f(v6) * f(v5));
                            v9 = u(f(v7) * f(v11) + f(v9));
                            v8 = u(f(v7) * f(v10) + f(v8));
                            v9 = u(f(v5) * f(v22) + f(v9));
                            v8 = u(f(v5) * f(v20) + f(v8));
                            v6 = u(f(s88) * f(v9) + f(v2));
                            v7 = u(f(s88) * -f(v8) + f(v3));
                            v5 = u(f(s74) * f(v6));
                            v6 = u(f(s75) * f(v7));
                            {
                                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v14 = u(t_out.x);
                                v15 = u(t_out.y);
                                v16 = u(t_out.z);
                            }
                            v23 = 0x0u;
                            v21 = v4;
                            v11 = 0x0u;
                            v12 = 0x0u;
                            v36 = 0x3f800000u;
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
                        v8 = u(f(s80) * f(v6));
                        v11 = u(f(v20) * f(v26));
                        v6 = u(f(v8) * f(v10));
                        v13 = u(f(v19) * f(v24));
                        v11 = u(f(v25) * -f(v19) + f(v11));
                        v10 = u(f(v24) * f(v6));
                        v5 = u(f(v8) * f(v5));
                        v12 = u(f(v28) * f(v11));
                        v9 = u(f(v22) * f(v25));
                        v13 = u(f(v26) * -f(v22) + f(v13));
                        v14 = u(f(v12) * f(v5) + f(v10));
                        v7 = u(f(v8) * f(v7));
                        v8 = u(f(v25) * f(v6));
                        v11 = u(f(v28) * f(v13));
                        v9 = u(f(v24) * -f(v20) + f(v9));
                        v6 = u(f(v26) * f(v6));
                        v12 = u(f(v28) * f(v9));
                        v14 = u(f(v7) * f(v22) + f(v14));
                        v8 = u(f(v5) * f(v11) + f(v8));
                        v9 = u(f(v14) * f(v14));
                        v8 = u(f(v7) * f(v20) + f(v8));
                        v6 = u(f(v5) * f(v12) + f(v6));
                        v5 = u(f(v8) * f(v8) + f(v9));
                        v6 = u(f(v7) * f(v19) + f(v6));
                        v5 = u(f(v6) * f(v6) + f(v5));
                        v7 = u(1.0 / sqrt(f(v5)));
                        v22 = u(f(v7) * f(v14));
                        v20 = u(f(v7) * f(v8));
                        v19 = u(f(v7) * f(v6));
                        v23 = 0x0u;
                        v21 = v4;
                        v11 = 0x0u;
                        v12 = 0x0u;
                        v14 = s52;
                        v15 = s53;
                        v16 = s54;
                        v36 = 0x3f800000u;
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v5 = u(log2(abs(f(v5))));
                    v6 = u(log2(abs(f(v9))));
                    v5 = u(f(s32) * f(v5));
                    v6 = u(f(s32) * f(v6));
                    v5 = u(exp2(f(v5)));
                    v6 = u(exp2(f(v6)));
                    v5 = u(f(s80) * f(v5));
                    v6 = u(f(s80) * f(v6));
                    v5 = u(2.0 * f(v5) + f(v33));
                    v6 = u(2.0 * f(v6) + f(v34));
                    v11 = u(-1.0 + f(v5));
                    v12 = u(-1.0 + f(v6));
                    v23 = 0x0u;
                    v21 = v4;
                    v14 = s52;
                    v15 = s53;
                    v16 = s54;
                    v36 = 0x3f800000u;
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s32) * f(v5));
                v6 = s43;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s80) * f(v6));
                v21 = u(f(s43) + f(v4));
                v23 = 0x0u;
                v11 = 0x0u;
                v12 = 0x0u;
                v14 = s52;
                v15 = s53;
                v16 = s54;
                v36 = 0x3f800000u;
                v21 = u(f(v5) * f(v6) + f(v21));
            }
        }
    }
    if (exec_lo != 0u) {
        v6 = u(f(v12) + f(v34));
    }
    s60 = PfxWord(pixel_constants, uint(24));
    s61 = PfxWord(pixel_constants, uint(25));
    s62 = PfxWord(pixel_constants, uint(26));
    s63 = PfxWord(pixel_constants, uint(27));
    if (exec_lo != 0u) {
        v5 = u(f(v11) + f(v33));
    }
    {
        uint r_out = s55 & 0x20000000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    scc = int(vcc_lo) != int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v8 = s61;
        v7 = s60;
        v8 = u(f(s63) * f(v6) + f(v8));
        v6 = (v8 ^ 0x80000000u);
        v5 = u(f(s62) * f(v5) + f(v7));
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
    scc = int(0x0u) < int(s77) ? 1u : 0u;
    s16 = scc != 0u ? (exec_lo & 1u) : 0u;
    s17 = 0u;
    scc = int(s77) < int(0xdu) ? 1u : 0u;
    if (exec_lo != 0u) {
        v9 = (vcc_lo & 1u) != 0u ? v5 : v6;
        v6 = (vcc_lo & 1u) != 0u ? v5 : v7;
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    {
        uint m_out = ((s16 & 1u) & (vcc_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (!((vcc_lo & 1u) == 0u)) {
        if (exec_lo != 0u) {
            v5 = u(log2(abs(f(v5))));
            v7 = u(log2(abs(f(v9))));
            v6 = u(log2(abs(f(v6))));
            v5 = u(f(s33) * f(v5));
            v7 = u(f(s33) * f(v7));
            v6 = u(f(s33) * f(v6));
            v5 = u(exp2(f(v5)));
            v7 = u(exp2(f(v7)));
            v10 = u(exp2(f(v6)));
        }
        scc = int(s77) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s81) * f(v5));
            v6 = u(f(s81) * f(v7));
            v5 = u(f(s81) * f(v10));
            v7 = u(f(s85) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v14) + f(v9));
                v10 = u(f(v15) + f(v6));
                v39 = u(f(v16) + f(v5));
            }
            scc = int(s77) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v11 = v8;
                v12 = v10;
                v13 = v39;
                v35 = u(f(v36) + f(v7));
                v37 = 0x0u;
                v38 = 0x0u;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v40 = u(f(v14) * f(v9));
                    v41 = u(f(v15) * f(v6));
                    v42 = u(f(v16) * f(v5));
                }
                scc = int(s77) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v11 = v40;
                    v12 = v41;
                    v13 = v42;
                    v35 = u(f(v36) * f(v7));
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v11 = v9;
                    }
                    scc = int(s77) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v12 = v6;
                        v13 = v5;
                        v35 = v7;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s77) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v11 = v8;
                            }
                            scc = int(s77) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v12 = v10;
                                v13 = v39;
                                v35 = v36;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v11 = v40;
                                }
                                scc = int(s77) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v12 = v41;
                                    v13 = v42;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v11 = v9;
                                    }
                                    scc = int(s77) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v12 = v6;
                                        v13 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s77) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s77) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s77) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v11 = 0x3f800000u;
                                                    }
                                                    scc = int(s77) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v12 = 0x3f800000u;
                                                        v13 = 0x3f800000u;
                                                        v35 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v35 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                        v35 = u(f(v36) * f(v5));
                                                        v11 = v14;
                                                        v12 = v15;
                                                        v13 = v16;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(v9) * f(0x3e87b6feu) + f(v36));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v35 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                v35 = u(f(v5) * f(v5) + f(v36));
                                                v11 = v14;
                                                v12 = v15;
                                                v13 = v16;
                                                v35 = u(f(v5) * -f(v36) + f(v35));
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
                                v35 = v36;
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
                v35 = u(f(v7) * f(v7));
                v37 = 0x0u;
                v38 = 0x0u;
                v11 = u(f(v14) * f(v8) + f(v11));
                v12 = u(f(v15) * f(v8) + f(v12));
                v13 = u(f(v16) * f(v8) + f(v13));
                v35 = u(f(v36) * f(v8) + f(v35));
            }
        }
    } else {
        scc = int(s77) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            scc = int(s77) != int(0xeu) ? 1u : 0u;
            if (!(scc == 0u)) {
                scc = int(s77) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s77) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s77) != int(0x11u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            scc = int(s77) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s77) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v37 = 0x0u;
                                    }
                                    scc = int(s77) != int(0x14u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v38 = 0x0u;
                                        v11 = v14;
                                        v12 = v15;
                                        v13 = v16;
                                        v35 = v36;
                                    }
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v39 = 0x0u;
                                        }
                                        s16 = exec_lo;
                                        s17 = 0u;
                                        s20 = exec_lo;
                                        s21 = 0u;
                                        exec_lo = s20;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v39) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = u(log2(abs(f(v5))));
                                            v7 = u(f(s33) * f(v5));
                                            v8 = u(log2(abs(f(v9))));
                                            v5 = s85;
                                            v7 = u(exp2(f(v7)));
                                            v8 = u(f(s33) * f(v8));
                                            v6 = u(log2(abs(f(v6))));
                                            v5 = u(f(s81) * f(v5));
                                            v7 = u(f(0x3e87b6feu) * f(v7));
                                            v8 = u(exp2(f(v8)));
                                            v6 = u(f(s33) * f(v6));
                                            v5 = u(f(v5) * f(v36));
                                            v7 = u(f(v8) * f(0x3f2b9479u) + f(v7));
                                            v6 = u(exp2(f(v6)));
                                            v8 = u(f(s71) * f(v5));
                                            v5 = s70;
                                            v6 = u(f(v6) * f(0x3d834271u) + f(v7));
                                            v7 = u(f(v8) * f(v18));
                                            v5 = u(f(s56) + f(v5));
                                            v35 = u(f(v7) * f(v6));
                                            v6 = u(f(s58) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v35) < f(v6)) ? 1u
                                                : 0u;
                                            s24 = c_out;
                                            s25 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v35)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s36;
                                            v6 = s37;
                                            v7 = s38;
                                            v8 = s40;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s24 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s41;
                                            v10 = s42;
                                            v14 = 0x0u;
                                            v39 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s20;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v39) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = s70;
                                                v14 = u(f(s57) + f(v14));
                                                v15 = u(f(s59) + f(v14));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v35) < f(v15))
                                                    ? 1u : 0u;
                                                s24 = c_out;
                                                s25 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v14) <=
                                                    f(v35)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v14 = 0x1u;
                                                v18 = 0x3f800000u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) & (s24 & 1u));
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
                                            s71 = 0x3f800000u;
                                            {
                                                uint m_out = ((s20 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s20 = m_out;
                                                s21 = 0u;
                                            }
                                        }
                                        exec_lo = s20;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v39) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = 0x3u * v14;
                                            }
                                            s32 = m0;
                                            s20 = exec_lo;
                                            s21 = 0u;
                                            s24 = exec_lo;
                                            s25 = 0u;
                                            bool again_94 = false;
                                            do {
                                                again_94 = false;
                                                s33 = v14;
                                                {
                                                    uint c_out = exec_lo != 0u && (s33 == v14)
                                                        ? 1u : 0u;
                                                    s28 = c_out;
                                                    s29 = 0u;
                                                    exec_lo = c_out;
                                                }
                                                m0 = s33;
                                                {
                                                    uint m_out = ((s24 & 1u) & (~(s28 & 1u) & 1u));
                                                    scc = m_out != 0u ? 1u : 0u;
                                                    s24 = m_out;
                                                    s25 = 0u;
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
                                                        case 37u: v11 = v42;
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
                                                        case 36u: v12 = v42;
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
                                                        case 35u: v13 = v42;
                                                        break;
                                                        default: v13 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s24;
                                                if (scc != 0u) { pc = 94; again_94 = true; }
                                            } while (again_94);
                                            exec_lo = s20;
                                            if (exec_lo != 0u) {
                                                v18 = 0x3f800000u;
                                            }
                                            s71 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v39 = 0x3u;
                                            }
                                            m0 = s32;
                                        }
                                        exec_lo = s16;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s81) * f(v32) + f(v29));
                                        v6 = u(f(s81) * f(v31) + f(v30));
                                        v7 = u(f(s85) * f(v36));
                                        v37 = 0x0u;
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map2, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(v7) * f(v18));
                                        v18 = 0x3f800000u;
                                        v38 = 0x0u;
                                        v11 = v14;
                                        v12 = v15;
                                        v13 = v16;
                                        v35 = v36;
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
                                        uint m_out = ((s68 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        s68 = m_out;
                                        s69 = 0u;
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
                                    v5 = u(f(s33) * f(v5));
                                    v6 = u(f(s33) * f(v6));
                                    v5 = u(exp2(f(v5)));
                                    v6 = u(exp2(f(v6)));
                                    v5 = u(f(s81) * f(v5));
                                    v6 = u(f(s81) * f(v6));
                                    v33 = u(2.0 * f(v5) + f(v33));
                                    v34 = u(2.0 * f(v6) + f(v34));
                                    v33 = u(-1.0 + f(v33));
                                    v34 = u(-1.0 + f(v34));
                                    v37 = 0x0u;
                                    v38 = 0x0u;
                                    v11 = v14;
                                    v12 = v15;
                                    v13 = v16;
                                    v35 = v36;
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v5 = u(log2(abs(f(v5))));
                                v5 = u(f(s33) * f(v5));
                                v5 = u(exp2(f(v5)));
                                v23 = u(f(s81) * f(v5));
                                v37 = 0x0u;
                                v38 = 0x0u;
                                v11 = v14;
                                v12 = v15;
                                v13 = v16;
                                v35 = v36;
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
                            v6 = u(f(s81) * f(v6));
                            v11 = u(f(v20) * f(v26));
                            v10 = u(f(v19) * f(v24));
                            v8 = u(f(v6) * f(v8));
                            v11 = u(f(v25) * -f(v19) + f(v11));
                            v10 = u(f(v26) * -f(v22) + f(v10));
                            v9 = u(f(v24) * f(v8));
                            v7 = u(f(v6) * f(v7));
                            v11 = u(f(v27) * f(v11));
                            v8 = u(f(v25) * f(v8));
                            v10 = u(f(v27) * f(v10));
                            v5 = u(f(v6) * f(v5));
                            v9 = u(f(v7) * f(v11) + f(v9));
                            v8 = u(f(v7) * f(v10) + f(v8));
                            v9 = u(f(v5) * f(v22) + f(v9));
                            v8 = u(f(v5) * f(v20) + f(v8));
                            v6 = u(f(s88) * f(v9) + f(v2));
                            v7 = u(f(s88) * -f(v8) + f(v3));
                            v5 = u(f(s74) * f(v6));
                            v6 = u(f(s75) * f(v7));
                            {
                                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v11 = u(t_out.x);
                                v12 = u(t_out.y);
                                v13 = u(t_out.z);
                            }
                            v37 = 0x0u;
                            v38 = 0x0u;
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
                        v8 = u(f(s81) * f(v6));
                        v11 = u(f(v20) * f(v26));
                        v6 = u(f(v8) * f(v10));
                        v13 = u(f(v19) * f(v24));
                        v11 = u(f(v25) * -f(v19) + f(v11));
                        v10 = u(f(v24) * f(v6));
                        v5 = u(f(v8) * f(v5));
                        v12 = u(f(v28) * f(v11));
                        v9 = u(f(v22) * f(v25));
                        v13 = u(f(v26) * -f(v22) + f(v13));
                        v35 = u(f(v12) * f(v5) + f(v10));
                        v7 = u(f(v8) * f(v7));
                        v8 = u(f(v25) * f(v6));
                        v11 = u(f(v28) * f(v13));
                        v9 = u(f(v24) * -f(v20) + f(v9));
                        v6 = u(f(v26) * f(v6));
                        v12 = u(f(v28) * f(v9));
                        v35 = u(f(v7) * f(v22) + f(v35));
                        v8 = u(f(v5) * f(v11) + f(v8));
                        v9 = u(f(v35) * f(v35));
                        v8 = u(f(v7) * f(v20) + f(v8));
                        v6 = u(f(v5) * f(v12) + f(v6));
                        v5 = u(f(v8) * f(v8) + f(v9));
                        v6 = u(f(v7) * f(v19) + f(v6));
                        v5 = u(f(v6) * f(v6) + f(v5));
                        v7 = u(1.0 / sqrt(f(v5)));
                        v22 = u(f(v7) * f(v35));
                        v20 = u(f(v7) * f(v8));
                        v19 = u(f(v7) * f(v6));
                        v37 = 0x0u;
                        v38 = 0x0u;
                        v11 = v14;
                        v12 = v15;
                        v13 = v16;
                        v35 = v36;
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v5 = u(log2(abs(f(v5))));
                    v6 = u(log2(abs(f(v9))));
                    v5 = u(f(s33) * f(v5));
                    v6 = u(f(s33) * f(v6));
                    v5 = u(exp2(f(v5)));
                    v6 = u(exp2(f(v6)));
                    v5 = u(f(s81) * f(v5));
                    v6 = u(f(s81) * f(v6));
                    v5 = u(2.0 * f(v5) + f(v33));
                    v6 = u(2.0 * f(v6) + f(v34));
                    v37 = u(-1.0 + f(v5));
                    v38 = u(-1.0 + f(v6));
                    v11 = v14;
                    v12 = v15;
                    v13 = v16;
                    v35 = v36;
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s33) * f(v5));
                v6 = s43;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s81) * f(v6));
                v21 = u(f(s43) + f(v21));
                v37 = 0x0u;
                v38 = 0x0u;
                v11 = v14;
                v12 = v15;
                v13 = v16;
                v35 = v36;
                v21 = u(f(v5) * f(v6) + f(v21));
            }
        }
    }
    if (exec_lo != 0u) {
        v6 = u(f(v38) + f(v34));
    }
    s60 = PfxWord(pixel_constants, uint(28));
    s61 = PfxWord(pixel_constants, uint(29));
    s62 = PfxWord(pixel_constants, uint(30));
    s63 = PfxWord(pixel_constants, uint(31));
    if (exec_lo != 0u) {
        v5 = u(f(v37) + f(v33));
    }
    {
        uint r_out = s55 & 0x40000000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    scc = int(vcc_lo) != int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v8 = s61;
        v7 = s60;
        v8 = u(f(s63) * f(v6) + f(v8));
        v6 = (v8 ^ 0x80000000u);
        v5 = u(f(s62) * f(v5) + f(v7));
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
    scc = int(0x0u) < int(s78) ? 1u : 0u;
    s16 = scc != 0u ? (exec_lo & 1u) : 0u;
    s17 = 0u;
    scc = int(s78) < int(0xdu) ? 1u : 0u;
    if (exec_lo != 0u) {
        v9 = (vcc_lo & 1u) != 0u ? v5 : v6;
        v6 = (vcc_lo & 1u) != 0u ? v5 : v7;
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    {
        uint m_out = ((s16 & 1u) & (vcc_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (!((vcc_lo & 1u) == 0u)) {
        if (exec_lo != 0u) {
            v5 = u(log2(abs(f(v5))));
            v7 = u(log2(abs(f(v9))));
            v6 = u(log2(abs(f(v6))));
            v5 = u(f(s34) * f(v5));
            v7 = u(f(s34) * f(v7));
            v6 = u(f(s34) * f(v6));
            v5 = u(exp2(f(v5)));
            v7 = u(exp2(f(v7)));
            v10 = u(exp2(f(v6)));
        }
        scc = int(s78) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s82) * f(v5));
            v6 = u(f(s82) * f(v7));
            v5 = u(f(s82) * f(v10));
            v7 = u(f(s86) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v11) + f(v9));
                v10 = u(f(v12) + f(v6));
                v39 = u(f(v13) + f(v5));
            }
            scc = int(s78) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v14 = v8;
                v15 = v10;
                v16 = v39;
                v36 = u(f(v35) + f(v7));
                v37 = 0x0u;
                v38 = 0x0u;
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v40 = u(f(v11) * f(v9));
                    v41 = u(f(v12) * f(v6));
                    v42 = u(f(v13) * f(v5));
                }
                scc = int(s78) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v14 = v40;
                    v15 = v41;
                    v16 = v42;
                    v36 = u(f(v35) * f(v7));
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v14 = v9;
                    }
                    scc = int(s78) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v15 = v6;
                        v16 = v5;
                        v36 = v7;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s78) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v14 = v8;
                            }
                            scc = int(s78) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v15 = v10;
                                v16 = v39;
                                v36 = v35;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v14 = v40;
                                }
                                scc = int(s78) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v15 = v41;
                                    v16 = v42;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v14 = v9;
                                    }
                                    scc = int(s78) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v15 = v6;
                                        v16 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s78) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s78) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s78) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v14 = 0x3f800000u;
                                                    }
                                                    scc = int(s78) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v15 = 0x3f800000u;
                                                        v16 = 0x3f800000u;
                                                        v36 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v36 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                        v36 = u(f(v35) * f(v5));
                                                        v14 = v11;
                                                        v15 = v12;
                                                        v16 = v13;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(v9) * f(0x3e87b6feu) + f(v35));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v36 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                v36 = u(f(v5) * f(v5) + f(v35));
                                                v14 = v11;
                                                v15 = v12;
                                                v16 = v13;
                                                v36 = u(f(v5) * -f(v35) + f(v36));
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
                                v36 = v35;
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
                v36 = u(f(v7) * f(v7));
                v37 = 0x0u;
                v38 = 0x0u;
                v14 = u(f(v11) * f(v8) + f(v14));
                v15 = u(f(v12) * f(v8) + f(v15));
                v16 = u(f(v13) * f(v8) + f(v16));
                v36 = u(f(v35) * f(v8) + f(v36));
            }
        }
    } else {
        scc = int(s78) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            scc = int(s78) != int(0xeu) ? 1u : 0u;
            if (!(scc == 0u)) {
                scc = int(s78) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s78) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s78) != int(0x11u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            scc = int(s78) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s78) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v37 = 0x0u;
                                    }
                                    scc = int(s78) != int(0x14u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v38 = 0x0u;
                                        v14 = v11;
                                        v15 = v12;
                                        v16 = v13;
                                        v36 = v35;
                                    }
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v39 = 0x0u;
                                        }
                                        s16 = exec_lo;
                                        s17 = 0u;
                                        s20 = exec_lo;
                                        s21 = 0u;
                                        exec_lo = s20;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v39) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = u(log2(abs(f(v5))));
                                            v7 = u(f(s34) * f(v5));
                                            v8 = u(log2(abs(f(v9))));
                                            v5 = s86;
                                            v7 = u(exp2(f(v7)));
                                            v8 = u(f(s34) * f(v8));
                                            v6 = u(log2(abs(f(v6))));
                                            v5 = u(f(s82) * f(v5));
                                            v7 = u(f(0x3e87b6feu) * f(v7));
                                            v8 = u(exp2(f(v8)));
                                            v6 = u(f(s34) * f(v6));
                                            v5 = u(f(v5) * f(v35));
                                            v7 = u(f(v8) * f(0x3f2b9479u) + f(v7));
                                            v6 = u(exp2(f(v6)));
                                            v8 = u(f(s71) * f(v5));
                                            v5 = s70;
                                            v6 = u(f(v6) * f(0x3d834271u) + f(v7));
                                            v7 = u(f(v8) * f(v18));
                                            v5 = u(f(s56) + f(v5));
                                            v36 = u(f(v7) * f(v6));
                                            v6 = u(f(s58) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v36) < f(v6)) ? 1u
                                                : 0u;
                                            s24 = c_out;
                                            s25 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v36)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s36;
                                            v6 = s37;
                                            v7 = s38;
                                            v8 = s40;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s24 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s41;
                                            v10 = s42;
                                            v11 = 0x0u;
                                            v39 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s20;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v39) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v11 = s70;
                                                v11 = u(f(s57) + f(v11));
                                                v12 = u(f(s59) + f(v11));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v36) < f(v12))
                                                    ? 1u : 0u;
                                                s24 = c_out;
                                                s25 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v11) <=
                                                    f(v36)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v11 = 0x1u;
                                                v18 = 0x3f800000u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) & (s24 & 1u));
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
                                            s71 = 0x3f800000u;
                                            {
                                                uint m_out = ((s20 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s20 = m_out;
                                                s21 = 0u;
                                            }
                                        }
                                        exec_lo = s20;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v39) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v11 = 0x3u * v11;
                                            }
                                            s22 = m0;
                                            s20 = exec_lo;
                                            s21 = 0u;
                                            s24 = exec_lo;
                                            s25 = 0u;
                                            bool again_149 = false;
                                            do {
                                                again_149 = false;
                                                s26 = v11;
                                                {
                                                    uint c_out = exec_lo != 0u && (s26 == v11)
                                                        ? 1u : 0u;
                                                    s28 = c_out;
                                                    s29 = 0u;
                                                    exec_lo = c_out;
                                                }
                                                m0 = s26;
                                                {
                                                    uint m_out = ((s24 & 1u) & (~(s28 & 1u) & 1u));
                                                    scc = m_out != 0u ? 1u : 0u;
                                                    s24 = m_out;
                                                    s25 = 0u;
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
                                                        case 37u: v14 = v42;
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
                                                        case 36u: v15 = v42;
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
                                                        case 35u: v16 = v42;
                                                        break;
                                                        default: v16 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s24;
                                                if (scc != 0u) { pc = 149; again_149 = true; }
                                            } while (again_149);
                                            exec_lo = s20;
                                            if (exec_lo != 0u) {
                                                v18 = 0x3f800000u;
                                            }
                                            s71 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v39 = 0x3u;
                                            }
                                            m0 = s22;
                                        }
                                        exec_lo = s16;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s82) * f(v32) + f(v29));
                                        v6 = u(f(s82) * f(v31) + f(v30));
                                        v7 = u(f(s86) * f(v35));
                                        v37 = 0x0u;
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map3, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(v7) * f(v18));
                                        v18 = 0x3f800000u;
                                        v38 = 0x0u;
                                        v14 = v11;
                                        v15 = v12;
                                        v16 = v13;
                                        v36 = v35;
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
                                        uint m_out = ((s68 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        s68 = m_out;
                                        s69 = 0u;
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
                                    v5 = u(f(s34) * f(v5));
                                    v6 = u(f(s34) * f(v6));
                                    v5 = u(exp2(f(v5)));
                                    v6 = u(exp2(f(v6)));
                                    v5 = u(f(s82) * f(v5));
                                    v6 = u(f(s82) * f(v6));
                                    v33 = u(2.0 * f(v5) + f(v33));
                                    v34 = u(2.0 * f(v6) + f(v34));
                                    v33 = u(-1.0 + f(v33));
                                    v34 = u(-1.0 + f(v34));
                                    v37 = 0x0u;
                                    v38 = 0x0u;
                                    v14 = v11;
                                    v15 = v12;
                                    v16 = v13;
                                    v36 = v35;
                                }
                            }
                        } else {
                            if (exec_lo != 0u) {
                                v5 = u(log2(abs(f(v5))));
                                v5 = u(f(s34) * f(v5));
                                v5 = u(exp2(f(v5)));
                                v23 = u(f(s82) * f(v5));
                                v37 = 0x0u;
                                v38 = 0x0u;
                                v14 = v11;
                                v15 = v12;
                                v16 = v13;
                                v36 = v35;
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
                            v6 = u(f(s82) * f(v6));
                            v11 = u(f(v20) * f(v26));
                            v10 = u(f(v19) * f(v24));
                            v8 = u(f(v6) * f(v8));
                            v11 = u(f(v25) * -f(v19) + f(v11));
                            v10 = u(f(v26) * -f(v22) + f(v10));
                            v9 = u(f(v24) * f(v8));
                            v7 = u(f(v6) * f(v7));
                            v11 = u(f(v27) * f(v11));
                            v8 = u(f(v25) * f(v8));
                            v10 = u(f(v27) * f(v10));
                            v5 = u(f(v6) * f(v5));
                            v9 = u(f(v7) * f(v11) + f(v9));
                            v8 = u(f(v7) * f(v10) + f(v8));
                            v9 = u(f(v5) * f(v22) + f(v9));
                            v8 = u(f(v5) * f(v20) + f(v8));
                            v6 = u(f(s88) * f(v9) + f(v2));
                            v7 = u(f(s88) * -f(v8) + f(v3));
                            v5 = u(f(s74) * f(v6));
                            v6 = u(f(s75) * f(v7));
                            {
                                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v14 = u(t_out.x);
                                v15 = u(t_out.y);
                                v16 = u(t_out.z);
                            }
                            v37 = 0x0u;
                            v38 = 0x0u;
                            v36 = 0x3f800000u;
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
                        v8 = u(f(s82) * f(v6));
                        v14 = u(f(v20) * f(v26));
                        v6 = u(f(v8) * f(v10));
                        v16 = u(f(v19) * f(v24));
                        v14 = u(f(v25) * -f(v19) + f(v14));
                        v10 = u(f(v24) * f(v6));
                        v5 = u(f(v8) * f(v5));
                        v15 = u(f(v28) * f(v14));
                        v9 = u(f(v22) * f(v25));
                        v16 = u(f(v26) * -f(v22) + f(v16));
                        v36 = u(f(v15) * f(v5) + f(v10));
                        v7 = u(f(v8) * f(v7));
                        v8 = u(f(v25) * f(v6));
                        v14 = u(f(v28) * f(v16));
                        v9 = u(f(v24) * -f(v20) + f(v9));
                        v6 = u(f(v26) * f(v6));
                        v15 = u(f(v28) * f(v9));
                        v36 = u(f(v7) * f(v22) + f(v36));
                        v8 = u(f(v5) * f(v14) + f(v8));
                        v9 = u(f(v36) * f(v36));
                        v8 = u(f(v7) * f(v20) + f(v8));
                        v6 = u(f(v5) * f(v15) + f(v6));
                        v5 = u(f(v8) * f(v8) + f(v9));
                        v6 = u(f(v7) * f(v19) + f(v6));
                        v5 = u(f(v6) * f(v6) + f(v5));
                        v7 = u(1.0 / sqrt(f(v5)));
                        v22 = u(f(v7) * f(v36));
                        v20 = u(f(v7) * f(v8));
                        v19 = u(f(v7) * f(v6));
                        v37 = 0x0u;
                        v38 = 0x0u;
                        v14 = v11;
                        v15 = v12;
                        v16 = v13;
                        v36 = v35;
                    }
                }
            } else {
                if (exec_lo != 0u) {
                    v5 = u(log2(abs(f(v5))));
                    v6 = u(log2(abs(f(v9))));
                    v5 = u(f(s34) * f(v5));
                    v6 = u(f(s34) * f(v6));
                    v5 = u(exp2(f(v5)));
                    v6 = u(exp2(f(v6)));
                    v5 = u(f(s82) * f(v5));
                    v6 = u(f(s82) * f(v6));
                    v5 = u(2.0 * f(v5) + f(v33));
                    v6 = u(2.0 * f(v6) + f(v34));
                    v37 = u(-1.0 + f(v5));
                    v38 = u(-1.0 + f(v6));
                    v14 = v11;
                    v15 = v12;
                    v16 = v13;
                    v36 = v35;
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s34) * f(v5));
                v6 = s43;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s82) * f(v6));
                v21 = u(f(s43) + f(v21));
                v37 = 0x0u;
                v38 = 0x0u;
                v14 = v11;
                v15 = v12;
                v16 = v13;
                v36 = v35;
                v21 = u(f(v5) * f(v6) + f(v21));
            }
        }
    }
    if (exec_lo != 0u) {
        v6 = u(f(v38) + f(v34));
    }
    s60 = PfxWord(pixel_constants, uint(32));
    s61 = PfxWord(pixel_constants, uint(33));
    s62 = PfxWord(pixel_constants, uint(34));
    s63 = PfxWord(pixel_constants, uint(35));
    if (exec_lo != 0u) {
        v5 = u(f(v37) + f(v33));
    }
    {
        uint r_out = s55 & 0x80000000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    scc = int(vcc_lo) != int(0x0u) ? 1u : 0u;
    if (exec_lo != 0u) {
        v8 = s61;
        v7 = s60;
        v8 = u(f(s63) * f(v6) + f(v8));
        v6 = (v8 ^ 0x80000000u);
        v5 = u(f(s62) * f(v5) + f(v7));
        {
            float4 t_out = PfxSampleLod(color_map4, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
            v5 = u(t_out.x);
            v6 = u(t_out.y);
            v7 = u(t_out.z);
            v8 = u(t_out.w);
        }
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    scc = int(0x0u) < int(s79) ? 1u : 0u;
    s16 = scc != 0u ? (exec_lo & 1u) : 0u;
    s17 = 0u;
    scc = int(s79) < int(0xdu) ? 1u : 0u;
    if (exec_lo != 0u) {
        v9 = (vcc_lo & 1u) != 0u ? v5 : v6;
        v6 = (vcc_lo & 1u) != 0u ? v5 : v7;
    }
    vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
    vcc_hi = 0u;
    {
        uint m_out = ((s16 & 1u) & (vcc_lo & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    if (!((vcc_lo & 1u) == 0u)) {
        if (exec_lo != 0u) {
            v5 = u(log2(abs(f(v5))));
            v7 = u(log2(abs(f(v9))));
            v6 = u(log2(abs(f(v6))));
            v5 = u(f(s35) * f(v5));
            v7 = u(f(s35) * f(v7));
            v6 = u(f(s35) * f(v6));
            v5 = u(exp2(f(v5)));
            v7 = u(exp2(f(v7)));
            v10 = u(exp2(f(v6)));
        }
        scc = int(s79) != int(0x1u) ? 1u : 0u;
        if (exec_lo != 0u) {
            v9 = u(f(s83) * f(v5));
            v6 = u(f(s83) * f(v7));
            v5 = u(f(s83) * f(v10));
            v7 = u(f(s87) * f(v8));
        }
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v8 = u(f(v14) + f(v9));
                v10 = u(f(v15) + f(v6));
                v24 = u(f(v16) + f(v5));
            }
            scc = int(s79) != int(0x2u) ? 1u : 0u;
            if (exec_lo != 0u) {
                v11 = v8;
                v12 = v10;
                v13 = v24;
                v33 = u(f(v36) + f(v7));
            }
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v25 = u(f(v14) * f(v9));
                    v26 = u(f(v15) * f(v6));
                    v27 = u(f(v16) * f(v5));
                }
                scc = int(s79) != int(0x3u) ? 1u : 0u;
                if (exec_lo != 0u) {
                    v11 = v25;
                    v12 = v26;
                    v13 = v27;
                    v33 = u(f(v36) * f(v7));
                }
                if (!(scc == 0u)) {
                    if (exec_lo != 0u) {
                        v11 = v9;
                    }
                    scc = int(s79) != int(0x4u) ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v12 = v6;
                        v13 = v5;
                        v33 = v7;
                    }
                    if (!(scc == 0u)) {
                        scc = int(s79) != int(0x5u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            if (exec_lo != 0u) {
                                v11 = v8;
                            }
                            scc = int(s79) != int(0x6u) ? 1u : 0u;
                            if (exec_lo != 0u) {
                                v12 = v10;
                                v13 = v24;
                                v33 = v36;
                            }
                            if (!(scc == 0u)) {
                                if (exec_lo != 0u) {
                                    v11 = v25;
                                }
                                scc = int(s79) != int(0x7u) ? 1u : 0u;
                                if (exec_lo != 0u) {
                                    v12 = v26;
                                    v13 = v27;
                                }
                                if (!(scc == 0u)) {
                                    if (exec_lo != 0u) {
                                        v11 = v9;
                                    }
                                    scc = int(s79) != int(0x8u) ? 1u : 0u;
                                    if (exec_lo != 0u) {
                                        v12 = v6;
                                        v13 = v5;
                                    }
                                    if (!(scc == 0u)) {
                                        scc = int(s79) != int(0x9u) ? 1u : 0u;
                                        if (!(scc == 0u)) {
                                            scc = int(s79) != int(0xau) ? 1u : 0u;
                                            if (!(scc == 0u)) {
                                                scc = int(s79) != int(0xbu) ? 1u : 0u;
                                                if (!(scc == 0u)) {
                                                    if (exec_lo != 0u) {
                                                        v11 = 0x3f800000u;
                                                    }
                                                    scc = int(s79) != int(0xcu) ? 1u : 0u;
                                                    if (exec_lo != 0u) {
                                                        v12 = 0x3f800000u;
                                                        v13 = 0x3f800000u;
                                                        v33 = 0x3f800000u;
                                                    }
                                                    if (!(scc != 0u)) {
                                                        if (exec_lo != 0u) {
                                                            v7 = u(f(0x3e87b6feu) * f(v9));
                                                            v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                            v33 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                        v33 = u(f(v36) * f(v5));
                                                        v11 = v14;
                                                        v12 = v15;
                                                        v13 = v16;
                                                    }
                                                }
                                            } else {
                                                if (exec_lo != 0u) {
                                                    v7 = u(f(v9) * f(0x3e87b6feu) + f(v36));
                                                    v6 = u(f(v6) * f(0x3f2b9479u) + f(v7));
                                                    v33 = u(f(v5) * f(0x3d834271u) + f(v6));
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
                                                v33 = u(f(v5) * f(v5) + f(v36));
                                                v11 = v14;
                                                v12 = v15;
                                                v13 = v16;
                                                v33 = u(f(v5) * -f(v36) + f(v33));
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
                                v33 = v36;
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
                v33 = u(f(v7) * f(v7));
                v11 = u(f(v14) * f(v8) + f(v11));
                v12 = u(f(v15) * f(v8) + f(v12));
                v13 = u(f(v16) * f(v8) + f(v13));
                v33 = u(f(v36) * f(v8) + f(v33));
            }
        }
    } else {
        scc = int(s79) != int(0xdu) ? 1u : 0u;
        if (!(scc == 0u)) {
            if (exec_lo != 0u) {
                v11 = v14;
            }
            scc = int(s79) != int(0xeu) ? 1u : 0u;
            if (exec_lo != 0u) {
                v12 = v15;
                v13 = v16;
                v33 = v36;
            }
            if (!(scc == 0u)) {
                scc = int(s79) != int(0xfu) ? 1u : 0u;
                if (!(scc == 0u)) {
                    scc = int(s79) != int(0x10u) ? 1u : 0u;
                    if (!(scc == 0u)) {
                        scc = int(s79) != int(0x11u) ? 1u : 0u;
                        if (!(scc == 0u)) {
                            scc = int(s79) != int(0x12u) ? 1u : 0u;
                            if (!(scc == 0u)) {
                                scc = int(s79) != int(0x13u) ? 1u : 0u;
                                if (!(scc == 0u)) {
                                    scc = int(s79) != int(0x14u) ? 1u : 0u;
                                    if (!(scc != 0u)) {
                                        if (exec_lo != 0u) {
                                            v34 = 0x0u;
                                        }
                                        s16 = exec_lo;
                                        s17 = 0u;
                                        s20 = exec_lo;
                                        s21 = 0u;
                                        exec_lo = s20;
                                        {
                                            uint c_out = exec_lo != 0u && (0x0u >= v34) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = u(log2(abs(f(v5))));
                                            v7 = u(f(s35) * f(v5));
                                            v8 = u(log2(abs(f(v9))));
                                            v5 = s87;
                                            v7 = u(exp2(f(v7)));
                                            v8 = u(f(s35) * f(v8));
                                            v6 = u(log2(abs(f(v6))));
                                            v5 = u(f(s83) * f(v5));
                                            v7 = u(f(0x3e87b6feu) * f(v7));
                                            v8 = u(exp2(f(v8)));
                                            v6 = u(f(s35) * f(v6));
                                            v5 = u(f(v5) * f(v36));
                                            v7 = u(f(v8) * f(0x3f2b9479u) + f(v7));
                                            v6 = u(exp2(f(v6)));
                                            v8 = u(f(s71) * f(v5));
                                            v5 = s70;
                                            v6 = u(f(v6) * f(0x3d834271u) + f(v7));
                                            v7 = u(f(v8) * f(v18));
                                            v5 = u(f(s56) + f(v5));
                                            v33 = u(f(v7) * f(v6));
                                            v6 = u(f(s58) + f(v5));
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v33) < f(v6)) ? 1u
                                                : 0u;
                                            s22 = c_out;
                                            s23 = 0u;
                                        }
                                        {
                                            uint c_out = exec_lo != 0u && (f(v5) <= f(v33)) ?
                                                1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v5 = s36;
                                            v6 = s37;
                                            v7 = s38;
                                            v8 = s40;
                                        }
                                        {
                                            uint m_out = ((vcc_lo & 1u) & (s22 & 1u));
                                            scc = m_out != 0u ? 1u : 0u;
                                            vcc_lo = m_out;
                                            vcc_hi = 0u;
                                        }
                                        if (exec_lo != 0u) {
                                            v9 = s41;
                                            v10 = s42;
                                            v14 = 0x0u;
                                            v34 = (vcc_lo & 1u) != 0u ? 0x2u : 0x1u;
                                        }
                                        exec_lo = s20;
                                        {
                                            uint c_out = exec_lo != 0u && (0x1u >= v34) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = s70;
                                                v14 = u(f(s57) + f(v14));
                                                v15 = u(f(s59) + f(v14));
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v33) < f(v15))
                                                    ? 1u : 0u;
                                                s22 = c_out;
                                                s23 = 0u;
                                            }
                                            {
                                                uint c_out = exec_lo != 0u && (f(v14) <=
                                                    f(v33)) ? 1u : 0u;
                                                vcc_lo = c_out;
                                                vcc_hi = 0u;
                                            }
                                            if (exec_lo != 0u) {
                                                v14 = 0x1u;
                                                v18 = 0x3f800000u;
                                            }
                                            {
                                                uint m_out = ((vcc_lo & 1u) & (s22 & 1u));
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
                                            s71 = 0x3f800000u;
                                            {
                                                uint m_out = ((s20 & 1u) & (vcc_lo & 1u));
                                                scc = m_out != 0u ? 1u : 0u;
                                                s20 = m_out;
                                                s21 = 0u;
                                            }
                                        }
                                        exec_lo = s20;
                                        {
                                            uint c_out = exec_lo != 0u && (0x2u >= v34) ? 1u : 0u;
                                            vcc_lo = c_out;
                                            vcc_hi = 0u;
                                            exec_lo = c_out;
                                        }
                                        if (!((vcc_lo & 1u) == 0u)) {
                                            if (exec_lo != 0u) {
                                                v14 = 0x3u * v14;
                                            }
                                            s26 = m0;
                                            s20 = exec_lo;
                                            s21 = 0u;
                                            s22 = exec_lo;
                                            s23 = 0u;
                                            bool again_204 = false;
                                            do {
                                                again_204 = false;
                                                s27 = v14;
                                                {
                                                    uint c_out = exec_lo != 0u && (s27 == v14)
                                                        ? 1u : 0u;
                                                    s24 = c_out;
                                                    s25 = 0u;
                                                    exec_lo = c_out;
                                                }
                                                m0 = s27;
                                                {
                                                    uint m_out = ((s22 & 1u) & (~(s24 & 1u) & 1u));
                                                    scc = m_out != 0u ? 1u : 0u;
                                                    s22 = m_out;
                                                    s23 = 0u;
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
                                                        case 37u: v11 = v42;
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
                                                        case 36u: v12 = v42;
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
                                                        case 35u: v13 = v42;
                                                        break;
                                                        default: v13 = 0u;
                                                        break;
                                                    }
                                                }
                                                exec_lo = s22;
                                                if (scc != 0u) { pc = 204; again_204 = true; }
                                            } while (again_204);
                                            exec_lo = s20;
                                            if (exec_lo != 0u) {
                                                v18 = 0x3f800000u;
                                            }
                                            s71 = 0x3f800000u;
                                            if (exec_lo != 0u) {
                                                v34 = 0x3u;
                                            }
                                            m0 = s26;
                                        }
                                        exec_lo = s16;
                                    }
                                } else {
                                    if (exec_lo != 0u) {
                                        v5 = u(f(s83) * f(v32) + f(v29));
                                        v6 = u(f(s83) * f(v31) + f(v30));
                                        v7 = u(f(s87) * f(v36));
                                        {
                                            float4 t_out =
                                                PfxSampleLod(color_map4, SMP_LINEAR_REPEAT, float2(f(v5), f(v6)), 0.0);
                                            v5 = u(t_out.x);
                                        }
                                        v6 = u(f(v7) * f(v18));
                                        v18 = 0x3f800000u;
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
                                        uint m_out = ((s68 & 1u) & (~(exec_lo & 1u) & 1u));
                                        scc = m_out != 0u ? 1u : 0u;
                                        s68 = m_out;
                                        s69 = 0u;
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
                                v5 = u(f(s35) * f(v5));
                                v5 = u(exp2(f(v5)));
                                v23 = u(f(s83) * f(v5));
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
                            v6 = u(f(s83) * f(v6));
                            v9 = u(f(v20) * f(v26));
                            v10 = u(f(v19) * f(v24));
                            v8 = u(f(v6) * f(v8));
                            v9 = u(f(v25) * -f(v19) + f(v9));
                            v10 = u(f(v26) * -f(v22) + f(v10));
                            v11 = u(f(v24) * f(v8));
                            v7 = u(f(v6) * f(v7));
                            v9 = u(f(v27) * f(v9));
                            v8 = u(f(v25) * f(v8));
                            v10 = u(f(v27) * f(v10));
                            v5 = u(f(v6) * f(v5));
                            v11 = u(f(v7) * f(v9) + f(v11));
                            v8 = u(f(v7) * f(v10) + f(v8));
                            v11 = u(f(v5) * f(v22) + f(v11));
                            v8 = u(f(v5) * f(v20) + f(v8));
                            v6 = u(f(s88) * f(v11) + f(v2));
                            v7 = u(f(s88) * -f(v8) + f(v3));
                            v5 = u(f(s74) * f(v6));
                            v6 = u(f(s75) * f(v7));
                            {
                                float4 t_out = PfxSampleLod(background_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), 0.0);
                                v11 = u(t_out.x);
                                v12 = u(t_out.y);
                                v13 = u(t_out.z);
                            }
                            v33 = 0x3f800000u;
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
                        v8 = u(f(s83) * f(v6));
                        v14 = u(f(v20) * f(v26));
                        v6 = u(f(v8) * f(v10));
                        v16 = u(f(v19) * f(v24));
                        v14 = u(f(v25) * -f(v19) + f(v14));
                        v10 = u(f(v24) * f(v6));
                        v5 = u(f(v8) * f(v5));
                        v15 = u(f(v28) * f(v14));
                        v9 = u(f(v22) * f(v25));
                        v16 = u(f(v26) * -f(v22) + f(v16));
                        v27 = u(f(v15) * f(v5) + f(v10));
                        v7 = u(f(v8) * f(v7));
                        v8 = u(f(v25) * f(v6));
                        v14 = u(f(v28) * f(v16));
                        v9 = u(f(v24) * -f(v20) + f(v9));
                        v6 = u(f(v26) * f(v6));
                        v15 = u(f(v28) * f(v9));
                        v27 = u(f(v7) * f(v22) + f(v27));
                        v8 = u(f(v5) * f(v14) + f(v8));
                        v9 = u(f(v27) * f(v27));
                        v8 = u(f(v7) * f(v20) + f(v8));
                        v6 = u(f(v5) * f(v15) + f(v6));
                        v5 = u(f(v8) * f(v8) + f(v9));
                        v6 = u(f(v7) * f(v19) + f(v6));
                        v5 = u(f(v6) * f(v6) + f(v5));
                        v7 = u(1.0 / sqrt(f(v5)));
                        v22 = u(f(v7) * f(v27));
                        v20 = u(f(v7) * f(v8));
                        v19 = u(f(v7) * f(v6));
                    }
                }
            }
        } else {
            if (exec_lo != 0u) {
                v5 = u(log2(abs(f(v5))));
                v5 = u(f(s35) * f(v5));
                v6 = s43;
                v5 = u(exp2(f(v5)));
                v6 = u(-f(s83) * f(v6));
                v21 = u(f(s43) + f(v21));
                v11 = v14;
                v12 = v15;
                v13 = v16;
                v33 = v36;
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
        uint r_out = s55 & 0x20u;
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
            v7 = u(2.0 * f(v4) + -1.0);
        }
        s20 = PfxWord(pixel_constants, uint(52));
        s21 = PfxWord(pixel_constants, uint(53));
        s22 = PfxWord(pixel_constants, uint(54));
        s23 = PfxWord(pixel_constants, uint(55));
        s24 = PfxWord(pixel_constants, uint(56));
        s25 = PfxWord(pixel_constants, uint(57));
        s26 = PfxWord(pixel_constants, uint(58));
        s27 = PfxWord(pixel_constants, uint(59));
        s16 = PfxWord(pixel_constants, uint(60));
        s17 = PfxWord(pixel_constants, uint(61));
        s28 = PfxWord(pixel_constants, uint(68));
        s29 = PfxWord(pixel_constants, uint(69));
        if (exec_lo != 0u) {
            v4 = u(f(s75) * f(v3));
            v4 = u(f(0x42100000u) * f(v4));
            v4 = cvt_u32(f(v4));
            v6 = u(f(s24) * f(s24));
            v9 = s17;
            v8 = s16;
            v5 = u(f(s24) * f(v22));
            v6 = u(f(s25) * f(s25) + f(v6));
            v8 = u(f(s17) - f(v8));
            v9 = u(f(s16) * f(v7) + f(v9));
            v6 = u(f(s26) * f(s26) + f(v6));
            v7 = u(1.0 / f(v9));
            v8 = u(1.0 / f(v8));
            v5 = u(f(s25) * f(v20) + f(v5));
            v9 = u(1.0 / sqrt(f(v6)));
            v6 = u(f(v7) - f(v8));
            v5 = u(f(s26) * f(v19) + f(v5));
            v7 = u(f(v9) * f(v5));
            v24 = u(0.5 * f(s29));
            v25 = u(0.5 * -f(s29) + 1.0);
            v5 = u(log2(f(v6)));
            v6 = u(f(v25) * -f(v7) + f(v24));
            v8 = u(floor(f(v5)));
            v5 = u(f(s74) * f(v2));
            v6 = u(max(0.0, f(v6)));
            v7 = u(max(0.0, f(v7)));
            v8 = cvt_u32(f(v8));
            v5 = u(f(0x42700000u) * f(v5));
            v4 = 0x3cu * v4;
            v5 = cvt_u32(f(v5));
        }
        vcc_lo = 0x870u;
        if (exec_lo != 0u) {
            v6 = u(f(v7) * f(v23) + f(v6));
            v7 = uint(max(min(int(0x0u), int(v8)), min(max(int(0x0u), int(v8)), int(0x7u))));
            v6 = u(0.5 * f(v6) + 0.5);
            v7 = vcc_lo * v7;
        }
        {
            uint c_out = exec_lo != 0u && (v5 > 0xffffffffu - v4) ? 1u : 0u;
            if (exec_lo != 0u) v4 = v5 + v4;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v23 = u(f(v6) * f(v6));
        }
        {
            uint c_out = exec_lo != 0u && (v4 > 0xffffffffu - v7) ? 1u : 0u;
            if (exec_lo != 0u) v4 = v4 + v7;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v31 = u(f(s21) * f(v23));
            v27 = u(f(s22) * f(v23));
            v26 = u(f(s23) * f(v23));
            v32 = 0x30u * v4;
            v28 = u(attr4.z);
            v29 = u(attr4.w);
            v30 = u(attr5.x);
        }
        s30 = 0x0u;
        s32 = exec_lo;
        s33 = 0u;
        bool again_220 = false;
        do {
            again_220 = false;
            scc = s30 < s28 ? 1u : 0u;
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
                    v4 = abs_diff(s30, 0x0u) + v32;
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
                            v35 = PfxWord(point_lights, uint(b_at + 0u));
                        }
                        {
                            uint b_at = (v10 * 16u + v11 + 12u) >> 2;
                            v34 = PfxWord(point_lights, uint(b_at + 0u));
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
                        uint r_out = s30 + 0x1u;
                        scc = ((int(s30) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0 ? 1u : 0u;
                        s30 = r_out;
                    }
                    if (exec_lo != 0u) {
                        v11 = u(f(v7) - f(v28));
                        v12 = u(f(v11) * f(v11));
                        v8 = u(f(v8) - f(v29));
                        v7 = u(f(v9) - f(v30));
                        v12 = u(f(v8) * f(v8) + f(v12));
                        v9 = u(f(v7) * f(v7) + f(v12));
                        v12 = u(sqrt(f(v9)));
                        v12 = u(f(v12) - f(v35));
                        v13 = u(f(v34) - f(v35));
                        v12 = u(max(0.0, f(v12)));
                        v13 = u(1.0 / f(v13));
                        v12 = u(f(v13) * f(v12));
                        v13 = u(f(v22) * f(v11));
                        v12 = u(min(1.0, f(v12)));
                        v9 = u(1.0 / sqrt(f(v9)));
                        v13 = u(f(v8) * f(v20) + f(v13));
                        v11 = u(log2(abs(f(v12))));
                        v9 = u(f(v25) * f(v9));
                        v13 = u(f(v7) * f(v19) + f(v13));
                        v8 = u(f(v10) * f(v11));
                        v7 = u(f(v9) * f(v13) + f(v24));
                        v8 = u(exp2(f(v8)));
                        v7 = u(max(0.0, f(v7)));
                        v7 = u(f(v7) * -f(v8) + f(v7));
                        v23 = u(f(v23) + f(v7));
                        v31 = u(f(v7) * f(v4) + f(v31));
                        v27 = u(f(v7) * f(v5) + f(v27));
                        v26 = u(f(v7) * f(v6) + f(v26));
                    }
                    if (true) { pc = 220; again_220 = true; }
                }
            }
        } while (again_220);
        s8 = PfxWord(pixel_constants, uint(62));
        exec_lo = s32;
        if (exec_lo != 0u) {
            v4 = u(max(0.0, f(v31)));
            v5 = u(max(0.0, f(v27)));
        }
        {
            uint c_out = exec_lo != 0u && (1.0 < f(s8)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v6 = u(max(0.0, f(v26)));
        }
        if (!((vcc_lo & 1u) == 0u)) {
            if (exec_lo != 0u) {
                v7 = u(f(0x3e991687u) * f(v16));
                v7 = u(f(v14) * f(0x3f1645a2u) + f(v7));
                v7 = u(f(v15) * f(0x3de978d5u) + f(v7));
                v8 = u(f(s8) * f(v23));
                v7 = u(f(v8) * f(v7));
                v9 = u(f(0xbe2cca2eu) * f(v16));
                v7 = u(floor(f(v7)));
                v8 = u(1.0 / f(s8));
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
            s8 = 0x3fe2d0e5u;
            vcc_hi = 0x3fb374bcu;
            vcc_lo = 0x3f36d1e1u;
            if (exec_lo != 0u) {
                v9 = u(clamp(f(vcc_lo) * -f(v10) + f(v9), 0.0, 1.0));
                v10 = u(clamp(f(vcc_hi) * f(v10) + f(v7), 0.0, 1.0));
                v7 = u(clamp(f(s8) * f(v11) + f(v7), 0.0, 1.0));
                v14 = u(f(v5) * f(v9));
                v16 = u(f(v4) * f(v10));
                v15 = u(f(v6) * f(v7));
            }
        } else {
            if (exec_lo != 0u) {
                v7 = u(f(v16) * f(v23));
                v8 = u(f(v14) * f(v23));
                v9 = u(f(v15) * f(v23));
                v16 = u(f(v7) * f(v4));
                v14 = u(f(v8) * f(v5));
                v15 = u(f(v9) * f(v6));
            }
        }
    }
    if (exec_lo != 0u) {
        v4 = u(attr0.w);
        v5 = u(clamp(max(0.0, f(v33)), 0.0, 1.0));
        v4 = u(f(v4) * f(v5));
        v4 = u(f(s71) * f(v4));
    }
    {
        uint r_out = s55 & 0x400u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (exec_lo != 0u) {
        v8 = u(f(v4) * f(v18));
    }
    if (!(scc == 0u)) {
        {
            uint c_out = exec_lo != 0u && (f(s70) <= f(v8)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v8 = (vcc_lo & 1u) != 0u ? 0x3f800000u : 0x0u;
        }
    }
    {
        uint r_out = s55 & 0x100u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (!(scc == 0u)) {
        {
            uint c_out = exec_lo != 0u && (f(s70) >= f(v8)) ? 1u : 0u;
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
            uint m_out = ((s68 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s68 = m_out;
            s69 = 0u;
        }
        if (scc == 0u) {
            exec_lo = 0u;
            if (exec_lo == 0u) discard;
            pfx_frag_depth = 1.0 - 0.0;
            return;
        }
    }
    {
        uint r_out = s55 & 0x8000u;
        scc = r_out != 0u ? 1u : 0u;
        vcc_lo = r_out;
    }
    if (!(scc == 0u)) {
        if (exec_lo != 0u) {
            v4 = cvt_u32(f(v2));
            v5 = cvt_u32(f(v3));
            v6 = 0x0u;
        }
        s8 = PfxWord(pixel_constants, uint(60));
        s9 = PfxWord(pixel_constants, uint(61));
        if (exec_lo != 0u) {
            v3 = u(2.0 * f(v21) + -1.0);
        }
        s10 = PfxWord(pixel_constants, uint(43));
        if (exec_lo != 0u) {
            {
                float4 t_out = float4(1.0, 1.0, 1.0, 1.0) - PfxFetch(depth_texture, int2((float2(int2(int(v4), int(v5))) + 0.5) * (target_size /
                    float2(f(PfxWord(draw_block, uint(64))), f(PfxWord(draw_block, uint(65)))))), int(v6));
                v4 = u(t_out.x);
            }
            v2 = s9;
            v3 = u(f(s8) * f(v3) + f(v2));
            v3 = u(1.0 / f(v3));
            v4 = u(2.0 * f(v4) + -1.0);
            v2 = u(f(s8) * f(v4) + f(v2));
            v2 = u(1.0 / f(v2));
            v2 = u(f(v2) - f(v3));
        }
        {
            uint c_out = exec_lo != 0u && (f(s10) > f(v2)) ? 1u : 0u;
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
                uint m_out = ((s68 & 1u) & (~(vcc_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                s68 = m_out;
                s69 = 0u;
            }
            if (scc == 0u) {
                exec_lo = 0u;
                if (exec_lo == 0u) discard;
                pfx_frag_depth = 1.0 - 0.0;
                return;
            }
            if (exec_lo != 0u) {
                v2 = u(f(v2) * f(v8));
                v3 = u(1.0 / f(s10));
                v8 = u(f(v2) * f(v3));
            }
        }
        exec_lo = s8;
    }
    if (exec_lo != 0u) {
        v2 = u(attr6.y);
    }
    s4 = PfxWord(draw_block, uint(84));
    s5 = PfxWord(draw_block, uint(85));
    s6 = PfxWord(draw_block, uint(86));
    s7 = PfxWord(draw_block, uint(87));
    s0 = PfxWord(pixel_constants, uint(36));
    if (exec_lo != 0u) {
        v2 = abs_diff(s7, 0x0u) + v2;
        {
            uint b_at = (v2 * 560u + 528u) >> 2;
            v2 = PfxWord(material, uint(b_at + 0u));
        }
        v9 = u(f(s0) * f(v16));
        v10 = u(f(s0) * f(v14));
        v11 = u(f(s0) * f(v15));
        v4 = u(f(v8) * f(v9));
        v5 = u(f(v8) * f(v10));
        v3 = u(f(v8) * f(v11));
    }
    {
        uint c_out = exec_lo != 0u && (0xffffffffu != v2) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint s_in = (vcc_lo & 1u);
        uint s_old = exec_lo;
        exec_lo = (s_in & exec_lo);
        scc = exec_lo != 0u ? 1u : 0u;
        s16 = s_old;
        s17 = 0u;
    }
    if (!(exec_lo == 0u)) {
        if (exec_lo != 0u) {
            v3 = u(attr6.z);
            v13 = abs_diff(v2, 0x0u) + v3;
            v12 = u(attr2.x);
            {
                uint b_at = (v13 * 560u + 480u) >> 2;
                v0 = PfxWord(material, uint(b_at + 0u));
            }
            {
                uint b_at = (v13 * 560u + 48u) >> 2;
                v2 = PfxWord(material, uint(b_at + 0u));
                v3 = PfxWord(material, uint(b_at + 1u));
                v4 = PfxWord(material, uint(b_at + 2u));
                v5 = PfxWord(material, uint(b_at + 3u));
            }
            {
                uint b_at = (v13 * 560u) >> 2;
                v6 = PfxWord(material, uint(b_at + 0u));
                v7 = PfxWord(material, uint(b_at + 1u));
            }
            v14 = u(attr6.x);
        }
        {
            uint c_out = exec_lo != 0u && (0x0u < v0) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s18 = s_old;
            s19 = 0u;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v0 = abs_diff(v0, 0x0u) + v14;
                v1 = v0 >> (0xbu & 31u);
                v1 = v1 << (0x6u & 31u);
                v1 = u(float(v1));
                v6 = u(clamp(max(0.0, f(v12)), 0.0, 1.0));
                v7 = 0x7ffu & v0;
                v0 = u(f(v6) * f(0x427c0000u) + f(v1));
                v6 = u(float(v7));
                v7 = 0x3a000000u;
            }
            vcc_hi = 0x39800000u;
            if (exec_lo != 0u) {
                v1 = 0x3a800000u;
            }
            vcc_lo = 0x3a000000u;
            if (exec_lo != 0u) {
                v1 = u(clamp(f(v1) * f(v0) + f(vcc_lo), 0.0, 1.0));
                v0 = u(clamp(f(v7) * f(v6) + f(vcc_hi), 0.0, 1.0));
                {
                    float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                    v6 = u(t_out.x);
                    v7 = u(t_out.y);
                }
            }
        }
        exec_lo = s18;
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v8)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((vcc_lo & 1u) & (s18 & 1u));
            scc = m_out != 0u ? 1u : 0u;
            vcc_lo = m_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((s68 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s68 = m_out;
            s69 = 0u;
        }
        if (scc == 0u) {
            exec_lo = 0u;
            if (exec_lo == 0u) discard;
            pfx_frag_depth = 1.0 - 0.0;
            return;
        }
        if (exec_lo != 0u) {
            {
                uint b_at = (v13 * 560u + 492u) >> 2;
                v0 = PfxWord(material, uint(b_at + 0u));
            }
        }
        {
            uint c_out = exec_lo != 0u && (0x0u < v0) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s18 = s_old;
            s19 = 0u;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v0 = abs_diff(v0, 0x0u) + v14;
                v1 = v0 >> (0xbu & 31u);
                v1 = v1 << (0x6u & 31u);
                v1 = u(float(v1));
                v2 = u(clamp(max(0.0, f(v12)), 0.0, 1.0));
                v3 = 0x7ffu & v0;
                v0 = u(f(v2) * f(0x427c0000u) + f(v1));
                v2 = u(float(v3));
                v3 = 0x3a000000u;
            }
            vcc_hi = 0x39800000u;
            if (exec_lo != 0u) {
                v1 = 0x3a800000u;
            }
            vcc_lo = 0x3a000000u;
            if (exec_lo != 0u) {
                v1 = u(clamp(f(v1) * f(v0) + f(vcc_lo), 0.0, 1.0));
                v0 = u(clamp(f(v3) * f(v2) + f(vcc_hi), 0.0, 1.0));
                {
                    float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), 0.0);
                    v2 = u(t_out.x);
                    v3 = u(t_out.y);
                    v4 = u(t_out.z);
                    v5 = u(t_out.w);
                }
            }
        }
        exec_lo = s18;
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (!(f(v2) < f(vcc_lo))) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v0 = 0x3f800000u;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s0 = s_old;
            s1 = 0u;
        }
        if (!(exec_lo == 0u)) {
            vcc_lo = 0x3fffffffu;
            {
                uint c_out = exec_lo != 0u && (f(vcc_lo) < f(v2)) ? 1u : 0u;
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
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v0 = u(1.0 - f(v17));
                    v0 = u(log2(abs(f(v0))));
                    v0 = u(f(0x40a00000u) * f(v0));
                    v0 = u(exp2(f(v0)));
                    v2 = u(f(v0) + f(v5));
                    v1 = u(f(v4) - f(v3));
                    v2 = u(f(v5) * -f(v0) + f(v2));
                    v0 = u(f(v2) - f(v3));
                    v1 = u(1.0 / f(v1));
                    v1 = u(clamp(f(v1) * f(v0), 0.0, 1.0));
                    v0 = u(f(v1) * f(v1));
                    v1 = u(f(v1) * f(v0));
                    v0 = u(f(0x40400000u) * f(v0));
                    v0 = u(-2.0 * f(v1) + f(v0));
                    v0 = u(1.0 - f(v0));
                }
            }
            {
                uint m_out = ((vcc_lo & 1u) & (~(exec_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                exec_lo = m_out;
            }
            if (!(exec_lo == 0u)) {
                vcc_lo = 0x3f7ffffeu;
                {
                    uint c_out = exec_lo != 0u && (f(vcc_lo) < f(v2)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                    exec_lo = c_out;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v0 = u(f(v4) - f(v3));
                        v0 = u(1.0 / f(v0));
                        v1 = u(abs(f(v17)) + -f(v3));
                        v1 = u(clamp(f(v1) * f(v0), 0.0, 1.0));
                        v0 = u(f(v1) * f(v1));
                        v1 = u(f(v1) * f(v0));
                        v0 = u(f(0x40400000u) * f(v0));
                        v0 = u(-2.0 * f(v1) + f(v0));
                    }
                }
            }
        }
        exec_lo = s0;
        s2 = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (f(s2) > f(v0)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((vcc_lo & 1u) & (s0 & 1u));
            scc = m_out != 0u ? 1u : 0u;
            vcc_lo = m_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((s68 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s68 = m_out;
            s69 = 0u;
        }
        if (scc == 0u) {
            exec_lo = 0u;
            if (exec_lo == 0u) discard;
            pfx_frag_depth = 1.0 - 0.0;
            return;
        }
        {
            uint c_out = exec_lo != 0u && (f(s2) > f(v6)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v1 = u(f(0x3c23d70au) * f(v6));
            v1 = (vcc_lo & 1u) != 0u ? 0xbf800000u : v1;
        }
        {
            uint c_out = exec_lo != 0u && (0.0 < f(v1)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        if (exec_lo != 0u) {
            v0 = u(f(v0) * f(v8));
            v8 = v0;
        }
        {
            uint s_in = (vcc_lo & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s0 = s_old;
            s1 = 0u;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v8 = 0x0u;
            }
            {
                uint c_out = exec_lo != 0u && (!(f(v0) < f(v1))) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
                exec_lo = c_out;
            }
            vcc_lo = 0x3f7ffffeu;
            {
                uint c_out = exec_lo != 0u && (f(vcc_lo) <= f(v7)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v8 = (vcc_lo & 1u) != 0u ? 0x3f800000u : v0;
            }
        }
        exec_lo = s0;
        vcc_lo = 0x34000000u;
        {
            uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v8)) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((vcc_lo & 1u) & (s0 & 1u));
            scc = m_out != 0u ? 1u : 0u;
            vcc_lo = m_out;
            vcc_hi = 0u;
        }
        {
            uint m_out = ((s68 & 1u) & (~(vcc_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            s68 = m_out;
            s69 = 0u;
        }
        if (scc == 0u) {
            exec_lo = 0u;
            if (exec_lo == 0u) discard;
            pfx_frag_depth = 1.0 - 0.0;
            return;
        }
        if (exec_lo != 0u) {
            v4 = u(f(v8) * f(v9));
            v5 = u(f(v8) * f(v10));
            v3 = u(f(v8) * f(v11));
        }
    }
    exec_lo = s16;
    vcc_lo = 0x34000000u;
    {
        uint c_out = exec_lo != 0u && (f(vcc_lo) > f(v8)) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = ((vcc_lo & 1u) & (s16 & 1u));
        scc = m_out != 0u ? 1u : 0u;
        vcc_lo = m_out;
        vcc_hi = 0u;
    }
    {
        uint m_out = ((s68 & 1u) & (~(vcc_lo & 1u) & 1u));
        scc = m_out != 0u ? 1u : 0u;
        s68 = m_out;
        s69 = 0u;
    }
    if (scc == 0u) {
        exec_lo = 0u;
        if (exec_lo == 0u) discard;
        pfx_frag_depth = 1.0 - 0.0;
        return;
    }
    exec_lo = s68;
    if (exec_lo != 0u) {
        v0 = packHalf2x16(float2(f(v4), f(v5)));
        v1 = packHalf2x16(float2(f(v3), f(v8)));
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
    attr5 = inp.loc5;
    attr6 = inp.loc6;
    color0 = float4(0.0, 0.0, 0.0, 0.0);
    PfxProgram();
    PfxPsOut o;
    o.color0 = color0;
    o.depth = pfx_frag_depth;
    return o;
}
