-- W5-T3-A: Rate limiting (حدود الطلبات)
-- شغّل الملف كله في Supabase > SQL Editor

-- جدول العدّادات: RLS مفعّلة ومفيش أي policy، يعني محدش يقراه أو يكتب فيه من المتصفح
create table if not exists public.rate_limits (
  user_id      uuid        not null,
  route        text        not null,
  window_start timestamptz not null,
  count        int         not null default 0,
  primary key (user_id, route, window_start)
);
alter table public.rate_limits enable row level security;

-- بتزوّد العدّاد وترجّع هل الطلب مسموح ولا لأ
create or replace function public.check_rate_limit(
  p_user uuid, p_route text, p_max int, p_window_seconds int
) returns table (allowed boolean, remaining int, retry_after int)
language plpgsql
set search_path = ''
as $$
declare
  v_start timestamptz;
  v_count int;
begin
  v_start := to_timestamp(floor(extract(epoch from now()) / p_window_seconds) * p_window_seconds);

  insert into public.rate_limits as rl (user_id, route, window_start, count)
  values (p_user, p_route, v_start, 1)
  on conflict (user_id, route, window_start)
  do update set count = rl.count + 1
  returning rl.count into v_count;

  -- تنظيف دوري للعدّادات القديمة (مرة كل ~100 طلب)
  if random() < 0.01 then
    delete from public.rate_limits where window_start < now() - interval '2 days';
  end if;

  return query select
    v_count <= p_max,
    greatest(p_max - v_count, 0),
    greatest(ceil(extract(epoch from (v_start + make_interval(secs => p_window_seconds) - now())))::int, 1);
end;
$$;

-- السيرفر فقط (service_role) يقدر ينادي الدالة
revoke execute on function public.check_rate_limit(uuid, text, int, int) from public, anon, authenticated;
grant  execute on function public.check_rate_limit(uuid, text, int, int) to service_role;
