-- 回声每日话题管理、帖子话题标签、互动奖励双方与自动发布（beta.11）。
-- 在 Supabase → SQL Editor 整段执行；可重复执行。

-- 1) 发布者开关：自动生成并发布每天话题
alter table public.app_config
  add column if not exists forum_topic_auto boolean not null default true;

-- 2) 每日话题表（按日期存，今天/明天可分别管理）
create table if not exists public.forum_daily_topics (
  day date primary key,
  topic text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.forum_daily_topics enable row level security;
drop policy if exists forum_daily_topics_read on public.forum_daily_topics;
create policy forum_daily_topics_read on public.forum_daily_topics
  for select using (true);
drop policy if exists forum_daily_topics_owner_write on public.forum_daily_topics;
create policy forum_daily_topics_owner_write on public.forum_daily_topics
  for all to authenticated
  using (auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc')
  with check (auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc');
grant select on public.forum_daily_topics to anon, authenticated;
grant insert, update, delete on public.forum_daily_topics to authenticated;
grant all on public.forum_daily_topics to service_role;

-- 迁移旧 app_config 单条话题
insert into public.forum_daily_topics (day, topic, created_at, updated_at)
select forum_topic_day, forum_topic, now(), now()
  from public.app_config
 where id = 'main'
   and forum_topic_day is not null
   and btrim(coalesce(forum_topic, '')) <> ''
on conflict (day) do nothing;

-- 3) 帖子话题标签：保存发布时的日期与话题文本快照
alter table public.forum_posts
  add column if not exists topic_day date;
alter table public.forum_posts
  add column if not exists topic_text text not null default '';

-- 4) 互动奖励：给别人帖子点赞/评论时，对方和自己都算一次互动奖励
create or replace function public.forum_reward_post_like()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_author uuid;
begin
  select user_id into v_author from public.forum_posts where id = new.post_id;
  if v_author is not null and v_author <> new.user_id then
    perform public.forum_award_reward(
      v_author,
      'interaction',
      'post_like:' || new.post_id::text || ':' || new.user_id::text,
      new.user_id
    );
    perform public.forum_award_reward(
      new.user_id,
      'interaction',
      'given_post_like:' || new.post_id::text || ':' || new.user_id::text,
      v_author
    );
  end if;
  return new;
end $$;

create or replace function public.forum_reward_post_comment()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_author uuid;
begin
  select user_id into v_author from public.forum_posts where id = new.post_id;
  if v_author is not null and v_author <> new.user_id then
    perform public.forum_award_reward(
      v_author,
      'interaction',
      'post_comment:' || new.post_id::text || ':' || new.user_id::text,
      new.user_id
    );
    perform public.forum_award_reward(
      new.user_id,
      'interaction',
      'given_post_comment:' || new.post_id::text || ':' || new.user_id::text,
      v_author
    );
  end if;
  return new;
end $$;

-- 5) 服务端定时任务：每天北京时间 00:05 自动生成当天话题（UTC 16:05）
create extension if not exists pg_cron;
create extension if not exists pg_net;

do $$
declare
  v_job bigint;
begin
  select jobid into v_job
    from cron.job
   where jobname = 'forum-daily-topic-auto'
   limit 1;
  if v_job is not null then
    perform cron.unschedule(v_job);
  end if;
  perform cron.schedule(
    'forum-daily-topic-auto',
    '5 16 * * *',
    $cron$
      select net.http_post(
        url := 'https://gqiyfwmjseurkdwahfbh.supabase.co/functions/v1/forum-topic-auto',
        headers := '{"Content-Type":"application/json","apikey":"sb_publishable_P7VRgFDQnkPTzjmY48GerQ_iUxDxafz"}'::jsonb,
        body := '{}'::jsonb
      );
    $cron$
  );
end $$;
