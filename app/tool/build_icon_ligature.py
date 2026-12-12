#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""合体字图标：W 变形成三点水，日用竖向无限符号（OO），皿用 GOOD 变形成托盘。"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(r"C:\Users\wy\AppData\Local\Temp\opencode\icon_ligature.png")

INK = (47, 93, 80)
CREAM = (250, 247, 241)
RED = (180, 69, 58)
CYAN = (34, 211, 238)
PURPLE = (124, 92, 255)


def font(size: int, bold: bool = True):
    paths = [
        r"C:\Windows\Fonts\msyhbd.ttc" if bold else r"C:\Windows\Fonts\msyh.ttc",
        r"C:\Windows\Fonts\arialbd.ttf",
    ]
    for path in paths:
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            continue
    return ImageFont.load_default()


def build(size: int, ring_color, word_color=CREAM, seal=INK, bg=CREAM):
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    s = size
    draw.rounded_rectangle(
        (0, 0, s - 1, s - 1), radius=int(s * 0.22), fill=bg
    )
    pad = int(s * 0.12)
    draw.rounded_rectangle(
        (pad, pad, s - pad, s - pad), radius=int(s * 0.07), fill=seal
    )

    stroke = max(2, int(s * 0.032))

    # 左边：W 的三个顶角换成朱砂三点水
    dots = [(0.215, 0.30), (0.315, 0.47), (0.415, 0.30)]
    valleys = [(0.265, 0.68), (0.365, 0.68)]
    points = [dots[0], valleys[0], dots[1], valleys[1], dots[2]]
    draw.line([(x * s, y * s) for x, y in points], fill=CREAM, width=stroke, joint="curve")
    r = max(3, int(s * 0.034))
    for x, y in dots:
        draw.ellipse((x * s - r, y * s - r, x * s + r, y * s + r), fill=RED)

    # 右上：日 → 竖向无限符号（OO）
    cx = 0.635
    rx, ry = 0.10, 0.072
    for cy in (0.31, 0.435):
        draw.ellipse(
            ((cx - rx) * s, (cy - ry) * s, (cx + rx) * s, (cy + ry) * s),
            outline=ring_color,
            width=stroke,
        )

    # 右下：皿 → GOOD 四个字母站在托盘上
    word_font = font(int(s * 0.145), bold=True)
    box = draw.textbbox((0, 0), "GOOD", font=word_font)
    word_w = box[2] - box[0]
    text_h = box[3] - box[1]
    tray_y = 0.775 * s
    wx = cx * s - word_w / 2 - box[0]
    wy = tray_y - s * 0.022 - text_h - box[1]
    draw.text((wx, wy), "GOOD", font=word_font, fill=word_color)
    draw.line(
        (0.47 * s, tray_y, 0.80 * s, tray_y), fill=CREAM, width=stroke
    )
    draw.line((0.47 * s, tray_y, 0.47 * s, tray_y - s * 0.035), fill=CREAM, width=stroke)
    draw.line((0.80 * s, tray_y, 0.80 * s, tray_y - s * 0.035), fill=CREAM, width=stroke)
    return image


IDEAS = [
    ("I 青色 OO", lambda size: build(size, CYAN)),
    ("J 米白 OO", lambda size: build(size, CREAM)),
    ("K 紫色 OO", lambda size: build(size, PURPLE)),
]


def main() -> int:
    pad, cell, big, small = 30, 300, 200, 56
    width = pad + cell * len(IDEAS) + pad
    height = pad + 60 + big + 70 + small + 70 + small + pad
    canvas = Image.new("RGB", (width, height), (238, 236, 231))
    draw = ImageDraw.Draw(canvas)

    for index, (name, builder) in enumerate(IDEAS):
        x = pad + index * cell
        draw.text((x, pad), name, font=font(22), fill=(40, 44, 40))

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
