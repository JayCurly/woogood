-- 回声论坛：评论回复 + App 内消息通知（1.5.2-beta.1）
-- 在 Supabase SQL Editor 中执行，可重复执行。

-- 1) 评论支持回复（一级回复，记录被回复评论 id 与昵称快照）
alter table public.forum_comments
  add column if not exists reply_to_id uuid;
alter table public.forum_comments
  add column if not exists reply_to_nickname text not null default '';

do $$
declare
  v_constraint text;
begin
  select conname into v_constraint
    from pg_constraint
   where conrelid = 'public.forum_comments'::regclass
     and contype = 'f'
     and confrelid = 'public.forum_comments'::regclass
     and pg_get_constraintdef(oid) like '%reply_to_id%'
   limit 1;
  if v_constraint is null then
    alter table public.forum_comments
      add constraint forum_comments_reply_to_fkey
      foreign key (reply_to_id) references public.forum_comments(id) on delete set null;
  end if;
end $$;

-- 2) 消息通知表：只给收件人读/标记已读，写入由触发器完成
create table if not exists public.forum_notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  actor_id uuid not null,
  actor_nickname text not null default '',
  type text not null,
  post_id uuid references public.forum_posts(id) on delete cascade,
  comment_id uuid references public.forum_comments(id) on delete cascade,
  excerpt text not null default '',
  dedupe_key text unique,
  created_at timestamptz not null default now(),
  read_at timestamptz
);

create index if not exists forum_notifications_user_idx
  on public.forum_notifications (user_id, created_at desc);
create index if not exists forum_notifications_unread_idx
  on public.forum_notifications (user_id) where read_at is null;

alter table public.forum_notifications enable row level security;
drop policy if exists forum_notifications_read on public.forum_notifications;
create policy forum_notifications_read on public.forum_notifications
  for select to authenticated
  using (auth.uid() = user_id);
drop policy if exists forum_notifications_update on public.forum_notifications;
create policy forum_notifications_update on public.forum_notifications
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

revoke all on table public.forum_notifications from anon, authenticated;
grant select, update on public.forum_notifications to authenticated;
grant all on public.forum_notifications to service_role;

-- 3) 通知辅助函数
create or replace function public.forum_actor_nickname(
  p_user uuid,
  p_fallback text default ''
) returns text
language sql
security definer
set search_path = public
as $$
  select coalesce(
    (select nullif(btrim(nickname), '') from public.forum_profiles where user_id = p_user),
    nullif(btrim(coalesce(p_fallback, '')), ''),
    '同学'
  );
$$;

create or replace function public.forum_notify(
  p_user uuid,
  p_actor uuid,
  p_actor_nickname text,
  p_type text,
  p_post_id uuid,
  p_comment_id uuid,
  p_excerpt text,
  p_dedupe_key text default null
) returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_user is null or p_actor is null or p_user = p_actor then
    return;
  end if;
  insert into public.forum_notifications (
    user_id, actor_id, actor_nickname, type, post_id, comment_id,
    excerpt, dedupe_key, created_at, read_at
  ) values (
    p_user, p_actor,
    coalesce(nullif(btrim(coalesce(p_actor_nickname, '')), ''), '同学'),
    p_type, p_post_id, p_comment_id,
    left(coalesce(p_excerpt, ''), 120),
    p_dedupe_key, now(), null
  )
  on conflict (dedupe_key) do update
    set actor_nickname = excluded.actor_nickname,
        excerpt = excluded.excerpt,
        created_at = now(),
        read_at = null;
end $$;

revoke all on function public.forum_actor_nickname(uuid, text) from public, anon, authenticated;
revoke all on function public.forum_notify(uuid, uuid, text, text, uuid, uuid, text, text) from public, anon, authenticated;

-- 4) 点赞帖子通知
create or replace function public.forum_notify_post_like()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_author uuid;
  v_title text;
begin
  select user_id, title into v_author, v_title
    from public.forum_posts where id = new.post_id;
  if v_author is not null and v_author <> new.user_id then
    perform public.forum_notify(
      v_author,
      new.user_id,
      public.forum_actor_nickname(new.user_id, ''),
      'post_like',
      new.post_id,
      null,
      v_title,
      'post_like:' || new.post_id::text || ':' || new.user_id::text
    );
  end if;
  return new;
end $$;

