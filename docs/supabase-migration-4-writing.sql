-- 温故：写作模块的云端表
-- 用法：Supabase 控制台 → SQL Editor → 粘贴 → Run
-- 可重复执行。

create table if not exists public.writing_sessions (
  id text not null,
  topic text not null,
  prompt_cn text not null default '',
  essay text not null,
  phrases_json text not null default '[]',
  tips_json text not null default '[]',
  generated_by text not null default '',
  created_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists writing_sessions_user_created_idx
  on public.writing_sessions (user_id, created_at);

do $$
declare t text;
begin
  foreach t in array array['writing_sessions']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists %I_select on public.%I', t, t);
    execute format('drop policy if exists %I_write on public.%I', t, t);
    execute format('create policy %I_select on public.%I for select using (user_id = auth.uid())', t, t);
    execute format('create policy %I_write on public.%I for all using (user_id = auth.uid()) with check (user_id = auth.uid())', t, t);
  end loop;
end $$;

grant select, insert, update, delete on public.writing_sessions to authenticated;
