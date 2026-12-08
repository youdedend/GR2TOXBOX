<!--
SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
SPDX-License-Identifier: GPL-2.0-or-later
-->

# Changelog

All notable changes to GR2toXBOX are documented here. This project follows
[Semantic Versioning](https://semver.org/); the version tracks the **port**, not
the game, which stays at its own v1.11.

Because this is a console port, the entry that matters most is the one marked
**Xbox**: that is the first state in which a `.msix` built here can run on a
Series X|S.

## [Unreleased]

### Xbox — Series X|S stability & performance hardening (playbook `87802ee`)

Synced `youdedend/xbox-uwp-playbook` to `87802ee` (55 verified landmines, 33 CI
lessons) and implemented the console protections it lists that this port was
missing. Every rule below is enforced by the pre-flight audit and, where the
decision is arithmetic, by a unit test that runs on the build host.

- **`B` can no longer exit the app** (`uwp/uwp_main.cpp`): the controller's back
  button is `SystemNavigationManager::BackRequested` on Xbox, and an app that does
  not mark it handled is *closed* by the shell -- so the launcher's own B handling
  never ran (landmine #28). The handler is registered in `SetWindow`, on the ASTA
  thread that owns the CoreWindow, and dropped again in `Uninitialize`.
- **The app suspends instead of being killed** (landmine #41): `Suspending` now
  zeroes the rumble, pauses the guest, calls `IDXGIDevice3::Trim()` through the new
  `Renderer::TrimForSuspend()`, and stops the XAudio2 engine -- all *before* the
  deferral is completed, which is the deadline that matters. `Resuming` restarts
  the engine.
- **DRED is off by default and the breadcrumbs are ours** (landmine #22):
  `DeviceDesc::enable_dred` defaults to false and `ConfigureDred` asks the platform
  to *force* auto-breadcrumbs and page-fault reporting off before the device is
  created -- the per-command-list bookkeeping costs frame time on the cores the
  guest emulates on. In its place, `Blackbox::RecordSubmit` keeps a lock-free
  128-entry ring of the last submissions (frame, fence, PSO hash, pass, queue), and
  the device-failure path dumps it into the boot log before flushing. A
  `DEVICE_HUNG` report now says what the GPU had been asked to do without DRED
  being enabled at all.
- **A GPU hang ends the process cleanly** (landmines #22/#23): `DXGI_ERROR_DEVICE_HUNG`
  records the reason, flushes both log files and calls `TerminateProcess` without
  running a single D3D12 destructor, because those destructors fault inside
  `umd12ddi_arden` once the UMD is gone. `UINT64_MAX` from `GetCompletedValue()` is
  no longer read as "completed" in `device.cpp`, `command.cpp` or
  `backend_surface.cpp`; fence waits are bounded at 2 s.
- **No `ALLOW_TEARING` on a CoreWindow swapchain** (landmine #16): the flag is
  never passed on the console (`kConsoleAllowsTearing`), and VSync is toggled only
  through `Present`'s `SyncInterval`.
- **Memory pressure is handled in bands** (landmines #24/#31/#32): `Session` polls
  the process commit once a second against the console's pool, logs each band
  change, and compacts the process heap at the critical band (past 4,800 MiB of
  5,120). The allocator-side eviction half of #24/#32 is *not* wired yet and
  `docs/XBOX_LANDMINES.md` says so: `Allocator::CreateBuffer` still ignores its
  `evictable` flag, so there is nothing for a callback to evict until a
  rebuildable-resource registry exists.
- **The OS/UI core is reserved** (landmine #18): `Session::SetLocalState` enables
  the core reservation on a console and starts the periodic affinity re-walk, so
  the guest and the workers cannot starve DWM or the watchdog on a 4c/8t dev kit.
- **Logs are shareable while running** (landmine #20): every boot/crash log handle
  is opened `FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE`, so a Device
  Portal download of a live title no longer returns zero bytes.
- **The crash handler validates its stack** (landmine #39): both stack walkers
  (`src/uwp/blackbox_log.cpp` and `src/graphics/gr2port/fault_report.cpp`) check
  `RSP` against the TEB's `StackBase`/`StackLimit` before unwinding, and stop when a
  frame leaves them, instead of producing a second fault inside the reporter.
- **One `A` press is one action** (landmine #53): the launcher's edges come from
  `Uwp::Input::Latch` (strict `now && !previous`), and a screen transition consumes
  the rest of the frame -- which fixes a real double-fire where `B` closed the Debug
  page and then acted on the page underneath.
- **Safe Mode unlatches itself after 30 s of healthy frames**: a crash-loop flag
  that only clears on a clean exit never clears on a console, where the player
  leaves through the guide.

New host-testable modules: `src/uwp/xbox_guardrails.h` (fence retirement, stack
bounds, worker caps, memory bands, Safe Mode window) and `src/uwp/xbox_input_latch.h`,
with `xbox_guardrails_test.cpp` and `xbox_input_latch_test.cpp` wired into
`tools/ci/local_precheck.sh`. `scripts/xbox_preflight_audit.py` gained structural
checks for #16, #20, #22/#23, #28, #39, #41 and #53, and refuses the function-local
`static bool was[]` latch and a literal `ResizeTarget(0, 0)`.

### Fixed

- **Xbox: the launcher no longer waits five minutes for a scene that is already
  built** (`src/graphics/gr2port_d3d12/scene_attach.h`,
  `src/graphics/gr2port_d3d12/uwp/uwp_launcher.cpp`,
  `src/graphics/gr2port_d3d12/backend_surface.cpp`). On the Series S the boot log
  printed `scene renderers ready (all pipelines created)` at `t=74953ms` and then
  nothing until `t=370734ms`, when the console suspended the idle app: 295 seconds
  staring at a "Preparing shaders" banner for a scene that had been ready since
  the first of them.

  The wait loop tested `state != Working && state != Ready`, so the state that
  means *finished* was a reason to keep waiting. The state it did break on,
  `Complete`, is published inside `FinishSceneAttachment()` -- which runs after
  the loop. The loop could therefore never observe a reason to stop.

  Waiting is now one testable decision, `Attach::ClassifyAttachState()`: `Working`
  keeps presenting, `Ready` and `Complete` finish, `Failed` and (never started)
  `Idle` abort. `Idle` aborts rather than waits, because waiting for a worker that
  was never started is the same hang in a different state. `scene_attach_test.cpp`
  (35 checks, run by `local_precheck.sh` in both plain and ASan/UBSan builds)
  drives the exact sequence from the log and asserts the loop ends on `Ready` --
  and that the old rule does not.

  The attach handoff now logs a flushed breadcrumb at every step, so the next
  report of this shape says where it stopped instead of leaving a 295-second gap:
  `attach worker entered`, `attach worker exiting`, `banner loop exited`,
  `attach finish: joining the worker`, `attach finish: worker joined`,
  `PublishAttachedScene begin`, `PublishAttachedScene done`, and (in
  `Core::Emulator::Run`) `handing dump to Core::Emulator::Run`.

- **Xbox: the launcher is a 10-foot page, not a banner**
  (`src/graphics/gr2port_d3d12/uwp/uwp_launcher.cpp`, `src/uwp/xbox_ui_theme.h`).
  The shader-preparation screen printed `Folder: Preparing shad` on the TV: the
  progress sentence was passed as `DrawStatusCard`'s **folder** argument, and the
  220 px card clipped it mid-word. Three separate changes:

  * The progress line is its own page -- a real animated bar with the live count
    beside it (`Preparing shaders  42 / 185  (23%)`), clamped so the process-wide
    pipeline count can never show more than 100%, and a pulse when the build has
    no shader count to divide by. The launcher's own text never travels through a
    field named for something else, and no body text is clipped: every panel
    measures its wrapped text before it draws.
  * The page has a backdrop: Gravity Rush 2's own `sce_sys/pic1.png`, decoded once
    from the dump through `GameCheck::Files()` (so the update's copy wins) and
    drawn full-bleed under a scrim and a left-hand contrast ramp. With no dump
    selected yet -- or a dump without art -- an Art-Nouveau amber-and-indigo
    gradient with a low sun and a vignette draws instead.
  * The hierarchy is the reference's: a 60 px hero title `GRAVITY RUSH 2` with an
    accent rule (`Theme::kTitleTextPx` 48 -> 60, inside the 56-64 px range), one
    left column inside the 5% safe margins, panels headed `STATUS`, `FOLDER` and
    `LOGS OVER WI-FI` rather than a single card with three meanings, and exactly
    one bottom button-hint bar.

- **Xbox: the free-address search no longer asks for fourteen terabytes**
  (`src/core/reserved_span.h`, `src/core/memory.cpp`, `src/core/address_space.cpp`).
  The `std::bad_alloc` that survived the previous fix was not in the ELF loader at
  all: `eboot.bin` is valid. It was in `MemoryManager::SearchFree()`, the first
  time anything applied for a guest mapping. The usable address ranges come back
  as a `boost::icl::interval_set`, whose `size()` is the set's **cardinality** --
  the number of addresses it covers, ~1.1e12 for a console's three reservations --
  and not its interval count. `spans.reserve(reserved.size())` therefore asked
  the allocator for 17,591,648,124,928 bytes and threw before the first mapping.
  Three changes, each of which independently prevents it:

  - The span list is a fixed-size `std::array` (`kMaxReservedSpans`), filled by
    iterating the container, so there is no allocation left to mis-size. Nothing
    anywhere counts spans with `size()` any more.
  - `AddressSpace::GetUsableRegions()` returns a
    `boost::icl::separate_interval_set`. Two reservations that touch stay two
    intervals instead of being merged into one, which is the fact the search
    depends on: a commit cannot cross from one host reservation into another.
    The 64 KiB guard below `EarlyGuestBase` is also kept explicitly, so the low
    area and the guest arena cannot merge in the first place.
  - The VMA lookup after the span search is `FindVMA(candidate)` -- the last VMA
    at or below the address -- and not `vma_map.find(candidate)`. The map is keyed
    by base, and a searched candidate is almost never a base, so the exact-key
    lookup missed on every address inside a free VMA and the code stepped forward
    by one alignment: 327,680 iterations to cross a 5 GiB reservation.
    `src/tests/reserved_span_test.cpp` now pins all three, including the two
    container quantities read from the real `boost::icl` types.
- **Xbox: launching no longer freezes the launcher for a minute**
  (`src/graphics/gr2port_d3d12/backend_surface.cpp`, `presenter.h`,
  `uwp/uwp_launcher.cpp`, `uwp/blackbox_log.cpp`). Attaching the scene -- the 185
  D3D12 scene, UI and post pipeline states -- ran as one blocking call on the
  ApplicationView ASTA thread, the only thread that pumps CoreWindow and presents.
  In the hardware log that was 12.1 s to 74.9 s: the launcher could not draw or
  accept input for over a minute. The work is now a job. The cheap part (arenas,
  residency, scene slot) still happens on the calling thread; the renderer starts
  run on a worker; the launcher's own loop keeps pumping and presents a
  "Preparing shaders (N/185)" frame every 16 ms until the worker is done, then
  publishes the scene. Progress is read from the atomic pipeline counter, so no
  lock is taken across the long part and no unsafe container is read concurrently.

- **Xbox: the ELF header tables are bounds-checked before they are allocated**
  (`src/core/loader/elf.cpp`, `src/core/loader/elf.h`, `src/core/module.cpp`).
  On the Series S run the game died of `std::bad_alloc` between the last
  `np_handler` line and the first `Loading module ... to ...` line. That line is
  emitted *inside* the `Module` constructor, so the allocation happened while the
  very first module -- `eboot.bin` -- was being constructed, before its memory was
  reserved and before any segment was read. `Elf::Open()` sized two vectors from
  counts read straight out of the file (`e_phnum`, `e_shnum`, both `u16`) and did
  it before the file was known to contain that many entries. Both tables are now
  checked against the file's real size first, a short read is reported rather than
  silently truncated, and a module whose header tables could not be read is
  refused with a message naming the counts instead of being loaded with a
  zero-sized image. `src/tests/elf_header_bounds_test.cpp` reproduces it: a 4 KiB
  file claiming 65,535 section headers previously asked for 4.2 MB and now logs
  and returns.
- **Xbox: guest mappings are placed inside one host reservation**
  (`src/core/reserved_span.h`, `src/core/memory.cpp`,
  `src/core/address_space.cpp`). On the Series S run `Game:Main` asked for
  991 MiB of direct memory, the address search answered with an address whose
  free area ran from the 5 GiB guest arena to the end of the user area, and the
  range crossed the boundary between two reservations:
  `address_space.cpp SplitRegion: Cannot fit region into one placeholder`.
  `SearchFree()` now walks the reservations directly and steps over a boundary
  inside a free area instead of returning a range that crosses it, and
  `SplitRegion()` reports such a range to the caller instead of asserting.
  `src/tests/reserved_span_test.cpp` reproduces the log's exact addresses.
- **Xbox: the flexible pool is sized for what the game asks for**
  (`src/core/uwp_memory.h`). The console split was 2,688 MiB direct + 512 MiB
  flexible, but GR2 needed over 512 MiB of flexible memory for its modules alone
  and then asked for 255 MiB and 160 MiB more, while direct memory had only been
  asked for 1,406 MiB. The split is now **2,176 MiB direct + 1,024 MiB
  flexible**; the budget self-test carries the log's numbers.
- **Xbox: Series S no longer reports as an Xbox One**
  (`src/uwp/xbox_hardware_tier.h`). Every `case` label in the model switch was
  `#ifdef`-guarded on the SDK's own constant, and the SDK in use does not define
  them, so every console fell into `default`. The device ids are now `uint32_t`
  constants (synced from the playbook), and
  `src/tests/xbox_hardware_tier_test.cpp` exercises each console's real id --
  the header was previously never compiled by a host check at all.
- **Xbox: the release bundle carries only what a console needs**
  (`scripts/ci/package_msix.ps1`). The downloadable zip is the signed `.msix`,
  its `.cer`, any required framework dependency and the quickstart. Symbols and
  the symbolication helper are now their own CI artifact, and the build fails if
  a `.pdb` or `.map` reaches the download.

### Added

- **Strict W^X guest execution** (`src/core/uwp_wx.*`). Guest code is committed
  `PAGE_READWRITE`, relocated and patched there, flushed, then sealed
  `PAGE_EXECUTE_READ`. `PAGE_EXECUTE_READWRITE` is never requested on a console
  build. Lazily patched instructions reopen one page and reseal it under the
  module lock. The desktop build runs the same lifecycle, so CI exercises it.
- **5,120 MiB console memory budget** (`src/core/uwp_memory.*`): guest commit
  clamped to 3,200 MiB (**direct 2,176 + flexible 1,024** -- see the Series S
  entry below), Direct3D 12 heap capped at 1,200 MiB with LRU eviction at
  80%/90%, process target under 4,600 MiB. The backing section is sized from the
  console ceiling instead of the ~8.25 GiB PS4 Pro devkit total, which is what
  makes the first `SEC_COMMIT` succeed.
- **AppContainer Win32 shims** (`src/core/uwp_win_compat.h`): one typed surface
  over `VirtualAlloc2FromApp`, `MapViewOfFile3FromApp`, `CreateFileMappingFromApp`
  and `VirtualProtectFromApp`, used by the address space on both platforms.
- **No subprocesses on Xbox**: `Emulator::Relaunch` refuses under
  `GR2_XBOX_UWP` and points at the in-process hand-off, replacing `CreateProcessW`
  which an AppContainer cannot call. `SetPriorityClass`, `SetErrorMode` and the
  `ntdll` version probe are desktop-only; the address space uses a fixed,
  conservative user area on a console, where the Windows-11-22H2 workaround it
  probes for does not apply.
- **Direct3D 12 backend foundation** (`src/graphics/gr2port_d3d12/`):
  `ID3D12Device8` on Feature Level 12_1, DIRECT and COMPUTE queues, a timeline
  fence, a flip-model swapchain for both HWND and CoreWindow, and color-space
  handling including HDR.
- **Unified Bindless Arena** resolving the port's largest shader obstacle: GLSL
  `buffer_reference` 64-bit GPU pointers have no HLSL equivalent. They become
  `{ arena, uint32 offset }` pairs into one `ByteAddressBuffer`, addressed through
  the SM 6.6 `ResourceDescriptorHeap[]`. The 32-bit offset is exact, not a
  compromise: the console budget keeps all GPU memory under 4 GiB, and the
  narrower address arithmetic is faster on GCN.
- **`gl_BaseInstance` replacement**: the draw index arrives as a root constant
  (`b0, space0`) and inline in the `ExecuteIndirect` command signature.
- **Bindless descriptor heaps** (65,536 SRV/UAV, 256 samplers) with null
  descriptors so a missing binding cannot fault.
- **D3D12MA integration** (vendored v3.0.1, MIT) behind the console heap budget,
  refusing an allocation before D3D12 would fail to commit it — a failed commit
  inside an AppContainer leaves the device unable to commit the next one.
- **Offline HLSL SM 6.6 pipeline** (`cmake/GR2D3D12Shaders.cmake`): `dxc -T
  <stage>_6_6 -HV 2021 -O3 -WX -Qstrip_reflect` into embedded DXIL headers.
  Warnings are errors, stage inference is validated at configure time, and a
  missing compiler is a configure-time failure rather than a shaderless build.
- **Shared HLSL headers** replacing upstream's shared GLSL: `arena.hlsli`
  (buffer_reference replacement, half/unorm unpacking), `vertex.hlsli` (vertex
  pulling and skinning), `scene.hlsli` (Draw/Material/Decal packets,
  `base_instance`). First ported stage: `world.vert`.
- **Shader coverage checker** (`tools/shaders/check_shader_coverage.py`), so the
  port's progress is measured rather than claimed.
- **Xbox UWP package** (`uwp/Package.appxmanifest`, `uwp/Assets/`): x64-only
  `Windows.Universal` manifest declaring `Game`, with `codeGeneration` (execute
  permission), `broadFileSystemAccess` (USB dumps), `internetClient(Server)`,
  `privateNetworkClientServer`, `documentsLibrary`, `picturesLibrary` and
  `removableStorage`. Tile, splash and store logos generated from the project
  icon.
- **Controller chord layer** (`src/uwp/chords.*`): Xbox buttons stand in for the
  DualShock 4's touchpad and motion sensors, which the pad lacks. View+LB/RB/B
  select Lunar/Jupiter/Normal style, View+L3 holds Panther, View+Y drives motion
  tilt from the right stick, and View+D-Pad produces touchpad flicks — disabled by
  default, because the D-Pad is the game's own photo-mode, map, gesture and
  first-person input. Chords swallow the buttons they borrow.
- **MSIX CI/CD** (`.github/workflows/build-xbox-uwp.yml`): five jobs —
  source guard, info, Windows D3D12 build, UWP MSIX build
  (`makepri` → `makeappx` → `signtool verify`) and release. Publishes
  `GR2port-XboxSeriesXS-UWP.zip` (`.msix` + `.cer` + quick start) and writes a
  job summary whose one instruction is *change App type to Game*.
- **Signing tooling** (`scripts/ci/`): ephemeral self-signed certificate or
  secrets-supplied one, with an assertion that the subject equals the manifest's
  `Identity Publisher` — checked before `signtool`, which otherwise reports the
  mismatch as an opaque `0x8007000B`. Only the public `.cer` is published.
- **Documentation**: `README.md` (perf matrix, chord table, clean-room
  disclaimer), `docs/XBOX_DEV_MODE_GUIDE.md`, `docs/ARCHITECTURE_D3D12_UWP.md`,
  `docs/BUILDING_FROM_SOURCE.md`, `docs/TROUBLESHOOTING.md`, `docs/PORT_STATUS.md`
  and `CONTRIBUTING.md`/`SECURITY.md` plus issue and PR templates.
- **Tests**: `xbox_memory_budget` (16 assertions desktop, 20 console) and
  `xbox_chords` (25 assertions), both dependency-free and run by CTest.

### Changed

- **`/DYNAMICBASE /HIGHENTROPYVA /APPCONTAINER`** replace upstream's
  `/DYNAMICBASE:NO` + `/BASE:0x700000000000` on the Xbox target. A UWP package is
  rejected without dynamic base and high-entropy VA, and an explicit image base is
  illegal — so this target deliberately diverges from upstream.
- `GR2_RENDERER` (`VULKAN`/`D3D12`) and `GR2_XBOX_UWP` CMake options, with hard
  errors for impossible combinations (`GR2_XBOX_UWP` without D3D12, or without
  `CMAKE_SYSTEM_NAME=WindowsStore`).
- Reverse-Z is uniform everywhere: `[1,0]` depth with
  `D3D12_COMPARISON_FUNC_GREATER`, matching upstream's `VK_COMPARE_OP_GREATER`.

### Removed

- The hardcoded `github.repository == 'junminlee2004/GR2port'` guard in
  `build.yml`, which silently disabled releases on every fork.

### Known limitations

- **Not yet playable on a console.** Direct3D 12 frame graph, the UWP
  `IFrameworkView` shell and audio are not written, and 183 of 184 shader stages
  remain to port. See [docs/PORT_STATUS.md](docs/PORT_STATUS.md) for the live
  number and the order of work.

## [0.0.1] — Phase 0 audit

### Added

- Initial import of [GR2port](https://github.com/junminlee2004/GR2port) at
  `49f763a72f0079a4502c2aa76d6147fee353b065` (2026-11-14), preserving its
  GPL-2.0 license, `LICENSES/` and `REUSE.toml`.
- `docs/IMPLEMENTATION_PLAN.md`: the portability audit and the seven hard
  constraints (C1–C7) that shape every later commit.
- `tools/ci/check_no_game_data.sh`, the source guard that makes "no copyrighted
  binaries in the repository" a structural guarantee rather than a promise.
