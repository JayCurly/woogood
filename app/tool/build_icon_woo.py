#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""以英文名 WooGood 为主的四个图标方案预览。"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(r"C:\Users\wy\AppData\Local\Temp\opencode\icon_woo.png")

NIGHT = (20, 22, 28)
SURFACE = (29, 32, 39)
CREAM = (236, 234, 245)
PURPLE = (124, 92, 255)
CYAN = (34, 211, 238)
RED = (255, 107, 107)


def font(size: int, bold: bool = True):
    path = r"C:\Windows\Fonts\msyhbd.ttc" if bold else r"C:\Windows\Fonts\msyh.ttc"
    try:
        return ImageFont.truetype(path, size)
    except OSError:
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


def woo_w(size: int):
    """W 头顶两个圆：W + oo = Woo。"""
    image, draw = rounded_bg(size, NIGHT)
    s = size
    ring = max(3, int(s * 0.035))
    for cx in (0.40, 0.60):
        draw.ellipse(
            (s * cx - s * 0.085, s * 0.20 - s * 0.085, s * cx + s * 0.085, s * 0.20 + s * 0.085),
            outline=CYAN,
            width=ring,
        )
    centered(draw, s * 0.5, s * 0.62, "W", font(int(s * 0.56)), CREAM)
    return image


def woo_check(size: int):
    """W 的最后一笔顺延成一个勾：Good。"""
    image, draw = rounded_bg(size, NIGHT)
    s = size
    centered(draw, s * 0.46, s * 0.56, "W", font(int(s * 0.52)), CREAM)
    width = max(4, int(s * 0.06))
    draw.line(
        [(s * 0.62, s * 0.70), (s * 0.72, s * 0.80), (s * 0.88, s * 0.40)],
        fill=CYAN,
        width=width,
        joint="curve",
    )
    return image


def wordmark(size: int):
    """Woo 字标，两点着色。"""
    image, draw = rounded_bg(size, SURFACE)
    s = size
    glyph = font(int(s * 0.34))
    centered(draw, s * 0.5, s * 0.5, "Woo", glyph, CREAM)
    draw.ellipse(
        (s * 0.72, s * 0.68, s * 0.80, s * 0.76),
        fill=PURPLE,
    )
    return image


def gradient_w(size: int):
    """深底 + 紫青渐变 W + 小书签。"""
    s = size
    image, draw = rounded_bg(s, NIGHT)
    glyph = font(int(s * 0.60))
    layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    layer_draw = ImageDraw.Draw(layer)
    centered(layer_draw, s * 0.5, s * 0.52, "W", glyph, (255, 255, 255, 255))
    gradient = Image.new("RGBA", (s, s))
    pixels = gradient.load()
    for x in range(s):
        t = x / max(1, s - 1)
        color = tuple(int(PURPLE[i] + (CYAN[i] - PURPLE[i]) * t) for i in range(3))
        for y in range(s):
            pixels[x, y] = color + (255,)
    gradient.putalpha(layer.getchannel("A"))
    image.paste(gradient, (0, 0), gradient)
    draw.polygon(
        [
            (s * 0.74, s * 0.14),
            (s * 0.84, s * 0.14),
            (s * 0.84, s * 0.36),
            (s * 0.79, s * 0.31),
            (s * 0.74, s * 0.36),
        ],
        fill=RED,
    )
    return image


IDEAS = [
    ("I W + oo", woo_w),
    ("J W + 勾", woo_check),
    ("K Woo 字标", wordmark),
    ("L 渐变 W", gradient_w),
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
