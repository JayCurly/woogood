-- 每日外刊（共享只读）、免费额度记录、发布者 AI 配置。
-- 在 Supabase → SQL Editor 整段执行；把下面的 OWNER_UID 换成你自己的 auth.users.id。
-- 已在本项目执行过，新项目按需重跑。

-- 1) 每日外刊：所有人可读，只有发布者可写
create table if not exists public.daily_posts (
  id text primary key,
  day date not null,
  kind text not null check (kind in ('news','story')),
  title text not null,
  summary text not null default '',
  body text not null,
  word_count int not null default 0,
  source text not null default 'AI 改写 · 外刊风格',
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  unique (day, kind, title)
);
create index if not exists daily_posts_day_idx on public.daily_posts (day desc);
alter table public.daily_posts enable row level security;
drop policy if exists daily_posts_read on public.daily_posts;
create policy daily_posts_read on public.daily_posts for select using (true);

-- 2) 免费额度记录（客户端只读自己的，写入由 Edge Function 用 service role 完成）
create table if not exists public.free_usage (
  id bigserial primary key,
  user_id uuid not null,
  day date not null,
  kind text not null,
  created_at timestamptz not null default now()
);
create index if not exists free_usage_user_day_idx on public.free_usage (user_id, day);
create index if not exists free_usage_day_kind_idx on public.free_usage (day, kind);
alter table public.free_usage enable row level security;
drop policy if exists free_usage_read on public.free_usage;
create policy free_usage_read on public.free_usage for select using (auth.uid() = user_id);

-- 3) 发布者的 AI 配置（只有发布者能读写，Edge Function 用 service role 读）
create table if not exists public.app_secrets (
  id text primary key,
  base_url text not null default '',
  api_key text not null default '',
  model text not null default '',
  updated_at timestamptz not null default now()
);
alter table public.app_secrets enable row level security;

-- 只有发布者能写外刊、读写自己的 AI 配置：把 YOUR_OWNER_UID 换成你的
-- auth.users.id 后再执行下面两段（已在本项目执行过）。
-- create policy daily_posts_owner_write on public.daily_posts for all to authenticated
--   using (auth.uid() = 'YOUR_OWNER_UID') with check (auth.uid() = 'YOUR_OWNER_UID');
-- create policy app_secrets_owner on public.app_secrets for all to authenticated
--   using (auth.uid() = 'YOUR_OWNER_UID') with check (auth.uid() = 'YOUR_OWNER_UID');

-- 4) 表权限（Supabase 新建表不一定自动授权；Edge Function 用 service_role 读写）
grant select, insert, update, delete on public.app_secrets to service_role;
grant select, insert, update, delete on public.daily_posts to service_role;
grant select, insert, update, delete on public.free_usage to service_role;
grant usage, select on sequence public.free_usage_id_seq to service_role;
grant select on public.app_secrets to authenticated;
grant select on public.free_usage to authenticated;
grant select on public.daily_posts to anon, authenticated;

