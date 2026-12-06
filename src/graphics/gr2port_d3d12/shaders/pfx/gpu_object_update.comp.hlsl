// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/gpu_object_update.comp.
#include "common/pfx_common.hlsli"
cbuffer ParticleSimPfxRoot : register(b1) {
    uint2 emitter_in_address_words;
    uint2 effect_in_address_words;
    uint2 owner_in_address_words;
    uint2 description_address_words;
    uint2 emitter_out_address_words;
    uint2 active_address_words;
};
#define emitter_in_address ArenaMake(emitter_in_address_words.x, emitter_in_address_words.y)
#define effect_in_address ArenaMake(effect_in_address_words.x, effect_in_address_words.y)
#define owner_in_address ArenaMake(owner_in_address_words.x, owner_in_address_words.y)
#define description_address ArenaMake(description_address_words.x, description_address_words.y)
#define emitter_out_address ArenaMake(emitter_out_address_words.x, emitter_out_address_words.y)
#define active_address ArenaMake(active_address_words.x, active_address_words.y)
cbuffer ParticleSimPassTextures : register(b2) {
    uint curve_texture;
    uint3 psim_tex_pad;
};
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
    uint v48 = 0u, v49 = 0u, v50 = 0u, v51 = 0u, v52 = 0u;
    uint s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u;
    uint s22 = 0u, s23 = 0u, s24 = 0u, s25 = 0u, s26 = 0u, s27 = 0u, s28 = 0u, s29 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef emitter_in = emitter_in_address;
    ArenaRef effect_in = effect_in_address;
    ArenaRef owner_in = owner_in_address;
    ArenaRef description = description_address;
    ArenaRef emitter_out = emitter_out_address;
    uint object = pfx_dispatch_id.x;
    if (!ArenaIsNull(active_address)) {
        ArenaRef listing = active_address;
        if (object >= PfxSimWord(listing, uint(0))) {
            return;
        }
        object = PfxSimWord(listing, uint(4u + object));
    }
    s14 = object >> 6;
    v0 = object & 63u;
    if (exec_lo != 0u) {
        v3 = 0x0u;
    }
    vcc_lo = s14 * 0x40u;
    if (exec_lo != 0u) {
        v44 = abs_diff(vcc_lo, 0x0u) + v0;
        v2 = 0x27bc86aau;
        {
            uint b_at = (v44 * 8u) >> 2;
            v46 = PfxSimWord(owner_in, uint(b_at + 0u));
        }
        {
            uint b_at = (v44 * 128u + 64u) >> 2;
            v16 = PfxSimWord(emitter_in, uint(b_at + 0u));
            v17 = PfxSimWord(emitter_in, uint(b_at + 1u));
            v18 = PfxSimWord(emitter_in, uint(b_at + 2u));
            v19 = PfxSimWord(emitter_in, uint(b_at + 3u));
        }
        {
            uint b_at = (v44 * 128u + 80u) >> 2;
            v20 = PfxSimWord(emitter_in, uint(b_at + 0u));
            v21 = PfxSimWord(emitter_in, uint(b_at + 1u));
            v22 = PfxSimWord(emitter_in, uint(b_at + 2u));
            v23 = PfxSimWord(emitter_in, uint(b_at + 3u));
        }
        {
            uint b_at = (v44 * 128u) >> 2;
            v24 = PfxSimWord(emitter_in, uint(b_at + 0u));
            v25 = PfxSimWord(emitter_in, uint(b_at + 1u));
            v26 = PfxSimWord(emitter_in, uint(b_at + 2u));
            v27 = PfxSimWord(emitter_in, uint(b_at + 3u));
        }
        {
            uint b_at = (v44 * 128u + 16u) >> 2;
            v28 = PfxSimWord(emitter_in, uint(b_at + 0u));
            v29 = PfxSimWord(emitter_in, uint(b_at + 1u));
            v30 = PfxSimWord(emitter_in, uint(b_at + 2u));
            v31 = PfxSimWord(emitter_in, uint(b_at + 3u));
        }
        {
            uint b_at = (v44 * 128u + 48u) >> 2;
            v4 = PfxSimWord(emitter_in, uint(b_at + 0u));
            v5 = PfxSimWord(emitter_in, uint(b_at + 1u));
            v6 = PfxSimWord(emitter_in, uint(b_at + 2u));
            v7 = PfxSimWord(emitter_in, uint(b_at + 3u));
        }
        {
            uint b_at = (v44 * 128u + 96u) >> 2;
            v12 = PfxSimWord(emitter_in, uint(b_at + 0u));
            v13 = PfxSimWord(emitter_in, uint(b_at + 1u));
            v14 = PfxSimWord(emitter_in, uint(b_at + 2u));
            v15 = PfxSimWord(emitter_in, uint(b_at + 3u));
        }
        {
            uint b_at = (v44 * 128u + 112u) >> 2;
            v8 = PfxSimWord(emitter_in, uint(b_at + 0u));
        }
        {
            uint b_at = (v44 * 128u + 32u) >> 2;
            v0 = PfxSimWord(emitter_in, uint(b_at + 0u));
        }
    }
    {
        uint c_out = exec_lo != 0u && (0x0u != v46) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v1 = v46;
        v36 = v20;
        v37 = v21;
        v38 = v22;
        v39 = v23;
        v32 = v16;
        v33 = v17;
        v34 = v18;
        v35 = v19;
    }
    {
        uint s_in = (vcc_lo & 1u);
        uint s_old = exec_lo;
        exec_lo = (s_in & exec_lo);
        scc = exec_lo != 0u ? 1u : 0u;
        s14 = s_old;
        s15 = 0u;
    }
    if (!(exec_lo == 0u)) {
        if (exec_lo != 0u) {
            {
                uint b_at = (v44 * 8u + 4u) >> 2;
                v45 = PfxSimWord(owner_in, uint(b_at + 0u));
            }
            {
                uint b_at = (v44 * 128u + 36u) >> 2;
                v9 = PfxSimWord(emitter_in, uint(b_at + 0u));
                v10 = PfxSimWord(emitter_in, uint(b_at + 1u));
                v11 = PfxSimWord(emitter_in, uint(b_at + 2u));
            }
            {
                uint b_at = (v45 * 256u + 16u) >> 2;
                v33 = PfxSimWord(description, uint(b_at + 0u));
            }
            {
                uint b_at = (v45 * 256u + 28u) >> 2;
                v32 = PfxSimWord(description, uint(b_at + 0u));
            }
        }
        {
            uint c_out = exec_lo != 0u && (0x1u != v33) ? 1u : 0u;
            s24 = c_out;
            s25 = 0u;
        }
        {
            uint s_in = (s24 & 1u);
            uint s_old = exec_lo;
            exec_lo = (s_in & exec_lo);
            scc = exec_lo != 0u ? 1u : 0u;
            s20 = s_old;
            s21 = 0u;
        }
        if (!(exec_lo == 0u)) {
            {
                uint c_out = exec_lo != 0u && (0x0u != v33) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v0 = 0x0u;
                v1 = 0x0u;
                v2 = 0x0u;
                v3 = 0x0u;
                v40 = 0x0u;
            }
            {
                uint s_in = (vcc_lo & 1u);
                uint s_old = exec_lo;
                exec_lo = (s_in & exec_lo);
                scc = exec_lo != 0u ? 1u : 0u;
                s22 = s_old;
                s23 = 0u;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v0 = v45;
                    v1 = v46;
                    v2 = v10;
                    v3 = v11;
                    v5 = v33;
                    {
                        uint b_at = (v45 * 256u + 24u) >> 2;
                        v4 = PfxSimWord(description, uint(b_at + 0u));
                    }
                    v6 = v32;
                    v40 = 0x1u;
                }
                {
                    uint c_out = exec_lo != 0u && (v46 != v9) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                    exec_lo = c_out;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v1 = 0x0u;
                        v2 = 0x12fd1u;
                        v3 = 0x4797e880u;
                        v40 = 0x0u;
                    }
                    {
                        uint c_out = exec_lo != 0u && (0x0u == v9) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    if (exec_lo != 0u) {
                        v1 = v46;
                        v2 = v10;
                        v3 = v11;
                        v40 = 0x1u;
                    }
                }
            }
            exec_lo = s22;
        }
        {
            uint m_out = ((s20 & 1u) & (~(exec_lo & 1u) & 1u));
            scc = m_out != 0u ? 1u : 0u;
            exec_lo = m_out;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                v0 = v45;
                v1 = v46;
                v2 = v10;
                v3 = v11;
                v5 = v4;
                {
                    uint b_at = (v46 * 192u + 152u) >> 2;
                    v33 = PfxSimWord(effect_in, uint(b_at + 0u));
                }
                v40 = 0x1u;
                v16 = v24;
                v17 = v25;
                v18 = v26;
                v19 = v27;
                v20 = v28;
                v21 = v29;
                v22 = v30;
                v23 = v31;
            }
            {
                uint c_out = exec_lo != 0u && (v33 > 0xffffffffu - v32) ? 1u : 0u;
                if (exec_lo != 0u) v4 = v33 + v32;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            {
                uint c_out = exec_lo != 0u && (v46 != v9) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
                exec_lo = c_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v2 = 0x12fd1u;
                    v3 = 0x4797e880u;
                    v40 = 0x0u;
                }
                {
                    uint c_out = exec_lo != 0u && (0x0u == v9) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                    exec_lo = c_out;
                }
                if (exec_lo != 0u) {
                    v2 = v10;
                    v3 = v11;
                    v6 = 0x27bc86abu;
                    v40 = 0x1u;
                }
            }
        }
        exec_lo = s20;
        if (exec_lo != 0u) {
            v36 = v20;
            v37 = v21;
            v38 = v22;
            v39 = v23;
            v32 = v16;
            v33 = v17;
            v34 = v18;
            v35 = v19;
        }
        {
            uint c_out = exec_lo != 0u && (0x0u != v40) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (!(exec_lo == 0u)) {
            if (exec_lo != 0u) {
                {
                    uint b_at = (v46 * 192u + 144u) >> 2;
                    v8 = PfxSimWord(effect_in, uint(b_at + 0u));
                    v9 = PfxSimWord(effect_in, uint(b_at + 1u));
                }
                {
                    uint b_at = (v46 * 192u) >> 2;
                    v24 = PfxSimWord(effect_in, uint(b_at + 0u));
                    v25 = PfxSimWord(effect_in, uint(b_at + 1u));
                    v26 = PfxSimWord(effect_in, uint(b_at + 2u));
                    v27 = PfxSimWord(effect_in, uint(b_at + 3u));
                }
                {
                    uint b_at = (v46 * 192u + 64u) >> 2;
                    v28 = PfxSimWord(effect_in, uint(b_at + 0u));
                    v29 = PfxSimWord(effect_in, uint(b_at + 1u));
                    v30 = PfxSimWord(effect_in, uint(b_at + 2u));
                    v31 = PfxSimWord(effect_in, uint(b_at + 3u));
                }
                {
                    uint b_at = (v46 * 192u + 32u) >> 2;
                    v36 = PfxSimWord(effect_in, uint(b_at + 0u));
                    v37 = PfxSimWord(effect_in, uint(b_at + 1u));
                    v38 = PfxSimWord(effect_in, uint(b_at + 2u));
                    v39 = PfxSimWord(effect_in, uint(b_at + 3u));
                }
                {
                    uint b_at = (v46 * 192u + 96u) >> 2;
                    v40 = PfxSimWord(effect_in, uint(b_at + 0u));
                    v41 = PfxSimWord(effect_in, uint(b_at + 1u));
                    v42 = PfxSimWord(effect_in, uint(b_at + 2u));
                    v43 = PfxSimWord(effect_in, uint(b_at + 3u));
                }
                {
                    uint b_at = (v45 * 256u) >> 2;
                    v32 = PfxSimWord(description, uint(b_at + 0u));
                    v33 = PfxSimWord(description, uint(b_at + 1u));
                    v34 = PfxSimWord(description, uint(b_at + 2u));
                    v35 = PfxSimWord(description, uint(b_at + 3u));
                }
            }
            {
                uint c_out = exec_lo != 0u && (f(v3) > f(v9)) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v2 = 0x4u & v35;
            }
            {
                uint c_out = exec_lo != 0u && (f(v9) >= f(v32)) ? 1u : 0u;
                s16 = c_out;
                s17 = 0u;
            }
            {
                uint c_out = exec_lo != 0u && (f(v9) <= f(v33)) ? 1u : 0u;
                s18 = c_out;
                s19 = 0u;
            }
            if (exec_lo != 0u) {
                v50 = 0x80u & v35;
            }
            {
                uint c_out = exec_lo != 0u && (v8 < v34) ? 1u : 0u;
                s20 = c_out;
                s21 = 0u;
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v50) ? 1u : 0u;
                s22 = c_out;
                s23 = 0u;
            }
            if (exec_lo != 0u) {
                v10 = (s22 & 1u) != 0u ? v40 : v36;
                v11 = (s22 & 1u) != 0u ? v41 : v37;
                v34 = (s22 & 1u) != 0u ? v43 : v39;
                v7 = (vcc_lo & 1u) != 0u ? 0x1u : v7;
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v2) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v2 = 0x2u & v35;
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v2) ? 1u : 0u;
                s28 = c_out;
                s29 = 0u;
            }
            if (exec_lo != 0u) {
                v48 = (s28 & 1u) != 0u ? v10 : 0x0u;
                v51 = (s28 & 1u) != 0u ? v11 : 0x0u;
                v47 = (s28 & 1u) != 0u ? v34 : 0x3f800000u;
                v3 = v9;
                v9 = 0x100u & v35;
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v9) ? 1u : 0u;
                s26 = c_out;
                s27 = 0u;
            }
            if (exec_lo != 0u) {
                v9 = (s22 & 1u) != 0u ? v31 : v27;
                v31 = (s22 & 1u) != 0u ? v42 : v38;
                v27 = (vcc_lo & 1u) != 0u ? v9 : 0x3f800000u;
                v49 = (s28 & 1u) != 0u ? v31 : 0x0u;
            }
            {
                uint m_out = ((s16 & 1u) & (s18 & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            {
                uint m_out = ((vcc_lo & 1u) & (s20 & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v2 = (vcc_lo & 1u) != 0u ? 0x1u : 0x0u;
            }
            {
                uint s_in = (s26 & 1u);
                uint s_old = exec_lo;
                exec_lo = (s_in & exec_lo);
                scc = exec_lo != 0u ? 1u : 0u;
                s26 = s_old;
                s27 = 0u;
            }
            if (!(exec_lo == 0u)) {
                {
                    uint c_out = exec_lo != 0u && (0x0u != v50) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v9 = (vcc_lo & 1u) != 0u ? 0xbf800000u : 0x3f800000u;
                    v10 = u(f(v28) - f(v24));
                    v10 = u(f(v10) * f(v9));
                    v13 = u(f(v29) - f(v25));
                    v34 = u(f(v10) * f(v10));
                    v31 = u(f(v13) * f(v9));
                    v13 = u(f(v30) - f(v26));
                    v11 = u(f(v13) * f(v9));
                    v34 = u(f(v31) * f(v31) + f(v34));
                    v9 = u(f(v11) * f(v11) + f(v34));
                    v13 = u(1.0 / sqrt(f(v9)));
                    v31 = u(f(v13) * f(v31));
                }
                vcc_lo = 0x3f7fff58u;
                {
                    uint c_out = exec_lo != 0u && (!(f(v31) >= f(vcc_lo))) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v48 = 0x0u;
                    v49 = 0x0u;
                    v47 = 0x3f800000u;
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
                        v48 = 0x3f800000u;
                    }
                    vcc_lo = 0xbf7fff58u;
                    if (exec_lo != 0u) {
                        v47 = 0x0u;
                    }
                    {
                        uint c_out = exec_lo != 0u && (!(f(v31) <= f(vcc_lo))) ? 1u : 0u;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                        exec_lo = c_out;
                    }
                    if (!(exec_lo == 0u)) {
                        if (exec_lo != 0u) {
                            v11 = u(f(v13) * f(v11));
                            v31 = u(0.5 * f(v31) + 0.5);
                            v10 = u(-f(v13) * f(v10) + 0.0);
                            v36 = u(f(v11) * f(v11));
                            v47 = u(sqrt(f(v31)));
                            v34 = u(2.0 * f(v47));
                            v36 = u(f(v10) * f(v10) + f(v36));
                            v13 = u(1.0 / sqrt(f(v36)));
                            v31 = u(sqrt(f(v36)));
                            v34 = u(1.0 / f(v34));
                            v11 = u(f(v13) * f(v11));
                            v31 = u(f(v31) * f(v34));
                            v10 = u(f(v10) * f(v13));
                            v48 = u(f(v11) * f(v31));
                            v49 = u(f(v10) * f(v31));
                        }
                    }
                }
                exec_lo = s16;
                if (exec_lo != 0u) {
                    v9 = u(sqrt(f(v9)));
                    v13 = v27;
                    v27 = u(max(f(0x3c23d70au), f(v9)));
                    v51 = 0x0u;
                }
            }
            exec_lo = s26;
            if (exec_lo != 0u) {
                v9 = u(f(v33) - f(v32));
                v9 = u(f(0x3727c5acu) + f(v9));
                v9 = u(1.0 / f(v9));
                {
                    uint b_at = (v45 * 256u + 180u) >> 2;
                    v38 = PfxSimWord(description, uint(b_at + 0u));
                }
                {
                    uint b_at = (v46 * 192u + 180u) >> 2;
                    v39 = PfxSimWord(effect_in, uint(b_at + 0u));
                }
                v10 = u(f(v3) - f(v32));
                v11 = u(f(v10) * f(v9));
                v36 = 0x0u;
                v37 = 0x0u;
                v10 = 0x0u;
                v9 = 0x3f800000u;
                v31 = 0x0u;
                v32 = 0x0u;
                v33 = 0x0u;
                v34 = 0x3f800000u;
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v38) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v46 = v39 << (0x6u & 31u);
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
                    v10 = abs_diff(v38, 0x0u) + v46;
                    v9 = u(clamp(max(0.0, f(v11)), 0.0, 1.0));
                }
                vcc_lo = 0x427c0000u;
                if (exec_lo != 0u) {
                    v32 = v10 >> (0xbu & 31u);
                    v31 = u(f(0x427c0000u) * f(v9));
                    v33 = v32 << (0x6u & 31u);
                    v32 = u(floor(f(v31)));
                    v31 = u(float(v33));
                    v10 = 0x7ffu & v10;
                    v52 = u(0.5 + f(v32));
                    v10 = u(float(v10));
                    v40 = u(f(v31) + f(v52));
                    v52 = u(f(vcc_lo) * f(v9) + -f(v52));
                }
                vcc_lo = 0x3a000000u;
                if (exec_lo != 0u) {
                    v9 = u(f(v9) * f(0x427c0000u) + f(v31));
                    v31 = 0x3a800000u;
                    v32 = u(clamp(f(v31) * f(v9) + f(vcc_lo), 0.0, 1.0));
                }
                vcc_lo = 0x3a400000u;
                if (exec_lo != 0u) {
                    v31 = 0x3a000000u;
                    v9 = u(clamp(f(v31) * f(v10) + f(vcc_lo), 0.0, 1.0));
                }
                vcc_lo = 0x39800000u;
                if (exec_lo != 0u) {
                    v31 = u(clamp(f(v31) * f(v10) + f(vcc_lo), 0.0, 1.0));
                }
                vcc_lo = 0x3a800000u;
                if (exec_lo != 0u) {
                    v10 = u(clamp(f(vcc_lo) * f(v40), 0.0, 1.0));
                }
                vcc_lo = 0x3a800000u;
                if (exec_lo != 0u) {
                    {
                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v9), f(v10)), 0.0);
                        v36 = u(t_out.x);
                        v37 = u(t_out.y);
                        v38 = u(t_out.z);
                        v39 = u(t_out.w);
                    }
                    {
                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v31), f(v32)), 0.0);
                        v31 = u(t_out.x);
                        v32 = u(t_out.y);
                        v33 = u(t_out.z);
                        v34 = u(t_out.w);
                    }
                    v10 = u(clamp(f(vcc_lo) * f(v40) + f(vcc_lo), 0.0, 1.0));
                    {
                        float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v9), f(v10)), 0.0);
                        v40 = u(t_out.x);
                        v41 = u(t_out.y);
                        v42 = u(t_out.z);
                        v43 = u(t_out.w);
                    }
                    v9 = u(f(v40) * f(v36));
                    v9 = u(f(v41) * f(v37) + f(v9));
                    v9 = u(f(v42) * f(v38) + f(v9));
                    v9 = u(f(v43) * f(v39) + f(v9));
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 < f(v9)) ? 1u : 0u;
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
                        v9 = u(f(v40) - f(v36));
                        v10 = u(f(v42) - f(v38));
                        v40 = u(f(v43) - f(v39));
                        v9 = u(f(v9) * f(v52) + f(v36));
                        v36 = u(f(v41) - f(v37));
                        v10 = u(f(v10) * f(v52) + f(v38));
                        v38 = u(f(v40) * f(v52) + f(v39));
                        v37 = u(f(v52) * f(v36) + f(v37));
                    }
                }
                {
                    uint m_out = ((vcc_lo & 1u) & (~(exec_lo & 1u) & 1u));
                    scc = m_out != 0u ? 1u : 0u;
                    exec_lo = m_out;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v9 = u(-f(v40) + -f(v36));
                        v10 = u(-f(v42) + -f(v38));
                        v40 = u(-f(v43) + -f(v39));
                        v9 = u(f(v9) * f(v52) + f(v36));
                        v36 = u(-f(v41) + -f(v37));
                        v10 = u(f(v10) * f(v52) + f(v38));
                        v38 = u(f(v40) * f(v52) + f(v39));
                        v37 = u(f(v52) * f(v36) + f(v37));
                    }
                }
                exec_lo = vcc_lo;
                if (exec_lo != 0u) {
                    v36 = u(f(v9) * f(v9));
                    v36 = u(f(v37) * f(v37) + f(v36));
                    v36 = u(f(v10) * f(v10) + f(v36));
                    v36 = u(f(v38) * f(v38) + f(v36));
                    v39 = u(1.0 / sqrt(f(v36)));
                    v36 = u(f(v39) * f(v9));
                    v37 = u(f(v39) * f(v37));
                    v10 = u(f(v39) * f(v10));
                    v9 = u(f(v39) * f(v38));
                }
            }
            exec_lo = s16;
            if (exec_lo != 0u) {
                v39 = 0x1u & v35;
                v38 = u(f(v49) * f(v31));
                v35 = u(f(v48) * f(v32));
                v38 = u(f(v33) * -f(v48) + f(v38));
                v35 = u(f(v31) * -f(v51) + f(v35));
                v38 = u(f(v32) * f(v47) + f(v38));
                v35 = u(f(v33) * f(v47) + f(v35));
                v40 = u(-f(v48) * f(v35));
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v50) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v24 = (vcc_lo & 1u) != 0u ? v28 : v24;
                v28 = u(f(v51) * f(v10));
            }
            {
                uint c_out = exec_lo != 0u && (0x0u != v39) ? 1u : 0u;
                s16 = c_out;
                s17 = 0u;
            }
            if (exec_lo != 0u) {
                v39 = u(f(v51) * f(v33));
                v39 = u(f(v32) * -f(v49) + f(v39));
                v39 = u(f(v31) * f(v47) + f(v39));
                v31 = u(f(v48) * f(v31));
                v31 = u(f(v32) * f(v51) + f(v31));
                v31 = u(f(v33) * f(v49) + f(v31));
                v33 = u(-f(v51) * f(v39));
                v33 = u(f(v38) * f(v48) + f(v33));
                v40 = u(f(v39) * f(v49) + f(v40));
                v29 = (vcc_lo & 1u) != 0u ? v29 : v25;
                v32 = u(f(v47) * f(v35) + f(v33));
                v33 = u(f(v48) * f(v37));
                v26 = (vcc_lo & 1u) != 0u ? v30 : v26;
                v40 = u(f(v38) * f(v47) + f(v40));
                v38 = u(-f(v49) * f(v38));
                v38 = u(f(v35) * f(v51) + f(v38));
                v35 = u(f(v48) * f(v36));
                v38 = u(f(v39) * f(v47) + f(v38));
                v39 = u(f(v49) * f(v36));
                v28 = u(f(v37) * -f(v49) + f(v28));
                v39 = u(f(v10) * -f(v48) + f(v39));
                v33 = u(f(v36) * -f(v51) + f(v33));
                v24 = (s16 & 1u) != 0u ? v24 : 0x0u;
                v25 = (s16 & 1u) != 0u ? v29 : 0x0u;
                v26 = (s16 & 1u) != 0u ? v26 : 0x0u;
                v30 = u(f(v47) * f(v10) + f(v33));
                v38 = u(f(v48) * f(v31) + f(v38));
                v40 = u(f(v51) * f(v31) + f(v40));
                v32 = u(f(v49) * f(v31) + f(v32));
                v31 = u(f(v51) * f(v37) + f(v35));
                v28 = u(f(v36) * f(v47) + f(v28));
                v39 = u(f(v37) * f(v47) + f(v39));
                v31 = u(f(v10) * f(v49) + f(v31));
                v29 = u(f(v51) * f(v9) + f(v39));
                v31 = u(f(v47) * f(v9) + -f(v31));
                v24 = u(f(v38) * f(v27) + f(v24));
                v25 = u(f(v40) * f(v27) + f(v25));
                v26 = u(f(v32) * f(v27) + f(v26));
                v27 = u(f(v27) * f(v34));
                v28 = u(f(v9) * f(v48) + f(v28));
                v30 = u(f(v9) * f(v49) + f(v30));
            }
            {
                uint s_in = (s24 & 1u);
                uint s_old = exec_lo;
                exec_lo = (s_in & exec_lo);
                scc = exec_lo != 0u ? 1u : 0u;
                s20 = s_old;
                s21 = 0u;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    {
                        uint b_at = (v45 * 256u + 184u) >> 2;
                        v9 = PfxSimWord(description, uint(b_at + 0u));
                    }
                    {
                        uint b_at = (v45 * 256u + 80u) >> 2;
                        v32 = PfxSimWord(description, uint(b_at + 0u));
                        v33 = PfxSimWord(description, uint(b_at + 1u));
                        v34 = PfxSimWord(description, uint(b_at + 2u));
                        v35 = PfxSimWord(description, uint(b_at + 3u));
                    }
                }
                {
                    uint c_out = exec_lo != 0u && (0x0u != v9) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                {
                    uint s_in = (vcc_lo & 1u);
                    uint s_old = exec_lo;
                    exec_lo = (s_in & exec_lo);
                    scc = exec_lo != 0u ? 1u : 0u;
                    s22 = s_old;
                    s23 = 0u;
                }
                if (!(exec_lo == 0u)) {
                    {
                        uint c_out = exec_lo != 0u && (v9 > 0xffffffffu - v46) ? 1u : 0u;
                        if (exec_lo != 0u) v9 = v9 + v46;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v10 = v9 >> (0xbu & 31u);
                        v10 = v10 << (0x6u & 31u);
                        v10 = u(float(v10));
                        v12 = u(clamp(max(0.0, f(v11)), 0.0, 1.0));
                        v13 = 0x7ffu & v9;
                        v9 = u(f(v12) * f(0x427c0000u) + f(v10));
                        v12 = u(float(v13));
                        v13 = 0x3a000000u;
                    }
                    vcc_hi = 0x39800000u;
                    if (exec_lo != 0u) {
                        v10 = 0x3a800000u;
                    }
                    vcc_lo = 0x3a000000u;
                    if (exec_lo != 0u) {
                        v10 = u(clamp(f(v10) * f(v9) + f(vcc_lo), 0.0, 1.0));
                        v9 = u(clamp(f(v13) * f(v12) + f(vcc_hi), 0.0, 1.0));
                        {
                            float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v9), f(v10)), 0.0);
                            v32 = u(t_out.x);
                            v33 = u(t_out.y);
                            v34 = u(t_out.z);
                            v35 = u(t_out.w);
                        }
                    }
                }
                exec_lo = s22;
                if (exec_lo != 0u) {
                    {
                        uint b_at = (v45 * 256u + 192u) >> 2;
                        v9 = PfxSimWord(description, uint(b_at + 0u));
                    }
                    {
                        uint b_at = (v45 * 256u + 112u) >> 2;
                        v36 = PfxSimWord(description, uint(b_at + 0u));
                        v37 = PfxSimWord(description, uint(b_at + 1u));
                        v38 = PfxSimWord(description, uint(b_at + 2u));
                        v39 = PfxSimWord(description, uint(b_at + 3u));
                    }
                }
                {
                    uint c_out = exec_lo != 0u && (0x0u != v9) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                    exec_lo = c_out;
                }
                if (!(exec_lo == 0u)) {
                    {
                        uint c_out = exec_lo != 0u && (v9 > 0xffffffffu - v46) ? 1u : 0u;
                        if (exec_lo != 0u) v9 = v9 + v46;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v10 = v9 >> (0xbu & 31u);
                        v10 = v10 << (0x6u & 31u);
                        v10 = u(float(v10));
                        v12 = u(clamp(max(0.0, f(v11)), 0.0, 1.0));
                        v13 = 0x7ffu & v9;
                        v9 = u(f(v12) * f(0x427c0000u) + f(v10));
                        v12 = u(float(v13));
                        v13 = 0x3a000000u;
                    }
                    vcc_hi = 0x39800000u;
                    if (exec_lo != 0u) {
                        v10 = 0x3a800000u;
                    }
                    vcc_lo = 0x3a000000u;
                    if (exec_lo != 0u) {
                        v10 = u(clamp(f(v10) * f(v9) + f(vcc_lo), 0.0, 1.0));
                        v9 = u(clamp(f(v13) * f(v12) + f(vcc_hi), 0.0, 1.0));
                        {
                            float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v9), f(v10)), 0.0);
                            v36 = u(t_out.x);
                            v37 = u(t_out.y);
                            v38 = u(t_out.z);
                            v39 = u(t_out.w);
                        }
                    }
                }
                exec_lo = s22;
                if (exec_lo != 0u) {
                    {
                        uint b_at = (v45 * 256u + 188u) >> 2;
                        v9 = PfxSimWord(description, uint(b_at + 0u));
                    }
                    {
                        uint b_at = (v45 * 256u + 128u) >> 2;
                        v12 = PfxSimWord(description, uint(b_at + 0u));
                        v13 = PfxSimWord(description, uint(b_at + 1u));
                        v14 = PfxSimWord(description, uint(b_at + 2u));
                        v15 = PfxSimWord(description, uint(b_at + 3u));
                    }
                }
                {
                    uint c_out = exec_lo != 0u && (0x0u != v9) ? 1u : 0u;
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
                    {
                        uint c_out = exec_lo != 0u && (v9 > 0xffffffffu - v46) ? 1u : 0u;
                        if (exec_lo != 0u) v9 = v9 + v46;
                        vcc_lo = c_out;
                        vcc_hi = 0u;
                    }
                    if (exec_lo != 0u) {
                        v10 = v9 >> (0xbu & 31u);
                        v10 = v10 << (0x6u & 31u);
                        v10 = u(float(v10));
                        v11 = u(clamp(max(0.0, f(v11)), 0.0, 1.0));
                        v12 = 0x7ffu & v9;
                        v9 = u(f(v11) * f(0x427c0000u) + f(v10));
                        v11 = u(float(v12));
                        v12 = 0x3a000000u;
                    }
                    vcc_hi = 0x39800000u;
                    if (exec_lo != 0u) {
                        v10 = 0x3a800000u;
                    }
                    vcc_lo = 0x3a000000u;
                    if (exec_lo != 0u) {
                        v10 = u(clamp(f(v10) * f(v9) + f(vcc_lo), 0.0, 1.0));
                        v9 = u(clamp(f(v12) * f(v11) + f(vcc_hi), 0.0, 1.0));
                        {
                            float4 t_out = PfxSampleLod(curve_texture, SMP_LINEAR_CLAMP, float2(f(v9), f(v10)), 0.0);
                            v12 = u(t_out.x);
                            v13 = u(t_out.y);
                            v14 = u(t_out.z);
                            v15 = u(t_out.w);
                        }
                    }
                }
                exec_lo = s16;
            }
            {
                uint m_out = ((s20 & 1u) & (~(exec_lo & 1u) & 1u));
                scc = m_out != 0u ? 1u : 0u;
                exec_lo = m_out;
            }
            if (!(exec_lo == 0u)) {
                if (exec_lo != 0u) {
                    v36 = v28;
                }
                vcc_lo = 0x27bc86abu;
                if (exec_lo != 0u) {
                    v37 = v29;
                    v38 = v30;
                    v39 = v31;
                    v32 = v24;
                    v33 = v25;
                    v34 = v26;
                    v35 = v27;
                }
                {
                    uint c_out = exec_lo != 0u && (vcc_lo != v6) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                    exec_lo = c_out;
                }
                if (!(exec_lo == 0u)) {
                    if (exec_lo != 0u) {
                        v36 = v20;
                        v37 = v21;
                        v38 = v22;
                        v39 = v23;
                        v32 = v16;
                        v33 = v17;
                        v34 = v18;
                        v35 = v19;
                    }
                }
            }
        }
    }
    exec_lo = s14;
    if (exec_lo != 0u) {
        {
            uint b_at = (v44 * 128u + 116u) >> 2;
            v9 = PfxSimWord(emitter_in, uint(b_at + 0u));
            v10 = PfxSimWord(emitter_in, uint(b_at + 1u));
            v11 = PfxSimWord(emitter_in, uint(b_at + 2u));
        }
        {
            uint b_at = (v44 * 128u) >> 2;
            PfxSimStore(emitter_out, uint(b_at + 0u), v24);
            PfxSimStore(emitter_out, uint(b_at + 1u), v25);
            PfxSimStore(emitter_out, uint(b_at + 2u), v26);
            PfxSimStore(emitter_out, uint(b_at + 3u), v27);
        }
        {
            uint b_at = (v44 * 128u + 16u) >> 2;
            PfxSimStore(emitter_out, uint(b_at + 0u), v28);
            PfxSimStore(emitter_out, uint(b_at + 1u), v29);
            PfxSimStore(emitter_out, uint(b_at + 2u), v30);
            PfxSimStore(emitter_out, uint(b_at + 3u), v31);
        }
        {
            uint b_at = (v44 * 128u + 64u) >> 2;
            PfxSimStore(emitter_out, uint(b_at + 0u), v32);
            PfxSimStore(emitter_out, uint(b_at + 1u), v33);
            PfxSimStore(emitter_out, uint(b_at + 2u), v34);
            PfxSimStore(emitter_out, uint(b_at + 3u), v35);
        }
        {
            uint b_at = (v44 * 128u + 32u) >> 2;
            PfxSimStore(emitter_out, uint(b_at + 0u), v0);
            PfxSimStore(emitter_out, uint(b_at + 1u), v1);
            PfxSimStore(emitter_out, uint(b_at + 2u), v2);
            PfxSimStore(emitter_out, uint(b_at + 3u), v3);
        }
        {
            uint b_at = (v44 * 128u + 48u) >> 2;
            PfxSimStore(emitter_out, uint(b_at + 0u), v4);
            PfxSimStore(emitter_out, uint(b_at + 1u), v5);
            PfxSimStore(emitter_out, uint(b_at + 2u), v6);
            PfxSimStore(emitter_out, uint(b_at + 3u), v7);
        }
        {
            uint b_at = (v44 * 128u + 80u) >> 2;
            PfxSimStore(emitter_out, uint(b_at + 0u), v36);
            PfxSimStore(emitter_out, uint(b_at + 1u), v37);
            PfxSimStore(emitter_out, uint(b_at + 2u), v38);
            PfxSimStore(emitter_out, uint(b_at + 3u), v39);
        }
        {
            uint b_at = (v44 * 128u + 96u) >> 2;
            PfxSimStore(emitter_out, uint(b_at + 0u), v12);
            PfxSimStore(emitter_out, uint(b_at + 1u), v13);
            PfxSimStore(emitter_out, uint(b_at + 2u), v14);
            PfxSimStore(emitter_out, uint(b_at + 3u), v15);
        }
        {
            uint b_at = (v44 * 128u + 112u) >> 2;
            PfxSimStore(emitter_out, uint(b_at + 0u), v8);
            PfxSimStore(emitter_out, uint(b_at + 1u), v9);
            PfxSimStore(emitter_out, uint(b_at + 2u), v10);
            PfxSimStore(emitter_out, uint(b_at + 3u), v11);
        }
    }
    return;
}

[numthreads(64, 1, 1)]
void main(uint3 group_id : SV_GroupID, uint3 local_id : SV_GroupThreadID, uint3 dispatch_id : SV_DispatchThreadID) {
    pfx_group_id = group_id;
    pfx_local_id = local_id;
    pfx_dispatch_id = dispatch_id;
    PfxProgram();
}
