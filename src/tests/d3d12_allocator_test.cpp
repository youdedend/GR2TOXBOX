// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Host regression test for Gr2Port::D3D12::Allocator and ResourcePtr.
//
// Compiles the unmodified production src/graphics/gr2port_d3d12/allocator.cpp
// against tools/ci/d3d12ma_test_model, which reproduces D3D12MA v3's argument
// validation (null pAdapter -> E_INVALIDARG) and COM reference counting. This
// locks down two console-boot bugs that a Linux host could not see before:
//   1. Allocator::Create passed pAdapter = nullptr and D3D12MA v3 rejected it
//      with E_INVALIDARG (0x80070057) before guest startup.
//   2. Allocator::CreateResource took no ppvResource reference and then called
//      Allocation::SetResource(nullptr), destroying every new resource before
//      its caller ever touched it.
//
// Build (see tools/ci/local_precheck.sh):
//   c++ -std=c++23 -Isrc -Itools/ci/d3d12ma_test_model -Itools/ci/d3d12_stub
//       -DGR2_HOST_CHECK_D3D12=1 -DGR2_XBOX_UWP=1 -DGR2_D3D12_ALLOCATOR_SELFTEST
//       -DFMT_HEADER_ONLY src/tests/d3d12_allocator_test.cpp
//       src/graphics/gr2port_d3d12/allocator.cpp src/core/uwp_memory.cpp
//       src/tests/selftest_log.cpp -o d3d12_allocator_test

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <utility>
#include <vector>

#include "common/logging/log.h"
#include "core/uwp_memory.h"
#include "graphics/gr2port_d3d12/allocator.h"
#include "uwp/blackbox_log.h"

namespace {

int g_checks = 0;
int g_failures = 0;
int g_live_resources = 0;
int g_resources_destroyed = 0;
int g_device_removed_calls = 0;
std::vector<std::string> g_events;
std::vector<std::string> g_milestones;

void Check(bool condition, const char* expression, int line) {
    ++g_checks;
    if (!condition) {
        std::fprintf(stderr, "FAIL line %d: %s\n", line, expression);
        ++g_failures;
    }
}

#define CHECK(expr) Check((expr), #expr, __LINE__)

bool LogContains(std::string_view needle) {
    const auto& messages = Common::Log::CapturedMessages();
    return std::any_of(messages.begin(), messages.end(), [&](const std::string& msg) {
        return msg.find(needle) != std::string::npos;
    });
}

bool MilestoneContains(std::string_view needle) {
    return std::any_of(g_milestones.begin(), g_milestones.end(), [&](const std::string& msg) {
        return msg.find(needle) != std::string::npos;
    });
}

class FakeAdapter final : public IDXGIAdapter4 {
public:
    HRESULT QueryInterface(REFIID, void** out) override {
        if (out == nullptr) {
            return E_POINTER;
        }
        AddRef();
        *out = this;
        return S_OK;
    }
    ULONG AddRef() override {
        return ++refs_;
    }
    ULONG Release() override {
        const ULONG left = --refs_;
        if (left == 0) {
            delete this;
        }
        return left;
    }
    ULONG Refs() const {
        return refs_;
    }

private:
    ULONG refs_ = 1;
};

class FakeDevice final : public ID3D12Device8 {
public:
    HRESULT QueryInterface(REFIID, void** out) override {
        if (out == nullptr) {
            return E_POINTER;
        }
        AddRef();
        *out = this;
        return S_OK;
    }
    ULONG AddRef() override {
        return ++refs_;
    }
    ULONG Release() override {
        const ULONG left = --refs_;
        if (left == 0) {
            delete this;
        }
        return left;
    }
    HRESULT SetName(LPCWSTR) override {
        return S_OK;
    }
    ULONG Refs() const {
        return refs_;
    }

    D3D12_RESOURCE_ALLOCATION_INFO GetResourceAllocationInfo(
        UINT, UINT count, const D3D12_RESOURCE_DESC* descs) override {
        if (count != 1 || descs == nullptr || descs[0].Width == 0) {
            return D3D12_RESOURCE_ALLOCATION_INFO{UINT64_MAX, 0};
        }
        const UINT64 bytes = descs[0].Dimension == D3D12_RESOURCE_DIMENSION_BUFFER
                                 ? descs[0].Width
                                 : descs[0].Width * descs[0].Height * 4;
        return D3D12_RESOURCE_ALLOCATION_INFO{bytes, 64};
    }

