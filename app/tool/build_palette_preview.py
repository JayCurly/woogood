#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""生成配色方案的对比预览图，用于挑选 UI 主色和图标配色。"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(r"C:\Users\wy\AppData\Local\Temp\opencode\palettes.png")

WIDTH, HEIGHT = 1500, 860
CARD_W, CARD_H = 460, 720
TOP = 110

SCHEMES = [
    {
        "key": "A",
        "name": "沉静蓝",
        "desc": "延续现在的蓝，加暖橙点缀",
        "bg": (245, 247, 251),
        "surface": (255, 255, 255),
        "primary": (47, 107, 255),
        "accent": (240, 160, 42),
        "text": (16, 24, 40),
        "success": (22, 163, 74),
        "warning": (245, 158, 11),
        "danger": (220, 38, 38),
        "icon_top": (47, 107, 255),
        "icon_bottom": (18, 45, 122),
        "icon_letter": (255, 255, 255),
    },
    {
        "key": "B",
        "name": "纸感墨绿",
        "desc": "米白纸面 + 深墨绿，安静耐看",
        "bg": (250, 247, 241),
        "surface": (255, 255, 255),
        "primary": (31, 111, 92),
        "accent": (192, 112, 60),
        "text": (31, 36, 33),
        "success": (22, 128, 92),
        "warning": (200, 138, 40),
        "danger": (178, 58, 48),
        "icon_top": (37, 130, 108),
        "icon_bottom": (18, 74, 62),
        "icon_letter": (250, 247, 241),
    },
    {
        "key": "C",
        "name": "深夜青",
        "desc": "暗色优先，青绿主色，护眼",
        "bg": (15, 21, 36),
        "surface": (24, 32, 51),
        "primary": (53, 194, 165),
        "accent": (125, 162, 255),
        "text": (230, 237, 247),
        "success": (52, 199, 123),
        "warning": (240, 178, 74),
        "danger": (240, 104, 104),
        "icon_top": (24, 38, 58),
        "icon_bottom": (10, 16, 28),
        "icon_letter": (53, 194, 165),
    },
]


def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    candidates = [
        r"C:\Windows\Fonts\msyhbd.ttc" if bold else r"C:\Windows\Fonts\msyh.ttc",
        r"C:\Windows\Fonts\simhei.ttf",
        r"C:\Windows\Fonts\arial.ttf",
    ]
    for path in candidates:
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            continue
    return ImageFont.load_default()


def rounded_icon(scheme: dict, size: int) -> Image.Image:
    icon = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(icon)
    for y in range(size):
        ratio = y / (size - 1)
        color = tuple(
            round(scheme["icon_top"][i] + (scheme["icon_bottom"][i] - scheme["icon_top"][i]) * ratio)
            for i in range(3)
        )
        draw.line([(0, y), (size, y)], fill=color)

    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size - 1, size - 1), radius=int(size * 0.22), fill=255)
    icon.putalpha(mask)

    letter = ImageDraw.Draw(icon)
    font = load_font(int(size * 0.62), bold=True)
    text = "W"
    box = letter.textbbox((0, 0), text, font=font)
    letter.text(
        ((size - (box[2] - box[0])) / 2 - box[0], (size - (box[3] - box[1])) / 2 - box[1]),
        text,
        font=font,
        fill=scheme["icon_letter"],
    )
    return icon


def draw_card(canvas: Image.Image, scheme: dict, x: int) -> None:
    draw = ImageDraw.Draw(canvas)
    title_font = load_font(30, bold=True)
    body_font = load_font(19)
    label_font = load_font(17)
    small_font = load_font(15)

    draw.rounded_rectangle(
        (x, TOP, x + CARD_W, TOP + CARD_H), radius=22, fill=(255, 255, 255), outline=(225, 228, 235), width=2
    )
    draw.text((x + 26, TOP + 22), f"{scheme['key']}  {scheme['name']}", font=title_font, fill=(20, 24, 35))
    draw.text((x + 26, TOP + 64), scheme["desc"], font=small_font, fill=(110, 116, 130))

    # 图标预览
    icon = rounded_icon(scheme, 150)
    canvas.paste(icon, (x + 26, TOP + 100), icon)

    # 主界面示意
    preview_x = x + 200
    preview_y = TOP + 100
    draw.rounded_rectangle(
        (preview_x, preview_y, preview_x + 234, preview_y + 150),
        radius=14,
        fill=scheme["bg"],
        outline=(228, 231, 238),
    )
    draw.rounded_rectangle(
        (preview_x + 14, preview_y + 16, preview_x + 220, preview_y + 56),
        radius=10,
        fill=scheme["surface"],
    )
    draw.text((preview_x + 26, preview_y + 26), "今日学习", font=label_font, fill=scheme["text"])
    draw.rounded_rectangle(
        (preview_x + 14, preview_y + 68, preview_x + 120, preview_y + 104),
        radius=9,
        fill=scheme["primary"],
    )
    draw.text((preview_x + 30, preview_y + 78), "开始复习", font=small_font, fill=(255, 255, 255))
    draw.rounded_rectangle(
        (preview_x + 130, preview_y + 68, preview_x + 220, preview_y + 104),
        radius=9,
        fill=scheme["surface"],
        outline=scheme["accent"],
        width=2,
    )
    draw.text((preview_x + 146, preview_y + 78), "写作", font=small_font, fill=scheme["accent"])

    # 色板
    palette_y = TOP + 286
    entries = [
        ("背景", scheme["bg"]),
        ("卡片", scheme["surface"]),
        ("主色", scheme["primary"]),
        ("强调", scheme["accent"]),
        ("正文", scheme["text"]),
    ]
    for index, (label, color) in enumerate(entries):
        row = index // 3
        column = index % 3
        cell_x = x + 26 + column * 138
        cell_y = palette_y + row * 78
        draw.rounded_rectangle(
            (cell_x, cell_y, cell_x + 122, cell_y + 44), radius=9, fill=color, outline=(210, 214, 222)
        )
        draw.text((cell_x, cell_y + 48), label, font=small_font, fill=(110, 116, 130))

    # 四档评价
    rating_y = TOP + 480
    draw.text((x + 26, rating_y), "四档评价", font=label_font, fill=(90, 96, 110))
    ratings = [
        ("忘记", scheme["danger"]),
        ("困难", scheme["warning"]),
        ("良好", scheme["primary"]),
        ("简单", scheme["success"]),
    ]
    for index, (label, color) in enumerate(ratings):
        chip_x = x + 26 + index * 106
        draw.rounded_rectangle((chip_x, rating_y + 28, chip_x + 92, rating_y + 70), radius=9, fill=color)
        draw.text((chip_x + 26, rating_y + 41), label, font=small_font, fill=(255, 255, 255))

    draw.text(
        (x + 26, TOP + CARD_H - 62),
        "图标：底色取主色渐变，W 用高对比色",
        font=small_font,
        fill=(120, 126, 140),
    )


def main() -> int:
    canvas = Image.new("RGB", (WIDTH, HEIGHT), (243, 245, 249))
    draw = ImageDraw.Draw(canvas)
    draw.text((40, 34), "温故 · 配色方案对比", font=load_font(38, bold=True), fill=(20, 26, 38))
    draw.text((40, 84), "同一套语义色：忘记红 / 困难橙 / 良好主色 / 简单绿", font=load_font(18), fill=(110, 116, 132))

    for index, scheme in enumerate(SCHEMES):
        draw_card(canvas, scheme, 40 + index * (CARD_W + 26))

    canvas.save(OUT)
    print(OUT)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
