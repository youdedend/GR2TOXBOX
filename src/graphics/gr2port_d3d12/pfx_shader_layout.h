// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <cstddef>
#include <cstdint>

#include "graphics/gr2port_d3d12/shader_batch_layout.h"

namespace Gr2Port::D3D12::PfxLayout {

using Ref = ShaderBatch::Ref;

/// Encodes an ArenaRef / Ref as the 64-bit packet value expected by PfxLoadRef:
/// low 32 bits = byte offset, high 32 bits = arena index.
[[nodiscard]] constexpr std::uint64_t EncodePacketRef(Ref r) noexcept {
    return (static_cast<std::uint64_t>(r.arena) << 32u) | static_cast<std::uint64_t>(r.offset);
}

template <typename R>
[[nodiscard]] constexpr std::uint64_t EncodePacketRef(R r) noexcept {
    return (static_cast<std::uint64_t>(r.arena) << 32u) | static_cast<std::uint64_t>(r.offset);
}

template <typename R>
[[nodiscard]] constexpr Ref ToRootRef(R r) noexcept {
    return Ref{r.arena, r.offset};
}

// 1. Enemies (enemy*, enemy_core*, enemy_boss*): b1 = 32B, b2 = 16B
struct EnemyDrawRoot {
    Ref draws;
    Ref point_lights;
    Ref light_grid;
    std::uint32_t base_instance = 0;
    std::uint32_t first_vertex = 0;
};
static_assert(sizeof(EnemyDrawRoot) == 32);
static_assert(offsetof(EnemyDrawRoot, base_instance) == 24);

struct EnemyPassTextures {
    std::uint32_t self_translucent_color = 0;
    std::uint32_t pad[3]{};
};
static_assert(sizeof(EnemyPassTextures) == 16);

// 2. CharacterGlass & Metaballs: b1 = 16B, b2 = 16B
struct SimplePfxDrawRoot {
    Ref draws;
    std::uint32_t base_instance = 0;
    std::uint32_t first_vertex = 0;
};
static_assert(sizeof(SimplePfxDrawRoot) == 16);

struct CharacterGlassPassTextures {
    std::uint32_t shadow_map = 0;
    std::uint32_t last_shadow_map = 0;
    std::uint32_t pad[2]{};
};
static_assert(sizeof(CharacterGlassPassTextures) == 16);

// 3. Effects & Water: b1 = 40B, b2 = 16B
struct EffectWaterDrawRoot {
    Ref draws;
    Ref lights;
    Ref point_lights;
    Ref light_grid;
    std::uint32_t base_instance = 0;
    std::uint32_t first_vertex = 0;
};
static_assert(sizeof(EffectWaterDrawRoot) == 40);
static_assert(offsetof(EffectWaterDrawRoot, base_instance) == 32);

struct EffectWaterPassTextures {
    std::uint32_t depth_texture = 0;
    std::uint32_t background_texture = 0;
    std::uint32_t shadow_map = 0;
    std::uint32_t last_shadow_map = 0;
};
static_assert(sizeof(EffectWaterPassTextures) == 16);

// 4. Fullscreen / Post-FX / 2D-UAV compute stages
struct ShadowTracePfxRoot {
    Ref constants;
    Ref point_lights;
    Ref light_grid;
};
static_assert(sizeof(ShadowTracePfxRoot) == 24);

struct ShadowTracePassTextures {
    std::uint32_t scene_depth = 0;
    std::uint32_t pad[3]{};
};
static_assert(sizeof(ShadowTracePassTextures) == 16);

struct SurfaceBlurPfxRoot {
    Ref axis;
    std::uint32_t pad[2]{};
};
static_assert(sizeof(SurfaceBlurPfxRoot) == 16);

struct SurfaceBlurPassTextures {
    std::uint32_t source_texture = 0;
    std::uint32_t mask_texture = 0;
    std::uint32_t pad[2]{};
};
static_assert(sizeof(SurfaceBlurPassTextures) == 16);

struct AntialiasPfxRoot {
    Ref constants;
    std::uint32_t output_raw = 0;
    std::uint32_t row_pitch = 0;
    std::uint32_t output_offset = 0;
    std::uint32_t scene_texture = 0;
};
static_assert(sizeof(AntialiasPfxRoot) == 24);

struct AntialiasPassTextures {
    std::uint32_t color_texture = 0;
    std::uint32_t history_texture = 0;
    std::uint32_t velocity_texture = 0;
    std::uint32_t pad0 = 0;
};
static_assert(sizeof(AntialiasPassTextures) == 16);

struct RawImageComputePfxRoot {
    Ref constants;
    std::uint32_t output_raw = 0;
    std::uint32_t row_pitch = 0;
    std::uint32_t output_offset = 0;
    std::uint32_t pad0 = 0;
};
static_assert(sizeof(RawImageComputePfxRoot) == 24);

struct BackupPassTextures {
    std::uint32_t input_texture = 0;
    std::uint32_t pad[3]{};
};
static_assert(sizeof(BackupPassTextures) == 16);

struct MbCompressPassTextures {
    std::uint32_t velocity_texture = 0;
    std::uint32_t depth_texture = 0;
    std::uint32_t pad[2]{};
};
static_assert(sizeof(MbCompressPassTextures) == 16);

struct MotionBlurPfxRoot {
    Ref constants;
    std::uint32_t character_depth = 0;
    std::uint32_t double_step = 0;
};
static_assert(sizeof(MotionBlurPfxRoot) == 16);

struct MotionBlurPassTextures {
    std::uint32_t color_texture = 0;
    std::uint32_t neighbor_texture = 0;
    std::uint32_t compressed_texture = 0;
    std::uint32_t scene_depth = 0;
};
static_assert(sizeof(MotionBlurPassTextures) == 16);

// 5. Particle Simulation Compute Roots (all <= 56B in b1, <= 16B in b2)
struct GpuParticleClearRoot {
    Ref particle_out;
};
static_assert(sizeof(GpuParticleClearRoot) == 8);

struct EmitterColorRoot {
    Ref emitter_in;
    Ref description;
    Ref color_out;
    Ref per_scene;
};
static_assert(sizeof(EmitterColorRoot) == 32);

struct GpuEmitterSpawnRoot {
    Ref effect_in;
    Ref description;
    Ref particle_out;
    Ref emitter_out;
    Ref active;
};
static_assert(sizeof(GpuEmitterSpawnRoot) == 40);

struct GpuObjectUpdateRoot {
    Ref emitter_in;
    Ref effect_in;
    Ref owner_in;
    Ref description;
    Ref emitter_out;
    Ref active;
};
static_assert(sizeof(GpuObjectUpdateRoot) == 48);

struct GpuParticleMoveRoot {
    Ref particle_in;
    Ref emitter_in;
    Ref effect_in;
    Ref description;
    Ref particle_out;
    Ref per_scene;
    Ref noise;
};
static_assert(sizeof(GpuParticleMoveRoot) == 56);

struct GpuSampleMeshRoot {
    Ref vertices;
    Ref description;
    Ref particle_out;
    Ref emitter_out;
    Ref constants;
};
static_assert(sizeof(GpuSampleMeshRoot) == 40);

struct GpuSampleSkinnedMeshRoot {
    Ref vertices;
    Ref description;
    Ref particle_out;
    Ref emitter_out;
    Ref constants;
    Ref weights;
    Ref palette;
};
static_assert(sizeof(GpuSampleSkinnedMeshRoot) == 56);

struct ParticleSimPassTextures {
    std::uint32_t tex0 = 0;
    std::uint32_t pad[3]{};
};
static_assert(sizeof(ParticleSimPassTextures) == 16);

// 6. Particle Draw Shaders (53 stages):
//    96-byte packet in ArenaKind::Scratch (12 encoded 64-bit refs) + 16B b1 + 16B b2.
struct ParticleDrawPacket {
    std::uint64_t draws = 0;
    std::uint64_t particle = 0;
    std::uint64_t emitter = 0;
    std::uint64_t effect = 0;
    std::uint64_t description = 0;
    std::uint64_t material = 0;
    std::uint64_t color = 0;
    std::uint64_t light = 0;
    std::uint64_t fog = 0;
    std::uint64_t instance = 0;
    std::uint64_t point_lights = 0;
    std::uint64_t light_grid = 0;
};
static_assert(sizeof(ParticleDrawPacket) == 96);

struct ParticleDrawRoot {
    Ref frame_packet;
    std::uint32_t base_instance = 0;
    std::uint32_t first_vertex = 0;
};
static_assert(sizeof(ParticleDrawRoot) == 16);

struct ParticleDrawPassTextures {
    std::uint32_t curve_texture = 0;
    std::uint32_t depth_texture = 0;
    std::uint32_t fog_texture = 0;
    std::uint32_t background_texture = 0;
};
static_assert(sizeof(ParticleDrawPassTextures) == 16);

} // namespace Gr2Port::D3D12::PfxLayout
