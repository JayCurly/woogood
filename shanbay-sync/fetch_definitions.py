#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""抓取扇贝词典释义，生成 App 可导入的 shanbay_definitions.json。

数据来源：扇贝官方 Skill 的只读接口
          /abc/words/senses?vocabulary_content=<单词>
仅用于个人学习：结果只保存在本机，不随 App 分发。

用法：
    python fetch_definitions.py                      # 抓取错词表里所有词
    python fetch_definitions.py --limit 20           # 只抓前 20 个
    python fetch_definitions.py --words solitary scrap
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import subprocess
import sys
from datetime import datetime
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
CACHE_FILE = DATA_DIR / "shanbay_definitions_cache.json"
OUTPUT_FILE = DATA_DIR / "shanbay_definitions.json"
DEFAULT_WORDS = DATA_DIR / "words.csv"

SKILL_SCRIPT = Path(
    os.environ.get(
        "SHANBAY_SKILL_SCRIPT",
        str(Path.home() / ".config" / "opencode" / "skills" / "shanbay" / "scripts" / "shanbay.py"),
    )
)


def load_cache() -> dict:
    if CACHE_FILE.exists():
        try:
            return json.loads(CACHE_FILE.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            return {}
    return {}


def save_cache(cache: dict) -> None:
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    CACHE_FILE.write_text(
        json.dumps(cache, ensure_ascii=False, indent=2), encoding="utf-8"
    )


def words_from_csv(path: Path) -> list[str]:
    words: list[str] = []
    seen: set[str] = set()
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        column = next(
            (name for name in (reader.fieldnames or []) if name in {"单词", "word"}),
            None,
        )
        if column is None:
            return words
        for row in reader:
            word = (row.get(column) or "").strip()
            key = word.lower()
            if word and key not in seen:
                seen.add(key)
                words.append(word)
    return words


def fetch_senses(word: str) -> dict | None:
    """调用扇贝只读接口；失败返回 None（不打断整批任务）。"""
    proc = subprocess.run(
        [
            sys.executable,
            str(SKILL_SCRIPT),
            "api",
            "/abc/words/senses",
            "--query",
            f"vocabulary_content={word}",
        ],
        capture_output=True,
        timeout=120,
    )
    if proc.returncode != 0:
        return None

    stdout = proc.stdout.decode("utf-8", "replace").strip()
    for line in reversed(stdout.splitlines()):
        line = line.strip()
        if line.startswith("{"):
            try:
                return json.loads(line)
            except ValueError:
                return None
    return None


def to_entry(word: str, payload: dict) -> dict:
    audios = payload.get("audios") or []
    first = audios[0] if audios else {}
    uk = first.get("uk") or {}
    us = first.get("us") or {}

    senses = []
    definitions = payload.get("definitions") or {}
    for item in definitions.get("cn") or []:
        senses.append(
            {
                "lang": "cn",
                "pos": (item.get("pos") or "").strip(),
                "def": (item.get("def") or "").strip(),
            }
        )
    for item in definitions.get("en") or []:
        senses.append(
            {
                "lang": "en",
                "pos": (item.get("pos") or "").strip(),
                "def": (item.get("def") or "").strip(),
            }
        )

    def audio_url(bucket: dict) -> str:
        urls = bucket.get("urls") or []
        return urls[0] if urls else ""

    return {
        "word": payload.get("content") or word,
        "phonetic_uk": uk.get("ipa") or "",
        "phonetic_us": us.get("ipa") or "",
        "audio_uk": audio_url(uk),
        "audio_us": audio_url(us),
        "senses": [sense for sense in senses if sense["def"]],
    }


def main() -> int:
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, ValueError):
            pass

    parser = argparse.ArgumentParser(description="抓取扇贝释义")
    parser.add_argument("--words", nargs="*", help="指定单词")
    parser.add_argument("--file", type=Path, default=DEFAULT_WORDS, help="错词 CSV")
    parser.add_argument("--limit", type=int, default=0, help="最多处理多少个词")
    parser.add_argument("--refresh", action="store_true", help="忽略缓存重新抓取")
    args = parser.parse_args()

    words = args.words or words_from_csv(args.file)
    if args.limit > 0:
        words = words[: args.limit]
    if not words:
        print("没有需要抓取的单词。", file=sys.stderr)
        return 1

    cache = {} if args.refresh else load_cache()
    entries: list[dict] = []
    fetched = 0
    failed: list[str] = []

    for index, word in enumerate(words, start=1):
        key = word.lower()
        cached = cache.get(key)
        if cached and cached.get("senses"):
            entries.append(cached)
            continue

        payload = fetch_senses(word)
        if payload is None:
            failed.append(word)
            print(f"[{index}/{len(words)}] {word} 抓取失败", file=sys.stderr)
            continue

        entry = to_entry(word, payload)
        if not entry["senses"]:
            failed.append(word)
            print(f"[{index}/{len(words)}] {word} 没有释义", file=sys.stderr)
            continue

        cache[key] = entry
        entries.append(entry)
        fetched += 1
        print(f"[{index}/{len(words)}] {word}  {len(entry['senses'])} 条释义")

    DATA_DIR.mkdir(parents=True, exist_ok=True)
    if fetched:
        save_cache(cache)

    document = {
        "generated_at": datetime.now().astimezone().isoformat(timespec="seconds"),
        "source": "扇贝词典（个人学习用途）",
        "words": entries,
    }
    OUTPUT_FILE.write_text(
        json.dumps(document, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    print(f"\n完成：{len(entries)} 个词，本次新抓 {fetched} 个，失败 {len(failed)} 个。")
    print(f"输出：{OUTPUT_FILE}")
    if failed:
        print("失败词：" + "、".join(failed[:20]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
