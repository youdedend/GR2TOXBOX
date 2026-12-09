// SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <atomic>
#include <cstddef>
#include <functional>
#include <mutex>
#include <unordered_map>
#include <unordered_set>
#include <vector>
#include <utility>

#include "core/uwp_memory.h"
#include "graphics/gr2port_d3d12/d3d12ma/D3D12MemAlloc.h"
#include "graphics/gr2port_d3d12/device.h"

namespace Gr2Port::D3D12 {

/// Resource allocation with the console memory budget enforced.
///
/// D3D12MA handles placement and defragmentation; this class owns the *policy*:
///
///   * a hard ceiling of `Core::Xbox::EffectiveD3d12HeapBudget()` (1,200 MiB on
///     Xbox, 6 GiB on desktop), so the D3D12 heap can never grow into the guest
///     memory the emulator needs for the game itself;
///   * reclamation of retired staging at 80% of the budget (a warning and
///     a proactive trim) and at 90% (aggressive trim, dropping every cache entry
///     the renderer can rebuild);
///   * a hard refusal at 100%, because over-committing inside a 5,120 MiB
///     AppContainer pool fails the allocation with `E_OUTOFMEMORY` and takes the
///     whole frame with it.
///
/// The eviction policy is what makes the 3,200 MiB guest + 1,200 MiB heap split
/// workable: Gravity Rush 2's texture cache wants far more than 1,200 MiB at 4K,
/// so the cache has to be a soft cache, not a hard one.
///
/// ### Ownership
///
/// D3D12MA ties the memory to the `D3D12MA::Allocation`, which itself holds the
/// resource's initial reference: `Allocation::GetResource()` is a *borrowed*
/// pointer, releasing the resource alone leaks every byte, and calling
/// `Allocation::SetResource(nullptr)` without holding another reference destroys
/// the resource on the spot.
///
/// `Allocator::CreateResource` therefore requests `ppvResource` from D3D12MA,
/// which `QueryInterface`s a second reference for the caller (refcount 2: one
/// owned by `ResourcePtr`, one owned by the `Allocation`). `ResourcePtr::Reset`
/// releases them in D3D12MA's documented order — the resource first, then the
/// allocation that owns the heap block a placed resource lives in. Nothing leaks
/// and nothing dangles.
///
/// ### Eviction contract
///
/// Only explicitly returned, fence-retired staging buffers enter the cache.
/// Checked-out resources, descriptor-backed active textures and arenas are never
/// invalidated by the allocator.
///
/// ### The type handed out
///
/// `ResourcePtr` is the only thing `Allocator` returns. It owns the resource *and*
/// the D3D12MA allocation behind it, because releasing the resource alone does not
/// return the memory (see Ownership above). It is a small explicit type rather than
/// a `ComPtr` with a custom deleter for two reasons: WRL's `ComPtr` has no
/// two-argument `Attach` in every SDK, and spelling the ownership out here is what
/// makes it reviewable.
///
/// Move-only: two handles to one allocator allocation would double-release it.
class ResourcePtr {
public:
    ResourcePtr() = default;
    /// Lets a creation path say `return nullptr` and still produce an empty
    /// handle, which reads better than `return {}` at four call sites.
    ResourcePtr(std::nullptr_t) noexcept {}
    ~ResourcePtr() {
        Reset();
    }

    ResourcePtr(const ResourcePtr&) = delete;
    ResourcePtr& operator=(const ResourcePtr&) = delete;

    ResourcePtr(ResourcePtr&& other) noexcept {
        MoveFrom(other);
    }
    ResourcePtr& operator=(ResourcePtr&& other) noexcept {
        if (this != &other) {
            Reset();
            MoveFrom(other);
        }
        return *this;
    }

    /// Takes ownership of `resource`'s existing reference and of `allocation`.
    /// `bytes` is returned to `*committed` when the last handle goes away.
    void Adopt(ID3D12Resource* resource, D3D12MA::Allocation* allocation, u64 bytes,
               std::atomic<u64>* committed) noexcept {
        Reset();
        resource_.Attach(resource);
        allocation_ = allocation;
        bytes_ = bytes;
        committed_ = committed;
    }

    /// Releases the resource, then the allocation, and decrements the committed
    /// counter. The order matters: a placed resource must release its reference
    /// before the allocation whose heap block it occupies is freed.
    void Reset() noexcept;

