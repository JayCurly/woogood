#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""扇贝错词每日快照。

作用：把「今天点过不认识的词」存成本地文件，为以后的学习 App 积累历史数据。
数据来源：扇贝官方 Skill 的只读命令
          shanbay.py today --only-unknown
特点：
  * 只读，不会修改扇贝里的任何内容。
  * 同一天多次运行会合并：每个词的今日次数取最大值，不会重复累加。
  * 每次运行后重建汇总表，方便以后一次性导入 App。
"""

from __future__ import annotations

import csv
import json
import os
import re
import subprocess
import sys
from datetime import datetime
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
LOG_DIR = BASE_DIR / "logs"
REVIEW_FILE = BASE_DIR / "今日错词.md"

SKILL_SCRIPT = Path(
    os.environ.get(
        "SHANBAY_SKILL_SCRIPT",
        str(Path.home() / ".config" / "opencode" / "skills" / "shanbay" / "scripts" / "shanbay.py"),
    )
)


def log(message: str) -> None:
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    with (LOG_DIR / "sync.log").open("a", encoding="utf-8") as fh:
        fh.write(f"{stamp} {message}\n")


def run_skill() -> dict:
    """调用官方 Skill，返回今日错词的 JSON。"""
    if not SKILL_SCRIPT.exists():
        raise RuntimeError(f"找不到扇贝 Skill 脚本：{SKILL_SCRIPT}")

    proc = subprocess.run(
        [sys.executable, str(SKILL_SCRIPT), "today", "--only-unknown"],
        capture_output=True,
        timeout=180,
    )
    stdout = proc.stdout.decode("utf-8", "replace").strip()
    stderr = proc.stderr.decode("utf-8", "replace").strip()

    if proc.returncode != 0:
        raise RuntimeError(stderr or f"扇贝命令失败，退出码 {proc.returncode}")

    for line in reversed(stdout.splitlines()):
        line = line.strip()
        if line.startswith("{"):
            return json.loads(line)
    raise RuntimeError("扇贝命令没有返回可解析的结果")


def normalize(payload: dict) -> dict:
    """把接口返回整理成固定的本地格式。"""
    now = datetime.now().astimezone().isoformat(timespec="seconds")
    progress = payload.get("progress") or {}
    words = []
    for item in payload.get("words") or []:
        words.append(
            {
                "word": item.get("word", ""),
                "word_id": item.get("id", ""),
                "type": item.get("type", ""),
                "today_unknown_count": item.get("today_unknown_count") or 0,
                "unknown_count": item.get("unknown_count"),
            }
        )
    words.sort(key=lambda w: (-w["today_unknown_count"], w["word"]))

    return {
        "date": progress.get("date") or datetime.now().strftime("%Y-%m-%d"),
        "captured_at": now,
        "first_captured_at": now,
        "book_id": payload.get("book_id", ""),
        "book": payload.get("book", ""),
        "progress": progress,
        "words": words,
    }


def merge(existing: dict, fresh: dict) -> dict:
    """同一天多次运行：取每个词今日次数的最大值，保留两边出现过的词。"""
    by_word = {w["word"]: w for w in existing.get("words", [])}

    for new_word in fresh["words"]:
        old_word = by_word.get(new_word["word"])
        if not old_word:
            by_word[new_word["word"]] = new_word
            continue

        merged = dict(new_word)
        merged["today_unknown_count"] = max(
            old_word.get("today_unknown_count") or 0,
            new_word.get("today_unknown_count") or 0,
        )
        candidates = [
            value
            for value in (old_word.get("unknown_count"), new_word.get("unknown_count"))
            if value is not None
        ]
        merged["unknown_count"] = max(candidates) if candidates else None
        by_word[new_word["word"]] = merged

    result = dict(fresh)
    result["first_captured_at"] = existing.get("first_captured_at") or existing.get("captured_at")
    result["words"] = sorted(
        by_word.values(), key=lambda w: (-(w.get("today_unknown_count") or 0), w["word"])
    )
    return result


def save_snapshot(snapshot: dict) -> Path:
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    path = DATA_DIR / f"{snapshot['date']}.json"
    temp = path.with_suffix(".json.tmp")
    temp.write_text(json.dumps(snapshot, ensure_ascii=False, indent=2), encoding="utf-8")
    temp.replace(path)
    return path


def load_all_snapshots() -> list[dict]:
    """只读取 YYYY-MM-DD.json 形式的每日快照。

    data 目录里还放着 shanbay_definitions.json，不能把它当成快照，
    否则会因缺少 date 字段而中断整个同步。
    """
    snapshots = []
    for path in sorted(DATA_DIR.glob("*.json")):
        if not re.fullmatch(r"\d{4}-\d{2}-\d{2}\.json", path.name):
            continue
        try:
            snap = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        if not isinstance(snap, dict) or not snap.get("date"):
            continue
        if not isinstance(snap.get("words"), list):
            continue
        snapshots.append(snap)
    return snapshots


def rebuild_tables(snapshots: list[dict]) -> None:
    """用全部每日快照重建 words.csv 和 word_totals.csv，天然不会重复。"""
    rows = []
    for snap in snapshots:
        for word in snap.get("words", []):
            cumulative = word.get("unknown_count")
            rows.append(
                {
                    "日期": snap["date"],
                    "单词": word["word"],
                    "扇贝词条ID": word.get("word_id", ""),
                    "类型": word.get("type", ""),
                    "今日不认识次数": word.get("today_unknown_count") or 0,
                    "扇贝累计次数(≥3)": "" if cumulative is None else cumulative,
                    "词书": snap.get("book", ""),
                    "抓取时间": snap.get("captured_at", ""),
                }
            )

    # 同一天同一单词只保留一条（取今日次数最大）
    deduped: dict[tuple[str, str], dict] = {}
    for row in rows:
        key = (row["日期"], row["单词"])
        current = deduped.get(key)
        if current is None or row["今日不认识次数"] > current["今日不认识次数"]:
            deduped[key] = row

    ordered = sorted(
        deduped.values(), key=lambda r: (r["日期"], -r["今日不认识次数"], r["单词"])
    )
    write_csv(DATA_DIR / "words.csv", list(ordered[0].keys()) if ordered else HEADER_WORDS, ordered)

    totals: dict[str, dict] = {}
    for row in ordered:
        word = row["单词"]
        entry = totals.setdefault(
            word,
            {
                "单词": word,
                "出现天数": 0,
                "自建累计次数": 0,
                "单日最高": 0,
                "首次出现": row["日期"],
                "最近出现": row["日期"],
            },
        )
        entry["出现天数"] += 1
        entry["自建累计次数"] += row["今日不认识次数"]
        entry["单日最高"] = max(entry["单日最高"], row["今日不认识次数"])
        entry["首次出现"] = min(entry["首次出现"], row["日期"])
        entry["最近出现"] = max(entry["最近出现"], row["日期"])

    total_rows = sorted(
        totals.values(), key=lambda e: (-e["自建累计次数"], -e["出现天数"], e["单词"])
    )
    write_csv(DATA_DIR / "word_totals.csv", HEADER_TOTALS, total_rows)


HEADER_WORDS = [
    "日期",
    "单词",
    "扇贝词条ID",
    "类型",
    "今日不认识次数",
    "扇贝累计次数(≥3)",
    "词书",
    "抓取时间",
]
HEADER_TOTALS = ["单词", "出现天数", "自建累计次数", "单日最高", "首次出现", "最近出现"]


def write_csv(path: Path, fieldnames: list[str], rows: list[dict]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_suffix(".csv.tmp")
    with temp.open("w", encoding="utf-8-sig", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=fieldnames)
        writer.writeheader()
        for row in rows:
            writer.writerow({key: row.get(key, "") for key in fieldnames})
    temp.replace(path)


def write_review(snapshot: dict, totals: list[dict]) -> None:
    progress = snapshot.get("progress") or {}
    review = progress.get("review") or {}
    new_words = progress.get("new") or {}
    seconds = progress.get("learning_seconds") or 0

    lines = [
        f"# {snapshot['date']} 错词清单",
        "",
        f"- 词书：{snapshot.get('book', '未知')}",
        f"- 今日进度：新词 {new_words.get('done', 0)}/{new_words.get('total', 0)}，"
        f"复习 {review.get('done', 0)}/{review.get('total', 0)}，"
        f"用时约 {round(seconds / 60)} 分钟",
        f"- 今日点过「不认识」：{len(snapshot.get('words', []))} 个词",
        "",
        "## 今天最该回看的词",
        "",
        "| 单词 | 今日不认识 | 扇贝累计(≥3) |",
        "|---|---:|---:|",
    ]
    for word in snapshot.get("words", []):
        cumulative = word.get("unknown_count")
        lines.append(
            f"| {word['word']} | {word.get('today_unknown_count') or 0} | "
            f"{'' if cumulative is None else cumulative} |"
        )

    if totals:
        lines += ["", "## 历史高频（自建统计）", "", "| 单词 | 累计次数 | 出现天数 |", "|---|---:|---:|"]
        for entry in totals[:20]:
            lines.append(f"| {entry['单词']} | {entry['自建累计次数']} | {entry['出现天数']} |")

    lines += ["", "完整数据在 data/words.csv 和 data/word_totals.csv。", ""]
    REVIEW_FILE.write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    # Windows 控制台默认是 GBK，统一按 UTF-8 输出，避免中文乱码
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, ValueError):
            pass

    try:
        payload = run_skill()
        fresh = normalize(payload)
        path = DATA_DIR / f"{fresh['date']}.json"
        if path.exists():
            existing = json.loads(path.read_text(encoding="utf-8"))
            fresh = merge(existing, fresh)
        save_snapshot(fresh)

        snapshots = load_all_snapshots()
        rebuild_tables(snapshots)

        totals = []
        totals_file = DATA_DIR / "word_totals.csv"
        if totals_file.exists():
            with totals_file.open("r", encoding="utf-8-sig", newline="") as fh:
                totals = list(csv.DictReader(fh))
            for entry in totals:
                entry["自建累计次数"] = int(entry["自建累计次数"])
                entry["出现天数"] = int(entry["出现天数"])
        write_review(fresh, totals)

        count = len(fresh.get("words", []))
        log(f"OK date={fresh['date']} words={count} book={fresh.get('book', '')}")
        print(f"已保存 {fresh['date']}：{count} 个错词，共 {len(snapshots)} 天记录。")
        print(f"数据：{DATA_DIR}")
        print(f"清单：{REVIEW_FILE}")
        return 0
    except Exception as exc:  # noqa: BLE001 - 定时任务里需要记录任何失败
        log(f"ERROR {type(exc).__name__}: {exc}")
        print(f"同步失败：{exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
