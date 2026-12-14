-- 积分制（beta.2）：每日免费积分、活跃奖励、全局上限。
-- 在 Supabase → SQL Editor 整段执行。
-- 客户端只读自己的记录；发放和扣减只由 Edge Function（service_role）调用。

create table if not exists public.free_credits (
  user_id uuid not null,
  day date not null,
  granted int not null default 20,
  used int not null default 0,
  active_seconds int not null default 0,
  active_granted boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);
create index if not exists free_credits_day_idx on public.free_credits (day);

alter table public.free_credits enable row level security;
drop policy if exists free_credits_read on public.free_credits;
create policy free_credits_read on public.free_credits
  for select using (auth.uid() = user_id);

grant select on public.free_credits to authenticated;
grant select, insert, update, delete on public.free_credits to service_role;

-- 原子扣减：返回扣完后的余额；-1 表示触到当天全局上限，-2 表示本人余额不足。
create or replace function public.free_credits_consume(
  p_user uuid,
  p_day date,
  p_cost int,
  p_cap int
) returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  v_balance int;
  v_total int;
begin
  select coalesce(sum(used), 0) into v_total
    from public.free_credits where day = p_day;
  if v_total + p_cost > p_cap then
    return -1;
  end if;

  update public.free_credits
     set used = used + p_cost, updated_at = now()
   where user_id = p_user and day = p_day and granted - used >= p_cost
   returning granted - used into v_balance;

  if v_balance is null then
    return -2;
  end if;
  return v_balance;
end $$;

-- 生成失败时把刚扣掉的积分退回。
create or replace function public.free_credits_refund(
  p_user uuid,
  p_day date,
  p_cost int
) returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.free_credits
     set used = greatest(used - p_cost, 0), updated_at = now()
   where user_id = p_user and day = p_day;
end $$;

-- 上报考勤秒数；满阈值且当天没领过时，加一次活跃奖励。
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
  v_credits int;
begin
  update public.free_credits
     set active_seconds = greatest(active_seconds, p_seconds),
         granted = case
           when not active_granted and greatest(active_seconds, p_seconds) >= p_threshold
             then granted + p_bonus
           else granted
         end,
         active_granted = active_granted
           or greatest(active_seconds, p_seconds) >= p_threshold,
         updated_at = now()
   where user_id = p_user and day = p_day
   returning granted - used into v_credits;

  return coalesce(v_credits, 0);
end $$;

grant execute on function public.free_credits_consume(uuid, date, int, int) to service_role;
grant execute on function public.free_credits_refund(uuid, date, int) to service_role;
grant execute on function public.free_credits_active(uuid, date, int, int, int) to service_role;
