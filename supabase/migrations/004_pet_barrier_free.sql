-- 004_pet_barrier_free.sql — 강아지 동반 · 무장애관광지 칸 추가, 풍경 '마을' → '기타'
-- Supabase 대시보드 > SQL Editor 에서 003 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- 화면에 [강아지 동반가능] · [무장애관광지] 표시를 붙이려면 "어디서 보고 붙였는지"가 함께 있어야 합니다.
-- 그래서 참/거짓 칸 옆에 근거 주소와 짧은 안내 칸을 둡니다.
-- false 는 "안 된다"가 아니라 "확인한 자료가 없다"는 뜻이라, 화면은 true 일 때만 표시합니다.

alter table public.spots add column if not exists pet_ok              boolean not null default false;  -- 반려견 동반 가능 (공공 자료로 확인)
alter table public.spots add column if not exists pet_note            text;   -- 목줄 길이처럼 함께 알아야 할 점
alter table public.spots add column if not exists pet_source          text;   -- 근거 자료 주소
alter table public.spots add column if not exists barrier_free        boolean not null default false;  -- 비짓제주 무장애관광 목록에 있음
alter table public.spots add column if not exists barrier_free_note   text;   -- 일부 구간이 어렵다는 안내
alter table public.spots add column if not exists barrier_free_source text;   -- 근거 자료 주소

-- 풍경 탭에 '기타'를 두면서, 풍경으로 나누기 어려운 곳의 분류 이름을 '마을'에서 '기타'로 바꿉니다.
update public.spots set category = '기타' where category = '마을';
update public.spots set theme_tags = array_replace(theme_tags, '마을', '기타') where '마을' = any(theme_tags);
