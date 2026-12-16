-- 回声论坛增强 + 积分电池（beta.8）。
-- 在 Supabase → SQL Editor 整段执行；可重复执行。

-- 1) 发布者可配置：电池容量、首次发帖奖励、互动奖励、每日互动奖励次数
-- 第一次加电池容量时，默认取「每日基础 + 活跃奖励」，保留原来每天能拿到的总额。
do $$
begin
  if not exists (
    select 1 from information_schema.columns
     where table_schema = 'public'
       and table_name = 'app_config'
       and column_name = 'battery_cap'
  ) then
    alter table public.app_config
      add column battery_cap int not null default 30;
    update public.app_config
       set battery_cap = greatest(daily_base + active_bonus, 0)
     where id = 'main';
  end if;
end $$;
alter table public.app_config
  add column if not exists first_post_bonus int not null default 10;
alter table public.app_config
  add column if not exists interaction_bonus int not null default 5;
alter table public.app_config
  add column if not exists interaction_daily_limit int not null default 3;

-- 2) 积分电池拆分记录：基础积分 / 活跃奖励 / 额外奖励
alter table public.free_credits
  add column if not exists opened boolean not null default true;
alter table public.free_credits
  add column if not exists base_granted int not null default 0;
alter table public.free_credits
  add column if not exists active_amount int not null default 0;

do $$
declare
  v_active int;
begin
  select coalesce(active_bonus, 10) into v_active
    from public.app_config where id = 'main';
  v_active := coalesce(v_active, 10);
  update public.free_credits
     set active_amount = least(v_active, greatest(granted - bonus, 0))
   where active_granted = true and active_amount = 0;
  update public.free_credits
     set base_granted = greatest(granted - bonus - active_amount, 0)
   where base_granted = 0 and granted > 0;
end $$;

-- 3) 帖子可编辑：记录编辑时间；只允许作者通过 RPC 改标题和正文
alter table public.forum_posts
  add column if not exists updated_at timestamptz;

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
  if char_length(v_body) < 1 or char_length(v_body) > 1000 then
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

-- 4) 评论点赞
create table if not exists public.forum_comment_likes (
  comment_id uuid not null references public.forum_comments(id) on delete cascade,
  user_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (comment_id, user_id)
);
alter table public.forum_comment_likes enable row level security;
drop policy if exists forum_comment_likes_read on public.forum_comment_likes;
create policy forum_comment_likes_read on public.forum_comment_likes
  for select using (true);
drop policy if exists forum_comment_likes_insert on public.forum_comment_likes;
create policy forum_comment_likes_insert on public.forum_comment_likes
  for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists forum_comment_likes_delete on public.forum_comment_likes;
create policy forum_comment_likes_delete on public.forum_comment_likes
  for delete to authenticated using (auth.uid() = user_id);
grant select on public.forum_comment_likes to anon, authenticated;
grant insert, delete on public.forum_comment_likes to authenticated;
grant all on public.forum_comment_likes to service_role;

-- 5) 积分奖励记录：去重、防刷；只允许服务端/触发器访问
create table if not exists public.forum_reward_events (
  id bigserial primary key,
  user_id uuid not null,
  day date not null,
  kind text not null,
  ref_key text not null,
  actor_id uuid,
  amount int not null default 0,
  granted int not null default 0,
  created_at timestamptz not null default now(),
  unique (user_id, kind, ref_key)
);
create index if not exists forum_reward_events_user_day_idx
  on public.forum_reward_events (user_id, day, kind);
alter table public.forum_reward_events enable row level security;
revoke all on table public.forum_reward_events from anon, authenticated;
grant all on table public.forum_reward_events to service_role;

-- 6) 额外奖励（反馈/发帖/互动）按电池容量封顶，返回实际充入的分数
create or replace function public.free_credits_reward(
  p_user uuid,
  p_day date,
  p_amount int
) returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  v_cap int;
  v_balance int;
  v_add int;
begin
  select coalesce(battery_cap, 30) into v_cap
    from public.app_config where id = 'main';
  v_cap := coalesce(v_cap, 30);
  if v_cap <= 0 or p_amount <= 0 then return 0; end if;

  select granted - used into v_balance
    from public.free_credits
   where user_id = p_user and day = p_day
   for update;
  if not found then return 0; end if;

  v_add := least(
    greatest(p_amount, 0),
    greatest(v_cap - greatest(v_balance, 0), 0)
  );
  if v_add <= 0 then return 0; end if;

  update public.free_credits
     set bonus = bonus + v_add,
         granted = granted + v_add,
         updated_at = now()
   where user_id = p_user and day = p_day;
  return v_add;
