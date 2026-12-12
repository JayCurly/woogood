#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""四个融合方案的 WooGood 配色版：石墨底 + 电紫 + 青。"""

from __future__ import annotations

import os
import urllib.request
from pathlib import Path

OUT = Path(r"C:\Users\wy\Documents\new_project\icon-combo-woo.html")

BG_TOP = "#252833"
BG_BOTTOM = "#14161C"
SURFACE = "#1D2027"
LINE = "#343946"
TEXT = "#ECEAF5"
PURPLE = "#7C5CFF"
CYAN = "#22D3EE"
CYAN_DARK = "#0891B2"


def fetch(name: str, color: str, height: int = 120) -> str:
    url = (
        f"https://api.iconify.design/{name}.svg?color={color.replace('#', '%23')}"
        f"&height={height}"
    )
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read().decode("utf-8")


def inner(svg: str) -> str:
    start = svg.find(">") + 1
    end = svg.rfind("</svg>")
    return svg[start:end]


def wrap(body: str, size: int = 200) -> str:
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 200 200">
  <defs>
    <linearGradient id="bgw" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="{BG_TOP}"/>
      <stop offset="1" stop-color="{BG_BOTTOM}"/>
    </linearGradient>
  </defs>
  <rect width="200" height="200" rx="44" fill="url(#bgw)"/>
  {body}
</svg>"""


def card_wen() -> str:
    return wrap(f"""
  <g transform="rotate(-6 100 100)">
    <rect x="46" y="34" width="108" height="132" rx="16" fill="{TEXT}"/>
    <rect x="46" y="34" width="108" height="20" rx="10" fill="#D6D3E6"/>
    <text x="100" y="128" text-anchor="middle" font-family="SimSun, serif"
      font-weight="700" font-size="72" fill="{PURPLE}">温</text>
  </g>
  <circle cx="146" cy="146" r="24" fill="{CYAN}"/>
  <path d="M135 147 l8 8 l15 -16" fill="none" stroke="{BG_BOTTOM}"
    stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
""")


def card_w() -> str:
    return wrap(f"""
  <rect x="44" y="32" width="112" height="136" rx="16" fill="{SURFACE}"
    stroke="{LINE}" stroke-width="3"/>
  <rect x="44" y="32" width="112" height="20" rx="10" fill="#2A2E3A"/>
  <text x="100" y="136" text-anchor="middle" font-family="Microsoft YaHei, sans-serif"
    font-weight="700" font-size="80" fill="{PURPLE}">W</text>
  <rect x="128" y="22" width="44" height="44" rx="10" fill="{CYAN}"/>
  <text x="150" y="56" text-anchor="middle" font-family="SimSun, serif"
    font-weight="700" font-size="30" fill="{BG_BOTTOM}">温</text>
""")


def book_wen_w() -> str:
    return wrap(f"""
  <path d="M100 62 C80 48 52 46 32 52 L32 150 C52 144 80 146 100 160 Z" fill="{TEXT}"/>
  <path d="M100 62 C120 48 148 46 168 52 L168 150 C148 144 120 146 100 160 Z" fill="#D6D3E6"/>
  <text x="64" y="118" text-anchor="middle" font-family="SimSun, serif"
    font-weight="700" font-size="44" fill="{PURPLE}">温</text>
  <text x="136" y="120" text-anchor="middle" font-family="Microsoft YaHei, sans-serif"
    font-weight="700" font-size="50" fill="{CYAN_DARK}">W</text>
""")


def seal_pen(pen_inner: str) -> str:
    return wrap(f"""
  <rect x="40" y="30" width="104" height="104" rx="16" fill="{PURPLE}"/>
  <text x="92" y="108" text-anchor="middle" font-family="SimSun, serif"
    font-weight="700" font-size="70" fill="{TEXT}">温</text>
  <g transform="translate(112 108) scale(0.36)" fill="{CYAN}">{pen_inner}</g>
""")


def main() -> int:
    proxy = os.environ.get("HTTPS_PROXY") or os.environ.get("https_proxy")
    if proxy:
        urllib.request.install_opener(
            urllib.request.build_opener(
                urllib.request.ProxyHandler({"http": proxy, "https": proxy})
            )
        )

    pen = inner(fetch("ph/pen-nib", CYAN, 120))

    ideas = [
        ("① 单词卡 · 温", card_wen(), "卡片=背单词，勾=记住了"),
        ("② 单词卡 · W + 温印", card_w(), "W 主视觉，温作小印"),
        ("③ 摊开的书 · 温 + W", book_wen_w(), "左温右 W，书=阅读"),
        ("④ 温印 + 笔尖", seal_pen(pen), "印章=温故，笔=写作"),
    ]

    cards = []
    for label, svg, note in ideas:
        small = svg.replace('width="200" height="200"', 'width="56" height="56"')
        cards.append(
            f"""
            <div style="display:flex;flex-direction:column;gap:10px;align-items:flex-start">
              <div style="font:600 16px/1.2 'Microsoft YaHei';color:#2B302B">{label}</div>
              <div style="font:12px/1.3 'Microsoft YaHei';color:#7A7F78;max-width:230px">{note}</div>
              <div style="width:180px;height:180px">{svg}</div>
              <div style="display:flex;gap:10px;align-items:center">
                <div style="background:#fff;border-radius:12px;padding:10px">
                  <div style="width:56px;height:56px">{small}</div>
                </div>
                <div style="background:#0F1115;border-radius:12px;padding:10px">
                  <div style="width:56px;height:56px">{small}</div>
                </div>
              </div>
            </div>
            """
        )

    html = f"""<!doctype html>
<html><head><meta charset="utf-8"><title>icon combo woo</title></head>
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
