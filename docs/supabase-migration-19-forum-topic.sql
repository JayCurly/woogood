-- 回声每日话题：由发布者 AI 额度生成并缓存到 app_config（beta.10）。
-- 在 Supabase → SQL Editor 整段执行；可重复执行。

alter table public.app_config
  add column if not exists forum_topic text not null default '';
alter table public.app_config
  add column if not exists forum_topic_day date;
