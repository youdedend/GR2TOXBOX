// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Renders every launcher page to a PNG on the build host.
//
// Why this is not a mock-up: it links `launcher_draw.h` -- the same header
// `uwp_launcher.cpp` draws from on the console -- against Dear ImGui's software
// rasteriser. The layouts, the type sizes, the colours and the word-wrapping are
// the shipping code's. Only three things are substituted:
//
//   * the texture backend (ImGui's own font atlas instead of the D3D12 one),
//   * the fixture data in `UiModel` (a plausible dump, six USB volumes, a log),
//   * the pad (each page is rendered at a chosen focus position).
//
// So a screenshot that shows a clipped row or an overlapping card is a real
// defect in the console layout, not an artefact of a drawing.
//
// Build and run:
//   tools/launcher_preview/build.sh
//   tools/launcher_preview/build/launcher_preview docs/ui-previews
//
// It is a host tool, listed in tools/ci/README.md, and it is never packaged.

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <memory>
#include <string>
#include <array>
#include <vector>

#include <imgui.h>

#include "graphics/gr2port_d3d12/uwp/launcher_draw.h"
#include "graphics/gr2port_d3d12/uwp/launcher_model.h"

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"
#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"

// imgui_config.h routes IM_ASSERT through this symbol, which the emulator's
// own code provides. In a host tool the honest implementation prints and aborts.
void assert_fail_debug_msg(const char* msg) {
    std::fprintf(stderr, "launcher_preview: ImGui assertion: %s\n", msg);
    std::abort();
}

