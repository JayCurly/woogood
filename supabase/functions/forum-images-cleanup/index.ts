// 清理论坛相册里未被任何帖子引用的孤儿图片（删帖、月度清零、取消上传等遗留）。
// 由 pg_cron 每天北京时间 03:00 调用；也可由发布者手动触发。

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const OWNER_UID = "f20685c9-5155-4342-800f-627dee8ce1dc";
const BUCKET = "forum-images";
const ORPHAN_AGE_MS = 60 * 60 * 1000;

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

type StoredFile = { path: string; createdAt: number };

async function listRecursive(
  admin: any,
  prefix = "",
  depth = 0,
): Promise<StoredFile[]> {
  if (depth > 4) return [];
  const bucket = admin.storage.from(BUCKET);
  const result: StoredFile[] = [];
  let offset = 0;
  const limit = 100;
  while (true) {
    const { data, error } = await bucket.list(prefix, {
      limit,
      offset,
      sortBy: { column: "name", order: "asc" },
    });
    if (error) throw new Error(error.message ?? String(error));
    const list = Array.isArray(data) ? data : [];
    if (list.length === 0) break;
    for (const item of list) {
      const name = String(item?.name ?? "").trim();
      if (!name) continue;
      const fullPath = prefix ? `${prefix}/${name}` : name;
      const isFolder = !item?.id || !item?.metadata;
      if (isFolder) {
        result.push(...(await listRecursive(admin, fullPath, depth + 1)));
      } else {
        const created = item?.created_at ? Date.parse(String(item.created_at)) : 0;
        result.push({
          path: fullPath,
          createdAt: Number.isFinite(created) ? created : 0,
        });
      }
    }
    if (list.length < limit) break;
    offset += limit;
  }
  return result;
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
  const action = String(body.action ?? "cleanup");

  const { data: secretRow } = await admin
    .from("app_secrets")
    .select("external_cron_token")
    .eq("id", "ai")
    .maybeSingle();
  const expectedToken = String(secretRow?.external_cron_token ?? "");
  const cronToken = req.headers.get("x-cron-token") ?? "";
  const validCron = expectedToken.length > 0 && cronToken === expectedToken;

  if (!validCron) {
    const authHeader = req.headers.get("Authorization") ?? "";
    const userClient = createClient(supabaseUrl, anon, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData } = await userClient.auth.getUser();
    if (!userData?.user) return reply({ error: "需要先登录。" }, 401);
    if (userData.user.id !== OWNER_UID) {
      return reply({ error: "只有发布者可以清理图片。" }, 403);
    }
  }
  if (action !== "cleanup" && action !== "cron") {
    return reply({ error: "未知操作。" }, 400);
  }

  try {
    const { data: postRows, error: postError } = await admin
      .from("forum_posts")
      .select("images");
    if (postError) throw new Error(postError.message);
    const referenced = new Set<string>();
    for (const row of postRows ?? []) {
      const images = Array.isArray(row?.images) ? row.images : [];
      for (const image of images) {
        const path = typeof image?.path === "string" ? image.path.trim() : "";
        if (path) referenced.add(path);
      }
    }
    const files = await listRecursive(admin);
    const now = Date.now();
    const orphanPaths: string[] = [];
    for (const file of files) {
      if (referenced.has(file.path)) continue;
      if (file.createdAt > 0 && now - file.createdAt < ORPHAN_AGE_MS) continue;
      orphanPaths.push(file.path);
    }
    const bucket = admin.storage.from(BUCKET);
    let removed = 0;
    for (let i = 0; i < orphanPaths.length; i += 50) {
      const batch = orphanPaths.slice(i, i + 50);
      const { data, error } = await bucket.remove(batch);
      if (error) throw new Error(error.message ?? String(error));
      removed += Array.isArray(data) ? data.length : batch.length;
    }
    return reply({
      ok: true,
      scanned: files.length,
      referenced: referenced.size,
      removed,
    });
  } catch (error) {
    console.error(`清理论坛图片失败：${error}`);
    return reply({ error: String(error), code: "cleanup_failed" }, 500);
  }
});
