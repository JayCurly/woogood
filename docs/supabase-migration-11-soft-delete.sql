-- 错词软删除 + 回收站（beta.3）。
-- 在 Supabase → SQL Editor 整段执行。

-- 1) 单词表加软删除时间
alter table public.words
  add column if not exists deleted_at timestamptz;

-- 2) 彻底删除记录：各设备同步时先删掉这些行，避免被其他设备重新推回来
create table if not exists public.deleted_rows (
  user_id uuid not null default auth.uid(),
  table_name text not null,
  row_id text not null,
  deleted_at timestamptz not null default now(),
  primary key (user_id, table_name, row_id)
);
create index if not exists deleted_rows_user_idx
  on public.deleted_rows (user_id, deleted_at desc);

alter table public.deleted_rows enable row level security;

drop policy if exists deleted_rows_read on public.deleted_rows;
create policy deleted_rows_read on public.deleted_rows
  for select using (auth.uid() = user_id);

drop policy if exists deleted_rows_insert on public.deleted_rows;
create policy deleted_rows_insert on public.deleted_rows
  for insert with check (auth.uid() = user_id);

grant select, insert on public.deleted_rows to authenticated;
grant select, insert, update, delete on public.deleted_rows to service_role;
