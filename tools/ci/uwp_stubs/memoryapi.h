// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include "windows.h"
constexpr DWORD MEM_COMMIT=0x1000, MEM_RESERVE=0x2000, MEM_DECOMMIT=0x4000, MEM_RELEASE=0x8000,
 MEM_RESERVE_PLACEHOLDER=0x40000, PAGE_NOACCESS=1, PAGE_READONLY=2, PAGE_READWRITE=4,
 PAGE_EXECUTE=0x10, PAGE_EXECUTE_READ=0x20;
struct MEM_EXTENDED_PARAMETER;
HANDLE GetCurrentProcess();
void* VirtualAllocFromApp(void*, std::size_t, ULONG, ULONG);
BOOL VirtualProtectFromApp(void*, std::size_t, ULONG, DWORD*);
BOOL VirtualFree(void*, std::size_t, DWORD);
void* VirtualAlloc2FromApp(HANDLE, void*, std::size_t, DWORD, DWORD, MEM_EXTENDED_PARAMETER*, unsigned long);