    HRESULT CreateDescriptorHeap(const D3D12_DESCRIPTOR_HEAP_DESC*, const GUID&, void**) override {
        return E_NOTIMPL;
    }
    void CreateShaderResourceView(ID3D12Resource*, const D3D12_SHADER_RESOURCE_VIEW_DESC*,
                                  D3D12_CPU_DESCRIPTOR_HANDLE) override {}
    void CreateUnorderedAccessView(ID3D12Resource*, ID3D12Resource*,
                                   const D3D12_UNORDERED_ACCESS_VIEW_DESC*,
                                   D3D12_CPU_DESCRIPTOR_HANDLE) override {}
    void CreateSampler(const D3D12_SAMPLER_DESC*, D3D12_CPU_DESCRIPTOR_HANDLE) override {}
    void CreateDepthStencilView(ID3D12Resource*, const D3D12_DEPTH_STENCIL_VIEW_DESC*,
                                D3D12_CPU_DESCRIPTOR_HANDLE) override {}
    void CreateRenderTargetView(ID3D12Resource*, const D3D12_RENDER_TARGET_VIEW_DESC*,
                                D3D12_CPU_DESCRIPTOR_HANDLE) override {}
    HRESULT CreateCommittedResource(const D3D12_HEAP_PROPERTIES*, D3D12_HEAP_FLAGS,
                                    const D3D12_RESOURCE_DESC*, D3D12_RESOURCE_STATES,
                                    const D3D12_CLEAR_VALUE*, const GUID&, void**) override {
        return E_NOTIMPL;
    }
    void GetCopyableFootprints(const D3D12_RESOURCE_DESC*, UINT, UINT, UINT64,
                               D3D12_PLACED_SUBRESOURCE_FOOTPRINT*, UINT*, UINT64*,
                               UINT64*) override {}
    HRESULT CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE, const GUID&, void**) override {
        return E_NOTIMPL;
    }
    HRESULT CreateCommandList(UINT, D3D12_COMMAND_LIST_TYPE, ID3D12CommandAllocator*,
                              ID3D12PipelineState*, const GUID&, void**) override {
        return E_NOTIMPL;
    }
    HRESULT CreateGraphicsPipelineState(const D3D12_GRAPHICS_PIPELINE_STATE_DESC*, const GUID&,
                                        void**) override {
        return E_NOTIMPL;
    }
    HRESULT CreateComputePipelineState(const D3D12_COMPUTE_PIPELINE_STATE_DESC*, const GUID&,
                                       void**) override {
        return E_NOTIMPL;
    }
    HRESULT CreateRootSignature(UINT, const void*, SIZE_T, const GUID&, void**) override {
        return E_NOTIMPL;
    }
    HRESULT CreateCommandSignature(const D3D12_COMMAND_SIGNATURE_DESC*, ID3D12RootSignature*,
                                   const GUID&, void**) override {
        return E_NOTIMPL;
    }
    // A host-only test fake implementing the stub interface; never packaged.
    HRESULT CreatePipelineLibrary(const void*, SIZE_T, const GUID&, void**) override { // xbox-audit-ignore: host test fake
        return E_NOTIMPL;
    }

private:
    ULONG refs_ = 1;
};

class FakeResource final : public ID3D12Resource {
public:
    explicit FakeResource(const D3D12_RESOURCE_DESC& desc) : desc_(desc) {
        ++g_live_resources;
    }

    HRESULT QueryInterface(REFIID, void** out) override {
        if (out == nullptr) {
            return E_POINTER;
        }
        AddRef();
        *out = this;
        return S_OK;
    }
    ULONG AddRef() override {
        return ++refs_;
    }
    ULONG Release() override {
        const ULONG left = --refs_;
        if (left == 0) {
            delete this;
        }
        return left;
    }
    HRESULT SetName(LPCWSTR name) override {
        if (destroyed_) {
            return E_FAIL;
        }
        name_ = name != nullptr ? name : L"";
        named_ = true;
        return S_OK;
    }
    UINT64 GetGPUVirtualAddress() override {
        return destroyed_ ? 0 : 0x100000000ULL;
    }
    HRESULT Map(UINT, const D3D12_RANGE*, void** out) override {
        if (destroyed_ || out == nullptr) {
            return E_INVALIDARG;
        }
        *out = &mapped_byte_;
        return S_OK;
    }
    void Unmap(UINT, const D3D12_RANGE*) override {}
    D3D12_RESOURCE_DESC GetDesc() override {
        return desc_;
    }

