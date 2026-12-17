#!/usr/bin/env python3
"""Render the SVG artwork to the PNG files the build uses (needs rsvg-convert)."""
import pathlib
import subprocess

ASSETS = pathlib.Path(__file__).resolve().parent / "assets"
for name, width, height in (("kernelx-mark", 512, 512), ("kernelx-installer-banner", 800, 75)):
    subprocess.run(["rsvg-convert", "-w", str(width), "-h", str(height), "-o",
                    str(ASSETS / f"{name}.png"), str(ASSETS / f"{name}.svg")], check=True)
