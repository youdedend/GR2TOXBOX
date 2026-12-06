// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Shared GCN-register ISA helpers, mesh unpackers, and bindless/arena accessors
// for the 88 non-UI `shaders/pfx/*` Shader Model 6.4 stages.

#ifndef GR2_COMMON_PFX_COMMON_HLSLI
#define GR2_COMMON_PFX_COMMON_HLSLI

#include "common/arena.hlsli"
#include "common/texel.hlsli"

cbuffer ArenaConstants : register(b0) {
    ArenaTable g_arena;
};

// Scene packets store 64-bit addresses as (u64(arena) << 32) | offset so host
// byte-offset arithmetic never crosses into the arena word: low word (+0) is
// offset, high word (+4) is arena.
ArenaRef PfxLoadRef(ArenaRef base, uint byte_offset) {
    uint2 words = ArenaBuffer(base, g_arena).Load2(base.offset + byte_offset);
    return ArenaMake(words.y, words.x);
}

uint PfxWord(ArenaRef base, uint word_index) {
    return ArenaBuffer(base, g_arena).Load(base.offset + word_index * 4u);
}

// During particle simulation compute passes, ARENA_PARTICLES is in
// D3D12_RESOURCE_STATE_UNORDERED_ACCESS. Routing reads of ARENA_PARTICLES
// through ArenaBufferRw avoids any simultaneous SRV+UAV subresource hazard.
uint PfxSimWord(ArenaRef base, uint word_index) {
    if (base.arena == ARENA_PARTICLES) {
        return ArenaBufferRw(base, g_arena).Load(base.offset + word_index * 4u);
    }
    return ArenaBuffer(base, g_arena).Load(base.offset + word_index * 4u);
}

void PfxSimStore(ArenaRef base, uint word_index, uint value) {
    ArenaBufferRw(base, g_arena).Store(base.offset + word_index * 4u, value);
}

float f(uint x) { return asfloat(x); }
uint u(float x) { return asuint(x); }
float mul_legacy(float a, float b) { return (a == 0.0 || b == 0.0) ? 0.0 : a * b; }
float max_legacy(float a, float b) { return a >= b ? a : b; }
float min_legacy(float a, float b) { return a < b ? a : b; }
float med3(float a, float b, float c) { return max(min(a, b), min(max(a, b), c)); }
uint cvt_i32(float x) {
    return isnan(x) ? 0u : uint(int(clamp(x, -2147483648.0, 2147483520.0)));
}
uint cvt_u32(float x) {
    return isnan(x) ? 0u : uint(clamp(x, 0.0, 4294967040.0));
}
uint abs_diff(uint a, uint b) { return a > b ? a - b : b - a; }
int sext24(uint a) { return int(a << 8) >> 8; }
uint bfe_u(uint a, uint o, uint w) {
    w &= 31u;
    return w == 0u ? 0u : ((a >> (o & 31u)) & ((1u << w) - 1u));
}
uint bfe_i(uint a, uint o, uint w) {
    w &= 31u;
    return w == 0u ? 0u : uint(int(a << (32u - (o & 31u) - w)) >> (32u - w));
}
uint s_bfe_u(uint a, uint b) { return bfe_u(a, b & 31u, (b >> 16) & 127u); }
uint s_bfe_i(uint a, uint b) { return bfe_i(a, b & 31u, (b >> 16) & 127u); }

// Pure 32-bit 64-bit high-word multiply and 3-term carry-out so DXIL never
// requires optional SFI0_Int64Ops on Xbox SraKmd_arden.
uint mul_hi_u(uint a, uint b) {
    uint a_lo = a & 0xffffu;
    uint a_hi = a >> 16u;
    uint b_lo = b & 0xffffu;
    uint b_hi = b >> 16u;
    uint p0 = a_lo * b_lo;
    uint p1 = a_lo * b_hi;
    uint p2 = a_hi * b_lo;
    uint p3 = a_hi * b_hi;
    uint mid = (p0 >> 16u) + (p1 & 0xffffu) + (p2 & 0xffffu);
    return p3 + (p1 >> 16u) + (p2 >> 16u) + (mid >> 16u);
}

uint mul_hi_i(uint a, uint b) {
    uint hi = mul_hi_u(a, b);
    if ((a & 0x80000000u) != 0u) hi -= b;
    if ((b & 0x80000000u) != 0u) hi -= a;
    return hi;
}

