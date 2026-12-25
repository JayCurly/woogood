// 免费生成 + 积分制。
//
// 会员（登录用户）每天的免费积分由这里统一发放和扣减：
//   - 当天第一次调用发基础积分（默认 20，可在 app_config 调整）
//   - 使用满 15 分钟再加活跃奖励（默认 10，可在 app_config 调整）
//   - 阅读 / 写作每次 5 分，补词按词 1 分
//   - 所有用户当天合计最多消耗全局上限（默认 300，可在 app_config 调整；发布者不计入）
// 发布者账号不扣分也不计入全局用量。
//
// 真正调用 AI 用的是发布者存在 app_secrets 里的配置，
// 普通用户拿不到 Key，只能通过这个函数间接使用。

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const OWNER_UID = "f20685c9-5155-4342-800f-627dee8ce1dc";
const DAILY_BASE = 20;
const DAILY_ACTIVE = 10;
const ACTIVE_SECONDS = 15 * 60;
const GLOBAL_DAILY_CAP = 300;
const FEEDBACK_BONUS = 5;
const BATTERY_CAP = 30;
const FIRST_POST_BONUS = 10;
const INTERACTION_BONUS = 5;
const INTERACTION_DAILY_LIMIT = 3;

type CreditConfig = {
  dailyBase: number;
  activeBonus: number;
  globalCap: number;
  feedbackBonus: number;
  batteryCap: number;
  firstPostBonus: number;
  interactionBonus: number;
  interactionDailyLimit: number;
};

async function loadCreditConfig(admin: any): Promise<CreditConfig> {
  try {
    const { data } = await admin
      .from("app_config")
      .select(
        "daily_base, active_bonus, global_cap, feedback_bonus, battery_cap, first_post_bonus, interaction_bonus, interaction_daily_limit",
      )
      .eq("id", "main")
      .maybeSingle();
    const num = (v: unknown, fallback: number) => {
      const n = Number(v);
      return Number.isFinite(n) && n >= 0 ? Math.floor(n) : fallback;
    };
    return {
      dailyBase: num(data?.daily_base, DAILY_BASE),
      activeBonus: num(data?.active_bonus, DAILY_ACTIVE),
      globalCap: num(data?.global_cap, GLOBAL_DAILY_CAP),
      feedbackBonus: num(data?.feedback_bonus, FEEDBACK_BONUS),
      batteryCap: num(data?.battery_cap, BATTERY_CAP),
      firstPostBonus: num(data?.first_post_bonus, FIRST_POST_BONUS),
      interactionBonus: num(data?.interaction_bonus, INTERACTION_BONUS),
      interactionDailyLimit: num(
        data?.interaction_daily_limit,
        INTERACTION_DAILY_LIMIT,
      ),
    };
  } catch (_) {
    return {
      dailyBase: DAILY_BASE,
      activeBonus: DAILY_ACTIVE,
      globalCap: GLOBAL_DAILY_CAP,
      feedbackBonus: FEEDBACK_BONUS,
      batteryCap: BATTERY_CAP,
      firstPostBonus: FIRST_POST_BONUS,
      interactionBonus: INTERACTION_BONUS,
      interactionDailyLimit: INTERACTION_DAILY_LIMIT,
    };
  }
}
type TopicResult = {
  topic?: string;
  topicZh?: string;
  error?: string;
  code?: string;
  status?: number;
};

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
      // 模型偶尔不按 JSON 输出，继续按行解析。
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

async function translateForumTopic(admin: any, topic: string): Promise<string> {
  const { data: secret, error: secretError } = await admin
    .from("app_secrets")
    .select("base_url, api_key, model")
    .eq("id", "ai")
    .maybeSingle();
  if (secretError || !secret?.api_key || !secret?.base_url || !secret?.model) {
    return "";
  }
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 30_000);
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
      signal: controller.signal,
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
    content = content.replace(/^```[\s\S]*?\n|```$/g, "");
    const cleaned = cleanTopicText(
      content.split(/\r?\n/).map((line) => line.trim()).filter(Boolean).join(" "),
    );
    return /[\u4e00-\u9fff]/.test(cleaned) ? cleaned : "";
  } catch (_) {
    return "";
  } finally {
    clearTimeout(timer);
  }
}

const TOPIC_CATEGORIES = [
  "美食",
  "旅行",
  "童年回忆",
  "影视",
  "音乐",
  "游戏",
  "运动健身",
  "宠物动物",
  "校园日常",
  "人际关系",
  "科技数码",
  "网络文化",
  "购物消费",
  "城市生活",
  "天气与季节",
  "节日习俗",
  "文化差异",
  "语言与表达",
  "书籍阅读",
  "艺术设计",
  "摄影",
  "职业与未来",
  "脑洞假设",
  "生活习惯",
  "交通工具",
  "家居生活",
  "健康作息",
  "娱乐综艺",
  "手工DIY",
  "社会观察",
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
  "your", "yours", "youre", "whats", "thats", "theres", "about", "would",
  "could", "should", "think", "thought", "thing", "things", "something",
  "anything", "nothing", "someone", "anyone", "everyone", "make", "made",
  "take", "takes", "taking", "took", "come", "comes", "came", "goes",
  "going", "went", "gets", "getting", "got", "set", "sets", "plan",
  "plans", "planned", "planning", "may", "might", "must", "shall", "does",
  "did", "doing", "done", "near", "here", "there", "then", "now", "all",
  "any", "few", "several", "less", "least", "big", "large", "small",
  "high", "low", "long", "short", "good", "bad", "use", "used", "using",
  "try", "tried", "trying", "keep", "kept", "find", "found", "feel",
  "feels", "felt", "know", "knows", "knew", "want", "wants", "wanted",
]);

type TopicCandidate = { en: string; zh: string; category: string };
type TopicHistoryRow = { day: string; topic: string; category: string };

