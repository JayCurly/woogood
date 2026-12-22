// 服务端自动抓取并发布每日外刊。
// 发布者：手动发布今天 / 明天、补全、重新生成；
// pg_cron：每 3 分钟调用一次 cron，读取 app_config.external_auto_time（北京时间），
// 到了设定时间且当天篇目未齐时自动补全；每次最多在时间预算内生成若干篇。

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const OWNER_UID = "f20685c9-5155-4342-800f-627dee8ce1dc";
const MIN_MATERIAL_CHARS = 1000;
const TRANSLATION_MARKER = "\n\n[[ZH]]";
const TIME_BUDGET_MS = 105_000;

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-cron-token",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function reply(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function chinaNow() {
  const shifted = new Date(Date.now() + 8 * 3600 * 1000);
  const iso = shifted.toISOString();
  return { day: iso.slice(0, 10), hhmm: iso.slice(11, 16) };
}

function chinaDayPlus(days: number): string {
  const shifted = new Date(Date.now() + 8 * 3600 * 1000 + days * 86400 * 1000);
  return shifted.toISOString().slice(0, 10);
}

function shiftDay(day: string, delta: number): string {
  const parsed = new Date(`${day}T00:00:00Z`);
  if (Number.isNaN(parsed.getTime())) return day;
  parsed.setUTCDate(parsed.getUTCDate() + delta);
  return parsed.toISOString().slice(0, 10);
}

function chatUrl(baseUrl: string): string {
  let value = baseUrl.trim();
  while (value.endsWith("/")) value = value.slice(0, -1);
  if (value.endsWith("/chat/completions")) return value;
  if (value.endsWith("/v1")) return `${value}/chat/completions`;
  return `${value}/v1/chat/completions`;
}

const STOP_WORDS = new Set([
  "the", "and", "with", "from", "that", "this", "have", "has", "had",
  "were", "was", "are", "for", "its", "their", "after", "over", "into",
  "about", "more", "than", "will", "would", "could", "should", "been",
  "being", "also", "but", "not", "you", "your", "they", "them", "his",
  "her", "she", "him", "who", "what", "when", "where", "which", "while",
  "one", "two", "three", "four", "five", "first", "last", "new", "year",
  "years", "day", "days", "week", "weeks", "month", "months", "today",
  "yesterday", "tomorrow", "said", "says", "say", "told", "according",
  "report", "reports", "reported", "breaking", "latest", "live", "update",
  "updates", "news", "video", "watch", "read", "million", "billion",
  "thousand", "percent", "government", "country", "countries", "world",
  "global", "amid", "ahead", "against", "between", "during", "under",
  "before", "through", "across", "around", "without", "within", "since",
  "until", "onto", "upon", "off", "out", "own", "same", "such", "both",
  "each", "other", "others", "some", "many", "most", "much", "very",
  "just", "like", "make", "made", "take", "takes", "taking", "took",
  "comes", "come", "came", "goes", "going", "went", "gets", "getting",
  "got", "set", "sets", "tells", "plan", "plans", "planned", "planning",
  "may", "might", "must", "shall", "does", "did", "doing", "done", "near",
  "here", "there", "then", "now", "still", "already", "however", "though",
  "although", "because", "why", "how", "all", "any", "few", "several",
  "less", "least", "big", "large", "small", "high", "low", "long", "short",
  "good", "bad",
]);

const REPETITION_STOP_WORDS = new Set([
  "that", "this", "with", "from", "have", "been", "were", "will", "would",
  "could", "should", "their", "there", "they", "said", "says", "also",
  "into", "over", "after", "before", "about", "more", "than", "when",
  "where", "which", "while", "what", "your", "you", "its", "his", "her",
  "them", "then", "only",
]);

function canonicalNewsUrl(raw: string): string {
  const value = raw.trim();
  if (!value) return "";
  try {
    const parsed = new URL(value);
    parsed.hash = "";
    const kept: Array<[string, string]> = [];
    for (const [key, val] of parsed.searchParams.entries()) {
      const lower = key.toLowerCase();
      if (
        lower.startsWith("utm_") ||
        lower.startsWith("at_") ||
        lower.startsWith("mc_") ||
        lower.startsWith("ns_") ||
        lower === "ocid" ||
        lower === "fbclid" ||
        lower === "gclid" ||
        lower === "ref" ||
        lower === "cmp" ||
        lower === "smid" ||
        lower === "partner"
      ) {
        continue;
      }
      kept.push([lower, val]);
    }
    kept.sort((a, b) => a[0].localeCompare(b[0]));
    parsed.search = "";
    for (const [key, val] of kept) parsed.searchParams.append(key, val);
    let pathname = parsed.pathname;
    if (pathname.length > 1) pathname = pathname.replace(/\/+$/, "");
    const port = parsed.port ? `:${parsed.port}` : "";
    const query = parsed.searchParams.toString();
    return `${parsed.protocol}//${parsed.hostname.toLowerCase()}${port}${pathname}${query ? `?${query}` : ""}`;
  } catch (_) {
    return value.toLowerCase();
  }
}

function newsTitleTokens(text: string, max = 32): string[] {
  const tokens: string[] = [];
  const seen = new Set<string>();
  const add = (word: string) => {
    if (tokens.length >= max) return;
    if (STOP_WORDS.has(word) || seen.has(word)) return;
    seen.add(word);
    tokens.push(word);
  };
  for (const match of text.toLowerCase().matchAll(/[a-z]{3,}/g)) add(match[0]);
  for (const match of text.matchAll(/\b[A-Z]{2,6}\b/g)) add(match[0].toLowerCase());
  return tokens;
}

