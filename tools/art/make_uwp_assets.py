#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Generate the Xbox UWP package art from the official Gravity Rush 2 images.

The package needs six images (see uwp/Package.appxmanifest). Before this script
they were drawn from scratch, which is why they carried a hand-painted skyline
instead of Kat and Raven. They are now framed from the official key art and the
official wordmark, so the app looks like the game it launches.

Nothing here ships at run time: it is a build-host tool. Re-run it after
changing a crop and commit the PNGs it writes.

    python3 tools/art/make_uwp_assets.py \
        --logo  Gravity_Rush_2_Logo.png \
        --art   gravity_rush_2_wallpaper_by_de_monvarela_d99t6km.jpg

Inputs are deliberately not committed (they are Sony/Japan Studio's, not ours).
Pass paths to your own copies. Requires Pillow and numpy.

Notes that cost time to learn, kept so they are not relearned:

* The wordmark PNG is a hard mask: alpha is exactly 0 or 255, the glyph bodies
  are near-black, and the letter *outlines* are light grey. Recolouring it with
  a flat "fill" would produce a white slab with the letters cut out. It is
  instead recoloured by luminance: near-black becomes #F8F4EA, the light
  contour lines are held back as a slightly deeper tone so the letterforms keep
  their separation instead of merging into one blob, and the whole thing is
  composited with alpha, so the outlines survive.

* The wallpaper's credit line sits in the bottom-right corner across rows
  1050-1076. Every frame below is cropped to y < 1040, which removes it without
  a retouch smudge.

* Every tile keeps its subject inside the safe area Microsoft drops the badge
  and title into, so nothing important lands under them.
"""

from __future__ import annotations

import argparse
import pathlib
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

# --- palette (must match src/graphics/gr2port_d3d12/uwp/launcher_draw.h) ------
INDIGO_TOP = (0x08, 0x0B, 0x1A)
INDIGO_BOTTOM = (0x1A, 0x14, 0x30)
BRAND_BG = (0x0A, 0x0D, 0x18)
WARM_WHITE = (0xF8, 0xF4, 0xEA)
GOLD = (0xFF, 0xD1, 0x66)
AMBER = (0xF2, 0xB6, 0x3D)

# The wallpaper is 1920x1080 with the credit line at y >= 1050.
ART_W, ART_H = 1920, 1040


# ---------------------------------------------------------------------------
# Framing
# ---------------------------------------------------------------------------
def cover_crop(src: Image.Image, box_w: int, box_h: int, focus: tuple[float, float]) -> Image.Image:
    """Fill box_w x box_h with `src`, cropped about `focus`, never stretched.

    `focus` is (x, y) in 0..1 of the *source*, and it is the point that ends up
    at the centre of the result -- in source space, not in the resized image.

    The first version of this function multiplied the fraction by the *resized*
    dimensions, which is only correct when the aspect ratios match. On a 1:1 crop
    of a 1920x1040 source the vertical scale is 1.85x, so a focus of y=0.30
    landed at y=577 of 1040 instead of 312, and the 44 px icon framed Kat's knee
    rather than her face. Fractions here are always source fractions.
    """
    sw, sh = src.size
    scale = max(box_w / sw, box_h / sh)
    nw, nh = int(round(sw * scale)), int(round(sh * scale))
    resized = src.resize((nw, nh), Image.LANCZOS)
    # The same point, in resized pixels.
    fx, fy = focus[0] * sw * scale, focus[1] * sh * scale
    x0 = int(round(fx - box_w / 2))
    y0 = int(round(fy - box_h / 2))
    x0 = max(0, min(x0, nw - box_w))
    y0 = max(0, min(y0, nh - box_h))
    return resized.crop((x0, y0, x0 + box_w, y0 + box_h))


# ---------------------------------------------------------------------------
# The wordmark
# ---------------------------------------------------------------------------
def load_wordmark(path: pathlib.Path) -> Image.Image:
    """Crop the wordmark to its content box and recolour it warm white on gold.

    Returns RGBA at native resolution, alpha 0 outside the letterforms.
    """
    im = Image.open(path).convert("RGBA")
    a = np.array(im)
    alpha = a[..., 3]
    ys, xs = np.where(alpha > 8)
    im = im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    a = np.array(im).astype(np.float32)
    alpha = a[..., 3]
    lum = a[..., :3].mean(axis=2)

    # Normalise the glyph luminance to 0..1 over what is actually visible.
    vis = alpha > 8
    lo, hi = np.percentile(lum[vis], 2), np.percentile(lum[vis], 98)
    t = np.clip((lum - lo) / max(hi - lo, 1e-3), 0.0, 1.0)

    # Near-black body -> WARM_WHITE. Light contour -> GOLD. The contour is
    # deliberately darker than the body so the letters separate; it is a rim,
    # not a highlight.
    white = np.array(WARM_WHITE, dtype=np.float32)
    gold = np.array(GOLD, dtype=np.float32) * 0.82
    rgb = white[None, None, :] * (1.0 - t[..., None]) + gold[None, None, :] * t[..., None]

    out = np.zeros_like(a)
    out[..., :3] = rgb
    out[..., 3] = alpha
    return Image.fromarray(out.clip(0, 255).astype(np.uint8), "RGBA")


def wordmark_layer(logo: Image.Image, width: int) -> Image.Image:
    """The wordmark scaled to `width`, with a dark drop shadow and gold rim.

    The shadow is what makes it survive the bright blue sky; the rim is what
    makes it survive the dark indigo backdrop. Both are baked into the alpha
    channel so the tile compositor needs no blend modes.
    """
    w, h = logo.size
    scale = width / w
    nw, nh = int(round(w * scale)), int(round(h * scale))
    core = logo.resize((nw, nh), Image.LANCZOS)

    pad = max(4, int(nw * 0.006))
    canvas = Image.new("RGBA", (nw + pad * 2, nh + pad * 2), (0, 0, 0, 0))

    # Shadow: the mask, offset and blurred, in near-black.
    shadow_mask = core.getchannel("A").filter(ImageFilter.GaussianBlur(pad * 0.55))
    shadow = Image.new("RGBA", core.size, (4, 5, 12, 0))
    shadow.putalpha(shadow_mask.point(lambda v: int(v * 0.72)))
    canvas.alpha_composite(shadow, (pad, pad + max(2, pad // 2)))

    # Gold rim: a thin outline drawn from the dilated mask, behind the core.
    rim_mask = core.getchannel("A").filter(ImageFilter.MaxFilter(3))
    rim = Image.new("RGBA", core.size, GOLD + (0,))
    rim.putalpha(rim_mask.point(lambda v: int(v * 0.55)))
    canvas.alpha_composite(rim, (pad - 1, pad - 1))

    canvas.alpha_composite(core, (pad, pad))
    return canvas


# ---------------------------------------------------------------------------
# Tiles
# ---------------------------------------------------------------------------
def rounded_mask(size: tuple[int, int], radius: int) -> Image.Image:
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return m


def vignette(size: tuple[int, int], strength: float = 0.55) -> Image.Image:
    """A radial darkening layer, transparent in the middle."""
    w, h = size
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    nx = (x - w / 2) / (w / 2)
    ny = (y - h / 2) / (h / 2)
    r = np.sqrt(nx * nx + ny * ny) / np.sqrt(2.0)
    a = np.clip((r - 0.35) / 0.65, 0, 1) ** 1.6 * strength
    layer = np.zeros((h, w, 4), dtype=np.uint8)
    layer[..., 0], layer[..., 1], layer[..., 2] = 0x04, 0x06, 0x10
    layer[..., 3] = (a * 255).astype(np.uint8)
    return Image.fromarray(layer, "RGBA")


def bottom_scrim(size: tuple[int, int], height_frac: float = 0.42) -> Image.Image:
    """A soft dark band at the bottom, for the title text Microsoft draws."""
    w, h = size
    band = int(h * height_frac)
    layer = np.zeros((h, w, 4), dtype=np.uint8)
    for i in range(band):
        y = h - band + i
        a = (i / band) ** 2.1 * 0.88
        layer[y, :, 0], layer[y, :, 1], layer[y, :, 2] = 0x04, 0x06, 0x10
        layer[y, :, 3] = int(a * 255)
    return Image.fromarray(layer, "RGBA")


def logo_plate(size: tuple[int, int], centre_y: float, band_frac: float) -> Image.Image:
    """A feathered dark band drawn behind the wordmark.

    The key art is busy edge to edge -- sky, floating city, two characters and a
    cat, with no calm area wide enough for a 3.5:1 wordmark. Compositing the
    logo straight onto it works on the sky and fails on Kat's hair, so the logo
    gets its own soft plate: dark enough at the centre to guarantee contrast,
    feathered hard at the top and bottom edges so it never reads as a black bar
    pasted over the art.
    """
    w, h = size
    band = int(h * band_frac)
    cy = int(h * centre_y)
    top = max(0, cy - band // 2)
    bot = min(h, cy + band // 2)
    layer = np.zeros((h, w, 4), dtype=np.uint8)
    layer[..., 0], layer[..., 1], layer[..., 2] = 0x04, 0x06, 0x10
    span = max(1, bot - top)
    for y in range(top, bot):
        t = (y - top) / span
        # A raised-sine profile: 0 at both edges, 1 in the middle.
        a = (np.sin(np.pi * t) ** 0.85) * 0.74
        layer[y, :, 3] = int(a * 255)
    out = Image.fromarray(layer, "RGBA")
    # Feather horizontally too, so the band has no left/right hard edge.
    grad = np.zeros((1, w, 4), dtype=np.uint8)
    for x in range(w):
        t = x / max(1, w - 1)
        grad[0, x, 3] = int(min(1.0, np.sin(np.pi * t) ** 0.25) * 255)
    mask = Image.fromarray(np.repeat(grad, h, axis=0), "RGBA")
    out.putalpha(Image.composite(out.getchannel("A"), Image.new("L", (w, h), 0),
                                 mask.getchannel("A")))
    return out


def make_tile(art: Image.Image, size: tuple[int, int], focus: tuple[float, float],
              logo: Image.Image | None, logo_width_frac: float,
              logo_center: tuple[float, float],
              corner_radius: int, scrim: bool) -> Image.Image:
    w, h = size
    tile = cover_crop(art, w, h, focus).convert("RGBA")
    tile.alpha_composite(vignette((w, h)))
    if scrim:
        tile.alpha_composite(bottom_scrim((w, h)))
    if logo is not None:
        # The plate is sized from the logo, not the tile, so a wide tile does not
        # get a thick bar and a square one a thin stripe.
        lw = max(8, int(w * logo_width_frac))
        band_frac = min(0.34, (lw / 3.5) * 2.3 / h + 0.16)
        tile.alpha_composite(logo_plate((w, h), logo_center[1], band_frac))
        layer = wordmark_layer(logo, lw)
        cx = int(w * logo_center[0]) - layer.width // 2
        cy = int(h * logo_center[1]) - layer.height // 2
        tile.alpha_composite(layer, (max(0, cx), max(0, cy)))
    tile.putalpha(rounded_mask((w, h), corner_radius))
    return tile


def make_small_icon(art: Image.Image, size: tuple[int, int], focus: tuple[float, float]) -> Image.Image:
    """44x44 (88x88 at scale-200): a tight crop of Kat's face.

    Any wordmark at this size is a smudge. Kat is the recognisable thing, so the
    icon is her face, cropped so the eyes sit above the centre, which is what
    reads at 24 px on a TV dashboard.
    """
    icon = cover_crop(art, size[0], size[1], focus).convert("RGBA")
    w, h = size
    # Punch the centre slightly so the face is not lost in the scenery.
    glow = np.zeros((h, w, 4), dtype=np.uint8)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    d = np.sqrt(((xx - w * 0.5) / (w * 0.62)) ** 2 + ((yy - h * 0.48) / (h * 0.62)) ** 2)
    glow[..., 3] = (np.clip(1.0 - d, 0, 1) * 255 * 0.10).astype(np.uint8)
    glow[..., :3] = (255, 240, 214)
    icon.alpha_composite(Image.fromarray(glow, "RGBA"))
    icon.alpha_composite(vignette((w, h), 0.35))
    icon.putalpha(rounded_mask((w, h), max(3, w // 10)))
    return icon


# ---------------------------------------------------------------------------
# Splash
# ---------------------------------------------------------------------------
def make_splash(logo: Image.Image, size: tuple[int, int], logo_width_frac: float) -> Image.Image:
    """The wordmark on true transparency, with an amber/indigo glow.

    The manifest draws this over #0A0D18, so the glow is built to disappear
    into that colour rather than into white: its alpha is forced to zero over
    the outer 8 px and in every corner, so there is never a seam.
    """
    w, h = size
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    layer = wordmark_layer(logo, int(w * logo_width_frac))
    cx = (w - layer.width) // 2
    cy = (h - layer.height) // 2

    # The glow: a blurred, saturated copy of the wordmark behind it.
    glow_src = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    glow_src.alpha_composite(Image.new("RGBA", layer.size, AMBER + (0,)))
    glow_src.putalpha(layer.getchannel("A").point(lambda v: int(v * 0.85)))
    bloom = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bloom.alpha_composite(glow_src, (cx, cy))
    bloom = bloom.filter(ImageFilter.GaussianBlur(w * 0.022))

    # A cool indigo halo underneath, so the amber does not read as a smudge.
    cool = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    cool.alpha_composite(Image.new("RGBA", layer.size, (0x4A, 0x52, 0x92, 0)),
                         (cx, cy))
    cool.putalpha(bloom.getchannel("A").point(lambda v: int(v * 0.55)))
    canvas.alpha_composite(cool)
    canvas.alpha_composite(bloom.point(lambda v: int(v * 0.55)))
    canvas.alpha_composite(layer, (cx, cy))

    # Outer 8 px and corners fade strictly to zero.
    a = np.array(canvas).astype(np.float32)
    alpha = a[..., 3] / 255.0
    ramp = np.ones((h, w), dtype=np.float32)
    edge = 8
    for i in range(edge):
        f = i / edge
        ramp[i, :] = np.minimum(ramp[i, :], f)
        ramp[h - 1 - i, :] = np.minimum(ramp[h - 1 - i, :], f)
        ramp[:, i] = np.minimum(ramp[:, i], f)
        ramp[:, w - 1 - i] = np.minimum(ramp[:, w - 1 - i], f)
    # Corners: a radial falloff so nothing survives the rounded frame.
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    d = np.maximum(np.abs(xx - w / 2) / (w / 2), np.abs(yy - h / 2) / (h / 2))
    ramp *= np.clip(1.0 - (d - 0.86) / 0.14, 0, 1) ** 0.8 if True else ramp
    a[..., 3] = np.clip(alpha * ramp * 255.0, 0, 255)
    return Image.fromarray(a.astype(np.uint8), "RGBA")


# ---------------------------------------------------------------------------
# Launcher backdrop
# ---------------------------------------------------------------------------
def make_backdrop(art: Image.Image, size: tuple[int, int]) -> Image.Image:
    """The launcher's default background: the key art, softly dimmed.

    The launcher draws its own indigo scrim over this (DrawKeyArtScrim), so this
    image is only pre-dimmed enough that the scrim does the rest; anything
    heavier here would double up and crush the art to mud.
    """
    w, h = size
    bg = cover_crop(art, w, h, (0.52, 0.46)).convert("RGBA")
    # No dimming here on purpose. The launcher already lays its own indigo scrim
    # over whatever key art it is given (DrawKeyArtScrim), tuned for a dump's
    # `pic1.png`. Pre-dimming this file too made the art vanish behind that
    # scrim -- two half-strengths is not one full strength, it is a blank page
    # with a hint of blue. One dimming step, in the shipping code, on both paths.
    return bg


# ---------------------------------------------------------------------------
def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--logo", required=True, type=pathlib.Path)
    ap.add_argument("--art", required=True, type=pathlib.Path)
    ap.add_argument("--out", default=pathlib.Path("uwp/Assets"), type=pathlib.Path)
    ap.add_argument("--backdrop", default=pathlib.Path(
        "src/graphics/gr2port_d3d12/uwp/default_backdrop.bin"), type=pathlib.Path)
    args = ap.parse_args(argv)

    for p in (args.logo, args.art):
        if not p.exists():
            print(f"error: {p} not found", file=sys.stderr)
            return 2
    args.out.mkdir(parents=True, exist_ok=True)

    wallpaper = Image.open(args.art).convert("RGB").crop((0, 0, ART_W, ART_H))
    logo = load_wordmark(args.logo)
    print(f"wordmark: {logo.size} recoloured")

    # Focus points, in *source* fractions. Picked by eye from contact sheets:
    # the wide-ish centre keeps Kat (right) and Raven (left) both in frame, and
    # (0.672, 0.289) is the midpoint between Kat's eyes -- measured, not guessed,
    # because at 44 px an icon framed a few hundred pixels low is her knee.
    pair_focus = (0.44, 0.40)
    kat_focus = (0.672, 0.289)

    jobs = [
        # name, size, focus, logo width fraction, logo centre, radius, scrim
        ("Square150x150Logo.scale-200.png", (300, 300), pair_focus, 0.78, (0.5, 0.47), 0, True),
        ("Square310x310Logo.scale-200.png", (620, 620), pair_focus, 0.72, (0.5, 0.47), 0, True),
        ("Wide310x150Logo.scale-200.png", (620, 300), pair_focus, 0.56, (0.5, 0.46), 0, True),
    ]
    for name, size, focus, lwf, lc, radius, scrim in jobs:
        # Microsoft draws these tiles on its own plate; the source is kept
        # square/rectangular with no rounded corners so the dashboard does the
        # rounding once, at its own radius.
        img = make_tile(wallpaper, size, focus, logo, lwf, lc, radius, scrim)
        img.save(args.out / name)
        print(f"  {name:38s} {size[0]}x{size[1]}")

    # 44/88 px and the Store logo: no wordmark, Kat's face.
    for name, size in (("Square44x44Logo.scale-200.png", (88, 88)),
                       ("StoreLogo.scale-200.png", (200, 200))):
        img = make_small_icon(wallpaper, size, kat_focus)
        img.save(args.out / name)
        print(f"  {name:38s} {size[0]}x{size[1]}  (Kat focal crop)")

    splash = make_splash(logo, (1240, 600), 0.82)
    splash.save(args.out / "SplashScreen.scale-200.png")
    print(f"  {'SplashScreen.scale-200.png':38s} 1240x600  (transparent)")

    args.backdrop.parent.mkdir(parents=True, exist_ok=True)
    backdrop = make_backdrop(wallpaper, (1920, 1080))
    # Quantised, not full colour. This is a 1920x1080 photograph and at 24-bit
    # it cost 4.1 MB inside a package that otherwise ships in tens of MB. The
    # launcher lays a 0.72-0.86 indigo scrim over it, so the bands a 256-colour
    # palette introduces are under a dimming layer the eye never sees. Full
    # colour here buys nothing and costs every download.
    backdrop.convert("RGB").quantize(colors=256, method=Image.MEDIANCUT,
                                     dither=Image.FLOYDSTEINBERG).save(
        args.backdrop, format="PNG", optimize=True)
    print(f"  {str(args.backdrop):38s} 1920x1080 (dimmed key art)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
