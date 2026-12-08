// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include <algorithm>
#include <cstdio>
#include <string>

#include <dxgidebug.h>

#include "common/logging/log.h"
#include "core/uwp_memory.h"
#include "uwp/blackbox_log.h"
#include "uwp/xbox_guardrails.h"
#include "graphics/gr2port_d3d12/device.h"

#if defined(GR2_XBOX_UWP)
// The 4K presentation arithmetic and the HDMI query. Both are console-only: the
// desktop build sizes its swapchain from the window it was given.
#include "graphics/gr2port_d3d12/uwp/display_mode.h"
#include "graphics/gr2port_d3d12/uwp/uwp_main.h"
#endif

#if defined(GR2_XBOX_UWP)
#include <windows.ui.core.h>
extern "C" void Gr2SdlAdoptWindow(int width, int height);
extern "C" void Gr2SdlResizeWindow(int width, int height);
#endif

namespace Gr2Port::D3D12 {

namespace {

std::string Trimmed(const std::wstring& wide) {
    std::string out;
    out.reserve(wide.size());
    for (const wchar_t c : wide) {
        out.push_back(c < 128 ? static_cast<char>(c) : '?');
    }
    return out;
}

/// Fills in the capabilities the backend actually branches on.
void ResolveCaps(IDXGIAdapter4* adapter, ID3D12Device8* device, bool tearing, Caps& caps) {
    DXGI_ADAPTER_DESC3 desc{};
    if (SUCCEEDED(adapter->GetDesc3(&desc))) {
        caps.description = desc.Description;
        caps.dedicated_vram = desc.DedicatedVideoMemory;
        // There is no monitored-flips flag in DXGI_ADAPTER_FLAG3. Variable
        // refresh rate is a swapchain concern: it is supported when the factory
        // reports tearing support, which is what
        // IDXGIFactory5::CheckFeatureSupport(DXGI_FEATURE_PRESENT_ALLOW_TEARING)
        // answers and what `tearing` already carries.
        caps.vrr = tearing;
    }

#if defined(GR2_XBOX_UWP)
    // SraKmd_arden caps D3D12 feature level at 11_0 while still accepting SM 6.4
    // DXIL, Resource Binding Tier 3, Wave 64, and Typed UAV loads.
    caps.feature_level = D3D_FEATURE_LEVEL_11_0;
#else
    caps.feature_level = D3D_FEATURE_LEVEL_12_0;
#endif
    caps.tearing = tearing;
    caps.device8 = true;

    // Shader model: D3D12_FEATURE_DATA_D3D12_OPTIONS4 carries Native16BitShaderOps
    // (SM 6.2) and Int64ShaderOps / Int16ShaderOps, but it does NOT report a
    // shader model version -- there is no ShaderModel member and no
    // "what model does this device support" query, because a D3D12 device supports
    // every SM the runtime can compile. The ceiling is therefore a property of the
    // build (dxc's -T gives the ceiling the driver accepts) rather than of the
    // device, and what has to be checked at runtime is the features the shaders
    // depend on. This build targets *_6_4, the Xbox in UWP ceiling.
    // ResourceDescriptorHeap[] needs resource binding tier 3, checked below.
    //
    // Native 16-bit shader operations are a separate, genuinely optional feature.
    // They are absent on Xbox in UWP, and the shaders' half-precision path is
    // written to cope. Reading them as the answer to "is the shader model usable?"
    // conflated two things: a device without 16-bit ops was reported as unable to
    // run 6.6 shaders at all, and the check further down then refused to start.
    D3D12_FEATURE_DATA_D3D12_OPTIONS4 options4{};
    caps.native_16bit_ops =
        SUCCEEDED(device->CheckFeatureSupport(D3D12_FEATURE_D3D12_OPTIONS4, &options4,
                                              sizeof(options4))) &&
        options4.Native16BitShaderOpsSupported != FALSE;

    // Resource binding tier 3. This is the one capability the descriptor-table
    // path actually needs: the tables span the whole heap, and only tier 3 lets a
    // single table address every descriptor the arena hands out.
    D3D12_FEATURE_DATA_D3D12_OPTIONS options{};
    bool tier3 = false;
    if (SUCCEEDED(device->CheckFeatureSupport(D3D12_FEATURE_D3D12_OPTIONS, &options,
                                              sizeof(options)))) {
        tier3 = options.ResourceBindingTier == D3D12_RESOURCE_BINDING_TIER_3;
    }
    caps.binding_tier3 = tier3;

    // Raytracing is optional (debug visualisation only). XBOX_SERIES_X_DEVICE
    // reports tier 1.1, Series S does too, but the renderer never requires it.
    D3D12_FEATURE_DATA_D3D12_OPTIONS5 options5{};
    if (SUCCEEDED(device->CheckFeatureSupport(D3D12_FEATURE_D3D12_OPTIONS5, &options5,
                                              sizeof(options5)))) {
        caps.raytracing = options5.RaytracingTier >= D3D12_RAYTRACING_TIER_1_1;
    }
}

/// Landmines #22/#23, and the reason this is not a `return false` somewhere.
///
/// After `0x887A0006` (`DXGI_ERROR_DEVICE_HUNG`) on Xbox Series X|S the D3D12
/// *destructors themselves* fault inside `umd12ddi_arden.dll+0x30363`: the UMD the
/// device was created against is gone, and every `Release()` on a resource, heap,
/// allocator or command list walks into it. Unwinding out of a failed present is
/// therefore not a recovery path -- it is a second crash, this time with the log
/// already half-written.
///
/// So the console does what the playbook says: record the reason, flush both log
/// files with a real `FlushFileBuffers`, and end the process without running a
/// single D3D12 destructor. Desktop keeps the normal error path, because a Win64
/// build can legitimately lose and reacquire a device and has no UMD to fault in.
///
/// `DXGI_ERROR_DEVICE_REMOVED` / `DXGI_ERROR_DEVICE_RESET` are *not* in this set:
/// those return through the caller and let it rebuild the swapchain, which is what
/// the desktop build has always done.
void HandleDeviceFailure(Device& device, HRESULT hr) noexcept {
    BlackboxRecordDeviceRemoved(device.device.Get());
    // Landmine #22: DRED is off on the console (see ConfigureDred), so the ring is
    // the only record of what the GPU had been asked to do. It is dumped for every
    // device failure, not just the hung one, because a reset after a hang is the
    // usual second symptom and repeats the call with the ring already evolved.
    Gr2Port::Blackbox::DumpSubmitRing();
    if (hr != DXGI_ERROR_DEVICE_HUNG) {
        return;
    }
#if defined(GR2_XBOX_UWP)
    constexpr UINT kExitDeviceHung = 3;
    Gr2Port::Blackbox::Milestone(
        "DEVICE_HUNG 0x887A0006: flushing logs and exiting without running D3D12 "
        "destructors (landmine #22/#23)");
    Gr2Port::Blackbox::Flush();
    ::TerminateProcess(::GetCurrentProcess(), kExitDeviceHung);
#else
    Gr2Port::Blackbox::Milestone(
        "DEVICE_HUNG 0x887A0006 on a desktop build: reporting it to the caller");
#endif
}

/// Landmine #22: DRED on or off, decided *before* the device exists.
///
/// `ID3D12DeviceRemovedExtendedDataSettings1` was added in Windows 10 1903 and is
/// reachable through `D3D12GetDebugInterface` even without the SDK layers
/// installed, which is why the console can use it at all. Every setting defaults
/// to `FORCED_OFF`: auto-breadcrumbs cost per-command-list CPU work on the cores
/// the guest is emulating on, and the page-fault report only becomes interesting
/// once the device is already gone -- by which point the CPU submit ring has
/// answered the same question for free.
///
/// Failures are ignored on purpose: a missing interface means "DRED stays at the
/// platform default", which for a release build is off.
void ConfigureDred(bool opt_in) noexcept {
    ComPtr<ID3D12DeviceRemovedExtendedDataSettings1> settings;
    if (FAILED(D3D12GetDebugInterface(IID_PPV_ARGS(&settings))) || !settings) {
        Gr2Port::Blackbox::Milestone("DRED: settings interface unavailable; left at platform default");
        return;
    }
    const D3D12_DRED_ENABLEMENT enablement =
        Uwp::Guard::DredEnabled(opt_in) ? D3D12_DRED_ENABLEMENT_FORCED_ON
                                        : D3D12_DRED_ENABLEMENT_FORCED_OFF;
    settings->SetAutoBreadcrumbsEnablement(enablement);
    settings->SetPageFaultEnablement(enablement);
    Gr2Port::Blackbox::Milestone(Uwp::Guard::DredEnabled(opt_in)
                                     ? "DRED: opt-in, auto-breadcrumbs and page faults FORCED_ON"
                                     : "DRED: off by default (dred=0), auto-breadcrumbs and page faults FORCED_OFF");
}

bool EnableTearing(IDXGIFactory6* factory, bool allow) {
    if (!allow) {
        return false;
    }
    BOOL supported = FALSE;
    if (SUCCEEDED(factory->CheckFeatureSupport(DXGI_FEATURE_PRESENT_ALLOW_TEARING, &supported,
                                               sizeof(supported)))) {
        return supported == TRUE;
    }
    return false;
}

} // namespace

bool IsDeviceLost(HRESULT hr) {
    return hr == DXGI_ERROR_DEVICE_REMOVED || hr == DXGI_ERROR_DEVICE_RESET ||
           hr == DXGI_ERROR_DEVICE_HUNG;
}

std::string HresultToString(HRESULT hr) {
    const char* known = nullptr;
    switch (hr) {
    case S_OK:
        return "S_OK";
    case E_OUTOFMEMORY:
        known = "E_OUTOFMEMORY";
        break;
    case E_INVALIDARG:
        known = "E_INVALIDARG";
        break;
    case DXGI_ERROR_DEVICE_REMOVED:
        known = "DXGI_ERROR_DEVICE_REMOVED";
        break;
    case DXGI_ERROR_DEVICE_RESET:
        known = "DXGI_ERROR_DEVICE_RESET";
        break;
    case DXGI_ERROR_DEVICE_HUNG:
        known = "DXGI_ERROR_DEVICE_HUNG";
        break;
    case DXGI_ERROR_UNSUPPORTED:
        known = "DXGI_ERROR_UNSUPPORTED";
        break;
    case DXGI_ERROR_NOT_CURRENTLY_AVAILABLE:
        known = "DXGI_ERROR_NOT_CURRENTLY_AVAILABLE";
        break;
    default:
        break;
    }
    char buffer[64];
    std::snprintf(buffer, sizeof(buffer), "0x%08lX", static_cast<unsigned long>(hr));
    return known != nullptr ? std::string(known) + " (" + buffer + ")" : std::string(buffer);
}

namespace {

/// Creates the adapter list and picks the GPU the backend runs on.
///
/// On Xbox there is exactly one adapter and it is always picked. On desktop the
/// high-performance adapter wins when the launcher asks for it, which matters on
/// hybrid laptops where the integrated GPU cannot hold the 1,200 MiB budget.
ComPtr<IDXGIAdapter4> PickAdapter(IDXGIFactory6* factory, const DeviceDesc& desc) {
    ComPtr<IDXGIAdapter4> best;
    u64 best_score = 0;

    const DXGI_GPU_PREFERENCE preference =
        desc.high_performance ? DXGI_GPU_PREFERENCE_HIGH_PERFORMANCE
                              : DXGI_GPU_PREFERENCE_UNSPECIFIED;

    for (u32 index = 0;; ++index) {
        ComPtr<IDXGIAdapter4> adapter;
        if (factory->EnumAdapterByGpuPreference(index, preference, IID_PPV_ARGS(&adapter)) ==
            DXGI_ERROR_NOT_FOUND) {
            break;
        }
        if (!adapter) {
            break;
        }
        DXGI_ADAPTER_DESC3 desc3{};
        if (FAILED(adapter->GetDesc3(&desc3))) {
            continue;
        }
        // A software adapter (WARP) can hold the budget but is an order of
        // magnitude too slow; it is a last resort, never a preference.
        if ((desc3.Flags & DXGI_ADAPTER_FLAG3_SOFTWARE) != 0) {
            if (!best) {
                best = adapter;
            }
            continue;
        }
        const u64 score = desc3.DedicatedVideoMemory + desc3.SharedSystemMemory / 2;
        if (score >= best_score) {
            best_score = score;
            best = adapter;
        }
    }
    return best;
}

} // namespace

bool CreateDevice(const DeviceDesc& desc, Device& out) {
    out.core_window = desc.core_window != nullptr;

    // Must precede D3D12CreateDevice: DRED settings are read when the device is
    // created, and setting them afterwards is silently ignored.
    ConfigureDred(desc.enable_dred);

    // --- Debug layer -------------------------------------------------------
    // Only in Debug builds and only on desktop: the Xbox package cannot load
    // d3d12sdklayers.dll and asking for it would fail device creation.
#if defined(_DEBUG) && !defined(GR2_XBOX_UWP)
    {
        ComPtr<ID3D12Debug> debug;
        if (SUCCEEDED(D3D12GetDebugInterface(IID_PPV_ARGS(&debug)))) {
            debug->EnableDebugLayer();
            ComPtr<IDXGIInfoQueue> info_queue;
            if (SUCCEEDED(DXGIGetDebugInterface1(0, IID_PPV_ARGS(&info_queue)))) {
                info_queue->SetBreakOnSeverity(DXGI_DEBUG_ALL, DXGI_INFO_QUEUE_MESSAGE_SEVERITY_ERROR,
                                               TRUE);
            }
        }
    }
#endif

    // --- Factory -----------------------------------------------------------
    // The debug factory is only available on desktop; the Xbox package cannot
    // load dxgidebug.dll.
    UINT factory_flags = 0;
#if defined(_DEBUG) && !defined(GR2_XBOX_UWP)
    factory_flags |= DXGI_CREATE_FACTORY_DEBUG;
#endif
    HRESULT hr = CreateDXGIFactory2(factory_flags, IID_PPV_ARGS(&out.factory));
    if (FAILED(hr)) {
        if (IsDeviceLost(hr)) HandleDeviceFailure(out, hr);
        LOG_CRITICAL(Graphics, "D3D12: CreateDXGIFactory2 failed: {}", HresultToString(hr));
        return false;
    }

    out.adapter = PickAdapter(out.factory.Get(), desc);
    if (!out.adapter) {
        LOG_CRITICAL(Graphics, "D3D12: no DXGI adapter is available");
        return false;
    }

    // Landmine #16: `DXGI_SWAP_CHAIN_FLAG_ALLOW_TEARING` on an Xbox UWP
    // `CoreWindow` swapchain turns a VSync-off frame into an instant
    // `0x887A0005` -> `0x887A0007` (`DXGI_ERROR_DEVICE_RESET`) on `SraKmd_arden`.
    // The console never asks for it, and the flag is never passed: VSync is toggled
    // purely through `Present`'s `SyncInterval` (1 vs 0), which needs no flag and no
    // swapchain recreation. `!out.core_window` is the ban; `EnableTearing` still
    // queries support so the Debug page can report what the adapter claims.
#if defined(GR2_XBOX_UWP)
    constexpr bool kConsoleAllowsTearing = false;
#else
    constexpr bool kConsoleAllowsTearing = true;
#endif
    const bool tearing = EnableTearing(
        out.factory.Get(), desc.allow_tearing && !out.core_window && kConsoleAllowsTearing);

    // --- Device ------------------------------------------------------------
    // Feature level and shader model are independent contracts. SraKmd_arden on
    // Xbox Series X|S UWP caps D3D_FEATURE_LEVEL at 11_0 (12_0/12_1 fail outright)
    // while accepting SM6.4 DXIL; desktop Windows uses FL12_0.
#if defined(GR2_XBOX_UWP)
    constexpr D3D_FEATURE_LEVEL kFeatureLevel = D3D_FEATURE_LEVEL_11_0;
#else
    constexpr D3D_FEATURE_LEVEL kFeatureLevel = D3D_FEATURE_LEVEL_12_0;
#endif

    hr = D3D12CreateDevice(out.adapter.Get(), kFeatureLevel, IID_PPV_ARGS(&out.device));
    if (FAILED(hr)) {
        if (IsDeviceLost(hr)) HandleDeviceFailure(out, hr);
        LOG_CRITICAL(Graphics, "D3D12: D3D12CreateDevice failed: {} (FL {:#x} is required)",
                     HresultToString(hr), static_cast<u32>(kFeatureLevel));
        return false;
    }
    // No GetFeatureLevel() round-trip: D3D12CreateDevice above already answered
    // the question, because asking for 12_0 and succeeding *is* the guarantee
    // that the device is at least 12_0. A second query would only re-derive what
    // the call just established.

    ResolveCaps(out.adapter.Get(), out.device.Get(), tearing, out.caps);
    D3D12_FEATURE_DATA_SHADER_MODEL model{D3D_SHADER_MODEL_6_4};
    const HRESULT sm_hr = out.device->CheckFeatureSupport(D3D12_FEATURE_SHADER_MODEL, &model, sizeof(model));
    LOG_INFO(Graphics, "D3D12: adapter {}, VRAM {} bytes; SM6.4 support {}",
             Trimmed(out.caps.description), out.caps.dedicated_vram,
             SUCCEEDED(sm_hr) && model.HighestShaderModel >= D3D_SHADER_MODEL_6_4);
    Blackbox::Write("", 0, true);
    if (FAILED(sm_hr) || model.HighestShaderModel < D3D_SHADER_MODEL_6_4) return false;

    // --- Queues ------------------------------------------------------------
    D3D12_COMMAND_QUEUE_DESC queue_desc{};
    queue_desc.Type = D3D12_COMMAND_LIST_TYPE_DIRECT;
    queue_desc.Priority = D3D12_COMMAND_QUEUE_PRIORITY_HIGH;
    queue_desc.Flags = D3D12_COMMAND_QUEUE_FLAG_NONE;
    hr = out.device->CreateCommandQueue(&queue_desc, IID_PPV_ARGS(&out.graphics_queue));
    if (FAILED(hr)) {
        if (IsDeviceLost(hr)) HandleDeviceFailure(out, hr);
        LOG_CRITICAL(Graphics, "D3D12: CreateCommandQueue(DIRECT) failed: {}",
                     HresultToString(hr));
        return false;
    }

    queue_desc.Type = D3D12_COMMAND_LIST_TYPE_COMPUTE;
    queue_desc.Priority = D3D12_COMMAND_QUEUE_PRIORITY_NORMAL;
    hr = out.device->CreateCommandQueue(&queue_desc, IID_PPV_ARGS(&out.compute_queue));
    if (FAILED(hr)) {
        if (IsDeviceLost(hr)) HandleDeviceFailure(out, hr);
        // A compute queue is an optimisation (detiling and skinning overlap the
        // graphics queue); fall back to running those on the graphics queue.
        LOG_WARNING(Graphics, "D3D12: CreateCommandQueue(COMPUTE) failed: {}; "
                              "compute work will run on the graphics queue",
                    HresultToString(hr));
        out.compute_queue = out.graphics_queue;
    }

    // --- Timeline fence ----------------------------------------------------
    hr = out.device->CreateFence(0, D3D12_FENCE_FLAG_NONE, IID_PPV_ARGS(&out.timeline_fence));
    if (FAILED(hr)) {
        if (IsDeviceLost(hr)) HandleDeviceFailure(out, hr);
        LOG_CRITICAL(Graphics, "D3D12: CreateFence failed: {}", HresultToString(hr));
        return false;
    }
    out.timeline_value = 0;
    out.timeline_event = CreateEventExW(nullptr, nullptr, 0, EVENT_ALL_ACCESS);
    if (out.timeline_event == nullptr) {
        LOG_CRITICAL(Graphics, "D3D12: CreateEventExW failed");
        return false;
    }

    // --- Descriptor increments --------------------------------------------
    out.srv_descriptor_size =
        out.device->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV);
    out.rtv_descriptor_size =
        out.device->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_RTV);
    out.dsv_descriptor_size =
        out.device->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_DSV);
    out.sampler_descriptor_size =
        out.device->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_SAMPLER);

    LOG_INFO(Graphics,
             "D3D12 device: '{}', FL {:#x}, VRAM {} MiB, binding tier 3 {}, tearing {}, "
             "CoreWindow present {}",
             Trimmed(out.caps.description), static_cast<u32>(out.caps.feature_level),
             out.caps.dedicated_vram / 1_MB, out.caps.binding_tier3, out.caps.tearing,
             out.core_window);

    // Every stage is compiled for *_6_4 and reaches the heap through descriptor
    // tables, so there is nothing to branch on and nothing to refuse to start
    // over. Below tier 3 the tables are smaller than the heap and a descriptor
    // index can fall outside the range the table covers -- which shows up as a
    // draw that samples whatever descriptor happens to be at that index rather
    // than as an error, so it is worth saying out loud in the log.
    if (!out.caps.binding_tier3) {
        LOG_WARNING(Graphics,
                    "D3D12: resource binding tier is below 3; a descriptor index past "
                    "the table's range will read an unrelated descriptor");
    }

    const u64 budget = Core::Xbox::EffectiveD3d12HeapBudget();
    LOG_INFO(Graphics, "D3D12: resource heap budget {} MiB", budget / 1_MB);
    return true;
}

