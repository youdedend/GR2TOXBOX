// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include "windows.ui.core.h"
#include <cstddef>
#include <cstdint>
using ULONG = std::uint32_t;
using DWORD = std::uint32_t;
using WORD = std::uint16_t;
using DWORD64 = std::uint64_t;
using ULONGLONG = std::uint64_t;
using HANDLE = void*;
using PVOID = void*;
using LONG = std::int32_t;
using BOOL = int;
#ifndef FALSE
// The memory macros winnt.h defines. They are three-argument macros, so a
// *function* named FillMemory is a macro-invocation error on MSVC and compiles
// fine here unless the stub declares them too. That gap cost a full Windows CI
// round-trip on a file that was already "clean" on Linux, so the stubs now
// reproduce them and the Linux check catches the class.
#define FillMemory(dst,len,fill) ((void)0)
#define ZeroMemory(dst,len) ((void)0)
#define CopyMemory(dst,src,len) ((void)0)
#define MoveMemory(dst,src,len) ((void)0)
#define FALSE 0
#endif
#ifndef TRUE
#define TRUE 1
#endif
#define CALLBACK
#define INVALID_HANDLE_VALUE reinterpret_cast<HANDLE>(static_cast<std::intptr_t>(-1))
constexpr DWORD FILE_APPEND_DATA=4, FILE_SHARE_READ=1, FILE_SHARE_WRITE=2, FILE_SHARE_DELETE=4,
 GENERIC_READ=0x80000000, GENERIC_WRITE=0x40000000,
 FILE_FLAG_WRITE_THROUGH=0x80000000, FILE_FLAG_SEQUENTIAL_SCAN=0x08000000,
 CREATE_ALWAYS=2, OPEN_EXISTING=3, OPEN_ALWAYS=4,
 FILE_BEGIN=0, FILE_CURRENT=1, FILE_END=2,
 ERROR_FILE_NOT_FOUND=2, ERROR_PATH_NOT_FOUND=3, ERROR_ALREADY_EXISTS=183,
 ERROR_ACCESS_DENIED=5, ERROR_SHARING_VIOLATION=32,
 MOVEFILE_REPLACE_EXISTING=1, MOVEFILE_WRITE_THROUGH=8,
 FILE_ATTRIBUTE_DIRECTORY=16, FILE_ATTRIBUTE_NORMAL=128, FILE_ATTRIBUTE_TEMPORARY=256;
constexpr DWORD EXCEPTION_ACCESS_VIOLATION=0xc0000005, EXCEPTION_IN_PAGE_ERROR=0xc0000006,
 EXCEPTION_ILLEGAL_INSTRUCTION=0xc000001d, EXCEPTION_STACK_OVERFLOW=0xc00000fd,
 EXCEPTION_INT_DIVIDE_BY_ZERO=0xc0000094;