namespace {

using namespace Gr2Port::Uwp;
using namespace Gr2Port::Uwp::Launcher;

// --- the textures the previewer draws with -------------------------------
//
// ImGui may replace its font atlas mid-frame (a glyph can force a bigger atlas),
// so textures are kept in a map keyed by the ImTextureData they came from, and
// the draw command's TexID is the address of the copy. A single global atlas was
// the first version of this and it garbled every glyph: the last atlas copied
// won, while the earlier draw commands still referenced the first one's UVs.
struct Texture {
    int w = 0;
    int h = 0;
    std::vector<unsigned char> rgba;
};

std::map<ImTextureData*, std::unique_ptr<Texture>> g_textures;
Texture g_blank;

// A texture that does not come from ImGui's atlas: the packaged launcher backdrop.
// The preview has no D3D12 device, so it stands in for one by decoding the same
// PNG the console decodes at startup and handing the draw list its address. Without
// this the Home screenshots would show the painted skyline and quietly disagree
// with the build that ships.
std::unique_ptr<Texture> g_backdrop;
ImTextureID g_backdrop_id = nullptr;

// The nine Xbox button sprites. Decoded once and kept for the process, exactly as
// the console's texture cache keeps them. `LoadPadGlyphs` fills the model's
// registry with these addresses.
std::array<std::unique_ptr<Texture>, Gr2Port::Uwp::Launcher::kGlyphIconCount> g_pad_glyphs;
int g_pad_glyph_count = 0;

int LoadPadGlyphs(const char* dir, FILE* report) {
    using namespace Gr2Port::Uwp::Launcher;
    int loaded = 0;
    for (int i = 0; i < kGlyphIconCount; ++i) {
        const std::string path = std::string(dir) + "/" + kGlyphIconFiles[i];
        int w = 0, h = 0, n = 0;
        unsigned char* px = stbi_load(path.c_str(), &w, &h, &n, 4);
        if (px == nullptr) {
            // One missing sprite degrades to the drawn badge for that button only;
            // the hint bar keeps its layout because the fallback is the same size.
            std::fprintf(report, "launcher_preview: missing %s\n", path.c_str());
            continue;
        }
        auto tex = std::make_unique<Texture>();
        tex->w = w;
        tex->h = h;
        tex->rgba.assign(px, px + static_cast<std::size_t>(w) * h * 4);
        stbi_image_free(px);
        g_pad_glyphs[static_cast<std::size_t>(i)] = std::move(tex);
        ++loaded;
    }
    g_pad_glyph_count = loaded;
    return loaded;
}

void ApplyPadGlyphs(Gr2Port::Uwp::Launcher::UiModel& model) {
    for (int i = 0; i < Gr2Port::Uwp::Launcher::kGlyphIconCount; ++i) {
        model.pad_glyphs[i].id =
            g_pad_glyphs[static_cast<std::size_t>(i)]
                ? reinterpret_cast<ImTextureID>(g_pad_glyphs[static_cast<std::size_t>(i)].get())
                : nullptr;
    }
}

bool LoadBackdrop(const char* path, FILE* report) {
    int w = 0, h = 0, n = 0;
    unsigned char* px = stbi_load(path, &w, &h, &n, 4);
    if (px == nullptr) {
        std::fprintf(report, "launcher_preview: no backdrop at %s; Home will show the "
                             "painted skyline\n", path);
        return false;
    }
    g_backdrop = std::make_unique<Texture>();
    g_backdrop->w = w;
    g_backdrop->h = h;
    g_backdrop->rgba.assign(px, px + static_cast<std::size_t>(w) * h * 4);
    stbi_image_free(px);
    g_backdrop_id = reinterpret_cast<ImTextureID>(g_backdrop.get());
    return true;
}

Texture& TextureFor(ImTextureData* data) {
    if (data == nullptr) {
        return g_blank;
    }
    auto& slot = g_textures[data];
    if (!slot) {
        slot = std::make_unique<Texture>();
    }
    return *slot;
}

// --- a font atlas with the real Noto Sans --------------------------------
//
// The console build loads Noto Sans from the compressed blob in font_data.cpp.
// Here it is read from the repo's copy of the same file, so the preview and the
// console rasterise the same glyphs at the same sizes.

struct Fonts {
    ImFont* body = nullptr;
    ImFont* title = nullptr;
    ImFont* hint = nullptr;
    ImFont* hero = nullptr;
};

std::vector<unsigned char> ReadFile(const char* path) {
    std::vector<unsigned char> bytes;
    std::FILE* f = std::fopen(path, "rb");
    if (f == nullptr) {
        return bytes;
    }
    std::fseek(f, 0, SEEK_END);
    const long size = std::ftell(f);
    std::fseek(f, 0, SEEK_SET);
    if (size > 0) {
        bytes.resize(static_cast<std::size_t>(size));
        const std::size_t got = std::fread(bytes.data(), 1, bytes.size(), f);
        bytes.resize(got);
    }
    std::fclose(f);
    return bytes;
}

Fonts LoadFonts(ImGuiIO& io) {
    // ImGui owns the atlas's texture memory itself, which is what lets DrawData
    // be rasterised without a GPU. NoPowerOfTwoHeight keeps the atlas tight.
    io.Fonts->Flags |= ImFontAtlasFlags_NoPowerOfTwoHeight;
    std::vector<unsigned char> ttf = ReadFile("src/imgui/renderer/fonts/NotoSans-Regular.ttf");
    if (ttf.empty()) {
        std::fprintf(stderr, "launcher_preview: cannot read NotoSans-Regular.ttf\n");
        std::exit(2);
    }
    ImFontConfig cfg{};
    cfg.OversampleH = 2;
    cfg.OversampleV = 1;
    // Copy, because ImGui takes ownership of the buffer it is given.
    auto add = [&](float px) {
        ImFontConfig c = cfg;
        c.FontDataOwnedByAtlas = true;
        auto* copy = static_cast<unsigned char*>(IM_ALLOC(ttf.size()));
        std::memcpy(copy, ttf.data(), ttf.size());
        return io.Fonts->AddFontFromMemoryTTF(copy, static_cast<int>(ttf.size()), px, &c);
    };
    Fonts fonts;
    fonts.body = add(26.0f);
    fonts.title = add(38.0f);
    fonts.hero = add(56.0f);
    fonts.hint = add(21.0f);
    io.FontDefault = fonts.body;
    io.FontGlobalScale = 1.0f;
    return fonts;
}

// --- fixture data --------------------------------------------------------

/// A browser row. Named fields, because BrowserEntry deliberately carries eight
/// of them and a positional list of eight zeros is unreadable.
BrowserEntry MakeEntry(const char* name, const char* path, bool is_directory,
                       std::uint64_t free_bytes, std::uint64_t total_bytes, Badge badge) {
    BrowserEntry e;
    e.name = name;
    e.path = path;
    e.is_directory = is_directory;
    e.is_drive = std::strlen(path) <= 3 && path[1] == ':';
    e.free_bytes = free_bytes;
    e.total_bytes = total_bytes;
    e.badge = badge;
    return e;
}

UiModel MakeModel() {
    UiModel m;
    m.panel_width = 3840;
    m.panel_height = 2160;
    m.hdr_supported = true;
    m.settings.resolution_scale = 0;   // 1080p
    m.settings.vsync = 1;              // VRR
    m.settings.fps_cap = 1;            // 60
    m.settings.upscaler = 1;           // FSR 3
    m.settings.sharpness = 25;
    m.settings.motion_blur = 0;        // Original
    m.settings.master_volume = 85;

    m.live.debug.tier = "Xbox Series S";
    m.live.debug.adapter = "SraKmd_arden";
    m.live.debug.ram_used = 3211ull * 1024ull * 1024ull;
    m.live.debug.ram_budget = 5120ull * 1024ull * 1024ull;
    m.live.debug.guest_used = 2984ull * 1024ull * 1024ull;
    m.live.debug.guest_ceiling = 3200ull * 1024ull * 1024ull;
    m.live.debug.pso_created = 185;
    m.live.debug.pso_total = 185;
    m.live.fps = 59.9f;
    m.live.frame_ms = 16.7f;
    m.live.shader_created = 128;
    m.live.shader_total = 185;

    m.game.folder = "E:\\GR2\\CUSA03694";
    m.game.title_id = "CUSA03694   -   v1.11 game + v1.11 update";
    m.game.validated = true;
    m.game.status =
        "Gravity Rush 2 v1.11 validated. Press A to launch. The dump was checked for eboot.bin, "
        "sce_sys/param.sfo and the update's own param.sfo.";
    m.game.detail = "185 pipelines cached  -  3,200 MiB guest pool  -  4K panel detected";
    m.log_server_running = true;
    m.log_url = "http://192.168.1.42:8080/logs";
    m.settings.log_server = 1;

    // The browser's root: the dev drive, then the mounted USB volumes.
    m.volumes = {
        MakeEntry("D:  Development", "D:\\", true, 0, 0, Badge::None),
        MakeEntry("E:  USB SSD", "E:\\", true, 1950ull * 1024ull * 1024ull * 1024ull, 0,
                  Badge::None),
        MakeEntry("F:  USB stick", "F:\\", true, 118ull * 1024ull * 1024ull * 1024ull, 0,
                  Badge::None),
    };

    // The browser, parked on E:\GR2 with the dump highlighted.
    m.browser.current_path = "E:\\GR2";
    m.browser.crumbs = {"E:\\", "GR2"};
    m.browser.entries = {
        MakeEntry("CUSA03694", "E:\\GR2\\CUSA03694", true, 0, 0, Badge::Ready),
        MakeEntry("sce_sys", "E:\\GR2\\CUSA03694\\sce_sys", true, 0, 0, Badge::None),
        MakeEntry("savedata", "E:\\GR2\\savedata", true, 0, 0, Badge::None),
        MakeEntry("CUSA03694-patch", "E:\\GR2\\CUSA03694-patch", true, 0, 0, Badge::UpdateOnly),
        MakeEntry("CUSA03694-old", "E:\\GR2\\CUSA03694-old", true, 0, 0, Badge::Incomplete),
        MakeEntry("notes.txt", "E:\\GR2\\notes.txt", false, 0, 0, Badge::None),
        MakeEntry("Hekseville back up", "E:\\GR2\\Hekseville back up", true, 0, 0, Badge::None),
        MakeEntry("CUSA03694.bak", "E:\\GR2\\CUSA03694.bak", true, 0, 0, Badge::Unreadable),
    };
    m.browser.focus = 0;
    m.browser.probe = FolderProbe{"CUSA03694", true, true, true, false};
    m.browser.probe_badge = Badge::Ready;

    // A log tail with the milestones a real boot writes, then enough steady-state
    // frames after them to overflow the viewer. The first version stopped at 18
    // lines, which is fewer than the pane holds -- so ClampLogScroll pinned the
    // scroll at zero and "14-debug-log-scrolled" came out byte-identical to
    // "13-debug-overview". A screenshot that does not show what its name says is
    // worse than no screenshot.
    m.log_lines = {
        "t=0      GR2toXBOX starting; boot log line 1",
        "t=12     device family: Xbox; console model: Xbox Series S",
        "t=48     swapchain 1920x1080 on a 3840x2160 panel; composition scale cancelled",
        "t=96     D3D12 self-test passed: FL12_0, SM6.4, adapter SraKmd_arden",
        "t=214    presenting Frame 1 before storage I/O",
        "t=268    USB probe: E:\\ mounted, 1.8 TB free",
        "t=302    saved folder E:\\GR2\\CUSA03694 validated (eboot.bin + sce_sys/param.sfo)",
        "t=350    user data folder lock acquired",
        "t=412    scene attachment started on a worker thread",
        "t=9180   PSO batch 1/3: 62 pipelines",
        "t=22140  PSO batch 2/3: 121 pipelines",
        "t=41200  PSO batch 3/3: 185 pipelines",
        "t=41310  scene arenas, residency heaps and 3D/UI/post PSOs ready",
        "t=41420  handing dump to Core::Emulator::Run",
        "t=41480  guest: eboot.bin loaded, 512 MiB text sealed RX",
        "t=42110  WARN  flexible pool at 78% before first frame",
        "t=43870  first presented frame",
        "t=43900  frame 1: 59.9 fps",
        "t=47230  frame 60: 59.9 fps",
        "t=50560  frame 120: 60.0 fps",
        "t=53900  frame 180: 59.8 fps",
        "t=57230  frame 240: 60.0 fps",
        "t=60560  frame 300: 59.9 fps",
        "t=63900  frame 360: 60.0 fps",
        "t=67230  frame 420: 59.7 fps",
        "t=70560  frame 480: 60.0 fps",
        "t=73890  frame 540: 59.9 fps",
        "t=77220  frame 600: 60.0 fps",
        "t=80550  frame 660: 59.9 fps",
        "t=83880  frame 720: 60.0 fps",
        "t=87210  frame 780: 59.8 fps",
        "t=90540  frame 840: 60.0 fps",
        "t=93870  frame 900: 59.9 fps",
        "t=97200  frame 960: 60.0 fps",
        "t=100530 frame 1020: 59.9 fps",
        "t=103860 frame 1080: 60.0 fps",
        "t=107190 frame 1140: 59.9 fps",
        "t=110520 frame 1200: 60.0 fps",
        "t=113850 frame 1260: 59.8 fps",
        "t=117180 frame 1320: 60.0 fps",
        "t=120510 frame 1380: 59.9 fps",
        "t=123840 frame 1440: 60.0 fps",
        "t=127170 frame 1500: 59.9 fps",
        "t=130500 frame 1560: 60.0 fps",
        "t=133830 frame 1620: 59.9 fps",
        "t=137160 frame 1680: 60.0 fps",
        "t=140490 frame 1740: 60.0 fps",
        "t=143820 frame 1800: 59.9 fps",
    };
    m.live.debug.pso_created = 185;
    m.log_scroll = 0;

    BuildOptionsPages(m);
    return m;
}

// --- the software rasteriser ---------------------------------------------
//
// ImGui has no reference renderer, so this is the minimum that reproduces what
// the D3D12 backend does: clip rects, textured triangles with the font atlas's
// alpha, and vertex colour multiply. It is 120 lines because it only ever has to
// draw ImGui's own quads.

inline unsigned char* PixelAt(Texture& t, int x, int y) {
    return &t.rgba[(static_cast<std::size_t>(y) * t.w + x) * 4];
}

void Rasterize(ImDrawData* draw_data, int width, int height, std::vector<unsigned char>& out) {
    out.assign(static_cast<std::size_t>(width) * height * 4, 0);
    // The page background is the theme's, so the PNG has no transparent corner.
    for (std::size_t i = 0; i < out.size(); i += 4) {
        out[i + 0] = 0x0A;
        out[i + 1] = 0x0D;
        out[i + 2] = 0x18;
        out[i + 3] = 0xFF;
    }

    for (const ImDrawList* list : draw_data->CmdLists) {
        for (const ImDrawCmd& cmd : list->CmdBuffer) {
            if (cmd.UserCallback != nullptr) {
                continue;
            }
            const int cx0 = std::max(0, static_cast<int>(cmd.ClipRect.x));
            const int cy0 = std::max(0, static_cast<int>(cmd.ClipRect.y));
            const int cx1 = std::min(width, static_cast<int>(cmd.ClipRect.z));
            const int cy1 = std::min(height, static_cast<int>(cmd.ClipRect.w));
            if (cx1 <= cx0 || cy1 <= cy0) {
                continue;
            }
            const Texture& atlas = *reinterpret_cast<Texture*>(cmd.GetTexID());
            if (atlas.w == 0 || atlas.h == 0) {
                continue;
            }
            for (unsigned int e = 0; e < cmd.ElemCount; e += 3) {
                const ImDrawIdx i0 = list->IdxBuffer[cmd.IdxOffset + e + 0];
                const ImDrawIdx i1 = list->IdxBuffer[cmd.IdxOffset + e + 1];
                const ImDrawIdx i2 = list->IdxBuffer[cmd.IdxOffset + e + 2];
                const ImDrawVert v0 = list->VtxBuffer[cmd.VtxOffset + i0];
                const ImDrawVert v1 = list->VtxBuffer[cmd.VtxOffset + i1];
                const ImDrawVert v2 = list->VtxBuffer[cmd.VtxOffset + i2];

                // Screen-space bounding box, clipped.
                const int bx0 = std::max(cx0, static_cast<int>(std::floor(std::min({v0.pos.x, v1.pos.x, v2.pos.x}))));
                const int by0 = std::max(cy0, static_cast<int>(std::floor(std::min({v0.pos.y, v1.pos.y, v2.pos.y}))));
                const int bx1 = std::min(cx1, static_cast<int>(std::ceil(std::max({v0.pos.x, v1.pos.x, v2.pos.x}))));
                const int by1 = std::min(cy1, static_cast<int>(std::ceil(std::max({v0.pos.y, v1.pos.y, v2.pos.y}))));
                if (bx1 <= bx0 || by1 <= by0) {
                    continue;
                }

                const float d = (v1.pos.y - v2.pos.y) * (v0.pos.x - v2.pos.x) +
                                (v2.pos.x - v1.pos.x) * (v0.pos.y - v2.pos.y);
                if (std::fabs(d) < 1e-6f) {
                    continue;
                }
                const float inv_d = 1.0f / d;
                // 16.16 sub-pixel coverage, 4 samples per axis, so glyph edges
                // are antialiased by the atlas alpha rather than aliased here.
                // 3x3 sub-samples per pixel. A pixel is shaded only by the
                // triangles that actually cover its samples, and the colour is
                // those samples' mean. A GPU gets the same result from its own
                // coverage rules; this is the only place the reference renderer
                // has to reproduce them by hand.
                constexpr int kSub = 3;
                for (int y = by0; y < by1; ++y) {
                    for (int x = bx0; x < bx1; ++x) {
                        float sum_r = 0.0f, sum_g = 0.0f, sum_b = 0.0f, sum_a = 0.0f;
                        int inside = 0;
                        for (int sy = 0; sy < kSub; ++sy) {
                            for (int sx = 0; sx < kSub; ++sx) {
                                const float px = static_cast<float>(x) + (sx + 0.5f) / kSub;
                                const float py = static_cast<float>(y) + (sy + 0.5f) / kSub;
                                const float w0 = ((v1.pos.y - v2.pos.y) * (px - v2.pos.x) +
                                                  (v2.pos.x - v1.pos.x) * (py - v2.pos.y)) * inv_d;
                                const float w1 = ((v2.pos.y - v0.pos.y) * (px - v2.pos.x) +
                                                  (v0.pos.x - v2.pos.x) * (py - v2.pos.y)) * inv_d;
                                const float w2 = 1.0f - w0 - w1;
                                if (w0 < -0.0001f || w1 < -0.0001f || w2 < -0.0001f) {
                                    continue;
                                }
                                ++inside;
                                const float u = w0 * v0.uv.x + w1 * v1.uv.x + w2 * v2.uv.x;
                                const float v = w0 * v0.uv.y + w1 * v1.uv.y + w2 * v2.uv.y;
                                const int tx = std::clamp(static_cast<int>(u * atlas.w), 0, atlas.w - 1);
                                const int ty = std::clamp(static_cast<int>(v * atlas.h), 0, atlas.h - 1);
                                const unsigned char* texel =
                                    &atlas.rgba[(static_cast<std::size_t>(ty) * atlas.w + tx) * 4];
                                const auto chan = [&](int shift) {
                                    const float c0 = static_cast<float>((v0.col >> shift) & 0xFF);
                                    const float c1 = static_cast<float>((v1.col >> shift) & 0xFF);
                                    const float c2 = static_cast<float>((v2.col >> shift) & 0xFF);
                                    return (w0 * c0 + w1 * c1 + w2 * c2) / 255.0f;
                                };
                                sum_r += chan(0) * texel[0] / 255.0f;
                                sum_g += chan(8) * texel[1] / 255.0f;
                                sum_b += chan(16) * texel[2] / 255.0f;
                                sum_a += chan(24) * (texel[3] / 255.0f);
                            }
                        }
                        if (inside == 0) {
                            continue;
                        }
                        const float n = static_cast<float>(inside);
                        const float coverage = n / static_cast<float>(kSub * kSub);
                        const float a = std::clamp((sum_a / n) * coverage, 0.0f, 1.0f);
                        if (a <= 0.0f) {
                            continue;
                        }
                        unsigned char* dst = &out[(static_cast<std::size_t>(y) * width + x) * 4];
                        // Source colour times alpha, then over the destination.
                        // Multiplying by `a` is what makes a 5%-alpha glow draw as
                        // a glow instead of as a solid disc.
                        const float inv = 1.0f - a;
                        const float sr = sum_r / n, sg = sum_g / n, sb = sum_b / n;
                        dst[0] = static_cast<unsigned char>(std::clamp(static_cast<int>(sr * a * 255.0f + dst[0] * inv), 0, 255));
                        dst[1] = static_cast<unsigned char>(std::clamp(static_cast<int>(sg * a * 255.0f + dst[1] * inv), 0, 255));
                        dst[2] = static_cast<unsigned char>(std::clamp(static_cast<int>(sb * a * 255.0f + dst[2] * inv), 0, 255));
                        dst[3] = 255;
                    }
                }
            }
        }
    }
}

bool RenderPage(const char* out_dir, const char* file, const UiModel& model_in, const Navigator& nav,
                Fonts& fonts, ImGuiContext* ctx, const std::string& headline = {},
                const std::string& body_text = {}, bool error = false) {
    ImGui::SetCurrentContext(ctx);
    ImGuiIO& io = ImGui::GetIO();
    const int w = 1920, h = 1080;
    // The console hands the launcher the dump's pic1.png, and the packaged
    // backdrop when there is no dump. The preview mirrors that with the file
    // tools/art/make_uwp_assets.py wrote, so the two show the same page.
    UiModel model = model_in;
    if (!model.starting)
        ApplyPadGlyphs(model);
    if (!model.starting && g_backdrop_id != nullptr && !model.key_art.Valid()) {
        model.key_art.id = g_backdrop_id;
        model.key_art.width = g_backdrop->w;
        model.key_art.height = g_backdrop->h;
    }
    // The page's own entry point. This is the shipping code.
    Ui::DrawScreen(io, model, nav, fonts.hero, fonts.body, fonts.title, fonts.hint, headline,
                   body_text, error);
    ImGui::Render();

    ImDrawData* dd = ImGui::GetDrawData();
    if (dd == nullptr || dd->CmdListsCount == 0) {
        std::fprintf(stderr, "launcher_preview: %s produced no draw data\n", file);
        return false;
    }

    // Play the part of a texture backend. ImGui 1.92 sends *incremental* atlas
    // updates: WantCreate for the initial atlas, then WantUpdates carrying small
    // rectangles for every glyph it packs later. Copying only on create was the
    // first version here, and it drew the atlas as it was at frame 1 -- so H, K,
    // N and every other glyph first used after the opening screen came out blank.
    // The console backend (imgui_relay.cpp) takes the same two paths.
    for (ImTextureData* tex : *dd->Textures) {
        if (tex->Status == ImTextureStatus_WantCreate) {
            // (Re)created: the atlas may have been rebuilt at a new size because a
            // glyph did not fit, and its pixels are the whole atlas as it stands
            // now -- so copy them all, not just allocate.
            Texture& copy = TextureFor(tex);
            copy.w = tex->Width;
            copy.h = tex->Height;
            copy.rgba.assign(static_cast<std::size_t>(tex->Width) * tex->Height * 4, 0);
            if (tex->Format == ImTextureFormat_RGBA32 && tex->Pixels != nullptr) {
                std::memcpy(copy.rgba.data(), tex->Pixels,
                            static_cast<std::size_t>(tex->Width) * tex->Height * 4);
            }
            tex->SetTexID(reinterpret_cast<ImTextureID>(&copy));
            tex->SetStatus(ImTextureStatus_OK);
        }
        if (tex->Status == ImTextureStatus_WantUpdates) {
            Texture& copy = TextureFor(tex);
            if (copy.w != tex->Width || copy.h != tex->Height) {
                copy.w = tex->Width;
                copy.h = tex->Height;
                copy.rgba.assign(static_cast<std::size_t>(tex->Width) * tex->Height * 4, 0);
            }
            for (const ImTextureRect& r : tex->Updates) {
                for (int y = 0; y < r.h; ++y) {
                    const unsigned char* src = static_cast<const unsigned char*>(
                        tex->GetPixelsAt(r.x, r.y + y));
                    unsigned char* dst = &copy.rgba[(static_cast<std::size_t>(r.y + y) * copy.w + r.x) * 4];
                    std::memcpy(dst, src, static_cast<std::size_t>(r.w) * 4);
                }
            }
            tex->SetStatus(ImTextureStatus_OK);
        }
    }

    std::vector<unsigned char> rgba;
    Rasterize(dd, w, h, rgba);

    const std::string path = std::string(out_dir) + "/" + file;
    if (!stbi_write_png(path.c_str(), w, h, 4, rgba.data(), w * 4)) {
        std::fprintf(stderr, "launcher_preview: cannot write %s\n", path.c_str());
        return false;
    }
    std::printf("  wrote %s\n", path.c_str());
    return true;
}

} // namespace

