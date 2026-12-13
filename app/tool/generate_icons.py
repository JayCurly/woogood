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


def ring(cx, cy, r, color, width):
    return (f'        <path\n'
            f'            android:pathData="{circle(cx, cy, r)}"\n'
            f'            android:fillColor="#00000000"\n'
            f'            android:strokeColor="{color}"\n'
            f'            android:strokeWidth="{width}" />')


HAIR = "M22,14 L36,38 L50,14 L64,38 L78,14"
BIG_ARC = "M50,61 Q64,47 78,61"
SMALL_ARC = "M22,62 Q31,52 40,62"

# 只保留一个桌面图标：全象牙白（单色 + 挖白），跟着 exe 走，不再运行时切换。
# 四个主题的脸放在开屏动画里，见 lib/ui/widgets/splash_screen.dart。
APP_ICON = {
    "id": "ivory",
    "bg": "#14161C",
    "paths": [
        stroke(HAIR, "#ECEAF5", 8),
        # 两个眼圈 + 一个对号嘴，全部单色（瞳孔是底色透出来的）
        ring(64, 58, 15.5, "#ECEAF5", 7),
        ring(31, 60, 10, "#ECEAF5", 7),
        stroke("M44,79 L49,85 L59,74", "#ECEAF5", 5.5),
    ],
}


def vector(icon):
    body = "\n".join(icon["paths"])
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
    icon = APP_ICON
    (RES / "drawable").mkdir(parents=True, exist_ok=True)
    (RES / "mipmap-anydpi-v26").mkdir(parents=True, exist_ok=True)

    (RES / "drawable" / f"ic_launcher_bg_{icon['id']}.xml").write_text(
        bg_drawable(icon), encoding="utf-8")
    (RES / "drawable" / f"ic_face_{icon['id']}_fg.xml").write_text(
        vector(icon), encoding="utf-8")
    (RES / "mipmap-anydpi-v26" / f"ic_launcher_{icon['id']}.xml").write_text(
        adaptive(icon), encoding="utf-8")

    src = MANIFEST.read_text(encoding="utf-8")
    pattern = re.compile(r"(<!-- ICON_ALIASES_START -->).*?(<!-- ICON_ALIASES_END -->)", re.S)
    if not pattern.search(src):
        raise SystemExit("AndroidManifest.xml 里找不到 ICON_ALIASES_START / END 标记")
    # 不再需要 activity-alias：桌面图标只有一张
    src = pattern.sub(lambda m: f'{m.group(1)}\n        <!-- 桌面图标固定为全象牙白，不再切换 -->\n        {m.group(2)}', src)
    MANIFEST.write_text(src, encoding="utf-8")
    print(f"生成桌面图标：{icon['id']}")


if __name__ == "__main__":
    main()
