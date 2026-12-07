-- seed_scene_add4.sql — 폭싹 속았수다 추천지 중 4곳 추가 (F46~F49)
-- 출처: 비짓제주 「폭싹 속았수다 촬영지」 안내 https://m.visitjeju.net/kr/themtour/view?contentsid=CNTS_300000000013461
-- 좌표: 신도포구·생이기정은 공식 페이지에 적힌 값(위도, 경도 순으로 읽음)을 씁니다. 나머지는 null 입니다.
-- F46 은 처음에 '도구리알'로 적었다가 공식 페이지(CNTS_000000000020929)에 맞춰 '신도포구'로 바꿨습니다.
-- seed_scene.sql 다음에 실행합니다.

insert into public.spots
  (source, source_id, title, category, area, address, lat, lng, image_url, image_credit, image_source_url, overview, one_liner, theme_tags, indoor)
values
  ('scene', 'F46', '신도포구', '바다', '서귀포시 서쪽', '제주특별자치도 서귀포시 대정읍 신도리', 33.27674612549914, 126.16972043319092,
   'https://api.cdn.visitjeju.net/photomng/imgpath/201804/30/2ed51e9a-ef2a-4322-96cb-bb7f9f85ef65.webp',
   '비짓제주(제주관광공사)', 'https://m.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000020929',
   '10화, 은명과 현숙이 싸우던 해안이 있는 곳이에요. 돌로 만든 그릇이라는 뜻의 자연 웅덩이 도구리알에 바닷물이 고여 있고, 올레 12코스가 지나가요.',
   '《폭싹 속았수다》 10화', array['폭싹 속았수다', '바다'], false),
  ('scene', 'F47', '생이기정', '바다', '제주시 서쪽', '제주특별자치도 제주시 한경면 용수리 산 60', 33.315594, 126.16737,
   'https://api.cdn.visitjeju.net/photomng/imgpath/202112/02/7c695226-343c-4f98-8843-836406daaa83.webp',
   '비짓제주(제주관광공사)', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000022681',
   '12화에서 애순과 관식이 이야기를 나누는 올레 12코스 절벽 길이에요. 당산봉 기슭을 따라 화산재 층 위로 용암이 덮인 절벽이 이어지고, 차귀도가 보여요.',
   '《폭싹 속았수다》 12화', array['폭싹 속았수다', '바다'], false),
  ('scene', 'F48', '금능포구', '바다', '제주시 서쪽', '제주특별자치도 제주시 한림읍 금능리', 33.359856, 126.24607,
   'https://api.cdn.visitjeju.net/photomng/imgpath/202112/20/582891ed-2a19-4ba8-b9ab-7ff34f4c73e2.webp',
   '비짓제주(제주관광공사)', 'https://m.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000020961',
   '14·16화에 나온 작은 포구예요. 금능해수욕장에서 걸어서 3분 거리이고, 맑은 날에는 포구 잔디밭의 정자에서 비양도가 보여요.',
   '《폭싹 속았수다》 14·16화', array['폭싹 속았수다', '바다'], false),
  ('scene', 'F49', '영락리 해안도로', '바다', '서귀포시 서쪽', '제주특별자치도 서귀포시 대정읍 영락리 2169-5', null, null,
   'https://api.cdn.visitjeju.net/photomng/imgpath/202504/07/ab446628-016f-4c83-ae10-576b892ce300.webp',
   '비짓제주(제주관광공사)', 'https://m.visitjeju.net/kr/themtour/view?contentsid=CNTS_300000000013461',
   '11·15화에서 드라마 속 버스가 달리던 대정읍 해안도로예요. 운이 좋으면 돌고래도 볼 수 있어요.',
   '《폭싹 속았수다》 11·15화', array['폭싹 속았수다', '바다'], false);