constexpr LONG EXCEPTION_CONTINUE_SEARCH=0;
constexpr DWORD UNW_FLAG_NHANDLER=0, CP_UTF8=65001;
struct IMAGE_DOS_HEADER { std::int32_t e_lfanew; };
struct IMAGE_NT_HEADERS64 { struct { DWORD SizeOfImage; } OptionalHeader; };
#if !defined(GR2_XBOX_UWP)
BOOL SetThreadStackGuarantee(ULONG*);
#endif
struct CREATEFILE2_EXTENDED_PARAMETERS {
 DWORD dwSize, dwFileAttributes, dwFileFlags, dwSecurityQosFlags;
 void* lpSecurityAttributes; HANDLE hTemplateFile;
};
struct CONTEXT {
 DWORD64 Rax,Rbx,Rcx,Rdx,Rsi,Rdi,Rbp,Rsp,R8,R9,R10,R11,R12,R13,R14,R15,Rip;
 DWORD EFlags; unsigned short SegCs,SegSs,SegDs,SegEs,SegFs,SegGs;
};
struct EXCEPTION_RECORD {
 DWORD ExceptionCode, ExceptionFlags; EXCEPTION_RECORD* ExceptionRecord;
 void* ExceptionAddress; DWORD NumberParameters; std::uintptr_t ExceptionInformation[15];
};
struct EXCEPTION_POINTERS { EXCEPTION_RECORD* ExceptionRecord; CONTEXT* ContextRecord; };
struct RUNTIME_FUNCTION {};
struct FILETIME { DWORD dwLowDateTime, dwHighDateTime; };
union LARGE_INTEGER {
 struct { DWORD LowPart; LONG HighPart; };
 std::int64_t QuadPart;
};
struct WIN32_FILE_ATTRIBUTE_DATA {
 DWORD dwFileAttributes;
 FILETIME ftCreationTime, ftLastAccessTime, ftLastWriteTime;
 DWORD nFileSizeHigh, nFileSizeLow;
};
struct WIN32_FIND_DATAW {
 DWORD dwFileAttributes;
 FILETIME ftCreationTime, ftLastAccessTime, ftLastWriteTime;
 DWORD nFileSizeHigh, nFileSizeLow, dwReserved0, dwReserved1;
 wchar_t cFileName[260];
 wchar_t cAlternateFileName[14];
};
enum GET_FILEEX_INFO_LEVELS { GetFileExInfoStandard };
enum FINDEX_INFO_LEVELS { FindExInfoStandard, FindExInfoBasic };
enum FINDEX_SEARCH_OPS { FindExSearchNameMatch };
BOOL WriteFile(HANDLE,const void*,DWORD,DWORD*,void*);
BOOL ReadFile(HANDLE,void*,DWORD,DWORD*,void*);
BOOL FlushFileBuffers(HANDLE);
BOOL GetFileSizeEx(HANDLE,LARGE_INTEGER*);
// The atomic save's replace step. FromApp has no MoveFileEx, and the base call is in
// the app partition; the CI import audit is what proves it on the real binary.
BOOL MoveFileExW(const wchar_t*,const wchar_t*,DWORD);
void Sleep(DWORD);
BOOL CloseHandle(HANDLE);
BOOL SetFilePointerEx(HANDLE,LARGE_INTEGER,LARGE_INTEGER*,DWORD);
// GetDiskFreeSpaceExW is a kernel32 import UWP keeps, unlike its sibling
// GetDiskFreeSpaceW. The USB browser reads each mounted volume's free space for
// its per-drive readout, so the precheck needs the declaration to compile against
// -- without it the call only fails on the Windows runner.
union ULARGE_INTEGER {
 struct { DWORD LowPart; DWORD HighPart; };
 std::uint64_t QuadPart;
};
BOOL GetDiskFreeSpaceExW(const wchar_t*,ULARGE_INTEGER*,ULARGE_INTEGER*,ULARGE_INTEGER*);
BOOL FindNextFileW(HANDLE,WIN32_FIND_DATAW*);
BOOL FindClose(HANDLE);
DWORD GetLastError();
DWORD GetCurrentThreadId();
ULONGLONG GetTickCount64();
DWORD GetEnvironmentVariableW(const wchar_t*,wchar_t*,DWORD);
#if !defined(GR2_XBOX_UWP)
PVOID AddVectoredExceptionHandler(unsigned long, LONG(CALLBACK*)(EXCEPTION_POINTERS*));
#endif
// GetProcessHeap/HeapCompact are the 5,120 MiB relief path in
// uwp/xbox_session.cpp: once the console is critically short of memory the
// session compacts the process heap rather than growing a new GPU heap. Both are
// plain kernel32 imports the console keeps, but neither is in the stub set that
// the precheck's GR2_XBOX_UWP compile sees, so their absence showed up as
// "'::HeapCompact' has not been declared" rather than as a real portability bug.
HANDLE GetProcessHeap();
std::size_t HeapCompact(HANDLE,DWORD);
RUNTIME_FUNCTION* RtlLookupFunctionEntry(DWORD64,DWORD64*,void*);
void* RtlVirtualUnwind(DWORD,DWORD64,DWORD64,RUNTIME_FUNCTION*,CONTEXT*,void**,DWORD64*,void*);
int WideCharToMultiByte(unsigned,DWORD,const wchar_t*,int,char*,int,const char*,BOOL*);
