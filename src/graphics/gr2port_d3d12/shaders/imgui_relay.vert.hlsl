// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

// Dedicated ImGui input assembler layout, matching ImDrawVert's 20 bytes.
cbuffer Projection : register(b0) {
    float2 g_scale;
    float2 g_translate;
};

struct Vertex {
    float2 position : POSITION;
    float2 texcoord : TEXCOORD0;
    float4 color : COLOR0;
};

struct VsOutput {
    float4 position : SV_Position;
    float2 texcoord : TEXCOORD0;
    float4 color : TEXCOORD1;
};

VsOutput main(Vertex input) {
    VsOutput output;
    output.position = float4(input.position * g_scale + g_translate, 0.0, 1.0);
    output.texcoord = input.texcoord;
    output.color = input.color;
    return output;
}
