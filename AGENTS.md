# Working on GR2toXBOX

## MANDATORY PRE-TASK PLAYBOOK SYNC (Before Every Task)

Before starting ANY new task or code change:

1. Check the latest commit on `https://github.com/youdedend/xbox-uwp-playbook` (`main`), e.g. via `git ls-remote https://github.com/youdedend/xbox-uwp-playbook.git refs/heads/main` or `gh api repos/youdedend/xbox-uwp-playbook/commits/main --jq '.sha'`.

2. Compare it against the last synced SHA recorded in `.xbox_playbook_sha` (or your previous check).

3. If there are NEW commits: fetch/read the changed files (`git log` / diff on `xbox-uwp-playbook`), update local `scripts/xbox_preflight_audit.py` and `docs/XBOX_LANDMINES.md` if changed, save the new SHA to `.xbox_playbook_sha`, and apply any new rules before writing code.

4. If the SHA is unchanged, skip re-reading and proceed immediately.

---

## Mandatory pre-task playbook sync

Before starting **any** new task, check the playbook this port is built from:

```bash
git ls-remote https://github.com/youdedend/xbox-uwp-playbook.git refs/heads/main
# or: gh api repos/youdedend/xbox-uwp-playbook/commits/main --jq '.sha'
cat .xbox_playbook_sha          # the commit this repo is synced to
```

If `main` has moved, inspect the diff (`SKILL.md`, `references/`, `templates/`,
`scripts/`) and, when it touches them, sync the files that live here:

| Playbook file | This repo |
| --- | --- |
| `scripts/xbox_preflight_audit.py` | `scripts/xbox_preflight_audit.py` |
| `docs/XBOX_LANDMINES.md` | `docs/XBOX_LANDMINES.md` |
| `templates/xbox_hardware_tier.h` | `src/uwp/xbox_hardware_tier.h` |
| `templates/xbox_safe_mode.h` | `src/uwp/xbox_safe_mode.h` (the 30 s healthy window is applied by `Session`) |

The guards that came out of the sync are enforced, not just documented:
`scripts/xbox_preflight_audit.py` fails a tree without a handled
`BackRequested`, without `IDXGIDevice3::Trim` on the suspend path, without
`FILE_SHARE_DELETE` on a log handle, or with a `GetCompletedValue()` comparison
that does not handle `UINT64_MAX`, and `src/tests/xbox_guardrails_test.cpp`
pins the arithmetic behind each one.

Then record the new commit in `.xbox_playbook_sha`, re-run the scorecard and the
host pre-check, and say so in the commit message. A playbook commit that only
changes prose still moves the stamp; only the three files above are ever copied
in verbatim, and everything else is adopted deliberately rather than wholesale.

> **Read [`docs/XBOX_LANDMINES.md`](docs/XBOX_LANDMINES.md) before changing anything that
> ships in the Xbox package** (UWP entry, D3D12 backend, memory, input, audio, manifest,
> CI). Every entry is a failure that was seen on a real Xbox Series X|S in Dev Mode, not
> a guess.

## Checks that must stay green

```bash
python3 scripts/xbox_preflight_audit.py --root . --manifest uwp/Package.appxmanifest --scorecard
bash tools/ci/local_precheck.sh          # host pre-check: needs the submodules in externals/
```

The audit enforces Gates A/B/C and the landmines by reading the source; a line that
contains `xbox-audit-ignore` is skipped, and the marker must say why the line is not a
defect in the Xbox package. The pre-check compiles and runs everything that can be
checked without a Windows SDK, including the UWP-only sources against the strict
declarations in `tools/ci/uwp_stubs/`. Neither replaces a green
`.github/workflows/build-xbox-uwp.yml` run, which is the only place the real SDK, the
linker, the import audit and the MSIX packaging are exercised.

## Rules for the Xbox package

- **Never request a page that is both writable and executable.** Guest code is committed
  read/write, populated, flushed and sealed read/execute through `Core::Wx`. The
  container refuses the combined protection outright.
- **File access goes through the `*FromApp` calls** (`src/common/uwp_fs.*`,
  `<fileapifromapp.h>`). `CreateFileW`, `FindFirstFileExW` and `std::filesystem` iterators
  are desktop-only and fail with `ERROR_ACCESS_DENIED` on USB under AppContainer.
- **No desktop imports.** The import audit (`tools/ci/check_uwp_imports.py`) runs on the
  built `.exe`; `user32`, `gdi32`, `advapi32`, `d3d11`, the dynamic CRT and friends fail it.
- **The manifest is schema-ordered**: `Identity`, `Properties`, `Dependencies`,
  `Resources`, `Applications`, `Capabilities`, and inside `Capabilities` the plain and
  `uap:` capabilities come before the `rescap:` ones.
- **Signing uses the committed `xbox/dev-signing.pfx`.** A package signed with a new
  certificate cannot install over the old one, and uninstalling wipes `LocalState`.
  The version is `1.0.<github.run_number>.0`, so each build is newer than the last.
- **One boot logger.** `src/uwp/blackbox_log.*` already writes `gr2toxbox_boot.log`,
  `gr2toxbox_prev.log` and `gr2toxbox_crash.log` to `LocalState` with a flush per line.
  Do not add a second one.

## Where the console-specific code lives

| Area | Path |
| --- | --- |
| Entry point, app-model suspend/resume | `src/graphics/gr2port_d3d12/uwp/uwp_main.cpp` |
| Launcher (10-foot UI, discovery, Safe Mode, log server) | `src/graphics/gr2port_d3d12/uwp/uwp_launcher.cpp` |
| Lifecycle: crash-loop guard, pause, disconnect overlay | `src/uwp/xbox_session.*` |
| Console guard arithmetic (fence, stack bounds, worker caps, memory bands, Safe Mode window) | `src/uwp/xbox_guardrails.h` |
| Launcher input latch (strict rising edge, per-frame consume) | `src/uwp/xbox_input_latch.h` |
| Pad, chords, audio (SDL3 shim) | `src/uwp/sdl3_shim/` |
| Console boot hand-off | `src/graphics/gr2port_d3d12/uwp/console_boot.h`, `src/GR2port.cpp` |
| Design tokens and UI rules | `DESIGN.md`, `src/uwp/xbox_ui_theme.h` |

## What not to do while the next hardware test is pending

The emulator core, the recompiler and the GPU internals are being validated on a console
in steps. Do not restructure them to make a check pass; add the missing behaviour beside
them and leave the existing path alone.