bool CreateSwapchain(Device& device, const DeviceDesc& desc) {
#if defined(GR2_XBOX_UWP)
    // Uwp::Display, fully qualified. Display lives in Gr2Port::Uwp::Display and
    // this function is in Gr2Port::D3D12; unqualified lookup searches D3D12 and
    // then Gr2Port, never a sibling namespace, so bare `Display::Mode` does not
    // resolve. Qualifying it here is not cosmetic -- the unqualified form is the
    // "undeclared identifier 'Display'" the Windows build reported.
    //
    // Both are declared at function scope, not inside the sizing block, because
    // the composition-transform block further down uses `plan` and is its own #if.
    Uwp::Display::Mode mode;
    Uwp::Display::Plan plan;

    // On the console the backbuffer size is not the caller's choice: the panel, the
    // composition scale and the 4K cap all decide it, and a 4K request that the
    // panel cannot show has to be reduced rather than presented and scaled down.
    // Uwp::Display::MakePlan owns that arithmetic (and is tested on the host); this
    // only hands it the numbers.
    {
        const auto mode_query = Uwp::QueryDisplayMode();
        mode.width = mode_query.width;
        mode.height = mode_query.height;
        mode.composition_scale = mode_query.composition_scale;
        // The CoreWindow swapchain is a display surface, not the guest's render
        // target: size it to the panel (bounded by the tested 4K cap). The guest
        // scene target follows its own captured extent and is composed into this.
        plan = Uwp::Display::MakePlan(mode);
        if (plan.used_fallback)
            Blackbox::Milestone("panel mode unavailable; using the safe 1920x1080 swapchain fallback");
        if (plan.clamped_by_cap)
            Blackbox::Milestone("panel exceeds 4K render cap; CoreWindow swapchain limited to 4K");
    }
    const u32 width = std::max<u32>(plan.width, 64);
    const u32 height = std::max<u32>(plan.height, 64);
    LOG_INFO(Graphics, "D3D12: presenting {}x{} (display {}x{}, scale {:.2f})",
             width, height, mode.width, mode.height,
             static_cast<double>(mode.composition_scale));
#else
    const u32 width = std::max<u32>(desc.width, 64);
    const u32 height = std::max<u32>(desc.height, 64);
#endif
    device.swapchain_width = width;
    device.swapchain_height = height;
    device.hdr_enabled = desc.prefer_hdr;
    device.tearing_enabled = device.caps.tearing && !desc.vsync;
    device.buffer_count = 3;

    // R10G10B10A2 (HDR10 output) when asked for; otherwise 8-bit sRGB, which
    // every display and the Series S both handle without a mode change.
    device.swapchain_format =
        desc.prefer_hdr ? DXGI_FORMAT_R10G10B10A2_UNORM : DXGI_FORMAT_R8G8B8A8_UNORM;
    device.swapchain_colorspace = desc.prefer_hdr
                                      ? DXGI_COLOR_SPACE_RGB_FULL_G2084_NONE_P2020
                                      : DXGI_COLOR_SPACE_RGB_FULL_G22_NONE_P709;

    DXGI_SWAP_CHAIN_DESC1 swap_desc{};
    swap_desc.Width = width;
    swap_desc.Height = height;
    swap_desc.Format = device.swapchain_format;
    swap_desc.Stereo = FALSE;
    swap_desc.SampleDesc.Count = 1;
    swap_desc.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
    swap_desc.BufferCount = device.buffer_count;
    // FLIP_DISCARD with a flip model is mandatory for a UWP CoreWindow swapchain
    // and is the fast path on desktop.
    swap_desc.SwapEffect = DXGI_SWAP_EFFECT_FLIP_DISCARD;
    swap_desc.AlphaMode = DXGI_ALPHA_MODE_IGNORE;
    // A CoreWindow swapchain is created with no flags at all: `ALLOW_TEARING` is
    // never legal there (landmine #16), and `device.tearing_enabled` already
    // carries `!core_window`, so this is belt and braces on the one line that a
    // future change would be most tempted to "simplify".
    swap_desc.Flags =
        (device.tearing_enabled && !device.core_window) ? DXGI_SWAP_CHAIN_FLAG_ALLOW_TEARING : 0; // xbox-audit-ignore: guarded out for CoreWindow
    // A CoreWindow swapchain must be created with a scaling of
    // DXGI_SCALING_STRETCH (ASPECT_RATIO_STRETCH is rejected on Xbox).
    swap_desc.Scaling = device.core_window ? DXGI_SCALING_STRETCH : DXGI_SCALING_NONE;

    ComPtr<IDXGISwapChain1> base;
    HRESULT hr = S_OK;

    if (device.core_window) {
#if defined(GR2_XBOX_UWP)
        // Xbox UWP: present straight to the CoreWindow the app created.
        auto* core_window = static_cast<::ABI::Windows::UI::Core::ICoreWindow*>(desc.core_window);
        hr = device.factory->CreateSwapChainForCoreWindow(
            device.graphics_queue.Get(), core_window, &swap_desc, nullptr, &base);
        if (FAILED(hr)) {
            if (IsDeviceLost(hr)) HandleDeviceFailure(device, hr);
            LOG_CRITICAL(Graphics, "D3D12: CreateSwapChainForCoreWindow failed: {}",
                         HresultToString(hr));
            return false;
        }
        static bool sdl_window_adopted = false;
        if (!sdl_window_adopted) {
            Gr2SdlAdoptWindow(static_cast<int>(width), static_cast<int>(height));
            sdl_window_adopted = true;
        } else {
            Gr2SdlResizeWindow(static_cast<int>(width), static_cast<int>(height));
        }
#else
        LOG_CRITICAL(Graphics, "D3D12: CoreWindow presentation requested on a non-UWP build");
        return false;
#endif
    } else {
        // Desktop Win64.
        hr = device.factory->CreateSwapChainForHwnd(device.graphics_queue.Get(),
                                                    static_cast<HWND>(desc.hwnd), &swap_desc,
                                                    nullptr, nullptr, &base);
        if (FAILED(hr)) {
            if (IsDeviceLost(hr)) HandleDeviceFailure(device, hr);
            LOG_CRITICAL(Graphics, "D3D12: CreateSwapChainForHwnd failed: {}",
                         HresultToString(hr));
            return false;
        }
        // Alt+Enter is handled by the launcher's own fullscreen toggle.
        device.factory->MakeWindowAssociation(static_cast<HWND>(desc.hwnd),
                                              DXGI_MWA_NO_ALT_ENTER);
    }

    hr = base.As(&device.swapchain);
    if (FAILED(hr)) {
        if (IsDeviceLost(hr)) HandleDeviceFailure(device, hr);
        LOG_CRITICAL(Graphics, "D3D12: swapchain does not expose IDXGISwapChain4");
        return false;
    }

#if defined(GR2_XBOX_UWP)
    // Cancel the shell's composition scale.
    //
    // A CoreWindow swapchain is composited at the window's *logical* size, so a
    // 3840x2160 backbuffer presented into a window the shell reports at 2560x1440
    // DIPs would be scaled up by 1.5 on the way to the panel -- the same softness
    // as rendering at 1440p, having paid for 4K. The inverse matrix makes one
    // backbuffer pixel one panel pixel.
    {
        ComPtr<IDXGISwapChain2> swapchain2;
        if (SUCCEEDED(device.swapchain.As(&swapchain2))) {
            // DXGI_MATRIX_3X2_F, not a DirectXMath type: the API takes the struct
            // directly and only the diagonal is ever non-zero.
            DXGI_MATRIX_3X2_F matrix{};
            matrix._11 = plan.transform[0];
            matrix._12 = plan.transform[1];
            matrix._21 = plan.transform[2];
            matrix._22 = plan.transform[3];
            matrix._31 = 0.0f;
            matrix._32 = 0.0f;
            const HRESULT source_hr = swapchain2->SetSourceSize(width, height);
            if (FAILED(source_hr)) {
                LOG_WARNING(Graphics, "D3D12: SetSourceSize failed: {}", HresultToString(source_hr));
                Blackbox::Milestone("CoreWindow source-size hint failed; swapchain presentation continues with the default source");
            }
            const bool identity = matrix._11 == 1.0f && matrix._22 == 1.0f &&
                                  matrix._12 == 0.0f && matrix._21 == 0.0f;
            const HRESULT t_hr = identity ? HRESULT{} : swapchain2->SetMatrixTransform(&matrix);
            LOG_INFO(Graphics, "CoreWindow scaler [{}, {}; {}, {}; {}, {}] source {}x{}",
                     matrix._11, matrix._12, matrix._21, matrix._22, matrix._31, matrix._32,
                     width, height);
            Blackbox::Write("", 0, true);
            if (FAILED(t_hr)) {
                // Not fatal: without it the compositor applies its own scaling, so
                // the frame is correct but softer than it should be.
                LOG_WARNING(Graphics,
                            "D3D12: SetMatrixTransform failed: {}; the compositor will scale",
                            HresultToString(t_hr));
                Blackbox::Milestone("inverse composition transform refused; compositor scaling fallback is active");
            } else if (!identity) {
                LOG_INFO(Graphics,
                         "D3D12: swapchain scale transform {:.3f} cancels the composition scale",
                         static_cast<double>(plan.transform[0]));
            }
        } else {
            LOG_WARNING(Graphics, "D3D12: swapchain does not expose IDXGISwapChain2; keeping compositor scaling");
            Blackbox::Milestone("CoreWindow transform API unavailable; compositor scaling fallback is active");
        }
    }
#endif

    // Opt into the format's colour space explicitly so an HDR display is driven
    // in PQ and an SDR one in sRGB, rather than relying on the default.
    const HRESULT cs_hr = device.swapchain->SetColorSpace1(device.swapchain_colorspace);
    if (FAILED(cs_hr)) {
        LOG_WARNING(Graphics, "D3D12: SetColorSpace1 failed: {}; using the default colour space",
                    HresultToString(cs_hr));
        device.hdr_enabled = false;
        device.swapchain_colorspace = DXGI_COLOR_SPACE_RGB_FULL_G22_NONE_P709;
    }

    LOG_INFO(Graphics, "D3D12 swapchain: {}x{}, {} buffers, {}, {}{}",
             width, height, device.buffer_count,
             device.swapchain_format == DXGI_FORMAT_R10G10B10A2_UNORM ? "R10G10B10A2" : "R8G8B8A8",
             device.hdr_enabled ? "HDR10" : "SDR",
             device.tearing_enabled ? ", tearing" : "");
#if defined(GR2_XBOX_UWP)
    Blackbox::Milestone("CoreWindow swapchain created at the panel-limited render resolution");
#endif
    return true;
}