function newsFingerprint(title: string, content: string, max = 160): string {
  const tokens: string[] = [];
  const seen = new Set<string>();
  const add = (word: string) => {
    if (tokens.length >= max) return;
    if (STOP_WORDS.has(word) || seen.has(word)) return;
    seen.add(word);
    tokens.push(word);
  };
  const text = `${title} ${content}`;
  for (const match of text.toLowerCase().matchAll(/[a-z]{3,}/g)) add(match[0]);
  for (const match of text.matchAll(/\b[A-Z]{2,6}\b/g)) add(match[0].toLowerCase());
  return tokens.join(" ");
}

function fingerprintTokens(fingerprint: string): Set<string> {
  return new Set(
    fingerprint.toLowerCase().split(/\s+/).filter((word) => word.length > 0),
  );
}

function jaccard(a: Set<string>, b: Set<string>): number {
  if (a.size === 0 || b.size === 0) return 0;
  let intersection = 0;
  for (const token of a) {
    if (b.has(token)) intersection++;
  }
  const union = a.size + b.size - intersection;
  return union <= 0 ? 0 : intersection / union;
}

function titleSimilar(a: string, b: string): boolean {
  const left = new Set(newsTitleTokens(a));
  const right = new Set(newsTitleTokens(b));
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

function materialsSimilar(
  titleA: string,
  fingerprintA: string,
  titleB: string,
  fingerprintB: string,
  threshold = 0.24,
): boolean {
  if (titleSimilar(titleA, titleB)) return true;
  return jaccard(fingerprintTokens(fingerprintA), fingerprintTokens(fingerprintB)) >= threshold;
}

function splitParagraphs(body: string): string[] {
  const byBlank = body
    .split(/\n\s*\n/)
    .map((part) => part.trim())
    .filter((part) => part.length > 0);
  if (byBlank.length > 1) return byBlank;
  return body
    .split(/\n+/)
    .map((part) => part.trim())
    .filter((part) => part.length > 0);
}

function wordCount(text: string): number {
  return (text.match(/[A-Za-z][A-Za-z'-]*/g) ?? []).length;
}

function parseJsonObject(raw: string): Record<string, any> {
  let text = raw.trim();
  if (text.startsWith("```")) {
    text = text.replace(/^```[a-zA-Z]*\s*/, "");
    const fence = text.lastIndexOf("```");
    if (fence >= 0) text = text.slice(0, fence);
  }
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  if (start < 0 || end <= start) throw new Error("模型没有返回 JSON");
  const parsed = JSON.parse(text.slice(start, end + 1));
  if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
    throw new Error("模型返回的 JSON 结构不正确");
  }
  return parsed as Record<string, any>;
}

function repetitionIssues(body: string): string[] {
  const sentences: string[] = [];
  const matches = [...body.matchAll(/[.!?]+(?=\s|$)/g)];
  let start = 0;
  for (const match of matches) {
    const end = (match.index ?? 0) + match[0].length;
    const sentence = body.slice(start, end).trim();
    if (sentence) sentences.push(sentence);
    start = end;
  }
  const tail = body.slice(start).trim();
  if (tail) sentences.push(tail);
  const contentWords = (text: string) => {
    const set = new Set<string>();
    for (const match of text.toLowerCase().matchAll(/[a-z]{4,}/g)) {
      if (!REPETITION_STOP_WORDS.has(match[0])) set.add(match[0]);
    }
    return set;
  };
  const issues: string[] = [];
  for (let i = 0; i < sentences.length; i++) {
    const current = contentWords(sentences[i]);
    if (current.size < 6) continue;
    for (let j = 0; j < i; j++) {
      const previous = contentWords(sentences[j]);
      if (previous.size < 6) continue;
      let overlap = 0;
      for (const word of current) if (previous.has(word)) overlap++;
      const smaller = Math.min(current.size, previous.size);
      if (smaller > 0 && overlap / smaller >= 0.8) {
        issues.push(`第 ${i + 1} 句和第 ${j + 1} 句说法重复，删掉其中一句或换成新信息`);
        break;
      }
    }
  }
  return issues;
}

type NewsCandidate = {
  slot: string;
  topic: string;
  sourceName: string;
  title: string;
  url: string;
  publishedAt: string | null;
  content: string;
  tag: string;
};

type NewsPool = {
  headline: NewsCandidate | null;
  domestic: NewsCandidate[];
  news: NewsCandidate[];
  features: NewsCandidate[];
};

type RecentArticle = {
  id: string;
  day: string;
  title: string;
  summary: string;
  sourceName: string;
  url: string;
  sourceTitle: string;
  fingerprint: string;
  tag: string;
  kind: string;
  sortOrder: number;
};

type DailyDraft = {
  id: string;
  day: string;
  kind: string;
  title: string;
  summary: string;
  body: string;
  word_count: number;
  source: string;
  sort_order: number;
  tag: string;
  vocab: string;
  source_url: string;
  source_title: string;
  source_fingerprint: string;
};

function normalizeCandidate(item: any, slot: string): NewsCandidate | null {
  if (!item || typeof item !== "object") return null;
  const title = String(item.title ?? "").trim();
  const url = String(item.url ?? "").trim();
  if (!title || !url) return null;
  return {
    slot,
    topic: String(item.topic ?? "国际"),
    sourceName: String(item.sourceName ?? "News").trim() || "News",
    title,
    url,
    publishedAt: item.publishedAt ? String(item.publishedAt) : null,
    content: String(item.content ?? ""),
    tag: String(item.tag ?? (slot === "feature" ? "FEATURE" : "NEWS")),
  };
}

function hasEnoughMaterial(candidate: NewsCandidate): boolean {
  return candidate.slot === "feature" || candidate.content.trim().length >= MIN_MATERIAL_CHARS;
}

function sourceLabelName(source: string): string {
  return (source.split(" · ")[0] ?? source).trim();
}

function sourceUrlFromSource(source: string): string {
  const parts = source.split(" · ");
  for (let i = parts.length - 1; i >= 0; i--) {
    const value = parts[i].trim();
    if (value.startsWith("http")) return canonicalNewsUrl(value);
  }
  return "";
}

function recentFromRow(row: any): RecentArticle {
  const source = String(row?.source ?? "");
  const sourceUrlRaw = String(row?.source_url ?? "").trim();
  return {
    id: String(row?.id ?? ""),
    day: String(row?.day ?? ""),
    title: String(row?.title ?? ""),
    summary: String(row?.summary ?? ""),
    sourceName: sourceLabelName(source),
    url: sourceUrlRaw ? canonicalNewsUrl(sourceUrlRaw) : sourceUrlFromSource(source),
    sourceTitle: String(row?.source_title ?? "").trim(),
    fingerprint: String(row?.source_fingerprint ?? "").trim(),
    tag: String(row?.tag ?? ""),
    kind: String(row?.kind ?? ""),
    sortOrder: Number(row?.sort_order ?? 0) || 0,
  };
}

async function loadRecentArticles(admin: any, today: string): Promise<RecentArticle[]> {
  const start = shiftDay(today, -13);
  const { data } = await admin
    .from("daily_posts")
    .select("id, day, kind, title, summary, source, tag, sort_order, source_url, source_title, source_fingerprint")
    .gte("day", start)
    .order("day", { ascending: false })
    .limit(300);
  return (Array.isArray(data) ? data : []).map(recentFromRow);
}

function candidateSimilarToRecent(candidate: NewsCandidate, recent: RecentArticle[]): boolean {
  const candidateUrl = canonicalNewsUrl(candidate.url);
  const candidateFp = newsFingerprint(candidate.title, candidate.content);
  for (const article of recent) {
    if (article.url && candidateUrl === article.url) return true;
    if (article.fingerprint) {
      if (
        materialsSimilar(
          candidate.title,
          candidateFp,
          article.sourceTitle.trim() || article.title,
          article.fingerprint,
        )
      ) {
        return true;
      }
    } else if (article.sourceTitle) {
      if (titleSimilar(candidate.title, article.sourceTitle)) return true;
    } else {
      if (titleSimilar(candidate.title, article.title)) return true;
      const legacyFp = newsFingerprint(article.title, article.summary);
      if (
        jaccard(
          fingerprintTokens(candidateFp),
          fingerprintTokens(legacyFp),
        ) >= 0.28
      ) {
        return true;
      }
    }
  }
  return false;
}

function candidateSimilarToCandidate(a: NewsCandidate, b: NewsCandidate): boolean {
  return materialsSimilar(
    a.title,
    newsFingerprint(a.title, a.content),
    b.title,
    newsFingerprint(b.title, b.content),
  );
}

function rotatingNewsSources(day: string): string[] {
  const sources = ["The Guardian", "DW", "NPR", "France 24", "ScienceDaily", "Al Jazeera"];
  const parsed = Date.parse(`${day}T00:00:00Z`);
  const offset = Number.isNaN(parsed)
    ? new Date().getUTCDate() % sources.length
    : Math.abs(Math.floor((parsed - Date.parse("2026-01-01T00:00:00Z")) / 86400000)) % sources.length;
  return [...sources.slice(offset), ...sources.slice(0, offset)];
}

function pickNewsQueue(pool: NewsPool, count: number, recent: RecentArticle[], day: string): NewsCandidate[] {
  if (count <= 0) return [];
  const result: NewsCandidate[] = [];
  const usedUrls = new Set(recent.map((a) => a.url).filter(Boolean));
  const settledSources = new Set(
    recent.filter((a) => a.day === day && a.sourceName).map((a) => a.sourceName),
  );
  const limit = count + 4;
  const usable = (candidate: NewsCandidate) => {
    if (!hasEnoughMaterial(candidate)) return false;
    const canonical = canonicalNewsUrl(candidate.url);
    if (!canonical || usedUrls.has(canonical)) return false;
    if (candidateSimilarToRecent(candidate, recent)) return false;
    if (result.some((chosen) => candidateSimilarToCandidate(candidate, chosen))) return false;
    return true;
  };
  const add = (candidate: NewsCandidate, countSource: boolean) => {
    result.push(candidate);
    usedUrls.add(canonicalNewsUrl(candidate.url));
    if (countSource && candidate.sourceName) settledSources.add(candidate.sourceName);
  };
  const pickFrom = (candidates: NewsCandidate[], requireUnusedSource: boolean) => {
    for (const candidate of candidates) {
      if (result.includes(candidate) || !usable(candidate)) continue;
      if (requireUnusedSource && settledSources.has(candidate.sourceName)) continue;
      return candidate;
    }
    return null;
  };
  const headline = pool.headline;
  if (headline && !settledSources.has(headline.sourceName)) {
    const picked = pickFrom([headline], true);
    if (picked) add(picked, true);
  }
  for (const candidate of pool.domestic) {
    if (result.length >= count) break;
    const picked = pickFrom([candidate], true);
    if (picked) {
      add(picked, true);
      break;
    }
  }
  for (const source of rotatingNewsSources(day)) {
    if (result.length >= count) break;
    if (settledSources.has(source)) continue;
    const picked = pickFrom(
      pool.news.filter((candidate) => candidate.sourceName === source),
      true,
    );
    if (picked) add(picked, true);
  }
  while (result.length < count) {
    const picked = pickFrom(pool.news, true);
    if (!picked) break;
    add(picked, true);
  }
  while (result.length < count) {
    const picked = pickFrom(pool.news, false);
    if (!picked) break;
    add(picked, true);
  }
  while (result.length < limit) {
    const picked = pickFrom(pool.news, true) ?? pickFrom(pool.news, false);
    if (!picked) break;
    add(picked, false);
  }
  return result;
}

function pickFeatureQueue(pool: NewsPool, count: number, recent: RecentArticle[], day: string): NewsCandidate[] {
  if (count <= 0) return [];
  const result: NewsCandidate[] = [];
  const usedUrls = new Set(recent.map((a) => a.url).filter(Boolean));
  const otherTags = new Set(recent.filter((a) => a.day !== day).map((a) => a.tag).filter(Boolean));
  const sorted = [...pool.features].sort((a, b) => {
    const left = otherTags.has(a.tag) ? 1 : 0;
    const right = otherTags.has(b.tag) ? 1 : 0;
    return left - right;
  });
  const limit = count + 4;
  for (const candidate of sorted) {
    if (result.length >= limit) break;
    if (!hasEnoughMaterial(candidate)) continue;
    const canonical = canonicalNewsUrl(candidate.url);
    if (!canonical || usedUrls.has(canonical)) continue;
    if (candidateSimilarToRecent(candidate, recent)) continue;
    if (result.some((chosen) => candidateSimilarToCandidate(candidate, chosen))) continue;
    result.push(candidate);
    usedUrls.add(canonical);
  }
  return result;
}

async function callAi(
  secret: { base_url: string; api_key: string; model: string },
  systemPrompt: string,
  userPrompt: string,
  opts: { temperature?: number; maxTokens?: number; deadline: number; timeoutMs?: number },
): Promise<string> {
  const remaining = opts.deadline - Date.now();
  const timeoutMs = Math.min(opts.timeoutMs ?? 35_000, remaining - 1500);
  if (timeoutMs < 4000) throw new Error("时间预算不足");
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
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
          { role: "user", content: userPrompt },
        ],
        temperature: opts.temperature ?? 0.85,
        max_tokens: opts.maxTokens ?? 6000,
      }),
      signal: controller.signal,
    });
    const text = await response.text();
    if (!response.ok) {
      throw new Error(`接口返回 HTTP ${response.status}: ${text.slice(0, 200)}`);
    }
    let content = "";
    try {
      const parsed = JSON.parse(text);
      content = parsed?.choices?.[0]?.message?.content?.toString() ?? "";
    } catch (_) {
      content = "";
    }
    if (!content.trim()) throw new Error("模型返回了空内容");
    return content;
  } finally {
    clearTimeout(timer);
  }
}

