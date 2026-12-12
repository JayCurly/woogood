"""找出源码里被问号覆盖的中文（批量写入时的编码事故），含单个问号。"""

from pathlib import Path
import re

STRING = re.compile(r"'[^'\n]*'")
CJK = re.compile(r"[\u4e00-\u9fff]")

for path in Path("lib").rglob("*.dart"):
    text = path.read_text(encoding="utf-8")
    for lineno, line in enumerate(text.splitlines(), 1):
        hits = []
        for s in STRING.findall(line):
            if "\ufffd" in s:
                hits.append(s)
            elif "?" in s and CJK.search(s):
                hits.append(s)
        if hits or "\ufffd" in line:
            print(f"{path}:{lineno}: {ascii(line.strip()[:140])}")