bool ResizeSwapchain(Device& device, u32 width, u32 height) {
    if (!device.swapchain || width == 0 || height == 0) {
        return false;
    }
    if (width == device.swapchain_width && height == device.swapchain_height) {
        return true;
    }
    for (u32 i = 0; i < device.buffer_count; ++i) {
        // The frame graph must release its references before ResizeBuffers.
        ComPtr<ID3D12Resource> buffer;
        if (SUCCEEDED(device.swapchain->GetBuffer(i, IID_PPV_ARGS(&buffer)))) {
            buffer.Reset();
        }
    }
    const UINT flags = (device.tearing_enabled && !device.core_window) ? DXGI_SWAP_CHAIN_FLAG_ALLOW_TEARING : 0; // xbox-audit-ignore: guarded out for CoreWindow
    const HRESULT hr = device.swapchain->ResizeBuffers(device.buffer_count, width, height,
                                                       device.swapchain_format, flags);
    if (FAILED(hr)) {
        if (IsDeviceLost(hr)) HandleDeviceFailure(device, hr);
        LOG_CRITICAL(Graphics, "D3D12: ResizeBuffers({}x{}) failed: {}", width, height,
                     HresultToString(hr));
        return false;
    }
    device.swapchain_width = width;
    device.swapchain_height = height;
    return true;
}

