-- 007: 촬영지 후기 (글 · 사진 주소 · 영상 링크)
-- 서버(FastAPI, 비밀 키)만 읽고 씁니다. 화면(anon/authenticated)은 표에 직접 닿지 않습니다.
-- 사진 올리기는 아직 없어서 저장소 버킷은 만들지 않습니다. 여러 번 실행해도 안전합니다.

create table if not exists public.reviews (
  id          bigint generated always as identity primary key,
  spot_id     bigint not null references public.spots (id) on delete cascade,
  user_id     uuid   not null references auth.users (id) on delete cascade,
  body        text   not null check (char_length(body) between 1 and 500),
  image_urls  text[] not null default '{}' check (cardinality(image_urls) <= 3),
  video_url   text   check (video_url is null or video_url like 'https://%'),
  created_at  timestamptz not null default now()
);

create index if not exists reviews_spot_idx on public.reviews (spot_id, created_at desc);

alter table public.reviews enable row level security;
revoke all on public.reviews from anon, authenticated;
grant  all on public.reviews to service_role;

