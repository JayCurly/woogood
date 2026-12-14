#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""生成两套主题（温故 / WooGood）各三组配色的对比图。"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(r"C:\Users\wy\AppData\Local\Temp\opencode\themes.png")

CARD_W, CARD_H = 460, 470
GAP = 24
MARGIN = 40
TITLE_H = 78

WARM = [
    {
        "id": "温故 · 1",
        "name": "宣纸墨绿",
        "desc": "米白纸面 + 墨绿主色 + 朱砂点缀",
        "bg": (250, 247, 241),
        "card": (255, 255, 255),
        "primary": (47, 93, 80),
        "accent": (180, 69, 58),
        "text": (35, 42, 38),
        "glyph": "温",
        "icon_bg": (47, 93, 80),
        "icon_fg": (250, 247, 241),
    },
    {
        "id": "温故 · 2",
        "name": "米白靛蓝",
        "desc": "纸白 + 靛蓝主色 + 琥珀点缀",
        "bg": (250, 248, 243),
        "card": (255, 255, 255),
        "primary": (44, 62, 112),
        "accent": (192, 138, 62),
        "text": (31, 36, 48),
        "glyph": "温",
        "icon_bg": (44, 62, 112),
        "icon_fg": (250, 248, 243),
    },
    {
        "id": "温故 · 3",
        "name": "暖沙赭石",
        "desc": "暖沙底 + 赭石主色 + 黛蓝点缀",
        "bg": (247, 241, 232),
        "card": (255, 253, 249),
        "primary": (140, 90, 60),
        "accent": (60, 74, 90),
        "text": (42, 35, 29),
        "glyph": "温",
        "icon_bg": (140, 90, 60),
        "icon_fg": (255, 253, 249),
    },
]

COOL = [
    {
        "id": "WooGood · 1",
        "name": "深空青柠",
        "desc": "深空蓝底 + 电蓝主色 + 青柠点睛",
        "bg": (14, 21, 36),
        "card": (23, 32, 51),
        "primary": (59, 130, 246),
        "accent": (163, 230, 53),
        "text": (232, 238, 249),
        "glyph": "W",
        "icon_bg": (23, 32, 51),
        "icon_fg": (59, 130, 246),
    },
    {
        "id": "WooGood · 2",
        "name": "石墨电紫",
        "desc": "石墨底 + 电紫主色 + 青色点睛",
        "bg": (20, 22, 28),
        "card": (29, 32, 39),
        "primary": (124, 92, 255),
        "accent": (34, 211, 238),
        "text": (236, 234, 245),
        "glyph": "W",
        "icon_bg": (29, 32, 39),
        "icon_fg": (124, 92, 255),
    },
    {
        "id": "WooGood · 3",
        "name": "藏青荧光",
        "desc": "藏青底 + 荧光青主色 + 珊瑚点缀",
        "bg": (11, 27, 43),
        "card": (18, 40, 60),
        "primary": (34, 211, 238),
        "accent": (255, 107, 107),
        "text": (230, 244, 248),
        "glyph": "W",
        "icon_bg": (18, 40, 60),
        "icon_fg": (34, 211, 238),
    },
]


def font(size: int, bold: bool = False, serif: bool = False):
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


def draw_icon(canvas: Image.Image, scheme: dict, x: int, y: int, size: int = 92) -> None:
    draw = ImageDraw.Draw(canvas)
    draw.rounded_rectangle(
        (x, y, x + size, y + size), radius=int(size * 0.24), fill=scheme["icon_bg"]
    )
    glyph_font = font(int(size * 0.56), bold=True, serif=scheme["glyph"] != "W")
    box = draw.textbbox((0, 0), scheme["glyph"], font=glyph_font)
    draw.text(
        (x + (size - (box[2] - box[0])) / 2 - box[0], y + (size - (box[3] - box[1])) / 2 - box[1]),
        scheme["glyph"],
        font=glyph_font,
        fill=scheme["icon_fg"],
    )


