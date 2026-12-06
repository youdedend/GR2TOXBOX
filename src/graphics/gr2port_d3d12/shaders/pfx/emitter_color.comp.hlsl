// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/emitter_color.comp.
#include "common/pfx_common.hlsli"
cbuffer ParticleSimPfxRoot : register(b1) {
    uint2 emitter_in_address_words;
    uint2 description_address_words;
    uint2 color_out_address_words;
    uint2 per_scene_address_words;
};
#define emitter_in_address ArenaMake(emitter_in_address_words.x, emitter_in_address_words.y)
#define description_address ArenaMake(description_address_words.x, description_address_words.y)
#define color_out_address ArenaMake(color_out_address_words.x, color_out_address_words.y)
#define per_scene_address ArenaMake(per_scene_address_words.x, per_scene_address_words.y)
cbuffer ParticleSimPassTextures : register(b2) {
    uint color_texture;
    uint3 psim_tex_pad;
};
static uint3 pfx_group_id;
static uint3 pfx_local_id;
static uint3 pfx_dispatch_id;
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u, v9 = 0u, v10 = 0u, v11 = 0u, v12 = 0u, v13 = 0u, v14 = 0u, v15 = 0u;
    uint v16 = 0u, v17 = 0u, v18 = 0u, v19 = 0u, v20 = 0u, v21 = 0u, v22 = 0u, v23 = 0u;
    uint v24 = 0u, v25 = 0u, v26 = 0u, v27 = 0u;
    uint s14 = 0u, s15 = 0u, s16 = 0u, s17 = 0u, s18 = 0u, s19 = 0u, s20 = 0u, s21 = 0u;
    uint s22 = 0u, s23 = 0u, s28 = 0u, s29 = 0u, s30 = 0u, s31 = 0u, s36 = 0u, s37 = 0u;
    uint s38 = 0u, s39 = 0u, s40 = 0u, s41 = 0u, s42 = 0u, s43 = 0u, s44 = 0u, s45 = 0u;
    uint s46 = 0u, s47 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef emitter_in = emitter_in_address;
    ArenaRef description = description_address;
    ArenaRef color_out = color_out_address;
    ArenaRef per_scene = per_scene_address;
    s14 = pfx_group_id.x;
    v0 = pfx_local_id.x;
    vcc_lo = s14 * 0x40u;
    if (exec_lo != 0u) {
        v24 = abs_diff(vcc_lo, 0x0u) + v0;
        {
            uint b_at = (v24 * 128u + 40u) >> 2;
            v0 = PfxSimWord(emitter_in, uint(b_at + 0u));
        }
    }
    vcc_lo = 0x27bc86aau;
    {
        uint c_out = exec_lo != 0u && (vcc_lo != v0) ? 1u : 0u;
        vcc_lo = c_out;
        vcc_hi = 0u;
        exec_lo = c_out;
    }
    if (!(exec_lo == 0u)) {
        if (exec_lo != 0u) {
            {
                uint b_at = (v24 * 128u + 32u) >> 2;
                v3 = PfxSimWord(emitter_in, uint(b_at + 0u));
            }
            {
                uint b_at = (v3 * 256u + 16u) >> 2;
                v0 = PfxSimWord(description, uint(b_at + 0u));
            }
        }
        {
            uint c_out = exec_lo != 0u && (0x1u == v0) ? 1u : 0u;
            vcc_lo = c_out;
            vcc_hi = 0u;
            exec_lo = c_out;
        }
        if (!(exec_lo == 0u)) {
            s14 = 0x3d086595u;
            if (exec_lo != 0u) {
                {
                    uint b_at = (v24 * 128u + 44u) >> 2;
                    v0 = PfxSimWord(emitter_in, uint(b_at + 0u));
                }
                {
                    uint b_at = (v24 * 128u + 112u) >> 2;
                    v1 = PfxSimWord(emitter_in, uint(b_at + 0u));
                }
                {
                    uint b_at = (v3 * 256u) >> 2;
                    v2 = PfxSimWord(description, uint(b_at + 0u));
                }
            }
            {
                uint c_out = exec_lo != 0u && (0x0u == v1) ? 1u : 0u;
                vcc_lo = c_out;
                vcc_hi = 0u;
            }
            if (exec_lo != 0u) {
                v0 = u(f(v0) - f(v2));
            }
            {
                uint c_out = exec_lo != 0u && (f(s14) >= f(v0)) ? 1u : 0u;
                s14 = c_out;
                s15 = 0u;
            }
            {
                uint m_out = ((vcc_lo & 1u) & (s14 & 1u));
                scc = m_out != 0u ? 1u : 0u;
                vcc_lo = m_out;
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
                    {
                        uint b_at = (v24 * 128u + 48u) >> 2;
                        v11 = PfxSimWord(emitter_in, uint(b_at + 0u));
                    }
                    {
                        uint b_at = (v24 * 128u) >> 2;
                        v0 = PfxSimWord(emitter_in, uint(b_at + 0u));
                        v1 = PfxSimWord(emitter_in, uint(b_at + 1u));
                        v2 = PfxSimWord(emitter_in, uint(b_at + 2u));
                    }
                    {
                        uint b_at = (v3 * 256u + 112u) >> 2;
                        v6 = PfxSimWord(description, uint(b_at + 0u));
                        v7 = PfxSimWord(description, uint(b_at + 1u));
                        v8 = PfxSimWord(description, uint(b_at + 2u));
                    }
                    {
                        uint b_at = (v3 * 256u + 96u) >> 2;
                        v3 = PfxSimWord(description, uint(b_at + 0u));
                        v4 = PfxSimWord(description, uint(b_at + 1u));
                        v5 = PfxSimWord(description, uint(b_at + 2u));
                    }
                }
                s16 = PfxSimWord(per_scene, uint(0));
                s17 = PfxSimWord(per_scene, uint(1));
                s18 = PfxSimWord(per_scene, uint(2));
                s19 = PfxSimWord(per_scene, uint(3));
                s20 = PfxSimWord(per_scene, uint(4));
                s21 = PfxSimWord(per_scene, uint(5));
                s22 = PfxSimWord(per_scene, uint(6));
                s23 = PfxSimWord(per_scene, uint(7));
                s28 = PfxSimWord(per_scene, uint(8));
                s29 = PfxSimWord(per_scene, uint(9));
                s30 = PfxSimWord(per_scene, uint(10));
                s31 = PfxSimWord(per_scene, uint(11));
                s36 = PfxSimWord(per_scene, uint(28));
                s37 = PfxSimWord(per_scene, uint(29));
                s38 = PfxSimWord(per_scene, uint(30));
                s39 = PfxSimWord(per_scene, uint(31));
                s40 = PfxSimWord(per_scene, uint(16));
                s41 = PfxSimWord(per_scene, uint(17));
                s42 = PfxSimWord(per_scene, uint(18));
                s43 = PfxSimWord(per_scene, uint(19));
                s44 = PfxSimWord(per_scene, uint(20));
                s45 = PfxSimWord(per_scene, uint(21));
                s46 = PfxSimWord(per_scene, uint(22));
                s47 = PfxSimWord(per_scene, uint(23));
                s14 = PfxSimWord(per_scene, uint(64));
                s15 = PfxSimWord(per_scene, uint(65));
                if (exec_lo != 0u) {
                    v24 = v24 << (0x4u & 31u);
                    v10 = s19;
                    v9 = s23;
                    v15 = s31;
                    v16 = s39;
                    v18 = u(1.0 / f(s15));
                    v25 = u(1.0 / f(s14));
                    v12 = 0x9u & v11;
                    v12 = uint(countbits(v12)) + 0x0u;
                    v12 = 0x1u & v12;
                    v12 = v12 << (0x13u & 31u);
                    v11 = v11 >> (0x1u & 31u);
                    v11 = v11 | v12;
                    v12 = 0x9u & v11;
                    v12 = uint(countbits(v12)) + 0x0u;
                    v12 = 0x1u & v12;
                    v12 = v12 << (0x13u & 31u);
                    v13 = v11 >> (0x1u & 31u);
                    v13 = v13 | v12;
                    v12 = 0x9u & v13;
                    v12 = uint(countbits(v12)) + 0x0u;
                    v12 = 0x1u & v12;
                    v12 = v12 << (0x13u & 31u);
                    v14 = v13 >> (0x1u & 31u);
                    v12 = v14 | v12;
                    v12 = 0xc6395u ^ v12;
                    v12 = u(float(v12));
                    v13 = 0xc6395u ^ v13;
                    v11 = 0xc6395u ^ v11;
                    v14 = u(f(0x3b800000u) * f(v12));
                    v12 = u(f(0x3ac01c14u) * f(v12));
                    v12 = u(frac(abs(f(v12))));
                    v13 = u(float(v13));
                    v11 = u(float(v11));
                    v12 = u(f(0x402a91b9u) * f(v12));
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v14)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v14 = u(f(0x3b800000u) * f(v13));
                    v12 = (vcc_lo & 1u) != 0u ? (v12 ^ 0x80000000u) : v12;
                    v8 = u(f(v8) - f(v5));
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v14)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v14 = u(f(0x3b800000u) * f(v11));
                    v11 = u(f(0x3ac01c14u) * f(v11));
                    v11 = u(frac(abs(f(v11))));
                    v11 = u(f(0x402a91b9u) * f(v11));
                    v13 = u(f(0x3ac01c14u) * f(v13));
                    v13 = u(frac(abs(f(v13))));
                    v13 = u(f(0x402a91b9u) * f(v13));
                    v13 = (vcc_lo & 1u) != 0u ? (v13 ^ 0x80000000u) : v13;
                }
                {
                    uint c_out = exec_lo != 0u && (0.0 > f(v14)) ? 1u : 0u;
                    vcc_lo = c_out;
                    vcc_hi = 0u;
                }
                if (exec_lo != 0u) {
                    v11 = (vcc_lo & 1u) != 0u ? (v11 ^ 0x80000000u) : v11;
                    v2 = u(f(v5) + f(v2));
                    v5 = u(f(v12) * f(v8));
                    v2 = u(f(v5) * f(0x3ec01c14u) + f(v2));
                    v5 = u(f(v6) - f(v3));
                    v5 = u(f(v11) * f(v5));
                    v3 = u(f(v5) * f(0x3ec01c14u) + f(v3));
                    v0 = u(f(v0) + f(v3));
                    v3 = u(f(v7) - f(v4));
                    v3 = u(f(v13) * f(v3));
                    v3 = u(f(v3) * f(0x3ec01c14u) + f(v4));
                    v4 = u(f(v3) + f(v1));
                    v10 = u(f(s16) * f(v0) + f(v10));
                    v1 = u(f(s28) * f(v0) + f(v15));
                    v10 = u(f(s17) * f(v4) + f(v10));
                    v9 = u(f(s20) * f(v0) + f(v9));
                    v10 = u(f(s18) * f(v2) + f(v10));
                    v9 = u(f(s21) * f(v4) + f(v9));
                    v1 = u(f(s29) * f(v4) + f(v1));
                    v5 = u(f(s40) * f(v10));
                    v6 = u(f(s44) * f(v10));
                    v9 = u(f(s22) * f(v2) + f(v9));
                    v3 = u(f(s41) * f(v9) + f(v5));
                    v0 = u(f(s30) * f(v2) + f(v1));
                    v1 = u(f(s36) * f(v10) + f(v16));
                    v5 = u(f(s45) * f(v9) + f(v6));
                    v1 = u(f(s37) * f(v9) + f(v1));
                    v3 = u(f(s42) * f(v0) + f(v3));
                    v1 = u(f(s38) * f(v0) + f(v1));
                    v5 = u(f(s46) * f(v0) + f(v5));
                    v2 = u(f(s43) + f(v3));
                    v0 = u(1.0 / f(v1));
                    v4 = u(f(s47) + f(v5));
                    v1 = u(f(v0) * f(v2));
                    v2 = u(-f(v0) * f(v4));
                    v2 = u(0.5 * f(v2) + 0.5);
                    v6 = u(clamp(max(0.0, f(v2)), 0.0, 1.0));
                    v9 = v6;
                    v10 = 0x3f800000u;
                    v4 = u(0.5 * f(v1) + 0.5);
                    v12 = 0x3f800000u;
                    v8 = u(clamp(f(v4) - f(v25), 0.0, 1.0));
                    {
                        float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v8), f(v9)), f(v10));
                        v15 = u(t_out.x);
                        v16 = u(t_out.y);
                        v17 = u(t_out.z);
                    }
                    v9 = u(clamp(f(v2) - f(v18), 0.0, 1.0));
                    v10 = 0x3f800000u;
                    v11 = v9;
                    v1 = u(clamp(f(v18) + f(v2), 0.0, 1.0));
                    v0 = v8;
                    v2 = 0x3f800000u;
                    {
                        float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v8), f(v9)), f(v10));
                        v18 = u(t_out.x);
                        v19 = u(t_out.y);
                        v20 = u(t_out.z);
                    }
                    {
                        float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v0), f(v1)), f(v2));
                        v21 = u(t_out.x);
                        v22 = u(t_out.y);
                        v23 = u(t_out.z);
                    }
                    v10 = u(clamp(max(0.0, f(v4)), 0.0, 1.0));
                    v5 = v10;
                    v7 = 0x3f800000u;
                    v2 = u(clamp(f(v25) + f(v4), 0.0, 1.0));
                    {
                        float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v10), f(v11)), f(v12));
                        v12 = u(t_out.x);
                        v13 = u(t_out.y);
                        v14 = u(t_out.z);
                    }
                    {
                        float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v5), f(v6)), f(v7));
                        v25 = u(t_out.x);
                        v26 = u(t_out.y);
                        v27 = u(t_out.z);
                    }
                    v11 = v1;
                }
                vcc_lo = 0x3de38e39u;
                if (exec_lo != 0u) {
                    v4 = u(f(v19) + f(v16));
                    v3 = u(f(v20) + f(v17));
                    v0 = u(f(v18) + f(v15));
                    v4 = u(f(v4) + f(v22));
                    v3 = u(f(v3) + f(v23));
                    v0 = u(f(v0) + f(v21));
                    v5 = u(f(v4) + f(v13));
                    v4 = 0x3f800000u;
                    v13 = u(f(v3) + f(v14));
                    v3 = v9;
                    v0 = u(f(v0) + f(v12));
                    v12 = 0x3f800000u;
                    {
                        float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v10), f(v11)), f(v12));
                        v18 = u(t_out.x);
                        v19 = u(t_out.y);
                        v20 = u(t_out.z);
                    }
                    {
                        float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v2), f(v3)), f(v4));
                        v7 = u(t_out.x);
                        v8 = u(t_out.y);
                        v9 = u(t_out.z);
                    }
                    v3 = v6;
                    v4 = 0x3f800000u;
                    {
                        float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v2), f(v3)), f(v4));
                        v10 = u(t_out.x);
                        v11 = u(t_out.y);
                        v12 = u(t_out.z);
                    }
                    v5 = u(f(v5) + f(v26));
                    v13 = u(f(v13) + f(v27));
                    v0 = u(f(v0) + f(v25));
                    v17 = 0x3f800000u;
                    v4 = u(f(v5) + f(v19));
                    v3 = u(f(v13) + f(v20));
                    v0 = u(f(v0) + f(v18));
                    v5 = u(f(v0) + f(v7));
                    v6 = u(f(v4) + f(v8));
                    v4 = 0x3f800000u;
                    v7 = u(f(v3) + f(v9));
                    v3 = v1;
                    {
                        float4 t_out = PfxSampleLod(color_texture, SMP_LINEAR_CLAMP, float2(f(v2), f(v3)), f(v4));
                        v0 = u(t_out.x);
                        v1 = u(t_out.y);
                        v2 = u(t_out.z);
                    }
                    v5 = u(f(v5) + f(v10));
                    v6 = u(f(v6) + f(v11));
                    v7 = u(f(v7) + f(v12));
                    v0 = u(f(v5) + f(v0));
                    v1 = u(f(v6) + f(v1));
                    v2 = u(f(v7) + f(v2));
                    v0 = u(clamp(f(vcc_lo) * f(v0), 0.0, 1.0));
                    v1 = u(clamp(f(vcc_lo) * f(v1), 0.0, 1.0));
                    v2 = u(clamp(f(vcc_lo) * f(v2), 0.0, 1.0));
                    v0 = u(log2(abs(f(v0))));
                    v1 = u(log2(abs(f(v1))));
                    v2 = u(log2(abs(f(v2))));
                    v0 = u(f(0x3ee8ba2eu) * f(v0));
                    v1 = u(f(0x3ee8ba2eu) * f(v1));
                    v2 = u(f(0x3ee8ba2eu) * f(v2));
                    v14 = u(exp2(f(v0)));
                    v15 = u(exp2(f(v1)));
                    v16 = u(exp2(f(v2)));
                    {
                        uint b_at = (v24) >> 2;
                        PfxSimStore(color_out, uint(b_at + 0u), v14);
                        PfxSimStore(color_out, uint(b_at + 1u), v15);
                        PfxSimStore(color_out, uint(b_at + 2u), v16);
                        PfxSimStore(color_out, uint(b_at + 3u), v17);
                    }
                }
            }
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
