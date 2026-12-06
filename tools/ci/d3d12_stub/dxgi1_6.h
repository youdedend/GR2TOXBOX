#pragma once
#include "dxgi1_5.h"
struct IDXGIFactory6 : IDXGIObject {};
struct IDXGIAdapter4 : IDXGIAdapter3 {};
struct IDXGISwapChain4 : IDXGIObject {virtual HRESULT GetBuffer(UINT,const GUID&,void**)=0;virtual UINT GetCurrentBackBufferIndex()=0;};
