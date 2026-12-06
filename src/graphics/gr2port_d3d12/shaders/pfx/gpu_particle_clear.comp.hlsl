// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
// Structure-preserving SM 6.4 port of pfx/gpu_particle_clear.comp.
#include "common/pfx_common.hlsli"
cbuffer ParticleSimPfxRoot : register(b1) {
    uint2 particle_out_address_words;
};
#define particle_out_address ArenaMake(particle_out_address_words.x, particle_out_address_words.y)
static uint3 pfx_group_id;
static uint3 pfx_local_id;
static uint3 pfx_dispatch_id;
void PfxProgram() {
    uint v0 = 0u, v1 = 0u, v2 = 0u, v3 = 0u, v4 = 0u, v5 = 0u, v6 = 0u, v7 = 0u;
    uint v8 = 0u;
    uint s4 = 0u;
    uint vcc_lo = 0u, vcc_hi = 0u, exec_lo = 1u, scc = 0u, m0 = 0u;
    int pc = 0;
    ArenaRef particle_out = particle_out_address;
    s4 = pfx_group_id.x;
    v0 = pfx_local_id.x;
    if (exec_lo != 0u) {
        v1 = 0x3f800000u;
    }
    vcc_lo = s4 * 0x40u;
    {
        uint c_out = exec_lo != 0u && (vcc_lo > 0xffffffffu - v0) ? 1u : 0u;
        if (exec_lo != 0u) v8 = vcc_lo + v0;
        vcc_lo = c_out;
        vcc_hi = 0u;
    }
    if (exec_lo != 0u) {
        v0 = 0x3f800000u;
        v2 = 0x3f800000u;
        v3 = 0x3f800000u;
        v4 = 0x0u;
        v5 = 0x0u;
        v6 = 0x0u;
        v7 = 0x0u;
        {
            uint b_at = (v8 * 64u) >> 2;
            PfxSimStore(particle_out, uint(b_at + 0u), v4);
            PfxSimStore(particle_out, uint(b_at + 1u), v5);
            PfxSimStore(particle_out, uint(b_at + 2u), v6);
            PfxSimStore(particle_out, uint(b_at + 3u), v7);
        }
        {
            uint b_at = (v8 * 64u + 16u) >> 2;
            PfxSimStore(particle_out, uint(b_at + 0u), v4);
            PfxSimStore(particle_out, uint(b_at + 1u), v5);
            PfxSimStore(particle_out, uint(b_at + 2u), v6);
            PfxSimStore(particle_out, uint(b_at + 3u), v7);
        }
        {
            uint b_at = (v8 * 64u + 32u) >> 2;
            PfxSimStore(particle_out, uint(b_at + 0u), v0);
            PfxSimStore(particle_out, uint(b_at + 1u), v1);
            PfxSimStore(particle_out, uint(b_at + 2u), v2);
            PfxSimStore(particle_out, uint(b_at + 3u), v3);
        }
        {
            uint b_at = (v8 * 64u + 48u) >> 2;
            PfxSimStore(particle_out, uint(b_at + 0u), v4);
            PfxSimStore(particle_out, uint(b_at + 1u), v5);
            PfxSimStore(particle_out, uint(b_at + 2u), v6);
            PfxSimStore(particle_out, uint(b_at + 3u), v7);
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
