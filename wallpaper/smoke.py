#!/usr/bin/env python3
"""Build the live smoke layer that floats over wall.png.

Renders one vertically-tileable smoke texture, then has ffmpeg scroll it
across the static wallpaper. Scrolling in the filter (rather than rendering
frames) is what makes the loop seamless: the crop offset returns to exactly
zero at the end, so mpvpaper's loop has no visible seam.

    ./smoke.py                 40s loop at the panel's size
    ./smoke.py --seconds 60 --width 1920 --height 1200
"""
import os, random, subprocess, sys
from PIL import Image, ImageChops, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))

def lattice(w, h, rnd):
    """Periodic lattice: the last row/column repeat the first, so every octave
    — and therefore the whole texture — tiles without a seam."""
    w, h = max(2, w), max(2, h)
    cells = [[rnd.randrange(256) for _ in range(w)] for _ in range(h)]
    for row in cells:
        row.append(row[0])
    cells.append(list(cells[0]))
    img = Image.new("L", (w + 1, h + 1))
    img.putdata([v for row in cells for v in row])
    return img

def octaves(size, n, rnd, base, fold):
    W, H = size
    acc, amp, total = [0.0] * (W * H), 1.0, 0.0
    for o in range(n):
        k = base * (2 ** o)
        layer = lattice(k, max(2, int(k * H / W)), rnd).resize(size, Image.BICUBIC)
        data = list(layer.getdata())
        if fold:
            for i, v in enumerate(data): acc[i] += abs(v - 128) * 2 * amp
        else:
            for i, v in enumerate(data): acc[i] += v * amp
        total += amp; amp *= 0.5
    out = Image.new("L", size)
    out.putdata([int(min(255.0, a / total)) for a in acc])
    return out

def texture(w, h, seed=11):
    """Smoke, tileable top-to-bottom so it can scroll forever."""
    rnd = random.Random(seed)
    tall = (w, h * 2)
    base = octaves(tall, 6, rnd, 5, fold=True)
    wx   = octaves(tall, 4, rnd, 3, fold=False)
    wy   = octaves(tall, 4, rnd, 3, fold=False)
    bp, xp, yp = base.load(), wx.load(), wy.load()

    warped = Image.new("L", tall); wp = warped.load()
    AMP, STRETCH = w * 0.16, 0.45
    for y in range(h * 2):
        for x in range(w):
            sx = int(x + (xp[x, y] - 128) / 128.0 * AMP)
            sy = int((y + (yp[x, y] - 128) / 128.0 * AMP) * STRETCH)
            sx = 0 if sx < 0 else (w - 1 if sx >= w else sx)
            sy = 0 if sy < 0 else (h * 2 - 1 if sy >= h * 2 else sy)
            wp[x, y] = bp[sx, sy]

    # the lattice is periodic, so the top half already tiles on its own
    tile = warped.crop((0, 0, w, h))

    # density: a veil, not a blanket — the grid underneath has to stay visible
    tp = tile.load()
    for y in range(h):
        for x in range(w):
            v = tp[x, y] / 255.0
            v = (v ** 1.9) * 1.6
            edge = min(1.0, min(x, w - 1 - x) / (w * 0.18))
            v *= 0.30 + 0.70 * edge
            tp[x, y] = int(255 * (v if v < 1 else 1))
    tile = tile.filter(ImageFilter.GaussianBlur(1.0))
    return _stack(tile)

def _stack(tile):
    w, h = tile.size
    out = Image.new("L", (w, h * 2))
    out.paste(tile, (0, 0)); out.paste(tile, (0, h))
    return out

def main():
    a = sys.argv[1:]
    def opt(name, default):
        return type(default)(a[a.index(name) + 1]) if name in a else default
    W, H   = opt("--width", 1920), opt("--height", 1200)
    secs   = opt("--seconds", 40)
    seed   = opt("--seed", 11)
    base   = os.path.join(HERE, "wall.png")
    tex    = os.path.join(HERE, "smoke-tex.png")
    out    = os.path.join(HERE, "smoke.mp4")
    if not os.path.exists(base):
        subprocess.run([sys.executable, os.path.join(HERE, "generate.py")], check=True)

    tw, th = W // 4, H // 4                      # soft: renders small, scales up
    print(f"rendering smoke texture {tw}x{th*2} (seed {seed})…")
    texture(tw, th, seed).save(tex)

    # scroll exactly one tile height over the clip: offset returns to 0 -> seamless
    speed = th / secs
    filt = (
        f"[1:v]scale={W}:{H*2}:flags=bicubic,"
        f"crop={W}:{H}:0:'mod(t*{speed*4:.6f}\\,{H})',"
        f"gblur=sigma={max(4, W//160)},format=gray,lutyuv=y='val*0.42'[mask];"
        f"color=c=0x555a63:s={W}x{H}:r=24[col];"
        f"[col][mask]alphamerge[smoke];"
        f"[0:v]scale={W}:{H}[bg];"
        f"[bg][smoke]overlay=format=auto[v]"
    )
    cmd = ["ffmpeg", "-y", "-loop", "1", "-i", base, "-loop", "1", "-i", tex,
           "-filter_complex", filt, "-map", "[v]", "-t", str(secs),
           "-r", "24", "-c:v", "libx264", "-preset", "slow", "-crf", "26",
           "-pix_fmt", "yuv420p", "-movflags", "+faststart", out]
    print("encoding loop…")
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    os.remove(tex)
    print("wrote", out, f"{W}x{H} {secs}s")

if __name__ == "__main__":
    main()