end $$;
grant execute on function public.free_credits_reward(uuid, date, int)
  to service_role;

-- 7) 活跃奖励也受电池容量限制，并记录实际充入的 active_amount
create or replace function public.free_credits_active(
  p_user uuid,
  p_day date,
  p_seconds int,
  p_bonus int,
  p_threshold int
) returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  v_cap int;
  v_daily int;
  v_seconds int;
  v_active_granted bool;
  v_balance int;
  v_target_base int;
  v_target_active int;
  v_room int;
  v_add int;
begin
  select coalesce(battery_cap, 30), coalesce(daily_base, 20)
    into v_cap, v_daily
    from public.app_config where id = 'main';
  v_cap := coalesce(v_cap, 30);
  v_daily := coalesce(v_daily, 20);

  select active_seconds, active_granted
    into v_seconds, v_active_granted
    from public.free_credits
   where user_id = p_user and day = p_day
   for update;
  if not found then return 0; end if;

  v_seconds := greatest(coalesce(v_seconds, 0), p_seconds);
  if v_cap <= 0 then
    update public.free_credits
       set active_seconds = v_seconds,
           active_granted = active_granted or v_seconds >= p_threshold,
           updated_at = now()
     where user_id = p_user and day = p_day;
    return 0;
  end if;

  if not v_active_granted and v_seconds >= p_threshold then
    v_target_base := least(greatest(v_daily, 0), v_cap);
    v_target_active := least(
      greatest(p_bonus, 0),
      greatest(v_cap - v_target_base, 0)
    );
    select greatest(granted - used, 0) into v_balance
      from public.free_credits
     where user_id = p_user and day = p_day;
    v_room := greatest(v_cap - coalesce(v_balance, 0), 0);
    v_add := least(v_target_active, v_room);
    update public.free_credits
       set active_seconds = v_seconds,
           active_granted = true,
           active_amount = active_amount + v_add,
           granted = granted + v_add,
           updated_at = now()
     where user_id = p_user and day = p_day
     returning greatest(granted - used, 0) into v_balance;
    return coalesce(v_balance, 0);
  end if;

  update public.free_credits
     set active_seconds = v_seconds,
         updated_at = now()
   where user_id = p_user and day = p_day
   returning greatest(granted - used, 0) into v_balance;
  return coalesce(v_balance, 0);
end $$;
grant execute on function public.free_credits_active(uuid, date, int, int, int)
  to service_role;

-- 8) 给奖励对象准备当天积分行（opened=false，不计入今日活跃账号），再发放奖励
create or replace function public.forum_grant_reward(
  p_user uuid,
  p_day date,
  p_amount int
) returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  v_cap int;
  v_daily int;
  v_base int;
  v_added int;
begin
  if p_user is null
     or p_user = 'f20685c9-5155-4342-800f-627dee8ce1dc'::uuid then
    return 0;
  end if;
  select coalesce(battery_cap, 30), coalesce(daily_base, 20)
    into v_cap, v_daily
    from public.app_config where id = 'main';
  v_cap := coalesce(v_cap, 30);
  v_daily := coalesce(v_daily, 20);
  if v_cap <= 0 or p_amount <= 0 then return 0; end if;

  v_base := least(greatest(v_daily, 0), v_cap);
  insert into public.free_credits (
    user_id, day, granted, used, active_seconds, active_granted,
    bonus, opened, base_granted, active_amount, updated_at
  ) values (
    p_user, p_day, v_base, 0, 0, false,
    0, false, v_base, 0, now()
  )
  on conflict (user_id, day) do nothing;

  select public.free_credits_reward(p_user, p_day, p_amount) into v_added;
  return coalesce(v_added, 0);
end $$;
revoke all on function public.forum_grant_reward(uuid, date, int)
  from public, anon, authenticated;

