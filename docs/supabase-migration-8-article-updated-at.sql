-- 让 articles 可更新：补翻译只改 body，需要 updated_at 才能同步到另一台设备。
-- 在 Supabase → SQL Editor 里整段执行一次即可，可重复执行（幂等）。

alter table public.articles add column if not exists updated_at timestamptz;

-- 旧文章的 updated_at 用创建时间补上，避免第一次同步时全部重拉。
update public.articles
set updated_at = created_at
where updated_at is null;

alter table public.articles alter column updated_at set default now();

-- 兜底：任何更新都刷新 updated_at（旧版客户端不带这个字段时也能被同步）。
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists articles_touch_updated_at on public.articles;
create trigger articles_touch_updated_at
before update on public.articles
for each row execute function public.touch_updated_at();

create index if not exists articles_user_updated_idx
  on public.articles (user_id, updated_at);