uint add_carry3(uint a, uint b, uint c) {
    uint s1 = a + b;
    uint c1 = s1 < a ? 1u : 0u;
    uint s2 = s1 + c;
    uint c2 = s2 < s1 ? 1u : 0u;
    return c1 | c2;
}

uint packHalf2x16(float2 v) {
    return f32tof16(v.x) | (f32tof16(v.y) << 16u);
}

float2 unpackHalf2x16(uint x) {
    return UnpackHalf2x16(x);
}

float2 unpackUnorm2x16(uint x) {
    return UnpackUnorm2x16(x);
}

float4 unpackUnorm4x8(uint x) {
    return UnpackUnorm4x8(x);
}

int2 PfxTexSize(uint handle) {
    return int2(FetchTexelSize(handle));
}

float4 PfxSample(uint handle, uint smp, float2 uv) {
    return DescriptorTex2D(handle).Sample(DescriptorSampler(smp), uv);
}

float4 PfxSampleBias(uint handle, uint smp, float2 uv, float bias) {
    return DescriptorTex2D(handle).SampleBias(DescriptorSampler(smp), uv, bias);
}

float4 PfxSampleLod(uint handle, uint smp, float2 uv, float lod) {
    return DescriptorTex2D(handle).SampleLevel(DescriptorSampler(smp), uv, lod);
}

float4 PfxSampleGrad(uint handle, uint smp, float2 uv, float2 ddx_uv, float2 ddy_uv) {
    return DescriptorTex2D(handle).SampleGrad(DescriptorSampler(smp), uv, ddx_uv, ddy_uv);
}

float4 PfxSample3DLod(uint handle, uint smp, float3 uvw, float lod) {
    return DescriptorVolume(handle).SampleLevel(DescriptorSampler(smp), uvw, lod);
}

float4 PfxSampleCubeLod(uint handle, uint smp, float3 dir, float lod) {
    return DescriptorCube(handle).SampleLevel(DescriptorSampler(smp), dir, lod);
}

float4 PfxFetch(uint handle, int2 pixel, int mip) {
    return DescriptorTex2D(handle).Load(int3(pixel, mip));
}

float4 PfxGatherAlpha(uint handle, uint smp, float2 uv) {
    return DescriptorTex2D(handle).GatherAlpha(DescriptorSampler(smp), uv);
}

float PfxShadowArray(uint handle, float4 coord) {
    return DescriptorDepthArray(handle).SampleCmpLevelZero(
        DescriptorComparisonSampler(SMP_COMPARISON), coord.xyz, coord.w);
}

float PfxShadow2D(uint handle, float3 coord) {
    return DescriptorDepth(handle).SampleCmpLevelZero(
        DescriptorComparisonSampler(SMP_COMPARISON), coord.xy, coord.z);
}

void PfxStoreRgba8(uint handle, uint row_pitch, uint base_offset, int2 p, float4 v) {
    uint4 bytes = uint4(round(saturate(v) * 255.0));
    uint packed = bytes.x | (bytes.y << 8u) | (bytes.z << 16u) | (bytes.w << 24u);
    DescriptorRawRw(handle).Store(base_offset + uint(p.y) * row_pitch + uint(p.x) * 4u, packed);
}

void PfxStoreR32f(uint handle, uint row_pitch, uint base_offset, int2 p, float4 v) {
    DescriptorRawRw(handle).Store(base_offset + uint(p.y) * row_pitch + uint(p.x) * 4u, asuint(v.x));
}

void PfxStoreRgba16f(uint handle, uint row_pitch, uint base_offset, int2 p, float4 v) {
    uint2 packed = uint2(packHalf2x16(v.xy), packHalf2x16(v.zw));
    DescriptorRawRw(handle).Store2(base_offset + uint(p.y) * row_pitch + uint(p.x) * 8u, packed);
}

// EnemyMesh layout (128 bytes in std430):
//   +0  vertices (8B), +8 skin (8B), +16 palette (8B), +24 stride, +28 displacement,
//   +32 elements[16] (64B), +96 maps[8] (32B).
struct EnemyMesh {
    ArenaRef vertices;
    ArenaRef skin;
    ArenaRef palette;
    uint stride;
    uint displacement;
    uint elements[16];
    uint maps[8];
};

