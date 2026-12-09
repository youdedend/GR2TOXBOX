// SPDX-License-Identifier: GPL-2.0-or-later
// Real ImGui objects + the production Capture implementation, without a GPU.
#include "imgui/imgui_texture.h"
#include "graphics/gr2port/backend.h"
#include "graphics/gr2port_d3d12/imgui_snapshot.h"
#include "graphics/gr2port_d3d12/uwp/launcher_draw.h"
#include <SDL3/SDL_mouse.h>
#include <cassert>
#include <cstdlib>
#include <thread>
#include <atomic>
void assert_fail_debug_msg(const char*) { std::abort(); }
extern "C" void SDL_WarpMouseInWindow(SDL_Window*,float,float) {}
int main() {
    using namespace Gr2Port::ImGuiRelay;
    ImGui::Texture texture;
    unsigned char rgba[4]={1,2,3,255};
    KeepPixels(&texture,rgba,1,1);
    auto* context=ImGui::CreateContext();
    {
        ImDrawList list(nullptr);
        list.VtxBuffer.push_back({{4,5},{0,0},0xff123456});
        list.IdxBuffer.push_back(0);
        ImDrawCmd command;command.ElemCount=1;command.TexRef=ImTextureRef(&texture);
        command.ClipRect=ImVec4(1,2,30,40);list.CmdBuffer.push_back(command);
        ImDrawData data;data.DisplayPos=ImVec2(2,3);data.DisplaySize=ImVec2(100,50);
        data.FramebufferScale=ImVec2(2,2);data.CmdLists.push_back(&list);
        Capture(data);const auto old=Latest();
        assert(old&&old->commands.size()==1&&old->vertices.size()==1&&old->indices.size()==1);
        assert(old->commands[0].clip[2]==30&&old->position[0]==2&&old->size[1]==50);
        assert(old->framebuffer_scale[1]==2);
        // Overwrite/free all mutable producer objects and destroy/reuse the ID.
        list.VtxBuffer[0].pos.x=999;list.IdxBuffer[0]=99;list.CmdBuffer[0].ClipRect.x=500;
        rgba[0]=200;Forget(&texture);KeepPixels(&texture,rgba,1,1);
        assert(old->vertices[0].position[0]==4&&old->indices[0]==0);
        assert(old->commands[0].texture->rgba[0]==1&&old->commands[0].clip[0]==1);
        assert(old->commands[0].texture->rgba.size()==4);
        std::atomic<bool> done{false};
        std::thread consumer([&] {
            while(!done) {const auto snapshot=Latest(); if(snapshot) assert(snapshot->vertices.size()==1);}
        });
        for(int i=0;i<100;++i) Capture(data);
        done=true;consumer.join();
    }
    // Two lists, with command-local offsets on the second. Assert both the IA
    // offsets and the per-command texture identity survive snapshot flattening.
    ImGui::Texture icon;
    const unsigned char icon_rgba[4] = {4, 5, 6, 255};
    KeepPixels(&icon, icon_rgba, 1, 1);
    ImDrawList first(nullptr), second(nullptr);
    first.VtxBuffer.resize(3);
    first.IdxBuffer.resize(3, 0);
    second.VtxBuffer.resize(8);
    second.IdxBuffer.resize(6, 0);
    ImDrawCmd draw;
    draw.ElemCount = 3;
    draw.TexRef = ImTextureRef(&texture);
    first.CmdBuffer.push_back(draw);
    draw.IdxOffset = 3;
    draw.VtxOffset = 5;
    draw.TexRef = ImTextureRef(&icon);
    second.IdxBuffer[3] = 2; // highest valid index relative to VtxOffset
    second.CmdBuffer.push_back(draw);
    draw.VtxOffset = 6;
    second.CmdBuffer.push_back(draw); // invalid: same index now exceeds the list
    ImDrawData combined;
    combined.CmdLists.push_back(&first);
    combined.CmdLists.push_back(&second);
    Capture(combined);
    const auto flat = Latest();
    assert(flat && flat->commands.size() == 2);
    assert(flat->commands[0].first_index == 0 && flat->commands[0].vertex_offset == 0);
    assert(flat->commands[1].first_index == 6 && flat->commands[1].vertex_offset == 8);
    assert(flat->indices[6] == 2);
    assert(flat->commands[0].texture->revision != flat->commands[1].texture->revision);
    assert(flat->commands[1].texture->rgba[0] == icon_rgba[0]);
    ResetSnapshots();
    assert(!Latest());
    ImGui::DestroyContext(context);

    namespace Launcher = Gr2Port::Uwp::Launcher;
    // No test-side Render/EndFrame: exercise the same complete draw path the
    // console calls before its event pump and first two presents.
    for (const auto next : {Launcher::Screen::Home, Launcher::Screen::SafeMode}) {
        context = ImGui::CreateContext();
        auto& io = ImGui::GetIO();
        io.IniFilename = nullptr;
        io.DisplaySize = {1920, 1080};
        io.DeltaTime = 1.0f / 60.0f;
        io.BackendFlags |= ImGuiBackendFlags_RendererHasTextures;
        auto* font = io.Fonts->AddFontDefault();
        Launcher::UiModel model;
        Launcher::Navigator nav;
        const auto draw = [&] {
            Launcher::Ui::DrawScreen(io, model, nav, font, font, font, font,
                                     "STARTING", "Presenting before storage probes.", false);
            auto* data = ImGui::GetDrawData();
            assert(data && data->Valid);
            Capture(*data);
            const auto snapshot = Latest();
            assert(snapshot && !snapshot->commands.empty());
        };
        model.starting = true;
        nav.screen = Launcher::Screen::Notice;
        draw();
        assert(ImGui::GetFrameCount() == 1);
        model.starting = false;
        KeepPixels(&texture, rgba, 1, 1);
        KeepPixels(&icon, icon_rgba, 1, 1);
        model.key_art = {&texture, 1, 1};
        model.pad_glyphs[0].id = &icon;
        nav.screen = next;
        draw();
        assert(ImGui::GetFrameCount() == 2);
        bool has_art = false, has_icon = false, has_font = false;
        for (const auto& cmd : Latest()->commands) {
            const auto& image = *cmd.texture;
            has_art |= image.rgba.size() == 4 && image.rgba[0] == rgba[0];
            has_icon |= image.rgba.size() == 4 && image.rgba[0] == icon_rgba[0];
            has_font |= image.width > 1 && image.height > 1;
        }
        assert(has_art && has_icon && has_font);
        ResetSnapshots();
        ImGui::DestroyContext(context);
    }
    Forget(&texture);
}