    ULONG Refs() const {
        return refs_;
    }
    bool named_ = false;
    std::wstring name_;
    bool destroyed_ = false;

private:
    ~FakeResource() {
        destroyed_ = true;
        --g_live_resources;
        ++g_resources_destroyed;
        g_events.push_back("resource_destroyed");
    }

    D3D12_RESOURCE_DESC desc_{};
    ULONG refs_ = 1;
    u8 mapped_byte_ = 0;
};

ID3D12Resource* MakeFakeResource(const D3D12_RESOURCE_DESC& desc) {
    return new FakeResource(desc);
}

struct Fixture {
    Fixture() {
        D3D12MA::TestHooks::Reset();
        D3D12MA::TestHooks::make_resource = &MakeFakeResource;
        Common::Log::ClearCapturedMessages();
        for (auto& level : Common::Log::g_class_levels) {
            level = Common::Log::Level::Trace;
        }
        g_events.clear();
        g_milestones.clear();
        g_device_removed_calls = 0;
        adapter = new FakeAdapter();
        d3d_device = new FakeDevice();
        device.adapter.Attach(adapter);
        device.device.Attach(d3d_device);
    }

    ~Fixture() {
        // Device/adapter references must all be returned once the allocator dies.
        CHECK(g_live_resources == 0);
    }

    FakeAdapter* adapter = nullptr;
    FakeDevice* d3d_device = nullptr;
    Gr2Port::D3D12::Device device{};
};

// ---------------------------------------------------------------------------
// Create: non-null adapter contract and DEFAULT_POOLS_NOT_ZEROED fallback
// ---------------------------------------------------------------------------

void V3ModelRejectsNullAdapterLikeUpstream() {
    Fixture f;
    D3D12MA::ALLOCATOR_DESC desc{};
    desc.pDevice = f.device.device.Get();
    desc.pAdapter = nullptr;
    desc.PreferredBlockSize = 64_MB;
    D3D12MA::Allocator* raw = nullptr;
    CHECK(D3D12MA::CreateAllocator(&desc, &raw) == E_INVALIDARG);
    CHECK(raw == nullptr);
}

void CreateSuppliesNonNullAdapterAndDevice() {
    Fixture f;
    Gr2Port::D3D12::Allocator allocator;
    CHECK(allocator.Create(f.device));

    const auto& calls = D3D12MA::TestHooks::create_calls;
    CHECK(calls.size() == 1);
    CHECK(calls[0].pAdapter != nullptr);
    CHECK(calls[0].pAdapter == f.adapter);
    CHECK(calls[0].pDevice == f.d3d_device);
    CHECK(calls[0].PreferredBlockSize == 64_MB);
    CHECK(calls[0].Flags == D3D12MA::ALLOCATOR_FLAG_DEFAULT_POOLS_NOT_ZEROED);
    CHECK(allocator.BudgetBytes() == Core::Xbox::EffectiveD3d12HeapBudget());

    // D3D12MA AddRefs both objects for its lifetime (D3D12MemAlloc.cpp:6181).
    CHECK(f.adapter->Refs() == 2);
    CHECK(f.d3d_device->Refs() == 2);
    allocator.Destroy();
    CHECK(f.adapter->Refs() == 1);
    CHECK(f.d3d_device->Refs() == 1);
}

void NullAdapterOrDeviceIsRefusedBeforeCallingD3D12ma() {
    {
        Fixture f;
        f.device.adapter.Reset();
        Gr2Port::D3D12::Allocator allocator;
        CHECK(!allocator.Create(f.device));
        CHECK(D3D12MA::TestHooks::create_calls.empty());
        CHECK(LogContains("non-null device and DXGI adapter"));
        CHECK(MilestoneContains("null device or DXGI adapter"));
        auto buf = allocator.CreateBuffer(4096, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_NONE,
                                          D3D12_RESOURCE_STATE_COMMON);
        CHECK(buf == nullptr);
    }
    {
        Fixture f;
        f.device.device.Reset();
        Gr2Port::D3D12::Allocator allocator;
        CHECK(!allocator.Create(f.device));
        CHECK(D3D12MA::TestHooks::create_calls.empty());
    }
}