def draw_card(canvas: Image.Image, scheme: dict, x: int, y: int) -> None:
    draw = ImageDraw.Draw(canvas)
    border = (228, 226, 220) if scheme["bg"][0] > 200 else (46, 52, 64)

    draw.rounded_rectangle(
        (x, y, x + CARD_W, y + CARD_H), radius=20, fill=scheme["card"], outline=border, width=2
    )

    draw.text((x + 24, y + 20), scheme["id"], font=font(25, bold=True), fill=scheme["text"])
    draw.text((x + 24, y + 52), scheme["name"], font=font(19, bold=True), fill=scheme["primary"])
    draw.text((x + 24, y + 78), scheme["desc"], font=font(15), fill=(140, 143, 150))

    draw_icon(canvas, scheme, x + 24, y + 108)

    # 主界面示意
    px, py = x + 132, y + 108
    draw.rounded_rectangle((px, py, px + 300, py + 92), radius=12, fill=scheme["bg"])
    draw.rounded_rectangle(
        (px + 14, py + 14, px + 286, py + 48), radius=8, fill=scheme["card"]
    )
    draw.text((px + 26, py + 23), "今日学习", font=font(14), fill=scheme["text"])
    draw.rounded_rectangle(
        (px + 14, py + 56, px + 120, py + 82), radius=7, fill=scheme["primary"]
    )
    draw.text((px + 32, py + 62), "开始复习", font=font(13), fill=(255, 255, 255))
    draw.rounded_rectangle(
        (px + 130, py + 56, px + 210, py + 82),
        radius=7,
        outline=scheme["accent"],
        width=2,
    )
    draw.text((px + 146, py + 62), "写作", font=font(13), fill=scheme["accent"])

    # 色块
    chips = [
        ("背景", scheme["bg"]),
        ("卡片", scheme["card"]),
        ("主色", scheme["primary"]),
        ("强调", scheme["accent"]),
        ("文字", scheme["text"]),
    ]
    for index, (label, color) in enumerate(chips):
        cx = x + 24 + index * 84
        cy = y + 218
        draw.rounded_rectangle((cx, cy, cx + 70, cy + 36), radius=8, fill=color, outline=border)
        draw.text((cx, cy + 42), label, font=font(13), fill=(140, 143, 150))

    # 四档评价
    draw.text((x + 24, y + 300), "四档评价", font=font(14), fill=(140, 143, 150))
    ratings = [
        ("忘记", (200, 62, 62)),
        ("困难", (224, 150, 52)),
        ("良好", scheme["primary"]),
        ("简单", (52, 156, 106)),
    ]
    for index, (label, color) in enumerate(ratings):
        cx = x + 24 + index * 106
        draw.rounded_rectangle((cx, y + 326, cx + 94, y + 362), radius=8, fill=color)
        draw.text((cx + 24, y + 336), label, font=font(13), fill=(255, 255, 255))

    draw.text((x + 24, y + 392), "图标取主色，字号靠高对比", font=font(13), fill=(150, 153, 160))


def main() -> int:
    rows = 2
    width = MARGIN * 2 + CARD_W * 3 + GAP * 2
    height = TITLE_H + MARGIN + (CARD_H + GAP) * rows
    canvas = Image.new("RGB", (width, height), (240, 241, 244))
    draw = ImageDraw.Draw(canvas)

    draw.text((MARGIN, 34), "温故 · 雅致温暖（默认）", font=font(32, bold=True, serif=True), fill=(46, 40, 34))
    draw.text((MARGIN + 520, 44), "WooGood · 冷峻有力", font=font(28, bold=True), fill=(28, 34, 48))

    for index, scheme in enumerate(WARM):
        draw_card(canvas, scheme, MARGIN + index * (CARD_W + GAP), TITLE_H)

    for index, scheme in enumerate(COOL):
        draw_card(
            canvas,
            scheme,
            MARGIN + index * (CARD_W + GAP),
            TITLE_H + CARD_H + GAP,
        )

    canvas.save(OUT)
    print(OUT)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
