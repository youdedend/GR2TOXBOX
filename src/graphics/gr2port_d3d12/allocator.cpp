// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#include <algorithm>

#include "common/logging/log.h"
#include "uwp/blackbox_log.h"
#include "graphics/gr2port_d3d12/allocator.h"

namespace Gr2Port::D3D12 {

bool Allocator::Create(Device& device) {
    // D3D12MA v3's CreateAllocator validates both pointers up front and returns
    // E_INVALIDARG when either is null (D3D12MemAlloc.cpp:9315). Refuse here
    // with a named reason rather than handing D3D12MA an invalid descriptor.
    if (device.device == nullptr || device.adapter == nullptr) {
        LOG_CRITICAL(Graphics,
                     "D3D12: D3D12MA allocator requires a non-null device and DXGI adapter "
                     "(device={}, adapter={})",
                     device.device != nullptr, device.adapter != nullptr);
        Blackbox::Milestone("D3D12MA allocator refused: null device or DXGI adapter");
        return false;
    }

    d3d12ma_.Reset();
    device_ = &device;
    budget_ = Core::Xbox::EffectiveD3d12HeapBudget();

    allocator_desc_ = {};
    allocator_desc_.pDevice = device.device.Get();
    // Hand D3D12MA the exact adapter the device was created from. This does NOT
    // enumerate adapters: D3D12MA only AddRefs it, reads GetDesc(), and queries
    // IDXGIAdapter3 for its own budget bookkeeping.
    allocator_desc_.pAdapter = device.adapter.Get();
    allocator_desc_.PreferredBlockSize = 64_MB;
    // No FrameInUseCount: this D3D12MA (v3) dropped it from ALLOCATOR_DESC. A
    // block is free once every fence value passed to AllocateMemory has been
    // reached, which this backend drives from its own timeline fence rather than
    // from a frame counter the allocator guesses at.
    //
    // The default pools are not zeroed: a zeroed pool would cost a full clear on
    // every 64 MiB block, and this backend writes every byte it reads. A driver
    // that rejects D3D12_HEAP_FLAG_CREATE_NOT_ZEROED falls back to zeroed pools
    // below rather than aborting guest startup.
    allocator_desc_.Flags = D3D12MA::ALLOCATOR_FLAG_DEFAULT_POOLS_NOT_ZEROED;

    D3D12MA::Allocator* created = nullptr;
    HRESULT hr = D3D12MA::CreateAllocator(&allocator_desc_, &created);
    if (FAILED(hr) || created == nullptr) {
        LOG_WARNING(Graphics,
                    "D3D12: D3D12MA creation with DEFAULT_POOLS_NOT_ZEROED failed ({}); "
                    "retrying with ALLOCATOR_FLAG_NONE",
                    HresultToString(hr));
        Blackbox::Milestone(
            "D3D12MA DEFAULT_POOLS_NOT_ZEROED failed; retrying ALLOCATOR_FLAG_NONE");
        if (created != nullptr) {
            created->Release();
            created = nullptr;
        }
        allocator_desc_.Flags = D3D12MA::ALLOCATOR_FLAG_NONE;
        hr = D3D12MA::CreateAllocator(&allocator_desc_, &created);
    }
    if (FAILED(hr) || created == nullptr) {
        if (created != nullptr) {
            created->Release();
        }
        if (IsDeviceLost(hr)) {
            BlackboxRecordDeviceRemoved(device.device.Get());
        }
        LOG_CRITICAL(Graphics, "D3D12: D3D12MA allocator creation failed: {}",
                     HresultToString(hr));
        Blackbox::Milestone("D3D12MA allocator creation failed after fallback");
        device_ = nullptr;
        return false;
    }
    d3d12ma_.Attach(created);
    SetEvictionCallback([this](u64 needed) { return ReclaimStaging(needed); });

    LOG_INFO(Graphics,
             "D3D12: allocator ready, budget {} MiB (trim at {}% and {}%, hard stop at 100%)",
             budget_ / 1_MB, static_cast<int>(WarnThreshold * 100),
             static_cast<int>(AggressiveThreshold * 100));
    return true;
}

void Allocator::Destroy() {
    staging_.clear();
    staging_bytes_ = 0;
    frame_ = 0;
    process_pressure_ = false;
    SetEvictionCallback(nullptr);
    d3d12ma_.Reset();
    committed_.store(0, std::memory_order_relaxed);
    device_ = nullptr;
}

void ResourcePtr::Reset() noexcept {
    staging_key_ = 0;
    if (resource_ != nullptr) {
        resource_.Reset();
    }
    if (allocation_ != nullptr) {
        // Clearing the allocation's reference at creation means this is the last
        // reference to the memory; releasing it returns the block to D3D12MA.
        allocation_->Release();
        allocation_ = nullptr;
    }
    if (committed_ != nullptr && bytes_ != 0) {
        committed_->fetch_sub(bytes_, std::memory_order_relaxed);
        committed_ = nullptr;
        bytes_ = 0;
    }
}

ResourcePtr Allocator::CreateResource(const D3D12_RESOURCE_DESC& desc,
                                      D3D12_HEAP_TYPE heap_type,
                                      D3D12_RESOURCE_STATES initial_state,
                                      const D3D12_CLEAR_VALUE* clear, bool dedicated) {
    if (!d3d12ma_ || device_ == nullptr || device_->device == nullptr) {
        return nullptr;
    }

    // Budget check before the allocation, not after: a failed D3D12
    // allocation inside an AppContainer leaves the device in a state where the
    // next commit also fails, so the refusal has to happen here.
    const D3D12_RESOURCE_ALLOCATION_INFO info =
        device_->device->GetResourceAllocationInfo(0, 1, &desc);
    const u64 size = info.SizeInBytes;
    if (size == UINT64_MAX) {
        LOG_CRITICAL(Graphics, "D3D12: resource allocation info is invalid for this descriptor");
        return nullptr;
    }

    const u64 used = committed_.load(std::memory_order_relaxed);
    if (budget_ != 0 && used + size > budget_) {
        // Try to make room before refusing.
        const u64 needed = used + size - budget_;
        u64 freed = 0;
        if (eviction_) {
            std::scoped_lock lock{mutex_};
            freed = eviction_(needed);
        }
        const u64 now = committed_.load(std::memory_order_relaxed);
        if (now + size > budget_) {
            refused_++;
            LOG_CRITICAL(Graphics,
                         "D3D12: refusing a {} KiB resource: the {} MiB heap budget is full "
                         "({} MiB committed, {} MiB reclaimed)",
                         size / 1_KB, budget_ / 1_MB, now / 1_MB, freed / 1_MB);
            return nullptr;
        }
    }

    D3D12MA::ALLOCATION_DESC alloc_desc{};
    // Let D3D12MA pick the heap: on Xbox the UMA heap is what a Default
    // resource must land in.
    alloc_desc.HeapType = heap_type;
    // Placed allocations can leave an empty pool block resident. Dedicated
    // staging allocations give memory back when their last reference goes away.
    if (dedicated) {
        alloc_desc.Flags = D3D12MA::ALLOCATION_FLAG_COMMITTED;
    }

    D3D12MA::Allocation* allocation = nullptr;
    ID3D12Resource* raw = nullptr;
    // D3D12MA v3's signature: the heap properties are implied by
    // alloc_desc.HeapType, and the resource is returned through the IID.
    //
    // Take our own reference through ppvResource. D3D12MA leaves the Allocation
    // holding the resource's initial reference (refcount 1) and QueryInterfaces
    // once more for ppvResource (refcount 2). Calling SetResource(nullptr)
    // without that second reference would drop refcount 1 -> 0 and destroy the
    // resource before returning it. ResourcePtr::Reset() then releases the two
    // references in D3D12MA's documented order: resource first, allocation last.
    const HRESULT hr = d3d12ma_->CreateResource(&alloc_desc, &desc, initial_state, clear,
                                                &allocation, IID_PPV_ARGS(&raw));
    if (FAILED(hr) || allocation == nullptr || raw == nullptr) {
        if (raw != nullptr) {
            raw->Release();
        }
        if (allocation != nullptr) {
            allocation->Release();
        }
        if (IsDeviceLost(hr)) {
            BlackboxRecordDeviceRemoved(device_->device.Get());
        }
        refused_++;
        LOG_CRITICAL(Graphics, "D3D12: CreateResource({} KiB) failed: {}", size / 1_KB,
                     HresultToString(hr));
        return nullptr;
    }

    ResourcePtr resource;
    resource.Adopt(raw, allocation, size, &committed_);
    committed_.fetch_add(size, std::memory_order_relaxed);
    return resource;
}

ResourcePtr Allocator::CreateBuffer(u64 size, D3D12_HEAP_TYPE heap_type,
                                               D3D12_RESOURCE_FLAGS flags,
                                               D3D12_RESOURCE_STATES initial_state,
                                               const wchar_t* name, bool evictable) {
    const bool cacheable = evictable && heap_type == D3D12_HEAP_TYPE_UPLOAD &&
                           flags == D3D12_RESOURCE_FLAG_NONE &&
                           initial_state == D3D12_RESOURCE_STATE_GENERIC_READ;
    if (cacheable && !UnderPressure()) {
        const auto it = std::find_if(staging_.begin(), staging_.end(), [size](const auto& entry) {
            return entry.staging_key_ == size;
        });
        if (it != staging_.end()) {
            auto resource = std::move(*it);
            staging_bytes_ -= resource.Bytes();
            staging_.erase(it);
            resource->SetName(name ? name : L"GR2 upload staging");
            return resource;
        }
    }
    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER;
    desc.Alignment = 0;
    desc.Width = size;
    desc.Height = 1;
    desc.DepthOrArraySize = 1;
    desc.MipLevels = 1;
    desc.Format = DXGI_FORMAT_UNKNOWN;
    desc.SampleDesc.Count = 1;
    desc.SampleDesc.Quality = 0;
    desc.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR;
    desc.Flags = flags;

    auto resource = CreateResource(desc, heap_type, initial_state, nullptr, cacheable);
    if (cacheable) {
        resource.staging_key_ = size;
    }
    if (resource && name != nullptr) {
        resource->SetName(name);
    }
    return resource;
}

void Allocator::ReturnStaging(ResourcePtr& resource, u64 last_use_fence) {
    if (!resource || !resource.staging_key_ || resource.committed_ != &committed_ ||
        !last_use_fence || last_use_fence == UINT64_MAX || last_use_fence > frame_) {
        return;
    }
    constexpr u64 max_cached_bytes = 32_MB;
    constexpr size_t max_cached_buffers = 32;
    if (UnderPressure() || resource.Bytes() > max_cached_bytes - staging_bytes_ ||
        staging_.size() >= max_cached_buffers) {
        resource.Reset();
        return;
    }
    staging_bytes_ += resource.Bytes();
    staging_.push_back(std::move(resource));
}

u64 Allocator::ReclaimStaging(u64 needed) {
    u64 freed = 0;
    while (!staging_.empty() && freed < needed) {
        const u64 bytes = staging_.back().Bytes();
        staging_.pop_back();
        staging_bytes_ -= bytes;
        freed += bytes;
    }
    return freed;
}

void Allocator::BeginFrame(u64 completed_frame, bool process_pressure) {
    frame_ = completed_frame == UINT64_MAX ? 0 : completed_frame;
    process_pressure_ = process_pressure;
    if (process_pressure_ && eviction_) {
        std::scoped_lock lock{mutex_};
        if (const u64 freed = eviction_(UINT64_MAX)) {
            evicted_bytes_ += freed;
            ++evictions_;
            LOG_INFO(Graphics, "D3D12: process pressure released {} KiB of cached staging", freed / 1_KB);
        }
        return;
    }
    const double utilisation = Utilisation();
    if (utilisation >= AggressiveThreshold) {
        LOG_DEBUG(Graphics, "D3D12: heap at {}% of budget, trimming aggressively",
                  static_cast<int>(utilisation * 100));
        TrimTo(0.70);
    } else if (utilisation >= WarnThreshold) {
        LOG_DEBUG(Graphics, "D3D12: heap at {}% of budget, trimming",
                  static_cast<int>(utilisation * 100));
        TrimTo(0.75);
    }
}

bool Allocator::TrimTo(double target_utilisation) {
    if (!eviction_ || budget_ == 0) {
        return false;
    }
    const u64 target = static_cast<u64>(static_cast<double>(budget_) * target_utilisation);
    const u64 used = committed_.load(std::memory_order_relaxed);
    if (used <= target) {
        return false;
    }

    const u64 needed = used - target;
    std::scoped_lock lock{mutex_};
    const u64 freed = eviction_(needed);
    evicted_bytes_ += freed;
    evictions_++;
    LOG_INFO(Graphics, "D3D12: trimmed {} MiB of evictable resources (target {}% of budget)",
             freed / 1_MB, static_cast<int>(target_utilisation * 100));
    return freed != 0;
}

Allocator::Stats Allocator::GetStats() const {
    return Stats{
        .committed = committed_.load(std::memory_order_relaxed),
        .budget = budget_,
        .evictions = evictions_,
        .evicted_bytes = evicted_bytes_,
        .refused = refused_,
    };
}

void Allocator::LogStats() const {
    const Stats stats = GetStats();
    LOG_INFO(Graphics, "D3D12 heap: {} MiB / {} MiB ({}%), {} evictions ({} MiB), {} refusals",
             stats.committed / 1_MB, stats.budget / 1_MB,
             stats.budget == 0 ? 0 : static_cast<int>(100 * stats.committed / stats.budget),
             stats.evictions, stats.evicted_bytes / 1_MB, stats.refused);
}

} // namespace Gr2Port::D3D12
