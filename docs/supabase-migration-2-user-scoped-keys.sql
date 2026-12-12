-- 修复：主键改为 (user_id, id)，让不同账号可以拥有相同的本地 UUID
-- 用法：Supabase 控制台 → SQL Editor → 粘贴 → Run
-- 说明：此脚本可重复执行。

alter table public.words drop constraint if exists words_pkey;
alter table public.words add primary key (user_id, id);

alter table public.word_senses drop constraint if exists word_senses_pkey;
alter table public.word_senses add primary key (user_id, id);

alter table public.word_review_states drop constraint if exists word_review_states_pkey;
alter table public.word_review_states add primary key (user_id, word_id);

alter table public.review_events drop constraint if exists review_events_pkey;
alter table public.review_events add primary key (user_id, id);

alter table public.shanbay_daily_records drop constraint if exists shanbay_daily_records_pkey;
alter table public.shanbay_daily_records add primary key (user_id, id);

alter table public.import_batches drop constraint if exists import_batches_pkey;
alter table public.import_batches add primary key (user_id, id);

alter table public.study_settings drop constraint if exists study_settings_pkey;
alter table public.study_settings add primary key (user_id, id);
