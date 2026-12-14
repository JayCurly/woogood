// 服务端抓取英文新闻 RSS：发布者账号专用。
// 从 Supabase 服务器访问 BBC / Guardian / CGTN，避免本机网络连不上国外源。

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const OWNER_UID = "f20685c9-5155-4342-800f-627dee8ce1dc";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const FEEDS = [
  { topic: "国际", name: "BBC", url: "https://feeds.bbci.co.uk/news/world/rss.xml" },
  { topic: "科技", name: "BBC", url: "https://feeds.bbci.co.uk/news/technology/rss.xml" },
  { topic: "科学", name: "BBC", url: "https://feeds.bbci.co.uk/news/science_and_environment/rss.xml" },
  { topic: "国际", name: "The Guardian", url: "https://www.theguardian.com/world/rss" },
  { topic: "环境", name: "The Guardian", url: "https://www.theguardian.com/environment/rss" },
  { topic: "商业", name: "BBC", url: "https://feeds.bbci.co.uk/news/business/rss.xml" },
  { topic: "体育", name: "BBC", url: "https://feeds.bbci.co.uk/sport/rss.xml" },
  { topic: "国内", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/china.xml" },
  { topic: "商业", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/business.xml" },
  { topic: "体育", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/sports.xml" },
  { topic: "文化", name: "CGTN", url: "https://www.cgtn.com/subscribe/rss/section/culture.xml" },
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

function parseDate(raw: string): string | null {
  const value = raw.trim();
  if (!value) return null;
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? null : date.toISOString();
}

async function fetchFeed(feed: (typeof FEEDS)[number]) {
  try {
    const response = await fetch(feed.url, {
      headers: { "User-Agent": "Wengu/1.0" },
      signal: AbortSignal.timeout(15000),
    });
    if (!response.ok) return [];
    const xml = await response.text();
    const items: Array<Record<string, unknown>> = [];
    for (const match of xml.matchAll(/<item>([\s\S]*?)<\/item>/g)) {
      const block = match[1] ?? "";
      const title = clean(tag(block, "title"));
      const link = tag(block, "link");
      const description = clean(tag(block, "description"));
      const contentRaw = tag(block, "content:encoded");
      const content = clean(contentRaw || description);
      const rawDate = tag(block, "pubDate") || tag(block, "dc:date");
      if (!title || !link) continue;
      items.push({
        topic: feed.topic,
        sourceName: feed.name,
        title,
        url: link,
        publishedAt: parseDate(rawDate),
        content: content.slice(0, 2200),
      });
    }
    items.sort((a, b) =>
      String(b.publishedAt ?? "").localeCompare(String(a.publishedAt ?? ""))
    );
    return items.slice(0, 1);
  } catch (_) {
    return [];
  }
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

  const results = await Promise.all(FEEDS.map((feed) => fetchFeed(feed)));
  const all = results.flat();
  const seen = new Set<string>();
  const items = [];
  for (const item of all) {
    const title = String(item.title ?? "");
    if (!title || seen.has(title)) continue;
    seen.add(title);
    items.push(item);
  }
  items.sort((a, b) =>
    String(b.publishedAt ?? "").localeCompare(String(a.publishedAt ?? ""))
  );
  const now = Date.now();
  const recent = items.filter((item) => {
    const date = item.publishedAt ? Date.parse(String(item.publishedAt)) : NaN;
    return Number.isNaN(date) || now - date <= 7 * 24 * 3600 * 1000;
  });
  const pool = recent.length >= 3 ? recent : items;
  return reply({ items: pool.slice(0, 16) });
});
