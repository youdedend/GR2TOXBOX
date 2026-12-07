#!/usr/bin/env bash
# SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Builds the host launcher-preview renderer.
#
# It compiles Dear ImGui's software path (core + draw list) and the launcher's
# shipping drawing header, then rasterises every page to a PNG. No GPU, no
# Windows SDK, no console: the point is that a layout regression is visible on
# the build host instead of on the TV.
#
# Usage:
#   tools/launcher_preview/build.sh            # build to tools/launcher_preview/build
#   tools/launcher_preview/build.sh --run DIR  # build, then render into DIR
set -euo pipefail

cd "$(dirname "$0")/../.." || exit 1

CXX=${CXX:-g++}
OUT_DIR=tools/launcher_preview/build
mkdir -p "$OUT_DIR"

IMGUI=externals/imgui
if [ ! -f "$IMGUI/imgui.cpp" ]; then
    echo "launcher_preview: externals/imgui is not checked out." >&2
    echo "  git submodule update --init --depth 1 externals/imgui externals/stb" >&2
    exit 1
fi
if [ ! -f externals/stb/stb_image_write.h ]; then
    echo "launcher_preview: externals/stb is not checked out." >&2
    exit 1
fi

# ImGui's own config is the project's (IM_VEC2_CLASS_EXTRA and friends), so the
# preview parses the same imgui.h the console does.
# imgui_config.h already defines IMGUI_ENABLE_STB_TRUETYPE and
# IMGUI_DEFINE_MATH_OPERATORS; redefining them on the command line is a warning
# per translation unit and nothing else.
IMGUI_DEFS=(-DIMGUI_USER_CONFIG='"imgui/imgui_config.h"')

"$CXX" -std=c++20 -O2 -g \
    "${IMGUI_DEFS[@]}" \
    -Isrc -Iexternals -I"$IMGUI" -Iexternals/stb \
    tools/launcher_preview/launcher_preview.cpp \
    "$IMGUI/imgui.cpp" "$IMGUI/imgui_draw.cpp" "$IMGUI/imgui_tables.cpp" "$IMGUI/imgui_widgets.cpp" \
    -o "$OUT_DIR/launcher_preview"

echo "launcher_preview: built $OUT_DIR/launcher_preview"

if [ "${1:-}" = "--run" ]; then
    mkdir -p "${2:-docs/ui-previews}"
    "$OUT_DIR/launcher_preview" "${2:-docs/ui-previews}"
fi
