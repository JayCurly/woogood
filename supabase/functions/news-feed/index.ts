// 服务端抓取外刊素材：发布者账号专用。
// 新闻：多家国际媒体共同报道的世界头条（回退 BBC World）+ 多来源分散的新闻。
// 另一个栏目：Wikipedia 的特色条目 / 你知道吗 / 历史上的今天 + 备用源。

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const OWNER_UID = "f20685c9-5155-4342-800f-627dee8ce1dc";

/// 正文少于这个长度就丢弃，避免 AI 拿一句话反复扩写。
const MIN_MATERIAL_CHARS = 1000;
const MAX_FEED_ITEMS = 12;
const HEADLINE_ITEMS_PER_FEED = 5;
const NEWS_CANDIDATES_PER_SOURCE = 3;

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-cron-token",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const HEADLINE_PRIORITY: Record<string, number> = {
  "BBC": 0,
  "France 24": 1,
  "DW": 2,
  "The Guardian": 3,
  "Al Jazeera": 4,
  "NPR": 5,
};

type FeedSpec = {
  topic: string;
  name: string;
  url: string;
  headlineSource?: boolean;
  domestic?: boolean;
};

type FeedItem = {
  slot: "domestic" | "news";
  topic: string;
  sourceName: string;
  title: string;
  url: string;
  publishedAt: string | null;
  content: string;
  tag: string;
  headlineEligible: boolean;
  itemIndex: number;
};

