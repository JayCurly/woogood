-- 温故：阅读模块的云端表
-- 用法：Supabase 控制台 → SQL Editor → 粘贴 → Run
-- 说明：与词库一样按 (user_id, id) 做主键，只允许本人读写。

create table if not exists public.articles (
  id text not null,
  title text not null,
  body text not null,
  source_name text not null default 'AI 原创',
  source_url text not null default '',
  word_count integer not null default 0,
  generated_by text not null default '',
  validated boolean not null default false,
  created_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists articles_user_created_idx
  on public.articles (user_id, created_at);

create table if not exists public.article_questions (
  id text not null,
  article_id text not null,
  order_index integer not null default 0,
  type text not null default '',
  stem text not null,
  option_a text not null default '',
  option_b text not null default '',
  option_c text not null default '',
  option_d text not null default '',
  answer_index integer not null default 0,
  evidence text not null default '',
  explanation text not null default '',
  created_at timestamptz,
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists article_questions_user_created_idx
  on public.article_questions (user_id, created_at);
create index if not exists article_questions_article_idx
  on public.article_questions (article_id);

create table if not exists public.reading_attempts (
  id text not null,
  article_id text not null,
  answers_json text not null default '[]',
  correct_count integer not null default 0,
  total_count integer not null default 0,
  duration_ms integer,
  created_at timestamptz not null default now(),
  user_id uuid not null default auth.uid(),
  primary key (user_id, id)
);

create index if not exists reading_attempts_user_created_idx
  on public.reading_attempts (user_id, created_at);
create index if not exists reading_attempts_article_idx
  on public.reading_attempts (article_id);

-- 行级安全
do $$
declare
  t text;
begin
  foreach t in array array['articles', 'article_questions', 'reading_attempts']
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

-- 表权限
grant select, insert, update, delete on public.articles to authenticated;
grant select, insert, update, delete on public.article_questions to authenticated;
grant select, insert, update, delete on public.reading_attempts to authenticated;
