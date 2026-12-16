#!/usr/bin/env python3
"""Regenerate the original KernelX wallpapers (needs python3-numpy, python3-pil)."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H = 3840, 2160
ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "config/includes.chroot/usr/share/backgrounds/kernelx"
rng = np.random.default_rng(7)
X, Y = np.meshgrid(np.linspace(0, 1, W, dtype=np.float32), np.linspace(0, 1, H, dtype=np.float32))


def rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float32)


def vgrad(*stops):
    pos = [p for p, _ in stops]
    cols = np.stack([rgb(c) for _, c in stops])
    line = np.stack([np.interp(Y[:, 0], pos, cols[:, i]) for i in range(3)], axis=1)
    return np.repeat(line[:, None, :], W, axis=1).astype(np.float32)


def blend(img, color, alpha):
    a = np.clip(alpha, 0, 1)[..., None]
    return img * (1 - a) + rgb(color) * a


def save(img, name):
    img = img + rng.normal(0, 1.1, img.shape[:2])[..., None]  # dither: no banding
    OUT.mkdir(parents=True, exist_ok=True)
    out = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8))
    out.save(OUT / f"{name}.jpg", quality=90, optimize=True, progressive=True)
    print(name)


def aurora():
    img = vgrad((0, "0b0f19"), (0.6, "162033"), (1, "0d121d"))
    for color, base, amp, freq, phase, strength in (
        ("a3be8c", .50, .13, 1.3, .4, .55), ("88c0d0", .42, .10, 1.9, 2.1, .60),
        ("b48ead", .33, .08, 1.5, 4.0, .45)):
        curve = base + amp * np.sin(freq * np.pi * X + phase) + .03 * np.sin(7 * X + phase)
        d = Y - curve
        glow = np.where(d < 0, np.exp(-(d / .16) ** 2), np.exp(-(d / .025) ** 2))
        rays = .75 + .25 * np.sin(90 * X + 6 * np.sin(11 * X + phase))
        img = blend(img, color, glow * rays * strength)
    stars = (rng.random((H, W)) > .99965) * (1 - Y) * rng.random((H, W))
    return blend(img, "eceff4", stars)


def ridge(base, amp, rough):
    x = X[0]
    y = np.full(W, base, dtype=np.float32)
    for o in range(1, 8):
        y += amp * (rough ** (o - 1)) * np.sin(x * (2.2 ** o) * 2.1 + rng.random() * 6.28)
    return y


def peaks():
    img = vgrad((0, "2e3a5c"), (.35, "7b6d93"), (.55, "d08770"), (.68, "ebcb8b"), (1, "ebcb8b"))
    sun = np.hypot((X - .68) * W / H, Y - .47)
    img = blend(img, "fbe9c6", np.exp(-(sun / .17) ** 2) * .55)
    img = blend(img, "fdf3dc", np.clip((.065 - sun) * H, 0, 1))
    for base, amp, color in ((.60, .055, "8a7392"), (.67, .060, "5e5a80"), (.75, .055, "434c6e"),
                             (.83, .048, "2e3450"), (.91, .040, "1b2033")):
        r = ridge(base, amp, .52)[None, :]
        img = blend(img, color, (Y - r) * H + .5)
    return img


def field(scale):
    noise = rng.random((scale, scale * 16 // 9)).astype(np.float32)
    return np.asarray(Image.fromarray(noise, "F").resize((W, H), Image.BICUBIC), dtype=np.float32)


def contours():
    img = vgrad((0, "252b37"), (1, "1b202a"))
    v = (field(5) + .35 * field(11)) * 14
    gy, gx = np.gradient(v)
    dist = np.abs(v - np.round(v)) / (np.hypot(gx, gy) + 1e-6)  # pixels to nearest level
    img = blend(img, "4c566a", np.clip(2.0 - dist, 0, 1))
    major = (np.round(v) % 5 == 0)
    glow = np.exp(-((X - .72) ** 2 + (Y - .4) ** 2) / .09)
    return blend(img, "88c0d0", np.clip(2.6 - dist, 0, 1) * major * (.25 + .75 * glow))


def hexcore():
    base = np.asarray(Image.fromarray(vgrad((0, "1c2230"), (1, "11151f")).astype(np.uint8)))
    im = Image.fromarray(base).convert("RGBA")
    layer = Image.new("RGBA", im.size)
    d = ImageDraw.Draw(layer)
    s, cx, cy = 96, W * .5, H * .47
    for row in range(-1, int(H / (s * 1.5)) + 2):
        for col in range(-1, int(W / (s * 1.732)) + 2):
            x = col * s * 1.732 + (row % 2) * s * .866
            y = row * s * 1.5
            near = max(0, 1 - np.hypot(x - cx, y - cy) / (W * .42))
            pts = [(x + (s - 6) * np.cos(np.pi / 3 * k + np.pi / 6), y + (s - 6) * np.sin(np.pi / 3 * k + np.pi / 6)) for k in range(6)]
            lit = rng.random() < .05 + near * .16
            fill = (129, 161, 193, int(18 + 80 * near * rng.random())) if lit else None
            d.polygon(pts, fill=fill, outline=(136, 192, 208, int(14 + 100 * near ** 2)), width=3)
    glow = layer.filter(ImageFilter.GaussianBlur(14))
    im.alpha_composite(glow)
    im.alpha_composite(layer)
    return np.asarray(im.convert("RGB"), dtype=np.float32)


def tides():
    img = vgrad((0, "d8dee9"), (.55, "a9c4d6"), (1, "81a1c1"))
    for i, color in enumerate(("8fbcbb", "88c0d0", "81a1c1", "5e81ac", "4c6a94", "3b4f75")):
        base = .48 + i * .09
        curve = base + .045 * np.sin(2 * np.pi * X * (1 + i * .17) + i * 1.7) + .015 * np.sin(11 * X + i)
        d = Y - curve
        img = blend(img, "20304a", np.exp(-(np.minimum(d, 0) / .02) ** 2) * (d < 0) * .28)
        img = blend(img, color, d * H + .5)
    return img


def midnight():
    img = vgrad((0, "0f131c"), (1, "171d2a"))
    for cx, cy, r, color, a in ((.15, .9, .55, "5e81ac", .50), (.88, .12, .45, "b48ead", .28),
                                (.62, .72, .35, "88c0d0", .18)):
        d = np.hypot((X - cx) * W / H, Y - cy)
        img = blend(img, color, np.exp(-(d / r) ** 2) * a)
    return img


for fn, name in ((aurora, "aurora"), (peaks, "peaks"), (contours, "contours"),
                 (hexcore, "hexcore"), (tides, "tides"), (midnight, "midnight")):
    save(fn(), f"kernelx-{name}")

# Default desktop / login / GRUB image (PNG, 1080p keeps GRUB fast).
default = Image.open(OUT / "kernelx-peaks.jpg").resize((1920, 1080), Image.LANCZOS)
default.save(ROOT / "branding/assets/kernelx-nord-wallpaper.png", optimize=True)
