"""生成 Windows 的 app_icon.ico（Woo 那张脸）。

和 Android 那边同一套几何（100×100 坐标系、缩到 72% 居中），只是换成位图：
按 2048 画一遍，再让 Pillow 用 LANCZOS 缩到各个尺寸。

用法（在 app/ 下）：python tool/make_windows_icon.py
"""

import math
import os
import shutil
from pathlib import Path

from PIL import Image, ImageDraw

SIZES = [256, 128, 64, 48, 32, 24, 16]
BASE = 2048
K = BASE / 100
SCALE = 0.72   # 和自适应图标一致：图形缩到 72%，四周留白
OFFSET = 18.0  # (100 - 100 * 0.72) / 2

BG = (0x14, 0x16, 0x1C, 255)
HAIR = (0x75, 0x54, 0xF2, 255)
EYE = (0xEC, 0xEA, 0xF5, 255)
PUPIL = (0x14, 0x16, 0x1C, 255)
MOUTH = (0x22, 0xD3, 0xEE, 255)

DEST = Path(__file__).resolve().parent.parent / "windows/runner/resources/app_icon.ico"

# 桌面快捷方式用的是 AppData 里的一份拷贝，不跟 exe 走，所以两边都要写
SHORTCUT_ICON = (
    Path(os.environ.get("APPDATA", ""))
    / "com.wy.kaoyan/kaoyan_english_app/icons/wengu-open.ico"
)


def T(x, y):
    """100 网格 → 像素，带 0.72 缩放和居中偏移。"""
    return ((OFFSET + x * SCALE) * K, (OFFSET + y * SCALE) * K)


def polyline(draw, pts, color, width, round_ends=True):
    """把折线画成带宽度的多边形（两端和拐角补圆），避免 Pillow 的接缝。"""
    half = width / 2
    n = len(pts)
    outer, inner = [], []
    for i, (x, y) in enumerate(pts):
        if i == 0:
            dx, dy = pts[1][0] - x, pts[1][1] - y
        elif i == n - 1:
            dx, dy = x - pts[-2][0], y - pts[-2][1]
        else:
            dx, dy = pts[i + 1][0] - pts[i - 1][0], pts[i + 1][1] - pts[i - 1][1]
        length = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / length, dx / length
        outer.append(T(x + nx * half, y + ny * half))
        inner.append(T(x - nx * half, y - ny * half))

    draw.polygon(outer + inner[::-1], fill=color)

    r = half * SCALE * K
    joints = pts if len(pts) <= 8 else (pts[0], pts[-1]) if round_ends else pts
    for x, y in joints:
        cx, cy = T(x, y)
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)


def quad(p0, p1, p2, steps=96):
    out = []
    for i in range(steps + 1):
        t = i / steps
        out.append((
            (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t ** 2 * p2[0],
            (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t ** 2 * p2[1],
        ))
    return out


def disc(draw, cx, cy, r, color):
    x, y = T(cx, cy)
    rr = r * SCALE * K
    draw.ellipse([x - rr, y - rr, x + rr, y + rr], fill=color)


def main():
    img = Image.new("RGBA", (BASE, BASE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # 底板：圆角方，四角透明（Windows 不做遮罩，形状由我们给）
    d.rounded_rectangle([0, 0, BASE - 1, BASE - 1], radius=round(23 * K), fill=BG)

    # W 头发（拐角补圆，读起来才和矢量版一致）
    polyline(d, [(22, 14), (36, 38), (50, 14), (64, 38), (78, 14)], HAIR, 8)
    # 弯眼（眨的那只）
    polyline(d, quad((50, 61), (64, 47), (78, 61)), EYE, 6.5, round_ends=False)
    # 圆眼 + 瞳孔
    disc(d, 31, 60, 10, EYE)
    disc(d, 31, 61, 3.7, PUPIL)
    # 小圆嘴
    disc(d, 49, 79.5, 4.6, MOUTH)

    DEST.parent.mkdir(parents=True, exist_ok=True)
    img.save(DEST, format="ICO", sizes=[(s, s) for s in SIZES])
    print(f"写入 {DEST}（{', '.join(str(s) for s in SIZES)}）")

    if SHORTCUT_ICON.parent.exists():
        shutil.copyfile(DEST, SHORTCUT_ICON)
        print(f"同步快捷方式图标 {SHORTCUT_ICON}")

    preview = DEST.with_name("app_icon_preview.png")
    img.resize((256, 256), Image.LANCZOS).save(preview)
    print(f"预览 {preview}")


if __name__ == "__main__":
    main()
