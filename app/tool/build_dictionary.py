#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""从 ECDICT CSV 生成 App 使用的精简离线词库。

筛选规则（满足任一条即保留）：
  1. 带考试标签：zk / gk / cet4 / cet6 / ky / toefl / ielts / gre
  2. 牛津 3000、柯林斯星级词
  3. BNC 或当代语料库词频在前 20000
  4. 出现在 --extra-words 指定的错词表中（保证已有错词一定有释义）

ECDICT 采用 MIT 许可，生成结果中保留来源和许可信息。
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import sqlite3
import sys
from datetime import datetime, timezone
from pathlib import Path

EXAM_TAGS = {"zk", "gk", "cet4", "cet6", "ky", "toefl", "ielts", "gre"}
FREQUENCY_LIMIT = 20000
SOURCE_NAME = "ECDICT"
SOURCE_REPOSITORY = "https://github.com/skywind3000/ECDICT"
SOURCE_LICENSE = "MIT"


def normalize_word(word: str) -> str:
    """与 ECDICT 的 strip-word 规则一致：只保留字母数字并转小写。"""
    return "".join(character for character in word if character.isalnum()).lower()


def parse_int(value: str | None) -> int:
    try:
        return int(value or 0)
    except ValueError:
        return 0


def load_extra_words(paths: list[Path]) -> set[str]:
    words: set[str] = set()
    for path in paths:
        if not path.exists():
            continue
        with path.open("r", encoding="utf-8-sig", newline="") as handle:
            reader = csv.DictReader(handle)
            if not reader.fieldnames:
                continue
            word_column = next(
                (name for name in reader.fieldnames if name in {"单词", "word"}),
                None,
            )
            if word_column is None:
                continue
            for row in reader:
                normalized = normalize_word(row.get(word_column, ""))
                if normalized:
                    words.add(normalized)
    return words


def should_keep(row: dict[str, str], extra_words: set[str]) -> bool:
    normalized = normalize_word(row.get("word", ""))
    if normalized in extra_words:
        return True
    if set((row.get("tag") or "").split()) & EXAM_TAGS:
        return True
    if row.get("oxford") == "1" or parse_int(row.get("collins")) > 0:
        return True
    bnc = parse_int(row.get("bnc"))
    frq = parse_int(row.get("frq"))
    return 0 < bnc <= FREQUENCY_LIMIT or 0 < frq <= FREQUENCY_LIMIT


def score(row: dict[str, str]) -> tuple[int, int, int]:
    """同一规范化拼写出现多条时，优先保留信息更完整的一条。"""
    return (
        len(row.get("translation") or ""),
        len(row.get("definition") or ""),
        len(row.get("phonetic") or ""),
    )


def build_database(
    source: Path,
    output: Path,
    extra_word_files: list[Path],
    source_commit: str,
    source_blob: str,
) -> dict[str, object]:
    if not source.exists():
        raise FileNotFoundError(f"找不到 ECDICT CSV：{source}")

    extra_words = load_extra_words(extra_word_files)
    selected: dict[str, dict[str, str]] = {}
    total_rows = 0

    with source.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        for row in reader:
            total_rows += 1
            if not should_keep(row, extra_words):
                continue
            normalized = normalize_word(row.get("word", ""))
            if not normalized:
                continue
            current = selected.get(normalized)
            if current is None or score(row) > score(current):
                selected[normalized] = row

    output.parent.mkdir(parents=True, exist_ok=True)
    temporary = output.with_suffix(".sqlite.tmp")
    if temporary.exists():
        temporary.unlink()

    connection = sqlite3.connect(temporary)
    try:
        connection.executescript(
            """
            PRAGMA journal_mode = OFF;
            PRAGMA synchronous = OFF;
            CREATE TABLE dictionary_entries (
                normalized_word TEXT PRIMARY KEY,
                word TEXT NOT NULL,
                phonetic TEXT NOT NULL DEFAULT '',
                translation TEXT NOT NULL DEFAULT '',
                definition TEXT NOT NULL DEFAULT '',
                tags TEXT NOT NULL DEFAULT '',
                collins INTEGER NOT NULL DEFAULT 0,
                oxford INTEGER NOT NULL DEFAULT 0,
                bnc INTEGER NOT NULL DEFAULT 0,
                frq INTEGER NOT NULL DEFAULT 0,
                exchange TEXT NOT NULL DEFAULT ''
            ) WITHOUT ROWID;
            CREATE INDEX dictionary_word_idx ON dictionary_entries(word COLLATE NOCASE);
            CREATE TABLE metadata (
                key TEXT PRIMARY KEY,
                value TEXT NOT NULL
            ) WITHOUT ROWID;
            """
        )
        connection.executemany(
            """
            INSERT INTO dictionary_entries (
                normalized_word, word, phonetic, translation, definition, tags,
                collins, oxford, bnc, frq, exchange
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                (
                    normalized,
                    row.get("word", ""),
                    row.get("phonetic", "") or "",
                    row.get("translation", "") or "",
                    row.get("definition", "") or "",
                    row.get("tag", "") or "",
                    parse_int(row.get("collins")),
                    1 if row.get("oxford") == "1" else 0,
                    parse_int(row.get("bnc")),
                    parse_int(row.get("frq")),
                    row.get("exchange", "") or "",
                )
                for normalized, row in selected.items()
            ),
        )
        metadata = {
            "source_name": SOURCE_NAME,
            "source_repository": SOURCE_REPOSITORY,
            "source_license": SOURCE_LICENSE,
            "source_commit": source_commit,
            "source_blob": source_blob,
            "generated_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "selection_rule": (
                "exam tags OR oxford/collins OR bnc/frq <= 20000 OR extra words"
            ),
            "source_rows": str(total_rows),
            "selected_rows": str(len(selected)),
            "extra_words": str(len(extra_words)),
        }
        connection.executemany(
            "INSERT INTO metadata(key, value) VALUES (?, ?)", metadata.items()
        )
        connection.commit()
        connection.execute("VACUUM")
        connection.commit()
    finally:
        connection.close()

    temporary.replace(output)
    if source_blob:
        output.with_name("version.txt").write_text(source_blob + "\n", encoding="utf-8")
    missing_extra = sorted(
        word for word in extra_words if word not in selected
    )
    return {
        "output": str(output),
        "size_bytes": output.stat().st_size,
        "source_rows": total_rows,
        "selected_rows": len(selected),
        "extra_words": len(extra_words),
        "missing_extra_words": missing_extra,
    }


def main() -> int:
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, ValueError):
            pass

    parser = argparse.ArgumentParser(description="生成精简 ECDICT 离线词库")
    parser.add_argument("source", type=Path, help="ECDICT ecdict.csv")
    parser.add_argument("output", type=Path, help="输出 SQLite 文件")
    parser.add_argument(
        "--extra-words",
        type=Path,
        action="append",
        default=[],
        help="需要强制保留的错词 CSV，可重复传入",
    )
    parser.add_argument("--source-commit", default="")
    parser.add_argument("--source-blob", default="")
    args = parser.parse_args()

    result = build_database(
        args.source,
        args.output,
        args.extra_words,
        args.source_commit,
        args.source_blob,
    )
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
