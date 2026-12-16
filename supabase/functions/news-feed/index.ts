// 服务端抓取外刊素材：发布者账号专用。
// 新闻：BBC Home 头条 + CGTN 国内 + BBC/Guardian/DW/NPR/ScienceDaily/CGTN 其他题材。
// 另一个栏目：Wikipedia 的特色条目 / 你知道吗 / 历史上的今天。

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const OWNER_UID = "f20685c9-5155-4342-800f-627dee8ce1dc";

/// 正文少于这个长度就丢弃，避免 AI 拿一句话反复扩写。
const MIN_MATERIAL_CHARS = 1000;

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

type FeedSpec = {
  slot: "headline" | "domestic" | "news";
  topic: string;
  name: string;
  url: string;
};

const NEWS_FEEDS: FeedSpec[] = [
  { slot: "headline", topic: "国际", name: "BBC", url: "https://feeds.bbci.co.uk/news/rss.xml" },
  { slot: "domestic", topic: "国内", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/china.xml" },
  { slot: "news", topic: "国际", name: "BBC", url: "https://feeds.bbci.co.uk/news/world/rss.xml" },
  { slot: "news", topic: "商业", name: "BBC", url: "https://feeds.bbci.co.uk/news/business/rss.xml" },
  { slot: "news", topic: "科技", name: "BBC", url: "https://feeds.bbci.co.uk/news/technology/rss.xml" },
  { slot: "news", topic: "科学", name: "BBC", url: "https://feeds.bbci.co.uk/news/science_and_environment/rss.xml" },
  { slot: "news", topic: "国际", name: "The Guardian", url: "https://www.theguardian.com/world/rss" },
  { slot: "news", topic: "环境", name: "The Guardian", url: "https://www.theguardian.com/environment/rss" },
  { slot: "news", topic: "文化", name: "The Guardian", url: "https://www.theguardian.com/culture/rss" },
  { slot: "news", topic: "体育", name: "The Guardian", url: "https://www.theguardian.com/sport/rss" },
  { slot: "news", topic: "欧洲", name: "DW", url: "https://rss.dw.com/rdf/rss-en-all" },
  { slot: "news", topic: "美国", name: "NPR", url: "https://feeds.npr.org/1001/rss.xml" },
  { slot: "news", topic: "科学", name: "ScienceDaily", url: "https://www.sciencedaily.com/rss/top/science.xml" },
  { slot: "news", topic: "商业", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/business.xml" },
  { slot: "news", topic: "文化", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/culture.xml" },
  { slot: "news", topic: "体育", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/sports.xml" },
  { slot: "news", topic: "旅游", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/travel.xml" },
];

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

async function fetchFeed(feed: FeedSpec) {
  try {
    const response = await fetch(feed.url, {
      headers: { "User-Agent": "Wengu/1.0" },
      signal: AbortSignal.timeout(15000),
    });
    if (!response.ok) return [];
    const xml = await response.text();
    const items: Array<Record<string, unknown>> = [];
    for (const match of xml.matchAll(/<item[\s>]([\s\S]*?)<\/item>/g)) {
      const block = match[1] ?? "";
      const title = clean(tag(block, "title"));
      const link = tag(block, "link");
      const description = clean(tag(block, "description"));
      const contentRaw = tag(block, "content:encoded");
      const content = clean(contentRaw || description);
      const rawDate = tag(block, "pubDate") || tag(block, "dc:date");
      if (!title || !link) continue;
      items.push({
        slot: feed.slot,
        topic: feed.topic,
        sourceName: feed.name,
        title,
        url: link.replace(/&amp;/g, "&"),
        publishedAt: isoDate(rawDate),
        content: content.slice(0, 2400),
        tag: "NEWS",
      });
      if (items.length >= 3) break;
    }
    const enrichTargets =
      feed.slot === "headline" ? items.slice(0, 3) : items.slice(0, 1);
    await Promise.all(enrichTargets.map((item) => enrichArticle(item)));
    return items;
  } catch (_) {
    return [];
  }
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
  const userClient = createClient(url, anon, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
  const { data: userData } = await userClient.auth.getUser();
  if (!userData?.user) return reply({ error: "需要先登录。" }, 401);
  if (userData.user.id !== OWNER_UID) {
    return reply({ error: "只有发布者可以抓取新闻。" }, 403);
  }

  const results = await Promise.all(NEWS_FEEDS.map((feed) => fetchFeed(feed)));
  const bySlot = (slot: string) =>
    results
      .map((items, index) => ({ feed: NEWS_FEEDS[index], items }))
      .filter((entry) => entry.feed.slot === slot)
      .flatMap((entry) => entry.items);
  const substantial = (item: Record<string, unknown>) =>
    String(item.content ?? "").length >= MIN_MATERIAL_CHARS;
  const headline = bySlot("headline").find(substantial) ?? null;
  const domestic = bySlot("domestic").filter(substantial).slice(0, 3);
  const news = bySlot("news").filter(substantial);
  const [wikiFeatures, fallbackFeatures] = await Promise.all([
    fetchWikipediaFeatures(),
    fetchFallbackFeatures(1),
  ]);
  const features = [...wikiFeatures, ...fallbackFeatures];

  console.log(
    `news-feed: headline=${headline ? 1 : 0} domestic=${domestic.length} news=${news.length} features=${features.length} ` +
      results.map((items, i) => `${NEWS_FEEDS[i].url.split("/").slice(-2).join("/")}:${items.length}`).join(" "),
  );

  return reply({
    headline,
    domestic,
    news: news.slice(0, 40),
    features,
  });
});