async function fetchNewsPool(
  supabaseUrl: string,
  serviceKey: string,
  excludeUrls: string[],
  excludeTitles: string[],
): Promise<NewsPool> {
  const response = await fetch(`${supabaseUrl}/functions/v1/news-feed`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${serviceKey}`,
      apikey: serviceKey,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ excludeUrls, excludeTitles }),
    signal: AbortSignal.timeout(70_000),
  });
  if (!response.ok) {
    const text = await response.text();
    throw new Error(`news-feed 返回 ${response.status}: ${text.slice(0, 300)}`);
  }
  const data = await response.json();
  const list = (value: any, slot: string) =>
    (Array.isArray(value) ? value : [])
      .map((item: any) => normalizeCandidate(item, slot))
      .filter((item: NewsCandidate | null): item is NewsCandidate => item !== null);
  return {
    headline: normalizeCandidate(data?.headline, "headline"),
    domestic: list(data?.domestic, "domestic"),
    news: list(data?.news, "news"),
    features: list(data?.features, "feature"),
  };
}

function formatSourceWithUrl(candidate: NewsCandidate): string {
  let dateLabel = candidate.sourceName;
  if (candidate.publishedAt) {
    const parsed = new Date(candidate.publishedAt);
    if (!Number.isNaN(parsed.getTime())) {
      const shifted = new Date(parsed.getTime() + 8 * 3600 * 1000);
      dateLabel = `${candidate.sourceName} · ${shifted.getUTCMonth() + 1} 月 ${shifted.getUTCDate()} 日`;
    }
  }
  return `${dateLabel} · ${candidate.url}`;
}

function sanitizeKeyWords(raw: any, body: string): string {
  if (!Array.isArray(raw)) return "";
  const paragraphs = splitParagraphs(body);
  if (paragraphs.length === 0) return "";
  const items: Array<Record<string, unknown>> = [];
  const perParagraph = new Map<number, number>();
  const seen = new Set<string>();
  for (const entry of raw) {
    if (!entry || typeof entry !== "object") continue;
    const paragraph = Number(entry.paragraph);
    const word = String(entry.word ?? "")
      .trim()
      .replace(/^[\s"“”.,;:!?]+|[\s"“”.,;:!?]+$/g, "");
    const meaning = String(entry.meaning ?? "").trim();
    if (!Number.isInteger(paragraph) || paragraph < 1 || paragraph > paragraphs.length || !word || !meaning) {
      continue;
    }
    const index = paragraph - 1;
    const lowerWord = word.toLowerCase();
    if (!paragraphs[index].toLowerCase().includes(lowerWord)) continue;
    if ((perParagraph.get(index) ?? 0) >= 5) continue;
    const key = `${index}:${lowerWord}`;
    if (seen.has(key)) continue;
    seen.add(key);
    perParagraph.set(index, (perParagraph.get(index) ?? 0) + 1);
    items.push({
      paragraph: index,
      word,
      meaning,
      type: String(entry.type ?? "word") === "phrase" ? "phrase" : "word",
    });
    if (items.length >= 16) break;
  }
  return items.length > 0 ? JSON.stringify(items) : "";
}

const COMMON_RULES =
  "通用要求：\n" +
  "1. 原创英文，不得照抄现成报道或小说；正文、标题不得出现中文。\n" +
  "2. 只输出 JSON，不要 markdown 代码块，不要解释。\n" +
  "3. translations 是与正文段落一一对应的中文翻译数组，段数必须与正文段落数相同。";

function rewritePrompt(candidate: NewsCandidate, issues: string[]): string {
  const avoid = issues.length > 0 ? `\n上一次自查发现这些问题，请修正：${issues.join("；")}。` : "";
  if (candidate.slot === "feature") {
    return `你是外刊编辑。请根据下面的栏目素材（百科 / 人文 / 科学故事），写一篇介绍性的英文短文（栏目：${candidate.tag}）。

要求：
1. 180–280 词，3–4 段；标题 + 导语 + 细节 + 结尾。
2. 只能使用材料里出现的事实；人名、作品名、地点、日期、数字必须与材料一致。
3. 不得添加材料中没有的情节、评价或背景数据；不确定的内容直接不写。
4. 语言自然，句子长短交替，不用冷僻词；不出现材料里没有的真实人物。
5. summary 是一句英文摘要（不超过 30 词）。
6. 不要照抄原文，用自己的话改写。
7. 另从每段挑 2–4 个重点词或短语（考研/四六级高频或影响理解的词，跳过 the/is 等基础词），写入 key_words：paragraph 从 1 开始，word 必须逐字照抄正文里的连续原词或原短语（保持大小写和拼写一致），meaning 写中文语境义，type 写 word 或 phrase。

素材来源：${candidate.sourceName}
素材标题：${candidate.title}
材料：
${candidate.content}
${avoid}
JSON：
{"title":"英文标题","summary":"英文摘要","body":"正文（段落之间空一行）","translations":["第一段中文","第二段中文", ...],"key_words":[{"paragraph":1,"word":"...","meaning":"中文语境义","type":"word"}]}
${COMMON_RULES}`;
  }
  return `你是外刊编辑。请根据下面这条真实新闻，改写一篇适合中国学生做每日阅读的英文短新闻。

要求：
1. 120–200 词，2–3 段；材料只够两点时宁可写 2 段，不要扩写凑字数。
2. 第 1 段是导语：谁、发生了什么、何时何地，一两句即可。
3. 第 2 段只写材料里的 1–2 个新细节，或一句关键引语。
4. 第 3 段（材料支持时）写背景或影响；不要写空泛展望。
5. 同一事实只能出现一次；禁止用不同说法反复讲同一件事，禁止绕圈和套话。
6. 只能使用材料里出现的事实；人名、机构、地点、日期、数字、引语必须与材料一致。
7. 不得添加材料中没有的原因、结果、背景数据；不确定的内容直接不写。
8. 语言自然，句子长短交替，不用冷僻词；不出现材料里没有的真实人物。
9. summary 是一句英文摘要（不超过 30 词）。
10. 不要照抄原文段落，用自己的话改写。
11. 另从每段挑 2–4 个重点词或短语（考研/四六级高频或影响理解的词，跳过 the/is 等基础词），写入 key_words：paragraph 从 1 开始，word 必须逐字照抄正文里的连续原词或原短语（保持大小写和拼写一致），meaning 写中文语境义，type 写 word 或 phrase。

新闻来源：${candidate.sourceName}
原标题：${candidate.title}
材料：
${candidate.content}
${avoid}
JSON：
{"title":"英文标题","summary":"英文摘要","body":"正文（段落之间空一行）","translations":["第一段中文","第二段中文", ...],"key_words":[{"paragraph":1,"word":"...","meaning":"中文语境义","type":"word"}]}
${COMMON_RULES}`;
}

async function rewriteOnce(
  secret: { base_url: string; api_key: string; model: string },
  candidate: NewsCandidate,
  id: string,
  day: string,
  index: number,
  issues: string[],
  deadline: number,
): Promise<DailyDraft> {
  const content = await callAi(
    secret,
    rewritePrompt(candidate, issues),
    "请根据这条素材改写，不要添加材料里没有的事实。",
    { temperature: 0.85, maxTokens: 6000, deadline: Math.min(deadline, Date.now() + 45_000), timeoutMs: 30_000 },
  );
  const payload = parseJsonObject(content);
  const title = String(payload.title ?? "").trim();
  const summary = String(payload.summary ?? "").trim();
  const body = String(payload.body ?? "").trim();
  if (!title || !body) throw new Error("改写结果缺少标题或正文");
  const translations = Array.isArray(payload.translations)
    ? payload.translations
        .map((item: unknown) => (typeof item === "string" ? item.trim() : ""))
        .filter((item: string) => item.length > 0)
    : [];
  const count = wordCount(body);
  const isFeature = candidate.slot === "feature";
  const minWords = isFeature ? 140 : 100;
  const maxWords = isFeature ? 320 : 300;
  if (count < minWords || count > maxWords) {
    throw new Error(`改写长度异常（${count} 词），已丢弃`);
  }
  const withTranslation = translations.length > 0
    ? `${body}${TRANSLATION_MARKER}${JSON.stringify(translations)}`
    : body;
  return {
    id,
    day,
    kind: isFeature ? "story" : "news",
    title,
    summary,
    body: withTranslation,
    word_count: count,
    source: formatSourceWithUrl(candidate),
    sort_order: index,
    tag: candidate.tag,
    vocab: sanitizeKeyWords(payload.key_words, body),
    source_url: canonicalNewsUrl(candidate.url),
    source_title: candidate.title.trim(),
    source_fingerprint: newsFingerprint(candidate.title, candidate.content),
  };
}

async function factCheck(
  secret: { base_url: string; api_key: string; model: string },
  candidate: NewsCandidate,
  body: string,
  deadline: number,
): Promise<string[]> {
  const plainBody = body.split(TRANSLATION_MARKER)[0];
  const prompt = `你是事实核查编辑。对照原文材料，检查下面的英文改写稿有没有改变事实。

只检查这些：
1. 有没有原文没有的数字、人名、机构、地点、日期。
2. 有没有把“可能/据说”写成“确定”。
3. 有没有添加原文没有的原因、结果或背景数据。
4. 有没有反复用不同说法说同一件事、绕来绕去，或者明显在凑字数。

只输出 JSON：{"issues":["第几段：什么问题"]}。
如果没发现问题，输出 {"issues":[]}。不要输出其他内容。

原文材料：
${candidate.content}

改写稿：
${plainBody}
`;
  try {
    const content = await callAi(secret, prompt, "请只输出 JSON 格式的核查结果。", {
      temperature: 0.85,
      maxTokens: 1500,
      deadline: Math.min(deadline, Date.now() + 20_000),
      timeoutMs: 15_000,
    });
    const payload = parseJsonObject(content);
    const issues = payload.issues;
    if (!Array.isArray(issues)) return [];
    return issues
      .map((item: unknown) => (typeof item === "string" ? item.trim() : ""))
      .filter((item: string) => item.length > 0);
  } catch (_) {
    return [];
  }
}

async function rewriteNews(
  secret: { base_url: string; api_key: string; model: string },
  candidate: NewsCandidate,
  id: string,
  day: string,
  index: number,
  deadline: number,
): Promise<DailyDraft> {
  const articleDeadline = Math.min(deadline, Date.now() + 65_000);
  let draft = await rewriteOnce(secret, candidate, id, day, index, [], articleDeadline);
  const issues = [
    ...(await factCheck(secret, candidate, draft.body, articleDeadline)),
    ...repetitionIssues(draft.body.split(TRANSLATION_MARKER)[0]),
  ];
  let remainingIssues = issues;
  const maxAttempts = candidate.slot === "feature" ? 3 : 2;
  let attempts = 0;
  while (remainingIssues.length > 0 && attempts < maxAttempts) {
    if (articleDeadline - Date.now() < 15_000) break;
    attempts++;
    draft = await rewriteOnce(
      secret,
      candidate,
      id,
      day,
      index,
      remainingIssues,
      articleDeadline,
    );
    remainingIssues = [
      ...(await factCheck(secret, candidate, draft.body, articleDeadline)),
      ...repetitionIssues(draft.body.split(TRANSLATION_MARKER)[0]),
    ];
  }
  if (remainingIssues.length > 0) {
    throw new Error(`事实自查未通过：${remainingIssues.join("；")}`);
  }
  return draft;
}

type ConfigCounts = { newsCount: number; featureCount: number };

function countsFromConfig(config: any): ConfigCounts {
  const read = (value: unknown, fallback: number) => {
    const num = Number(value);
    return Number.isFinite(num) && num >= 0 ? Math.floor(num) : fallback;
  };
  return {
    newsCount: Math.max(1, Math.min(10, read(config?.news_count, 5))),
    featureCount: Math.max(0, Math.min(5, read(config?.feature_count, 1))),
  };
}

async function fillDay(
  admin: any,
  supabaseUrl: string,
  serviceKey: string,
  secret: { base_url: string; api_key: string; model: string },
  day: string,
  counts: ConfigCounts,
): Promise<{ published: number; remaining: number; total: number; complete: boolean }> {
  const started = Date.now();
  const deadline = started + TIME_BUDGET_MS;
  const today = chinaNow().day;
  const recent = await loadRecentArticles(admin, today);
  const dayPosts = recent.filter((post) => post.day === day);
  const existingNews = dayPosts.filter((post) => post.kind === "news").length;
  const existingFeatures = dayPosts.filter((post) => post.kind !== "news").length;
  const missingNews = Math.max(0, counts.newsCount - existingNews);
  const missingFeatures = Math.max(0, counts.featureCount - existingFeatures);
  const totalMissing = missingNews + missingFeatures;
  if (totalMissing === 0) {
    return { published: 0, remaining: 0, total: 0, complete: true };
  }

  const excludeUrls = Array.from(new Set(recent.map((post) => post.url).filter(Boolean)));
  const avoidTitles = new Set<string>();
  for (const post of recent) {
    if (post.sourceTitle) avoidTitles.add(post.sourceTitle);
    if (post.title) avoidTitles.add(post.title);
  }
  const pool = await fetchNewsPool(
    supabaseUrl,
    serviceKey,
    excludeUrls,
    Array.from(avoidTitles),
  );
  if (
    !pool.headline &&
    pool.domestic.length === 0 &&
    pool.news.length === 0 &&
    pool.features.length === 0
  ) {
    throw new Error("服务端新闻源暂时不可用，稍后再试？");
  }
  const newsQueue = pickNewsQueue(pool, missingNews, recent, day);
  let featureQueue = pickFeatureQueue(pool, missingFeatures, recent, day);
  if (missingFeatures > 0 && featureQueue.length === 0) {
    await new Promise((resolve) => setTimeout(resolve, 900));
    const retryPool = await fetchNewsPool(
      supabaseUrl,
      serviceKey,
      excludeUrls,
      Array.from(avoidTitles),
    );
    featureQueue = pickFeatureQueue(retryPool, missingFeatures, recent, day);
  }

  const usedIds = new Set(recent.map((post) => post.id));
  const allocateSlot = (kind: string, start: number) => {
    let slot = start;
    while (usedIds.has(`${day}-${kind}-${slot}`)) slot++;
    const id = `${day}-${kind}-${slot}`;
    usedIds.add(id);
    return id;
  };
  let nextSortOrder = dayPosts.length > 0
    ? Math.max(...dayPosts.map((post) => post.sortOrder)) + 1
    : 0;
  let newsDone = 0;
  let featureDone = 0;
  let published = 0;

  const publishDraft = async (draft: DailyDraft) => {
    const { error } = await admin.from("daily_posts").upsert([draft]);
    if (error) throw new Error(error.message);
    published++;
  };

  for (const candidate of newsQueue) {
    if (newsDone >= missingNews) break;
    if (deadline - Date.now() < 38_000) break;
    const slot = allocateSlot("news", existingNews + newsDone);
    try {
      const draft = await rewriteNews(
        secret,
        candidate,
        slot,
        day,
        nextSortOrder,
        deadline,
      );
      await publishDraft(draft);
      newsDone++;
      nextSortOrder++;
    } catch (error) {
      console.error(`补全新闻失败：${error}`);
    }
  }
  for (const candidate of featureQueue) {
    if (featureDone >= missingFeatures) break;
    if (deadline - Date.now() < 38_000) break;
    const slot = allocateSlot("feature", existingFeatures + featureDone);
    try {
      const draft = await rewriteNews(
        secret,
        candidate,
        slot,
        day,
        nextSortOrder,
        deadline,
      );
      await publishDraft(draft);
      featureDone++;
      nextSortOrder++;
    } catch (error) {
      console.error(`补全栏目失败：${error}`);
    }
  }
  const remaining = Math.max(0, missingNews - newsDone) + Math.max(0, missingFeatures - featureDone);
  return {
    published,
    remaining,
    total: totalMissing,
    complete: remaining === 0,
  };
}

async function regeneratePost(
  admin: any,
  supabaseUrl: string,
  serviceKey: string,
  secret: { base_url: string; api_key: string; model: string },
  id: string,
): Promise<{ ok: boolean; error?: string }> {
  const { data: row, error: rowError } = await admin
    .from("daily_posts")
    .select("id, day, kind, title, summary, body, word_count, source, sort_order, tag, vocab, source_url, source_title, source_fingerprint")
    .eq("id", id)
    .maybeSingle();
  if (rowError || !row) return { ok: false, error: "这篇外刊不存在了。" };
  const day = String(row.day ?? "");
  const isNews = String(row.kind ?? "news") === "news";
  const today = chinaNow().day;
  const recent = await loadRecentArticles(admin, today);
  const excludeUrls = Array.from(new Set(recent.map((post) => post.url).filter(Boolean)));
  const avoidTitles = new Set<string>();
  for (const post of recent) {
    if (post.sourceTitle) avoidTitles.add(post.sourceTitle);
    if (post.title) avoidTitles.add(post.title);
  }
  const oldSourceName = sourceLabelName(String(row.source ?? ""));
  const otherSourcesToday = new Set(
    recent
      .filter((post) => post.day === day && post.id !== id && post.sourceName)
      .map((post) => post.sourceName),
  );
  const pool = await fetchNewsPool(
    supabaseUrl,
    serviceKey,
    excludeUrls,
    Array.from(avoidTitles),
  );
  const baseCandidates: NewsCandidate[] = isNews
    ? [
        ...(pool.headline ? [pool.headline] : []),
        ...pool.domestic,
        ...pool.news,
      ]
    : [...pool.features].sort((a, b) => {
        const left = a.tag === String(row.tag ?? "") ? -1 : 0;
        const right = b.tag === String(row.tag ?? "") ? -1 : 0;
        return left - right;
      });
  const candidates = baseCandidates.filter((candidate) => {
    if ((candidate.slot === "feature") !== !isNews) return false;
    if (isNews && !hasEnoughMaterial(candidate)) return false;
    const canonical = canonicalNewsUrl(candidate.url);
    if (!canonical || excludeUrls.includes(canonical)) return false;
    if (avoidTitles.has(candidate.title)) return false;
    return true;
  });
  const score = (candidate: NewsCandidate) => {
    let value = 0;
    if (otherSourcesToday.has(candidate.sourceName)) value -= 2;
    if (candidate.sourceName === oldSourceName) value -= 1;
    return value;
  };
  candidates.sort((a, b) => score(b) - score(a));
  const deadline = Date.now() + TIME_BUDGET_MS;
  for (const candidate of candidates) {
    if (deadline - Date.now() < 38_000) break;
    if (candidateSimilarToRecent(candidate, recent)) continue;
    try {
      const draft = await rewriteNews(
        secret,
        candidate,
        id,
        day,
        Number(row.sort_order ?? 0),
        deadline,
      );
      const { error } = await admin.from("daily_posts").upsert([draft]);
      if (error) throw new Error(error.message);
      return { ok: true };
    } catch (error) {
      console.error(`重新生成失败：${error}`);
    }
  }
  return { ok: false, error: "没有找到不重复的新素材（近期同类新闻已用过），稍后再试？" };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
  if (req.method !== "POST") return reply({ error: "只接受 POST" }, 405);

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const anon = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const admin = createClient(supabaseUrl, serviceKey);

  const rawBody = await req.json().catch(() => ({}));
  const body = (rawBody && typeof rawBody === "object")
    ? rawBody as Record<string, unknown>
    : {};
  const action = String(body.action ?? "fill");

  const { data: secretRow, error: secretError } = await admin
    .from("app_secrets")
    .select("base_url, api_key, model, external_cron_token")
    .eq("id", "ai")
    .maybeSingle();
  const cronTokenExpected = String(secretRow?.external_cron_token ?? "");
  const cronTokenGiven = req.headers.get("x-cron-token") ?? "";
  const validCron = action === "cron" &&
    cronTokenExpected.length > 0 &&
    cronTokenGiven === cronTokenExpected;

  let isOwner = false;
  if (!validCron) {
    const authHeader = req.headers.get("Authorization") ?? "";
    const userClient = createClient(supabaseUrl, anon, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData } = await userClient.auth.getUser();
    if (!userData?.user) return reply({ error: "需要先登录。" }, 401);
    if (userData.user.id !== OWNER_UID) {
      return reply({ error: "只有发布者可以操作外刊。" }, 403);
    }
    isOwner = true;
  }
  if (!isOwner && action !== "cron") {
    return reply({ error: "无权操作。" }, 403);
  }

  const secret = secretError || !secretRow?.api_key || !secretRow?.base_url || !secretRow?.model
    ? null
    : {
        base_url: String(secretRow.base_url),
        api_key: String(secretRow.api_key),
        model: String(secretRow.model),
      };

  if (action === "cron") {
    const { data: cfg } = await admin
      .from("app_config")
      .select("external_auto_enabled, external_auto_time, news_count, feature_count")
      .eq("id", "main")
      .maybeSingle();
    if (cfg?.external_auto_enabled === false) {
      return reply({ ok: true, skipped: "auto_off" });
    }
    const now = chinaNow();
    const configuredTime = /^\d{2}:\d{2}$/.test(String(cfg?.external_auto_time ?? ""))
      ? String(cfg.external_auto_time)
      : "06:30";
    if (now.hhmm < configuredTime) {
      return reply({ ok: true, skipped: "not_due", time: configuredTime });
    }
    const counts = countsFromConfig(cfg);
    const recent = await loadRecentArticles(admin, now.day);
    const dayPosts = recent.filter((post) => post.day === now.day);
    const existingNews = dayPosts.filter((post) => post.kind === "news").length;
    const existingFeatures = dayPosts.filter((post) => post.kind !== "news").length;
    if (existingNews >= counts.newsCount && existingFeatures >= counts.featureCount) {
      return reply({ ok: true, skipped: "already_complete", day: now.day });
    }
    if (!secret) {
      return reply({ error: "AI 服务还没有配置好。", code: "not_configured" }, 503);
    }
    try {
      const result = await fillDay(admin, supabaseUrl, serviceKey, secret, now.day, counts);
      const status = result.complete
        ? `complete:${result.published}`
        : result.published > 0
        ? `partial:${result.published}:${result.remaining}`
        : `waiting:${result.remaining}`;
      await admin
        .from("app_config")
        .update({
          external_auto_last_day: now.day,
          external_auto_last_status: status,
          external_auto_last_run_at: new Date().toISOString(),
        })
        .eq("id", "main");
      return reply({
        ok: true,
        day: now.day,
        published: result.published,
        remaining: result.remaining,
        total: result.total,
        complete: result.complete,
      });
    } catch (error) {
      await admin
        .from("app_config")
        .update({
          external_auto_last_day: now.day,
          external_auto_last_status: `error:${String(error).slice(0, 120)}`,
          external_auto_last_run_at: new Date().toISOString(),
        })
        .eq("id", "main");
      console.error(`外刊自动发布失败：${error}`);
      return reply({ error: String(error), code: "publish_failed" }, 500);
    }
  }

  if (!isOwner) return reply({ error: "无权操作。" }, 403);
  if (!secret) return reply({ error: "AI 服务还没有配置好。", code: "not_configured" }, 503);

  if (action === "fill") {
    const now = chinaNow();
    const day = String(body.day ?? now.day).trim();
    if (!/^\d{4}-\d{2}-\d{2}$/.test(day)) {
      return reply({ error: "日期格式不正确。", code: "bad_request" }, 400);
    }
    const allowed = new Set([now.day, chinaDayPlus(-1), chinaDayPlus(1)]);
    if (!allowed.has(day)) {
      return reply({ error: "只能在手机上发布今天或明天的外刊。", code: "bad_request" }, 400);
    }
    const { data: cfg } = await admin
      .from("app_config")
      .select("news_count, feature_count")
      .eq("id", "main")
      .maybeSingle();
    try {
      const result = await fillDay(
        admin,
        supabaseUrl,
        serviceKey,
        secret,
        day,
        countsFromConfig(cfg),
      );
      return reply({
        ok: true,
        day,
        published: result.published,
        remaining: result.remaining,
        total: result.total,
        complete: result.complete,
      });
    } catch (error) {
      console.error(`外刊发布失败：${error}`);
      return reply({ error: String(error), code: "publish_failed" }, 502);
    }
  }

  if (action === "regenerate") {
    const id = String(body.id ?? "").trim();
    if (!id) return reply({ error: "参数不正确。", code: "bad_request" }, 400);
    try {
      const result = await regeneratePost(admin, supabaseUrl, serviceKey, secret, id);
      if (!result.ok) {
        return reply({ error: result.error, code: "no_candidate" }, 422);
      }
      return reply({ ok: true });
    } catch (error) {
      console.error(`重新生成外刊失败：${error}`);
      return reply({ error: String(error), code: "regenerate_failed" }, 502);
    }
  }

  return reply({ error: "未知操作。", code: "bad_request" }, 400);
});
