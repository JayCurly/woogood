-- 外刊精读：每段重点词/短语（beta.4）。
alter table public.daily_posts
  add column if not exists vocab text not null default '';
