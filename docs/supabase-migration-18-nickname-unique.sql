-- 回声论坛昵称查重（beta.9）。
-- 在 Supabase → SQL Editor 整段执行；可重复执行。

-- 1) 清理已注销账号留下的孤儿昵称，避免占用名额
delete from public.forum_profiles p
 where not exists (select 1 from auth.users u where u.id = p.user_id);

-- 2) 已有重名昵称自动追加数字，保留最早的那个
do $$
declare
  v_rec record;
  v_candidate text;
  v_n int;
begin
  for v_rec in
    select user_id, nickname
      from (
        select p.user_id,
               p.nickname,
               row_number() over (
                 partition by lower(p.nickname)
                 order by p.updated_at asc nulls last, p.user_id asc
               ) as rn
          from public.forum_profiles p
      ) ranked
     where rn > 1
  loop
    v_n := 2;
    loop
      v_candidate := left(v_rec.nickname, 12) || v_n::text;
      exit when not exists (
        select 1 from public.forum_profiles
         where lower(nickname) = lower(v_candidate)
      );
      v_n := v_n + 1;
      if v_n > 9999 then
        v_candidate := left(v_rec.nickname, 12) || substr(md5(random()::text), 1, 4);
        exit;
      end if;
    end loop;
    update public.forum_profiles
       set nickname = v_candidate, updated_at = now()
     where user_id = v_rec.user_id;
    update public.forum_posts
       set nickname = v_candidate
     where user_id = v_rec.user_id;
    update public.forum_comments
       set nickname = v_candidate
     where user_id = v_rec.user_id;
  end loop;
end $$;

-- 3) 昵称不区分大小写唯一
create unique index if not exists forum_profiles_nickname_lower_uniq
  on public.forum_profiles (lower(nickname));

-- 3.1) 账号注销时自动清理论坛数据与昵称，释放昵称名额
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
  delete from public.forum_profiles where user_id = old.id;
  delete from public.forum_reward_events where user_id = old.id;
  return old;
end $$;
revoke all on function public.forum_on_user_deleted()
  from public, anon, authenticated;
drop trigger if exists forum_auth_user_deleted on auth.users;
create trigger forum_auth_user_deleted
  after delete on auth.users
  for each row execute function public.forum_on_user_deleted();

-- 4) 默认昵称：英文单词 + 4 位数字；冲突时自动顺延重试
create or replace function public.forum_ensure_profile() returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_name text;
  v_words text[] := array[
    'Sunny','Lucky','Maple','River','Cloud','Tiger',
    'Ocean','Mango','Piano','Happy','Echo','Star'
  ];
  v_hash bigint;
  v_try int := 0;
  v_word text;
  v_suffix int;
begin
  if v_uid is null then return null; end if;
  select nickname into v_name
    from public.forum_profiles
   where user_id = v_uid;
  if v_name is null then
    v_hash := abs(hashtext(v_uid::text)::bigint);
    loop
      v_word := v_words[(mod(v_hash + v_try, array_length(v_words, 1)) + 1)::int];
      v_suffix := mod(v_hash + v_try, 10000);
      v_name := v_word || lpad(v_suffix::text, 4, '0');
      begin
        insert into public.forum_profiles (user_id, nickname, updated_at)
          values (v_uid, v_name, now());
        exit;
      exception when unique_violation then
        v_try := v_try + 1;
        if v_try > 30000 then
          raise exception 'nickname_generation_failed';
        end if;
      end;
    end loop;
    select nickname into v_name
      from public.forum_profiles
     where user_id = v_uid;
  end if;
  return v_name;
end $$;
grant execute on function public.forum_ensure_profile() to authenticated;

-- 5) 自定义昵称：查重（不区分大小写），重名时返回 nickname_taken
create or replace function public.forum_set_nickname(p_nickname text) returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_name text := btrim(coalesce(p_nickname, ''));
  v_taken boolean;
begin
  if v_uid is null then raise exception 'not_authenticated'; end if;
  if char_length(v_name) < 2 or char_length(v_name) > 16 then
    raise exception 'invalid_nickname';
  end if;

  select exists (
    select 1 from public.forum_profiles
     where lower(nickname) = lower(v_name)
       and user_id <> v_uid
  ) into v_taken;
  if v_taken then raise exception 'nickname_taken'; end if;

  begin
    insert into public.forum_profiles (user_id, nickname, updated_at)
      values (v_uid, v_name, now())
      on conflict (user_id) do update
        set nickname = excluded.nickname, updated_at = now();
  exception when unique_violation then
    raise exception 'nickname_taken';
  end;

  update public.forum_posts set nickname = v_name where user_id = v_uid;
  update public.forum_comments set nickname = v_name where user_id = v_uid;
  return v_name;
end $$;
grant execute on function public.forum_set_nickname(text) to authenticated;
