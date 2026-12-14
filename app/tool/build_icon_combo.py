#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""把「名字」和「软件特点（背单词卡片 / 阅读 / 写作）」放进同一个图标的四个方案。"""

from __future__ import annotations

import os
import urllib.request
from pathlib import Path

OUT = Path(r"C:\Users\wy\Documents\new_project\icon-combo.html")

INK = "#2F5D50"
INK_DARK = "#1A3830"
CREAM = "#FAF7F1"
RED = "#B4453A"
WHITE = "#FFFFFF"


def fetch(name: str, color: str, height: int = 120) -> str:
    url = (
        f"https://api.iconify.design/{name}.svg?color={color.replace('#', '%23')}"
        f"&height={height}"
    )
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read().decode("utf-8")


def inner(svg: str) -> str:
    """去掉 <svg> 外壳，只保留内部，方便嵌套。"""
    start = svg.find(">") + 1
    end = svg.rfind("</svg>")
    return svg[start:end]


def wrap(body: str, size: int = 200) -> str:
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 200 200">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#3A7263"/>
      <stop offset="0.5" stop-color="{INK}"/>
      <stop offset="1" stop-color="{INK_DARK}"/>
    </linearGradient>
  </defs>
  <rect width="200" height="200" rx="44" fill="url(#bg)"/>
  {body}
</svg>"""


def card_wen() -> str:
    return wrap(f"""
  <g transform="rotate(-6 100 100)">
    <rect x="46" y="34" width="108" height="132" rx="16" fill="{CREAM}"/>
    <rect x="46" y="34" width="108" height="20" rx="10" fill="#E9E3D6"/>
    <text x="100" y="128" text-anchor="middle" font-family="SimSun, serif"
      font-weight="700" font-size="72" fill="{INK}">温</text>
  </g>
  <circle cx="146" cy="146" r="24" fill="{RED}"/>
  <path d="M135 147 l8 8 l15 -16" fill="none" stroke="{WHITE}"
    stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
""")


def card_w() -> str:
    return wrap(f"""
  <rect x="44" y="32" width="112" height="136" rx="16" fill="{CREAM}"/>
  <rect x="44" y="32" width="112" height="20" rx="10" fill="#E9E3D6"/>
  <text x="100" y="136" text-anchor="middle" font-family="Microsoft YaHei, sans-serif"
    font-weight="700" font-size="80" fill="{INK}">W</text>
  <rect x="128" y="22" width="44" height="44" rx="10" fill="{RED}"/>
  <text x="150" y="56" text-anchor="middle" font-family="SimSun, serif"
    font-weight="700" font-size="30" fill="{CREAM}">温</text>
""")


def book_wen_w() -> str:
    return wrap(f"""
  <path d="M100 62 C80 48 52 46 32 52 L32 150 C52 144 80 146 100 160 Z" fill="{CREAM}"/>
  <path d="M100 62 C120 48 148 46 168 52 L168 150 C148 144 120 146 100 160 Z" fill="#EFE9DC"/>
  <text x="64" y="118" text-anchor="middle" font-family="SimSun, serif"
    font-weight="700" font-size="44" fill="{INK}">温</text>
  <text x="136" y="120" text-anchor="middle" font-family="Microsoft YaHei, sans-serif"
    font-weight="700" font-size="50" fill="{RED}">W</text>
""")


def seal_pen(pen_inner: str) -> str:
    return wrap(f"""
  <rect x="40" y="30" width="104" height="104" rx="16" fill="{CREAM}"/>
  <text x="92" y="108" text-anchor="middle" font-family="SimSun, serif"
    font-weight="700" font-size="70" fill="{INK}">温</text>
  <g transform="translate(112 108) scale(0.36)" fill="{RED}">{pen_inner}</g>
""")


def main() -> int:
    proxy = os.environ.get("HTTPS_PROXY") or os.environ.get("https_proxy")
    if proxy:
        urllib.request.install_opener(
            urllib.request.build_opener(
                urllib.request.ProxyHandler({"http": proxy, "https": proxy})
            )
        )

    pen = inner(fetch("ph/pen-nib", RED, 120))

    ideas = [
        ("① 单词卡 · 温", card_wen(), "卡片=背单词，勾=记住了，名字在卡上"),
        ("② 单词卡 · W + 温印", card_w(), "W 是主视觉，温作小印"),
        ("③ 摊开的书 · 温 + W", book_wen_w(), "左温右 W，书=阅读"),
        ("④ 温印 + 笔尖", seal_pen(pen), "印章=温故，笔=写作"),
    ]

    cards = []
    for label, svg, note in ideas:
        cards.append(
            f"""
            <div style="display:flex;flex-direction:column;gap:10px;align-items:flex-start">
              <div style="font:600 16px/1.2 'Microsoft YaHei';color:#2B302B">{label}</div>
              <div style="font:12px/1.3 'Microsoft YaHei';color:#7A7F78;max-width:230px">{note}</div>
              <div style="width:180px;height:180px">{svg}</div>
              <div style="display:flex;gap:10px;align-items:center">
                <div style="background:#fff;border-radius:12px;padding:10px">
                  <div style="width:56px;height:56px">{svg.replace('width="200" height="200"', 'width="56" height="56"')}</div>
                </div>
                <div style="background:#14161C;border-radius:12px;padding:10px">
                  <div style="width:56px;height:56px">{svg.replace('width="200" height="200"', 'width="56" height="56"')}</div>
                </div>
              </div>
            </div>
            """
        )

    html = f"""<!doctype html>
<html><head><meta charset="utf-8"><title>icon combo</title></head>
<body style="margin:0;padding:28px;background:#EEECE7">
  <div style="display:grid;grid-template-columns:repeat(4,260px);gap:24px">
    {''.join(cards)}
  </div>
</body></html>
"""
    OUT.write_text(html, encoding="utf-8")
    print(OUT)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
