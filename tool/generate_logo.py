"""Generate Tiny CRM logos — square store asset + transparent icon for in-app UI."""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
OUT = Path(__file__).resolve().parents[1] / "assets" / "logo.png"
OUT_ICON = Path(__file__).resolve().parents[1] / "assets" / "logo_icon.png"

DEEP = (15, 23, 42)
MID = (29, 78, 216)
BLUE = (37, 99, 235)
LIGHT = (59, 130, 246)
GREEN = (16, 185, 129)
WHITE = (255, 255, 255)


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def lerp_color(c1: tuple[int, int, int], c2: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return (
        int(lerp(c1[0], c2[0], t)),
        int(lerp(c1[1], c2[1], t)),
        int(lerp(c1[2], c2[2], t)),
    )


def radial_gradient(size: int) -> Image.Image:
    img = Image.new("RGB", (size, size))
    px = img.load()
    cx, cy = size / 2, size / 2
    max_r = size * 0.72
    for y in range(size):
        for x in range(size):
            r = min(math.hypot(x - cx, y - cy) / max_r, 1.0)
            col = lerp_color(DEEP, MID, r * 0.7)
            col = lerp_color(col, BLUE, (1 - r) * 0.5)
            px[x, y] = col
    return img


def draw_person_icon(draw: ImageDraw.ImageDraw, cx: int, cy: int, scale: float = 1.0, fill=WHITE) -> None:
    s = scale
    head_r = int(52 * s)
    draw.ellipse((cx - head_r, cy - int(120 * s) - head_r, cx + head_r, cy - int(120 * s) + head_r), fill=fill)
    body = [
        (cx - int(90 * s), cy + int(130 * s)),
        (cx - int(55 * s), cy - int(20 * s)),
        (cx + int(55 * s), cy - int(20 * s)),
        (cx + int(90 * s), cy + int(130 * s)),
    ]
    draw.polygon(body, fill=fill)


def draw_clipboard(draw: ImageDraw.ImageDraw, cx: int, cy: int, *, white=WHITE, accent=LIGHT, line_muted=(148, 163, 184)) -> None:
    w, h = 280, 360
    left, top = cx - w // 2 + 80, cy - h // 2
    draw.rounded_rectangle((left, top, left + w, top + h), radius=28, fill=white)
    clip_w = 120
    draw.rounded_rectangle(
        (left + w // 2 - clip_w // 2, top - 28, left + w // 2 + clip_w // 2, top + 36),
        radius=12,
        fill=accent,
    )
    line_y = top + 70
    for i in range(4):
        color = GREEN if i == 3 else line_muted
        lw = 160 if i < 3 else 100
        draw.rounded_rectangle(
            (left + 40, line_y, left + 40 + lw, line_y + 18),
            radius=9,
            fill=color,
        )
        line_y += 52


def draw_check_badge(draw: ImageDraw.ImageDraw, cx: int, cy: int) -> None:
    r = 72
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=GREEN)
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), outline=WHITE, width=6)
    pts = [(cx - 28, cy + 4), (cx - 6, cy + 28), (cx + 34, cy - 22)]
    draw.line(pts[:2], fill=WHITE, width=14)
    draw.line(pts[1:], fill=WHITE, width=14)


def draw_brand_marks(draw: ImageDraw.ImageDraw) -> None:
    draw_clipboard(draw, 512, 520)
    draw_person_icon(draw, 340, 560, 0.95)
    draw_check_badge(draw, 720, 700)


def save_store_logo() -> None:
    base = radial_gradient(SIZE)
    draw = ImageDraw.Draw(base)
    draw_brand_marks(draw)
    glow = base.filter(ImageFilter.GaussianBlur(radius=1))
    base = Image.blend(base, glow, 0.05)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    base.save(OUT, format="PNG", optimize=True)
    print(f"Saved store logo: {OUT} ({SIZE}x{SIZE})")


def save_transparent_icon() -> None:
    icon = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(icon)
    draw_brand_marks(draw)
    OUT_ICON.parent.mkdir(parents=True, exist_ok=True)
    icon.save(OUT_ICON, format="PNG", optimize=True)
    print(f"Saved transparent icon: {OUT_ICON} ({SIZE}x{SIZE})")


def main() -> None:
    save_store_logo()
    save_transparent_icon()


if __name__ == "__main__":
    main()
