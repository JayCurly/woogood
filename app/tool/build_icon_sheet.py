#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""用开源图标库（Phosphor / Tabler，均为宽松许可）的字形做底，
套上温故品牌色，生成一个对比页，再用浏览器截图成 PNG。"""

from __future__ import annotations

import os
import urllib.request
from pathlib import Path

OUT = Path(r"C:\Users\wy\Documents\new_project\icon-sheet.html")

ICONS = [
    ("ph/book-open-text", "摊开的书"),
    ("ph/seal-check", "印章 + 勾"),
    ("ph/book-bookmark", "书 + 书签"),
    ("ph/lightbulb-filament", "灯丝（温）"),
    ("ph/scroll", "卷轴"),
    ("ph/translate", "翻译"),
    ("ph/graduation-cap", "学士帽"),
    ("tabler/book-2", "线描书"),
]

CREAM = "%23FAF7F1"


def fetch(name: str) -> str:
    url = f"https://api.iconify.design/{name}.svg?color={CREAM}&height=160"
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read().decode("utf-8")


def tile(svg: str, size: int, dark_bg: bool = True) -> str:
    background = (
        "linear-gradient(160deg,#3A7263 0%,#2F5D50 45%,#1A3830 100%)"
        if dark_bg
        else "#FFFFFF"
    )
    return f"""
    <div style="width:{size}px;height:{size}px;border-radius:{int(size*0.22)}px;
      background:{background};display:flex;align-items:center;justify-content:center;
      box-shadow:0 6px 18px rgba(0,0,0,.18);position:relative;">
      <div style="width:{int(size*0.62)}px;height:{int(size*0.62)}px;display:flex;
        align-items:center;justify-content:center;">{svg}</div>
      <div style="position:absolute;right:{int(size*0.14)}px;top:{int(size*0.14)}px;
        width:{max(6,int(size*0.09))}px;height:{max(6,int(size*0.09))}px;border-radius:50%;
        background:#B4453A;"></div>
    </div>
    """


def main() -> int:
    proxy = os.environ.get("HTTPS_PROXY") or os.environ.get("https_proxy")
    if proxy:
        opener = urllib.request.build_opener(
            urllib.request.ProxyHandler({"http": proxy, "https": proxy})
        )
        urllib.request.install_opener(opener)

    cards = []
    for name, label in ICONS:
        try:
            svg = fetch(name)
        except Exception as error:  # noqa: BLE001
            svg = f"<span style='color:#fff;font-size:12px'>{error}</span>"
        cards.append(
            f"""
            <div style="display:flex;flex-direction:column;gap:10px;align-items:flex-start">
              <div style="font:600 15px/1.2 'Microsoft YaHei';color:#2B302B">{label}</div>
              <div style="font:12px/1 'Consolas';color:#8A8F88">{name}</div>
              {tile(svg, 180)}
              <div style="display:flex;gap:10px;align-items:center">
                <div style="background:#fff;border-radius:12px;padding:10px">{tile(svg, 56)}</div>
                <div style="background:#14161C;border-radius:12px;padding:10px">{tile(svg, 56)}</div>
              </div>
            </div>
            """
        )

    html = f"""<!doctype html>
<html><head><meta charset="utf-8"><title>icon sheet</title></head>
<body style="margin:0;padding:28px;background:#EEECE7">
  <div style="display:grid;grid-template-columns:repeat(4,240px);gap:26px">
    {''.join(cards)}
  </div>
</body></html>
"""
    OUT.write_text(html, encoding="utf-8")
    print(OUT)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
