// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
#include <SDL3/SDL_messagebox.h>
#include <SDL3/SDL_video.h>
#include <SDL3/SDL_properties.h>

#include <algorithm>
#include <cctype>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <mutex>
#include <thread>
#include <atomic>
#include <memory>
#include <cstdlib>
#include <string>
#include <string_view>
#include <vector>

#include "common/logging/log.h"
#include "common/thread.h"
#include "core/game_check/game_patches.h"
#include "graphics/gr2port_d3d12/ui_d3d12.h"
#include "graphics/gr2port_d3d12/look_d3d12.h"
#include "graphics/gr2port/deformers.h"
#include "graphics/gr2port/movies.h"
#include "graphics/gr2port/backend.h"
#include "graphics/gr2port/frame_stats.h"
#include "graphics/gr2port/window.h"
#include "graphics/gr2port/scene_ring.h"
#include "graphics/gr2port/meshes.h"
#include "graphics/gr2port/textures.h"
#include "graphics/gr2port_d3d12/residency_context.h"
#include "graphics/gr2port_d3d12/arena.h"
#include "graphics/gr2port_d3d12/presenter.h"
#include "graphics/gr2port_d3d12/uwp/uwp_main.h"
#include "graphics/gr2port_d3d12/imgui_gpu.h"
#include "uwp/blackbox_log.h"
#include "uwp/xbox_guardrails.h"


#if defined(GR2_XBOX_UWP)
#include "uwp/sdl3_shim/pad_state.h"
#include "uwp/xbox_session.h"
#endif

namespace Gr2Port {

namespace {

/// Start is idempotent; the UWP view owns its session, desktop owns a worker.
std::mutex g_state_mutex;
bool g_renderer_started = false;

/// What DeviceLost::Arm was told, and whether the pass trace is on. Kept because
/// the frontend asks for the trace before anything else has run, and the report it
/// produces is written when the device is created -- which the backend can do, even
/// without a swapchain.
std::string g_trace_reason;
bool g_trace_armed = false;

} // namespace

// --- Renderer ---------------------------------------------------------------

namespace Renderer {
namespace {
struct Surface {
    D3D12::Device device;
    D3D12::CommandRing ring;
    D3D12::RootSignature root;
    D3D12::PipelineCache pipelines;
    D3D12::BindlessHeap heap;
    D3D12::ImGuiGpu imgui;
    // Destroy resources before their allocator (members destruct in reverse order).
    D3D12::Allocator allocator;
    D3D12::ArenaSet arenas;
    D3D12::ResidencyContext residency;
    D3D12::UiRenderer ui;
    D3D12::CoreTargets core;
    D3D12::WorldRenderer world;
    D3D12::LookRenderer look;
    D3D12::UiState::Slots retained;
    Scene::Header latest{};
    bool has_picture=false;
    bool guest_geometry_pending=false;
    bool guest_geometry_presented=false;
    bool attached = false;
    // Scene-attachment progress, read by the launcher while a worker thread runs
    // AttachSceneStorage + AttachSceneRenderers. Written only by that worker.
    static constexpr int kAttachIdle = 0;
    static constexpr int kAttachRunning = 1;
    static constexpr int kAttachComplete = 2;
    static constexpr int kAttachFailed = 3;
    std::atomic<int> attach_state{kAttachIdle};
    bool storage_ready = false;
    u8* scene_ring_cpu = nullptr;
    u64 scene_ring_address = 0;
    u64 seen = 0;
    u64 captured_packets = 0;
    /// The arenas, the residency context and the scene ring: everything the
    /// renderers are constructed against, and none of the pipeline creation.
    ///
    /// Split out of AttachScene() so that the expensive part -- the pipelines --
    /// can be created from a worker thread while this thread keeps presenting.
    /// These allocations are cheap and touch no pipeline state; the ring is
    /// attached last, because attaching it is what lets the game's draw thread
    /// start writing.
    bool AttachSceneStorage() {
        const D3D12::ArenaDesc descriptions[]{
            {D3D12::ArenaKind::Geometry,256_MB,false,false},
            {D3D12::ArenaKind::Scratch,32_MB,true,false},
            {D3D12::ArenaKind::Scene,SceneRing::Slots*SceneRing::SlotBytes()+64_KB,false,true},
            {D3D12::ArenaKind::Skinning,16_MB,true,false},
            {D3D12::ArenaKind::Particles,96_MB,true,false},
        };
        if (!pipelines.Create(device,root) || !allocator.Create(device) ||
            !arenas.Create(device,allocator,heap,descriptions))return false;
        const auto storage=arenas.Allocate(D3D12::ArenaKind::Scene,SceneRing::Slots*SceneRing::SlotBytes());
        if (!storage.cpu || storage.size != SceneRing::Slots*SceneRing::SlotBytes()) return false;
        residency={&device,&allocator,&arenas,&heap,&root,&pipelines,0};
        // Serialized scene addresses are offset-low / arena-high, not GPU VAs.
        scene_ring_address=(u64(storage.ref.arena) << 32) | storage.ref.offset;
        scene_ring_cpu=storage.cpu;
        storage_ready=true;
        return true;
    }

