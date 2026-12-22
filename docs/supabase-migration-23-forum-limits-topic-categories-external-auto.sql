-- 1) 帖子正文上限提高到 3000 字
create or replace function public.forum_update_post(
  p_post_id uuid,
  p_title text,
  p_body text
) returns timestamptz
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_title text := btrim(coalesce(p_title, ''));
  v_body text := btrim(coalesce(p_body, ''));
  v_now timestamptz := now();
begin
  if v_uid is null then raise exception 'not_authenticated'; end if;
  if char_length(v_title) < 1 or char_length(v_title) > 60 then
    raise exception 'invalid_title';
  end if;
  if char_length(v_body) < 1 or char_length(v_body) > 3000 then
    raise exception 'invalid_body';
  end if;
  update public.forum_posts
     set title = v_title,
         body = v_body,
         translation = '',
         updated_at = v_now
   where id = p_post_id and user_id = v_uid;
  if not found then raise exception 'not_allowed'; end if;
  delete from public.forum_feedback where post_id = p_post_id;
  return v_now;
end $$;
revoke all on function public.forum_update_post(uuid, text, text)
  from public, anon;
grant execute on function public.forum_update_post(uuid, text, text)
  to authenticated;

-- 2) 每日话题增加类别字段，用于避免最近类别重复
alter table public.forum_daily_topics
  add column if not exists category text not null default '';

-- 3) 外刊服务端自动发布配置
alter table public.app_config
  add column if not exists external_auto_enabled boolean not null default true;
alter table public.app_config
  add column if not exists external_auto_time text not null default '06:30';
alter table public.app_config
  add column if not exists external_auto_last_day text not null default '';
alter table public.app_config
  add column if not exists external_auto_last_status text not null default '';
alter table public.app_config
  add column if not exists external_auto_last_run_at timestamptz;

alter table public.app_secrets
  add column if not exists external_cron_token text not null default '';
update public.app_secrets
   set external_cron_token = md5(random()::text || clock_timestamp()::text)
     || md5(random()::text || clock_timestamp()::text)
 where id = 'ai' and external_cron_token = '';

-- 4) 定时检查是否到外刊自动发布/补全时间（北京时间由函数内判断）
create extension if not exists pg_cron;
create extension if not exists pg_net;

do $$
declare
  v_job bigint;
begin
  for v_job in
    select jobid from cron.job where jobname = 'external-posts-auto'
  loop
    perform cron.unschedule(v_job);
  end loop;
  perform cron.schedule(
    'external-posts-auto',
    '*/5 * * * *',
    $cron$
      select net.http_post(
        url := 'https://gqiyfwmjseurkdwahfbh.supabase.co/functions/v1/external-publish',
        headers := jsonb_build_object(
          'Content-Type', 'application/json',
          'x-cron-token', (select external_cron_token from public.app_secrets where id = 'ai')
        ),
        body := '{"action":"cron"}'::jsonb
      );
    $cron$
  );
end $$;
