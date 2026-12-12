-- 温故：客观题支持（阅读 / 完形 / 七选五）
-- 用法：Supabase 控制台 → SQL Editor → 粘贴 → Run
-- 可重复执行。

alter table public.articles
  add column if not exists exercise_type text not null default 'reading',
  add column if not exists instructions text not null default '';

alter table public.article_questions
  add column if not exists options_json text;
