-- 回声 · Echo 纯文字论坛（beta.7）。
-- 在 Supabase → SQL Editor 整段执行。

-- 1) 昵称
create table if not exists public.forum_profiles (
  user_id uuid primary key,
  nickname text not null,
  updated_at timestamptz not null default now()
);
alter table public.forum_profiles enable row level security;
drop policy if exists forum_profiles_read on public.forum_profiles;
create policy forum_profiles_read on public.forum_profiles for select using (true);
drop policy if exists forum_profiles_insert on public.forum_profiles;
create policy forum_profiles_insert on public.forum_profiles for insert to authenticated
  with check (auth.uid() = user_id);
drop policy if exists forum_profiles_update on public.forum_profiles;
create policy forum_profiles_update on public.forum_profiles for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
grant select on public.forum_profiles to anon, authenticated;
grant insert, update on public.forum_profiles to authenticated;
grant all on public.forum_profiles to service_role;

-- 2) 帖子
create table if not exists public.forum_posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  nickname text not null default '',
  title text not null,
  body text not null,
  month text not null,
  featured boolean not null default false,
  featured_at timestamptz,
  translation text not null default '',
  created_at timestamptz not null default now()
);
create index if not exists forum_posts_month_idx
  on public.forum_posts (month, created_at desc);
create index if not exists forum_posts_featured_idx
  on public.forum_posts (featured, featured_at desc);
alter table public.forum_posts enable row level security;
drop policy if exists forum_posts_read on public.forum_posts;
create policy forum_posts_read on public.forum_posts for select using (true);
drop policy if exists forum_posts_insert on public.forum_posts;
create policy forum_posts_insert on public.forum_posts for insert to authenticated
  with check (auth.uid() = user_id);
drop policy if exists forum_posts_owner_update on public.forum_posts;
create policy forum_posts_owner_update on public.forum_posts for update to authenticated
  using (auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc')
  with check (auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc');
drop policy if exists forum_posts_delete on public.forum_posts;
create policy forum_posts_delete on public.forum_posts for delete to authenticated
  using (auth.uid() = user_id or auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc');
grant select on public.forum_posts to anon, authenticated;
grant insert, update, delete on public.forum_posts to authenticated;
grant all on public.forum_posts to service_role;

-- 3) 评论
create table if not exists public.forum_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.forum_posts(id) on delete cascade,
  user_id uuid not null,
  nickname text not null default '',
  body text not null,
  month text not null,
  translation text not null default '',
  created_at timestamptz not null default now()
);
create index if not exists forum_comments_post_idx
  on public.forum_comments (post_id, created_at asc);
alter table public.forum_comments enable row level security;
drop policy if exists forum_comments_read on public.forum_comments;
create policy forum_comments_read on public.forum_comments for select using (true);
drop policy if exists forum_comments_insert on public.forum_comments;
create policy forum_comments_insert on public.forum_comments for insert to authenticated
  with check (auth.uid() = user_id);
drop policy if exists forum_comments_delete on public.forum_comments;
create policy forum_comments_delete on public.forum_comments for delete to authenticated
  using (auth.uid() = user_id or auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc');
grant select on public.forum_comments to anon, authenticated;
grant insert, delete on public.forum_comments to authenticated;
grant all on public.forum_comments to service_role;

-- 4) 点赞
create table if not exists public.forum_likes (
  post_id uuid not null references public.forum_posts(id) on delete cascade,
  user_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);
alter table public.forum_likes enable row level security;
drop policy if exists forum_likes_read on public.forum_likes;
create policy forum_likes_read on public.forum_likes for select using (true);
drop policy if exists forum_likes_insert on public.forum_likes;
create policy forum_likes_insert on public.forum_likes for insert to authenticated
  with check (auth.uid() = user_id);
drop policy if exists forum_likes_delete on public.forum_likes;
create policy forum_likes_delete on public.forum_likes for delete to authenticated
  using (auth.uid() = user_id);
grant select on public.forum_likes to anon, authenticated;
grant insert, delete on public.forum_likes to authenticated;
grant all on public.forum_likes to service_role;

-- 4.1) 作者专属 AI 写作建议：只有作者本人能看
create table if not exists public.forum_feedback (
  post_id uuid primary key references public.forum_posts(id) on delete cascade,
  user_id uuid not null,
  feedback text not null,
  created_at timestamptz not null default now()
);
alter table public.forum_feedback enable row level security;
drop policy if exists forum_feedback_owner_read on public.forum_feedback;
create policy forum_feedback_owner_read on public.forum_feedback
  for select to authenticated
  using (auth.uid() = user_id);
grant select on public.forum_feedback to authenticated;
grant all on public.forum_feedback to service_role;

-- 5) 昵称：默认英文单词 + 4 位数字
create or replace function public.forum_ensure_profile() returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_name text;
  v_words text[] := array['Sunny','Lucky','Maple','River','Cloud','Tiger','Ocean','Mango','Piano','Happy','Echo','Star'];
  v_hash bigint;
begin
  if v_uid is null then return null; end if;
  select nickname into v_name from public.forum_profiles where user_id = v_uid;
  if v_name is null then
    v_hash := abs(hashtext(v_uid::text)::bigint);
    v_name := v_words[(mod(v_hash, array_length(v_words, 1)) + 1)::int]
      || lpad(mod(v_hash, 10000)::text, 4, '0');
    insert into public.forum_profiles (user_id, nickname, updated_at)
      values (v_uid, v_name, now())
      on conflict (user_id) do nothing;
    select nickname into v_name from public.forum_profiles where user_id = v_uid;
  end if;
  return v_name;
end $$;
grant execute on function public.forum_ensure_profile() to authenticated;

create or replace function public.forum_set_nickname(p_nickname text) returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_name text := btrim(p_nickname);
begin
  if v_uid is null then raise exception 'not_authenticated'; end if;
  if char_length(v_name) < 2 or char_length(v_name) > 16 then
    raise exception 'invalid_nickname';
  end if;
  insert into public.forum_profiles (user_id, nickname, updated_at)
    values (v_uid, v_name, now())
    on conflict (user_id) do update
      set nickname = excluded.nickname, updated_at = now();
  update public.forum_posts set nickname = v_name where user_id = v_uid;
  update public.forum_comments set nickname = v_name where user_id = v_uid;
  return v_name;
end $$;
grant execute on function public.forum_set_nickname(text) to authenticated;

-- 6) 每月清理：只删除非精华的上月及更早帖子，评论和点赞随外键级联删除；精华帖永久保留
create or replace function public.forum_cleanup() returns void
language sql
security definer
set search_path = public
as $$
  delete from public.forum_posts
   where featured = false
     and month <> to_char(now() at time zone 'Asia/Shanghai', 'YYYY-MM');
$$;
grant execute on function public.forum_cleanup() to anon, authenticated, service_role;