function topicTokens(text: string): Set<string> {
  const tokens = new Set<string>();
  const lower = text.toLowerCase();
  for (const match of lower.matchAll(/[a-z]{3,}/g)) {
    const word = match[0];
    if (!TOPIC_STOP_WORDS.has(word)) tokens.add(word);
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
  if (
    intersection >= 2 &&
    (intersection / minLen >= 0.5 || intersection / union >= 0.32)
  ) {
    return true;
  }
  if (intersection >= 3 && intersection / minLen >= 0.4) return true;
  return intersection / union >= 0.45;
}

async function loadTopicHistory(
  admin: any,
  limit = 40,
): Promise<TopicHistoryRow[]> {
  const { data } = await admin
    .from("forum_daily_topics")
    .select("day, topic, category")
    .order("day", { ascending: false })
    .limit(limit);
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
    const en = cleanTopicText(
      String(item.en ?? item.topic ?? item.question ?? ""),
    );
    if (!en) return;
    candidates.push({
      en,
      zh: cleanTopicText(
        String(item.zh ?? item.topicZh ?? item.topic_zh ?? item.translation ?? ""),
      ),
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
      // fall through to line parsing
    }
  }
  if (candidates.length === 0) {
    const parsed = parseTopicContent(raw);
    if (parsed.topic) {
      candidates.push({
        en: parsed.topic,
        zh: parsed.topicZh,
        category: "",
      });
    }
  }
  return candidates;
}

async function generateForumTopicCandidates(
  admin: any,
  day: string,
  history: TopicHistoryRow[],
  excludeTopics: string[] = [],
): Promise<{ candidates?: TopicCandidate[]; error?: string; code?: string; status?: number }> {
  const { data: secret, error: secretError } = await admin
    .from("app_secrets")
    .select("base_url, api_key, model")
    .eq("id", "ai")
    .maybeSingle();
  if (secretError || !secret?.api_key || !secret?.base_url || !secret?.model) {
    return {
      error: "AI 服务还没有配置好，稍后再试。",
      code: "not_configured",
      status: 503,
    };
  }
  const recentRows = history.slice(0, 30);
  const recentTopics = [
    ...recentRows.map((row) => row.topic),
    ...excludeTopics.map((topic) => cleanTopicText(topic)).filter(Boolean),
  ].filter((topic, index, list) => list.indexOf(topic) === index);
  const recentCategories = Array.from(
    new Set(history.slice(0, 7).map((row) => row.category).filter(Boolean)),
  );
  const historyText = recentTopics.length > 0
    ? recentTopics.map((topic) => `- ${topic}`).join("\n")
    : "（暂无）";
  const recentCategoryText = recentCategories.length > 0
    ? recentCategories.join("、")
    : "（无）";
  const systemPrompt =
    "你是大学英语论坛的轻松话题编辑。请想 3 个适合大学生用英语随手聊的今日话题候选。\n" +
    "要求：\n" +
    "1. 三个候选必须属于三个不同类别，主题、场景、提问方式都要明显不同；不要与下面「最近话题」重复或换一种说法重复。\n" +
    "2. 语气像朋友之间找话题聊天，不要像考试题、作文题、面试题或励志标语；不要总围绕学习、考试、自律、时间管理。\n" +
    "3. 从以下类别里选（category 必须原样填写中文类别名）：" +
    TOPIC_CATEGORIES.join("、") + "。\n" +
    "4. 最近 7 天用过的类别尽量不要再选：" + recentCategoryText + "。\n" +
    "5. en：具体、有画面感、容易回答的英文问句，8–18 个英文单词；zh：准确、自然、口语化的中文翻译。\n" +
    "6. 只输出 JSON：{\"candidates\":[{\"en\":\"...\",\"zh\":\"...\",\"category\":\"...\"},{\"en\":\"...\",\"zh\":\"...\",\"category\":\"...\"},{\"en\":\"...\",\"zh\":\"...\",\"category\":\"...\"}]}，不要代码块、编号或解释。";

  let lastError: { error: string; code: string; status: number } | null = null;
  for (let attempt = 0; attempt < 2; attempt++) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 45_000);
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
        signal: controller.signal,
      });
      const text = await response.text();
      if (!response.ok) {
        console.error(`今日话题上游返回 ${response.status}: ${text.slice(0, 500)}`);
        lastError = {
          error: `今日话题生成失败（${response.status}），稍后再试？`,
          code: "upstream",
          status: 502,
        };
        continue;
      }
      let content = "";
      try {
        const parsed = JSON.parse(text);
        content = parsed?.choices?.[0]?.message?.content?.toString()?.trim() ?? "";
      } catch (_) {
        content = "";
      }
      if (!content) {
        lastError = { error: "这次没生成出话题，稍后再试？", code: "empty", status: 502 };
        continue;
      }
      const rawCandidates = parseTopicCandidates(content);
      if (rawCandidates.length === 0) {
        lastError = { error: "这次没生成出话题，稍后再试？", code: "empty", status: 502 };
        continue;
      }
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
        if (!candidate.en) continue;
        if (recentTopics.some((topic) => topicsSimilar(candidate.en, topic))) {
          continue;
        }
        if (
          accepted.some(
            (chosen) =>
              chosen.category === candidate.category ||
              topicsSimilar(chosen.en, candidate.en),
          )
        ) {
          continue;
        }
        accepted.push(candidate);
      }
      if (accepted.length === 0) {
        lastError = { error: "这次没生成出足够新的候选，再试一次？", code: "empty", status: 502 };
        continue;
      }
      for (const candidate of accepted) {
        if (!candidate.zh) {
          candidate.zh = await translateForumTopic(admin, candidate.en);
        }
      }
      return { candidates: accepted };
    } catch (_) {
      lastError = { error: "今日话题生成超时，稍后再试？", code: "timeout", status: 504 };
    } finally {
      clearTimeout(timer);
    }
  }
  return lastError ?? {
    error: "这次没生成出话题，稍后再试？",
    code: "empty",
    status: 502,
  };
}

const COST: Record<string, number> = {
  reading: 5,
  writing: 5,
  translate: 2,
  enrich: 1,
  reading_questions: 0,
};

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

