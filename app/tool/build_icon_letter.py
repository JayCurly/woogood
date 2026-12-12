#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""纯字母图标的四个方案：WooGood 配色（石墨底 + 电紫 + 青）。"""

from __future__ import annotations

from pathlib import Path

OUT = Path(r"C:\Users\wy\Documents\new_project\icon-letter.html")

BG_TOP = "#252833"
BG_BOTTOM = "#14161C"
PURPLE = "#7C5CFF"
CYAN = "#22D3EE"


def wrap(body: str, size: int = 200) -> str:
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 200 200">
  <defs>
    <linearGradient id="bgw" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="{BG_TOP}"/>
      <stop offset="1" stop-color="{BG_BOTTOM}"/>
    </linearGradient>
    <linearGradient id="gw" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="{PURPLE}"/>
      <stop offset="1" stop-color="{CYAN}"/>
    </linearGradient>
  </defs>
  <rect width="200" height="200" rx="44" fill="url(#bgw)"/>
  {body}
</svg>"""


W_PATH = "M42 58 L68 140 L100 82 L132 140 L158 58"


def plain_w() -> str:
    return wrap(f"""
  <path d="{W_PATH}" fill="none" stroke="url(#gw)" stroke-width="22"
    stroke-linecap="round" stroke-linejoin="round"/>
""")


def w_underline() -> str:
    return wrap(f"""
  <path d="M46 52 L70 126 L100 74 L130 126 L154 52" fill="none" stroke="url(#gw)"
    stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M74 158 L126 158" fill="none" stroke="{CYAN}" stroke-width="12"
    stroke-linecap="round"/>
""")


def w_dot() -> str:
    return wrap(f"""
  <path d="{W_PATH}" fill="none" stroke="url(#gw)" stroke-width="22"
    stroke-linecap="round" stroke-linejoin="round"/>
  <circle cx="162" cy="148" r="11" fill="{CYAN}"/>
""")


def w_bold() -> str:
    return wrap(f"""
  <path d="M40 56 L66 142 L100 80 L134 142 L160 56" fill="none" stroke="{PURPLE}"
    stroke-width="26" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M100 80 L134 142 L160 56" fill="none" stroke="{CYAN}"
    stroke-width="26" stroke-linecap="round" stroke-linejoin="round"
    stroke-linejoin="round" opacity="0.92"/>
""")


IDEAS = [
    ("A 渐变 W", plain_w(), "最干净，紫到青渐变"),
    ("B W + 下划线", w_underline(), "下划线=划重点/书签"),
    ("C W + 句点", w_dot(), "句点=Good 的收尾"),
    ("D 双色 W", w_bold(), "右半青、左半紫，像翻开的两页"),
]


def main() -> int:
    cards = []
    for label, svg, note in IDEAS:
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
<html><head><meta charset="utf-8"><title>icon letter</title></head>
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
