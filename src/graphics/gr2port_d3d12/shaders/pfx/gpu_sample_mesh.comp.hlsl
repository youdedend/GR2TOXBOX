// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/gpu_sample_mesh.comp.
#include "common/pfx_common.hlsli"
cbuffer ParticleSimPfxRoot : register(b1) {
    uint2 vertices_address_words;
    uint2 description_address_words;
    uint2 particle_out_address_words;
    uint2 emitter_out_address_words;
    uint2 constants_address_words;
};
#define vertices_address ArenaMake(vertices_address_words.x, vertices_address_words.y)
#define description_address ArenaMake(description_address_words.x, description_address_words.y)
#define particle_out_address ArenaMake(particle_out_address_words.x, particle_out_address_words.y)
#define emitter_out_address ArenaMake(emitter_out_address_words.x, emitter_out_address_words.y)
#define constants_address ArenaMake(constants_address_words.x, constants_address_words.y)
static uint3 pfx_group_id;
static uint3 pfx_local_id;
static uint3 pfx_dispatch_id;
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u, v28 = 0u, v29 = 0u, v30 = 0u, v31 = 0u;
    uint v32 = 0u, v33 = 0u, v34 = 0u, v35 = 0u, v36 = 0u, v37 = 0u, v38 = 0u, v39 = 0u;
    uint v40 = 0u, v41 = 0u, v42 = 0u, v43 = 0u, v44 = 0u, v45 = 0u, v46 = 0u, v47 = 0u;
    uint v48 = 0u, v49 = 0u, v50 = 0u, v51 = 0u, v52 = 0u, v53 = 0u, v54 = 0u, v55 = 0u;
    uint v56 = 0u, v57 = 0u, v59 = 0u;
    uint s4 = 0u, s5 = 0u, s6 = 0u, s7 = 0u, s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u;
    uint s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u, s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u;
    uint s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s32 = 0u, s33 = 0u;
    uint s34 = 0u, s35 = 0u, s36 = 0u, s37 = 0u, s38 = 0u, s39 = 0u, s40 = 0u, s41 = 0u;
    uint s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u, s46 = 0u, s47 = 0u, s48 = 0u, s49 = 0u;
    uint s50 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef vertices = vertices_address;
    ArenaRef description = description_address;
    ArenaRef particle_out = particle_out_address;
    ArenaRef emitter_out = emitter_out_address;
    ArenaRef constants = constants_address;
    s14 = pfx_group_id.x;
    v0 = pfx_local_id.x;
    s14 = PfxSimWord(constants, uint(24));
    s15 = PfxSimWord(constants, uint(25));
    if (exec_lo != 0u) {
        v0 = s14;
        {
            uint b_at = (v0 * 128u + 36u) >> 2;
            v12 = PfxSimWord(emitter_out, uint(b_at + 0u));
            v13 = PfxSimWord(emitter_out, uint(b_at + 1u));
            v14 = PfxSimWord(emitter_out, uint(b_at + 2u));
            v15 = PfxSimWord(emitter_out, uint(b_at + 3u));
        }
        v0 = s14;
        {
            uint b_at = (v0 * 128u + 52u) >> 2;
            v1 = PfxSimWord(emitter_out, uint(b_at + 0u));
            v2 = PfxSimWord(emitter_out, uint(b_at + 1u));
            v3 = PfxSimWord(emitter_out, uint(b_at + 2u));
        }
        v0 = s14;
        {
            uint b_at = (v0 * 128u + 16u) >> 2;
            v4 = PfxSimWord(emitter_out, uint(b_at + 0u));
            v5 = PfxSimWord(emitter_out, uint(b_at + 1u));
            v6 = PfxSimWord(emitter_out, uint(b_at + 2u));
            v7 = PfxSimWord(emitter_out, uint(b_at + 3u));
        }
        {
            uint b_at = (v0 * 128u + 80u) >> 2;
            v8 = PfxSimWord(emitter_out, uint(b_at + 0u));
            v9 = PfxSimWord(emitter_out, uint(b_at + 1u));
            v10 = PfxSimWord(emitter_out, uint(b_at + 2u));
            v11 = PfxSimWord(emitter_out, uint(b_at + 3u));
        }
        v0 = s14;
        {
            uint b_at = (v0 * 128u + 112u) >> 2;
            v16 = PfxSimWord(emitter_out, uint(b_at + 0u));
            v17 = PfxSimWord(emitter_out, uint(b_at + 1u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (0x1u != v13) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v23 = v14;
        v0 = v15;
    }
    if (!((vcc_lo & 1u) != 0u)) {
        if (exec_lo != 0u) {
            v14 = s14;
            {
                uint b_at = (v14 * 128u + 32u) >> 2;
                v20 = PfxSimWord(emitter_out, uint(b_at + 0u));
            }
        }
        vcc_lo = v20;
        vcc_lo = vcc_lo * 0x100u;
        {
            uint r_out = vcc_lo + 0x10u;
            scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x10u) ^ int(r_out))) < 0 ? 1u : 0u;
            s16 = r_out;
        }
        s16 = PfxSimWord(description, uint((s16 >> 2) + 0u));
        scc = s16 != 0x1u ? 1u : 0u;
        if (!(scc != 0u)) {
            vcc_lo = v20;
            vcc_lo = vcc_lo * 0x100u;
            {
                uint r_out = vcc_lo + 0xc8u;
                scc = ((int(vcc_lo) ^ int(r_out)) & (int(0xc8u) ^ int(r_out))) < 0 ? 1u : 0u;
                s16 = r_out;
            }
            s16 = PfxSimWord(description, uint((s16 >> 2) + 0u));
            scc = s16 != 0x0u ? 1u : 0u;
            if (!(scc == 0u)) {
                if (exec_lo != 0u) {
                    v14 = s14;
                    {
                        uint b_at = (v14 * 128u + 120u) >> 2;
                        v14 = PfxSimWord(emitter_out, uint(b_at + 0u));
                    }
                }
                {
                    uint c_out = exec_lo != 0u && (0x0u != v14) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (!((vcc_lo & 1u) == 0u)) {
                    vcc_lo = v20;
                    vcc_lo = vcc_lo * 0x100u;
                    {
                        uint r_out = vcc_lo + 0x18u;
                        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x18u) ^ int(r_out))) < 0 ? 1u
                            : 0u;
                        s16 = r_out;
                    }
                    {
                        uint r_out = vcc_lo + 0x4cu;
                        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x4cu) ^ int(r_out))) < 0 ? 1u
                            : 0u;
                        s18 = r_out;
                    }
                    {
                        uint r_out = vcc_lo + 0x44u;
                        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x44u) ^ int(r_out))) < 0 ? 1u
                            : 0u;
                        s17 = r_out;
                    }
                    s17 = PfxSimWord(description, uint((s17 >> 2) + 0u));
                    s18 = PfxSimWord(description, uint((s18 >> 2) + 0u));
                    s48 = PfxSimWord(description, uint((s16 >> 2) + 0u));
                    scc = s17 != 0x2u ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v15 = s18;
                    }
                    if (!(scc == 0u)) {
                        if (exec_lo != 0u) {
                            v15 = u(float(s48));
                        }
                    }
                    if (exec_lo != 0u) {
                        v18 = s14;
                    }
                    vcc_lo = v20;
                    if (exec_lo != 0u) {
                        v15 = u(max(1.0, f(v15)));
                        v15 = u(1.0 / f(v15));
                        v52 = v17;
                        {
                            uint b_at = (v18 * 128u) >> 2;
                            v24 = PfxSimWord(emitter_out, uint(b_at + 0u));
                            v25 = PfxSimWord(emitter_out, uint(b_at + 1u));
                            v26 = PfxSimWord(emitter_out, uint(b_at + 2u));
                            v27 = PfxSimWord(emitter_out, uint(b_at + 3u));
                        }
                        {
                            uint b_at = (v18 * 128u + 64u) >> 2;
                            v28 = PfxSimWord(emitter_out, uint(b_at + 0u));
                            v29 = PfxSimWord(emitter_out, uint(b_at + 1u));
                            v30 = PfxSimWord(emitter_out, uint(b_at + 2u));
                            v31 = PfxSimWord(emitter_out, uint(b_at + 3u));
                        }
                        {
                            uint b_at = (v18 * 128u + 96u) >> 2;
                            v32 = PfxSimWord(emitter_out, uint(b_at + 0u));
                            v33 = PfxSimWord(emitter_out, uint(b_at + 1u));
                            v34 = PfxSimWord(emitter_out, uint(b_at + 2u));
                            v35 = PfxSimWord(emitter_out, uint(b_at + 3u));
                        }
                        {
                            uint b_at = (v18 * 128u + 124u) >> 2;
                            v19 = PfxSimWord(emitter_out, uint(b_at + 0u));
                        }
                    }
                    vcc_lo = vcc_lo * 0x100u;
                    {
                        uint r_out = vcc_lo + 0x48u;
                        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x48u) ^ int(r_out))) < 0 ? 1u
                            : 0u;
                        s20 = r_out;
                    }
                    {
                        uint r_out = vcc_lo + 0xd0u;
                        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0xd0u) ^ int(r_out))) < 0 ? 1u
                            : 0u;
                        s21 = r_out;
                    }
                    s49 = PfxSimWord(description, uint((s20 >> 2) + 0u));
                    s44 = PfxSimWord(description, uint((s21 >> 2) + 0u));
                    s45 = PfxSimWord(description, uint((s21 >> 2) + 1u));
                    s46 = PfxSimWord(description, uint((s21 >> 2) + 2u));
                    s47 = PfxSimWord(description, uint((s21 >> 2) + 3u));
                    {
                        uint r_out = vcc_lo + 0x50u;
                        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x50u) ^ int(r_out))) < 0 ? 1u
                            : 0u;
                        s37 = r_out;
                    }
                    {
                        uint r_out = vcc_lo + 0x80u;
                        scc = ((int(vcc_lo) ^ int(r_out)) & (int(0x80u) ^ int(r_out))) < 0 ? 1u
                            : 0u;
                        s36 = r_out;
                    }
                    s16 = PfxSimWord(constants, uint(0));
                    s17 = PfxSimWord(constants, uint(1));
                    s18 = PfxSimWord(constants, uint(2));
                    s19 = PfxSimWord(constants, uint(3));
                    s20 = PfxSimWord(constants, uint(4));
                    s21 = PfxSimWord(constants, uint(5));
                    s22 = PfxSimWord(constants, uint(6));
                    s23 = PfxSimWord(constants, uint(7));
                    s24 = PfxSimWord(constants, uint(8));
                    s25 = PfxSimWord(constants, uint(9));
                    s26 = PfxSimWord(constants, uint(10));
                    s27 = PfxSimWord(constants, uint(11));
                    s28 = PfxSimWord(constants, uint(12));
                    s29 = PfxSimWord(constants, uint(13));
                    s30 = PfxSimWord(constants, uint(14));
                    s31 = PfxSimWord(constants, uint(15));
                    s40 = PfxSimWord(description, uint((s37 >> 2) + 0u));
                    s41 = PfxSimWord(description, uint((s37 >> 2) + 1u));
                    s42 = PfxSimWord(description, uint((s37 >> 2) + 2u));
                    s43 = PfxSimWord(description, uint((s37 >> 2) + 3u));
                    s4 = PfxSimWord(description, uint((s36 >> 2) + 0u));
                    s5 = PfxSimWord(description, uint((s36 >> 2) + 1u));
                    s6 = PfxSimWord(description, uint((s36 >> 2) + 2u));
                    s7 = PfxSimWord(description, uint((s36 >> 2) + 3u));
                    s32 = PfxSimWord(constants, uint(16));
                    s33 = PfxSimWord(constants, uint(17));
                    s34 = PfxSimWord(constants, uint(18));
                    s35 = PfxSimWord(constants, uint(19));
                    s36 = PfxSimWord(constants, uint(20));
                    s37 = PfxSimWord(constants, uint(21));
                    s38 = PfxSimWord(constants, uint(22));
                    s39 = PfxSimWord(constants, uint(23));
                    s50 = 0x0u;
                    {
                        uint r_out = s28 + 0xffffffffu;
                        scc = ((int(s28) ^ int(r_out)) & (int(0xffffffffu) ^ int(r_out))) < 0 ?
                            1u : 0u;
                        vcc_lo = r_out;
                    }
                    scc = s46 > 0x0u ? 1u : 0u;
                    if (exec_lo != 0u) {
                        v18 = u(float(vcc_lo));
                    }
                    s28 = scc != 0u ? (exec_lo & 1u) : 0u;
                    s29 = 0u;
                    scc = s49 != 0x1u ? 1u : 0u;
                    s30 = scc != 0u ? (exec_lo & 1u) : 0u;
                    s31 = 0u;
                    if (exec_lo != 0u) {
                        v21 = u(f(v31) - f(v27));
                    }
                    {
                        uint c_out = exec_lo != 0u && (f(v34) != 0.0) ? 1u : 0u;
                        s34 = c_out;
                        s35 = 0u;
                    }
                    if (exec_lo != 0u) {
                        v22 = u(1.0 / f(v34));
                    }
                    bool again_7 = false;
                    do {
                        again_7 = false;
                        {
                            uint c_out = exec_lo != 0u && (s50 < v14) ? 1u : 0u;
                            vcc_lo = c_out;
                            vcc_hi = 0u;
                        }
                        if (!((vcc_lo & 1u) == 0u)) {
                            if (exec_lo != 0u) {
                                v51 = 0x0u;
                            }
                            {
                                uint m_out = ((s30 & 1u) & (exec_lo & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                vcc_lo = m_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v50 = 0x0u;
                                v49 = 0x0u;
                                v53 = 0x3f800000u;
                                v48 = 0x3f800000u;
                            }
                            if (!((vcc_lo & 1u) == 0u)) {
                                if (exec_lo != 0u) {
                                    v36 = 0x0u;
                                }
                                {
                                    uint m_out = ((s34 & 1u) & (exec_lo & 1u));
                                    scc = m_out != 0u ? 1u : 0u;
                                    vcc_lo = m_out;
                                    vcc_hi = 0u;
                                }
                                if (!((vcc_lo & 1u) == 0u)) {
                                    if (exec_lo != 0u) {
                                        v36 = u(float(s50));
                                        v36 = u(-f(v36) * f(v22) + f(v19));
                                    }
                                }
                                if (exec_lo != 0u) {
                                    v48 = u(f(v36) * f(v21) + f(v27));
                                    v51 = v4;
                                    v50 = v5;
                                    v49 = v6;
                                    v53 = v7;
                                }
                            }
                            if (exec_lo != 0u) {
                                v47 = abs_diff(v0, 0x0u) + v52;
                                {
                                    uint b_at = (v47 * 64u + 16u) >> 2;
                                    v40 = PfxSimWord(particle_out, uint(b_at + 0u));
                                    v41 = PfxSimWord(particle_out, uint(b_at + 1u));
                                    v42 = PfxSimWord(particle_out, uint(b_at + 2u));
                                    v43 = PfxSimWord(particle_out, uint(b_at + 3u));
                                }
                                {
                                    uint b_at = (v47 * 64u + 48u) >> 2;
                                    v36 = PfxSimWord(particle_out, uint(b_at + 0u));
                                    v37 = PfxSimWord(particle_out, uint(b_at + 1u));
                                    v38 = PfxSimWord(particle_out, uint(b_at + 2u));
                                    v39 = PfxSimWord(particle_out, uint(b_at + 3u));
                                }
                            }
                            {
                                uint m_out = ((s28 & 1u) & (exec_lo & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                s38 = m_out;
                                s39 = 0u;
                            }
                            vcc_lo = s38;
                            vcc_hi = s39;
                            if (!((vcc_lo & 1u) == 0u)) {
                                if (exec_lo != 0u) {
                                    v44 = u(float(v52));
                                    v44 = u(f(v44) * f(v15));
                                }
                            } else {
                                if (exec_lo != 0u) {
                                    v44 = 0xc6395u ^ v37;
                                    v45 = u(float(v44));
                                    v44 = u(f(0x3b800000u) * f(v45));
                                    v45 = u(f(0x3ac01c14u) * f(v45));
                                    v45 = u(frac(abs(f(v45))));
                                    v45 = u(f(0x402a91b9u) * f(v45));
                                }
                                {
                                    uint c_out = exec_lo != 0u && (0.0 > f(v44)) ? 1u : 0u;
                                    vcc_lo = c_out;
                                    vcc_hi = 0u;
                                }
                                if (exec_lo != 0u) {
                                    v44 = (vcc_lo & 1u) != 0u ? (v45 ^ 0x80000000u) : v45;
                                    v44 = u(f(0x3ec01c14u) * f(v44));
                                }
                            }
                            if (exec_lo != 0u) {
                                v45 = u(float(s48));
                                v45 = u(1.0 / f(v45));
                                v45 = u(f(0x4f800000u) * f(v45));
                                v45 = cvt_u32(f(v45));
                                v46 = mul_hi_u(s48, v45);
                            }
                            {
                                uint c_out = exec_lo != 0u && (int(0x0u) != int(v46)) ? 1u : 0u;
                                s38 = c_out;
                                s39 = 0u;
                            }
                            if (exec_lo != 0u) {
                                v46 = s48 * v45;
                            }
                            {
                                uint c_out = exec_lo != 0u && (v46 > 0x0u) ? 1u : 0u;
                                if (exec_lo != 0u) v54 = 0x0u - v46;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v46 = (s38 & 1u) != 0u ? v46 : v54;
                                v54 = mul_hi_u(v46, v45);
                            }
                            {
                                uint c_out = exec_lo != 0u && (v54 > v45) ? 1u : 0u;
                                if (exec_lo != 0u) v46 = v45 - v54;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            {
                                uint c_out = exec_lo != 0u && (v45 > 0xffffffffu - v54) ? 1u : 0u;
                                if (exec_lo != 0u) v45 = v45 + v54;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v46 = (s38 & 1u) != 0u ? v46 : v45;
                            }
                            {
                                uint c_out = exec_lo != 0u && (0x1u > 0xffffffffu - v52) ? 1u : 0u;
                                if (exec_lo != 0u) v45 = 0x1u + v52;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (exec_lo != 0u) {
                                v46 = mul_hi_u(v46, v45);
                                v52 = s48 * v46;
                            }
                            {
                                uint c_out = exec_lo != 0u && (v52 > v45) ? 1u : 0u;
                                if (exec_lo != 0u) v54 = v45 - v52;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            {
                                uint c_out = exec_lo != 0u && (s48 <= v54) ? 1u : 0u;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            {
                                uint c_out = exec_lo != 0u && (v45 >= v52) ? 1u : 0u;
                                s38 = c_out;
                                s39 = 0u;
                            }
                            if (exec_lo != 0u) {
                                v44 = u(f(v18) * f(v44));
                                v44 = cvt_u32(f(v44));
                                v54 = s32 * v44;
                            }
                            {
                                uint m_out = ((s38 & 1u) & (vcc_lo & 1u));
                                scc = m_out != 0u ? 1u : 0u;
                                vcc_lo = m_out;
                                vcc_hi = 0u;
                            }
                            {
                                uint c_out = exec_lo != 0u && (add_carry3(0x0u, v46, (vcc_lo & 1u)) != 0u) ? 1u : 0u;
                                if (exec_lo != 0u) v44 = 0x0u + v46 + (vcc_lo & 1u);
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            {
                                uint c_out = exec_lo != 0u && (add_carry3(0xffffffffu, v44, (s38 & 1u)) != 0u) ? 1u : 0u;
                                if (exec_lo != 0u) v44 = 0xffffffffu + v44 + (s38 & 1u);
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            scc = int(0x0u) != int(s48) ? 1u : 0u;
                            vcc_lo = scc != 0u ? (exec_lo & 1u) : 0u;
                            vcc_hi = 0u;
                            if (exec_lo != 0u) {
                                v44 = (vcc_lo & 1u) != 0u ? v44 : 0xffffffffu;
                                v44 = s48 * v44;
                            }
                            scc = s15 != 0x3u ? 1u : 0u;
                            {
                                uint c_out = exec_lo != 0u && (v44 > v45) ? 1u : 0u;
                                if (exec_lo != 0u) v52 = v45 - v44;
                                vcc_lo = c_out;
                                vcc_hi = 0u;
                            }
                            if (!(scc != 0u)) {
                                if (exec_lo != 0u) {
                                    v44 = abs_diff(s37, 0x0u) + v54;
                                    {
                                        uint b_at = (v44) >> 2;
                                        v44 = PfxSimWord(vertices, uint(b_at + 0u));
                                    }
                                    v45 = v44 << (0x4u & 31u);
                                    v45 = 0x7ff0u & v45;
                                    v46 = v44 >> (0x7u & 31u);
                                    v45 = u(unpackHalf2x16(v45 & 0xffffu).x);
                                    v46 = 0x7ff0u & v46;
                                    v44 = v44 >> (0x11u & 31u);
                                    v45 = u(2.0 * f(v45) + -1.0);
                                    v46 = u(unpackHalf2x16(v46 & 0xffffu).x);
                                    v44 = 0x7fe0u & v44;
                                    v45 = u(f(s4) * f(v45));
                                    v46 = u(2.0 * f(v46) + -1.0);
                                    v44 = u(unpackHalf2x16(v44 & 0xffffu).x);
                                    v55 = u(f(s16) * f(v45));
                                    v46 = u(f(s5) * f(v46));
                                    v44 = u(2.0 * f(v44) + -1.0);
                                    v56 = u(f(s20) * f(v45));
                                    v45 = u(f(s24) * f(v45));
                                    v44 = u(f(s6) * f(v44));
                                    v59 = u(f(s21) * f(v46) + f(v56));
                                    v56 = u(f(s17) * f(v46) + f(v55));
                                    v55 = u(f(s25) * f(v46) + f(v45));
                                    v56 = u(f(s18) * f(v44) + f(v56));
                                    v55 = u(f(s26) * f(v44) + f(v55));
                                    v59 = u(f(s22) * f(v44) + f(v59));
                                    v44 = u(f(v51) * f(v59));
                                    v45 = u(f(v50) * f(v55));
                                    v44 = u(f(v56) * -f(v50) + f(v44));
                                    v45 = u(f(v59) * -f(v49) + f(v45));
                                    v44 = u(f(v55) * f(v53) + f(v44));
                                    v45 = u(f(v56) * f(v53) + f(v45));
                                    v46 = u(f(v51) * f(v56));
                                    v56 = u(f(v49) * f(v56));
                                    v56 = u(f(v55) * -f(v51) + f(v56));
                                    v56 = u(f(v59) * f(v53) + f(v56));
                                    v57 = u(-f(v51) * f(v44));
                                    v46 = u(f(v59) * f(v50) + f(v46));
                                    v57 = u(f(v45) * f(v49) + f(v57));
                                    v46 = u(f(v55) * f(v49) + f(v46));
                                    v55 = u(-f(v49) * f(v56));
                                    v55 = u(f(v44) * f(v50) + f(v55));
                                    v55 = u(f(v45) * f(v53) + f(v55));
                                    v45 = u(-f(v50) * f(v45));
                                    v57 = u(f(v56) * f(v53) + f(v57));
                                    v56 = u(f(v51) * f(v56) + f(v45));
                                    v56 = u(f(v44) * f(v53) + f(v56));
                                    v55 = u(f(v51) * f(v46) + f(v55));
                                    v57 = u(f(v50) * f(v46) + f(v57));
                                    v56 = u(f(v49) * f(v46) + f(v56));
                                    v40 = u(f(v55) * f(v48) + f(v40));
                                    v41 = u(f(v57) * f(v48) + f(v41));
                                    v42 = u(f(v56) * f(v48) + f(v42));
                                }
                            }
                            if (exec_lo != 0u) {
                                {
                                    uint b_at = (v47 * 64u) >> 2;
                                    v44 = PfxSimWord(particle_out, uint(b_at + 0u));
                                    v45 = PfxSimWord(particle_out, uint(b_at + 1u));
                                    v46 = PfxSimWord(particle_out, uint(b_at + 2u));
                                }
                                v55 = s19;
                                {
                                    uint b_at = (v47 * 64u + 16u) >> 2;
                                    PfxSimStore(particle_out, uint(b_at + 0u), v40);
                                    PfxSimStore(particle_out, uint(b_at + 1u), v41);
                                    PfxSimStore(particle_out, uint(b_at + 2u), v42);
                                    PfxSimStore(particle_out, uint(b_at + 3u), v43);
                                }
                                v40 = abs_diff(s36, 0x0u) + v54;
                                {
                                    uint b_at = (v40) >> 2;
                                    v40 = PfxSimWord(vertices, uint(b_at + 0u));
                                    v41 = PfxSimWord(vertices, uint(b_at + 1u));
                                    v42 = PfxSimWord(vertices, uint(b_at + 2u));
                                }
                                v54 = s27;
                                v43 = s23;
                                {
                                    uint b_at = (v47 * 64u + 48u) >> 2;
                                    PfxSimStore(particle_out, uint(b_at + 0u), v36);
                                    PfxSimStore(particle_out, uint(b_at + 1u), v37);
                                    PfxSimStore(particle_out, uint(b_at + 2u), v38);
                                    PfxSimStore(particle_out, uint(b_at + 3u), v39);
                                }
                            }
                            {
                                uint r_out = s50 + 0x1u;
                                scc = ((int(s50) ^ int(r_out)) & (int(0x1u) ^ int(r_out))) < 0
                                    ? 1u : 0u;
                                s50 = r_out;
                            }
                            if (exec_lo != 0u) {
                                v37 = u(f(s40) * f(v40));
                                v38 = u(f(s16) * f(v37) + f(v55));
                                v36 = u(f(s41) * f(v41));
                                v54 = u(f(s24) * f(v37) + f(v54));
                                v43 = u(f(s20) * f(v37) + f(v43));
                                v39 = u(f(s17) * f(v36) + f(v38));
                                v40 = u(f(s42) * f(v42));
                                v54 = u(f(s25) * f(v36) + f(v54));
                                v43 = u(f(s21) * f(v36) + f(v43));
                                v39 = u(f(s18) * f(v40) + f(v39));
                                v54 = u(f(s26) * f(v40) + f(v54));
                                v43 = u(f(s22) * f(v40) + f(v43));
                                v40 = u(f(v49) * f(v39));
                                v36 = u(f(v51) * f(v43));
                                v37 = u(f(v50) * f(v54));
                                v40 = u(f(v54) * -f(v51) + f(v40));
                                v36 = u(f(v39) * -f(v50) + f(v36));
                                v37 = u(f(v43) * -f(v49) + f(v37));
                                v38 = u(f(v53) * f(v39) + f(v37));
                                v40 = u(f(v43) * f(v53) + f(v40));
                                v36 = u(f(v54) * f(v53) + f(v36));
                                v37 = u(f(v51) * f(v39));
                                v39 = u(-f(v49) * f(v40));
                                v41 = u(-f(v51) * f(v36));
                                v39 = u(f(v36) * f(v50) + f(v39));
                                v37 = u(f(v43) * f(v50) + f(v37));
                                v41 = u(f(v38) * f(v49) + f(v41));
                                v43 = u(f(v53) * f(v38) + f(v39));
                                v38 = u(-f(v50) * f(v38));
                                v42 = u(f(v51) * f(v40) + f(v38));
                                v37 = u(f(v54) * f(v49) + f(v37));
                                v41 = u(f(v40) * f(v53) + f(v41));
                                v42 = u(f(v36) * f(v53) + f(v42));
                                v43 = u(f(v51) * f(v37) + f(v43));
                                v41 = u(f(v50) * f(v37) + f(v41));
                                v42 = u(f(v49) * f(v37) + f(v42));
                                v36 = u(f(v48) * f(v43) + f(v44));
                                v37 = u(f(v48) * f(v41) + f(v45));
                                v38 = u(f(v48) * f(v42) + f(v46));
                                {
                                    uint b_at = (v47 * 64u) >> 2;
                                    PfxSimStore(particle_out, uint(b_at + 0u), v36);
                                    PfxSimStore(particle_out, uint(b_at + 1u), v37);
                                    PfxSimStore(particle_out, uint(b_at + 2u), v38);
                                }
                            }
                            if (true) { pc = 7; again_7 = true; }
                        }
                    } while (again_7);
                    if (exec_lo != 0u) {
                        v14 = s14;
                        v21 = v12;
                        v22 = v13;
                        v18 = 0x0u;
                        v12 = s14;
                        {
                            uint b_at = (v14 * 128u + 32u) >> 2;
                            PfxSimStore(emitter_out, uint(b_at + 0u), v20);
                            PfxSimStore(emitter_out, uint(b_at + 1u), v21);
                            PfxSimStore(emitter_out, uint(b_at + 2u), v22);
                            PfxSimStore(emitter_out, uint(b_at + 3u), v23);
                        }
                        {
                            uint b_at = (v12 * 128u + 48u) >> 2;
                            PfxSimStore(emitter_out, uint(b_at + 0u), v0);
                            PfxSimStore(emitter_out, uint(b_at + 1u), v1);
                            PfxSimStore(emitter_out, uint(b_at + 2u), v2);
                            PfxSimStore(emitter_out, uint(b_at + 3u), v3);
                        }
                        {
                            uint b_at = (v12 * 128u + 112u) >> 2;
                            PfxSimStore(emitter_out, uint(b_at + 0u), v16);
                            PfxSimStore(emitter_out, uint(b_at + 1u), v17);
                            PfxSimStore(emitter_out, uint(b_at + 2u), v18);
                            PfxSimStore(emitter_out, uint(b_at + 3u), v19);
                        }
                        {
                            uint b_at = (v12 * 128u) >> 2;
                            PfxSimStore(emitter_out, uint(b_at + 0u), v24);
                            PfxSimStore(emitter_out, uint(b_at + 1u), v25);
                            PfxSimStore(emitter_out, uint(b_at + 2u), v26);
                            PfxSimStore(emitter_out, uint(b_at + 3u), v27);
                        }
                        {
                            uint b_at = (v12 * 128u + 16u) >> 2;
                            PfxSimStore(emitter_out, uint(b_at + 0u), v4);
                            PfxSimStore(emitter_out, uint(b_at + 1u), v5);
                            PfxSimStore(emitter_out, uint(b_at + 2u), v6);
                            PfxSimStore(emitter_out, uint(b_at + 3u), v7);
                        }
                        {
                            uint b_at = (v12 * 128u + 80u) >> 2;
                            PfxSimStore(emitter_out, uint(b_at + 0u), v8);
                            PfxSimStore(emitter_out, uint(b_at + 1u), v9);
                            PfxSimStore(emitter_out, uint(b_at + 2u), v10);
                            PfxSimStore(emitter_out, uint(b_at + 3u), v11);
                        }
                        {
                            uint b_at = (v12 * 128u + 96u) >> 2;
                            PfxSimStore(emitter_out, uint(b_at + 0u), v32);
                            PfxSimStore(emitter_out, uint(b_at + 1u), v33);
                            PfxSimStore(emitter_out, uint(b_at + 2u), v34);
                            PfxSimStore(emitter_out, uint(b_at + 3u), v35);
                        }
                        {
                            uint b_at = (v12 * 128u + 64u) >> 2;
                            PfxSimStore(emitter_out, uint(b_at + 0u), v28);
                            PfxSimStore(emitter_out, uint(b_at + 1u), v29);
                            PfxSimStore(emitter_out, uint(b_at + 2u), v30);
                            PfxSimStore(emitter_out, uint(b_at + 3u), v31);
                        }
                    }
                }
            }
        }
    }
    return;
}

[numthreads(1, 1, 1)]
void main(uint3 group_id : SV_GroupID, uint3 local_id : SV_GroupThreadID, uint3 dispatch_id : SV_DispatchThreadID) {
    pfx_group_id = group_id;
    pfx_local_id = local_id;
    pfx_dispatch_id = dispatch_id;
    PfxProgram();
}
