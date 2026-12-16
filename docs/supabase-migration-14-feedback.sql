-- 用户反馈与反馈奖励（beta.3）。
-- 在 Supabase → SQL Editor 整段执行。

-- 1) 发布者可配置的反馈奖励积分（默认 5 分，0 表示关闭）
alter table public.app_config
  add column if not exists feedback_bonus int not null default 5;

-- 2) 每日积分里单独记录反馈奖励，避免发布者调整基础积分时把它覆盖掉
alter table public.free_credits
  add column if not exists bonus int not null default 0;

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
  v_balance int;
begin
  update public.free_credits
     set bonus = bonus + greatest(p_amount, 0),
         granted = granted + greatest(p_amount, 0),
         updated_at = now()
   where user_id = p_user and day = p_day
   returning granted - used into v_balance;
  return coalesce(greatest(v_balance, 0), 0);
end $$;

grant execute on function public.free_credits_reward(uuid, date, int) to service_role;

-- 3) 用户反馈表：只有发布者能读，写入由 Edge Function 用 service_role 完成
create table if not exists public.user_feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  email text not null default '',
  category text not null default 'other',
  content text not null,
  platform text not null default '',
  app_version text not null default '',
  day date not null,
  rewarded int not null default 0,
  created_at timestamptz not null default now()
);
create index if not exists user_feedback_created_idx
  on public.user_feedback (created_at desc);
create index if not exists user_feedback_user_day_idx
  on public.user_feedback (user_id, day);

alter table public.user_feedback enable row level security;

drop policy if exists user_feedback_owner_read on public.user_feedback;
create policy user_feedback_owner_read on public.user_feedback
  for select to authenticated
  using (auth.uid() = 'f20685c9-5155-4342-800f-627dee8ce1dc');

grant select on public.user_feedback to authenticated;
grant all on public.user_feedback to service_role;
