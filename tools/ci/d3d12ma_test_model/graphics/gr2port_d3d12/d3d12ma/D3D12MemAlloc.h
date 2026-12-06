// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Executable contract model of vendored D3D12MA v3, for the host allocator
// regression test ONLY (src/tests/d3d12_allocator_test.cpp).
//
// This header is NEVER on the production include path: gr2port_d3d12.cmake and
// local_precheck.sh's syntax check both compile allocator.cpp against the real
// src/graphics/gr2port_d3d12/d3d12ma/D3D12MemAlloc.h. D3D12MemAlloc.cpp itself
// needs the full Windows SDK, which a Linux host does not have; without an
// executable model the E_INVALIDARG-on-null-pAdapter and premature
// SetResource(nullptr) bugs could only be caught on an Xbox.
//
// Every behaviour below mirrors vendored D3D12MA v3 at the cited line:
//   * CreateAllocator validation:        D3D12MemAlloc.cpp:9313-9335
//   * AllocatorPimpl device/adapter ref: D3D12MemAlloc.cpp:6181-6182, 6306-6307
//   * CreateResource ppvResource QI:     D3D12MemAlloc.cpp:7392-7410, 8254-8262
//   * Allocation::SetResource:           D3D12MemAlloc.cpp:9429-9440
//   * Allocation::~Allocation release:   D3D12MemAlloc.cpp:9471
//   * SetResourcePointer (no AddRef):    D3D12MemAlloc.cpp:9574-9581
#pragma once

#include <cstdint>
#include <vector>

#include <d3d12.h>
#include <dxgi1_4.h>

namespace D3D12MA {

enum ALLOCATOR_FLAGS {
    ALLOCATOR_FLAG_NONE = 0,
    ALLOCATOR_FLAG_SINGLETHREADED = 0x1,
    ALLOCATOR_FLAG_ALWAYS_COMMITTED = 0x2,
    ALLOCATOR_FLAG_DEFAULT_POOLS_NOT_ZEROED = 0x4,
    ALLOCATOR_FLAG_MSAA_TEXTURES_ALWAYS_COMMITTED = 0x8,
    ALLOCATOR_FLAG_DONT_PREFER_SMALL_BUFFERS_COMMITTED = 0x10,
};

struct ALLOCATION_CALLBACKS {
    void* (*pAllocate)(std::size_t, std::size_t, void*) = nullptr;
    void (*pFree)(void*, void*) = nullptr;
    void* pPrivateData = nullptr;
};

struct ALLOCATOR_DESC {
    ALLOCATOR_FLAGS Flags;
    ID3D12Device* pDevice;
    UINT64 PreferredBlockSize;
    const ALLOCATION_CALLBACKS* pAllocationCallbacks;
    IDXGIAdapter* pAdapter;
};

enum ALLOCATION_FLAGS {
    ALLOCATION_FLAG_NONE = 0,
    ALLOCATION_FLAG_COMMITTED = 0x1,
    ALLOCATION_FLAG_WITHIN_BUDGET = 0x40,
};

struct ALLOCATION_DESC {
    ALLOCATION_FLAGS Flags;
    D3D12_HEAP_TYPE HeapType;
    D3D12_HEAP_FLAGS ExtraHeapFlags;
    void* Pool;
    void* pPrivateData;
};

/// Host-side observation and fault-injection hooks for the regression test.
struct TestHooks {
    /// Every desc pointer handed to CreateAllocator, copied at call time.
    inline static std::vector<ALLOCATOR_DESC> create_calls{};
    /// Fail when ALLOCATOR_FLAG_DEFAULT_POOLS_NOT_ZEROED is requested.
    inline static bool reject_not_zeroed = false;
    /// Fail every CreateAllocator call with this HRESULT.
    inline static HRESULT forced_create_hr = S_OK;
    /// Fail Allocator::CreateResource with this HRESULT.
    inline static HRESULT forced_resource_hr = S_OK;
    /// Supplies the initial-refcount-1 ID3D12Resource D3D12 would have created.
    inline static ID3D12Resource* (*make_resource)(const D3D12_RESOURCE_DESC&) = nullptr;
    /// Number of D3D12MA::Allocation objects destroyed.
    inline static int allocations_destroyed = 0;

    static void Reset() {
        create_calls.clear();
        reject_not_zeroed = false;
        forced_create_hr = S_OK;
        forced_resource_hr = S_OK;
        make_resource = nullptr;
        allocations_destroyed = 0;
    }
};

class Allocation {
public:
    explicit Allocation(ID3D12Resource* resource) : resource_(resource) {}

    /// Borrowed pointer; does not increment the reference count (D3D12MemAlloc.h:552).
    ID3D12Resource* GetResource() const {
        return resource_;
    }

