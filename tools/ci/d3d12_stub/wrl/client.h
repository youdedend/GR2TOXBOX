#pragma once
#include <cstddef>
#include <utility>
#include "d3d12.h"
namespace Microsoft { namespace WRL {
// Minimal WRL ComPtr surface with real WRL's RAII lifetime: releases on
// destruction, non-copyable, movable. Earlier versions had no destructor, which
// leaked in any host test that actually linked and ran backend code.
template <typename T>
class ComPtr {
public:
    ComPtr() = default;
    ComPtr(std::nullptr_t) {}
    ~ComPtr() { Reset(); }
    ComPtr(const ComPtr&) = delete;
    ComPtr& operator=(const ComPtr&) = delete;
    ComPtr(ComPtr&& other) noexcept : ptr_(other.Detach()) {}
    ComPtr& operator=(ComPtr&& other) noexcept {
        if (this != &other) {
            Reset();
            ptr_ = other.Detach();
        }
        return *this;
    }
    T* operator->() const { return ptr_; }
    T* Get() const { return ptr_; }
    T** GetAddressOf() { return &ptr_; }
    void** GetAddressOfVoid() { return reinterpret_cast<void**>(&ptr_); }
    T** ReleaseAndGetAddressOf() { Reset(); return &ptr_; }
    explicit operator bool() const { return ptr_ != nullptr; }
    bool operator!=(std::nullptr_t) const { return ptr_ != nullptr; }
    bool operator==(std::nullptr_t) const { return ptr_ == nullptr; }
    template <typename U> HRESULT As(U** out) const {
        if (!ptr_) return -1;
        return ptr_->QueryInterface(GUID{}, reinterpret_cast<void**>(out));
    }
    template <typename U> HRESULT As(ComPtr<U>* out) const {
        if (!ptr_) return -1;
        return ptr_->QueryInterface(GUID{}, out->GetAddressOfVoid());
    }
    void Attach(T* p) { Reset(); ptr_ = p; }
    T* Detach() { T* p = ptr_; ptr_ = nullptr; return p; }
    void Reset() { T* p = ptr_; ptr_ = nullptr; if (p) p->Release(); }
private:
    T* ptr_ = nullptr;
};
}}
