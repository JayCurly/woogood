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
        String(data?.zh ?? data?.topicZh ?? data?.topic_zh ?? data?.translation ?? ""),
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

const TOPIC_CATEGORIES = [
  "美食", "旅行", "童年回忆", "影视", "音乐", "游戏", "运动健身", "宠物动物",
  "校园日常", "人际关系", "科技数码", "网络文化", "购物消费", "城市生活",
  "天气与季节", "节日习俗", "文化差异", "语言与表达", "书籍阅读", "艺术设计",
  "摄影", "职业与未来", "脑洞假设", "生活习惯", "交通工具", "家居生活",
  "健康作息", "娱乐综艺", "手工DIY", "社会观察",
];

const TOPIC_STOP_WORDS = new Set([
  "the", "and", "with", "from", "that", "this", "have", "has", "had",
  "were", "was", "are", "for", "its", "their", "after", "over", "into",
  "about", "more", "than", "will", "would", "could", "should", "been",
  "being", "also", "but", "not", "you", "your", "they", "them", "his",
  "her", "she", "him", "who", "what", "when", "where", "which", "while",
  "one", "two", "three", "first", "last", "new", "year", "years", "day",
  "days", "week", "weeks", "month", "months", "today", "yesterday",
  "tomorrow", "said", "says", "say", "told", "like", "just", "some",
  "many", "most", "much", "very", "really", "still", "ever", "every",
  "yours", "youre", "whats", "thats", "theres", "think", "thought",
  "thing", "things", "something", "anything", "nothing", "someone",
  "anyone", "everyone", "make", "made", "take", "takes", "taking", "took",
  "come", "comes", "came", "goes", "going", "went", "gets", "getting",
  "got", "set", "sets", "plan", "plans", "planned", "planning", "may",
  "might", "must", "shall", "does", "did", "doing", "done", "near",
  "here", "there", "then", "now", "all", "any", "few", "several", "less",
  "least", "big", "large", "small", "high", "low", "long", "short", "good",
  "bad", "use", "used", "using", "try", "tried", "trying", "keep", "kept",
  "find", "found", "feel", "feels", "felt", "know", "knows", "knew",
  "want", "wants", "wanted",
]);

type TopicCandidate = { en: string; zh: string; category: string };
type TopicHistoryRow = { day: string; topic: string; category: string };

function topicTokens(text: string): Set<string> {
  const tokens = new Set<string>();
  for (const match of text.toLowerCase().matchAll(/[a-z]{3,}/g)) {
    if (!TOPIC_STOP_WORDS.has(match[0])) tokens.add(match[0]);
  }
  return tokens;
}

function topicsSimilar(a: string, b: string): boolean {
  const normalizedA = a.toLowerCase().replace(/[^a-z0-9\s]/g, " ").replace(/\s+/g, " ").trim();
  const normalizedB = b.toLowerCase().replace(/[^a-z0-9\s]/g, " ").replace(/\s+/g, " ").trim();
  if (!normalizedA || !normalizedB) return false;
  if (normalizedA === normalizedB) return true;
  const left = topicTokens(a);
  const right = topicTokens(b);
  if (left.size === 0 || right.size === 0) return false;
  let intersection = 0;
  for (const token of left) {
    if (right.has(token)) intersection++;
  }
  if (intersection === 0) return false;
  const minLen = Math.min(left.size, right.size);
  const union = left.size + right.size - intersection;
  if (intersection >= 2 && (intersection / minLen >= 0.5 || intersection / union >= 0.32)) {
    return true;
  }
  if (intersection >= 3 && intersection / minLen >= 0.4) return true;
  return intersection / union >= 0.45;
}

async function loadTopicHistory(admin: any): Promise<TopicHistoryRow[]> {
  const { data } = await admin
    .from("forum_daily_topics")
    .select("day, topic, category")
    .order("day", { ascending: false })
    .limit(40);
  return (Array.isArray(data) ? data : [])
    .map((row: any) => ({
      day: String(row?.day ?? ""),
      topic: cleanTopicText(String(row?.topic ?? "")),
      category: String(row?.category ?? "").trim(),
    }))
    .filter((row: TopicHistoryRow) => row.topic.length > 0);
}

