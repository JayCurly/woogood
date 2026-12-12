#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""把「温故」和「WooGood」融合进同一个图标的四个方案预览。"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(r"C:\Users\wy\AppData\Local\Temp\opencode\icon_fusion.png")

INK = (47, 93, 80)
INK_DARK = (26, 56, 48)
CREAM = (250, 247, 241)
RED = (180, 69, 58)
NIGHT = (20, 22, 28)
PURPLE = (124, 92, 255)


def font(size: int, serif: bool = False, bold: bool = False):
    paths = []
    if serif:
        paths += [r"C:\Windows\Fonts\simsun.ttc", r"C:\Windows\Fonts\simkai.ttf"]
    paths += [r"C:\Windows\Fonts\msyhbd.ttc" if bold else r"C:\Windows\Fonts\msyh.ttc"]
    for path in paths:
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            continue
    return ImageFont.load_default()


def centered(draw, cx, cy, text, glyph, fill):
    box = draw.textbbox((0, 0), text, font=glyph)
    draw.text(
        (cx - (box[2] - box[0]) / 2 - box[0], cy - (box[3] - box[1]) / 2 - box[1]),
        text,
        font=glyph,
        fill=fill,
    )


def rounded_bg(size: int, color):
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(
        (0, 0, size - 1, size - 1), radius=int(size * 0.22), fill=color
    )
    return image, draw


def signature(size: int):
    """印章「温」+ 右下角朱砂 W 落款。"""
    image, draw = rounded_bg(size, CREAM)
    s = size
    pad = int(s * 0.13)
    draw.rounded_rectangle(
        (pad, pad, s - pad, s - pad), radius=int(s * 0.07), fill=INK
    )
    centered(draw, s * 0.47, s * 0.48, "温", font(int(s * 0.46), serif=True, bold=True), CREAM)
    w_font = font(int(s * 0.22), bold=True)
    box = draw.textbbox((0, 0), "W", font=w_font)
    wx = s * 0.80 - (box[2] - box[0]) / 2
    wy = s * 0.78 - (box[3] - box[1]) / 2
    draw.rounded_rectangle(
        (wx - s * 0.03, wy - s * 0.03, wx + (box[2] - box[0]) + s * 0.03, wy + (box[3] - box[1]) + s * 0.03),
        radius=int(s * 0.04),
        fill=CREAM,
    )
    draw.text((wx - box[0], wy - box[1]), "W", font=w_font, fill=RED)
    return image


def ligature(size: int):
    """「温」的骨架：左边三点水，右上日、右下用 W 代替皿。"""
    image, draw = rounded_bg(size, CREAM)
    s = size
    pad = int(s * 0.13)
    draw.rounded_rectangle(
        (pad, pad, s - pad, s - pad), radius=int(s * 0.07), fill=INK
    )
    stroke = max(3, int(s * 0.045))
    # 三点水
    for cx, cy in [(0.27, 0.31), (0.25, 0.48), (0.28, 0.68)]:
        draw.ellipse(
            (s * cx - stroke, s * cy - stroke, s * cx + stroke, s * cy + stroke),
            fill=RED,
        )
    # 日
    x0, y0, x1, y1 = s * 0.40, s * 0.24, s * 0.74, s * 0.48
    draw.rounded_rectangle((x0, y0, x1, y1), radius=stroke, outline=CREAM, width=stroke)
    draw.line((x0, (y0 + y1) / 2, x1, (y0 + y1) / 2), fill=CREAM, width=stroke)
    # W 代替皿
    w_font = font(int(s * 0.36), bold=True)
    centered(draw, s * 0.57, s * 0.68, "W", w_font, CREAM)
    return image


def double_seal(size: int):
    """两枚印叠放：前「温」后「W」。"""
    image, draw = rounded_bg(size, NIGHT)
    s = size
    back = (s * 0.30, s * 0.16, s * 0.86, s * 0.72)
    draw.rounded_rectangle(back, radius=int(s * 0.07), fill=(32, 36, 46))
    centered(draw, s * 0.58, s * 0.44, "W", font(int(s * 0.34), bold=True), PURPLE)
    front = (s * 0.14, s * 0.30, s * 0.70, s * 0.86)
    draw.rounded_rectangle(front, radius=int(s * 0.07), fill=CREAM)
    centered(draw, s * 0.42, s * 0.58, "温", font(int(s * 0.38), serif=True, bold=True), INK)
    return image


def ribbon_w(size: int):
    """墨绿底：W 折页托着一枚「温」印。"""
    image, draw = rounded_bg(size, INK)
    s = size
    w_font = font(int(s * 0.56), bold=True)
    centered(draw, s * 0.5, s * 0.60, "W", w_font, (232, 226, 214))
    seal = s * 0.34
    x0, y0 = s * 0.5 - seal / 2, s * 0.14
    draw.rounded_rectangle(
        (x0, y0, x0 + seal, y0 + seal), radius=int(s * 0.05), fill=CREAM
    )
    centered(draw, s * 0.5, y0 + seal / 2, "温", font(int(s * 0.22), serif=True, bold=True), INK)
    return image


IDEAS = [
    ("E 落款印", signature),
    ("F 合体字", ligature),
    ("G 双印", double_seal),
    ("H W 托印", ribbon_w),
]


def main() -> int:
    pad, cell, big, small = 30, 300, 200, 56
    width = pad + cell * len(IDEAS) + pad
    height = pad + 60 + big + 70 + small + 70 + small + pad
    canvas = Image.new("RGB", (width, height), (238, 236, 231))
    draw = ImageDraw.Draw(canvas)

    for index, (name, builder) in enumerate(IDEAS):
        x = pad + index * cell
        draw.text((x, pad), name, font=font(22, bold=True), fill=(40, 44, 40))

        draw.rounded_rectangle(
            (x, pad + 50, x + big, pad + 50 + big), radius=24, fill=(255, 255, 255)
        )
        icon = builder(big)
        canvas.paste(icon, (x, pad + 50), icon)

        light_y = pad + 50 + big + 30
        draw.rounded_rectangle(
            (x, light_y, x + 150, light_y + 110), radius=14, fill=(255, 255, 255)
        )
        small_icon = builder(small)
        canvas.paste(small_icon, (x + 47, light_y + 27), small_icon)

        dark_y = light_y + 120
        draw.rounded_rectangle(
            (x, dark_y, x + 150, dark_y + 110), radius=14, fill=(20, 22, 28)
        )
        canvas.paste(small_icon, (x + 47, dark_y + 27), small_icon)

    canvas.save(OUT)
    print(OUT)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
