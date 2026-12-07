# Console UI design

The Xbox package has two surfaces a player sees: the launcher, and the in-game lifecycle
overlay (controller disconnected, paused after the console resumes). Both draw from the
same tokens in [`src/uwp/xbox_ui_theme.h`](src/uwp/xbox_ui_theme.h), so a colour is
decided in one place and neither surface uses ImGui's default chrome.

## Palette: Gravity Rush 2

A night sky over a gold-lit city. Indigo is the ground, gold is the one accent, and the
only other saturated colours are the Xbox pad's own face-button colours and the two
status colours.

| Token | Value | Used for |
| --- | --- | --- |
| `bg` | `#111428` | page background, the dim behind the overlay |
| `surface` | `#1B203D` | cards |
| `surface_elevated` | `#252B52` | raised controls |
| `border` | `#343C6E` | card borders, separators |
| `accent` | `#F2B63D` | title, the log URL, the overlay's heading |
| `accent_soft` | `#F2B63D` @ 18% | fill behind the focused row |
| `text_primary` | `#F5F2EB` | body text |
| `text_muted` | `#A7B0D0` | secondary text, the console model |
| `danger` | `#E5484D` | errors |
| `success` | `#3DDC84` | confirmation |
| `focus_ring` | `#FFD166` | the D-Pad's focus ring |

Pad glyphs keep the console's colours so a hint reads the same as everywhere else on the
system: A `#3DDC84`, B `#E5484D`, X `#4C8DFF`, Y `#F2B63D`, Menu/View `#D7DBEA`.

Contrast (WCAG 2.x ratio), measured against what the text actually sits on:

| Text | On | Ratio |
| --- | --- | --- |
| `text_primary` `#F5F2EB` | `bg` `#111428` | 16.3 : 1 |
| `text_primary` `#F5F2EB` | `surface` `#1B203D` | 14.2 : 1 |
| `text_muted` `#A7B0D0` | `surface` `#1B203D` | 7.4 : 1 |
| `accent` `#F2B63D` | `bg` `#111428` | 10.0 : 1 |
| `bg` `#111428` (glyph) | A `#3DDC84` | 10.2 : 1 |
| `bg` `#111428` (glyph) | Y `#F2B63D` | 10.0 : 1 |
| `bg` `#111428` (glyph) | X `#4C8DFF` | 5.7 : 1 |
| `bg` `#111428` (glyph) | B `#E5484D` | 4.6 : 1 |

All are above the 4.5 : 1 floor.

## Layout

- **Canvas.** The launcher draws on a 1920x1080 canvas, which the relay scales to
  whatever the console's render target is. The in-game overlay works in the game's
  1280x720 canvas and scales every size from the launcher's by `DisplaySize.y / 1080`.
- **Safe area.** 5% on every side: 96 px horizontally, 54 px vertically. Nothing is
  placed outside it.
- **One page.** A borderless full-screen window: title block, status card, action list,
  and the hint bar. No ImGui title bars, scrollbars or borders.
- **Focus.** The D-Pad moves a gold ring between rows; A activates the focused row.
  Every action is also a direct shortcut (X browse, Y rescan, Menu launch, View logs), and
  the hint bar shows those. From the top of the list nothing is more than three presses
  away.
- **Hint bar.** One bar, bottom-left inside the safe area, 22 px text, a coloured badge
  per button.

## Type

Noto Sans, rasterised at the size it is drawn at (no runtime scaling):

| Role | Size on the 1920x1080 canvas |
| --- | --- |
| Title | 48 px |
| Body, action rows | 26 px |
| Hint bar | 22 px |

The launcher does not load the CJK fallback: its own text is English, and the fallback
would turn the first frame's atlas build into seconds of work. The in-game overlay uses
the game's fonts, whose 32 px raster the 48 px title lands on exactly.

## Stick and trigger feel

Both sticks are shaped once, in the SDL pad shim, before anything else sees them
(`xbox::input::ApplyRadialDeadZone`, inner 0.14, outer 0.96, exponent 1.6). The output is
a vector inside the unit circle: a resting or worn stick reads exactly zero, a full push
reads full, the dead zone is round rather than a cross, and the transition out of it
starts at zero. A full diagonal is a unit vector, so a diagonal run is not faster than a
straight one, and a camera turned on the diagonal moves at 0.707 per axis rather than the
pad's per-axis reading. Those three constants are the ones to adjust if the camera feels
slow on the diagonal in the hardware test.

Triggers are reported at full 0..1 resolution and drive the pad's impulse triggers along
with the two motors, so every motor the pad has is used.

## Deliberately not applied yet

`xbox::hw::DetectConsoleTier()` runs at start-up, and the detected model and its
recommended preset are written to the boot log and shown in the launcher's header. The
preset is **not** pushed into the emulator's render settings: changing the internal
resolution or the vblank rate is a behaviour change that needs a console to judge, and
the next hardware test is the place for it.
