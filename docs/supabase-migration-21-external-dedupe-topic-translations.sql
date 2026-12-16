-- 外刊去重元数据 + 每日话题中文翻译（1.5.1-beta.13）
-- 在 Supabase SQL Editor 中执行，可重复执行。

-- 1) 外刊保存原始素材信息：源链接、原标题、关键词指纹，用于跨文章去重。
alter table public.daily_posts
  add column if not exists source_url text not null default '';
alter table public.daily_posts
  add column if not exists source_title text not null default '';
alter table public.daily_posts
  add column if not exists source_fingerprint text not null default '';

-- 旧文章尽量从 source 字段里回填源链接（仅用于去重，不改变页面显示）。
update public.daily_posts
   set source_url = btrim(substring(source from '(https?://[^[:space:]]+)'))
 where source_url = ''
   and source ~ 'https?://';

-- 2) 每日话题增加中文翻译。
alter table public.forum_daily_topics
  add column if not exists topic_zh text not null default '';

-- 3) 帖子话题标签保存翻译快照，收藏全文页也显示中文。
alter table public.forum_posts
  add column if not exists topic_translation text not null default '';