void NotZeroedRejectionFallsBackToAllocatorFlagNone() {
    Fixture f;
    D3D12MA::TestHooks::reject_not_zeroed = true;
    Gr2Port::D3D12::Allocator allocator;
    CHECK(allocator.Create(f.device));

    const auto& calls = D3D12MA::TestHooks::create_calls;
    CHECK(calls.size() == 2);
    CHECK(calls[0].Flags == D3D12MA::ALLOCATOR_FLAG_DEFAULT_POOLS_NOT_ZEROED);
    CHECK(calls[1].Flags == D3D12MA::ALLOCATOR_FLAG_NONE);
    for (const auto& call : calls) {
        CHECK(call.pAdapter == f.adapter);
        CHECK(call.pDevice == f.d3d_device);
    }
    CHECK(LogContains("retrying with ALLOCATOR_FLAG_NONE"));
    CHECK(MilestoneContains("retrying ALLOCATOR_FLAG_NONE"));
    allocator.Destroy();
    CHECK(f.adapter->Refs() == 1);
    CHECK(f.d3d_device->Refs() == 1);
}

void CreateFailsCleanlyWhenBothAttemptsFail() {
    Fixture f;
    D3D12MA::TestHooks::forced_create_hr = E_OUTOFMEMORY;
    Gr2Port::D3D12::Allocator allocator;
    CHECK(!allocator.Create(f.device));
    CHECK(D3D12MA::TestHooks::create_calls.size() == 2);
    CHECK(D3D12MA::TestHooks::create_calls[1].Flags == D3D12MA::ALLOCATOR_FLAG_NONE);
    CHECK(LogContains("D3D12MA allocator creation failed"));
    CHECK(f.adapter->Refs() == 1);
    CHECK(f.d3d_device->Refs() == 1);
}

// ---------------------------------------------------------------------------
// ResourcePtr: lifetime, move semantics, teardown order, and accounting
// ---------------------------------------------------------------------------

void CreatedBufferStaysAliveAndReleasesResourceBeforeAllocation() {
    Fixture f;
    Gr2Port::D3D12::Allocator allocator;
    CHECK(allocator.Create(f.device));

    FakeResource* observed = nullptr;
    {
        auto buffer = allocator.CreateBuffer(4096, D3D12_HEAP_TYPE_UPLOAD,
                                             D3D12_RESOURCE_FLAG_NONE,
                                             D3D12_RESOURCE_STATE_GENERIC_READ, L"vertex-arena");
        CHECK(buffer != nullptr);
        CHECK(buffer.Bytes() == 4096);
        CHECK(allocator.CommittedBytes() == 4096);
        CHECK(g_live_resources == 1);

        observed = static_cast<FakeResource*>(buffer.Get());
        // Two references after creation: one for ResourcePtr, one for Allocation.
        // The old SetResource(nullptr) bug left this at 0 (destroyed) here.
        CHECK(!observed->destroyed_);
        CHECK(observed->Refs() == 2);
        CHECK(observed->named_);
        CHECK(observed->name_ == L"vertex-arena");
        CHECK(observed->GetGPUVirtualAddress() != 0);
        void* mapped = nullptr;
        CHECK(SUCCEEDED(buffer->Map(0, nullptr, &mapped)) && mapped != nullptr);

        // Move construction and move assignment transfer sole ownership.
        Gr2Port::D3D12::ResourcePtr moved{std::move(buffer)};
        CHECK(buffer == nullptr);
        CHECK(moved.Get() == observed);
        CHECK(observed->Refs() == 2);

        auto second = allocator.CreateBuffer(2048, D3D12_HEAP_TYPE_DEFAULT,
                                             D3D12_RESOURCE_FLAG_NONE,
                                             D3D12_RESOURCE_STATE_COMMON);
        CHECK(allocator.CommittedBytes() == 4096 + 2048);
        second = std::move(moved);
        CHECK(g_live_resources == 1);
        CHECK(allocator.CommittedBytes() == 4096);

        // Explicit Reset releases the caller reference first; the allocation's
        // destruction then drops the final reference. No use-after-free, no leak.
        // (The move assignment above already retired `second`'s first allocation.)
        const int allocs_before_reset = D3D12MA::TestHooks::allocations_destroyed;
        const int resources_before_reset = g_resources_destroyed;
        g_events.clear();
        second.Reset();
        CHECK(second == nullptr);
        CHECK(g_resources_destroyed == resources_before_reset + 1);
        CHECK(D3D12MA::TestHooks::allocations_destroyed == allocs_before_reset + 1);
        CHECK(g_events == std::vector<std::string>{"resource_destroyed"});
        CHECK(allocator.CommittedBytes() == 0);
    }

    {
        auto scoped = allocator.CreateBuffer(1024, D3D12_HEAP_TYPE_DEFAULT,
                                             D3D12_RESOURCE_FLAG_NONE,
                                             D3D12_RESOURCE_STATE_COMMON);
        CHECK(allocator.CommittedBytes() == 1024);
    }
    CHECK(g_live_resources == 0);
    CHECK(allocator.CommittedBytes() == 0);
    allocator.Destroy();
}