EnemyMesh LoadEnemyMesh(ArenaRef base) {
    EnemyMesh m;
    m.vertices = PfxLoadRef(base, 0u);
    m.skin = PfxLoadRef(base, 8u);
    m.palette = PfxLoadRef(base, 16u);
    m.stride = PfxWord(base, 6u);
    m.displacement = PfxWord(base, 7u);
    [unroll] for (uint i = 0u; i < 16u; ++i) {
        m.elements[i] = PfxWord(base, 8u + i);
    }
    [unroll] for (uint j = 0u; j < 8u; ++j) {
        m.maps[j] = PfxWord(base, 24u + j);
    }
    return m;
}

uint4 PfxEnemyElement(EnemyMesh mesh, uint element, uint vertex_index) {
    const uint one = 0x3f800000u;
    const uint format = element >> 8u;
    if (format == 0u || ArenaIsNull(mesh.vertices)) {
        return uint4(0u, 0u, 0u, one);
    }
    ArenaRef at = ArenaAdd(mesh.vertices, vertex_index * mesh.stride + (element & 0xffu));
    if (format == 2u) {
        return uint4(PfxWord(at, 0u), PfxWord(at, 1u), 0u, one);
    }
    if (format == 3u) {
        return uint4(PfxWord(at, 0u), PfxWord(at, 1u), PfxWord(at, 2u), one);
    }
    if (format == 4u) {
        return uint4(PfxWord(at, 0u), PfxWord(at, 1u), PfxWord(at, 2u), PfxWord(at, 3u));
    }
    if (format == 6u) {
        return uint4(asuint(unpackHalf2x16(PfxWord(at, 0u))), 0u, one);
    }
    if (format == 7u) {
        return asuint(float4(unpackHalf2x16(PfxWord(at, 0u)), unpackHalf2x16(PfxWord(at, 1u))));
    }
    if (format == 10u) {
        return asuint(float4(unpackUnorm2x16(PfxWord(at, 0u)), unpackUnorm2x16(PfxWord(at, 1u))));
    }
    if (format == 12u) {
        const uint word = PfxWord(at, 0u);
        return uint4(uint(int(word << 16) >> 16), uint(int(word) >> 16), 0u, 1u);
    }
    if (format == 13u) {
        const uint w0 = PfxWord(at, 0u);
        const uint w1 = PfxWord(at, 1u);
        return uint4(uint(int(w0 << 16) >> 16), uint(int(w0) >> 16),
                     uint(int(w1 << 16) >> 16), uint(int(w1) >> 16));
    }
    if (format == 16u) {
        return asuint(unpackUnorm4x8(PfxWord(at, 0u)));
    }
    if (format == 20u) {
        const uint word = PfxWord(at, 0u);
        return uint4(asuint(unpackHalf2x16((word << 4) & 0x7ff0u).x),
                     asuint(unpackHalf2x16((word >> 7) & 0x7ff0u).x),
                     asuint(unpackHalf2x16((word >> 17) & 0x7fe0u).x), one);
    }
    return uint4(0u, 0u, 0u, one);
}

uint4 PfxEnemySkin(EnemyMesh mesh, uint semantic, uint vertex_index) {
    if (ArenaIsNull(mesh.skin)) {
        return uint4(0u, 0u, 0u, 0u);
    }
    ArenaRef at = ArenaAdd(mesh.skin, vertex_index * 16u);
    if (semantic == 1u) {
        return asuint(float4(unpackHalf2x16(PfxWord(at, 0u)), unpackHalf2x16(PfxWord(at, 1u))));
    }
    const uint w2 = PfxWord(at, 2u);
    const uint w3 = PfxWord(at, 3u);
    return uint4(uint(int(w2 << 16) >> 16), uint(int(w2) >> 16),
                 uint(int(w3 << 16) >> 16), uint(int(w3) >> 16));
}

// EffectMesh layout (80 bytes in std430):
//   +0 vertices (8B), +8 skin (8B), +16 palette (8B), +24 stride, +28 position,
//   +32 texcoord, +36 texcoord1, +40 normal, +44 tangent, +48 vertex_color,
//   +52 displacement, +56 color_maps[5] (20B), +76 reflection.
struct EffectMesh {
    ArenaRef vertices;
    ArenaRef skin;
    ArenaRef palette;
    uint stride;
    uint position;
    uint texcoord;
    uint texcoord1;
    uint normal;
    uint tangent;
    uint vertex_color;
    uint displacement;
    uint color_maps[5];
    uint reflection;
};