function parseTopicCandidates(raw: string): TopicCandidate[] {
  let text = raw.trim();
  const fenced = /^```(?:json)?\s*([\s\S]*?)```$/i.exec(text);
  if (fenced) text = fenced[1].trim();
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  const candidates: TopicCandidate[] = [];
  const push = (item: any) => {
    if (!item || typeof item !== "object") return;
    const en = cleanTopicText(String(item.en ?? item.topic ?? item.question ?? ""));
    if (!en) return;
    candidates.push({
      en,
      zh: cleanTopicText(String(item.zh ?? item.topicZh ?? item.topic_zh ?? item.translation ?? "")),
      category: cleanTopicText(String(item.category ?? "")),
    });
  };
  if (start >= 0 && end > start) {
    try {
      const data = JSON.parse(text.slice(start, end + 1));
      if (Array.isArray(data?.candidates)) {
        for (const item of data.candidates) push(item);
      } else if (Array.isArray(data)) {
        for (const item of data) push(item);
      } else {
        push(data);
      }
    } catch (_) {
      // fall through
    }
  }
  if (candidates.length === 0) {
    const parsed = parseTopicContent(raw);
    if (parsed.topic) {
      candidates.push({ en: parsed.topic, zh: parsed.topicZh, category: "" });
    }
  }
  return candidates;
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
    const history = await loadTopicHistory(admin);
    const recentTopics = history.slice(0, 30).map((row) => row.topic);
    const recentCategories = Array.from(
      new Set(history.slice(0, 7).map((row) => row.category).filter(Boolean)),
    );
    const historyText = recentTopics.length > 0
      ? recentTopics.map((topic) => `- ${topic}`).join("\n")
      : "（暂无）";
    const categoryText = recentCategories.length > 0 ? recentCategories.join("、") : "（无）";
    const { data: secret, error: secretError } = await admin
      .from("app_secrets")
      .select("base_url, api_key, model")
      .eq("id", "ai")
      .maybeSingle();
    if (secretError || !secret?.api_key || !secret?.base_url || !secret?.model) {
      return reply({ error: "AI 服务还没有配置好。", code: "not_configured" }, 503);
    }
    const secretInfo = {
      base_url: String(secret.base_url),
      api_key: String(secret.api_key),
      model: String(secret.model),
    };
    const systemPrompt =
      "你是大学英语论坛的轻松话题编辑。请想 3 个适合大学生用英语随手聊的今日话题候选。\n" +
      "要求：\n" +
      "1. 三个候选必须属于三个不同类别，主题、场景、提问方式都要明显不同；不要与下面「最近话题」重复或换一种说法重复。\n" +
      "2. 语气像朋友之间找话题聊天，不要像考试题、作文题、面试题或励志标语；不要总围绕学习、考试、自律、时间管理。\n" +
      "3. 从以下类别里选（category 必须原样填写中文类别名）：" + TOPIC_CATEGORIES.join("、") + "。\n" +
      "4. 最近 7 天用过的类别尽量不要再选：" + categoryText + "。\n" +
      "5. en：具体、有画面感、容易回答的英文问句，8–18 个英文单词；zh：准确、自然、口语化的中文翻译。\n" +
      "6. 只输出 JSON：{\"candidates\":[{\"en\":\"...\",\"zh\":\"...\",\"category\":\"...\"},{\"en\":\"...\",\"zh\":\"...\",\"category\":\"...\"},{\"en\":\"...\",\"zh\":\"...\",\"category\":\"...\"}]}，不要代码块、编号或解释。";

    let chosen: TopicCandidate | null = null;
    for (let attempt = 0; attempt < 2 && chosen === null; attempt++) {
      const response = await fetch(chatUrl(secretInfo.base_url), {
        method: "POST",
        headers: {
          Authorization: `Bearer ${secretInfo.api_key}`,
          "Content-Type": "application/json",
          "x-opencode-session": crypto.randomUUID(),
          "User-Agent": "Wengu/1.0",
        },
        body: JSON.stringify({
          model: secretInfo.model,
          messages: [
            { role: "system", content: systemPrompt },
            {
              role: "user",
              content:
                `最近话题（禁止重复或改写其中的主题和场景）：\n${historyText}\n\n` +
                (attempt > 0 ? "上一次候选不够好或与历史重复，请换完全不同的方向，再给 3 个候选。" : "") +
                `请为 ${day} 生成 3 个不同类别的候选。`,
            },
          ],
          temperature: 0.95,
          max_tokens: 1400,
        }),
        signal: AbortSignal.timeout(45_000),
      });
      const text = await response.text();
      if (!response.ok) {
        console.error(`定时生成话题失败：${response.status} ${text.slice(0, 300)}`);
        continue;
      }
      let content = "";
      try {
        const parsed = JSON.parse(text);
        content = parsed?.choices?.[0]?.message?.content?.toString()?.trim() ?? "";
      } catch (_) {
        content = "";
      }
      if (!content) continue;
      const rawCandidates = parseTopicCandidates(content);
      if (rawCandidates.length === 0) continue;
      const sorted = rawCandidates
        .map((candidate, index) => ({ candidate, index }))
        .sort((a, b) => {
          const aRecent = a.candidate.category && recentCategories.includes(a.candidate.category) ? 1 : 0;
          const bRecent = b.candidate.category && recentCategories.includes(b.candidate.category) ? 1 : 0;
          return aRecent !== bRecent ? aRecent - bRecent : a.index - b.index;
        })
        .map((item) => item.candidate);
      const accepted: TopicCandidate[] = [];
      for (const candidate of sorted) {
        if (recentTopics.some((topic) => topicsSimilar(candidate.en, topic))) continue;
        if (
          accepted.some(
            (item) =>
              item.category === candidate.category ||
              topicsSimilar(item.en, candidate.en),
          )
        ) {
          continue;
        }
        accepted.push(candidate);
      }
      if (accepted.length === 0) continue;
      chosen = accepted[0];
      if (!chosen.zh) {
        chosen.zh = await translateTopic(secretInfo, chosen.en);
      }
    }
    if (!chosen) {
      return reply({ error: "话题生成失败", code: "empty" }, 502);
    }
    await admin.from("forum_daily_topics").upsert({
      day,
      topic: chosen.en,
      topic_zh: chosen.zh,
      category: chosen.category,
      updated_at: new Date().toISOString(),
    });
    return reply({
      ok: true,
      topic: chosen.en,
      topicZh: chosen.zh,
      category: chosen.category,
      cached: false,
      day,
    });
  } catch (error) {
    console.error(`定时话题任务失败：${error}`);
    return reply({ error: "定时话题任务超时或网络错误", code: "timeout" }, 504);
  }
});
