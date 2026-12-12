-- 温故：收藏夹
-- 用法：Supabase 控制台 → SQL Editor → 粘贴 → Run
-- 可重复执行。

create table if not exists public.favorites (
  id text not null,
  kind text not null,
  ref_id text not null,
  title text not null,
  subtitle text not null default '',
  content text not null default '',
  note text not null default '',
  extra_json text,
  is_deleted integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists favorites_user_updated_idx
  on public.favorites (user_id, updated_at);

do $$
declare t text;
begin
  foreach t in array array['favorites']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists %I_select on public.%I', t, t);
    execute format('drop policy if exists %I_write on public.%I', t, t);
    execute format('create policy %I_select on public.%I for select using (user_id = auth.uid())', t, t);
    execute format('create policy %I_write on public.%I for all using (user_id = auth.uid()) with check (user_id = auth.uid())', t, t);
  end loop;
end $$;

grant select, insert, update, delete on public.favorites to authenticated;
