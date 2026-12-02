-- 005_entry_notice.sql — 꼭 알아야 할 출입 안내 칸 추가
-- Supabase 대시보드 > SQL Editor 에서 004 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- 벵뒤굴처럼 평소에는 들어갈 수 없고 정해진 때(세계유산축전)에만 예약해서 들어가는 곳이 있습니다.
-- 방문 정보 안내(visit_note)는 접어 둔 칸 안에 있어 놓치기 쉬우니, 화면이 빨간 글씨로 바로 보여 줄
-- 짧은 안내와 그 근거 주소를 따로 둡니다. 대부분의 곳은 null(따로 알릴 것 없음)입니다.

alter table public.spots add column if not exists entry_notice        text;   -- 예: 세계유산축전 시기에만 사전예약 후 입장 가능
alter table public.spots add column if not exists entry_notice_source text;   -- 근거 자료 주소
