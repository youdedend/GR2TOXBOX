// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

// The CPU binds the ImDrawCmd's SRV directly at t0. No scene/bindless index.
Texture2D<float4> draw_texture : register(t0);
SamplerState draw_sampler : register(s0);

struct PsInput {
    float4 position : SV_Position;
    float2 texcoord : TEXCOORD0;
    float4 color : TEXCOORD1;
};

float4 main(PsInput input) : SV_Target {
    return input.color * draw_texture.Sample(draw_sampler, input.texcoord);
}