-- 9) 统一奖励入口：首次发帖 / 收到互动（防重复 + 每日次数上限）
create or replace function public.forum_award_reward(
  p_user uuid,
  p_kind text,
  p_ref_key text,
  p_actor uuid
) returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  v_day date := (now() at time zone 'Asia/Shanghai')::date;
  v_cap int;
  v_first int;
  v_interaction int;
  v_limit int;
  v_amount int;
  v_existing int;
  v_event_id bigint;
  v_added int;
begin
  if p_user is null
     or p_user = 'f20685c9-5155-4342-800f-627dee8ce1dc'::uuid then
    return 0;
  end if;
  select coalesce(battery_cap, 30),
         coalesce(first_post_bonus, 10),
         coalesce(interaction_bonus, 5),
         coalesce(interaction_daily_limit, 3)
    into v_cap, v_first, v_interaction, v_limit
    from public.app_config where id = 'main';
  v_cap := coalesce(v_cap, 30);
  v_first := coalesce(v_first, 10);
  v_interaction := coalesce(v_interaction, 5);
  v_limit := coalesce(v_limit, 3);
  if v_cap <= 0 then return 0; end if;

  if p_kind = 'first_post' then
    v_amount := v_first;
    if v_amount <= 0 then return 0; end if;
  elsif p_kind = 'interaction' then
    v_amount := v_interaction;
    if v_amount <= 0 or v_limit <= 0 then return 0; end if;
    select count(*) into v_existing
      from public.forum_reward_events
     where user_id = p_user and day = v_day and kind = 'interaction';
    if v_existing >= v_limit then return 0; end if;
  else
    return 0;
  end if;

  insert into public.forum_reward_events (
    user_id, day, kind, ref_key, actor_id, amount
  ) values (
    p_user, v_day, p_kind, p_ref_key, p_actor, v_amount
  )
  on conflict (user_id, kind, ref_key) do nothing
  returning id into v_event_id;
  if v_event_id is null then return 0; end if;

  select public.forum_grant_reward(p_user, v_day, v_amount) into v_added;
  update public.forum_reward_events
     set granted = coalesce(v_added, 0)
   where id = v_event_id;
  return coalesce(v_added, 0);
end $$;
revoke all on function public.forum_award_reward(uuid, text, text, uuid)
  from public, anon, authenticated;

-- 10) 触发器：首次发帖、帖子被赞/被评论、评论被赞
create or replace function public.forum_reward_post_insert()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_day text := to_char(now() at time zone 'Asia/Shanghai', 'YYYY-MM-DD');
begin
  if char_length(btrim(coalesce(new.title, ''))) >= 1
     and char_length(btrim(coalesce(new.body, ''))) >= 10 then
    perform public.forum_award_reward(
      new.user_id,
      'first_post',
      'day:' || v_day,
      new.user_id
    );
  end if;
  return new;
end $$;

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
  end if;
  return new;
end $$;

create or replace function public.forum_reward_comment_like()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_author uuid;
begin
  select user_id into v_author
    from public.forum_comments
   where id = new.comment_id;
  if v_author is not null and v_author <> new.user_id then
    perform public.forum_award_reward(
      v_author,
      'interaction',
      'comment_like:' || new.comment_id::text || ':' || new.user_id::text,
      new.user_id
    );
  end if;
  return new;
end $$;

revoke all on function public.forum_reward_post_insert()
  from public, anon, authenticated;
revoke all on function public.forum_reward_post_like()
  from public, anon, authenticated;
revoke all on function public.forum_reward_post_comment()
  from public, anon, authenticated;
revoke all on function public.forum_reward_comment_like()
  from public, anon, authenticated;

drop trigger if exists forum_posts_first_reward on public.forum_posts;
create trigger forum_posts_first_reward
  after insert on public.forum_posts
  for each row execute function public.forum_reward_post_insert();

drop trigger if exists forum_likes_reward on public.forum_likes;
create trigger forum_likes_reward
  after insert on public.forum_likes
  for each row execute function public.forum_reward_post_like();

drop trigger if exists forum_comments_reward on public.forum_comments;
create trigger forum_comments_reward
  after insert on public.forum_comments
  for each row execute function public.forum_reward_post_comment();

drop trigger if exists forum_comment_likes_reward on public.forum_comment_likes;
create trigger forum_comment_likes_reward
  after insert on public.forum_comment_likes
  for each row execute function public.forum_reward_comment_like();
