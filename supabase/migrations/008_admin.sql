-- 008: 관리자 화면에 필요한 것 (여행지 숨김, 사용자 목록·이용 정지)
-- Supabase 대시보드 > SQL Editor 에 통째로 붙여 넣고 실행합니다. 여러 번 실행해도 안전합니다.
-- 001 ~ 007 을 먼저 실행한 뒤에 실행합니다.

-- 1) 여행지 숨김 ------------------------------------------------------------
-- 관리자가 지우는 대신 숨깁니다. 찜·후기가 그 여행지를 가리키고 있어서 지우면 깨지기 때문입니다.
-- 숨긴 곳은 일반 목록·상세에서 빠지고, 관리자 목록에서만 보입니다.
alter table public.spots add column if not exists hidden boolean not null default false;

-- 2) 사용자 목록 ------------------------------------------------------------
-- 로그인 정보(auth.users)는 Supabase 가 관리하는 곳이라 서버가 목록으로 넘겨 보기 어렵습니다.
-- 그래서 가입할 때마다 한 줄씩 따라 적는 표를 둡니다. 이용 정지 여부도 여기에 둡니다.
create table if not exists public.profiles (
  no          bigint generated always as identity unique,   -- 가입 순서 번호 (커서 페이징에 씀)
  id          uuid primary key references auth.users (id) on delete cascade,
  email       text,
  suspended   boolean not null default false,                -- true 면 찜·일정·후기를 쓸 수 없음
  created_at  timestamptz not null default now()
);

alter table public.profiles enable row level security;
revoke all on public.profiles from anon, authenticated;
grant  all on public.profiles to service_role;

-- 새로 가입하면 profiles 에 한 줄을 자동으로 넣습니다.
-- security definer: 가입 처리(auth)가 public.profiles 에 쓸 수 있도록 함수 주인의 권한으로 실행합니다.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 이 파일을 실행하기 전에 이미 가입한 사람도 넣어 줍니다.
insert into public.profiles (id, email)
select u.id, u.email from auth.users u
on conflict (id) do nothing;