// ---------------------------------------------------------------------------
// Budget ceiling, eviction callback, and device-lost reporting
// ---------------------------------------------------------------------------

void BudgetEnforcesHardCeilingAndEviction() {
    Fixture f;
    Gr2Port::D3D12::Allocator allocator;
    CHECK(allocator.Create(f.device));
    const u64 budget = allocator.BudgetBytes();
    CHECK(budget > 0);

    std::vector<Gr2Port::D3D12::ResourcePtr> evictable;
    allocator.SetEvictionCallback([&](u64 needed) {
        u64 freed = 0;
        while (!evictable.empty() && freed < needed) {
            freed += evictable.back().Bytes();
            evictable.pop_back();
        }
        return freed;
    });

    const u64 chunk = budget / 2;
    auto a = allocator.CreateBuffer(chunk, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_NONE,
                                    D3D12_RESOURCE_STATE_COMMON);
    evictable.push_back(std::move(a));
    // Resident allocation (not handed to the eviction callback) pushes past 100%
    // of the budget and forces the cached half out before D3D12 is called.
    auto resident = allocator.CreateBuffer(chunk + 4096, D3D12_HEAP_TYPE_DEFAULT,
                                           D3D12_RESOURCE_FLAG_NONE,
                                           D3D12_RESOURCE_STATE_COMMON);
    CHECK(resident != nullptr);
    CHECK(evictable.empty());
    CHECK(allocator.CommittedBytes() == chunk + 4096);
    CHECK(allocator.GetStats().evictions == 0); // CreateResource path reclaims directly
    CHECK(allocator.GetStats().refused == 0);

    // Fill the remaining budget with resident bytes, then ask for one more.
    const u64 remaining = budget - allocator.CommittedBytes();
    auto filler = allocator.CreateBuffer(remaining, D3D12_HEAP_TYPE_DEFAULT,
                                         D3D12_RESOURCE_FLAG_NONE,
                                         D3D12_RESOURCE_STATE_COMMON);
    CHECK(filler != nullptr);
    CHECK(allocator.CommittedBytes() == budget);

    // With no evictable bytes left, another byte must be refused before D3D12.
    auto overflow = allocator.CreateBuffer(1, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_NONE,
                                           D3D12_RESOURCE_STATE_COMMON);
    CHECK(overflow == nullptr);
    CHECK(allocator.GetStats().refused == 1);
    CHECK(g_live_resources == 2);

    resident.Reset();
    filler.Reset();
    // BeginFrame trims at 80% (WarnThreshold) down toward 75% of the budget.
    auto cached = allocator.CreateBuffer(static_cast<u64>(budget * 0.85),
                                         D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_NONE,
                                         D3D12_RESOURCE_STATE_COMMON);
    evictable.push_back(std::move(cached));
    allocator.BeginFrame(10);
    CHECK(evictable.empty());
    CHECK(allocator.GetStats().evictions == 1);
    CHECK(allocator.CommittedBytes() == 0);
    allocator.SetEvictionCallback(nullptr);
    allocator.Destroy();
}