create or replace function public.forum_unnotify_post_like()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  delete from public.forum_notifications
   where dedupe_key = 'post_like:' || old.post_id::text || ':' || old.user_id::text;
  return old;
end $$;

drop trigger if exists forum_likes_notify on public.forum_likes;
create trigger forum_likes_notify
  after insert on public.forum_likes
  for each row execute function public.forum_notify_post_like();
drop trigger if exists forum_likes_unnotify on public.forum_likes;
create trigger forum_likes_unnotify
  after delete on public.forum_likes
  for each row execute function public.forum_unnotify_post_like();

-- 5) 点赞评论通知
create or replace function public.forum_notify_comment_like()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_author uuid;
  v_post uuid;
  v_body text;
begin
  select user_id, post_id, body into v_author, v_post, v_body
    from public.forum_comments where id = new.comment_id;
  if v_author is not null and v_author <> new.user_id then
    perform public.forum_notify(
      v_author,
      new.user_id,
      public.forum_actor_nickname(new.user_id, ''),
      'comment_like',
      v_post,
      new.comment_id,
      v_body,
      'comment_like:' || new.comment_id::text || ':' || new.user_id::text
    );
  end if;
  return new;
end $$;

create or replace function public.forum_unnotify_comment_like()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  delete from public.forum_notifications
   where dedupe_key = 'comment_like:' || old.comment_id::text || ':' || old.user_id::text;
  return old;
end $$;

drop trigger if exists forum_comment_likes_notify on public.forum_comment_likes;
create trigger forum_comment_likes_notify
  after insert on public.forum_comment_likes
  for each row execute function public.forum_notify_comment_like();
drop trigger if exists forum_comment_likes_unnotify on public.forum_comment_likes;
create trigger forum_comment_likes_unnotify
  after delete on public.forum_comment_likes
  for each row execute function public.forum_unnotify_comment_like();

-- 6) 评论/回复通知
create or replace function public.forum_notify_comment()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_post_author uuid;
  v_post_title text;
  v_actor_nick text;
  v_parent_author uuid;
begin
  select user_id, title into v_post_author, v_post_title
    from public.forum_posts where id = new.post_id;
  v_actor_nick := coalesce(
    nullif(btrim(coalesce(new.nickname, '')), ''),
    public.forum_actor_nickname(new.user_id, '')
  );

  if new.reply_to_id is not null then
    select user_id into v_parent_author
      from public.forum_comments where id = new.reply_to_id;
    if v_parent_author is not null then
      perform public.forum_notify(
        v_parent_author,
        new.user_id,
        v_actor_nick,
        'comment_reply',
        new.post_id,
        new.id,
        new.body,
        null
      );
    end if;
  end if;

  if v_post_author is not null
     and (v_parent_author is null or v_parent_author <> v_post_author) then
    perform public.forum_notify(
      v_post_author,
      new.user_id,
      v_actor_nick,
      'post_comment',
      new.post_id,
      new.id,
      new.body,
      null
    );
  end if;
  return new;
end $$;

drop trigger if exists forum_comments_notify on public.forum_comments;
create trigger forum_comments_notify
  after insert on public.forum_comments
  for each row execute function public.forum_notify_comment();

-- 7) 月度清理继续清理旧帖，并清理 90 天前消息
create or replace function public.forum_cleanup() returns void
language sql
security definer
set search_path = public
as $$
  delete from public.forum_posts
   where featured = false
     and month <> to_char(now() at time zone 'Asia/Shanghai', 'YYYY-MM');
  delete from public.forum_notifications
   where created_at < now() - interval '90 days';
$$;
grant execute on function public.forum_cleanup() to anon, authenticated, service_role;

-- 8) 注销账号时一并清理相关消息
create or replace function public.forum_on_user_deleted()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  delete from public.forum_posts where user_id = old.id;
  delete from public.forum_comments where user_id = old.id;
  delete from public.forum_likes where user_id = old.id;
  delete from public.forum_comment_likes where user_id = old.id;
  delete from public.forum_feedback where user_id = old.id;
  delete from public.forum_notifications where user_id = old.id or actor_id = old.id;
  delete from public.forum_profiles where user_id = old.id;
  delete from public.forum_reward_events where user_id = old.id;
  return old;
end $$;
revoke all on function public.forum_on_user_deleted() from public, anon, authenticated;