    [[nodiscard]] ID3D12Resource* Get() const noexcept {
        return resource_.Get();
    }
    ID3D12Resource* operator->() const noexcept {
        return resource_.Get();
    }
    ID3D12Resource** GetAddressOf() noexcept {
        return resource_.GetAddressOf();
    }
    [[nodiscard]] explicit operator bool() const noexcept {
        return resource_ != nullptr;
    }
    /// Comparisons against nullptr, so a caller can write the emptiness test the
    /// way it reads at the call site.
    friend bool operator==(const ResourcePtr& ptr, std::nullptr_t) noexcept {
        return ptr.resource_ == nullptr;
    }
    friend bool operator!=(const ResourcePtr& ptr, std::nullptr_t) noexcept {
        return ptr.resource_ != nullptr;
    }

    /// The bytes this resource holds, for the allocator's statistics.
    [[nodiscard]] u64 Bytes() const noexcept {
        return bytes_;
    }

private:
    void MoveFrom(ResourcePtr& other) noexcept {
        resource_.Attach(other.resource_.Detach());
        allocation_ = other.allocation_;
        bytes_ = other.bytes_;
        staging_key_ = std::exchange(other.staging_key_, 0);
        committed_ = other.committed_;
        other.allocation_ = nullptr;
        other.bytes_ = 0;
        other.committed_ = nullptr;
    }

    friend class Allocator;
    u64 staging_key_ = 0;
    ComPtr<ID3D12Resource> resource_;
    D3D12MA::Allocation* allocation_ = nullptr;
    u64 bytes_ = 0;
    std::atomic<u64>* committed_ = nullptr;
};

class Allocator {
public:
    /// Called when the budget passes a trim threshold. The renderer registers
    /// this and drops cache entries until its own accounting falls back under
    /// the target. Returns how many bytes were released.
    using EvictionCallback = std::function<u64(u64 bytes_needed)>;

    static constexpr double WarnThreshold = 0.80;
    static constexpr double AggressiveThreshold = 0.90;

    bool Create(Device& device);
    void Destroy();

    /// Creates a committed resource inside the budget. `kind` is the D3D12MA
    /// heap class: Default (GPU-only), Upload (CPU-write), Readback.
    ResourcePtr CreateResource(const D3D12_RESOURCE_DESC& desc, D3D12_HEAP_TYPE heap_type,
                               D3D12_RESOURCE_STATES initial_state,
                               const D3D12_CLEAR_VALUE* clear = nullptr,
                               bool dedicated = false);

    /// A committed buffer with a known size, the common case for the arenas and
    /// for upload staging.
    ResourcePtr CreateBuffer(u64 size, D3D12_HEAP_TYPE heap_type, D3D12_RESOURCE_FLAGS flags,
                             D3D12_RESOURCE_STATES initial_state, const wchar_t* name = nullptr,
                             bool evictable = false);

    /// Overrides the default retired-staging trimmer. Do not allocate from the
    /// callback; it runs synchronously inside the budget check.
    void SetEvictionCallback(EvictionCallback callback) {
        eviction_ = std::move(callback);
    }

    /// Checks the budget and trims if a threshold was crossed. Called once per
    /// frame, before the frame graph allocates.
    void BeginFrame(u64 completed_frame, bool process_pressure = false);

    // Only for unmapped staging whose descriptors have been recycled. In-flight
    // returns leave ownership with the caller. Renderer-thread only.
    void ReturnStaging(ResourcePtr& resource, u64 last_use_fence);
    [[nodiscard]] bool UnderPressure() const {
        return process_pressure_ || Utilisation() >= WarnThreshold;
    }

    /// Total bytes this allocator has committed to D3D12 heaps.
    [[nodiscard]] u64 CommittedBytes() const {
        return committed_.load(std::memory_order_relaxed);
    }
    [[nodiscard]] u64 BudgetBytes() const {
        return budget_;
    }
    [[nodiscard]] double Utilisation() const {
        const u64 budget = budget_;
        return budget == 0 ? 0.0 : static_cast<double>(CommittedBytes()) / static_cast<double>(budget);
    }

    /// Per-frame statistics for the debug overlay and the log.
    struct Stats {
        u64 committed;
        u64 budget;
        u64 evictions;
        u64 evicted_bytes;
        u64 refused;
    };
    [[nodiscard]] Stats GetStats() const;
    void LogStats() const;

private:
    bool TrimTo(double target_utilisation);
    u64 ReclaimStaging(u64 needed);

    ComPtr<D3D12MA::Allocator> d3d12ma_;
    D3D12MA::ALLOCATOR_DESC allocator_desc_{};
    Device* device_ = nullptr;
    u64 budget_ = 0;
    std::atomic<u64> committed_{0};
    mutable std::mutex mutex_;
    EvictionCallback eviction_;
    u64 evictions_ = 0;
    u64 evicted_bytes_ = 0;
    u64 refused_ = 0;
    u64 frame_ = 0;
    bool process_pressure_ = false;
    std::vector<ResourcePtr> staging_;
    u64 staging_bytes_ = 0;
};

} // namespace Gr2Port::D3D12
