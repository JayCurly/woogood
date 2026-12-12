-- 温故：阅读与范文的批注
-- 用法：Supabase 控制台 → SQL Editor → 粘贴 → Run
-- 可重复执行。

create table if not exists public.annotations (
  id text not null,
  ref_type text not null,
  ref_id text not null,
  start_offset integer not null,
  end_offset integer not null,
  selected_text text not null default '',
  style text not null default 'highlight',
  is_deleted integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists annotations_user_updated_idx
  on public.annotations (user_id, updated_at);

do $$
declare t text;
begin
  foreach t in array array['annotations']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists %I_select on public.%I', t, t);
    execute format('drop policy if exists %I_write on public.%I', t, t);
    execute format('create policy %I_select on public.%I for select using (user_id = auth.uid())', t, t);
    execute format('create policy %I_write on public.%I for all using (user_id = auth.uid()) with check (user_id = auth.uid())', t, t);
  end loop;
end $$;

grant select, insert, update, delete on public.annotations to authenticated;