bool Present(Device& device, bool vsync) {
    if (!device.swapchain) {
        return false;
    }
    const UINT flags =
        (!vsync && device.tearing_enabled && !device.core_window) ? DXGI_PRESENT_ALLOW_TEARING : 0; // xbox-audit-ignore: guarded out for CoreWindow
    const HRESULT hr = device.swapchain->Present(vsync ? 1 : 0, flags);
    if (hr == DXGI_ERROR_WAS_STILL_DRAWING) {
        return true;
    }
    if (FAILED(hr)) {
        if (IsDeviceLost(hr)) HandleDeviceFailure(device, hr);
        LOG_CRITICAL(Graphics, "D3D12: Present failed: {}", HresultToString(hr));
        return false;
    }
    return true;
}

void WaitForFence(Device& device, u64 value) {
    if (!value || !device.timeline_fence || !device.timeline_event) {
        return;
    }
    // Landmine #23: a removed device reports `UINT64_MAX` from
    // `GetCompletedValue()`, and the obvious `completed >= value` test then says
    // "finished" at precisely the moment nothing will ever finish. The frame loop
    // would go on to submit, wait and finally destroy against a dead UMD. The test
    // lives in `uwp/xbox_guardrails.h` so the host build can pin it.
    const u64 completed = device.timeline_fence->GetCompletedValue();
    if (Uwp::Guard::FenceReportsRemovedDevice(completed)) {
        HandleDeviceFailure(device, DXGI_ERROR_DEVICE_REMOVED);
        return;
    }
    if (Uwp::Guard::FenceRetired(completed, value)) {
        return;
    }
    if(FAILED(device.timeline_fence->SetEventOnCompletion(value, device.timeline_event))) {
        HandleDeviceFailure(device, DXGI_ERROR_DEVICE_REMOVED);
        return;
    }
    // Bounded, because an unbounded wait on a fence the GPU will never signal is
    // indistinguishable from a deadlock -- and on a console it is the watchdog,
    // not the app, that ends it.
    constexpr DWORD kFenceTimeoutMs = 2000;
    if (WaitForSingleObjectEx(device.timeline_event, kFenceTimeoutMs, FALSE) != WAIT_OBJECT_0) {
        Gr2Port::Blackbox::Milestone(
            "fence wait timed out at 2000 ms; reporting the device as failed");
        HandleDeviceFailure(device, DXGI_ERROR_DEVICE_REMOVED);
    }
}