const NEWS_FEEDS: FeedSpec[] = [
  { topic: "国际", name: "BBC", url: "https://feeds.bbci.co.uk/news/world/rss.xml", headlineSource: true },
  { topic: "国际", name: "The Guardian", url: "https://www.theguardian.com/world/rss", headlineSource: true },
  { topic: "国际", name: "Al Jazeera", url: "https://www.aljazeera.com/xml/rss/all.xml", headlineSource: true },
  { topic: "国际", name: "DW", url: "https://rss.dw.com/rdf/rss-en-all", headlineSource: true },
  { topic: "国际", name: "France 24", url: "https://www.france24.com/en/rss", headlineSource: true },
  { topic: "国际", name: "NPR", url: "https://feeds.npr.org/1004/rss.xml", headlineSource: true },
  { topic: "商业", name: "BBC", url: "https://feeds.bbci.co.uk/news/business/rss.xml" },
  { topic: "科技", name: "BBC", url: "https://feeds.bbci.co.uk/news/technology/rss.xml" },
  { topic: "科学", name: "BBC", url: "https://feeds.bbci.co.uk/news/science_and_environment/rss.xml" },
  { topic: "环境", name: "The Guardian", url: "https://www.theguardian.com/environment/rss" },
  { topic: "文化", name: "The Guardian", url: "https://www.theguardian.com/culture/rss" },
  { topic: "体育", name: "The Guardian", url: "https://www.theguardian.com/sport/rss" },
  { topic: "综合", name: "NPR", url: "https://feeds.npr.org/1001/rss.xml" },
  { topic: "科学", name: "ScienceDaily", url: "https://www.sciencedaily.com/rss/top/science.xml" },
  { topic: "国内", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/china.xml", domestic: true },
  { topic: "商业", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/business.xml" },
  { topic: "文化", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/culture.xml" },
  { topic: "体育", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/sports.xml" },
  { topic: "旅游", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/travel.xml" },
];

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

function canonicalUrl(raw: string): string {
  const value = raw.trim();
  if (!value) return "";
  try {
    const url = new URL(value);
    const host = url.hostname.toLowerCase();
    if (!host) return value.toLowerCase();
    const kept = new Map<string, string>();
    for (const [key, val] of url.searchParams.entries()) {
      const lower = key.toLowerCase();
      if (
        lower.startsWith("utm_") ||
        lower.startsWith("at_") ||
        lower.startsWith("mc_") ||
        lower.startsWith("ns_") ||
        lower.startsWith("ocid") ||
        ["fbclid", "gclid", "ref", "cmp", "smid", "partner"].includes(lower)
      ) {
        continue;
      }
      kept.set(lower, val);
    }
    let path = url.pathname;
    if (path.length > 1 && path.endsWith("/")) path = path.replace(/\/+$/, "");
    const params = [...kept.entries()].sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0));
    const query = params.length > 0
      ? "?" + params.map(([key, val]) => `${encodeURIComponent(key)}=${encodeURIComponent(val)}`).join("&")
      : "";
    const port = url.port ? `:${url.port}` : "";
    return `${url.protocol.toLowerCase()}//${host}${port}${path}${query}`;
  } catch (_) {
    return value.toLowerCase();
  }
}

function titleTokens(text: string): string[] {
  const tokens: string[] = [];
  const seen = new Set<string>();
  const add = (word: string) => {
    if (tokens.length >= 32) return;
    if (STOP_WORDS.has(word) || seen.has(word)) return;
    seen.add(word);
    tokens.push(word);
  };
  const lower = text.toLowerCase();
  for (const match of lower.matchAll(/[a-z]{3,}/g)) add(match[0]);
  for (const match of text.matchAll(/\b[A-Z]{2,6}\b/g)) add(match[0].toLowerCase());
  return tokens;
}

function titleSetSimilar(left: Set<string>, right: Set<string>): boolean {
  if (left.size === 0 || right.size === 0) return false;
  let intersection = 0;
  for (const item of left) if (right.has(item)) intersection++;
  if (intersection === 0) return false;
  const minLen = Math.min(left.size, right.size);
  const union = left.size + right.size - intersection;
  if (intersection >= 2 && (intersection / minLen >= 0.5 || intersection / union >= 0.32)) {
    return true;
  }
  if (intersection >= 3 && intersection / minLen >= 0.4) return true;
  return intersection / union >= 0.45;
}

function titleSimilar(left: string, right: string): boolean {
  return titleSetSimilar(new Set(titleTokens(left)), new Set(titleTokens(right)));
}

function sourcePriority(name: string): number {
  return HEADLINE_PRIORITY[name] ?? 99;
}

function reply(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function tag(block: string, name: string): string {
  const re = new RegExp(
    `<${name}[^>]*>(?:<!\\[CDATA\\[)?([\\s\\S]*?)(?:\\]\\]>)?</${name}>`,
  );
  return (re.exec(block)?.[1] ?? "").trim();
}

function clean(raw: string): string {
  return raw
    .replace(/<[^>]+>/g, " ")
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&nbsp;/g, " ")
    .replace(/&#x?[0-9a-fA-F]+;/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

function isoDate(raw: string): string | null {
  const value = raw.trim();
  if (!value) return null;
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? null : date.toISOString();
}

function extractArticle(page: string): string {
  const scoped =
    /<article[\s\S]*?<\/article>/i.exec(page)?.[0] ??
    /<main[\s\S]*?<\/main>/i.exec(page)?.[0] ??
    page;
  const parts: string[] = [];
  const seen = new Set<string>();
  for (const match of scoped.matchAll(/<p[^>]*>([\s\S]*?)<\/p>/gi)) {
    const text = clean(match[1] ?? "");
    if (text.length < 35) continue;
    const lower = text.toLowerCase();
    if (
      ["sign up", "follow us", "read more", "advertisement", "subscribe to",
        "all rights reserved", "related articles", "download the app"].some(
        (noise) => lower.includes(noise),
      )
    ) {
      continue;
    }
    const key = lower.replace(/[^a-z0-9]+/g, "").slice(0, 180);
    if (seen.has(key)) continue;
    seen.add(key);
    parts.push(text);
    if (parts.join(" ").length >= 2600) break;
  }
  return parts.join(" ").slice(0, 2600);
}

// 所有来源都在正文不足时补抓文章页；每个来源只补第一条，
// BBC Home 补前三条，方便跳过太短的头条。
async function enrichArticle(article: Record<string, unknown>): Promise<void> {
  try {
    const url = String(article.url ?? "");
    const current = String(article.content ?? "");
    if (!url || current.length >= MIN_MATERIAL_CHARS) return;
    const response = await fetch(url, {
      headers: {
        "User-Agent":
          "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36",
      },
      signal: AbortSignal.timeout(8000),
    });
    if (!response.ok) return;
    const full = extractArticle(await response.text());
    if (full.length > current.length) article.content = full;
  } catch (_) {
    // 抓不到正文就保留 RSS 摘要，不影响其它来源。
  }
}

async function fetchFeed(feed: FeedSpec): Promise<FeedItem[]> {
  try {
    const response = await fetch(feed.url, {
      headers: { "User-Agent": "Wengu/1.0" },
      signal: AbortSignal.timeout(15000),
    });
    if (!response.ok) return [];
    const xml = await response.text();
    const items: FeedItem[] = [];
    let itemIndex = 0;
    for (const match of xml.matchAll(/<item[\s>]([\s\S]*?)<\/item>/g)) {
      const block = match[1] ?? "";
      const title = clean(tag(block, "title"));
      const link = tag(block, "link");
      const description = clean(tag(block, "description"));
      const contentRaw = tag(block, "content:encoded");
      const content = clean(contentRaw || description);
      const rawDate = tag(block, "pubDate") || tag(block, "dc:date");
      if (title && link) {
        items.push({
          slot: feed.domestic ? "domestic" : "news",
          topic: feed.topic,
          sourceName: feed.name,
          title,
          url: link.replace(/&amp;/g, "&"),
          publishedAt: isoDate(rawDate),
          content: content.slice(0, 2400),
          tag: "NEWS",
          headlineEligible:
            Boolean(feed.headlineSource) &&
            itemIndex < HEADLINE_ITEMS_PER_FEED,
          itemIndex,
        });
      }
      itemIndex++;
      if (items.length >= MAX_FEED_ITEMS) break;
    }
    return items;
  } catch (_) {
    return [];
  }
}

function dedupeByTitle(items: FeedItem[]): FeedItem[] {
  const kept: FeedItem[] = [];
  const tokenSets: Array<Set<string>> = [];
  for (const item of items) {
    const tokens = new Set(titleTokens(item.title));
    if (tokenSets.some((set) => titleSetSimilar(tokens, set))) continue;
    kept.push(item);
    tokenSets.push(tokens);
  }
  return kept;
}

async function enrichAndTake(
  items: FeedItem[],
  limit: number,
): Promise<FeedItem[]> {
  const copies = items.map((item) => ({ ...item }));
  await Promise.all(
    copies.map((item) =>
      enrichArticle(item as unknown as Record<string, unknown>),
    ),
  );
  return copies
    .filter((item) => item.content.length >= MIN_MATERIAL_CHARS)
    .slice(0, limit);
}

function toRemoteItem(item: FeedItem): Record<string, unknown> {
  return {
    slot: item.slot,
    topic: item.topic,
    sourceName: item.sourceName,
    title: item.title,
    url: item.url,
    publishedAt: item.publishedAt,
    content: item.content,
    tag: item.tag,
  };
}

/// 世界头条候选：先把各国际来源前 5 条标题聚类，优先取多家共同报道的那条；
/// 没有共同报道时按 BBC World → France 24 → DW → Guardian → Al Jazeera → NPR 回退。
function buildHeadlineCandidates(items: FeedItem[]): FeedItem[] {
  const world = items.filter((item) => item.headlineEligible);
  if (world.length === 0) return [];
  type Cluster = {
    items: FeedItem[];
    sources: Set<string>;
    tokens: Set<string>;
  };
  const clusters: Cluster[] = [];
  for (const item of world) {
    const tokens = new Set(titleTokens(item.title));
    if (tokens.size === 0) continue;
    let matched: Cluster | undefined;
    for (const cluster of clusters) {
      if (titleSetSimilar(tokens, cluster.tokens)) {
        matched = cluster;
        break;
      }
    }
    if (matched) {
      matched.items.push(item);
      matched.sources.add(item.sourceName);
      for (const token of tokens) matched.tokens.add(token);
    } else {
      clusters.push({
        items: [item],
        sources: new Set([item.sourceName]),
        tokens,
      });
    }
  }
  const sortByPriority = (a: FeedItem, b: FeedItem) => {
    const diff = sourcePriority(a.sourceName) - sourcePriority(b.sourceName);
    return diff !== 0 ? diff : a.itemIndex - b.itemIndex;
  };
  const multi = clusters
    .filter((cluster) => cluster.sources.size >= 2)
    .sort((a, b) => {
      const countDiff = b.sources.size - a.sources.size;
      if (countDiff !== 0) return countDiff;
      const aPriority = Math.min(
        ...a.items.map((item) => sourcePriority(item.sourceName)),
      );
      const bPriority = Math.min(
        ...b.items.map((item) => sourcePriority(item.sourceName)),
      );
      return aPriority - bPriority;
    });
  const candidates: FeedItem[] = [];
  const seen = new Set<string>();
  const add = (item: FeedItem) => {
    const key = canonicalUrl(item.url);
    if (!key || seen.has(key)) return;
    seen.add(key);
    candidates.push(item);
  };
  for (const cluster of multi) {
    for (const item of [...cluster.items].sort(sortByPriority)) add(item);
  }
  for (const item of [...world].sort(sortByPriority)) add(item);
  return candidates;
}

async function wikiFullExtract(title: string): Promise<string> {
  try {
    const api =
      "https://en.wikipedia.org/w/api.php?action=query&prop=extracts&explaintext=1&redirects=1&format=json&titles=" +
      encodeURIComponent(title.replace(/\s+/g, "_"));
    const response = await fetch(api, {
      headers: { "User-Agent": "Wengu/1.0 (personal reading app)" },
      signal: AbortSignal.timeout(10000),
    });
    if (!response.ok) return "";
    const data = await response.json();
    const pages = data?.query?.pages;
    if (!pages) return "";
    const page = Object.values(pages)[0] as Record<string, unknown> | undefined;
    return clean(String(page?.extract ?? "")).slice(0, 2600);
  } catch (_) {
    return "";
  }
}

async function pageSummary(title: string): Promise<Record<string, unknown> | null> {
  try {
    const response = await fetch(
      `https://en.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(title)}`,
      {
        headers: { "User-Agent": "Wengu/1.0 (personal reading app)" },
        signal: AbortSignal.timeout(10000),
      },
    );
    if (!response.ok) return null;
    const data = await response.json();
    const canonical = String(data.title ?? title).replace(/_/g, " ");
    const shortExtract = String(data.extract ?? "");
    const fullExtract = await wikiFullExtract(canonical);
    return {
      title: canonical,
      extract: fullExtract.length > shortExtract.length ? fullExtract : shortExtract,
      url: String(data.content_urls?.desktop?.page ?? `https://en.wikipedia.org/wiki/${encodeURIComponent(title)}`),
    };
  } catch (_) {
    return null;
  }
}

async function fetchFeaturedFeed(y: string, m: string, d: string): Promise<Record<string, unknown> | null> {
  const urls = [
    `https://api.wikimedia.org/feed/v1/wikipedia/en/featured/${y}/${m}/${d}`,
    `https://api.wikimedia.org/feed/v1/wikipedia/en/featured/${y}/${m}/${d}`,
    `https://en.wikipedia.org/api/rest_v1/feed/featured/${y}/${m}/${d}`,
  ];
  for (const url of urls) {
    try {
      const response = await fetch(url, {
        headers: { "User-Agent": "Wengu/1.0 (personal reading app)" },
        signal: AbortSignal.timeout(15000),
      });
      if (!response.ok) continue;
      return await response.json();
    } catch (_) {
      // try next endpoint
    }
  }
  return null;
}

async function fetchWikipediaFeatures(): Promise<Array<Record<string, unknown>>> {
  try {
    const now = new Date(Date.now() + 8 * 3600 * 1000);
    const y = now.getUTCFullYear();
    const m = String(now.getUTCMonth() + 1).padStart(2, "0");
    const d = String(now.getUTCDate()).padStart(2, "0");
    const data = await fetchFeaturedFeed(y, m, d);
    if (!data) return [];
    const publishedAt = new Date().toISOString();
    const features: Array<Record<string, unknown>> = [];
    const rotate = (length: number) =>
      length > 0 ? now.getUTCDate() % length : 0;

    const tfa = data?.tfa;
    if (tfa?.title && tfa?.extract) {
      const title = String(tfa.title).replace(/_/g, " ");
      const fullExtract = await wikiFullExtract(title);
      const text = fullExtract.length > String(tfa.extract).length
        ? fullExtract
        : String(tfa.extract);
      features.push({
        slot: "feature",
        topic: "栏目",
        sourceName: "Wikipedia",
        tag: "FEATURE",
        title,
        url: String(tfa.content_urls?.desktop?.page ?? `https://en.wikipedia.org/wiki/${encodeURIComponent(String(tfa.title))}`),
        publishedAt,
        content: text.slice(0, 2400),
      });
    }

    const dyk = Array.isArray(data?.dyk) ? data.dyk : [];
    if (dyk.length > 0) {
      const item = dyk[rotate(dyk.length)];
      const html = String(item?.html ?? "");
      const link = /href="https:\/\/en\.wikipedia\.org\/wiki\/([^"#]+)"/.exec(html)?.[1];
      const summary = link ? await pageSummary(decodeURIComponent(link)) : null;
      const text = clean(String(item?.text ?? ""));
      const content = summary
        ? `${text}\n\n${String(summary.extract ?? "")}`
        : text;
      if (content.trim().length > 60) {
        features.push({
          slot: "feature",
          topic: "栏目",
          sourceName: "Wikipedia",
          tag: "DID YOU KNOW",
          title: String(summary?.title ?? "Did you know?"),
          url: String(summary?.url ?? (link ? `https://en.wikipedia.org/wiki/${link}` : "https://en.wikipedia.org")),
          publishedAt,
          content: content.slice(0, 2400),
        });
      }
    }

    const otd = Array.isArray(data?.onthisday) ? data.onthisday : [];
    const withPages = otd.filter((e: Record<string, unknown>) => Array.isArray(e?.pages) && (e.pages as unknown[]).length > 0);
    if (withPages.length > 0) {
      const item = withPages[rotate(withPages.length)];
      const text = clean(String(item?.text ?? ""));
      const year = item?.year ? `${item.year}: ` : "";
      const page = (item.pages as Array<Record<string, unknown>>).find((p) => String(p?.extract ?? "").length > 80) ??
        (item.pages as Array<Record<string, unknown>>)[0];
      const pageTitle = String(page?.title ?? "").replace(/_/g, " ");
      const otdFull = pageTitle ? await wikiFullExtract(pageTitle) : "";
      const pageText = clean(String(page?.extract ?? ""));
      const content = `${year}${text}\n\n${otdFull.length > pageText.length ? otdFull : pageText}`;
      if (content.trim().length > 60) {
        features.push({
          slot: "feature",
          topic: "栏目",
          sourceName: "Wikipedia",
          tag: "ON THIS DAY",
          title: pageTitle || "On this day",
          url: String(page?.content_urls?.desktop?.page ?? (pageTitle ? `https://en.wikipedia.org/wiki/${encodeURIComponent(String(page?.title ?? ""))}` : "https://en.wikipedia.org")),
          publishedAt,
          content: content.slice(0, 2400),
        });
      }
    }
    return features;
  } catch (_) {
    return [];
  }
}

const FEATURE_FALLBACKS = [
  { name: "Smithsonian Magazine", topic: "人文", url: "https://www.smithsonianmag.com/rss/latest_articles/" },
  { name: "Atlas Obscura", topic: "人文", url: "https://www.atlasobscura.com/feeds/latest" },
  { name: "NASA", topic: "科学", url: "https://www.nasa.gov/feed/" },
  { name: "Live Science", topic: "科学", url: "https://www.livescience.com/feeds/all" },
];

async function fetchFallbackFeatures(limit = 1): Promise<Array<Record<string, unknown>>> {
  const features: Array<Record<string, unknown>> = [];
  for (const feed of FEATURE_FALLBACKS) {
    if (features.length >= limit) break;
    try {
      const response = await fetch(feed.url, {
        headers: { "User-Agent": "Mozilla/5.0 (compatible; Wengu/1.0)" },
        signal: AbortSignal.timeout(12000),
      });
      if (!response.ok) continue;
      const xml = await response.text();
      for (const match of xml.matchAll(/<item[\s>]([\s\S]*?)<\/item>/g)) {
        const block = match[1] ?? "";
        const title = clean(tag(block, "title"));
        const link = tag(block, "link").replace(/&amp;/g, "&");
        const description = clean(tag(block, "description") || tag(block, "content:encoded"));
        if (!title || !link) continue;
        const item: Record<string, unknown> = {
          slot: "feature",
          topic: feed.topic,
          sourceName: feed.name,
          tag: "FEATURE",
          title,
          url: link,
          publishedAt: isoDate(tag(block, "pubDate")) ?? new Date().toISOString(),
          content: description.slice(0, 2400),
        };
        await enrichArticle(item);
        if (String(item.content ?? "").length >= 400) {
          features.push(item);
          break;
        }
      }
    } catch (_) {
      // try next fallback source
    }
  }
  return features;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
  if (req.method !== "POST") return reply({ error: "只接受 POST" }, 405);

  const url = Deno.env.get("SUPABASE_URL")!;
  const anon = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const authHeader = req.headers.get("Authorization") ?? "";
  // 供服务端外刊发布函数内部调用；普通客户端仍要求发布者登录。
  const isServiceCall = authHeader === `Bearer ${serviceKey}`;
  if (!isServiceCall) {
    const userClient = createClient(url, anon, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData } = await userClient.auth.getUser();
    if (!userData?.user) return reply({ error: "需要先登录。" }, 401);
    if (userData.user.id !== OWNER_UID) {
      return reply({ error: "只有发布者可以抓取新闻。" }, 403);
    }
  }

  const rawBody = await req.json().catch(() => ({}));
  const body = (rawBody && typeof rawBody === "object")
    ? rawBody as Record<string, unknown>
    : {};
  const excludeUrls = new Set<string>(
    (Array.isArray(body.excludeUrls) ? body.excludeUrls : [])
      .map((value: unknown) => canonicalUrl(String(value ?? "")))
      .filter((value: string) => value.length > 0),
  );
  const excludeTitles = new Set<string>(
    (Array.isArray(body.excludeTitles) ? body.excludeTitles : [])
      .map((value: unknown) => String(value ?? "").trim().toLowerCase())
      .filter((value: string) => value.length > 0),
  );

  const [feedResults, wikiFeatures, fallbackFeatures] = await Promise.all([
    Promise.all(NEWS_FEEDS.map((feed) => fetchFeed(feed))),
    fetchWikipediaFeatures(),
    fetchFallbackFeatures(1),
  ]);
  const allItems = feedResults.flat();

  const eligible = (item: FeedItem) => {
    const canonical = canonicalUrl(item.url);
    if (!canonical || excludeUrls.has(canonical)) return false;
    if (excludeTitles.has(item.title.trim().toLowerCase())) return false;
    return true;
  };
  const eligibleForHeadline = allItems.filter(eligible);
  const headlineCandidates = buildHeadlineCandidates(eligibleForHeadline);
  let headlineItem: FeedItem | null = null;
  for (const candidate of headlineCandidates.slice(0, 8)) {
    const copy = { ...candidate };
    await enrichArticle(copy as unknown as Record<string, unknown>);
    if (copy.content.length >= MIN_MATERIAL_CHARS) {
      headlineItem = copy;
      break;
    }
  }
  if (headlineItem) excludeUrls.add(canonicalUrl(headlineItem.url));

  const seenUrls = new Set<string>();
  const deduped: FeedItem[] = [];
  for (const item of allItems) {
    if (!eligible(item)) continue;
    const canonical = canonicalUrl(item.url);
    if (seenUrls.has(canonical)) continue;
    seenUrls.add(canonical);
    deduped.push(item);
  }

  const domesticPool = dedupeByTitle(
    deduped.filter((item) => item.slot === "domestic"),
  ).slice(0, NEWS_CANDIDATES_PER_SOURCE + 1);
  const groups = new Map<string, FeedItem[]>();
  for (const item of deduped) {
    if (item.slot === "domestic") continue;
    const list = groups.get(item.sourceName) ?? [];
    list.push(item);
    groups.set(item.sourceName, list);
  }

  const tasks = await Promise.all([
    enrichAndTake(domesticPool, 3),
    ...Array.from(groups.entries()).map(
      async ([, items]): Promise<Record<string, unknown>[]> => {
        const selected = dedupeByTitle(items).slice(
          0,
          NEWS_CANDIDATES_PER_SOURCE + 1,
        );
        const enriched = await enrichAndTake(
          selected,
          NEWS_CANDIDATES_PER_SOURCE,
        );
        return enriched.map(toRemoteItem);
      },
    ),
  ]);
  const domestic = (tasks[0] as FeedItem[]).map(toRemoteItem);
  const news = (tasks.slice(1) as Record<string, unknown>[][]).flat();

  const features = [...wikiFeatures, ...fallbackFeatures].filter((item) => {
    const canonical = canonicalUrl(String(item.url ?? ""));
    const title = String(item.title ?? "").trim().toLowerCase();
    if (!canonical || excludeUrls.has(canonical)) return false;
    if (title && excludeTitles.has(title)) return false;
    return true;
  });
  const headline = headlineItem ? toRemoteItem(headlineItem) : null;

  console.log(
    `news-feed: headline=${headline ? 1 : 0} domestic=${domestic.length} news=${news.length} features=${features.length} ` +
      `sources=${Array.from(groups.keys()).map((name) => `${name}:${news.filter((item) => item.sourceName === name).length}`).join(",")} ` +
      `excluded=${excludeUrls.size}`,
  );

  return reply({
    headline,
    domestic,
    news: news.slice(0, 60),
    features,
  });
});
