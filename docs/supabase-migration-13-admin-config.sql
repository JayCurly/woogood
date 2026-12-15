-- 发布者管理（beta.10）：外刊标签、每日数量、免费积分参数。
-- 在 Supabase → SQL Editor 整段执行。

-- 1) 外刊标签（NEWS / DID YOU KNOW / ON THIS DAY / FEATURE）
alter table public.daily_posts
  add column if not exists tag text not null default '';

-- 2) 全局配置（单行 id = 'main'）
create table if not exists public.app_config (
  id text primary key,
  news_count int not null default 5,
  feature_count int not null default 1,
  daily_base int not null default 20,
  active_bonus int not null default 10,
  global_cap int not null default 300,
  updated_at timestamptz not null default now()
);
insert into public.app_config (id) values ('main')
  on conflict (id) do nothing;

alter table public.app_config enable row level security;

drop policy if exists app_config_read on public.app_config;
create policy app_config_read on public.app_config
  for select using (true);

drop policy if exists app_config_owner_write on public.app_config;
create policy app_config_owner_write on public.app_config
  for all to authenticated
  using (auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc')
  with check (auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc');

grant select, insert, update, delete on public.daily_posts to authenticated;

grant select on public.app_config to anon;
grant select, insert, update, delete on public.app_config to authenticated;
grant all on public.app_config to service_role;
