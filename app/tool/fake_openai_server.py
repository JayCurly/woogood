#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""本地假的 OpenAI 兼容接口，用于验证客户端生成链路。

只监听 127.0.0.1，返回固定结构的写作素材。不联网、不使用任何 Key。
"""

from __future__ import annotations

import json
from http.server import BaseHTTPRequestHandler, HTTPServer

ESSAY = " ".join(
    [
        "Online learning has become a common part of university life, and its effect on self-discipline deserves attention.",
        "Students who plan their week in advance tend to keep up with lectures, while those who rely on deadlines often fall behind.",
        "A structured timetable turns a vague intention into a concrete task, which makes procrastination harder to justify.",
        "Teachers can help by breaking a long course into weekly checkpoints, so that progress is visible before the final examination.",
        "In the long run, the habit of monitoring one's own progress matters more than any single platform or application.",
        "Therefore, self-discipline is not a personality trait but a skill that can be trained through clear goals and regular review.",
    ]
    * 3
)

PAYLOAD = {
    "topic": "线上学习对自律的影响",
    "promptCn": "Write an essay of about 160-200 words on the effect of online learning on self-discipline. Your essay should include: 1) the current situation; 2) the reasons; 3) your suggestion.",
    "essay": ESSAY,
    "phrases": [
        {"en": "play a decisive role in X", "zh": "在……中起决定作用", "note": "用于分析原因时点出关键因素"},
        {"en": "turn a vague intention into a concrete task", "zh": "把模糊的打算变成具体任务", "note": "适合写建议段的开头"},
        {"en": "keep up with", "zh": "跟上", "note": "描述学习进度，比 follow 更自然"},
        {"en": "in the long run", "zh": "从长远看", "note": "用于结尾总结，体现思辨"},
        {"en": "a double-edged sword", "zh": "双刃剑", "note": "用于利弊分析，注意后接具体说明"},
    ],
    "tips": [
        "开头用一句话点明观点，避免大段描述背景。",
        "原因段建议用两到三个具体场景支撑，不要只写空泛道理。",
        "结尾给出可执行的建议，比单纯呼吁更得分。",
    ],
}


class Handler(BaseHTTPRequestHandler):
    def do_POST(self) -> None:  # noqa: N802
        length = int(self.headers.get("Content-Length", 0))
        raw = self.rfile.read(length) if length else b"{}"
        try:
            body = json.loads(raw or b"{}")
        except ValueError:
            body = {}

        print(
            "request path=%s model=%s headers=%s"
            % (self.path, body.get("model"), sorted(self.headers.keys())),
            flush=True,
        )

        content = json.dumps(PAYLOAD, ensure_ascii=False)
        response = {
            "id": "chatcmpl-local",
            "object": "chat.completion",
            "choices": [
                {
                    "index": 0,
                    "message": {"role": "assistant", "content": content},
                    "finish_reason": "stop",
                }
            ],
        }
        data = json.dumps(response, ensure_ascii=False).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args) -> None:  # 静默标准日志
        return


if __name__ == "__main__":
    server = HTTPServer(("127.0.0.1", 8765), Handler)
    print("fake openai listening on http://127.0.0.1:8765", flush=True)
    server.serve_forever()