/** 以北京时间（UTC+8）划分“今天”，避免凌晨 0-8 点跨天错位。 */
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

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
  if (req.method !== "POST") return reply({ error: "只接受 POST" }, 405);

  const url = Deno.env.get("SUPABASE_URL")!;
  const anon = Deno.env.get("SUPABASE_ANON_KEY")!;
  const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

  const authHeader = req.headers.get("Authorization") ?? "";
  const userClient = createClient(url, anon, {
    global: { headers: { Authorization: authHeader } },
  });
  const { data: userData, error: userError } = await userClient.auth.getUser();
  const user = userData?.user;
  if (userError || !user) {
    return reply({ error: "免费积分需要先登录账号。", code: "unauthorized" }, 401);
  }

  const admin = createClient(url, service);
  const day = chinaDay();

  let body: Record<string, unknown> = {};
  try {
    body = await req.json();
  } catch (_) {
    // 允许空 body，按 generate 处理
  }
  const action = String(body.action ?? "generate");
  const isPublisher = user.id === OWNER_UID;
  const creditConfig = await loadCreditConfig(admin);
  const maxCredits = creditConfig.batteryCap;
  const cfgFields = {
    dailyBase: creditConfig.dailyBase,
    activeBonus: creditConfig.activeBonus,
    globalCap: creditConfig.globalCap,
    feedbackBonus: creditConfig.feedbackBonus,
    batteryCap: creditConfig.batteryCap,
    firstPostBonus: creditConfig.firstPostBonus,
    interactionBonus: creditConfig.interactionBonus,
    interactionDailyLimit: creditConfig.interactionDailyLimit,
  };

  async function ensureDay() {
    const { data } = await admin
      .from("free_credits")
      .select("*")
      .eq("user_id", user!.id)
      .eq("day", day)
      .maybeSingle();
    let row = data;
    const cap = Math.max(0, creditConfig.batteryCap);
    if (!row) {
      const base = Math.min(Math.max(0, creditConfig.dailyBase), cap);
      await admin.from("free_credits").upsert(
        {
          user_id: user!.id,
          day,
          granted: base,
          used: 0,
          active_seconds: 0,
          active_granted: false,
          bonus: 0,
          opened: true,
          base_granted: base,
          active_amount: 0,
        },
        { onConflict: "user_id,day", ignoreDuplicates: true },
      );
      const { data: created } = await admin
        .from("free_credits")
        .select("*")
        .eq("user_id", user!.id)
        .eq("day", day)
        .maybeSingle();
      row = created;
    }
    if (row) {
      const num = (v: unknown) => {
        const n = Number(v);
        return Number.isFinite(n) ? Math.floor(n) : 0;
      };
      let base = num(row.base_granted);
      let activeAmount = num(row.active_amount);
      let bonus = num(row.bonus);
      const used = num(row.used);
      const activeGranted = row.active_granted === true;
      let opened = row.opened !== false;

      // 兼容迁移前的旧数据：保证 granted = base + active + bonus。
      if (base + activeAmount + bonus !== num(row.granted)) {
        if (base === 0 && activeAmount === 0 && bonus === 0) {
          base = num(row.granted);
        } else if (base === 0) {
          base = Math.max(num(row.granted) - bonus - activeAmount, 0);
        } else {
          bonus = Math.max(num(row.granted) - base - activeAmount, 0);
        }
      }

      const targetBase =
        cap <= 0 ? 0 : Math.min(Math.max(0, creditConfig.dailyBase), cap);
      const targetActive = activeGranted
        ? cap <= 0
          ? 0
          : Math.min(
              Math.max(0, creditConfig.activeBonus),
              Math.max(cap - targetBase, 0),
            )
        : 0;

      // 发布者调整配置或调低容量时，已用的不追回，余额不超过容量。
      if (base > targetBase) base = targetBase;
      if (activeAmount > targetActive) activeAmount = targetActive;
      let balance = base + activeAmount + bonus - used;
      if (balance > cap) {
        let excess = balance - cap;
        const cutBonus = Math.min(bonus, excess);
        bonus -= cutBonus;
        excess -= cutBonus;
        const cutActive = Math.min(activeAmount, excess);
        activeAmount -= cutActive;
        excess -= cutActive;
        const cutBase = Math.min(base, excess);
        base -= cutBase;
      }

      let room = Math.max(
        cap - Math.max(base + activeAmount + bonus - used, 0),
        0,
      );
      if (targetBase > base) {
        const add = Math.min(targetBase - base, room);
        base += add;
        room -= add;
      }
      if (targetActive > activeAmount) {
        const add = Math.min(targetActive - activeAmount, room);
        activeAmount += add;
        room -= add;
      }
      const granted = base + activeAmount + bonus;
      const update: Record<string, unknown> = {};
      if (!opened) update.opened = true;
      if (base !== num(row.base_granted)) update.base_granted = base;
      if (activeAmount !== num(row.active_amount)) {
        update.active_amount = activeAmount;
      }
      if (bonus !== num(row.bonus)) update.bonus = bonus;
      if (granted !== num(row.granted)) update.granted = granted;
      if (Object.keys(update).length > 0) {
        update.updated_at = new Date().toISOString();
        await admin
          .from("free_credits")
          .update(update)
          .eq("user_id", user!.id)
          .eq("day", day);
        row = { ...row, ...update };
      }
    }
    return row;
  }

  if (action === "status") {
    const row = await ensureDay();
    if (isPublisher) {
      return reply({ credits: -1, granted: -1, used: 0, unlimited: true, max: maxCredits, ...cfgFields });
    }
    const rowGranted = Number(row?.granted) || 0;
    const rowUsed = Number(row?.used) || 0;
    return reply({
      credits: Math.max(Math.min(rowGranted - rowUsed, maxCredits), 0),
      granted: rowGranted,
      used: rowUsed,
      activeGranted: row?.active_granted ?? false,
      max: maxCredits,
      ...cfgFields,
    });
  }

  if (action === "active_count") {
    if (!isPublisher) {
      return reply({ error: "只有发布者可以查看活跃账号。" }, 403);
    }
    const { count, error } = await admin
      .from("free_credits")
      .select("user_id", { count: "exact", head: true })
      .eq("day", day)
      .eq("opened", true);
    if (error) return reply({ error: error.message, code: "internal" }, 500);
    return reply({ count: Number(count) || 0, day });
  }

  if (action === "active") {
    const seconds = Math.max(0, Math.min(Number(body.seconds ?? 0) || 0, 86400));
    const row = await ensureDay();
    if (isPublisher || !row) {
      return reply({ credits: -1, granted: -1, used: 0, unlimited: true, max: maxCredits, ...cfgFields });
    }
    const { data: credits, error } = await admin.rpc("free_credits_active", {
      p_user: user.id,
      p_day: day,
      p_seconds: seconds,
      p_bonus: creditConfig.activeBonus,
      p_threshold: ACTIVE_SECONDS,
    });
    if (error) return reply({ error: error.message }, 500);
    const { data: updated } = await admin
      .from("free_credits")
      .select("granted, used")
      .eq("user_id", user.id)
      .eq("day", day)
      .maybeSingle();
    const updatedGranted = Number(updated?.granted ?? row.granted) || 0;
    const updatedUsed = Number(updated?.used ?? row.used) || 0;
    return reply({
      credits: Math.max(
        Math.min(Number(credits) || updatedGranted - updatedUsed, maxCredits),
        0,
      ),
      granted: updatedGranted,
      used: updatedUsed,
      activeGranted: true,
      max: maxCredits,
      ...cfgFields,
    });
  }

  if (action === "feedback") {
    const categoryRaw = String(body.category ?? "other");
    const category = ["bug", "suggestion", "other"].includes(categoryRaw)
      ? categoryRaw
      : "other";
    const content = String(body.content ?? "").trim();
    if (content.length < 5) {
      return reply({ error: "反馈内容太短了，多写两句吧。", code: "bad_request" }, 400);
    }
    if (content.length > 2000) {
      return reply({ error: "反馈内容太长了，控制在 2000 字以内。", code: "bad_request" }, 400);
    }
    const platform = String(body.platform ?? "").slice(0, 40);
    const appVersion = String(body.appVersion ?? "").slice(0, 40);
    const email = String(user.email ?? "");
    const id = crypto.randomUUID();
    const { error: insertError } = await admin.from("user_feedback").insert({
      id,
      user_id: user.id,
      email,
      category,
      content,
      platform,
      app_version: appVersion,
      day,
      rewarded: 0,
    });
    if (insertError) {
      console.error(`写入反馈失败：${insertError.message}`);
      return reply({ error: "反馈没发出去，稍后再试？", code: "internal" }, 500);
    }

    let rewarded = 0;
    let alreadyRewardedToday = false;
    const bonus = Math.max(
      0,
      Math.min(Number(creditConfig.feedbackBonus) || 0, 100),
    );
    if (!isPublisher && bonus > 0) {
      const { count, error: countError } = await admin
        .from("user_feedback")
        .select("id", { count: "exact", head: true })
        .eq("user_id", user.id)
        .eq("day", day)
        .gt("rewarded", 0);
      if (countError) {
        console.error(`查询反馈奖励失败：${countError.message}`);
      } else if ((count ?? 0) > 0) {
        alreadyRewardedToday = true;
      } else {
        const row = await ensureDay();
        if (row) {
          const { data: added, error: rewardError } = await admin.rpc(
            "free_credits_reward",
            {
              p_user: user.id,
              p_day: day,
              p_amount: bonus,
            },
          );
          if (rewardError) {
            console.error(`发放反馈奖励失败：${rewardError.message}`);
          } else {
            // free_credits_reward 返回实际充入电池的分数（电池满时可能为 0），
            // 但反馈每天只奖励一次，所以无论是否溢出都标记这次奖励已处理。
            rewarded = Math.max(Number(added) || 0, 0);
            await admin
              .from("user_feedback")
              .update({ rewarded: bonus })
              .eq("id", id);
          }
        }
      }
    }
    return reply({ ok: true, rewarded, alreadyRewardedToday });
  }

  if (action === "forum_translate") {
    const targetType = String(body.targetType ?? "");
    const id = String(body.id ?? "").trim();
    if ((targetType !== "post" && targetType !== "comment") || !id) {
      return reply({ error: "参数不正确。", code: "bad_request" }, 400);
    }
    const table = targetType === "post" ? "forum_posts" : "forum_comments";
    const { data: row, error: rowError } = await admin
      .from(table)
      .select("id, body, translation")
      .eq("id", id)
      .maybeSingle();
    if (rowError || !row) return reply({ error: "这条内容不存在了。" }, 404);
    const existing = String(row.translation ?? "").trim();
    if (existing) return reply({ translation: existing, cached: true });

    const translateCost = COST.translate ?? 2;
    let charged = 0;
    if (!isPublisher) {
      const dayRow = await ensureDay();
      if (!dayRow) {
        return reply({ error: "积分记录初始化失败，稍后重试？", code: "internal" }, 500);
      }
      const { data: balance, error: consumeError } = await admin.rpc(
        "free_credits_consume",
        {
          p_user: user.id,
          p_day: day,
          p_cost: translateCost,
          p_cap: creditConfig.globalCap,
        },
      );
      if (consumeError) {
        return reply({ error: consumeError.message, code: "internal" }, 500);
      }
      const value = Number(balance);
      if (value === -1) {
        return reply({
          error: "今天的免费积分已经被大家用完了，明天再来，或在设置里填自己的 AI Key。",
          code: "daily_cap",
        });
      }
      if (value === -2) {
        return reply({
          error:
            maxCredits <= 0
              ? "免费积分暂时暂停发放，可以在设置里填写自己的 AI Key。"
              : "今天的免费积分用完了（翻译每次 2 分，每天 0 点恢复）。",
          code: "credits_exhausted",
        });
      }
      charged = translateCost;
    }

    const { data: secret, error: secretError } = await admin
      .from("app_secrets")
      .select("base_url, api_key, model")
      .eq("id", "ai")
      .maybeSingle();
    if (secretError || !secret?.api_key || !secret?.base_url || !secret?.model) {
      if (charged > 0) {
        await admin.rpc("free_credits_refund", {
          p_user: user.id,
          p_day: day,
          p_cost: charged,
        });
      }
      return reply({ error: "翻译服务还没有配置好，请稍后再试。", code: "not_configured" }, 503);
    }
    const target = String(body.target ?? "zh") === "en" ? "en" : "zh";
    const targetName = target === "en" ? "英文" : "中文";
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 60_000);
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
              content: `你是翻译助手。把用户发来的内容翻译成自然流畅的${targetName}，只输出译文，不要解释，保留原意和语气。`,
            },
            { role: "user", content: String(row.body ?? "") },
          ],
          temperature: 0.2,
          max_tokens: 1500,
        }),
        signal: controller.signal,
      });
      const text = await response.text();
      if (!response.ok) {
        if (charged > 0) {
          await admin.rpc("free_credits_refund", {
            p_user: user.id,
            p_day: day,
            p_cost: charged,
          });
        }
        console.error(`论坛翻译上游返回 ${response.status}: ${text.slice(0, 500)}`);
        return reply({
          error: `翻译服务暂时不可用（${response.status}），稍后再试？`,
          code: "upstream",
        });
      }
      let content = "";
      try {
        const parsed = JSON.parse(text);
        content = parsed?.choices?.[0]?.message?.content?.toString()?.trim() ?? "";
      } catch (_) {
        content = "";
      }
      if (!content) {
        if (charged > 0) {
          await admin.rpc("free_credits_refund", {
            p_user: user.id,
            p_day: day,
            p_cost: charged,
          });
        }
        return reply({ error: "这次没翻译出来，再试一次？", code: "empty" });
      }
      await admin.from(table).update({ translation: content }).eq("id", id);
      return reply({ translation: content, cached: false });
    } catch (_) {
      if (charged > 0) {
        await admin.rpc("free_credits_refund", {
          p_user: user.id,
          p_day: day,
          p_cost: charged,
        });
      }
      return reply({ error: "翻译超时或网络断了一下，再试一次？", code: "timeout" });
    } finally {
      clearTimeout(timer);
    }
  }

  if (action === "forum_review") {
    const postId = String(body.postId ?? "").trim();
    if (!postId) {
      return reply({ error: "参数不正确。", code: "bad_request" }, 400);
    }
    const { data: postRow, error: postError } = await admin
      .from("forum_posts")
      .select("id, user_id, title, body, topic_text")
      .eq("id", postId)
      .maybeSingle();
    if (postError || !postRow) return reply({ error: "帖子不存在了。" }, 404);
    if (String(postRow.user_id) !== user.id) {
      return reply({ error: "只能查看自己帖子的写作建议。" }, 403);
    }
    const { data: cachedRow } = await admin
      .from("forum_feedback")
      .select("feedback")
      .eq("post_id", postId)
      .maybeSingle();
    const cached = String(cachedRow?.feedback ?? "").trim();
    if (cached) return reply({ feedback: cached, cached: true });

    let charged = 0;
    if (!isPublisher) {
      const dayRow = await ensureDay();
      if (!dayRow) {
        return reply({ error: "积分记录初始化失败，稍后重试？", code: "internal" }, 500);
      }
      const { data: balance, error: consumeError } = await admin.rpc(
        "free_credits_consume",
        {
          p_user: user.id,
          p_day: day,
          p_cost: 2,
          p_cap: creditConfig.globalCap,
        },
      );
      if (consumeError) {
        return reply({ error: consumeError.message, code: "internal" }, 500);
      }
      const value = Number(balance);
      if (value === -1) {
        return reply({
          error: "今天的免费积分已经被大家用完了，明天再来，或在设置里填自己的 AI Key。",
          code: "daily_cap",
        });
      }
      if (value === -2) {
        return reply({
          error:
            maxCredits <= 0
              ? "免费积分暂时暂停发放，可以在设置里填写自己的 AI Key。"
              : "今天的免费积分用完了（AI 修改建议每次 2 分，每天 0 点恢复）。",
          code: "credits_exhausted",
        });
      }
      charged = 2;
    }

    const { data: secret, error: secretError } = await admin
      .from("app_secrets")
      .select("base_url, api_key, model")
      .eq("id", "ai")
      .maybeSingle();
    if (secretError || !secret?.api_key || !secret?.base_url || !secret?.model) {
      if (charged > 0) {
        await admin.rpc("free_credits_refund", {
          p_user: user.id,
          p_day: day,
          p_cost: charged,
        });
      }
      return reply({ error: "AI 写作建议还没有配置好，请稍后再试。", code: "not_configured" }, 503);
    }
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 120_000);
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
                "你是英语写作老师。请检查这篇论坛帖子（通常是英文）的语法、拼写、标点、用词和表达是否自然，用中文给出简短、具体的改进建议。\n" +
                "按以下四部分输出纯文本，不要 markdown 代码块：\n" +
                "1. 语法/拼写错误：逐条写「原句 → 修改」，没有就写「没有明显错误」；\n" +
                "2. 用词与表达：指出不自然或可以更地道的词句；\n" +
                "3. 更好的写法：给出 1–2 个自然、地道的改写版本或关键句优化；\n" +
                "4. 总评：一句话鼓励。\n" +
                "如果帖子较长，不要逐句分析或重写全文，只挑最值得修改的 3–6 处，保持以上四部分格式，整体回答尽量精炼（约 600 字以内）。\n" +
                "如果帖子带有「今日话题」标签，请先判断内容是否扣题，并在建议中提醒如何更贴合该话题，不要忽略话题标签。\n" +
                "如果原帖是中文，就建议如何用自然英文表达。不要翻译全文，不要寒暄。",
            },
            {
              role: "user",
              content:
                (String(postRow.topic_text ?? "").trim()
                  ? `今日话题：${String(postRow.topic_text).trim()}\n\n`
                  : "") +
                `标题：${String(postRow.title ?? "")}\n\n正文：\n${String(postRow.body ?? "")}`,
            },
          ],
          temperature: 0.3,
          max_tokens: 3000,
        }),
        signal: controller.signal,
      });
      const text = await response.text();
      if (!response.ok) {
        if (charged > 0) {
          await admin.rpc("free_credits_refund", {
            p_user: user.id,
            p_day: day,
            p_cost: charged,
          });
        }
        console.error(`论坛写作建议上游返回 ${response.status}: ${text.slice(0, 500)}`);
        return reply({
          error: `AI 写作建议暂时不可用（${response.status}），稍后再试？`,
          code: "upstream",
        });
      }
      let content = "";
      try {
        const parsed = JSON.parse(text);
        content = parsed?.choices?.[0]?.message?.content?.toString()?.trim() ?? "";
      } catch (_) {
        content = "";
      }
      if (!content) {
        if (charged > 0) {
          await admin.rpc("free_credits_refund", {
            p_user: user.id,
            p_day: day,
            p_cost: charged,
          });
        }
        return reply({ error: "这次没生成出建议，再试一次？", code: "empty" });
      }
      await admin.from("forum_feedback").upsert({
        post_id: postId,
        user_id: user.id,
        feedback: content,
        created_at: new Date().toISOString(),
      });
      return reply({ feedback: content, cached: false });
    } catch (_) {
      if (charged > 0) {
        await admin.rpc("free_credits_refund", {
          p_user: user.id,
          p_day: day,
          p_cost: charged,
        });
      }
      return reply({ error: "AI 写作建议超时或网络断了一下，再试一次？", code: "timeout" });
    } finally {
      clearTimeout(timer);
    }
  }

  if (action === "publisher_usage") {
    if (!isPublisher) {
      return reply({ error: "只有发布者可以查看 AI 用量。" }, 403);
    }
    const startDate = new Date(`${day}T00:00:00Z`);
    startDate.setUTCDate(startDate.getUTCDate() - 6);
    const startDay = startDate.toISOString().slice(0, 10);
    const { data: rows, error: usageError } = await admin
      .from("free_credits")
      .select("day, user_id, granted, used")
      .gte("day", startDay)
      .lte("day", day);
    if (usageError) {
      return reply({ error: usageError.message, code: "internal" }, 500);
    }
    const byDay = new Map<string, { used: number; granted: number; users: number }>();
    let usedToday = 0;
    let grantedToday = 0;
    let activeToday = 0;
    for (const row of Array.isArray(rows) ? rows : []) {
      const rowDay = String(row?.day ?? "");
      const used = Math.max(0, Number(row?.used) || 0);
      const granted = Math.max(0, Number(row?.granted) || 0);
      const entry = byDay.get(rowDay) ?? { used: 0, granted: 0, users: 0 };
      entry.used += used;
      entry.granted += granted;
      entry.users += 1;
      byDay.set(rowDay, entry);
      if (rowDay === day) {
        usedToday += used;
        grantedToday += granted;
        activeToday += 1;
      }
    }
    const days = Array.from(byDay.entries())
      .sort((a, b) => a[0].localeCompare(b[0]))
      .map(([date, value]) => ({ day: date, ...value }));
    return reply({
      day,
      usedToday,
      grantedToday,
      activeToday,
      globalCap: creditConfig.globalCap,
      remainingCap: Math.max(creditConfig.globalCap - usedToday, 0),
      days,
    });
  }

  if (action === "forum_revise") {
    const postId = String(body.postId ?? "").trim();
    if (!postId) {
      return reply({ error: "参数不正确。", code: "bad_request" }, 400);
    }
    const { data: postRow, error: postError } = await admin
      .from("forum_posts")
      .select("id, user_id, title, body, topic_text")
      .eq("id", postId)
      .maybeSingle();
    if (postError || !postRow) return reply({ error: "帖子不存在了。" }, 404);
    if (String(postRow.user_id) !== user.id) {
      return reply({ error: "只能修改自己帖子的内容。" }, 403);
    }
    const { data: feedbackRow, error: feedbackError } = await admin
      .from("forum_feedback")
      .select("feedback")
      .eq("post_id", postId)
      .maybeSingle();
    if (feedbackError) {
      return reply({ error: "读取写作建议失败，稍后再试？", code: "internal" }, 500);
    }
    const feedback = String(feedbackRow?.feedback ?? "").trim();
    if (!feedback) {
      return reply({
        error: "先生成 AI 写作建议，再按建议生成修改稿。",
        code: "no_feedback",
      }, 400);
    }

    let charged = 0;
    if (!isPublisher) {
      const dayRow = await ensureDay();
      if (!dayRow) {
        return reply({ error: "积分记录初始化失败，稍后重试？", code: "internal" }, 500);
      }
      const { data: balance, error: consumeError } = await admin.rpc(
        "free_credits_consume",
        {
          p_user: user.id,
          p_day: day,
          p_cost: 2,
          p_cap: creditConfig.globalCap,
        },
      );
      if (consumeError) {
        return reply({ error: consumeError.message, code: "internal" }, 500);
      }
      const value = Number(balance);
      if (value === -1) {
        return reply({
          error: "今天的免费积分已经被大家用完了，明天再来，或在设置里填自己的 AI Key。",
          code: "daily_cap",
        });
      }
      if (value === -2) {
        return reply({
          error:
            maxCredits <= 0
              ? "免费积分暂时暂停发放，可以在设置里填写自己的 AI Key。"
              : "今天的免费积分用完了（AI 修改稿每次 2 分，每天 0 点恢复）。",
          code: "credits_exhausted",
        });
      }
      charged = 2;
    }

    const refund = async () => {
      if (charged > 0) {
        await admin.rpc("free_credits_refund", {
          p_user: user.id,
          p_day: day,
          p_cost: charged,
        });
      }
    };

    const { data: secret, error: secretError } = await admin
      .from("app_secrets")
      .select("base_url, api_key, model")
      .eq("id", "ai")
      .maybeSingle();
    if (secretError || !secret?.api_key || !secret?.base_url || !secret?.model) {
      await refund();
      return reply({
        error: "AI 修改稿还没有配置好，请稍后再试。",
        code: "not_configured",
      }, 503);
    }
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 120_000);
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
                "你是英语写作老师。请根据原帖和已有的 AI 写作建议，替作者改出一版可以直接发布的修改稿。\n" +
                "要求：\n" +
                "1. 严格保留原帖的观点、事实、语气、人称和段落大意，不凭空增加新内容，不改变立场；\n" +
                "2. 只修正语法、拼写、标点、用词和不自然表达，让英文更自然；如果原帖是中文，改写成自然英文；\n" +
                "3. 如果帖子带「今日话题」标签，修改稿要更贴合该话题；\n" +
                "4. 标题不超过 60 字，正文不超过 3000 字，保留自然分段；\n" +
                "5. 只输出 JSON：{\"title\":\"修改后的标题\",\"body\":\"修改后的正文\"}，不要 markdown 代码块或解释。",
            },
            {
              role: "user",
              content:
                (String(postRow.topic_text ?? "").trim()
                  ? `今日话题：${String(postRow.topic_text).trim()}\n\n`
                  : "") +
                `原帖标题：${String(postRow.title ?? "")}\n\n` +
                `原帖正文：\n${String(postRow.body ?? "")}\n\n` +
                `AI 写作建议：\n${feedback}`,
            },
          ],
          temperature: 0.2,
          max_tokens: 3000,
        }),
        signal: controller.signal,
      });
      const text = await response.text();
      if (!response.ok) {
        await refund();
        console.error(`论坛修改稿上游返回 ${response.status}: ${text.slice(0, 500)}`);
        return reply({
          error: `AI 修改稿暂时不可用（${response.status}），稍后再试？`,
          code: "upstream",
        });
      }
      let content = "";
      try {
        const parsed = JSON.parse(text);
        content = parsed?.choices?.[0]?.message?.content?.toString()?.trim() ?? "";
      } catch (_) {
        content = "";
      }
      if (!content) {
        await refund();
        return reply({ error: "这次没生成出修改稿，再试一次？", code: "empty" });
      }
      let revisedTitle = "";
      let revisedBody = "";
      try {
        let jsonText = content.trim();
        const fenced = /^```(?:json)?\s*([\s\S]*?)```$/i.exec(jsonText);
        if (fenced) jsonText = fenced[1].trim();
        const start = jsonText.indexOf("{");
        const end = jsonText.lastIndexOf("}");
        if (start >= 0 && end > start) {
          const parsedRevision = JSON.parse(jsonText.slice(start, end + 1));
          revisedTitle = String(parsedRevision?.title ?? "").trim();
          revisedBody = String(parsedRevision?.body ?? "").trim();
        }
      } catch (_) {
        revisedTitle = "";
        revisedBody = "";
      }
      if (!revisedTitle || !revisedBody) {
        await refund();
        return reply({ error: "修改稿格式没生成好，再试一次？", code: "bad_output" });
      }
      if (revisedTitle.length > 60) {
        revisedTitle = revisedTitle.slice(0, 60).trim();
      }
      if (revisedBody.length > 3000) {
        revisedBody = revisedBody.slice(0, 3000).trim();
      }
      if (!revisedTitle || !revisedBody) {
        await refund();
        return reply({ error: "修改稿没生成完整，再试一次？", code: "bad_output" });
      }
      return reply({ title: revisedTitle, body: revisedBody });
    } catch (_) {
      await refund();
      return reply({ error: "AI 修改稿超时或网络断了一下，再试一次？", code: "timeout" });
    } finally {
      clearTimeout(timer);
    }
  }

  if (action === "forum_daily_topic") {
    const { data: topicRow } = await admin
      .from("forum_daily_topics")
      .select("topic, topic_zh")
      .eq("day", day)
      .maybeSingle();
    const existing = String(topicRow?.topic ?? "").trim();
    if (existing) {
      let topicZh = String(topicRow?.topic_zh ?? "").trim();
      if (!topicZh) {
        topicZh = await translateForumTopic(admin, existing);
        if (topicZh) {
          await admin
            .from("forum_daily_topics")
            .update({ topic_zh: topicZh, updated_at: new Date().toISOString() })
            .eq("day", day);
        }
      }
      return reply({ topic: existing, topicZh, cached: true, day });
    }

    const { data: cfgRow } = await admin
      .from("app_config")
      .select("forum_topic_auto")
      .eq("id", "main")
      .maybeSingle();
    if (cfgRow?.forum_topic_auto === false) {
      return reply({ topic: "", topicZh: "", cached: true, day });
    }
    const history = await loadTopicHistory(admin);
    const result = await generateForumTopicCandidates(admin, day, history);
    if (!result.candidates || result.candidates.length === 0) {
      return reply(
        { error: result.error, code: result.code },
        result.status ?? 500,
      );
    }
    const chosen = result.candidates[0];
    await admin.from("forum_daily_topics").upsert({
      day,
      topic: chosen.en,
      topic_zh: chosen.zh ?? "",
      category: chosen.category ?? "",
      updated_at: new Date().toISOString(),
    });
    return reply({
      topic: chosen.en,
      topicZh: chosen.zh ?? "",
      category: chosen.category ?? "",
      cached: false,
      day,
    });
  }

  if (action === "forum_topic_generate") {
    if (!isPublisher) {
      return reply({ error: "只有发布者可以生成话题。" }, 403);
    }
    const targetDay = String(body.day ?? day).trim();
    if (!/^\d{4}-\d{2}-\d{2}$/.test(targetDay)) {
      return reply({ error: "日期格式不正确。", code: "bad_request" }, 400);
    }
    const excludeTopics = Array.isArray(body.excludeTopics)
      ? body.excludeTopics.map((item: unknown) => String(item ?? ""))
      : [];
    const history = await loadTopicHistory(admin);
    const result = await generateForumTopicCandidates(
      admin,
      targetDay,
      history,
      excludeTopics,
    );
    if (!result.candidates || result.candidates.length === 0) {
      return reply(
        { error: result.error, code: result.code },
        result.status ?? 500,
      );
    }
    if (body.candidatesOnly === true) {
      return reply({
        candidates: result.candidates,
        day: targetDay,
      });
    }
    // 兼容旧版 App：自动选第一个候选并保存。
    const chosen = result.candidates[0];
    await admin.from("forum_daily_topics").upsert({
      day: targetDay,
      topic: chosen.en,
      topic_zh: chosen.zh ?? "",
      category: chosen.category ?? "",
      updated_at: new Date().toISOString(),
    });
    return reply({
      topic: chosen.en,
      topicZh: chosen.zh ?? "",
      category: chosen.category ?? "",
      day: targetDay,
    });
  }

  if (action === "forum_topic_translate") {
    if (!isPublisher) {
      return reply({ error: "只有发布者可以翻译话题。" }, 403);
    }
    const targetDay = String(body.day ?? day).trim();
    const { data: currentRow } = await admin
      .from("forum_daily_topics")
      .select("topic")
      .eq("day", targetDay)
      .maybeSingle();
    const topic = String(body.topic ?? currentRow?.topic ?? "").trim();
    if (!topic) {
      return reply({ error: "话题不能为空。", code: "bad_request" }, 400);
    }
    const topicZh = await translateForumTopic(admin, topic);
    if (!topicZh) {
      return reply({ error: "翻译失败，稍后再试？", code: "upstream" }, 502);
    }
    if (/^\d{4}-\d{2}-\d{2}$/.test(targetDay)) {
      await admin.from("forum_daily_topics").upsert({
        day: targetDay,
        topic,
        topic_zh: topicZh,
        updated_at: new Date().toISOString(),
      });
    }
    return reply({ ok: true, day: targetDay, topic, topicZh });
  }

  // 以下是生成。先确认余额，生成成功才真正扣分，失败退回。
  const kind = String(body.kind ?? "");
  const units = Math.max(1, Math.min(Number(body.units ?? 1) || 1, 20));
  const cost = (COST[kind] ?? 1) * (kind === "enrich" ? units : 1);
  const deferCharge = body.deferCharge === true;

  if (action === "charge") {
    if (isPublisher) return reply({ credits: -1, unlimited: true, max: maxCredits, ...cfgFields });
    const row = await ensureDay();
    if (!row) {
      return reply({ error: "积分记录初始化失败，稍后重试？", code: "internal" });
    }
    const { data: balance, error } = await admin.rpc("free_credits_consume", {
      p_user: user.id,
      p_day: day,
      p_cost: cost,
      p_cap: creditConfig.globalCap,
    });
    if (error) return reply({ error: error.message, code: "internal" });
    const value = Number(balance);
    if (value === -1) {
      return reply({
        error: "今天的免费积分已经被大家用完了，明天再来，或在设置里填自己的 AI Key。",
        code: "daily_cap",
        credits: 0,
        max: maxCredits,
        ...cfgFields,
      });
    }
    if (value === -2) {
      return reply({
        error:
          maxCredits <= 0
            ? "免费积分暂时暂停发放，可以在设置里填写自己的 AI Key。"
            : "今天的免费积分用完了（阅读/写作 5 分，补词 1 分/词，每天 0 点恢复）。",
        code: "credits_exhausted",
        credits: Math.max((row.granted ?? 0) - (row.used ?? 0), 0),
        max: maxCredits,
        ...cfgFields,
      });
    }
    return reply({ credits: Math.max(value, 0), max: maxCredits, ...cfgFields });
  }

  const systemPrompt = String(body.systemPrompt ?? "");
  const userPrompt = String(body.userPrompt ?? "");
  if (!systemPrompt || !userPrompt) {
    return reply({ error: "生成内容为空。", code: "bad_request" }, 400);
  }

  let charged = 0;
  if (!isPublisher && !deferCharge) {
    const row = await ensureDay();
    if (!row) return reply({ error: "积分记录初始化失败，请稍后重试。", code: "internal" }, 500);
    const { data: balance, error } = await admin.rpc("free_credits_consume", {
      p_user: user.id,
      p_day: day,
      p_cost: cost,
      p_cap: creditConfig.globalCap,
    });
    if (error) return reply({ error: error.message, code: "internal" }, 500);
    const value = Number(balance);
    if (value === -1) {
      return reply({
        error: "今天的免费积分已经被大家用完了，明天再来，或在设置里填自己的 AI Key。",
        code: "daily_cap",
        credits: 0,
        max: maxCredits,
        ...cfgFields,
      });
    }
    if (value === -2) {
      return reply({
        error:
          maxCredits <= 0
            ? "免费积分暂时暂停发放，可以在设置里填写自己的 AI Key。"
            : "今天的免费积分用完了（阅读/写作 5 分，补词 1 分/词，每天 0 点恢复）。",
        code: "credits_exhausted",
        credits: Math.max((row.granted ?? 0) - (row.used ?? 0), 0),
        max: maxCredits,
        ...cfgFields,
      });
    }
    charged = cost;
  }

  async function refund() {
    if (charged <= 0) return;
    await admin.rpc("free_credits_refund", {
      p_user: user!.id,
      p_day: day,
      p_cost: charged,
    });
    charged = 0;
  }

  const { data: secret, error: secretError } = await admin
    .from("app_secrets")
    .select("base_url, api_key, model")
    .eq("id", "ai")
    .maybeSingle();
  if (secretError || !secret?.api_key || !secret?.base_url || !secret?.model) {
    await refund();
    return reply({
      error: "免费生成还没有配置好，请稍后再试，或用自己的 AI Key。",
      code: "not_configured",
    }, 503);
  }

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 150_000);
  try {
    const response = await fetch(chatUrl(secret.base_url), {
      method: "POST",
      headers: {
        Authorization: `Bearer ${secret.api_key}`,
        "Content-Type": "application/json",
        // OpenCode Go 通道要求这个头，缺失会直接返回 400。
        "x-opencode-session": crypto.randomUUID(),
        "User-Agent": "Wengu/1.0",
      },
      body: JSON.stringify({
        model: secret.model,
        messages: [
          { role: "system", content: systemPrompt },
          { role: "user", content: userPrompt },
        ],
        temperature: 0.7,
        max_tokens: 8000,
      }),
      signal: controller.signal,
    });
    const text = await response.text();
    if (!response.ok) {
      await refund();
      // 把上游的真实原因留在函数日志里，前端只显示人话。
      console.error(
        `上游 AI 返回 ${response.status}: ${text.slice(0, 800)}`,
      );
      return reply({
        error: `AI 服务暂时不可用（${response.status}），稍后再试？`,
        code: "upstream",
      });
    }
    let content = "";
    try {
      const parsed = JSON.parse(text);
      content = parsed?.choices?.[0]?.message?.content?.toString() ?? "";
    } catch (_) {
      content = "";
    }
    if (!content.trim()) {
      await refund();
      console.error(`上游返回空内容: ${text.slice(0, 400)}`);
      return reply({ error: "这次没生成出内容，再试一次？", code: "empty" });
    }

    let credits = -1;
    if (!isPublisher) {
      const { data: row } = await admin
        .from("free_credits")
        .select("granted, used")
        .eq("user_id", user.id)
        .eq("day", day)
        .maybeSingle();
      credits = Math.max((row?.granted ?? 0) - (row?.used ?? 0), 0);
    }
    return reply({ content, credits, unlimited: isPublisher, max: maxCredits, ...cfgFields });
  } catch (_) {
    await refund();
    return reply({
      error: "生成超时或网络断了一下，再试一次？",
      code: "timeout",
    });
  } finally {
    clearTimeout(timer);
  }
});
