-- 006: 챗봇 무료 이용 횟수 (사용자마다 센다)
-- 서버(FastAPI, 비밀 키)만 읽고 씁니다. 화면(anon/authenticated)은 접근하지 못합니다.
-- 여러 번 실행해도 안전합니다.

create table if not exists public.chat_usage (
  user_id     uuid primary key references auth.users (id) on delete cascade,
  free_used   int  not null default 0 check (free_used >= 0),
  updated_at  timestamptz not null default now()
);

alter table public.chat_usage enable row level security;
revoke all on public.chat_usage from anon, authenticated;
grant  all on public.chat_usage to service_role;

-- 무료 횟수 하나를 쓴다. 한도 미만일 때만 올리고 새 사용 횟수를 돌려준다. 한도에 닿았으면 -1.
-- 올리기를 한 문장(update ... where free_used < 한도)으로 해서, 동시에 여러 번 눌러도 한도를 넘지 않는다.
create or replace function public.consume_free_chat(p_user uuid, p_limit int)
returns int language plpgsql as $$
declare v int;
begin
  insert into public.chat_usage (user_id, free_used) values (p_user, 0) on conflict (user_id) do nothing;
  update public.chat_usage set free_used = free_used + 1, updated_at = now()
   where user_id = p_user and free_used < p_limit
   returning free_used into v;
  return coalesce(v, -1);
end $$;

-- AI 가 답하지 못했을 때 쓴 횟수를 하나 돌려준다.
create or replace function public.refund_free_chat(p_user uuid)
returns void language sql as $$
  update public.chat_usage set free_used = greatest(free_used - 1, 0), updated_at = now() where user_id = p_user;
$$;

revoke execute on function public.consume_free_chat(uuid, int), public.refund_free_chat(uuid) from public, anon, authenticated;
grant  execute on function public.consume_free_chat(uuid, int), public.refund_free_chat(uuid) to service_role;
