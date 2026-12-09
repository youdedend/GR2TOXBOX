# SPDX-FileCopyrightText: Copyright 2024-2026 shadPS4 Emulator Project
# SPDX-FileCopyrightText: Copyright 2026 GR2port
# SPDX-License-Identifier: GPL-2.0-or-later

# Version 3.24 needed for FetchContent OVERRIDE_FIND_PACKAGE
cmake_minimum_required(VERSION 3.24)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED True)

if(APPLE)
    list(APPEND ADDITIONAL_LANGUAGES OBJC)
    # Minimum OS version for KosmicKrisp
    set(CMAKE_OSX_DEPLOYMENT_TARGET 26.0 CACHE STRING "")
endif()

if (NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

project(GR2port CXX C ASM ${ADDITIONAL_LANGUAGES})

include(FetchContent)

# Forcing PIE makes sure that the base address is high enough so that it doesn't clash with the PS4 memory.
if(UNIX AND NOT APPLE)
    set(CMAKE_POSITION_INDEPENDENT_CODE TRUE)

    # check PIE support at link time
    include(CheckPIESupported)
    check_pie_supported(OUTPUT_VARIABLE pie_check LANGUAGES C CXX)
    if(NOT CMAKE_C_LINK_PIE_SUPPORTED OR NOT CMAKE_CXX_LINK_PIE_SUPPORTED)
        message(WARNING "PIE is not supported at link time: ${pie_check}")
    endif()
endif()

include(CMakeDependentOption)
cmake_dependent_option(ENABLE_SYSTEM_VULKAN "Enable the system Vulkan driver" OFF APPLE OFF)

option(ENABLE_UPDATER "Enables the options to updater" ON)
option(ENABLE_TESTS "Build unit tests (requires GTest)" OFF)
option(ENABLE_SYSTEM_LIBRARIES "Enable building against system libraries" OFF)

# ---------------------------------------------------------------------------
# GR2toXBOX: renderer backend and console target
# ---------------------------------------------------------------------------
# GR2_RENDERER selects the graphics backend. VULKAN is upstream's renderer and
# stays the default so a plain configure keeps working. D3D12 is the Xbox
# backend (and a Windows desktop backend for testing it).
set(GR2_RENDERER "VULKAN" CACHE STRING "Renderer backend: VULKAN or D3D12")
set_property(CACHE GR2_RENDERER PROPERTY STRINGS VULKAN D3D12)

# GR2_XBOX_UWP builds the Xbox Series X|S Retail Dev Mode package. It implies
# D3D12 (Xbox has no Vulkan driver), the WindowsStore system name, and the strict
# W^X / 5,120 MiB memory rules in src/core/uwp_*.cpp.
option(GR2_XBOX_UWP "Build the Xbox Series X|S UWP package" OFF)
set(GR2_XBOX_GUEST_MEMORY_CEILING_MIB "5056" CACHE STRING
    "Xbox UWP guest-memory virtual ceiling in MiB (demand-committed via VEH under the 5120 MiB pool)")
if (NOT GR2_XBOX_GUEST_MEMORY_CEILING_MIB MATCHES "^[0-9]+$"
        OR GR2_XBOX_GUEST_MEMORY_CEILING_MIB LESS 640
        OR GR2_XBOX_GUEST_MEMORY_CEILING_MIB GREATER_EQUAL 5120)
    message(FATAL_ERROR "GR2_XBOX_GUEST_MEMORY_CEILING_MIB must be an integer from 640 through 5119 MiB")
endif()

# LibreSSL picks the architecture whose crypto_arch.h goes on the include path
# from CMAKE_SYSTEM_PROCESSOR. CMake does not set that variable when the target
# system is named by -DCMAKE_SYSTEM_NAME=WindowsStore instead of by a toolchain
# file, so LibreSSL takes its unknown-architecture branch: assembly off, and
# arch/amd64 never added to the include path. Every crypto object then dies on
# `#include "crypto_arch.h"`, a header that only exists inside the per-
# architecture directories. Naming the architecture here keeps that guess out of
# the build. Placed before the GR2_XBOX_UWP checks so it is in scope for them.
#
# Matched rather than merely empty-checked: any value LibreSSL does not recognise
# (it wants x86_64/x64/amd64/AMD64) takes the same branch as no value at all.
if (CMAKE_SYSTEM_NAME STREQUAL "WindowsStore"
        AND NOT CMAKE_SYSTEM_PROCESSOR MATCHES "(x86_64|x64|amd64|AMD64)")
    # A plain set, not set(... CACHE ... FORCE). project() leaves
    # CMAKE_SYSTEM_PROCESSOR as a *normal* variable, and a normal variable
    # shadows the cache entry of the same name -- so the FORCE version wrote a
    # cache value that nothing in this scope ever read, LibreSSL still saw the
    # empty string, and the run meant to prove the fix failed exactly as before.
    # A normal set propagates into every add_subdirectory below, which is where
    # LibreSSL is configured.
    set(CMAKE_SYSTEM_PROCESSOR "AMD64")
    message(STATUS "GR2toXBOX: CMAKE_SYSTEM_PROCESSOR is AMD64 (required by LibreSSL's arch include)")
endif()

if (GR2_XBOX_UWP)
    if (NOT GR2_RENDERER STREQUAL "D3D12")
        message(FATAL_ERROR
            "GR2_XBOX_UWP requires GR2_RENDERER=D3D12: Xbox Series X|S has no "
            "Vulkan driver, so a UWP package built with the Vulkan renderer "
            "could not present a single frame.")
    endif()
    if (NOT CMAKE_SYSTEM_NAME STREQUAL "WindowsStore")
        message(FATAL_ERROR
            "GR2_XBOX_UWP requires -DCMAKE_SYSTEM_NAME=WindowsStore: the Xbox "
            "package must link the onecore UWP surface (WindowsApp.lib), not "
            "the desktop Win32 import libraries.")
    endif()
    # MINIMP3_NO_STDIO drops minimp3's file loader, which opens the file with
    # CreateFileA and maps it through GetFileSize -- desktop-only calls, and the
    # packaged build rejects them. Its in-memory decoder, mp3dec_load_buf, stays,
    # and music_player_service.cpp calls that directly on this build. trophy_ui
    # already decoded from memory, so nothing else is affected.
    add_compile_definitions(GR2_XBOX_UWP=1 WINAPI_FAMILY=WINAPI_FAMILY_APP
                            GR2_XBOX_GUEST_MEMORY_CEILING_MIB=${GR2_XBOX_GUEST_MEMORY_CEILING_MIB}
                            MINIMP3_NO_STDIO=1)

    # Link the static CRT.
    #
    # With the dynamic CRT (the default) the package depends on the Microsoft
    # Visual C++ Runtime framework package, which has to be declared as a
    # <PackageDependency> on Microsoft.VCLibs.x64.14.00 AND installed on the
    # console before the title will start. The framework appx can be redistributed,
    # but sideloading then becomes two installs in the right order with a failure
    # mode that reads as a broken build: the package installs, the icon appears, and
    # launching it dies before main() with 0xc0000135 (DLL not found).
    #
    # /MT removes the dependency outright. The cost is a larger executable and no
    # shared patching of the CRT, neither of which matters for a single
    # self-contained title -- and self-contained is exactly what a sideloaded
    # package should be.
    #
    # Set as a normal variable before add_subdirectory(externals): the policy has
    # to be NEW for CMAKE_MSVC_RUNTIME_LIBRARY to mean anything, and it must be in
    # scope for every target under it, not just gr2port.
    if (POLICY CMP0091)
        cmake_policy(SET CMP0091 NEW)
    endif()
    # Ninja's MSVC platform defaults can retain desktop umbrella libraries even
    # with CMAKE_SYSTEM_NAME=WindowsStore. Every UWP target gets only the public
    # Store umbrella; do not let user32/oleaut32 win symbol resolution first.
    set(CMAKE_C_STANDARD_LIBRARIES "WindowsApp.lib")
    set(CMAKE_CXX_STANDARD_LIBRARIES "WindowsApp.lib")
    set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
    message(STATUS "GR2toXBOX: static CRT (/MT) -- the package has no VCLibs dependency")

    # The SDL3 shim. SDL 3 removed WinRT/UWP support during development and its
    # own header carries an #error saying so, while this project's entire
    # frontend is SDL. src/uwp/sdl3_shim/ replaces two things: the platform
    # definition header that holds the #error, and the library behind the
    # functions (CoreWindow, Windows.Gaming.Input and XAudio2 instead of
    # SDL's Win32 backends). Every other SDL header is the real one, so no type
    # or signature can drift.
    #
    # The include directory is added before the real SDL headers so the one
    # replaced header wins; CMake's include order is directory order, and this
    # block runs before externals/ is added.
    include_directories(BEFORE ${CMAKE_CURRENT_SOURCE_DIR}/src/uwp/sdl3_shim)
    message(STATUS "GR2toXBOX: SDL3 shim replaces SDL's UWP-incompatible platform layer")
    message(STATUS "GR2toXBOX: Xbox Series X|S UWP build (Direct3D 12, strict W^X, 5120 MiB pool)")
elseif (GR2_RENDERER STREQUAL "D3D12")
    message(STATUS "GR2toXBOX: Windows desktop Direct3D 12 build")
else()
    message(STATUS "GR2toXBOX: upstream Vulkan renderer")
endif()

# First, determine whether to use CMAKE_OSX_ARCHITECTURES or CMAKE_SYSTEM_PROCESSOR.
if (APPLE AND CMAKE_OSX_ARCHITECTURES)
    set(BASE_ARCHITECTURE "${CMAKE_OSX_ARCHITECTURES}")
elseif (CMAKE_SYSTEM_PROCESSOR)
    set(BASE_ARCHITECTURE "${CMAKE_SYSTEM_PROCESSOR}")
else()
    set(BASE_ARCHITECTURE "${CMAKE_HOST_SYSTEM_PROCESSOR}")
endif()

# Next, match common architecture strings down to a known common value.
if (BASE_ARCHITECTURE MATCHES "(x86)|(X86)|(amd64)|(AMD64)")
    set(ARCHITECTURE "x86_64")
elseif (BASE_ARCHITECTURE MATCHES "(aarch64)|(AARCH64)|(arm64)|(ARM64)")
    set(ARCHITECTURE "arm64")
else()
    message(FATAL_ERROR "Unsupported CPU architecture: ${BASE_ARCHITECTURE}")
endif()

if (ARCHITECTURE STREQUAL "x86_64")
    # x86-64-v2 with AVX, which PS4 game code needs natively. Newer instructions in game code are
    # patched at load time for CPUs that lack them.
    add_compile_options(-march=x86-64-v2 -mavx)
endif()

cmake_host_system_information(RESULT PROC_INFO QUERY PROCESSOR_DESCRIPTION)

message(STATUS "${PROC_INFO}")

if (APPLE AND ARCHITECTURE STREQUAL "x86_64" AND CMAKE_HOST_SYSTEM_PROCESSOR STREQUAL "arm64")
    # Exclude ARM homebrew path to avoid conflicts when cross compiling.
    list(APPEND CMAKE_IGNORE_PREFIX_PATH "/opt/homebrew")

    # Need to reconfigure pkg-config to use the right architecture library paths.
    # It's not ideal to override these but otherwise the build breaks just by having pkg-config installed.
    set(ENV{PKG_CONFIG_DIR} "")
    set(ENV{PKG_CONFIG_LIBDIR} "${CMAKE_SYSROOT}/usr/lib/pkgconfig:${CMAKE_SYSROOT}/usr/share/pkgconfig:${CMAKE_SYSROOT}/usr/local/lib/pkgconfig:${CMAKE_SYSROOT}/usr/local/share/pkgconfig")
    set(ENV{PKG_CONFIG_SYSROOT_DIR} ${CMAKE_SYSROOT})
endif()

# This function should be passed a list of all files in a target. It will automatically generate file groups
# following the directory hierarchy, so that the layout of the files in IDEs matches the one in the filesystem.
function(create_target_directory_groups target_name)

    # Place any files that aren't in the source list in a separate group so that they don't get in the way.
    source_group("Other Files" REGULAR_EXPRESSION ".")

    get_target_property(target_sources "${target_name}" SOURCES)

    foreach(file_name IN LISTS target_sources)
        get_filename_component(dir_name "${file_name}" PATH)
        # Group names use '\' as a separator even though the entire rest of CMake uses '/'...
        string(REPLACE "/" "\\" group_name "${dir_name}")
        source_group("${group_name}" FILES "${file_name}")
    endforeach()
endfunction()

# Setup a custom clang-format target (if clang-format can be found) that will run
# against all the src files. This should be used before making a pull request.
if (CLANG_FORMAT)
    set(SRCS ${PROJECT_SOURCE_DIR}/src)
    set(CCOMMENT "Running clang format against all the .h and .cpp files in src/")
    if (WIN32)
        add_custom_target(clang-format
            COMMAND powershell.exe -Command "Get-ChildItem '${SRCS}/*' -Include *.cpp,*.h,*.mm -Recurse | Foreach {&'${CLANG_FORMAT}' -i $_.fullname}"
            COMMENT ${CCOMMENT})
    else()
        add_custom_target(clang-format
            COMMAND find ${SRCS} -iname *.h -o -iname *.cpp -o -iname *.mm | xargs ${CLANG_FORMAT} -i
            COMMENT ${CCOMMENT})
    endif()
    unset(SRCS)
    unset(CCOMMENT)
endif()

# generate git revision information
include("${CMAKE_CURRENT_SOURCE_DIR}/externals/cmake-modules/GetGitRevisionDescription.cmake")
get_git_head_revision(GIT_REF_SPEC GIT_REV)
git_describe(GIT_DESC --always --long --dirty)
git_branch_name(GIT_BRANCH)
string(TIMESTAMP BUILD_DATE "%Y-%m-%d %H:%M:%S")

message("start git things")

# Try to get the upstream remote and branch
message("check for remote and branch")
execute_process(
  COMMAND git rev-parse --abbrev-ref --symbolic-full-name @{u}
  OUTPUT_VARIABLE GIT_REMOTE_NAME
  RESULT_VARIABLE GIT_REMOTE_RESULT
  ERROR_QUIET
  OUTPUT_STRIP_TRAILING_WHITESPACE
)

# If there's no upstream set or the command failed, check remote.pushDefault
if (GIT_REMOTE_RESULT OR GIT_REMOTE_NAME STREQUAL "")
  message(STATUS "check default push")
  execute_process(
    COMMAND git config --get remote.pushDefault
    OUTPUT_VARIABLE GIT_REMOTE_NAME
    RESULT_VARIABLE GIT_REMOTE_RESULT
    ERROR_QUIET
    OUTPUT_STRIP_TRAILING_WHITESPACE
  )
  message(STATUS "got remote: ${GIT_REMOTE_NAME}")
endif()

# If running in GitHub Actions and the above fails
if (GIT_REMOTE_RESULT OR GIT_REMOTE_NAME STREQUAL "")
  message(STATUS "check github")
  set(GIT_REMOTE_NAME "origin")

  # Retrieve environment variables
  if (DEFINED ENV{GITHUB_HEAD_REF} AND NOT "$ENV{GITHUB_HEAD_REF}" STREQUAL "")
    message(STATUS "github head ref: $ENV{GITHUB_HEAD_REF}")
    set(GITHUB_HEAD_REF "$ENV{GITHUB_HEAD_REF}")
  else()
    set(GITHUB_HEAD_REF "")
  endif()

  if (DEFINED ENV{GITHUB_REF} AND NOT "$ENV{GITHUB_REF}" STREQUAL "")
    message(STATUS "github ref: $ENV{GITHUB_REF}")
    string(REGEX REPLACE "^refs/[^/]*/" "" GITHUB_BRANCH "$ENV{GITHUB_REF}")
    string(REGEX MATCH "refs/pull/([0-9]+)/merge" MATCHED_REF "$ENV{GITHUB_REF}")
    if (MATCHED_REF)
      set(PR_NUMBER "${CMAKE_MATCH_1}")
      set(GITHUB_BRANCH "")
      message(STATUS "PR number: ${PR_NUMBER}")
    else()
      set(PR_NUMBER "")
    endif()
  else()
    set(GITHUB_BRANCH "")
    set(PR_NUMBER "")
  endif()

  if (NOT "${PR_NUMBER}" STREQUAL "" AND NOT "${GITHUB_HEAD_REF}" STREQUAL "")
    set(GIT_BRANCH "pr-${PR_NUMBER}-${GITHUB_HEAD_REF}")
  elseif (NOT "${PR_NUMBER}" STREQUAL "" AND NOT "${GITHUB_BRANCH}" STREQUAL "")
    set(GIT_BRANCH "pr-${PR_NUMBER}-${GITHUB_BRANCH}")
  elseif (NOT "${PR_NUMBER}" STREQUAL "")
    set(GIT_BRANCH "pr-${PR_NUMBER}")
  elseif ("${PR_NUMBER}" STREQUAL "" AND NOT "${GITHUB_HEAD_REF}" STREQUAL "")
    set(GIT_BRANCH "${GITHUB_HEAD_REF}")
  elseif ("${PR_NUMBER}" STREQUAL "" AND NOT "${GITHUB_BRANCH}" STREQUAL "")
    set(GIT_BRANCH "${GITHUB_BRANCH}")
  elseif ("${PR_NUMBER}" STREQUAL "" AND NOT "${GITHUB_REF}" STREQUAL "")
    set(GIT_BRANCH "${GITHUB_REF}")
  elseif("${GIT_BRANCH}" STREQUAL "")
    message(STATUS "couldn't find branch")
    set(GIT_BRANCH "detached-head")
  endif()
else()
  # Extract remote name if the output contains a remote/branch format
  string(FIND "${GIT_REMOTE_NAME}" "/" INDEX)
  if (INDEX GREATER -1)
    string(SUBSTRING "${GIT_REMOTE_NAME}" 0 "${INDEX}" GIT_REMOTE_NAME)
  elseif("${GIT_REMOTE_NAME}" STREQUAL "")
    message(STATUS "reset to origin")
    set(GIT_REMOTE_NAME "origin")
  endif()
endif()

# Get remote link
message(STATUS "getting remote link")
execute_process(
  COMMAND git config --get remote.${GIT_REMOTE_NAME}.url
  OUTPUT_VARIABLE GIT_REMOTE_URL
  OUTPUT_STRIP_TRAILING_WHITESPACE
)

# Set Version
set(EMULATOR_VERSION_MAJOR "0")
set(EMULATOR_VERSION_MINOR "21")
set(EMULATOR_VERSION_PATCH "1")

set_source_files_properties(src/dist/gr2port.rc PROPERTIES COMPILE_DEFINITIONS "EMULATOR_VERSION_MAJOR=${EMULATOR_VERSION_MAJOR};EMULATOR_VERSION_MINOR=${EMULATOR_VERSION_MINOR};EMULATOR_VERSION_PATCH=${EMULATOR_VERSION_PATCH}")

set(APP_VERSION_NUM "${EMULATOR_VERSION_MAJOR}.${EMULATOR_VERSION_MINOR}.${EMULATOR_VERSION_PATCH}")
set(APP_VERSION "${APP_VERSION_NUM} WIP")
set(APP_IS_RELEASE false)
configure_file("${CMAKE_CURRENT_SOURCE_DIR}/src/common/scm_rev.cpp.in" "${CMAKE_CURRENT_BINARY_DIR}/src/common/scm_rev.cpp" @ONLY)

message("-- end git things, remote: ${GIT_REMOTE_NAME}, branch: ${GIT_BRANCH}, link: ${GIT_REMOTE_URL}")

string(TOLOWER "${GIT_REMOTE_URL}" GIT_REMOTE_URL_LOWER)
if(NOT (GIT_REMOTE_URL_LOWER MATCHES "shadps4-emu/shadps4" AND (GIT_BRANCH STREQUAL "main" OR "$ENV{GITHUB_REF}" MATCHES "refs/tags/")))
    message(STATUS "not main, disabling auto update")
    set(ENABLE_UPDATER OFF)
endif()

if (ENABLE_SYSTEM_LIBRARIES)
    list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
    find_package(Boost 1.84.0 CONFIG)
    find_package(CLI11 2.6.1 CONFIG)
    find_package(FFmpeg 5.1.2 MODULE)
    find_package(fmt 12.0.0 CONFIG)
    find_package(Freetype 2.14.1 MODULE)
    find_package(glslang 15 CONFIG)
    find_package(half 1.12.0 MODULE)
    find_package(magic_enum 0.9.7 CONFIG)
    find_package(miniupnpc 2.3.3 MODULE)
    find_package(miniz 3.1 CONFIG)
    find_package(nlohmann_json 3.12 CONFIG)
    find_package(PNG 1.6 MODULE)
    find_package(OpenAL CONFIG)
    find_package(LibreSSL 4.3.1 MODULE)
    find_package(RenderDoc 1.6.0 MODULE)
    find_package(SDL3 3.1.2 CONFIG)
    find_package(stb MODULE)
    find_package(toml11 4.2.0 CONFIG)
    find_package(tsl-robin-map 1.3.0 CONFIG)
    find_package(VulkanHeaders 1.4.330 CONFIG)
    find_package(VulkanMemoryAllocator 3.1.0 CONFIG)
    find_package(xbyak 7.07 CONFIG)
    find_package(ZArchive 0.1.2 MODULE)
    find_package(ZLIB 1.3 MODULE)
    find_package(Zydis 5.0.0 MODULE)
    find_package(zstd 1.5.6 CONFIG)
    find_package(pugixml 1.14 CONFIG)
    find_package(absl 20250512.1 CONFIG)
    if (APPLE)
        find_package(date 3.0.1 CONFIG)
        find_package(epoll-shim 3.14 CONFIG)
    endif()
    list(POP_BACK CMAKE_MODULE_PATH)
endif()

# The Windows SDK version, before externals.
#
# This one has to precede add_subdirectory(externals) or it only reaches gr2port,
# and a third-party target that reads it then builds for the wrong platform. That
# is exactly what went wrong with miniupnpc: its minissdpc.c chooses
# GetBestInterfaceEx over the desktop-only GetBestInterface when
# _WIN32_WINNT >= VISTA, and has a UWP branch for in6addr_any -- all of it
# unreachable if _WIN32_WINNT was never defined, so the UWP package compiled the
# desktop path and failed on both. _WIN32_WINNT is also what stops windows.h
# declaring types by their old names: SOCKADDR_STORAGE_XP is what the SDK calls
# SOCKADDR_STORAGE at pre-Vista, and it reaches ws2def.h through miniupnpc's
# includes rather than its own.
#
# This is the *only* define that belongs up here. The others below are not
# platform selection -- they are conveniences for our own code -- and putting
# WIN32_LEAN_AND_MEAN here in particular was a regression: it stops windows.h
# including winsock.h, and libusb's io.c takes struct timeval, timerisset and
# timeradd from exactly there. So the lean-mean and NOMINMAX block stays after
# the externals, where it reaches our code and nothing else's.
if (WIN32)
    # Target Windows 10 RS5
    add_compile_definitions(NTDDI_VERSION=0x0A000006 _WIN32_WINNT=0x0A00 WINVER=0x0A00)
endif()

add_subdirectory(externals)
include_directories(src)

# The rest of the Windows conveniences, for our own code only.
#
# These deliberately come *after* the externals, which is where they were before
# an earlier attempt moved the whole block up to fix miniupnpc. That move was
# wrong in one direction: WIN32_LEAN_AND_MEAN maps to a windows.h that does not
# include winsock.h, and libusb's io.c reads struct timeval and the timerisset /
# timercmp macros from exactly there, so the whole desktop build stopped at
# "incomplete type 'struct timeval'". Only the SDK version needed to travel up.
if (WIN32)
    if (MSVC)
        # MSVC likes putting opinions on what people can use, disable:
        add_compile_definitions(_CRT_SECURE_NO_WARNINGS _CRT_NONSTDC_NO_DEPRECATE _SCL_SECURE_NO_WARNINGS)
    endif()

    add_compile_definitions(NOMINMAX WIN32_LEAN_AND_MEAN)

    if (MSVC)
        # Needed for conflicts with time.h of windows.h
        add_compile_definitions(_TIMESPEC_DEFINED)
    endif()
endif()

set(AJM_LIB src/core/libraries/ajm/ajm.cpp
            src/core/libraries/ajm/ajm.h
            src/core/libraries/ajm/ajm_aac.cpp
            src/core/libraries/ajm/ajm_aac.h
            src/core/libraries/ajm/ajm_at9.cpp
            src/core/libraries/ajm/ajm_at9.h
            src/core/libraries/ajm/ajm_batch.cpp
            src/core/libraries/ajm/ajm_batch.h
            src/core/libraries/ajm/ajm_context.cpp
            src/core/libraries/ajm/ajm_context.h
            src/core/libraries/ajm/ajm_error.h
            src/core/libraries/ajm/ajm_instance_statistics.cpp
            src/core/libraries/ajm/ajm_instance_statistics.h
            src/core/libraries/ajm/ajm_instance.cpp
            src/core/libraries/ajm/ajm_instance.h
            src/core/libraries/ajm/ajm_mp3.cpp
            src/core/libraries/ajm/ajm_mp3.h
)

set(AUDIO_LIB src/core/libraries/audio/audioin.cpp
              src/core/libraries/audio/audioin.h
              src/core/libraries/audio/audioin_backend.h
              src/core/libraries/audio/audioin_error.h
              src/core/libraries/audio/sdl_audio_in.cpp
              src/core/libraries/voice/voice.cpp
              src/core/libraries/voice/voice.h
              src/core/libraries/voice/voice_error.h
              src/core/libraries/audio/audioout.cpp
              src/core/libraries/audio/audioout.h
              src/core/libraries/audio/audioout_backend.h
              src/core/libraries/audio/audioout_error.h
              src/core/libraries/audio/sdl_audio_out.cpp
              src/core/libraries/audio/openal_audio_out.cpp
              src/core/libraries/audio/openal_manager.h
              src/core/libraries/ngs2/ngs2.cpp
              src/core/libraries/ngs2/ngs2.h
              src/core/libraries/audio3d/audio3d.cpp
              src/core/libraries/audio3d/audio3d_openal.cpp
              src/core/libraries/audio3d/audio3d_openal.h
              src/core/libraries/audio3d/audio3d.h
              src/core/libraries/audio3d/audio3d_error.h
)

set(GNM_LIB src/core/libraries/gnmdriver/gnmdriver.cpp
            src/core/libraries/gnmdriver/gnmdriver.h
            src/core/libraries/gnmdriver/gnmdriver_init.h
            src/core/libraries/gnmdriver/gnm_error.h
)

set(KERNEL_LIB src/core/libraries/kernel/coredump/coredump.cpp
               src/core/libraries/kernel/coredump/coredump.h
               src/core/libraries/kernel/coredump/coredump_error.h
               src/core/libraries/kernel/sync/mutex.cpp
               src/core/libraries/kernel/sync/mutex.h
               src/core/libraries/kernel/sync/semaphore.h
               src/core/libraries/kernel/threads/barrier.cpp
               src/core/libraries/kernel/threads/condvar.cpp
               src/core/libraries/kernel/threads/event_flag.cpp
               src/core/libraries/kernel/threads/exception.cpp
               src/core/libraries/kernel/threads/exception.h
               src/core/libraries/kernel/threads/exception_codes.h
               src/core/libraries/kernel/threads/mutex.cpp
               src/core/libraries/kernel/threads/pthread_attr.cpp
               src/core/libraries/kernel/threads/pthread_clean.cpp
               src/core/libraries/kernel/threads/pthread.cpp
               src/core/libraries/kernel/threads/pthread_spec.cpp
               src/core/libraries/kernel/threads/rwlock.cpp
               src/core/libraries/kernel/threads/semaphore.cpp
               src/core/libraries/kernel/threads/sleepq.cpp
               src/core/libraries/kernel/threads/sleepq.h
               src/core/libraries/kernel/threads/stack.cpp
               src/core/libraries/kernel/threads/tcb.cpp
               src/core/libraries/kernel/threads/pthread.h
               src/core/libraries/kernel/threads/thread_state.cpp
               src/core/libraries/kernel/threads/thread_state.h
               src/core/libraries/kernel/process.cpp
               src/core/libraries/kernel/process.h
               src/core/libraries/kernel/debug.cpp
               src/core/libraries/kernel/debug.h
               src/core/libraries/kernel/equeue.cpp
               src/core/libraries/kernel/equeue.h
               src/core/libraries/kernel/file_system.cpp
               src/core/libraries/kernel/file_system.h
               src/core/libraries/kernel/kernel.cpp
               src/core/libraries/kernel/kernel.h
               src/core/libraries/kernel/memory.cpp
               src/core/libraries/kernel/memory.h
               src/core/libraries/kernel/threads.cpp
               src/core/libraries/kernel/threads.h
               src/core/libraries/kernel/time.cpp
               src/core/libraries/kernel/time.h
               src/core/libraries/kernel/orbis_error.h
               src/core/libraries/kernel/posix_error.h
               src/core/libraries/kernel/aio.cpp
               src/core/libraries/kernel/aio.h
)

if (ARCHITECTURE STREQUAL "x86_64" OR ARCHITECTURE STREQUAL "arm64")
    list(APPEND KERNEL_LIB src/core/libraries/kernel/threads/stack_asm.cpp)
endif()

set(NETWORK_LIBS src/core/libraries/network/http.cpp
                 src/core/libraries/network/http.h
                 src/core/libraries/network/http_error.h
                 src/core/libraries/network/http2.cpp
                 src/core/libraries/network/http2.h
                 src/core/libraries/network/netctl.cpp
                 src/core/libraries/network/netctl.h
                 src/core/libraries/network/net_ctl_obj.cpp
                 src/core/libraries/network/net_ctl_obj.h
                 src/core/libraries/network/net_ctl_codes.h
                 src/core/libraries/network/ssl.cpp
                 src/core/libraries/network/ssl.h
                 src/core/libraries/network/ssl2.cpp
                 src/core/libraries/network/ssl2.h
)

set(AVPLAYER_LIB src/core/libraries/avplayer/avplayer_common.cpp
                 src/core/libraries/avplayer/avplayer_common.h
                 src/core/libraries/avplayer/avplayer_file_streamer.cpp
                 src/core/libraries/avplayer/avplayer_file_streamer.h
                 src/core/libraries/avplayer/avplayer_handle_streamer.cpp
                 src/core/libraries/avplayer/avplayer_handle_streamer.h
                 src/core/libraries/avplayer/avplayer_impl.cpp
                 src/core/libraries/avplayer/avplayer_impl.h
                 src/core/libraries/avplayer/avplayer_source.cpp
                 src/core/libraries/avplayer/avplayer_source.h
                 src/core/libraries/avplayer/avplayer_state.cpp
                 src/core/libraries/avplayer/avplayer_state.h
                 src/core/libraries/avplayer/avplayer.cpp
                 src/core/libraries/avplayer/avplayer.h
                 src/core/libraries/avplayer/avplayer_error.h
)

set(SYSTEM_LIBS src/core/libraries/system/commondialog.cpp
                src/core/libraries/system/commondialog.h
                src/core/libraries/system/msgdialog.cpp
                src/core/libraries/system/msgdialog.h
                src/core/libraries/system/msgdialog_ui.cpp
                src/core/libraries/save_data/save_backup.cpp
                src/core/libraries/save_data/save_backup.h
                src/core/libraries/save_data/save_instance.cpp
                src/core/libraries/save_data/save_instance.h
                src/core/libraries/save_data/save_memory.cpp
                src/core/libraries/save_data/save_memory.h
                src/core/libraries/save_data/savedata.cpp
                src/core/libraries/save_data/savedata.h
                src/core/libraries/save_data/savedata_error.h
                src/core/libraries/save_data/dialog/savedatadialog.cpp
                src/core/libraries/save_data/dialog/savedatadialog.h
                src/core/libraries/save_data/dialog/savedatadialog_ui.cpp
                src/core/libraries/save_data/dialog/savedatadialog_ui.h
                src/core/libraries/sysmodule/sysmodule.cpp
                src/core/libraries/sysmodule/sysmodule.h
                src/core/libraries/sysmodule/sysmodule_internal.cpp
                src/core/libraries/sysmodule/sysmodule_internal.h
                src/core/libraries/sysmodule/sysmodule_error.h
                src/core/libraries/sysmodule/sysmodule_table.h
                src/core/libraries/system/systemservice.cpp
                src/core/libraries/system/systemservice.h
                src/core/libraries/system/systemservice_error.h
                src/core/libraries/system/userservice.cpp
                src/core/libraries/system/userservice.h
                src/core/libraries/system/userservice_error.h
                src/core/libraries/app_content/app_content.cpp
                src/core/libraries/app_content/app_content.h
                src/core/libraries/app_content/app_content_error.h
                src/core/libraries/rtc/rtc.cpp
                src/core/libraries/rtc/rtc.h
                src/core/libraries/rtc/rtc_error.h
                src/core/libraries/rudp/rudp.cpp
                src/core/libraries/rudp/rudp.h
                src/core/libraries/disc_map/disc_map.cpp
                src/core/libraries/disc_map/disc_map.h
                src/core/libraries/disc_map/disc_map_codes.h
                src/core/libraries/ngs2/ngs2.cpp
                src/core/libraries/ngs2/ngs2.h
                src/core/libraries/ngs2/ngs2_error.h
                src/core/libraries/ngs2/ngs2_impl.cpp
                src/core/libraries/ngs2/ngs2_impl.h
                src/core/libraries/ngs2/ngs2_custom.h
                src/core/libraries/ngs2/ngs2_reverb.h
                src/core/libraries/ngs2/ngs2_geom.h
                src/core/libraries/ngs2/ngs2_pan.h
                src/core/libraries/ngs2/ngs2_report.h
                src/core/libraries/ngs2/ngs2_mixer.cpp
                src/core/libraries/ngs2/ngs2_mixer.h
                src/core/libraries/ngs2/ngs2_vag_coefs.h
                src/core/libraries/ajm/ajm_error.h
                src/core/libraries/audio3d/audio3d.cpp
                src/core/libraries/audio3d/audio3d.h
                src/core/libraries/audio3d/audio3d_error.h
                src/core/libraries/game_live_streaming/gamelivestreaming.cpp
                src/core/libraries/game_live_streaming/gamelivestreaming.h
                src/core/libraries/remote_play/remoteplay.cpp
                src/core/libraries/remote_play/remoteplay.h
                src/core/libraries/share_play/shareplay.cpp
                src/core/libraries/share_play/shareplay.h
                src/core/libraries/share_utility/shareutility.cpp
                src/core/libraries/share_utility/shareutility.h
                src/core/libraries/json2/json2.cpp
                src/core/libraries/json2/json2.h
                src/core/libraries/razor_cpu/razor_cpu.cpp
                src/core/libraries/razor_cpu/razor_cpu.h
                src/core/libraries/mouse/mouse.cpp
                src/core/libraries/mouse/mouse.h
                src/core/libraries/mouse/mouse_error.h
                src/core/libraries/keyboard/keyboard.cpp
                src/core/libraries/keyboard/keyboard.h
                src/core/libraries/mouse/sdl_mouse.cpp
                src/core/libraries/mouse/sdl_mouse.h
                src/core/libraries/web_browser_dialog/webbrowserdialog.cpp
                src/core/libraries/web_browser_dialog/webbrowserdialog.h
                src/core/libraries/font/font.cpp
                src/core/libraries/font/font.h
                src/core/libraries/font/font_gpos.cpp
                src/core/libraries/font/font_gpos.h
                src/core/libraries/font/font_internal.cpp
                src/core/libraries/font/font_internal.h
                src/core/libraries/font/fontft.cpp
                src/core/libraries/font/fontft.h
                src/core/libraries/font/fontft_internal.cpp
                src/core/libraries/font/fontft_internal.h
                src/core/libraries/font/font_error.h
                src/core/libraries/content_export/content_export.cpp
                src/core/libraries/content_export/content_export.h
                src/core/libraries/content_export/content_export_error.h
                src/core/libraries/video_recording/video_recording.cpp
                src/core/libraries/video_recording/video_recording.h
                src/core/libraries/video_recording/video_recording_error.h
                src/core/libraries/invitation_dialog/invitation_dialog.cpp
                src/core/libraries/invitation_dialog/invitation_dialog.h
                src/core/libraries/invitation_dialog/invitation_dialog_ui.cpp
                src/core/libraries/invitation_dialog/invitation_dialog_ui.h
)

set(VIDEOOUT_LIB src/core/libraries/videoout/buffer.h
                 src/core/libraries/videoout/driver.cpp
                 src/core/libraries/videoout/driver.h
                 src/core/libraries/videoout/video_out.cpp
                 src/core/libraries/videoout/video_out.h
                 src/core/libraries/videoout/videoout_error.h
)

set(HLE_LIBC_INTERNAL_LIB src/core/libraries/libc_internal/libc_internal.cpp
                 src/core/libraries/libc_internal/libc_internal.h
                 src/core/libraries/libc_internal/libc_internal_io.cpp
                 src/core/libraries/libc_internal/libc_internal_io.h
                 src/core/libraries/libc_internal/libc_internal_memory.cpp
                 src/core/libraries/libc_internal/libc_internal_memory.h
                 src/core/libraries/libc_internal/libc_internal_str.cpp
                 src/core/libraries/libc_internal/libc_internal_str.h
                 src/core/libraries/libc_internal/libc_internal_math.cpp
                 src/core/libraries/libc_internal/libc_internal_math.h
                 src/core/libraries/libc_internal/libc_internal_threads.cpp
                 src/core/libraries/libc_internal/libc_internal_threads.h
                 src/core/libraries/libc_internal/printf.h
)

set(IME_LIB src/core/libraries/ime/error_dialog.cpp
            src/core/libraries/ime/error_dialog.h
            src/core/libraries/ime/ime_common.h
            src/core/libraries/ime/ime_kb_layout.cpp
            src/core/libraries/ime/ime_kb_layout.h
            src/core/libraries/ime/ime_dialog_ui.cpp
            src/core/libraries/ime/ime_dialog_ui.h
            src/core/libraries/ime/ime_dialog.cpp
            src/core/libraries/ime/ime_dialog.h
            src/core/libraries/ime/ime_ui.cpp
            src/core/libraries/ime/ime_ui.h
            src/core/libraries/ime/ime_ui_shared.cpp
            src/core/libraries/ime/ime_ui_shared.h
            src/core/libraries/ime/ime.cpp
            src/core/libraries/ime/ime.h
            src/core/libraries/ime/ime_error.h
)

set(PAD_LIB src/core/libraries/pad/pad.cpp
            src/core/libraries/pad/pad.h
            src/core/libraries/pad/pad_errors.h
)

set(SYSTEM_GESTURE_LIB
            src/core/libraries/system_gesture/system_gesture.cpp
            src/core/libraries/system_gesture/system_gesture.h
)

set(PNG_LIB src/core/libraries/libpng/pngdec.cpp
            src/core/libraries/libpng/pngdec.h
            src/core/libraries/libpng/pngdec_error.h
            src/core/libraries/libpng/pngenc.cpp
            src/core/libraries/libpng/pngenc.h
            src/core/libraries/libpng/pngenc_error.h
)

set(JPEG_LIB src/core/libraries/jpeg/jpeg_error.h
             src/core/libraries/jpeg/jpegenc.cpp
             src/core/libraries/jpeg/jpegenc.h
)

# Photo mode and album of Gravity Rush 2
list(APPEND JPEG_LIB src/core/libraries/gr2_photo/gr2_photo.cpp
                     src/core/libraries/gr2_photo/gr2_photo.h
                     src/core/libraries/gr2_photo/photo_content.cpp
                     src/core/libraries/gr2_photo/photo_content.h
                     src/core/libraries/gr2_photo/photo_gallery.cpp
                     src/core/libraries/gr2_photo/photo_gallery.h
                     src/core/libraries/gr2_photo/photo_jpegdec.cpp
                     src/core/libraries/gr2_photo/photo_jpegdec.h
                     src/core/libraries/gr2_photo/photo_jpegenc.cpp
                     src/core/libraries/gr2_photo/photo_jpegenc.h
)

# Online play of Gravity Rush 2
list(APPEND NETWORK_LIBS src/core/libraries/gr2_online/gr2_online.cpp
                         src/core/libraries/gr2_online/gr2_online.h
                         src/core/libraries/gr2_online/online_host.cpp
                         src/core/libraries/gr2_online/online_host.h
                         src/core/libraries/gr2_online/online_http.cpp
                         src/core/libraries/gr2_online/online_http.h
                         src/core/libraries/gr2_online/online_np_auth.cpp
                         src/core/libraries/gr2_online/online_np_auth.h
                         src/core/libraries/gr2_online/online_np_manager.cpp
                         src/core/libraries/gr2_online/online_np_manager.h
                         src/core/libraries/gr2_online/online_np_web_api.cpp
                         src/core/libraries/gr2_online/online_np_web_api.h
                         src/core/libraries/gr2_online/online_patches.cpp
                         src/core/libraries/gr2_online/online_patches.h
                         src/core/libraries/gr2_online/online_save.cpp
                         src/core/libraries/gr2_online/online_save.h
                         src/core/libraries/gr2_online/online_secure.cpp
                         src/core/libraries/gr2_online/online_secure.h
                         src/core/libraries/gr2_online/online_session.cpp
                         src/core/libraries/gr2_online/online_session.h
                         src/core/libraries/gr2_online/online_stat.cpp
                         src/core/libraries/gr2_online/online_stat.h
)

set(PLAYGO_LIB src/core/libraries/playgo/playgo.cpp
               src/core/libraries/playgo/playgo.h
               src/core/libraries/playgo/playgo_dialog.cpp
               src/core/libraries/playgo/playgo_dialog.h
               src/core/libraries/playgo/playgo_types.h
)

set(RANDOM_LIB src/core/libraries/random/random.cpp
               src/core/libraries/random/random.h
               src/core/libraries/random/random_error.h
)

set(USBD_LIB src/core/libraries/usbd/usbd.h
             src/core/libraries/usbd/usbstorage.cpp
             src/core/libraries/usbd/usbstorage.h
)

# libusb is WinUSB plus SetupAPI/CfgMgr32 on Windows, and has no UWP branch, so
# the console build cannot compile the backends -- see usbd_uwp.cpp, which
# answers libSceUsbd with an empty device list instead, the same thing a console
# with nothing in its USB ports reports. usbstorage is unaffected: it reads
# Mass Storage descriptors out of the guest's own structures and never touches a
# host USB API, so it builds in both.
if (GR2_XBOX_UWP)
    list(APPEND USBD_LIB src/core/libraries/usbd/usbd_uwp.cpp)
else()
    list(APPEND USBD_LIB src/core/libraries/usbd/usbd.cpp
                 src/core/libraries/usbd/usb_backend.h
                 src/core/libraries/usbd/emulated/dimensions.cpp
                 src/core/libraries/usbd/emulated/dimensions.h
                 src/core/libraries/usbd/emulated/infinity.cpp
                 src/core/libraries/usbd/emulated/infinity.h
                 src/core/libraries/usbd/emulated/skylander.cpp
                 src/core/libraries/usbd/emulated/skylander.h
    )
endif()

set(MUSIC_LIB src/core/libraries/music/music_player_service.cpp
              src/core/libraries/music/music_player_service.h
)

set(FIBER_LIB src/core/libraries/fiber/fiber_context.cpp
              src/core/libraries/fiber/fiber.cpp
              src/core/libraries/fiber/fiber.h
              src/core/libraries/fiber/fiber_error.h
)

set(VDEC_LIB src/core/libraries/videodec/video_utils.cpp
             src/core/libraries/videodec/video_utils.h
             src/core/libraries/videodec/vdeccore.cpp
             src/core/libraries/videodec/vdeccore.h
             src/core/libraries/videodec/vdecsw.cpp
             src/core/libraries/videodec/vdecsw.h
             src/core/libraries/videodec/vdecsw_impl.cpp
             src/core/libraries/videodec/vdecsw_impl.h
             src/core/libraries/videodec/videocore_server.cpp
             src/core/libraries/videodec/videocore_server.h
             src/core/libraries/videodec/videodec2_impl.cpp
             src/core/libraries/videodec/videodec2_impl.h
             src/core/libraries/videodec/videodec2.cpp
             src/core/libraries/videodec/videodec2.h
             src/core/libraries/videodec/videodec.cpp
             src/core/libraries/videodec/videodec.h
             src/core/libraries/videodec/videodec_error.h
             src/core/libraries/videodec/videodec_impl.cpp
             src/core/libraries/videodec/videodec_impl.h
)

set(NP_LIBS src/core/libraries/np/np_error.h
            src/core/libraries/np/np_common.cpp
            src/core/libraries/np/np_common.h
            src/core/libraries/np/np_manager.cpp
            src/core/libraries/np/np_manager.h
            src/core/libraries/np/np_matching2/np_matching2.cpp
            src/core/libraries/np/np_matching2/np_matching2.h
            src/core/libraries/np/np_matching2/np_matching2_internal.cpp
            src/core/libraries/np/np_matching2/np_matching2_internal.h
            src/core/libraries/np/np_matching2/np_matching2_mm.cpp
            src/core/libraries/np/np_matching2/np_matching2_mm.h
            src/core/libraries/np/np_matching2/np_matching2_signaling.cpp
            src/core/libraries/np/np_matching2/np_matching2_signaling.h
            src/core/libraries/np/np_types2.h
            src/core/libraries/np/np_trophy.cpp
            src/core/libraries/np/np_trophy.h
            src/core/libraries/np/trophy_ui.cpp
            src/core/libraries/np/trophy_ui.h
            src/core/libraries/np/np_party.cpp
            src/core/libraries/np/np_party.h
            src/core/libraries/np/np_auth/np_auth.cpp
            src/core/libraries/np/np_auth/np_auth.h
            src/core/libraries/np/np_auth/np_auth_ctx.h
            src/core/libraries/np/np_sns_facebook_dialog.cpp
            src/core/libraries/np/np_sns_facebook_dialog.h
            src/core/libraries/np/np_partner.cpp
            src/core/libraries/np/np_partner.h
            src/core/libraries/np/object_manager.h
            src/core/libraries/np/np_handler/np_handler.cpp
            src/core/libraries/np/np_handler/np_handler.h
            src/core/libraries/np/np_handler/np_handler_friends.cpp
            src/core/libraries/np/np_handler/np_handler_auth.cpp
            src/core/libraries/np/np_handler/np_handler_invitation.cpp
            src/core/libraries/np/np_handler/np_handler_score.cpp
            src/core/libraries/np/np_handler/np_handler_trophy.cpp
            src/core/libraries/np/np_handler/np_handler_tus.cpp
            src/core/libraries/np/np_handler/np_handler_web_api.cpp
            src/core/libraries/np/signaling_handler.cpp
            src/core/libraries/np/signaling_handler.h
            src/core/libraries/np/np_commerce/np_commerce.cpp
            src/core/libraries/np/np_commerce/np_commerce.h
            src/core/libraries/np/np_commerce/np_commerce_ui.cpp
            src/core/libraries/np/np_commerce/np_commerce_ui.h
            src/core/libraries/np/np_profile_dialog/np_profile_dialog.cpp
            src/core/libraries/np/np_profile_dialog/np_profile_dialog.h
            src/core/libraries/np/np_profile_dialog/np_profile_dialog_ui.cpp
            src/core/libraries/np/np_profile_dialog/np_profile_dialog_ui.h
            src/core/libraries/np/np_score/np_score.cpp
            src/core/libraries/np/np_score/np_score.h
            src/core/libraries/np/np_score/np_score_ctx.h
            src/core/libraries/np/np_signaling/np_signaling.cpp
            src/core/libraries/np/np_signaling/np_signaling.h
            src/core/libraries/np/np_signaling/np_signaling_state.cpp
            src/core/libraries/np/np_signaling/np_signaling_state.h
            src/core/libraries/np/np_signaling/np_signaling_helpers.cpp
            src/core/libraries/np/np_signaling/np_signaling_helpers.h
            src/core/libraries/np/np_signaling/np_signaling_transport.cpp
            src/core/libraries/np/np_signaling/np_signaling_transport.h
            src/core/libraries/np/np_web_api/np_web_api.cpp
            src/core/libraries/np/np_web_api/np_web_api.h
            src/core/libraries/np/np_web_api/np_web_api_internal.cpp
            src/core/libraries/np/np_web_api/np_web_api_internal.h
            src/core/libraries/np/np_web_api2/np_web_api2.cpp
            src/core/libraries/np/np_web_api2/np_web_api2.h
            src/core/libraries/np/np_web_api2/np_web_api2_internal.cpp
            src/core/libraries/np/np_web_api2/np_web_api2_internal.h
            src/core/libraries/np/np_web_api2/np_web_api2_context.cpp
            src/core/libraries/np/np_web_api2/np_web_api2_context.h
            src/core/libraries/np/np_web_api2/np_web_api2_push_event.cpp
            src/core/libraries/np/np_web_api2/np_web_api2_push_event.h
            src/core/libraries/np/np_tus/np_tus.cpp
            src/core/libraries/np/np_tus/np_tus.h
            src/core/libraries/np/np_tus/np_tus_ctx.h
            src/core/libraries/np/np_utility/np_utility.cpp
            src/core/libraries/np/np_utility/np_utility.h
            src/core/libraries/np/np_utility/np_utility_ctx.h
)

set(ZLIB_LIB src/core/libraries/zlib/zlib.cpp
             src/core/libraries/zlib/zlib_sce.h
             src/core/libraries/zlib/zlib_error.h
)

set(VR_LIBS  src/core/libraries/hmd/hmd.cpp
             src/core/libraries/hmd/hmd_reprojection.cpp
             src/core/libraries/hmd/hmd_distortion.cpp
             src/core/libraries/hmd/hmd.h
             src/core/libraries/hmd/hmd_setup_dialog.cpp
             src/core/libraries/hmd/hmd_setup_dialog.h
             src/core/libraries/vr_tracker/vr_tracker.cpp
             src/core/libraries/vr_tracker/vr_tracker.h
)

set(MISC_LIBS  src/core/libraries/screenshot/screenshot.cpp
               src/core/libraries/screenshot/screenshot.h
               src/core/libraries/move/move.cpp
               src/core/libraries/move/move.h
               src/core/libraries/move/move_error.h
               src/core/libraries/ulobjmgr/ulobjmgr.cpp
               src/core/libraries/ulobjmgr/ulobjmgr.h
               src/core/libraries/signin_dialog/signindialog.cpp
               src/core/libraries/signin_dialog/signindialog.h
               src/core/libraries/signin_dialog/signindialog_error.h
)

set(CAMERA_LIBS  src/core/libraries/camera/camera.cpp
                 src/core/libraries/camera/camera.h
                 src/core/libraries/camera/camera_helpers.h
                 src/core/libraries/camera/camera_helpers.cpp
                 src/core/libraries/camera/camera_audio.cpp
                 src/core/libraries/camera/camera_calibration.cpp
                 src/core/libraries/camera/camera_config.cpp
                 src/core/libraries/camera/camera_config_types.h
                 src/core/libraries/camera/camera_device.cpp
                 src/core/libraries/camera/camera_error.h
)

set(COMPANION_LIBS  src/core/libraries/companion/companion_httpd.cpp
                    src/core/libraries/companion/companion_httpd.h
                    src/core/libraries/companion/companion_util.cpp
                    src/core/libraries/companion/companion_util.h
                    src/core/libraries/companion/companion_error.h
)
set(DEV_TOOLS src/core/devtools/layer.cpp
              src/core/devtools/layer.h
              src/core/devtools/widget/common.h
              src/core/devtools/widget/frame_graph.cpp
              src/core/devtools/widget/frame_graph.h
              src/core/devtools/widget/gpu_memory.cpp
              src/core/devtools/widget/gpu_memory.h
              src/core/devtools/widget/memory_map.cpp
              src/core/devtools/widget/memory_map.h
              src/core/devtools/widget/module_list.cpp
              src/core/devtools/widget/module_list.h
)

set(COMMON src/common/logging/classes.cpp
           src/common/logging/classes.h
           src/common/logging/formatter.h
           src/common/logging/log.cpp
           src/common/logging/log.h
           src/common/logging/log_file_sink.h
           src/common/aes.h
           src/common/alignment.h
           src/common/arch.h
           src/common/assert.cpp
           src/common/assert.h
           src/common/bit_field.h
           src/common/bounded_threadsafe_queue.h
           src/common/concepts.h
           src/common/cstring.h
           src/common/debug.h
           src/common/debug_files.h
           src/common/decoder.cpp
           src/common/decoder.h
           src/common/elf_info.h
           src/common/endian.h
           src/common/enum.h
           src/common/interval_set.h
    src/common/io_file.cpp
    src/common/io_file.h
    src/common/uwp_fs.cpp
    src/common/uwp_fs.h
           src/common/error.cpp
           src/common/error.h
           src/common/fixed_value.h
           src/common/gravity_rush.h
           src/common/native_clock.cpp
           src/common/native_clock.h
           src/common/path_util.cpp
           src/common/path_util.h
           src/common/object_pool.h
           src/common/polyfill_thread.h
           src/common/rdtsc.cpp
           src/common/rdtsc.h
           src/common/scope_exit.h
           src/common/sha1.h
           src/common/shared_first_mutex.h
           src/common/signal_context.h
           src/common/signal_context.cpp
           src/common/singleton.h
           src/common/slab_heap.h
           src/common/small_vector.h
           src/common/slot_vector.cpp
           src/common/slot_vector.h
           src/common/spin_lock.cpp
           src/common/spin_lock.h
           src/common/stb.cpp
           src/common/stb.h
           src/common/string_literal.h
           src/common/string_util.cpp
           src/common/string_util.h
           src/common/thread.cpp
           src/common/thread.h
           src/common/types.h
           src/common/uint128.h
           src/common/unique_function.h
           src/common/va_ctx.h
           src/common/ntapi.h
           src/common/ntapi.cpp
           src/common/number_utils.h
           src/common/number_utils.cpp
           src/common/memory_patcher.h
           src/common/memory_patcher.cpp
           src/common/multi_level_page_table.h
           ${CMAKE_CURRENT_BINARY_DIR}/src/common/scm_rev.cpp
           src/common/scm_rev.h
)

set(NET_CORE  src/core/net/guest_net.cpp
              src/core/net/guest_net.h
              src/core/net/host_net.cpp
              src/core/net/host_net.h
              src/core/net/p2p_codec.cpp
              src/core/net/p2p_codec.h
              src/core/net/p2p_crypto.cpp
              src/core/net/p2p_crypto.h
              src/core/net/p2p_tcp.cpp
              src/core/net/p2p_tcp.h
              src/core/net/p2p_transport.cpp
              src/core/net/p2p_transport.h
)

set(NET_LIB   src/core/libraries/net/net.cpp
              src/core/libraries/net/net.h
              src/core/libraries/net/net_discovery.cpp
              src/core/libraries/net/net_discovery.h
              src/core/libraries/net/net_error.h
              src/core/libraries/net/net_kernel.cpp
              src/core/libraries/net/net_kernel.h
              src/core/libraries/net/net_log.cpp
              src/core/libraries/net/net_log.h
              src/core/libraries/net/net_p2p.cpp
              src/core/libraries/net/net_p2p.h
              src/core/libraries/net/net_p2p_ioctl.cpp
              src/core/libraries/net/net_p2p_ioctl.h
              src/core/libraries/net/net_resolver.cpp
              src/core/libraries/net/net_resolver.h
              src/core/libraries/net/net_translate.cpp
              src/core/libraries/net/net_translate.h
              src/core/libraries/net/net_types.h
              src/core/libraries/net/net_util.cpp
              src/core/libraries/net/net_util.h
              src/core/libraries/net/net_upnp.cpp
              src/core/libraries/net/net_upnp.h
)

set(CORE src/core/aerolib/stubs.cpp
         src/core/aerolib/stubs.h
         src/core/aerolib/aerolib.cpp
         src/core/aerolib/aerolib.h
         src/core/address_space.cpp
         src/core/address_space.h
         src/core/file_sys/devices/base_device.cpp
         src/core/file_sys/devices/base_device.h
         src/core/file_sys/devices/ioccom.h
         src/core/file_sys/devices/logger.cpp
         src/core/file_sys/devices/logger.h
         src/core/file_sys/devices/nop_device.h
         src/core/file_sys/devices/console_device.cpp
         src/core/file_sys/devices/console_device.h
         src/core/file_sys/devices/deci_tty_device.cpp
         src/core/file_sys/devices/deci_tty_device.h
         src/core/file_sys/devices/random_device.cpp
         src/core/file_sys/devices/random_device.h
         src/core/file_sys/devices/rng_device.cpp
         src/core/file_sys/devices/rng_device.h
         src/core/file_sys/devices/urandom_device.cpp
         src/core/file_sys/devices/urandom_device.h
         src/core/file_sys/devices/srandom_device.cpp
         src/core/file_sys/devices/srandom_device.h
         src/core/file_sys/devices/zero_device.cpp
         src/core/file_sys/devices/zero_device.h
         src/core/file_sys/directories/base_directory.cpp
         src/core/file_sys/directories/base_directory.h
         src/core/file_sys/directories/normal_directory.cpp
         src/core/file_sys/directories/normal_directory.h
         src/core/file_sys/directories/pfs_directory.cpp
         src/core/file_sys/directories/pfs_directory.h
         src/core/file_format/pfs.h
         src/core/file_format/psf.cpp
         src/core/file_format/psf.h
         src/core/file_format/playgo_chunk.cpp
         src/core/file_format/playgo_chunk.h
         src/core/file_format/rif.cpp
         src/core/file_format/rif.h
         src/core/file_format/trp.cpp
         src/core/file_format/trp.h
         src/core/file_format/npbind.cpp
         src/core/file_format/npbind.h
         src/core/file_sys/fs.cpp
         src/core/file_sys/fs.h
         src/core/file_sys/ifile.cpp
         src/core/file_sys/ifile.h
         src/core/file_sys/backends/host_fs.cpp
         src/core/file_sys/backends/host_fs.h
         src/core/file_sys/backends/zarchive_fs.cpp
         src/core/file_sys/backends/zarchive_fs.h
         src/core/ipc/ipc.cpp
         src/core/ipc/ipc.h
         src/core/loader/dwarf.cpp
         src/core/loader/dwarf.h
         src/core/loader/elf.cpp
         src/core/loader/elf.h
         src/core/loader/symbols_resolver.h
         src/core/loader/symbols_resolver.cpp
         src/core/libraries/libs.h
         src/core/libraries/libs.cpp
         ${AJM_LIB}
         ${AVPLAYER_LIB}
         ${AUDIO_LIB}
         ${GNM_LIB}
         ${KERNEL_LIB}
         ${NETWORK_LIBS}
         ${SYSTEM_LIBS}
         ${HLE_LIBC_INTERNAL_LIB}
         ${PAD_LIB}
         ${SYSTEM_GESTURE_LIB}
         ${VIDEOOUT_LIB}
         ${NP_LIBS}
         ${PNG_LIB}
         ${JPEG_LIB}
         ${PLAYGO_LIB}
         ${RANDOM_LIB}
         ${USBD_LIB}
         ${MUSIC_LIB}
         ${ZLIB_LIB}
         ${MISC_LIBS}
         ${IME_LIB}
         ${VDEC_LIB}
         ${VR_LIBS}
         ${CAMERA_LIBS}
         ${COMPANION_LIBS}
         ${DEV_TOOLS}
         src/core/debug_state.cpp
         src/core/debug_state.h
         src/core/debugger.cpp
         src/core/debugger.h
         src/core/linker.cpp
         src/core/linker.h
         src/core/memory.cpp
         src/core/memory.h
         src/core/module.cpp
         src/core/module.h
         src/core/platform.h
         src/core/signals.cpp
         src/core/signals.h
         src/core/thread.cpp
         src/core/thread.h
         src/core/tls.cpp
         src/core/tls.h
         src/core/uwp_wx.cpp
         src/core/uwp_wx.h
         src/core/guest_page_pager.cpp
         src/core/guest_page_pager.h
         src/core/uwp_memory.cpp
         src/core/uwp_memory.h
         src/core/uwp_guest_arena.cpp
         src/core/uwp_guest_arena.h
         src/core/uwp_guest_memory.cpp
         src/core/uwp_guest_memory.h
         src/core/uwp_win_compat.h
         src/uwp/uwp_shell_compat.h
         src/core/emulator_state.cpp
         src/core/emulator_state.h
         src/core/emulator_settings.cpp
         src/core/emulator_settings.h
         src/core/user_manager.cpp
         src/core/user_manager.h
         src/core/user_settings.cpp
         src/core/user_settings.h
         ${NET_CORE}
         ${NET_LIB}
)

if (ARCHITECTURE STREQUAL "x86_64")
    set(CORE ${CORE}
             src/core/cpu_patches.cpp
             src/core/cpu_patches.h
             ${FIBER_LIB})
endif()

set(GRAPHICS src/graphics/amdgpu/pixel_format.cpp
             src/graphics/amdgpu/pixel_format.h
             src/graphics/amdgpu/pm4_cmds.h
             src/graphics/amdgpu/pm4_opcodes.h
             src/graphics/amdgpu/regs_color.h
             src/graphics/amdgpu/regs_depth.h
             src/graphics/amdgpu/regs_primitive.h
             src/graphics/amdgpu/regs_vertex.h
             src/graphics/amdgpu/resource.h
             src/graphics/amdgpu/tiling.cpp
             src/graphics/amdgpu/tiling.h
             src/graphics/renderer_vulkan/liverpool_to_vk.cpp
             src/graphics/renderer_vulkan/liverpool_to_vk.h
             src/graphics/renderer_vulkan/vk_common.cpp
             src/graphics/renderer_vulkan/vk_common.h
             src/graphics/renderdoc.cpp
             src/graphics/renderdoc.h
)

set(IMGUI src/imgui/imgui_config.h
          src/imgui/imgui_layer.h
          src/imgui/imgui_std.h
          src/imgui/imgui_texture.h
          src/imgui/imgui_translations.cpp
          src/imgui/imgui_translations.h
          src/imgui/invitation_prompt_layer.h
          src/imgui/shadnet_notifications_layer.h
          src/imgui/notifications_layer.cpp
          src/imgui/notifications_layer.h
          src/imgui/settings_dialog_imgui.cpp
          src/imgui/settings_dialog_imgui.h
          src/imgui/settings_dialog_layer.cpp
          src/imgui/settings_dialog_layer.h
          src/imgui/renderer/imgui_core.cpp
          src/imgui/renderer/imgui_core.h
          # imgui_core.cpp (above) calls ImGui::Sdl::{Init,Shutdown,NewFrame,
          # ProcessEvent}, which only this file defines, so leaving it out is an
          # undefined symbol at link rather than a working console path.
          #
          # The old reason for excluding it -- "SDL3 has no UWP backend" -- was
          # true of upstream SDL and is the reason src/uwp/sdl3_shim/ exists. This
          # backend is an ordinary SDL3 consumer (events, gamepad, clipboard,
          # window ids), and the shim implements every SDL3 function it calls;
          # tools/ci/check_sdl_shim_symbols.py is what checks that claim rather
          # than asserting it.
          src/imgui/renderer/imgui_impl_sdl3.cpp
          src/imgui/renderer/imgui_impl_sdl3.h
          src/imgui/renderer/font_data.cpp
          src/imgui/renderer/font_data.h
          src/imgui/renderer/font_stack.cpp
          src/imgui/renderer/font_stack.h
          src/imgui/renderer/texture_manager.cpp
          src/imgui/renderer/texture_manager.h
)

set(INPUT src/input/controller.cpp
          src/input/controller.h
          src/input/selected_pad.cpp
          src/input/selected_pad.h
          src/input/game_functions.cpp
          src/input/game_functions.h
          src/input/pad_bindings.cpp
          src/input/pad_bindings.h
          src/input/mouse_look.cpp
          src/input/mouse_look.h
          src/input/controller_state.cpp
          src/input/input_handler.cpp
          src/input/input_handler.h
          src/input/input_mouse.cpp
          src/input/input_mouse.h
)

set(EMULATOR src/GR2port.cpp
             src/GR2port.h
             src/sdl_window.h
             src/sdl_window.cpp
)

# shadNet protobuf: the generated sources are checked in.
#
# They used to be generated here by proto::protoc, which made the UWP package
# depend on a host tool the package cannot build: libprotoc spawns a child
# process for compiler plugins, and a packaged app cannot create a process at
# all. There is no way to run protoc inside a UWP build, by design.
#
# So src/shadnet/generated/shadnet.pb.{h,cc} are generated once and committed.
# That is not free -- the .pb.h has a hard `#if PROTOBUF_VERSION != 7036000`
# guard, so the files have to be regenerated whenever
# externals/protobuf is updated, and the failure if they are not is an #error
# rather than a subtle mismatch, which is the right trade. The command is in
# tools/shadnet/regenerate.sh, and source-guard checks the pair is in sync with
# the .proto via tools/shadnet/check_generated.sh.
set(SHADNET_PROTO_OUT "${CMAKE_CURRENT_SOURCE_DIR}/src/shadnet/generated")

set(SHADNET src/shadnet/client.cpp
            src/shadnet/client.h
            src/shadnet/server_probe.cpp
            src/shadnet/server_probe.h
            src/shadnet/generated/shadnet.pb.cc
            src/shadnet/generated/shadnet.pb.h
)
if (APPLE)
    list(APPEND EMULATOR src/sdl_window_apple.mm)
endif()

if(NOT ENABLE_TESTS)

# The desktop shell owns main(); a packaged UWP app is started by the app model
# through wWinMainCRTStartup and the framework-view entry point in uwp_main.cpp.
# Keep the .def on the executable so the app model can resolve its activation
# factory when the manifest names GR2port.App.
if (GR2_XBOX_UWP)
    set(GR2PORT_STARTUP_SOURCE src/graphics/gr2port_d3d12/uwp/gr2port.def)
    add_executable(gr2port WIN32
        ${AUDIO_CORE}
        ${IMGUI}
        ${INPUT}
        ${COMMON}
        ${CORE}
        ${GRAPHICS}
        ${EMULATOR}
        ${SHADNET}
        ${GR2PORT_STARTUP_SOURCE}
        src/GR2port.cpp
        src/GR2port.h
        src/sdl_window.h
        src/sdl_window.cpp
    )
else()
    add_executable(gr2port
        ${AUDIO_CORE}
        ${IMGUI}
        ${INPUT}
        ${COMMON}
        ${CORE}
        ${GRAPHICS}
        ${EMULATOR}
        ${SHADNET}
        src/main.cpp
        src/GR2port.cpp
        src/GR2port.h
        src/sdl_window.h
        src/sdl_window.cpp
    )
endif()

create_target_directory_groups(gr2port)

target_link_libraries(gr2port PRIVATE spdlog::spdlog)
target_link_libraries(gr2port PRIVATE magic_enum::magic_enum fmt::fmt toml11::toml11 tsl::robin_map xbyak::xbyak Tracy::TracyClient RenderDoc::API FFmpeg::ffmpeg Dear_ImGui half::half ZLIB::ZLIB PNG::PNG minimp3 dr_flac)
# The folder picker is desktop-only: it enumerates drives, which a UWP app cannot
# do and a console does not have. See the ImGuiFileDialog block in externals/.
if (NOT GR2_XBOX_UWP)
    target_link_libraries(gr2port PRIVATE ImGuiFileDialog)
endif()
target_link_libraries(gr2port PRIVATE Boost::headers GPUOpen::VulkanMemoryAllocator LibAtrac9 SPIRV-Headers::SPIRV-Headers Vulkan::Headers Zydis::Zydis SDL3::SDL3 pugixml::pugixml)
target_link_libraries(gr2port PRIVATE stb::headers lfreist-hwinfo::hwinfo nlohmann_json::nlohmann_json miniz::miniz fdk-aac CLI11::CLI11 OpenAL::OpenAL Cpp_Httplib miniupnpc::miniupnpc)
target_link_libraries(gr2port PRIVATE Freetype::Freetype)
target_link_libraries(gr2port PRIVATE libprotobuf)
target_link_libraries(gr2port PRIVATE ZArchive::zarchive)
target_link_libraries(gr2port PRIVATE zstd::libzstd)
target_include_directories(gr2port PRIVATE "${SHADNET_PROTO_OUT}")

# libusb drives the DualShock 4 over a USB host controller, which an AppContainer
# cannot open: the Xbox build takes its pad input from Windows.Gaming.Input
# instead, in src/uwp/. Linking libusb there would also fail, because the onecore
# surface has no WinUSB.
# The SDL3 shim's implementation, which stands in for SDL's library on UWP. Its
# headers are on the include path from the GR2_XBOX_UWP block above, so every SDL
# type and signature the emulator uses is still SDL's.
if (GR2_XBOX_UWP)
    # The shim's implementation. One file per SDL module the emulator actually
    # calls, plus the pad's platform edge, which is the only one that includes
    # WinRT and is therefore the only one the precheck cannot type-check.
    target_sources(gr2port PRIVATE
        src/uwp/sdl3_shim/sdl_core.cpp
        src/uwp/sdl3_shim/sdl_video.cpp
        src/uwp/sdl3_shim/sdl_gamepad.cpp
        src/uwp/sdl3_shim/sdl_gamepad_uwp.cpp
        src/uwp/sdl3_shim/sdl_chords.cpp
        src/uwp/sdl3_shim/sdl_audio.cpp
        src/uwp/sdl3_shim/sdl_audio_uwp.cpp
        src/uwp/sdl3_shim/sdl_input.cpp
        src/uwp/sdl3_shim/sdl_iostream.cpp
        src/uwp/sdl3_shim/gr2_sdl_internal.h
        src/uwp/sdl3_shim/pad_state.h
        src/uwp/sdl3_shim/audio_output.h
        src/uwp/sdl3_shim/chords_glue.h
    )
    # The console session's lifecycle: the crash-loop guard, the app model's
    # suspend/resume, and the controller-disconnect pause with its overlay. It is
    # Xbox-only (it includes the SDK's gaming-device and file APIs), so it is listed
    # here rather than in the D3D12 backend's shared sources.
    target_sources(gr2port PRIVATE src/uwp/xbox_session.cpp)
    # The chord layer is pure logic and is shared with the desktop self-test, so it
    # is already listed above; this is the one place the two builds have to agree
    # on it, and listing it twice would be an ODR violation rather than a warning.
    list(FIND gr2port_SOURCES "src/uwp/chords.cpp" _gr2_chords_index)
    if (_gr2_chords_index EQUAL -1)
        target_sources(gr2port PRIVATE src/uwp/chords.cpp)
    endif()
    # XAudio2 is the shim's audio output (see sdl_audio_uwp.cpp), and it needs no
    # library of its own: the onecore surface's umbrella library, WindowsApp.lib --
    # which gr2port_d3d12.cmake links for this build -- carries it.
    #
    # Naming xaudio2_9 explicitly was wrong and only showed up as a link error:
    # that import library is a desktop-SDK one, and the Windows SDK installed for a
    # WindowsStore target does not put it on the link path. Nothing is lost by
    # dropping it, because the symbols come from the umbrella.
    # (For reference, the other emulator that runs on this driver links
    # WindowsApp.lib and nothing else for the same reason.)
    message(STATUS "GR2toXBOX: SDL shim: core, video, gamepad, audio, input, iostream")
endif()

if (NOT GR2_XBOX_UWP)
    if (${CMAKE_SYSTEM_NAME} STREQUAL "FreeBSD")
        target_link_libraries(gr2port PRIVATE "/usr/lib/libusb.so")
        target_link_libraries(gr2port PRIVATE "/usr/local/lib/libuuid.so")
    else()
        target_link_libraries(gr2port PRIVATE libusb::usb)
    endif()
endif()

target_compile_definitions(gr2port PRIVATE IMGUI_USER_CONFIG="imgui/imgui_config.h")
target_compile_definitions(Dear_ImGui PRIVATE IMGUI_USER_CONFIG="${PROJECT_SOURCE_DIR}/src/imgui/imgui_config.h")

if (${CMAKE_SYSTEM_NAME} STREQUAL "Linux")
    target_link_libraries(gr2port PRIVATE uuid)
endif()

if (APPLE)
    if (NOT ENABLE_SYSTEM_VULKAN)
        # Bundle Vulkan loader and KosmicKrisp driver with the emulator.
        set_property(TARGET gr2port APPEND PROPERTY BUILD_RPATH "@executable_path")

        set(LOADER_DEST "${CMAKE_CURRENT_BINARY_DIR}/libvulkan.dylib")
        set(DRIVER_DEST "${CMAKE_CURRENT_BINARY_DIR}/libvulkan_kosmickrisp.dylib")
        set(ICD_DEST "${CMAKE_CURRENT_BINARY_DIR}/kosmickrisp_mesa_icd.json")

        add_custom_command(
            OUTPUT ${LOADER_DEST}
            DEPENDS ${VULKAN_LOADER_PATH} vulkan
            COMMAND ${CMAKE_COMMAND} -E copy ${VULKAN_LOADER_PATH} ${LOADER_DEST})
        add_custom_command(
            OUTPUT ${DRIVER_DEST}
            DEPENDS ${VULKAN_DRIVER_PATH} kosmickrisp
            COMMAND ${CMAKE_COMMAND} -E copy ${VULKAN_DRIVER_PATH} ${DRIVER_DEST})
        add_custom_command(
            OUTPUT ${ICD_DEST}
            DEPENDS ${VULKAN_ICD_PATH} kosmickrisp
            COMMAND ${CMAKE_COMMAND} -E copy ${VULKAN_ICD_PATH} ${ICD_DEST})

        add_custom_target(CopyVulkanDriver DEPENDS ${LOADER_DEST} ${DRIVER_DEST} ${ICD_DEST})
        add_dependencies(gr2port CopyVulkanDriver)
    endif()

    if (ARCHITECTURE STREQUAL "x86_64")
        # Reserve system-managed memory space.
        target_link_options(gr2port PRIVATE -Wl,-ld_classic,-no_pie,-no_fixup_chains,-no_huge,-pagezero_size,0x4000,-segaddr,TCB_SPACE,0x4000,-segaddr,SYSTEM_MANAGED,0x400000,-segaddr,SYSTEM_RESERVED,0x7FFFFC000,-segaddr,USER_AREA,0x7000000000,-image_base,0x700000000000)
    endif()

    # Replacement for std::chrono::time_zone
    target_link_libraries(gr2port PRIVATE date::date-tz epoll-shim)

    # Create and embed Info.plist
    set(INFO_PLIST_PATH ${CMAKE_CURRENT_BINARY_DIR}/src/dist/Info.plist)
    configure_file(${CMAKE_CURRENT_SOURCE_DIR}/src/dist/MacOSBundleInfo.plist.in ${INFO_PLIST_PATH})
    target_link_options(gr2port PRIVATE LINKER:-sectcreate,__TEXT,__info_plist,${INFO_PLIST_PATH})
elseif (${CMAKE_SYSTEM_NAME} STREQUAL "FreeBSD")
    target_link_libraries(gr2port PRIVATE date::date-tz epoll-shim)
endif()

if (WIN32)
    target_link_libraries(gr2port PRIVATE wepoll)
    if (NOT GR2_XBOX_UWP)
        target_link_libraries(gr2port PRIVATE mincore)
    endif()

    # wbemuuid is WMI's GUID library, and WMI is not in the onecore surface: the
    # UWP build has no WMI consumer left in it (the only one, the folder picker,
    # is already guarded), so naming the library there would ask the Store
    # package to link a desktop import library it cannot resolve.
    if (NOT GR2_XBOX_UWP)
        target_link_libraries(gr2port PRIVATE wbemuuid)
    endif()

    if (MSVC)
        target_link_libraries(gr2port PRIVATE clang_rt.builtins-x86_64.lib)
    endif()

    # -----------------------------------------------------------------------
    # Image layout: ASLR versus the fixed base
    #
    # Upstream disables ASLR and pins the image at 0x700000000000 so that its
    # preferred user-area reservation does not collide with the host process.
    # A Store/UWP package is REJECTED by the Windows Store certification and by
    # Xbox Dev Mode unless the binary is DYNAMICBASE + HIGHENTROPYVA, so the Xbox
    # build does the opposite and relies on high-entropy 64-bit ASLR instead:
    # the host modules land in 0x7FF..., well above the guest's user area, and
    # Core::AddressSpace reserves its guest ranges by querying for free memory
    # (VirtualQuery + VirtualAlloc2FromApp) rather than assuming an address.
    #
    # The Vulkan build keeps the upstream behaviour, which its allocator
    # depends on.
    #
    # /APPCONTAINER is only correct for the packaged build: it marks the image as
    # requiring an app container, and a desktop .exe launched normally would be
    # refused by the loader. The desktop D3D12 build therefore keeps DYNAMICBASE
    # and high-entropy VA (which it wants anyway, since it no longer has a fixed
    # base) but not the container flag.
    if (GR2_XBOX_UWP)
        if (MSVC)
            target_link_options(gr2port PRIVATE /DYNAMICBASE /HIGHENTROPYVA /APPCONTAINER)
        endif()
    elseif (GR2_RENDERER STREQUAL "D3D12")
        if (MSVC)
            target_link_options(gr2port PRIVATE /DYNAMICBASE /HIGHENTROPYVA)
        endif()
    else()
        # Disable ASLR so we can reserve the user area
        if (MSVC)
            target_link_options(gr2port PRIVATE /DYNAMICBASE:NO)
        else()
            target_link_options(gr2port PRIVATE -Wl,--disable-dynamicbase)
        endif()
    endif()

    # Increase stack commit area (Needed, otherwise there are crashes)
    if (MSVC)
        target_link_options(gr2port PRIVATE /STACK:0x200000,0x200000)
    else()
        target_link_options(gr2port PRIVATE -Wl,--stack,2097152)
    endif()

    # Change base image address. Only meaningful with ASLR disabled: a
    # /DYNAMICBASE image ignores /BASE, and /BASE is itself illegal in a UWP
    # package, so the Xbox build omits it entirely.
    if (NOT (GR2_XBOX_UWP OR GR2_RENDERER STREQUAL "D3D12"))
        if (MSVC)
            target_link_options(gr2port PRIVATE /BASE:0x700000000000)
        else()
            target_link_options(gr2port PRIVATE -Wl,--image-base=0x700000000000)
        endif()
    endif()
endif()

if (WIN32)
    target_sources(gr2port PRIVATE src/dist/gr2port.rc)
endif()

if (NOT MSVC)
    target_compile_options(gr2port PRIVATE -Wno-invalid-offsetof)
endif()

# Codegen items for the Linux and Windows builds; macOS keeps upstream's defaults.
if (NOT APPLE)
    # The toolchains emit stack-protector canaries by default, and they sit in hot prologues
    # and epilogues. Hardening is traded for that time. clang-cl takes the MSVC spelling.
    if (MSVC)
        target_compile_options(gr2port PRIVATE /GS-)
    else()
        target_compile_options(gr2port PRIVATE -fno-stack-protector)
    endif()
endif()

add_compile_definitions(BOOST_ASIO_STANDALONE)

target_include_directories(gr2port PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

# ---------------------------------------------------------------------------
# Vulkan-only pieces
#
# Each of these needs a Vulkan loader: the host compute shaders are compiled from
# GLSL with glslang and consumed through the Vulkan device, and the FSR module's
# backend is FidelityFX's Vulkan one. A console build has neither, so they are
# excluded rather than compiled into a backend that cannot run. Everything below
# this block is renderer-agnostic.
# ---------------------------------------------------------------------------
if (GR2_RENDERER STREQUAL "VULKAN")
    # Shaders sources
    set(HOST_SHADERS_INCLUDE ${CMAKE_CURRENT_SOURCE_DIR}/src/graphics/host_shaders)

    add_subdirectory(${HOST_SHADERS_INCLUDE})
    add_dependencies(gr2port host_shaders)
    target_include_directories(gr2port PRIVATE ${HOST_SHADERS_INCLUDE})
    include("${CMAKE_CURRENT_SOURCE_DIR}/src/graphics/gr2_fsr3/gr2_fsr3.cmake")
endif()

include("${CMAKE_CURRENT_SOURCE_DIR}/src/graphics/gr2port/gr2port.cmake")

# The Direct3D 12 backend replaces the Vulkan device/pipeline/shader compilation.
# The game-facing capture modules above are shared and stay in gr2port.cmake.
if (GR2_RENDERER STREQUAL "D3D12")
    include("${CMAKE_CURRENT_SOURCE_DIR}/src/graphics/gr2port_d3d12/gr2port_d3d12.cmake")
endif()
include("${CMAKE_CURRENT_SOURCE_DIR}/src/core/prompt_packs/prompt_packs.cmake")

# embed resources

include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/CMakeRC.cmake")
cmrc_add_resource_library(embedded-resources
        ALIAS res::embedded
        NAMESPACE res
        src/resources/icons/controller.png
        src/resources/icons/experimental.png
        src/resources/icons/folder.png
        src/resources/icons/graphics.png
        src/resources/icons/log.png
        src/resources/icons/profiles.png
        src/resources/icons/settings.png
        src/resources/icons/trophy.png
        src/resources/bronze.png
        src/resources/gold.png
        src/resources/platinum.png
        src/resources/gr2port.png
        src/resources/silver.png
        src/resources/trophy.wav)
target_link_libraries(gr2port PRIVATE res::embedded)
include("${CMAKE_CURRENT_SOURCE_DIR}/src/launcher/launcher.cmake")
include("${CMAKE_CURRENT_SOURCE_DIR}/src/core/game_check/game_check.cmake")
include("${CMAKE_CURRENT_SOURCE_DIR}/src/core/language/language.cmake")

# ImGui resources
add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/src/imgui/renderer)
add_dependencies(gr2port ImGui_Resources)
target_include_directories(gr2port PRIVATE ${IMGUI_RESOURCES_INCLUDE})


# Install rules
install(TARGETS gr2port BUNDLE DESTINATION .)

else()
    enable_testing()
    add_subdirectory(tests)
endif()

# ---------------------------------------------------------------------------
# Xbox memory budget self-test
#
# A dependency-free executable that asserts the Series X|S memory invariants.
# Built on every platform (it compiles everywhere) and run by CTest and by the
# GitHub Actions jobs, so a regression in the budget arithmetic fails CI rather
# than a console at boot.
# ---------------------------------------------------------------------------
add_executable(xbox_memory_budget_selftest
    src/tests/xbox_memory_budget_test.cpp
    src/tests/selftest_log.cpp
    src/core/uwp_memory.cpp
)
target_include_directories(xbox_memory_budget_selftest PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
# The test drives MemoryManager::ComputeMemoryRegions() and
# InstallMemoryRegions(), which live in core/memory.h; that header includes
# core/address_space.h, which uses Boost.Interval. Without this the Windows jobs
# fail to compile the test with "boost/icl/separate_interval_set.hpp: No such
# file or directory".
if (TARGET Boost::headers)
    target_link_libraries(xbox_memory_budget_selftest PRIVATE Boost::headers)
endif()
target_compile_definitions(xbox_memory_budget_selftest PRIVATE GR2_XBOX_BUDGET_SELFTEST)
# src/core/uwp_memory.cpp reaches the logger, which is spdlog+fmt based. The
# tests are "dependency-free" in the sense that they need no test framework, not
# that they need no includes: link fmt and the same spdlog interface target every
# other consumer of common/logging/log.h gets, rather than relying on a
# transitive accident. src/tests/selftest_log.cpp supplies the two symbols
# log.h requires (g_class_levels, VLog) without dragging in the file sinks and
# the emulator settings singleton that the real log.cpp needs.
if (TARGET spdlog)
    target_link_libraries(xbox_memory_budget_selftest PRIVATE spdlog::spdlog fmt::fmt)
endif()
if (GR2_XBOX_UWP)
    target_compile_definitions(xbox_memory_budget_selftest PRIVATE GR2_XBOX_UWP)
endif()

add_executable(xbox_uwp_guest_memory_selftest
    src/tests/uwp_guest_memory_test.cpp
    src/core/uwp_guest_memory.cpp
)
target_include_directories(xbox_uwp_guest_memory_selftest PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)

add_executable(xbox_guest_page_pager_selftest
    src/tests/guest_page_pager_test.cpp
    src/core/guest_page_pager.cpp
)
target_include_directories(xbox_guest_page_pager_selftest PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# The guest address-placement rule. This is the regression test for the Series S
# crash at address_space.cpp SplitRegion ("Cannot fit region into one placeholder"):
# a mapping may only be placed inside one host reservation, and the search has to
# step over a reservation boundary instead of handing back a range that crosses it.
add_executable(xbox_reserved_span_selftest
    src/tests/reserved_span_test.cpp
)
target_include_directories(xbox_reserved_span_selftest PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
# The test reads boost::icl::separate_interval_set directly, because the
# regression it guards is that container's `size()` being a cardinality (~1e12)
# rather than an interval count (3). Boost headers are header-only here, so the
# interface target gr2port links is all that is needed.
if (TARGET Boost::headers)
    target_link_libraries(xbox_reserved_span_selftest PRIVATE Boost::headers)
endif()

# The attach handoff: the regression test for the five-minute "Preparing
# shaders" hang on the Series S, where the launcher waited for a scene that had
# already been built. Header-only, no device needed: the state machine and the
# meter are values (src/graphics/gr2port_d3d12/scene_attach.h).
add_executable(xbox_scene_attach_selftest
    src/tests/scene_attach_test.cpp
)
target_include_directories(xbox_scene_attach_selftest PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# The ELF header-table bounds check: the regression test for the Series S
# std::bad_alloc that arrived before eboot.bin loaded. A header count from the
# file must be validated against the file's size before it is used to size a
# vector.
add_executable(xbox_elf_header_bounds_selftest
    src/tests/elf_header_bounds_test.cpp
    src/core/loader/elf.cpp
    src/core/file_sys/backends/host_fs.cpp
    src/common/io_file.cpp
    src/common/uwp_fs.cpp
    # io_file.cpp references Common::GetLastErrorMsg() and, on the desktop build,
    # the NtSetInformationFile function pointer that ntapi.cpp defines. gr2port
    # takes both on its own link line; the test has to name them.
    src/common/error.cpp
    src/common/ntapi.cpp
    src/tests/selftest_log.cpp
    tools/ci/link_stubs/elf_test_stubs.cpp
)
target_include_directories(xbox_elf_header_bounds_selftest PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
target_compile_definitions(xbox_elf_header_bounds_selftest PRIVATE FMT_HEADER_ONLY)
# host_fs.h holds a tsl::robin_map case-path cache and includes
# <tsl/robin_map.h> by name. gr2port gets that include directory from the
# tsl::robin_map target on its own link line; the test compiles host_fs.cpp
# directly, so it has to ask for the same thing. Without this the Windows jobs
# stop with "'tsl/robin_map.h' file not found", which is a missing include
# path, not a bad test.
if (TARGET tsl::robin_map)
    target_link_libraries(xbox_elf_header_bounds_selftest PRIVATE tsl::robin_map)
else()
    target_include_directories(xbox_elf_header_bounds_selftest PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/externals/robin-map/include
    )
endif()
if (TARGET fmt::fmt)
    target_link_libraries(xbox_elf_header_bounds_selftest PRIVATE fmt::fmt)
endif()
if (TARGET Boost::headers)
    target_link_libraries(xbox_elf_header_bounds_selftest PRIVATE Boost::headers)
endif()
# io_file.cpp's GetFileMapping() calls CreateFileMapping2 on the desktop path.
# Every desktop C++ target already links kernel32.lib by default and that is not
# enough: the symbol is exported from the onecore surface, which is why gr2port
# names mincore above. This target links almost nothing on its own, so it has to
# ask for the same thing. The UWP build takes the other branch there
# (CreateFileMappingFromApp, in WindowsApp.lib), so this is desktop-only.
if (WIN32 AND NOT GR2_XBOX_UWP)
    target_link_libraries(xbox_elf_header_bounds_selftest PRIVATE mincore kernel32)
endif()
if (TARGET SDL3::SDL3)
    target_link_libraries(xbox_elf_header_bounds_selftest PRIVATE SDL3::SDL3)
endif()

# The console-model check. Compiled against the SDK declarations in
# tools/ci/uwp_stubs, with the test supplying its own
# GetGamingDeviceModelInformation, so each console's real device id is exercised
# without a console. This is the check that would have caught "Xbox One" being
# reported on a Series S.
add_executable(xbox_hardware_tier_selftest
    src/tests/xbox_hardware_tier_test.cpp
)
target_include_directories(xbox_hardware_tier_selftest PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${CMAKE_CURRENT_SOURCE_DIR}/tools/ci/uwp_stubs
)
target_compile_definitions(xbox_hardware_tier_selftest PRIVATE GR2_XBOX_UWP)

add_executable(xbox_chords_selftest
    src/tests/xbox_chords_test.cpp
    src/tests/selftest_log.cpp
    src/uwp/chords.cpp
)
target_include_directories(xbox_chords_selftest PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
target_compile_definitions(xbox_chords_selftest PRIVATE GR2_CHORDS_SELFTEST)
if (TARGET spdlog)
    target_link_libraries(xbox_chords_selftest PRIVATE spdlog::spdlog fmt::fmt)
endif()

# The stick shaping is header-only, so the test needs nothing but the header.
add_executable(xbox_gamepad_feel_selftest
    src/tests/xbox_gamepad_feel_test.cpp
)
target_include_directories(xbox_gamepad_feel_selftest PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
target_compile_definitions(xbox_gamepad_feel_selftest PRIVATE GR2_GAMEPAD_FEEL_SELFTEST)

include(CTest)
if (BUILD_TESTING)
    add_test(NAME xbox_gamepad_feel COMMAND xbox_gamepad_feel_selftest)
    add_test(NAME xbox_reserved_span COMMAND xbox_reserved_span_selftest)
    add_test(NAME xbox_scene_attach COMMAND xbox_scene_attach_selftest)
    add_test(NAME xbox_elf_header_bounds COMMAND xbox_elf_header_bounds_selftest)
    add_test(NAME xbox_hardware_tier COMMAND xbox_hardware_tier_selftest)
    add_test(NAME xbox_memory_budget COMMAND xbox_memory_budget_selftest)
    add_test(NAME xbox_uwp_guest_memory COMMAND xbox_uwp_guest_memory_selftest)
    add_test(NAME xbox_guest_page_pager COMMAND xbox_guest_page_pager_selftest)
    add_test(NAME xbox_chords COMMAND xbox_chords_selftest)
endif()
