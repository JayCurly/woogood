#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""生成 Windows 用的「张嘴」表情图标（与 Android 矢量图同一套几何）。"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(r"C:\Users\wy\Documents\new_project\app")
OUT = ROOT / "windows" / "runner" / "resources" / "app_icon.ico"
PREVIEW = ROOT / "assets" / "icon" / "app_icon_windows.png"

BG = (20, 22, 28)
VIOLET = (117, 84, 242)
IVORY = (236, 234, 245)
GOLD = (232, 179, 75)


def render(size: int) -> Image.Image:
    scale = 4
    canvas = size * scale
    image = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    radius = int(canvas * 0.24)
    draw.rounded_rectangle((0, 0, canvas - 1, canvas - 1), radius=radius, fill=BG)

    unit = canvas / 108.0

    def point(x: float, y: float) -> tuple[float, float]:
        return ((18 + x * 0.72) * unit, (18 + y * 0.72) * unit)

    def radius_of(value: float) -> float:
        return value * 0.72 * unit

    hair = [point(22, 14), point(36, 38), point(50, 14), point(64, 38), point(78, 14)]
    draw.line(
        hair,
        fill=VIOLET,
        width=max(1, int(radius_of(8))),
        joint="curve",
    )
    stroke = max(1, int(radius_of(8)))
    for x, y in (hair[0], hair[-1]):
        draw.ellipse(
            (x - stroke / 2, y - stroke / 2, x + stroke / 2, y + stroke / 2),
            fill=VIOLET,
        )

    def circle(cx: float, cy: float, r: float, color):
        x, y = point(cx, cy)
        rr = radius_of(r)
        draw.ellipse((x - rr, y - rr, x + rr, y + rr), fill=color)

    circle(64, 58, 15.5, IVORY)
    circle(66, 59, 5.74, BG)
    circle(31, 60, 10, IVORY)
    circle(31, 61, 3.7, BG)

    # 张嘴：底边 43..55，向下鼓成一个小半圆。
    mouth = []
    for step in range(0, 17):
        t = step / 16
        # 二次贝塞尔：右半边 (55,76)->(55,85)->(49,85)
        x = (1 - t) ** 2 * 55 + 2 * (1 - t) * t * 55 + t**2 * 49
        y = (1 - t) ** 2 * 76 + 2 * (1 - t) * t * 85 + t**2 * 85
        mouth.append(point(x, y))
    for step in range(0, 17):
        t = step / 16
        # 左半边 (49,85)->(43,85)->(43,76)
        x = (1 - t) ** 2 * 49 + 2 * (1 - t) * t * 43 + t**2 * 43
        y = (1 - t) ** 2 * 85 + 2 * (1 - t) * t * 85 + t**2 * 76
        mouth.append(point(x, y))
    draw.polygon(mouth, fill=GOLD)

    return image.resize((size, size), Image.LANCZOS)


def main() -> int:
    sizes = [16, 24, 32, 48, 64, 128, 256]
    images = [render(size) for size in sizes]
    images[-1].save(
        OUT,
        format="ICO",
        sizes=[(size, size) for size in sizes],
        append_images=images[:-1],
    )
    PREVIEW.parent.mkdir(parents=True, exist_ok=True)
    images[-1].save(PREVIEW)
    print(OUT)
    print(PREVIEW)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
