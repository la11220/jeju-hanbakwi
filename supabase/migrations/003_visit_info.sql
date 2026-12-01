-- 003_visit_info.sql — 방문 정보 칸 추가
-- Supabase 대시보드 > SQL Editor 에서 002 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- 촬영지를 "예시"에서 "확인된 정보"로 하나씩 바꾸려면, 실제 주소·운영 시간·휴무일·주차와 함께
-- "언제, 무엇을 보고 확인했는지"를 같이 남겨야 합니다. 그래야 오래된 정보를 다시 살펴볼 수 있어요.

alter table public.spots add column if not exists road_address     text;    -- 찾아갈 실제 주소 (address 는 지역 표시용 짧은 주소)
alter table public.spots add column if not exists hours            text;    -- 운영 시간. 예: "09:00~18:00", "상시 개방"
alter table public.spots add column if not exists closed_days      text;    -- 휴무일. 예: "연중무휴"
alter table public.spots add column if not exists fee              text;    -- 입장료. 예: "무료"
alter table public.spots add column if not exists parking          text;    -- 주차. 예: "무료 주차장"
alter table public.spots add column if not exists visit_note       text;    -- 출입 통제·계절 개방처럼 꼭 알아야 할 점
alter table public.spots add column if not exists visit_status     text;    -- checked(확인함) · needs_check(확인 더 필요) · null(아직 안 봄)
alter table public.spots add column if not exists visit_checked_on date;    -- 마지막으로 확인한 날
alter table public.spots add column if not exists visit_sources    text[] not null default '{}';  -- 확인에 쓴 자료 주소

-- 정해진 값만 들어가게 합니다. (오타로 화면이 엉뚱하게 보이지 않게)
alter table public.spots drop constraint if exists spots_visit_status_check;
alter table public.spots add constraint spots_visit_status_check
  check (visit_status is null or visit_status in ('checked', 'needs_check'));
