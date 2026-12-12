"""生成四套桌面图标（一主题一张）。

Android 的图标必须在编译期存在（activity-alias 机制），所以这里是
"预设"，不是运行时调色：改配色就改下面的 ICONS，重跑一次。

用法（在 app/ 下）：python tool/generate_icons.py
会写入：
  android/app/src/main/res/drawable/ic_face_<id>_fg.xml
  android/app/src/main/res/drawable/ic_launcher_bg_<id>.xml
  android/app/src/main/res/mipmap-anydpi-v26/ic_launcher_<id>.xml
  AndroidManifest.xml 里 ICON_ALIASES_START / END 之间
"""

from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"
MANIFEST = ROOT / "android/app/src/main/AndroidManifest.xml"


def circle(cx, cy, r):
    return (f"M{round(cx - r, 2)},{cy}"
            f"a{r},{r} 0 1,1 {round(2 * r, 2)},0"
            f"a{r},{r} 0 1,1 {round(-2 * r, 2)},0z")


def stroke(path, color, width):
    return (f'        <path\n'
            f'            android:pathData="{path}"\n'
            f'            android:fillColor="#00000000"\n'
            f'            android:strokeColor="{color}"\n'
            f'            android:strokeWidth="{width}"\n'
            f'            android:strokeLineCap="round"\n'
            f'            android:strokeLineJoin="round" />')


def fill(path, color):
    return (f'        <path\n'
            f'            android:pathData="{path}"\n'
            f'            android:fillColor="{color}" />')


HAIR = "M22,14 L36,38 L50,14 L64,38 L78,14"
BIG_ARC = "M50,61 Q64,47 78,61"
SMALL_ARC = "M22,62 Q31,52 40,62"

# 四个图标：字体色 = 主题 primary，嘴 = accent，深色主题的瞳孔 = background
ICONS = [
    dict(
        id="wen", alias="Wen", bg="#FBF5E8",
        paths=lambda: [
            stroke(HAIR, "#9E5228", 8),
            fill(circle(64, 58, 15.5), "#E0CBA8"),
            fill(circle(66, 60, 5.7), "#2B2116"),
            fill(circle(31, 60, 10), "#E0CBA8"),
            fill(circle(31, 62, 3.7), "#2B2116"),
            stroke("M44,77 Q49,82 54,77", "#BF7420", 5.2),
        ],
    ),
    dict(
        id="gu", alias="Gu", bg="#FAF7F1",
        paths=lambda: [
            stroke(HAIR, "#2F5D50", 8),
            # 墨印：眼盘实心，瞳孔用底色"挖白"
            fill(circle(64, 58, 15.5), "#2F5D50"),
            fill(circle(65, 59, 5.6), "#FAF7F1"),
            fill(circle(31, 60, 10), "#2F5D50"),
            fill(circle(31, 61, 3.8), "#FAF7F1"),
            # 老花镜：横梁 + 两条镜腿
            stroke("M41,59 L48.5,59", "#2F5D50", 4.5),
            stroke("M21,59 L15,59", "#2F5D50", 4),
            stroke("M79.5,59 L85.5,59", "#2F5D50", 4),
            # 抿嘴：一条横线，砖红
            stroke("M42,78.5 L56,78.5", "#B4453A", 5.5),
        ],
    ),
    dict(
        id="woo", alias="Woo", bg="#14161C",
        paths=lambda: [
            stroke(HAIR, "#7554F2", 8),
            stroke(BIG_ARC, "#ECEAF5", 6.5),      # 弯眼（眨的那只）
            fill(circle(31, 60, 10), "#ECEAF5"),
            fill(circle(31, 61, 3.7), "#14161C"),
            fill(circle(49, 79.5, 4.6), "#22D3EE"),  # 小圆嘴
        ],
    ),
    dict(
        id="good", alias="Good", bg="#16120C",
        paths=lambda: [
            stroke(HAIR, "#E8B34B", 8),
            stroke(BIG_ARC, "#F5EEE2", 6.5),
            stroke(SMALL_ARC, "#F5EEE2", 6.5),
            fill("M37,75 L61,75 Q61,87 49,87 Q37,87 37,75 Z", "#F0724E"),  # 大张口
        ],
    ),
]


def vector(icon):
    body = "\n".join(icon["paths"]())
    return f'''<?xml version="1.0" encoding="utf-8"?>
<!-- 由 tool/generate_icons.py 生成，不要手改 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <group
        android:translateX="18"
        android:translateY="18"
        android:scaleX="0.72"
        android:scaleY="0.72">
{body}
    </group>
</vector>
'''


def adaptive(icon):
    return f'''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_bg_{icon['id']}" />
    <foreground android:drawable="@drawable/ic_face_{icon['id']}_fg" />
</adaptive-icon>
'''


def bg_drawable(icon):
    return f'''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="{icon['bg']}" />
</shape>
'''


def alias(icon, enabled):
    return f'''        <activity-alias
            android:name=".Icon{icon['alias']}"
            android:targetActivity=".MainActivity"
            android:enabled="{"true" if enabled else "false"}"
            android:exported="true"
            android:label="温故"
            android:icon="@mipmap/ic_launcher_{icon['id']}">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity-alias>'''


def main():
    (RES / "drawable").mkdir(parents=True, exist_ok=True)
    (RES / "mipmap-anydpi-v26").mkdir(parents=True, exist_ok=True)

    for icon in ICONS:
        (RES / "drawable" / f"ic_launcher_bg_{icon['id']}.xml").write_text(
            bg_drawable(icon), encoding="utf-8")
        (RES / "drawable" / f"ic_face_{icon['id']}_fg.xml").write_text(
            vector(icon), encoding="utf-8")
        (RES / "mipmap-anydpi-v26" / f"ic_launcher_{icon['id']}.xml").write_text(
            adaptive(icon), encoding="utf-8")

    blocks = [alias(icon, icon["id"] == "gu") for icon in ICONS]
    src = MANIFEST.read_text(encoding="utf-8")
    pattern = re.compile(r"(<!-- ICON_ALIASES_START -->).*?(<!-- ICON_ALIASES_END -->)", re.S)
    if not pattern.search(src):
        raise SystemExit("AndroidManifest.xml 里找不到 ICON_ALIASES_START / END 标记")
    src = pattern.sub(lambda m: f'{m.group(1)}\n' + "\n".join(blocks) + f'\n        {m.group(2)}', src)
    MANIFEST.write_text(src, encoding="utf-8")
    print(f"生成 {len(ICONS)} 套图标：{', '.join(i['id'] for i in ICONS)}")


if __name__ == "__main__":
    main()
