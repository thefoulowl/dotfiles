#!/usr/bin/env python3
"""Generate wall.png: graphite field, faint engineering grid, amber corner
ticks and a hairline horizon. Self-contained so the setup has no binary
assets. Re-run after changing the palette."""
from PIL import Image, ImageDraw, ImageFilter
import os, random

W, H = 3840, 2400
BG, GRID, GRID2, AMBER, DIM = "#0b0c0e", "#15171b", "#1e2126", "#e0a030", "#3a3e46"

img = Image.new("RGB", (W, H), BG)
d = ImageDraw.Draw(img)

# grid: minor every 48px, major every 240px
for x in range(0, W, 48):
    d.line([(x, 0), (x, H)], fill=GRID2 if x % 240 == 0 else GRID, width=1)
for y in range(0, H, 48):
    d.line([(0, y), (W, y)], fill=GRID2 if y % 240 == 0 else GRID, width=1)

# horizon hairline, lower third, with tick marks
hy = int(H * 0.66)
d.line([(0, hy), (W, hy)], fill=DIM, width=2)
for x in range(0, W, 240):
    d.line([(x, hy - 10), (x, hy + 10)], fill=DIM, width=1)

# amber corner brackets
L, T = 36, 3
for (x, y, sx, sy) in [(120, 120, 1, 1), (W - 120, 120, -1, 1), (120, H - 120, 1, -1), (W - 120, H - 120, -1, -1)]:
    d.line([(x, y), (x + sx * L, y)], fill=AMBER, width=T)
    d.line([(x, y), (x, y + sy * L)], fill=AMBER, width=T)

# a single amber marker on the horizon with a short amber segment
mx = int(W * 0.72)
d.line([(mx - 160, hy), (mx + 160, hy)], fill=AMBER, width=2)
d.rectangle([mx - 5, hy - 5, mx + 5, hy + 5], fill=AMBER)

# vignette: darken edges slightly
mask = Image.new("L", (W, H), 0)
ImageDraw.Draw(mask).ellipse([-W * 0.2, -H * 0.3, W * 1.2, H * 1.3], fill=255)
mask = mask.filter(ImageFilter.GaussianBlur(500))
img = Image.composite(img, Image.new("RGB", (W, H), "#070708"), mask)

# grain
random.seed(7)
px = img.load()
for _ in range(W * H // 40):
    x, y = random.randrange(W), random.randrange(H)
    r, g, b = px[x, y]
    n = random.randint(-3, 3)
    px[x, y] = (max(0, r + n), max(0, g + n), max(0, b + n))

out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "wall.png")
img.save(out, optimize=True)
print("wrote", out)
