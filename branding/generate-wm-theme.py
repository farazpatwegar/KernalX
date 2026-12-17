#!/usr/bin/env python3
"""Draw the KernelX window-manager (xfwm4) theme. Run after changing colours."""
import pathlib
from PIL import Image, ImageDraw

OUT = pathlib.Path(__file__).resolve().parent.parent / "config/includes.chroot/usr/share/themes/KernelX/xfwm4"
BAR = {"active": (20, 23, 29, 255), "inactive": (15, 17, 21, 255)}
EDGE = {"active": (58, 67, 82, 255), "inactive": (38, 44, 54, 255)}
INK = {"active": (230, 233, 239, 255), "inactive": (92, 101, 118, 255)}
HOVER = {"close": (255, 107, 107, 255), "maximize": (198, 242, 78, 255), "hide": (255, 180, 84, 255)}
H, S = 34, 4  # title height, supersample


def button(kind, state):
    base = "inactive" if state == "inactive" else "active"
    img = Image.new("RGBA", (34 * S, H * S), BAR[base])
    d = ImageDraw.Draw(img)
    ink = INK[base]
    if state in ("prelight", "pressed"):
        fill = HOVER.get(kind, (39, 46, 57, 255))
        d.rounded_rectangle([5 * S, 5 * S, 29 * S, 29 * S], radius=7 * S, fill=fill)
        ink = (13, 15, 19, 255) if kind in HOVER else INK["active"]
    w, c = int(1.6 * S), 17 * S
    r = 5 * S
    if kind == "close":
        d.line([c - r, c - r, c + r, c + r], fill=ink, width=w)
        d.line([c - r, c + r, c + r, c - r], fill=ink, width=w)
    elif kind.startswith("maximize"):
        d.rounded_rectangle([c - r, c - r, c + r, c + r], radius=2 * S, outline=ink, width=w)
    elif kind == "hide":
        d.line([c - r, c, c + r, c], fill=ink, width=w)
    elif kind == "menu":
        d.ellipse([c - 3 * S, c - 3 * S, c + 3 * S, c + 3 * S], fill=(198, 242, 78, 255) if base == "active" else ink)
    elif kind.startswith("shade"):
        d.line([c - r, c - 2 * S, c + r, c - 2 * S], fill=ink, width=w)
    elif kind.startswith("stick"):
        d.ellipse([c - 4 * S, c - 4 * S, c + 4 * S, c + 4 * S], outline=ink, width=w)
    img = img.resize((34, H), Image.LANCZOS)
    ImageDraw.Draw(img).line([0, 0, 34, 0], fill=EDGE[base])
    return img


def strip(width, height, colour, edge_top=None, edge_left=False, edge_right=False, edge_bottom=None):
    img = Image.new("RGBA", (width, height), colour)
    d = ImageDraw.Draw(img)
    if edge_top:
        d.line([0, 0, width, 0], fill=edge_top)
    if edge_bottom:
        d.line([0, height - 1, width, height - 1], fill=edge_bottom)
    if edge_left:
        d.line([0, 0, 0, height], fill=edge_left)
    if edge_right:
        d.line([width - 1, 0, width - 1, height], fill=edge_right)
    return img


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob("*.png"):
        old.unlink()
    for state in ("active", "inactive"):
        bar, edge = BAR[state], EDGE[state]
        for i in range(1, 6):
            strip(8, H, bar, edge_top=edge).save(OUT / f"title-{i}-{state}.png")
        strip(8, H, bar, edge_top=edge, edge_left=edge).save(OUT / f"top-left-{state}.png")
        strip(8, H, bar, edge_top=edge, edge_right=edge).save(OUT / f"top-right-{state}.png")
        strip(1, 8, bar, edge_left=edge).save(OUT / f"left-{state}.png")
        strip(1, 8, bar, edge_right=edge).save(OUT / f"right-{state}.png")
        strip(8, 1, bar, edge_bottom=edge).save(OUT / f"bottom-{state}.png")
        strip(8, 1, bar, edge_left=edge, edge_bottom=edge).save(OUT / f"bottom-left-{state}.png")
        strip(8, 1, bar, edge_right=edge, edge_bottom=edge).save(OUT / f"bottom-right-{state}.png")
    kinds = ("close", "maximize", "maximize-toggled", "hide", "menu", "shade", "shade-toggled", "stick", "stick-toggled")
    for kind in kinds:
        for state in ("active", "inactive", "prelight", "pressed"):
            button(kind, state).save(OUT / f"{kind}-{state}.png")
    (OUT / "themerc").write_text(
        "active_text_color=#e6e9ef\ninactive_text_color=#5c6576\ntitle_alignment=left\n"
        "button_offset=4\nbutton_spacing=0\nfull_width_title=true\ntitle_horizontal_offset=8\n"
        "shadow_delta_height=2\nshadow_delta_width=0\nshadow_opacity=55\n")


if __name__ == "__main__":
    main()
