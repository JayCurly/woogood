#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""生成温故 App 图标。

设计：深蓝渐变圆角方块 + 白色粗体 W（WooGood 首字母）。
程序化绘制，不依赖任何素材或在线服务，改颜色/线宽后重跑即可。
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 1024
BASE_DIR = Path(__file__).resolve().parent.parent
ASSET_DIR = BASE_DIR / "assets" / "icon"
ANDROID_RES = BASE_DIR / "android" / "app" / "src" / "main" / "res"
WINDOWS_RESOURCES = BASE_DIR / "windows" / "runner" / "resources"

TOP_COLOR = (47, 93, 80)
BOTTOM_COLOR = (26, 56, 48)
WHITE = (255, 255, 255)
SUPERSAMPLE = 4


def rounded_mask(size: int, radius: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size - 1, size - 1), radius=radius, fill=255
    )
    return mask


def vertical_gradient(size: int) -> Image.Image:
    gradient = Image.new("RGB", (1, size))
    for y in range(size):
        ratio = y / (size - 1)
        gradient.putpixel(
            (0, y),
            (
                round(TOP_COLOR[0] + (BOTTOM_COLOR[0] - TOP_COLOR[0]) * ratio),
                round(TOP_COLOR[1] + (BOTTOM_COLOR[1] - TOP_COLOR[1]) * ratio),
                round(TOP_COLOR[2] + (BOTTOM_COLOR[2] - TOP_COLOR[2]) * ratio),
            ),
        )
    return gradient.resize((size, size), Image.NEAREST)


def draw_w(draw: ImageDraw.ImageDraw, size: int) -> None:
    """用圆头折线绘制 W。

    W 的四个笔画都是直线段，没有弧线接缝，缩放后依然干净。
    """
    stroke = size * 0.105
    top = size * 0.335
    bottom = size * 0.665
    left = size * 0.275
    right = size * 0.725
    step = (right - left) / 4

    points = [
        (left, top),
        (left + step, bottom),
        (left + step * 2, top),
        (left + step * 3, bottom),
        (right, top),
    ]
    draw.line(points, fill=WHITE, width=int(stroke), joint="curve")

    # PIL 的 line 没有圆头，端点补圆，避免小尺寸下出现方角。
    radius = stroke / 2
    for x, y in (points[0], points[-1]):
        draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=WHITE)


def build_icon() -> Image.Image:
    big = SIZE * SUPERSAMPLE
    background = vertical_gradient(big).convert("RGBA")
    background.putalpha(rounded_mask(big, int(big * 0.22)))

    foreground = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    draw_w(ImageDraw.Draw(foreground), big)

    composed = Image.alpha_composite(background, foreground)
    return composed.resize((SIZE, SIZE), Image.LANCZOS)


def main() -> int:
    icon = build_icon()
    ASSET_DIR.mkdir(parents=True, exist_ok=True)
    icon.save(ASSET_DIR / "app_icon.png")

    densities = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in densities.items():
        target = ANDROID_RES / folder
        target.mkdir(parents=True, exist_ok=True)
        icon.resize((size, size), Image.LANCZOS).save(target / "ic_launcher.png")

    WINDOWS_RESOURCES.mkdir(parents=True, exist_ok=True)
    icon.save(
        WINDOWS_RESOURCES / "app_icon.ico",
        sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)],
    )

    print(f"图标：{ASSET_DIR / 'app_icon.png'}")
    print(f"Android：{len(densities)} 个密度")
    print(f"Windows：{WINDOWS_RESOURCES / 'app_icon.ico'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
