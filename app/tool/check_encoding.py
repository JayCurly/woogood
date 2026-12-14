#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""检查源码里是否混入了乱码（UTF-8 被按 GBK 解码的典型结果）。"""

import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent / "lib"

# 这些字在正常中文里几乎不会出现，一旦出现基本可以判定是乱码。
SUSPECT_CHARS = "鍐浠鏂鐨涓绱瀛璁锛銆锟镄勬垜浣犱粬杩欎釜"


def main() -> int:
    problems = 0
    for path in sorted(ROOT.rglob("*.dart")):
        text = path.read_text(encoding="utf-8", errors="replace")
        hits = [line for line in text.splitlines() if any(c in line for c in SUSPECT_CHARS)]
        replacement = "\ufffd" in text
        if hits or replacement:
            problems += 1
            print(f"{path.relative_to(ROOT.parent)}  可疑行 {len(hits)}  替换字符 {replacement}")
            for line in hits[:3]:
                print("   ", line.strip()[:100])
    if problems == 0:
        print("未发现乱码")
    return 0


if __name__ == "__main__":
    sys.exit(main())