void ProcessPressureReclaimsOnlyRetiredStaging() {
    Fixture f;
    Gr2Port::D3D12::Allocator allocator;
    CHECK(allocator.Create(f.device));
    const auto staging = [&] {
        return allocator.CreateBuffer(4096, D3D12_HEAP_TYPE_UPLOAD,
                                      D3D12_RESOURCE_FLAG_NONE,
                                      D3D12_RESOURCE_STATE_GENERIC_READ, nullptr, true);
    };
    auto retired = staging();
    auto pending = staging();
    auto pinned = allocator.CreateBuffer(4096, D3D12_HEAP_TYPE_UPLOAD,
                                         D3D12_RESOURCE_FLAG_NONE,
                                         D3D12_RESOURCE_STATE_GENERIC_READ);
    const auto bytes = retired.Bytes();
    const auto* identity = retired.Get();
    allocator.BeginFrame(3);
    allocator.ReturnStaging(retired, 3);
    CHECK(!retired);
    retired = staging();
    CHECK(retired.Get() == identity);
    allocator.ReturnStaging(retired, 3);
    allocator.ReturnStaging(pinned, 3);
    allocator.ReturnStaging(pending, 4);
    CHECK(pending && pinned);
    allocator.BeginFrame(UINT64_MAX, true);
    CHECK(allocator.GetStats().evicted_bytes == bytes);
    CHECK(g_live_resources == 2);
    allocator.ReturnStaging(pending, 4);
    CHECK(pending != nullptr); // removed-device sentinel is not GPU completion
    allocator.BeginFrame(4, true);
    allocator.ReturnStaging(pending, 4);
    CHECK(!pending); // pressure bypasses the cache after real completion
    CHECK(allocator.CommittedBytes() == pinned.Bytes());
    pinned.Reset();
    allocator.Destroy();
}

void DeviceLostOnCreateResourceRecordsBlackbox() {
    Fixture f;
    Gr2Port::D3D12::Allocator allocator;
    CHECK(allocator.Create(f.device));
    D3D12MA::TestHooks::forced_resource_hr = DXGI_ERROR_DEVICE_REMOVED;
    auto failed = allocator.CreateBuffer(4096, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_NONE,
                                         D3D12_RESOURCE_STATE_COMMON);
    CHECK(failed == nullptr);
    CHECK(g_device_removed_calls == 1);
    CHECK(allocator.CommittedBytes() == 0);
    CHECK(allocator.GetStats().refused == 1);
    allocator.Destroy();
}

} // namespace

// Test-side definitions of device.cpp / blackbox_log.cpp symbols referenced by
// allocator.cpp. Linking device.cpp itself would pull DXGI factory/debug APIs
// that do not exist on a Linux host.
namespace Gr2Port::D3D12 {
bool IsDeviceLost(HRESULT hr) {
    return hr == DXGI_ERROR_DEVICE_REMOVED || hr == DXGI_ERROR_DEVICE_RESET ||
           hr == DXGI_ERROR_DEVICE_HUNG;
}
std::string HresultToString(HRESULT hr) {
    switch (hr) {
    case S_OK:
        return "S_OK";
    case E_OUTOFMEMORY:
        return "E_OUTOFMEMORY (0x8007000E)";
    case E_INVALIDARG:
        return "E_INVALIDARG (0x80070057)";
    case DXGI_ERROR_DEVICE_REMOVED:
        return "DXGI_ERROR_DEVICE_REMOVED (0x887A0005)";
    default:
        return "HRESULT";
    }
}
} // namespace Gr2Port::D3D12

namespace Gr2Port::Blackbox {
void Milestone(const char* text) noexcept {
    if (text != nullptr) {
        g_milestones.emplace_back(text);
    }
}
} // namespace Gr2Port::Blackbox

void BlackboxRecordDeviceRemoved(ID3D12Device*) noexcept {
    ++g_device_removed_calls;
}

int main() {
    std::printf("D3D12 allocator self-test (GR2_XBOX_UWP=%s, budget=%llu MiB)\n",
                Core::Xbox::IsXboxUwpBuild() ? "on" : "off",
                static_cast<unsigned long long>(Core::Xbox::EffectiveD3d12HeapBudget() / 1_MB));
    V3ModelRejectsNullAdapterLikeUpstream();
    CreateSuppliesNonNullAdapterAndDevice();
    NullAdapterOrDeviceIsRefusedBeforeCallingD3D12ma();
    NotZeroedRejectionFallsBackToAllocatorFlagNone();
    CreateFailsCleanlyWhenBothAttemptsFail();
    CreatedBufferStaysAliveAndReleasesResourceBeforeAllocation();
    BudgetEnforcesHardCeilingAndEviction();
    ProcessPressureReclaimsOnlyRetiredStaging();
    DeviceLostOnCreateResourceRecordsBlackbox();
    CHECK(g_live_resources == 0);
    std::printf("D3D12 allocator self-test: %d checks, %d failure(s)\n", g_checks, g_failures);
    return g_failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