EffectMesh LoadEffectMesh(ArenaRef base) {
    EffectMesh m;
    m.vertices = PfxLoadRef(base, 0u);
    m.skin = PfxLoadRef(base, 8u);
    m.palette = PfxLoadRef(base, 16u);
    m.stride = PfxWord(base, 6u);
    m.position = PfxWord(base, 7u);
    m.texcoord = PfxWord(base, 8u);
    m.texcoord1 = PfxWord(base, 9u);
    m.normal = PfxWord(base, 10u);
    m.tangent = PfxWord(base, 11u);
    m.vertex_color = PfxWord(base, 12u);
    m.displacement = PfxWord(base, 13u);
    [unroll] for (uint i = 0u; i < 5u; ++i) {
        m.color_maps[i] = PfxWord(base, 14u + i);
    }
    m.reflection = PfxWord(base, 19u);
    return m;
}

ArenaRef PfxMeshElement(EffectMesh mesh, uint element, uint vertex_index) {
    return ArenaAdd(mesh.vertices, vertex_index * mesh.stride + (element & 0xffu));
}

float3 PfxMeshPosition(EffectMesh mesh, uint vertex_index) {
    if (ArenaIsNull(mesh.vertices)) {
        return float3(0.0, 0.0, 0.0);
    }
    ArenaRef at = PfxMeshElement(mesh, mesh.position, vertex_index);
    if ((mesh.position >> 8u) == 7u) {
        return float3(unpackHalf2x16(PfxWord(at, 0u)), unpackHalf2x16(PfxWord(at, 1u)).x);
    }
    return float3(f(PfxWord(at, 0u)), f(PfxWord(at, 1u)), f(PfxWord(at, 2u)));
}

int2 PfxMeshTexcoord(EffectMesh mesh, uint element, uint vertex_index) {
    if ((element >> 8u) != 12u || ArenaIsNull(mesh.vertices)) {
        return int2(0, 0);
    }
    const uint word = PfxWord(PfxMeshElement(mesh, element, vertex_index), 0u);
    return int2(int(word << 16) >> 16, int(word) >> 16);
}

float4 PfxMeshColor(EffectMesh mesh, uint vertex_index) {
    const uint format = mesh.vertex_color >> 8u;
    if (format == 0u || ArenaIsNull(mesh.vertices)) {
        return float4(1.0, 1.0, 1.0, 1.0);
    }
    ArenaRef at = PfxMeshElement(mesh, mesh.vertex_color, vertex_index);
    if (format == 16u) {
        return unpackUnorm4x8(PfxWord(at, 0u));
    }
    if (format == 10u) {
        return float4(unpackUnorm2x16(PfxWord(at, 0u)), unpackUnorm2x16(PfxWord(at, 1u)));
    }
    return float4(unpackHalf2x16(PfxWord(at, 0u)), unpackHalf2x16(PfxWord(at, 1u)));
}

float3 PfxMeshNormal(EffectMesh mesh, uint vertex_index) {
    if ((mesh.normal >> 8u) == 0u || ArenaIsNull(mesh.vertices)) {
        return float3(0.5, 0.5, 0.5);
    }
    const uint word = PfxWord(PfxMeshElement(mesh, mesh.normal, vertex_index), 0u);
    return float3(unpackHalf2x16((word << 4) & 0x7ff0u).x,
                  unpackHalf2x16((word >> 7) & 0x7ff0u).x,
                  unpackHalf2x16((word >> 17) & 0x7fe0u).x);
}

float4 PfxMeshTangent(EffectMesh mesh, uint vertex_index) {
    if ((mesh.tangent >> 8u) == 0u || ArenaIsNull(mesh.vertices)) {
        return float4(0.0, 0.0, 0.0, 0.0);
    }
    ArenaRef at = PfxMeshElement(mesh, mesh.tangent, vertex_index);
    return float4(unpackHalf2x16(PfxWord(at, 0u)), unpackHalf2x16(PfxWord(at, 1u)));
}

#endif // GR2_COMMON_PFX_COMMON_HLSLI
