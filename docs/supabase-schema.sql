-- 温故 · WooGood 云同步数据库结构
-- 用法：Supabase 控制台 → SQL Editor → 新建查询 → 粘贴全部内容 → Run
-- 说明：所有表按 user_id 隔离；主键统一为 (user_id, id)，
--       让不同账号可以复用相同的本地 UUID。

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------------
-- 单词主表
-- ---------------------------------------------------------------------------
create table if not exists public.words (
  id text not null,
  normalized_word text not null,
  word text not null,
  card_id bigint not null,
  source text not null default 'manual',
  external_word_id text,
  phonetic text not null default '',
  phonetic_uk text not null default '',
  phonetic_us text not null default '',
  audio_uk_url text not null default '',
  audio_us_url text not null default '',
  translation text not null default '',
  definition text not null default '',
  tags text not null default '',
  note text not null default '',
  shanbay_unknown_total integer not null default 0,
  shanbay_reported_cumulative integer,
  app_wrong_count integer not null default 0,
  app_review_count integer not null default 0,
  last_wrong_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists words_user_updated_idx
  on public.words (user_id, updated_at);
create unique index if not exists words_user_normalized_idx
  on public.words (user_id, normalized_word);

-- ---------------------------------------------------------------------------
-- 释义（一个词多条）
-- ---------------------------------------------------------------------------
create table if not exists public.word_senses (
  id text not null,
  word_id text not null,
  language text not null default 'cn',
  part_of_speech text not null default '',
  definition text not null,
  sort_order integer not null default 0,
  updated_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists word_senses_user_updated_idx
  on public.word_senses (user_id, updated_at);
create index if not exists word_senses_word_idx
  on public.word_senses (word_id);

-- ---------------------------------------------------------------------------
-- FSRS 调度状态
-- ---------------------------------------------------------------------------
create table if not exists public.word_review_states (
  word_id text not null,
  card_id bigint not null,
  state integer not null default 1,
  step integer,
  stability double precision,
  difficulty double precision,
  due_at timestamptz not null,
  last_review_at timestamptz,
  review_count integer not null default 0,
  lapse_count integer not null default 0,
  updated_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, word_id)
);

create index if not exists word_review_states_user_updated_idx
  on public.word_review_states (user_id, updated_at);

-- ---------------------------------------------------------------------------
-- 复习事件（只追加，按 id 去重）
-- ---------------------------------------------------------------------------
create table if not exists public.review_events (
  id text not null,
  word_id text not null,
  rating integer not null,
  reviewed_at timestamptz not null,
  duration_ms integer,
  previous_state integer not null,
  new_state integer not null,
  previous_due_at timestamptz not null,
  scheduled_due_at timestamptz not null,
  created_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists review_events_user_created_idx
  on public.review_events (user_id, created_at);
create index if not exists review_events_word_idx
  on public.review_events (word_id);

-- ---------------------------------------------------------------------------
-- 扇贝每日快照记录
-- ---------------------------------------------------------------------------
create table if not exists public.shanbay_daily_records (
  id text not null,
  source_date text not null,
  word_id text not null,
  external_word_id text,
  unknown_count integer not null,
  reported_cumulative integer,
  book_name text not null default '',
  captured_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists shanbay_daily_user_updated_idx
  on public.shanbay_daily_records (user_id, updated_at);
create unique index if not exists shanbay_daily_user_date_word_idx
  on public.shanbay_daily_records (user_id, source_date, word_id);

-- ---------------------------------------------------------------------------
-- 导入批次（仅用于追溯）
-- ---------------------------------------------------------------------------
create table if not exists public.import_batches (
  id text not null,
  file_name text not null,
  imported_at timestamptz not null default now(),
  rows_read integer not null default 0,
  words_created integer not null default 0,
  records_changed integer not null default 0,
  rows_skipped integer not null default 0,
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

-- ---------------------------------------------------------------------------
-- 学习设置（每人一行）
-- ---------------------------------------------------------------------------
create table if not exists public.study_settings (
  id integer not null,
  plan_mode text not null default 'time',
  daily_minutes integer not null default 45,
  word_minutes integer not null default 20,
  max_reviews integer not null default 50,
  max_new_words integer not null default 10,
  desired_retention double precision not null default 0.9,
  maximum_interval_days integer not null default 365,
  review_enabled boolean not null default true,
  reading_enabled boolean not null default true,
  audio_accent text not null default 'uk',
  updated_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

-- ---------------------------------------------------------------------------
-- 行级安全：只允许访问自己的数据
-- ---------------------------------------------------------------------------
do $$
declare
  t text;
begin
  foreach t in array array[
    'words', 'word_senses', 'word_review_states',
    'review_events', 'shanbay_daily_records', 'import_batches', 'study_settings'
  ]
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists %I_select on public.%I', t, t);
    execute format('drop policy if exists %I_write on public.%I', t, t);
    execute format(
      'create policy %I_select on public.%I for select using (user_id = auth.uid())',
      t, t
    );
    execute format(
      'create policy %I_write on public.%I for all using (user_id = auth.uid()) with check (user_id = auth.uid())',
      t, t
    );
  end loop;
end
$$;

-- ---------------------------------------------------------------------------
-- 表权限：新版 Supabase 不会自动授权给登录用户，必须显式 grant
-- ---------------------------------------------------------------------------
grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
alter default privileges in schema public
  grant select, insert, update, delete on tables to authenticated;
