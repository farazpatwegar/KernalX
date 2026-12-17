#!/usr/bin/env python3
"""Generate the original KernelX wallpapers (deterministic, no third-party art)."""
import math
import pathlib
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "config/includes.chroot/usr/share/backgrounds/kernelx"
W, H = 2560, 1600
INK, VOLT, VIOLET, CYAN = (11, 13, 17), (198, 242, 78), (139, 124, 255), (79, 214, 201)


def canvas(top=(17, 20, 27), bottom=INK):
    ramp = Image.new("RGB", (1, H))
    for y in range(H):
        t = y / (H - 1)
        ramp.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return ramp.resize((W, H))


def glow(img, x, y, radius, colour, strength):
    layer = Image.new("RGB", (W // 8, H // 8))
    r = radius // 8
    ImageDraw.Draw(layer).ellipse([x // 8 - r, y // 8 - r, x // 8 + r, y // 8 + r],
                                  fill=tuple(round(c * strength) for c in colour))
    return ImageChops.screen(img, layer.filter(ImageFilter.GaussianBlur(r * 0.6)).resize((W, H), Image.BICUBIC))


def horizon():
    img = glow(canvas(), W // 2, 1000, 700, VIOLET, 0.42)
    img = glow(img, W // 2, 1040, 300, VOLT, 0.25)
    d = ImageDraw.Draw(img)
    base = 1040
    d.rectangle([0, base, W, H], fill=INK)
    for i in range(1, 15):
        y = base + int((i / 14) ** 2 * (H - base))
        d.line([0, y, W, y], fill=(30 + i * 3, 34 + i * 3, 48 + i * 4), width=2)
    for i in range(-18, 19):
        d.line([W // 2 + i * 45, base, W // 2 + i * 420, H], fill=(48, 52, 78), width=2)
    d.line([0, base, W, base], fill=VOLT, width=3)
    return img


def lattice():
    img = glow(canvas(), 1950, 450, 620, VOLT, 0.16)
    img = glow(img, 500, 1300, 700, VIOLET, 0.24)
    d = ImageDraw.Draw(img)
    rng = random.Random(7)
    for x in range(40, W, 64):
        for y in range(40, H, 64):
            near = max(0, 1 - math.hypot(x - 1900, y - 500) / 900)
            colour = VOLT if rng.random() < near * 0.16 else (44 + int(50 * near), 50 + int(60 * near), 64)
            d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=colour)
    return img


def strata():
    img = glow(canvas((22, 24, 36), INK), 1900, 380, 480, VIOLET, 0.45)
    d = ImageDraw.Draw(img)
    for band in range(6):
        rng = random.Random(band + 11)
        base, phase = 760 + band * 140, rng.random() * 6
        points = [(x, base + 90 * math.sin(x / 420 + phase) + 45 * math.sin(x / 170 + phase * 2))
                  for x in range(0, W + 16, 16)]
        shade = 34 - band * 4
        d.polygon(points + [(W, H), (0, H)], fill=(shade, shade + 3, shade + 14))
        d.line(points, fill=VOLT if band == 2 else (66, 68, 104), width=3 if band == 2 else 2)
    return img


def orbit():
    img = glow(canvas(), 1800, 800, 500, CYAN, 0.22)
    d = ImageDraw.Draw(img)
    rng = random.Random(3)
    for i in range(1, 11):
        r = 90 * i
        start = rng.randrange(360)
        d.arc([1800 - r, 800 - r, 1800 + r, 800 + r], 0, 360, fill=(34, 40, 52), width=2)
        d.arc([1800 - r, 800 - r, 1800 + r, 800 + r], start, start + rng.randrange(30, 120),
              fill=VOLT if i in (3, 7) else (86, 96, 130), width=4)
    d.ellipse([1770, 770, 1830, 830], fill=VOLT)
    return img


def ember():
    img = glow(canvas((24, 18, 26), INK), 2100, 1400, 850, (255, 120, 90), 0.45)
    img = glow(img, 1500, 1600, 700, VIOLET, 0.35)
    return glow(img, 2300, 1100, 380, (255, 180, 84), 0.22)


def void():
    return glow(canvas((15, 17, 22), INK), 2000, 300, 800, (90, 100, 135), 0.18)


WALLS = {"horizon": horizon, "lattice": lattice, "strata": strata, "orbit": orbit, "ember": ember, "void": void}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob("kernelx-*.jpg"):
        old.unlink()
    for name, make in WALLS.items():
        make().save(OUT / f"kernelx-{name}.jpg", quality=92, optimize=True)
    horizon().resize((1920, 1200), Image.LANCZOS).save(ROOT / "branding/assets/kernelx-default-wallpaper.png", optimize=True)


if __name__ == "__main__":
    main()
