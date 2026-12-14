#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""四个图标方案的预览：大尺寸 + 小尺寸，分别放在浅色和深色背景上。"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(r"C:\Users\wy\AppData\Local\Temp\opencode\icon_ideas.png")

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


def base(size: int, color):
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(
        (0, 0, size - 1, size - 1), radius=int(size * 0.22), fill=color
    )
    return image, draw


def gradient(size: int, top, bottom):
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    pixels = image.load()
    for y in range(size):
        t = y / max(1, size - 1)
        color = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(size):
            pixels[x, y] = color + (255,)
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size - 1, size - 1), radius=int(size * 0.22), fill=255
    )
    image.putalpha(mask)
    return image, ImageDraw.Draw(image)


def seal(size: int):
    image, draw = base(size, CREAM)
    pad = int(size * 0.16)
    draw.rounded_rectangle(
        (pad, pad, size - pad, size - pad),
        radius=int(size * 0.08),
        fill=INK,
    )
    glyph = font(int(size * 0.5), serif=True, bold=True)
    box = draw.textbbox((0, 0), "温", font=glyph)
    draw.text(
        (
            (size - (box[2] - box[0])) / 2 - box[0],
            (size - (box[3] - box[1])) / 2 - box[1],
        ),
        "温",
        font=glyph,
        fill=CREAM,
    )
    return image


def pages(size: int):
    image, draw = gradient(size, (58, 114, 99), INK_DARK)
    s = size
    # 两页纸对折成 W
    left = [
        (s * 0.16, s * 0.30),
        (s * 0.38, s * 0.24),
        (s * 0.38, s * 0.72),
        (s * 0.16, s * 0.66),
    ]
    right = [
        (s * 0.84, s * 0.30),
        (s * 0.62, s * 0.24),
        (s * 0.62, s * 0.72),
        (s * 0.84, s * 0.66),
    ]
    draw.polygon(left, fill=CREAM)
    draw.polygon(right, fill=CREAM)
    draw.polygon(
        [
            (s * 0.38, s * 0.24),
            (s * 0.50, s * 0.34),
            (s * 0.62, s * 0.24),
            (s * 0.62, s * 0.72),
            (s * 0.50, s * 0.80),
            (s * 0.38, s * 0.72),
        ],
        fill=(232, 226, 214),
    )
    draw.rectangle((s * 0.70, s * 0.16, s * 0.78, s * 0.40), fill=RED)
    return image


def book(size: int):
    image, draw = base(size, INK)
    s = size
    draw.rounded_rectangle(
        (s * 0.14, s * 0.26, s * 0.86, s * 0.74),
        radius=int(s * 0.05),
        fill=CREAM,
    )
    draw.rectangle((s * 0.49, s * 0.26, s * 0.51, s * 0.74), fill=(222, 216, 204))
    for index in range(3):
        y = s * (0.36 + index * 0.10)
        draw.line((s * 0.20, y, s * 0.44, y), fill=(190, 184, 172), width=max(2, s // 64))
        draw.line((s * 0.56, y, s * 0.80, y), fill=(190, 184, 172), width=max(2, s // 64))
    draw.polygon(
        [
            (s * 0.66, s * 0.18),
            (s * 0.78, s * 0.18),
            (s * 0.78, s * 0.46),
            (s * 0.72, s * 0.40),
            (s * 0.66, s * 0.46),
        ],
        fill=RED,
    )
    return image


def split(size: int):
    s = size
    image = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    left = Image.new("RGBA", (s, s), CREAM + (255,))
    right = Image.new("RGBA", (s, s), NIGHT + (255,))
    mask = Image.new("L", (s, s), 0)
    ImageDraw.Draw(mask).polygon(
        [(0, 0), (s * 0.62, 0), (s * 0.38, s), (0, s)], fill=255
    )
    image.paste(left, (0, 0))
    image.paste(right, (0, 0), mask)
    shape = Image.new("L", (s, s), 0)
    ImageDraw.Draw(shape).rounded_rectangle(
        (0, 0, s - 1, s - 1), radius=int(s * 0.22), fill=255
    )
    image.putalpha(shape)
    draw = ImageDraw.Draw(image)
    glyph_cn = font(int(s * 0.34), serif=True, bold=True)
    box = draw.textbbox((0, 0), "温", font=glyph_cn)
    draw.text(
        (s * 0.30 - (box[2] - box[0]) / 2 - box[0], s * 0.5 - (box[3] - box[1]) / 2 - box[1]),
        "温",
        font=glyph_cn,
        fill=INK,
    )
    glyph_en = font(int(s * 0.36), bold=True)
    box = draw.textbbox((0, 0), "W", font=glyph_en)
    draw.text(
        (s * 0.72 - (box[2] - box[0]) / 2 - box[0], s * 0.5 - (box[3] - box[1]) / 2 - box[1]),
        "W",
        font=glyph_en,
        fill=PURPLE,
    )
    return image


IDEAS = [
    ("A 印章「温」", seal),
    ("B 折页成 W", pages),
    ("C 书签书页", book),
    ("D 一温一 W", split),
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
        canvas.paste(builder(big), (x, pad + 50), builder(big))

        light_y = pad + 50 + big + 30
        draw.rounded_rectangle(
            (x, light_y, x + 150, light_y + 110), radius=14, fill=(255, 255, 255)
        )
        canvas.paste(builder(small), (x + 47, light_y + 27), builder(small))

        dark_y = light_y + 120
        draw.rounded_rectangle(
            (x, dark_y, x + 150, dark_y + 110), radius=14, fill=(20, 22, 28)
        )
        canvas.paste(builder(small), (x + 47, dark_y + 27), builder(small))

    canvas.save(OUT)
    print(OUT)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
