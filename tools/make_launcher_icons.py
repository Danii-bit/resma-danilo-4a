"""Generate the Q-Tales launcher icon set with no third-party dependencies.

Draws an open storybook with a star, 4x supersampled then box-filtered down so
the edges are smooth. Writes standard PNGs (RGBA) for every Android density.
"""
import math
import os
import struct
import zlib

OUT = r"C:\Users\Teacher\Documents\RESMA FILES\Mobile Computing2\AppDev_v3\android\app\src\main\res"

DENSITIES = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

SKY_TOP = (0x2A, 0x9D, 0x8F)
SKY_BOTTOM = (0x4C, 0x9A, 0x6A)
CREAM = (0xFF, 0xF6, 0xE5)
CREAM_DARK = (0xE0, 0xCF, 0xA8)
GOLD = (0xE9, 0xC4, 0x6A)
GOLD_DARK = (0xB8, 0x91, 0x2F)


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def in_star(px, py, cx, cy, r, points=5):
    dx, dy = px - cx, py - cy
    if dx * dx + dy * dy > r * r:
        return False
    ang = math.atan2(dy, dx)
    seg = 2 * math.pi / points
    a = (ang % seg) - seg / 2
    return abs(a) <= math.pi / points and math.hypot(dx, dy) <= r * 0.55


def in_book(px, py, cx, cy, half_w, half_h):
    if abs(px - cx) > half_w or abs(py - cy) > half_h:
        return False
    # spine in the middle, pages splay slightly
    dx = (px - cx) / half_w
    if abs(dx) < 0.05:
        return True
    top = cy - half_h + abs(dx) * half_h * 0.18
    bottom = cy + half_h - abs(dx) * half_h * 0.10
    return top <= py <= bottom


def render(size, content_scale=1.0, ss=4):
    w = size * ss
    cx = cy = w / 2
    star_r = w * 0.17 * content_scale
    book_w = w * 0.30 * content_scale
    book_h = w * 0.21 * content_scale
    book_cy = cy + w * 0.13 * content_scale

    rows = []
    for y in range(size):
        row = bytearray()
        for x in range(size):
            r = g = b = a = 0
            for sy in range(ss):
                for sx in range(ss):
                    px = x * ss + sx + 0.5
                    py = y * ss + sy + 0.5

                    # rounded-square background with a vertical gradient
                    t = py / w
                    col = lerp(SKY_TOP, SKY_BOTTOM, t)
                    if in_star(px, py, cx, cy - w * 0.17 * content_scale, star_r):
                        col = GOLD
                    elif in_star(px - star_r * 0.06, py - star_r * 0.06, cx, cy - w * 0.17 * content_scale, star_r):
                        col = GOLD_DARK
                    elif in_book(px, py, cx, book_cy, book_w, book_h):
                        col = CREAM if abs(px - cx) > w * 0.012 else CREAM_DARK
                        if abs(px - cx) < w * 0.012:
                            col = CREAM_DARK
                    r += col[0]
                    g += col[1]
                    b += col[2]
                    a += 255
            n = ss * ss
            row += bytes((r // n, g // n, b // n, a // n))
        rows.append(bytes(row))
    return rows


def write_png(path, size, rows):
    raw = b"".join(b"\x00" + r for r in rows)

    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def main():
    for folder, size in DENSITIES.items():
        target = os.path.join(OUT, folder)
        os.makedirs(target, exist_ok=True)
        rows = render(size)
        write_png(os.path.join(target, "ic_launcher.png"), size, rows)
        print(f"{folder}/ic_launcher.png  {size}x{size}")

    # Web / PWA icons. Maskable variants keep the art inside the safe zone so a
    # circular launcher mask never clips the book or the star.
    web = os.path.join(os.path.dirname(OUT), "..", "..", "..", "..", "web", "icons")
    web = os.path.abspath(web)
    os.makedirs(web, exist_ok=True)
    for size, scale, name in [
        (192, 1.0, "Icon-192.png"),
        (512, 1.0, "Icon-512.png"),
        (192, 0.62, "Icon-maskable-192.png"),
        (512, 0.62, "Icon-maskable-512.png"),
        (32, 1.0, "favicon.png"),
    ]:
        ss = 2 if size >= 512 else 4
        rows = render(size, content_scale=scale, ss=ss)
        write_png(os.path.join(web, name), size, rows)
        print(f"web/icons/{name}  {size}x{size}")


if __name__ == "__main__":
    main()