void TrimForSuspend(Device& device) {
    // Landmine #41: Xbox freezes the process when the PLM `Suspending` deferral is
    // completed. If the driver's residency working set is still resident at that
    // moment, the OS reclaims it the hard way on resume -- the title comes back
    // from the guide with its allocations evicted, or never comes back at all and
    // is terminated. `IDXGIDevice3::Trim()` is the documented way to say "nothing
    // is being drawn; drop what you can" and it is cheap (it does not wait).
    if (!device.device) {
        return;
    }
    ComPtr<IDXGIDevice3> dxgi;
    if (FAILED(device.device.As(&dxgi)) || !dxgi) {
        // IDXGIDevice3 is not the interesting failure: a device that does not
        // implement it is still trimmable by the platform on its own terms.
        Gr2Port::Blackbox::Milestone("suspend trim skipped: no IDXGIDevice3 on this device");
        return;
    }
    dxgi->Trim();
    Gr2Port::Blackbox::Milestone("suspend trim: IDXGIDevice3::Trim() called before the deferral");
}

u64 SignalFence(Device& device) {
    const u64 value = ++device.timeline_value;
    if (device.graphics_queue && device.timeline_fence) {
        const HRESULT hr = device.graphics_queue->Signal(device.timeline_fence.Get(), value);
        if (FAILED(hr)) {
            HandleDeviceFailure(device, hr);
            LOG_ERROR(Graphics,"D3D12 fence signal failed: {}",HresultToString(hr));
            return 0;
        }
    } else return 0;
    return value;
}

} // namespace Gr2Port::D3D12