int main(int argc, char** argv) {
    const char* out_dir = argc > 1 ? argv[1] : "docs/ui-previews";

    IMGUI_CHECKVERSION();
    ImGuiContext* ctx = ImGui::CreateContext();
    ImGui::SetCurrentContext(ctx);
    ImGuiIO& io = ImGui::GetIO();
    io.IniFilename = nullptr;
    io.LogFilename = nullptr;
    io.DisplaySize = ImVec2(Ui::Layout::kCanvasW, Ui::Layout::kCanvasH);
    io.DeltaTime = 1.0f / 60.0f;
    io.BackendFlags |= ImGuiBackendFlags_RendererHasTextures;

    Theme::ApplyImGuiStyle(Theme::GravityRush);
    Fonts fonts = LoadFonts(io);

    // Relative to the repository root: build.sh runs this from there.
    if (!LoadBackdrop("src/graphics/gr2port_d3d12/uwp/default_backdrop.png", stderr) &&
        !LoadBackdrop("../src/graphics/gr2port_d3d12/uwp/default_backdrop.png", stderr)) {
        std::fprintf(stderr, "launcher_preview: default backdrop not found; run "
                             "tools/art/make_uwp_assets.py first\n");
    }
    if (LoadPadGlyphs("uwp/Assets/icons", stderr) != Gr2Port::Uwp::Launcher::kGlyphIconCount) {
        if (LoadPadGlyphs("../uwp/Assets/icons", stderr) !=
            Gr2Port::Uwp::Launcher::kGlyphIconCount) {
            std::fprintf(stderr, "launcher_preview: pad glyphs not found; hint bars will use the "
                                 "drawn fallback\n");
        }
    } else {
        std::printf("launcher_preview: %d Xbox button sprites loaded\n", g_pad_glyph_count);
    }
    std::printf("launcher_preview: rendering 19 pages at 1920x1080\n");

    UiModel model = MakeModel();
    bool ok = true;
    {
        UiModel boot;
        boot.starting = true;
        boot.live.debug.tier = "Xbox Series S";
        boot.live.debug.adapter = "starting";
        Navigator nav;
        nav.screen = Screen::Notice;
        ok &= RenderPage(out_dir, "00-frame-1.png", boot, nav, fonts, ctx, "STARTING",
                         "Presenting the first frame before probing USB storage and user settings.");
    }

    // Home, with and without a validated dump.
    {
        Navigator nav;
        nav.screen = Screen::Home;
        nav.home_focus = 0;
        ok &= RenderPage(out_dir, "01-home-launch.png", model, nav, fonts, ctx);
        nav.home_focus = 1;
        ok &= RenderPage(out_dir, "02-home-focus-browse.png", model, nav, fonts, ctx);
    }
    {
        UiModel empty = model;
        empty.game.validated = false;
        empty.game.folder.clear();
        empty.game.title_id.clear();
        empty.game.detail.clear();
        empty.game.status =
            "No Gravity Rush 2 v1.11 dump found on D:\\DevelopmentFiles, on USB (E:..Z: under GR2, "
            "GR2port, Games\\GR2, or the drive root) or in LocalState\\Games. Connect a USB drive "
            "and press Y to rescan, or press X to browse.";
        Navigator nav;
        nav.screen = Screen::Home;
        ok &= RenderPage(out_dir, "03-home-no-dump.png", empty, nav, fonts, ctx);
    }

    // USB browser: a ready folder, then a folder that is not.
    {
        Navigator nav;
        nav.screen = Screen::UsbBrowser;
        ok &= RenderPage(out_dir, "04-usb-browser-ready.png", model, nav, fonts, ctx);

        UiModel p = model;
        p.browser.focus = 3;
        p.browser.probe = FolderProbe{"CUSA03694", false, true, false, true};
        p.browser.probe_badge = Badge::UpdateOnly;
        ok &= RenderPage(out_dir, "05-usb-browser-update-only.png", p, nav, fonts, ctx);

        UiModel q = model;
        q.browser.current_path = "E:\\";
        q.browser.crumbs = {"E:\\"};
        q.browser.entries = {
            MakeEntry("DevelopmentFiles", "E:\\DevelopmentFiles", true, 0, 0, Badge::None),
            MakeEntry("GR2", "E:\\GR2", true, 0, 0, Badge::Ready),
            MakeEntry("Games", "E:\\Games", true, 0, 0, Badge::None),
            MakeEntry("GR2port", "E:\\GR2port", true, 0, 0, Badge::Incomplete),
            MakeEntry("LocalState", "E:\\LocalState", true, 0, 0, Badge::None),
        };
        q.browser.focus = 1;
        q.browser.probe = FolderProbe{"GR2", true, true, true, false};
        q.browser.probe_badge = Badge::Ready;
        ok &= RenderPage(out_dir, "06-usb-browser-root.png", q, nav, fonts, ctx);
    }

    // Options: all six tabs.
    {
        Navigator nav;
        nav.screen = Screen::Options;
        const struct {
            const char* file;
            OptionsTab tab;
            int focus;
        } tabs[] = {
            {"07-options-display.png", OptionsTab::Display, 0},
            {"08-options-audio.png", OptionsTab::Audio, 0},
            {"09-options-controller.png", OptionsTab::Controller, 1},
            {"10-options-game.png", OptionsTab::Game, 0},
            {"11-options-storage.png", OptionsTab::Storage, 0},
            {"12-options-system.png", OptionsTab::System, 1},
        };
        for (const auto& t : tabs) {
            nav.tab = t.tab;
            model.options[static_cast<std::size_t>(t.tab)].focus = t.focus;
            ok &= RenderPage(out_dir, t.file, model, nav, fonts, ctx);
        }
    }

    // Debug, both panes.
    {
        Navigator nav;
        nav.screen = Screen::Debug;
        ok &= RenderPage(out_dir, "13-debug-overview.png", model, nav, fonts, ctx);
        // Scrolled back far enough that the newest lines are off the bottom, so
        // the page proves the viewer scrolls rather than merely that it draws.
        UiModel s = model;
        s.log_scroll = 14;
        ok &= RenderPage(out_dir, "14-debug-log-scrolled.png", s, nav, fonts, ctx);
    }

    // Shader prep, at two points in the build.
    {
        Navigator nav;
        nav.screen = Screen::ShaderPrep;
        ok &= RenderPage(out_dir, "15-shader-prep.png", model, nav, fonts, ctx);
        UiModel early = model;
        early.live.shader_created = 12;
        ok &= RenderPage(out_dir, "16-shader-prep-early.png", early, nav, fonts, ctx);
    }

    // Safe mode and a notice, because both are real pages a player will meet.
    {
        Navigator nav;
        nav.screen = Screen::SafeMode;
        ok &= RenderPage(out_dir, "17-safe-mode.png", model, nav, fonts, ctx);
        nav.screen = Screen::Notice;
        ok &= RenderPage(out_dir, "18-notice-launch-failed.png", model, nav, fonts, ctx,
                         "The D3D12 scene could not start",
                         "The boot log on this console "
                         "and on the paired USB drive records which step failed; press X to export "
                         "it over Wi-Fi, or B to return to the launcher.",
                         true);
    }

    ImGui::DestroyContext(ctx);
    std::printf("launcher_preview: %s\n", ok ? "all pages rendered" : "FAILED");
    return ok ? 0 : 1;
}
