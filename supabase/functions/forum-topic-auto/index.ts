// 定时任务：每天北京时间 00:05 自动生成并发布当天回声话题。
// 由 Supabase Cron 调用；verify_jwt = false，只读取/写入当天话题，不涉及用户数据。

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

function chinaDay(): string {
  return new Date(Date.now() + 8 * 3600 * 1000).toISOString().slice(0, 10);
}

function chatUrl(baseUrl: string): string {
  let value = baseUrl.trim();
  while (value.endsWith("/")) value = value.slice(0, -1);
  if (value.endsWith("/chat/completions")) return value;
  if (value.endsWith("/v1")) return `${value}/chat/completions`;
  return `${value}/v1/chat/completions`;
}

function cleanTopicText(raw: string): string {
  return raw
    .replace(/^["“”'`\s]+|["“”'`\s]+$/g, "")
    .replace(/\s+/g, " ")
    .trim()
    .slice(0, 240);
}

function parseTopicContent(raw: string): { topic: string; topicZh: string } {
  let text = raw.trim();
  const fenced = /^```(?:json)?\s*([\s\S]*?)```$/i.exec(text);
  if (fenced) text = fenced[1].trim();
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  if (start >= 0 && end > start) {
    try {
      const data = JSON.parse(text.slice(start, end + 1));
      const topic = cleanTopicText(
        String(data?.en ?? data?.topic ?? data?.question ?? ""),
      );
      const topicZh = cleanTopicText(
        String(
          data?.zh ?? data?.topicZh ?? data?.topic_zh ?? data?.translation ?? "",
        ),
      );
      if (topic) return { topic, topicZh };
    } catch (_) {
      // fallback to line parsing
    }
  }
  const lines = text
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter((line) => line.length > 0);
  let topic = "";
  let topicZh = "";
  for (const line of lines) {
    const en = /^(?:en|english|英文)\s*[:：]\s*(.+)$/i.exec(line);
    if (en && !topic) {
      topic = cleanTopicText(en[1]);
      continue;
    }
    const zh = /^(?:zh|chinese|中文|翻译)\s*[:：]\s*(.+)$/i.exec(line);
    if (zh && !topicZh) {
      topicZh = cleanTopicText(zh[1]);
      continue;
    }
    if (!topic && /[A-Za-z]{3,}/.test(line) && !/[\u4e00-\u9fff]/.test(line)) {
      topic = cleanTopicText(line);
      continue;
    }
    if (!topicZh && /[\u4e00-\u9fff]/.test(line)) {
      topicZh = cleanTopicText(line);
    }
  }
  if (!topic) topic = cleanTopicText(text);
  return { topic, topicZh };
}

async function translateTopic(
  secret: { base_url: string; api_key: string; model: string },
  topic: string,
): Promise<string> {
  try {
    const response = await fetch(chatUrl(secret.base_url), {
      method: "POST",
      headers: {
        Authorization: `Bearer ${secret.api_key}`,
        "Content-Type": "application/json",
        "x-opencode-session": crypto.randomUUID(),
        "User-Agent": "Wengu/1.0",
      },
      body: JSON.stringify({
        model: secret.model,
        messages: [
          {
            role: "system",
            content:
              "你是英语讨论话题的中文翻译。把英文问句翻译成自然、口语化的中文，只输出中文译文，不要解释、引号、前缀或 emoji。",
          },
          { role: "user", content: topic },
        ],
        temperature: 0.3,
        max_tokens: 300,
      }),
      signal: AbortSignal.timeout(30_000),
    });
    if (!response.ok) return "";
    const text = await response.text();
    let content = "";
    try {
      const parsed = JSON.parse(text);
      content = parsed?.choices?.[0]?.message?.content?.toString() ?? "";
    } catch (_) {
      content = "";
    }
    const cleaned = cleanTopicText(
      content
        .replace(/^```[\s\S]*?\n|```$/g, "")
        .split(/\r?\n/)
        .map((line) => line.trim())
        .filter(Boolean)
        .join(" "),
    );
    return /[\u4e00-\u9fff]/.test(cleaned) ? cleaned : "";
  } catch (_) {
    return "";
  }
}

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function reply(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
  if (req.method !== "POST") return reply({ error: "只接受 POST" }, 405);

  const url = Deno.env.get("SUPABASE_URL")!;
  const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const admin = createClient(url, service);
  const day = chinaDay();
  try {
    const { data: cfg } = await admin
      .from("app_config")
      .select("forum_topic_auto")
      .eq("id", "main")
      .maybeSingle();
    if (cfg?.forum_topic_auto === false) {
      return reply({ ok: true, skipped: "auto_off", day });
    }
    const { data: existing } = await admin
      .from("forum_daily_topics")
      .select("topic")
      .eq("day", day)
      .maybeSingle();
    if (String(existing?.topic ?? "").trim()) {
      return reply({ ok: true, cached: true, day });
    }
    const { data: prev } = await admin
      .from("forum_daily_topics")
      .select("topic")
      .lt("day", day)
      .order("day", { ascending: false })
      .limit(1)
      .maybeSingle();
    const previous = String(prev?.topic ?? "").trim();
    const { data: secret, error: secretError } = await admin
      .from("app_secrets")
      .select("base_url, api_key, model")
      .eq("id", "ai")
      .maybeSingle();
    if (secretError || !secret?.api_key || !secret?.base_url || !secret?.model) {
      return reply({ error: "AI 服务还没有配置好。", code: "not_configured" }, 503);
    }
    const response = await fetch(chatUrl(secret.base_url), {
      method: "POST",
      headers: {
        Authorization: `Bearer ${secret.api_key}`,
        "Content-Type": "application/json",
        "x-opencode-session": crypto.randomUUID(),
        "User-Agent": "Wengu/1.0",
      },
      body: JSON.stringify({
        model: secret.model,
        messages: [
          {
            role: "system",
            content:
              "你是大学英语论坛的轻松话题编辑。请想一个适合大学生用英语随手聊的今日话题：\n" +
              "- 语气像朋友之间找话题聊天，不要像考试题、作文题、面试题或励志标语；\n" +
              "- 不要总围绕学习、考试、自律、时间管理；从日常生活、脑洞假设、美食旅行、影视音乐、科技娱乐、文化差异、人际关系、童年回忆、轻松吐槽里随机选一个方向；\n" +
              "- 只输出 JSON：{\"en\":\"英文问句\",\"zh\":\"中文翻译\"}，不要代码块、编号或解释；\n" +
              "- en：1 个具体、有画面感、容易回答的英文问句，8–18 个英文单词；回答可以只是一两句；\n" +
              "- zh：准确、自然、口语化的中文翻译，不要解释。",
          },
          {
            role: "user",
            content: previous
              ? `请为 ${day} 换一个新话题，轻松一点，不要和上一个重复：${previous}`
              : `请为 ${day} 想一个轻松、有趣、不学生气的英文话题。`,
          },
        ],
        temperature: 0.9,
        max_tokens: 800,
      }),
      signal: AbortSignal.timeout(45_000),
    });
    const text = await response.text();
    if (!response.ok) {
      console.error(`定时生成话题失败：${response.status} ${text.slice(0, 300)}`);
      return reply({ error: "话题生成失败", code: "upstream" }, 502);
    }
    let content = "";
    try {
      const parsed = JSON.parse(text);
      content = parsed?.choices?.[0]?.message?.content?.toString()?.trim() ?? "";
    } catch (_) {
      content = "";
    }
    if (!content) return reply({ error: "话题为空", code: "empty" }, 502);
    const parsedTopic = parseTopicContent(content);
    if (!parsedTopic.topic) {
      return reply({ error: "话题为空", code: "empty" }, 502);
    }
    const topicZh = parsedTopic.topicZh ||
      (await translateTopic(
        {
          base_url: String(secret.base_url),
          api_key: String(secret.api_key),
          model: String(secret.model),
        },
        parsedTopic.topic,
      ));
    await admin.from("forum_daily_topics").upsert({
      day,
      topic: parsedTopic.topic,
      topic_zh: topicZh,
      updated_at: new Date().toISOString(),
    });
    return reply({
      ok: true,
      topic: parsedTopic.topic,
      topicZh,
      cached: false,
      day,
    });
  } catch (error) {
    console.error(`定时话题任务失败：${error}`);
    return reply({ error: "定时话题任务超时或网络错误", code: "timeout" }, 504);
  }
});