    /// Starts every renderer, which is where the pipelines are created.
    ///
    /// This is the minute. It runs on a worker thread; `attach_state` is the only
    /// thing the caller reads while it does.
    bool AttachSceneRenderers() {
        if (!storage_ready) return false;
        if(!Meshes::Start(residency)||!Gr2Port::Textures::Start(residency)||
           !ui.Start(residency,device.swapchain_format,GamePatches::AspectRatio())||
           !core.Start(residency)||!world.Start(core)||!look.Start(core))return false;
        return true;
    }

    /// Publishes the attached scene to the draw thread. Only valid once
    /// AttachSceneRenderers() has succeeded and the caller has stopped
    /// presenting, because attaching requires both sides to be quiescent.
    void PublishAttachedScene() {
        SceneRing::Attach(scene_ring_cpu, scene_ring_address);
        attached = true;
        // Release so the launcher's poll (and any later thread) sees the
        // renderers fully initialized before `attached`.
        attach_state.store(kAttachComplete, std::memory_order_release);
    }

    bool AttachScene() {
        return AttachSceneStorage() && AttachSceneRenderers() && (PublishAttachedScene(), true);
    }
    D3D12::ComPtr<ID3D12DescriptorHeap> rtvs;
    std::array<D3D12::ComPtr<ID3D12Resource>,D3D12::FramesInFlight> buffers;
    u64 frames=0;
    bool ready=false;
    bool Targets() {
        auto rtv=rtvs->GetCPUDescriptorHandleForHeapStart();
        for(u32 i=0;i<device.buffer_count;++i) {
            if(FAILED(device.swapchain->GetBuffer(i,IID_PPV_ARGS(buffers[i].GetAddressOf())))) return false;
            device.device->CreateRenderTargetView(buffers[i].Get(),nullptr,rtv);
            rtv.ptr+=device.rtv_descriptor_size;
        }
        return true;
    }
    ~Surface() {
        if(device.graphics_queue && device.timeline_fence)
            D3D12::WaitForFence(device,D3D12::SignalFence(device));
        // Shutdown must follow game/capture producer quiescence, as on Vulkan.
        retained.DrainAfterIdle([](u32 slot){SceneRing::Release(slot);});
        if (attached) SceneRing::Attach(nullptr, 0);
        look.Stop(); world.Stop(); core.Stop(); ui.Stop(); Gr2Port::Textures::Stop(); Meshes::Stop();
        pipelines.Destroy(); imgui.Destroy(); arenas.Destroy(); allocator.Destroy();
        ring.Destroy(); heap.Destroy();
        if(device.timeline_event) CloseHandle(device.timeline_event);
    }
};
std::mutex surface_mutex;
std::unique_ptr<Surface> surface;
std::jthread worker;
std::atomic<bool> resize_requested{false};
}
bool Initialize(void* core_window) {
    const std::scoped_lock lock{surface_mutex};
    if(surface) return surface->ready;
    auto next=std::make_unique<Surface>();
    D3D12::DeviceDesc desc; desc.core_window=core_window;
#if !defined(GR2_XBOX_UWP)
    SDL_Window* window=Window::Show(); if(!window) return false;
    desc.hwnd=SDL_GetPointerProperty(SDL_GetWindowProperties(window),SDL_PROP_WINDOW_WIN32_HWND_POINTER,nullptr);
    const auto size=Window::PixelSize(); desc.width=size.width; desc.height=size.height;
#endif
    if(!D3D12::CreateDevice(desc,next->device)||!D3D12::CreateSwapchain(next->device,desc)) return false;
    D3D12_DESCRIPTOR_HEAP_DESC rtvs{}; rtvs.Type=D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    rtvs.NumDescriptors=next->device.buffer_count;
    if(FAILED(next->device.device->CreateDescriptorHeap(&rtvs,IID_PPV_ARGS(next->rtvs.GetAddressOf()))) ||
       !next->Targets() || !next->ring.Create(next->device) ||
       !D3D12::CreateRootSignature(next->device,next->root) || !next->heap.Create(next->device) || !next->heap.ReserveTextureRange() ||
       !next->imgui.Create(next->device,next->root,next->heap)) return false;
#if !defined(GR2_XBOX_UWP)
    if(!next->AttachScene()) return false;
#endif
    next->ready=true; surface=std::move(next);
    Blackbox::Milestone("swapchain, backbuffer RTVs, command ring and ImGui PSO ready");
    return true;
}
bool EnsureSceneAttached() {
    const std::scoped_lock lock{surface_mutex};
    if(!surface||!surface->ready) return false;
    if(surface->attached) return true;
    if(!surface->AttachScene()) {
        surface->ready=false;
        Blackbox::Milestone("scene arena/PSO attachment failed");
        return false;
    }
    Blackbox::Milestone("scene arenas, residency heaps and 3D/UI/post PSOs ready");
    return true;
}

// ---------------------------------------------------------------------------
// Attaching the scene without stopping the frame clock
// ---------------------------------------------------------------------------
//
// On the Series S, `EnsureSceneAttached()` ran from 12.1 s to 74.9 s in one
// launch (boot log, 6117c13). Its caller is the ApplicationView ASTA thread and
// inside that span it is the only thread that pumps CoreWindow messages and
// presents, so the launcher was not merely slow for a minute: nothing on screen
// could change and no input reached the loop.
//
// Running the work on a worker thread is only half of it -- the launcher's own
// loop has to keep calling Tick(), which is what presents the "Preparing
// shaders" frame. So the two halves are separated. BeginSceneAttachment() does
// the storage part on this thread (cheap, and it must be this thread because it
// takes the surface lock the frame loop also takes) and hands the renderer start
// -- every pipeline -- to a worker. The caller polls SceneAttachmentProgress()
// from its loop and presents between polls. FinishSceneAttachment() publishes the
// ring from this thread once the worker is done.
//
// The worker never calls Tick() and the frame loop never waits on the worker
// except in Finish, so no lock is held across the long part.

namespace {
std::jthread attach_worker;
}

bool BeginSceneAttachment() {
    std::unique_lock lock{surface_mutex};
    if (!surface || !surface->ready) {
        return false;
    }
    if (surface->attached) {
        return true;
    }
    if (attach_worker.joinable()) {
        // Already in flight.
        return true;
    }
    if (!surface->AttachSceneStorage()) {
        lock.unlock();
        Blackbox::Milestone("scene storage attachment failed");
        return false;
    }
    surface->attach_state.store(Surface::kAttachRunning, std::memory_order_release);
    auto* s = surface.get();
    char note[96];
    std::snprintf(note, sizeof(note), "scene storage attached; preparing shaders on a worker");
    Blackbox::Milestone(note);
    lock.unlock();
    // No lock held here, deliberately: AttachSceneRenderers() only touches the
    // surface's own renderers and the pipeline cache, and holding surface_mutex
    // across a minute of PSO creation is exactly the freeze this replaces.
    attach_worker = std::jthread([s](std::stop_token) {
        // Landmines #30/#40: exactly one warm-up worker, below normal priority.
        //
        // Dev Mode exposes 4 physical cores / 8 threads, and a shader pool sized by
        // `std::thread::hardware_concurrency()` (Dolphin's old default) drops a
        // Series S to 30 FPS even when the frames are ready. This backend creates
        // one worker, which is already under the playbook's cap of two, but it is
        // also *below normal*: the launcher's frame loop on the CoreWindow thread
        // is presenting a progress page while this runs, and a compile that wins
        // the CPU against the compositor makes a minute of loading look like a
        // stutter.
        Common::SetCurrentThreadPriority(Common::ThreadPriority::Low);
        Common::SetCurrentThreadName("GR2port:AttachW");
        Blackbox::Milestone("attach worker entered (one worker, below normal priority)");
        const bool ok = s->AttachSceneRenderers();
        // Publish the result first, then say so. The reverse order leaves a
        // window in which the log says the scene is ready and the loop is still
        // looking at `Working` -- which is one frame, and there is no reason to
        // make a reader reason about it.
        s->attach_state.store(ok ? Surface::kAttachComplete : Surface::kAttachFailed,
                              std::memory_order_release);
        Blackbox::Milestone(ok ? "scene renderers ready (all pipelines created)"
                               : "scene renderer start failed while creating pipelines");
        Blackbox::Milestone("attach worker exiting");
    });
    return true;
}

void TrimForSuspend() {
    // Landmine #41. Deliberately a full lock and then a short call rather than
    // "best effort, no lock": Trim() walks the driver's residency list, and doing
    // that while the frame loop is releasing a resource is a use-after-free inside
    // the UMD. The worker that matters -- a pipeline attach -- is joined by the
    // launcher before the guest starts, so this never waits a minute.
    const std::scoped_lock lock{surface_mutex};
    if (!surface || !surface->ready) {
        Blackbox::Milestone("suspend trim: no device yet, nothing to trim");
        return;
    }
    D3D12::TrimForSuspend(surface->device);
}

std::string AdapterName() {
    const std::scoped_lock lock{surface_mutex};
    if (!surface || !surface->ready) {
        return {};
    }
    // `caps.description` is the adapter's own wide string from
    // DXGI_ADAPTER_DESC3, which on the console is the SraKmd UMD's name.
    const auto& wide = surface->device.caps.description;
    if (wide.empty()) {
        return {};
    }
    // Narrow it without <codecvt>: the description is ASCII on every adapter
    // that reports one, and a byte that is not is replaced rather than dropped.
    std::string narrow;
    narrow.reserve(wide.size());
    for (const wchar_t ch : wide) {
        narrow.push_back(ch < 0x80 ? static_cast<char>(ch) : '?');
    }
    return narrow;
}

bool HdrSupported() {
    const std::scoped_lock lock{surface_mutex};
    if (!surface || !surface->ready) {
        return false;
    }
    // `hdr_enabled` is set by the swapchain creation from the output's own
    // colour-space support, which is the honest answer: it is true only when a
    // 10-bit HDR flip model was actually granted.
    return surface->device.hdr_enabled;
}

void PipelineCounts(int* created, int* total) {
    if (created != nullptr) {
        *created = static_cast<int>(Blackbox::PsoCount());
    }
    if (total != nullptr) {
#if defined(GR2_COMPILED_SHADER_COUNT)
        *total = GR2_COMPILED_SHADER_COUNT;
#else
        *total = 0;
#endif
    }
}

SceneAttachmentState SceneAttachmentProgress(int* created, int* total) {
    const std::scoped_lock lock{surface_mutex};
    if (!surface || !surface->ready) {
        return SceneAttachmentState::Failed;
    }
    if (surface->attached) {
        return SceneAttachmentState::Complete;
    }
    if (created != nullptr) {
        // The atomic the pipeline path already bumps, not PipelineCache::Count():
        // the worker is creating pipelines right now and that map is not safe to
        // read size() from concurrently.
        *created = static_cast<int>(Blackbox::PsoCount());
    }
    if (total != nullptr) {
#if defined(GR2_COMPILED_SHADER_COUNT)
        *total = GR2_COMPILED_SHADER_COUNT;
#else
        *total = 0;
#endif
    }
    switch (surface->attach_state.load(std::memory_order_acquire)) {
    case Surface::kAttachRunning:
        return SceneAttachmentState::Working;
    case Surface::kAttachComplete:
        return SceneAttachmentState::Ready;
    case Surface::kAttachFailed:
        return SceneAttachmentState::Failed;
    default:
        return SceneAttachmentState::Idle;
    }
}

bool FinishSceneAttachment() {
    std::unique_lock lock{surface_mutex};
    if (!surface || !surface->ready) {
        Blackbox::Milestone("attach finish refused: no ready surface");
        return false;
    }
    if (surface->attached) {
        // Idempotent: a second call after a successful publish is a no-op, not a
        // second Attach() of the ring.
        return true;
    }
    lock.unlock();
    if (attach_worker.joinable()) {
        Blackbox::Milestone("attach finish: joining the worker");
        attach_worker.join();
        Blackbox::Milestone("attach finish: worker joined");
    }
    lock.lock();
    if (!surface || !surface->ready) {
        Blackbox::Milestone("attach finish refused: surface went away while joining");
        return false;
    }
    if (surface->attach_state.load(std::memory_order_acquire) != Surface::kAttachComplete) {
        surface->ready = false;
        Blackbox::Milestone("scene arena/PSO attachment failed");
        return false;
    }
    // The frame loop must not be inside Tick() when this runs: attaching the ring
    // requires both sides quiescent, and PublishAttachedScene is called from the
    // code path that has just stopped presenting.
    Blackbox::Milestone("PublishAttachedScene begin");
    surface->PublishAttachedScene();
    Blackbox::Milestone("PublishAttachedScene done");
    Blackbox::Milestone("scene arenas, residency heaps and 3D/UI/post PSOs ready");
    return true;
}

bool Tick() {
    const std::scoped_lock lock{surface_mutex};
    if(!surface||!surface->ready) return false;
    auto& s=*surface; auto& d=s.device;
#if !defined(GR2_XBOX_UWP)
    const auto size=Window::PixelSize();
    if(!size.width||!size.height) return true;
    if(size.width!=d.swapchain_width||size.height!=d.swapchain_height) resize_requested=true;
#endif
    if(resize_requested.exchange(false)) {
        D3D12::WaitForFence(d,D3D12::SignalFence(d));
        for(auto& buffer:s.buffers) buffer.Reset();
#if defined(GR2_XBOX_UWP)
        // DPI changes also need a new inverse composition transform. Recreate the
        // single swapchain only after all old backbuffer references are released.
        d.swapchain.Reset(); D3D12::DeviceDesc desc; desc.core_window=Uwp::CoreWindowHandle();
        if(!D3D12::CreateSwapchain(d,desc)||!s.Targets()) {s.ready=false;return false;}
#else
        if(!D3D12::ResizeSwapchain(d,size.width,size.height)||!s.Targets()) {s.ready=false;return false;}
#endif
        if(s.attached&&!s.ui.Resize(d.swapchain_format)){s.ready=false;return false;}
        Blackbox::Milestone("swapchain resize completed after GPU idle");
    }
    auto list=s.ring.BeginFrame(); if(!list.IsValid()) {s.ready=false;return false;}
    // Landmine #23: a removed device reports UINT64_MAX, which would tell the
    // residency accountant and the allocator that every frame ever submitted has
    // retired -- releasing resources the GPU may still be reading. Zero is the
    // safe answer: nothing is known to be complete.
    const u64 completed_raw=d.timeline_fence->GetCompletedValue();
    const u64 completed=Gr2Port::Uwp::Guard::FenceReportsRemovedDevice(completed_raw)?0:completed_raw;
    const u64 submission=d.timeline_value+1; // EndFrame's next actual timeline signal.
    bool ui_ok=true;
    if(s.attached) {
        s.residency.completed=completed;
#if defined(GR2_XBOX_UWP)
        s.allocator.BeginFrame(completed, Uwp::Session::UnderMemoryPressure());
#else
        s.allocator.BeginFrame(completed);
#endif
        Meshes::Update(list,submission,completed);
        Gr2Port::Textures::Update(list,submission,completed);
        // Retire before taking: the producer may need these slots immediately.
        s.retained.Collect(completed,[](u32 slot){SceneRing::Release(slot);});
    }
    SceneRing::Packet packet{};
    if (s.attached && SceneRing::TryTake(s.seen, packet)) {
        s.seen=packet.frame;
        Scene::Header header{};std::memcpy(&header,packet.data,sizeof(header));
        if(D3D12::UiState::Header(header,Scene::PacketBytes())){
            // Even partial recording may read packet memory. Keep the slot on
            // every outcome until EndFrame's actual graphics fence completes.
            if(!s.retained.Hold(packet.slot,submission)){
                SceneRing::Release(packet.slot);ui_ok=false;
            }else{
                ui_ok=s.ui.Prepare(list,header,packet.data,submission);
                Gr2Port::Textures::Refresh(list,submission,std::span{header.dynamic}.first(
                    std::min(header.dynamic_textures,Scene::MaxDynamicTextures)));
                Movies::Collect();
                if(ui_ok&&!header.ui.only){
                    const auto extent=s.ui.WorldExtent(header);
                    if(extent.width){
                        ui_ok=s.core.Resize(extent.width,extent.height)&&
                              s.world.Resize(extent.width,extent.height)&&
                              s.look.Resize(extent.width,extent.height);
                        const u32 fslot=s.ring.CurrentFrameIndex();
                        const u64 pkt_off=D3D12::Residency::Offset(packet.address);
                        if(ui_ok){
                            Deformers::Update(list,submission,completed,header.frame);
                            ui_ok=s.world.Record(list,header,packet.data,packet.address,pkt_off,fslot,submission,
                                                 [&](D3D12::CommandList& cmd){s.look.RecordSky(cmd,header,packet.address);});
                        }
                        if(ui_ok){
                            s.look.RecordPost(list,header,packet.data,packet.address,
                                              s.world.VelocityRawSrv(),s.world.VelocityTexSrv(),
                                              s.world.CharacterDepthSrv(),
                                              [&](D3D12::CommandList& cmd,u32 bw,u32 bh){
                                                  s.world.RecordCharacterGlow(cmd,header,packet.data,packet.address,fslot,bw,bh);
                                              });
                            const auto target=s.ui.BeginWorld(list,header);
                            if(target.width)s.look.RecordComposite(list,packet.address,target.width,target.height);
                            s.ui.EndWorld(list);
                        }
                    }
                }
                if(ui_ok)ui_ok=s.ui.Record(list,header,packet.data,packet.address);
                if(ui_ok&&s.ui.HasPicture(header)){
                    s.latest=header;s.has_picture=true;
                    if(!header.ui.only && s.world.RecordedDraws()>0)
                        s.guest_geometry_pending=true;
                }
            }
        }else SceneRing::Release(packet.slot);
        ++s.captured_packets;
        if(s.captured_packets==1||s.captured_packets%600==0){
            char note[160];std::snprintf(note,sizeof(note),"scene packets=%llu latest=%llu skipped-3D=%llu (device output unverified)",
                static_cast<unsigned long long>(s.captured_packets),static_cast<unsigned long long>(s.seen),
                static_cast<unsigned long long>(s.world.Skipped()));
            Blackbox::Milestone(note);
        }
    }
    const auto index=d.swapchain->GetCurrentBackBufferIndex();
    auto rtv=s.rtvs->GetCPUDescriptorHandleForHeapStart(); rtv.ptr+=size_t(index)*d.rtv_descriptor_size;
    list.ToRenderTarget(s.buffers[index].Get(),D3D12_RESOURCE_STATE_PRESENT);
    list.list->OMSetRenderTargets(1,&rtv,FALSE,nullptr); list.SetFullViewport();
    const float clear[4]={0.018f,0.025f,0.045f,1.f};
    list.list->ClearRenderTargetView(rtv,clear,0,nullptr);
    // Sticky picture is drawn every display tick, including ticks with no packet.
    if(ui_ok&&s.has_picture)ui_ok=s.ui.RecordPresent(list,s.latest,d.swapchain_width,d.swapchain_height);
    const bool drawn=s.imgui.Record(list,u32(s.frames%D3D12::FramesInFlight),ImGuiRelay::Latest());
    list.list->OMSetRenderTargets(0,nullptr,FALSE,nullptr);
    list.Transition(s.buffers[index].Get(),D3D12_RESOURCE_STATE_RENDER_TARGET,D3D12_RESOURCE_STATE_PRESENT);
    if(!s.ring.EndFrame(list)) {s.ready=false;return false;}
    ++s.frames;
    Blackbox::Pass(0xffff0001u);
    const bool presented=D3D12::Present(d,true);
    if(!presented||!drawn||!ui_ok) {s.ready=false;Blackbox::Milestone("UI/present/overlay failed; session stopped");return false;}
#if defined(GR2_XBOX_UWP)
    if(s.frames==1) Blackbox::Milestone("first CoreWindow swapchain present succeeded");
    if(s.guest_geometry_pending && !s.guest_geometry_presented) {
        Blackbox::Milestone("first guest frame with valid indexed geometry reached CoreWindow Present; pixel output remains unverified");
        s.guest_geometry_presented=true;
        s.guest_geometry_pending=false;
    }
#endif
    return true;
}
void RequestResize() { resize_requested=true; }
void Shutdown() {
    if(attach_worker.joinable()) {attach_worker.request_stop();attach_worker.join();}
    if(worker.joinable()) {worker.request_stop();worker.join();}
    const std::scoped_lock lock{surface_mutex}; surface.reset();
    ImGuiRelay::ResetSnapshots();
    const std::scoped_lock state{g_state_mutex}; g_renderer_started=false;
}
void Start() {
    const std::scoped_lock lock{g_state_mutex};
    if(g_renderer_started) return;
    g_renderer_started=true;
#if !defined(GR2_XBOX_UWP)
    worker=std::jthread([](std::stop_token stop) {
        if(!Initialize(nullptr)) {Blackbox::Milestone("desktop swapchain initialization failed");return;}
        while(!stop.stop_requested()&&Tick()) std::this_thread::yield();
    });
    std::atexit([]{Shutdown();});
    std::at_quick_exit([]{Shutdown();});
#endif
}
} // namespace Renderer

// --- Pipeline builds --------------------------------------------------------
//
// The Vulkan backend compiles pipelines on a worker pool and records which one is in
// flight so a lost-device report can name it. The D3D12 backend compiles its
// pipelines synchronously on first use, so there is never one "being built" across a
// thread boundary: the honest answer is that this thread is not building any.
std::string PipelineBeingBuilt() {
    return {};
}

// --- Device lost ------------------------------------------------------------

void DeviceLost::Arm(std::string_view reason) {
    const std::scoped_lock lock{g_state_mutex};
    g_trace_armed = true;
    g_trace_reason = std::string{reason};
    LOG_INFO(Graphics, "D3D12: the pass trace is on for this run ({})", g_trace_reason);
}

bool DeviceLost::LastRunLost(const std::filesystem::path& path) {
    // The Vulkan report is a text file the renderer appends to; a run that lost its
    // device leaves a line saying so. Reading the same marker keeps the frontend's
    // behaviour identical on both renderers -- it arms the trace for the next run --
    // and works before the D3D12 backend has a device at all, which is exactly when
    // the frontend asks.
    std::error_code error;
    if (!std::filesystem::is_regular_file(path, error)) {
        return false;
    }
    // Opened through the path's native string rather than a stream over the path:
    // this is read before the renderer has a device or a working directory it can
    // rely on, and the narrow form is the one that works on every build.
    std::FILE* const file = std::fopen(path.string().c_str(), "rb");
    if (file == nullptr) {
        return false;
    }
    std::string contents;
    char chunk[4096];
    size_t read = 0;
    while ((read = std::fread(chunk, 1, sizeof(chunk), file)) > 0) {
        contents.append(chunk, read);
    }
    std::fclose(file);

    static constexpr std::string_view kMarker = "device lost";
    return std::search(contents.begin(), contents.end(), kMarker.begin(), kMarker.end(),
                       [](const char a, const char b) {
                           return std::tolower(static_cast<unsigned char>(a)) ==
                                  std::tolower(static_cast<unsigned char>(b));
                       }) != contents.end();
}

// --- The game's photos ------------------------------------------------------

bool Photo::Read(std::vector<u8>& pixels, u32& width, u32& height, u32& pitch) {
    // A photo is a copy of the frame's photo target, taken by the screen drawing.
    // UI target readback is not implemented yet; the encoder
    // treats a false return as "not this frame", which is what it does while the
    // game has not reached a photo screen. Nothing is fabricated: a blank image
    // returned as success would be saved as the player's photograph.
    pixels.clear();
    width = 0;
    height = 0;
    pitch = 0;
    return false;
}

} // namespace Gr2Port
