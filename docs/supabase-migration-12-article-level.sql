-- 文章记录生成时的学习难度（beta.9）。
-- 在 Supabase → SQL Editor 整段执行。
alter table public.articles
  add column if not exists level text not null default '';
