-- 1) 回声帖子照片：最多 3 张，保存 Storage 路径与宽高
alter table public.forum_posts
  add column if not exists images jsonb not null default '[]'::jsonb;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'forum_posts_images_limit'
  ) then
    alter table public.forum_posts
      add constraint forum_posts_images_limit
      check (jsonb_typeof(images) = 'array' and jsonb_array_length(images) <= 3);
  end if;
end $$;

-- 2) 编辑帖子时一并保存图片列表；旧的 3 参数调用传 null 时保留原图片
drop function if exists public.forum_update_post(uuid, text, text);
create or replace function public.forum_update_post(
  p_post_id uuid,
  p_title text,
  p_body text,
  p_images jsonb default null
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
  if p_images is not null then
    if jsonb_typeof(p_images) <> 'array' or jsonb_array_length(p_images) > 3 then
      raise exception 'invalid_images';
    end if;
  end if;
  update public.forum_posts
     set title = v_title,
         body = v_body,
         images = coalesce(p_images, images),
         translation = '',
         updated_at = v_now
   where id = p_post_id and user_id = v_uid;
  if not found then raise exception 'not_allowed'; end if;
  delete from public.forum_feedback where post_id = p_post_id;
  return v_now;
end $$;
revoke all on function public.forum_update_post(uuid, text, text, jsonb)
  from public, anon;
grant execute on function public.forum_update_post(uuid, text, text, jsonb)
  to authenticated;

-- 3) Supabase Storage：公开读、登录用户只管理自己目录下文件，发布者可删任意帖子的图片
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'forum-images',
  'forum-images',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "forum_images_public_read" on storage.objects;
create policy "forum_images_public_read" on storage.objects
  for select using (bucket_id = 'forum-images');

drop policy if exists "forum_images_user_insert" on storage.objects;
create policy "forum_images_user_insert" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'forum-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "forum_images_user_delete" on storage.objects;
create policy "forum_images_user_delete" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'forum-images'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc'
    )
  );

-- 4) 每天北京时间 03:00 清理未被任何帖子引用的孤儿图片
create extension if not exists pg_cron;
create extension if not exists pg_net;

do $$
declare
  v_job bigint;
begin
  for v_job in
    select jobid from cron.job where jobname = 'forum-images-cleanup'
  loop
    perform cron.unschedule(v_job);
  end loop;
  perform cron.schedule(
    'forum-images-cleanup',
    '0 19 * * *',
    $cron$
      select net.http_post(
        url := 'https://gqiyfwmjseurkdwahfbh.supabase.co/functions/v1/forum-images-cleanup',
        headers := jsonb_build_object(
          'Content-Type', 'application/json',
          'x-cron-token', (select external_cron_token from public.app_secrets where id = 'ai')
        ),
        body := '{"action":"cron"}'::jsonb
      );
    $cron$
  );
end $$;