    /// Exact v3 semantics (D3D12MemAlloc.cpp:9429-9440): releases the old
    /// reference first, then AddRefs the new one. Passing null when this
    /// allocation holds the only reference destroys the resource.
    void SetResource(ID3D12Resource* resource) {
        if (resource != resource_) {
            if (resource_) {
                resource_->Release();
            }
            resource_ = resource;
            if (resource_) {
                resource_->AddRef();
            }
        }
    }

    HRESULT QueryInterface(REFIID, void** out) {
        if (out == nullptr) {
            return E_POINTER;
        }
        AddRef();
        *out = this;
        return S_OK;
    }
    ULONG AddRef() {
        return ++ref_count_;
    }
    ULONG Release() {
        const ULONG remaining = --ref_count_;
        if (remaining == 0) {
            delete this;
        }
        return remaining;
    }

private:
    ~Allocation() {
        if (resource_) {
            resource_->Release();
            resource_ = nullptr;
        }
        ++TestHooks::allocations_destroyed;
    }

    ID3D12Resource* resource_ = nullptr;
    ULONG ref_count_ = 1;
};

class Allocator {
public:
    explicit Allocator(const ALLOCATOR_DESC& desc) : desc_(desc) {
        desc_.pDevice->AddRef();
        desc_.pAdapter->AddRef();
    }

    const ALLOCATOR_DESC& Desc() const {
        return desc_;
    }

    HRESULT CreateResource(const ALLOCATION_DESC* alloc_desc,
                           const D3D12_RESOURCE_DESC* resource_desc,
                           D3D12_RESOURCE_STATES, const D3D12_CLEAR_VALUE*,
                           Allocation** out_allocation, REFIID riid_resource,
                           void** out_resource) {
        if (alloc_desc == nullptr || resource_desc == nullptr || out_allocation == nullptr) {
            return E_INVALIDARG;
        }
        *out_allocation = nullptr;
        if (out_resource != nullptr) {
            *out_resource = nullptr;
        }
        if (FAILED(TestHooks::forced_resource_hr)) {
            return TestHooks::forced_resource_hr;
        }
        if (TestHooks::make_resource == nullptr) {
            return E_FAIL;
        }

        // D3D12 returns the new resource with refcount 1 (D3D12MemAlloc.cpp:7380).
        ID3D12Resource* res = TestHooks::make_resource(*resource_desc);
        if (res == nullptr) {
            return E_OUTOFMEMORY;
        }
        // Optional caller reference via QueryInterface -> refcount 2 (line 7394).
        if (out_resource != nullptr) {
            const HRESULT hr = res->QueryInterface(riid_resource, out_resource);
            if (FAILED(hr)) {
                res->Release();
                return hr;
            }
        }
        // SetResourcePointer transfers the initial reference without AddRef.
        *out_allocation = new Allocation(res);
        return S_OK;
    }

    HRESULT QueryInterface(REFIID, void** out) {
        if (out == nullptr) {
            return E_POINTER;
        }
        AddRef();
        *out = this;
        return S_OK;
    }
    ULONG AddRef() {
        return ++ref_count_;
    }
    ULONG Release() {
        const ULONG remaining = --ref_count_;
        if (remaining == 0) {
            delete this;
        }
        return remaining;
    }

private:
    ~Allocator() {
        desc_.pDevice->Release();
        desc_.pAdapter->Release();
    }

    ALLOCATOR_DESC desc_{};
    ULONG ref_count_ = 1;
};

inline HRESULT CreateAllocator(const ALLOCATOR_DESC* desc, Allocator** out_allocator) {
    TestHooks::create_calls.push_back(desc != nullptr ? *desc : ALLOCATOR_DESC{});
    if (out_allocator != nullptr) {
        *out_allocator = nullptr;
    }
    // Exact v3 argument gate (D3D12MemAlloc.cpp:9315-9320).
    if (desc == nullptr || out_allocator == nullptr || desc->pDevice == nullptr ||
        desc->pAdapter == nullptr ||
        !(desc->PreferredBlockSize == 0 ||
          (desc->PreferredBlockSize >= 16 && desc->PreferredBlockSize < 0x10000000000ull))) {
        return E_INVALIDARG;
    }
    if (TestHooks::reject_not_zeroed &&
        (desc->Flags & ALLOCATOR_FLAG_DEFAULT_POOLS_NOT_ZEROED) != 0) {
        return E_INVALIDARG;
    }
    if (FAILED(TestHooks::forced_create_hr)) {
        return TestHooks::forced_create_hr;
    }
    *out_allocator = new Allocator(*desc);
    return S_OK;
}

} // namespace D3D12MA
