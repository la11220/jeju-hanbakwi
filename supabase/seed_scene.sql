-- seed_scene.sql — 내 주제 데이터: 넷플릭스·드라마 제주 촬영지 13곳
-- 001·002·003 다음에 실행합니다. (로컬 Docker 는 dev/docker-compose.yml 이 처음 켤 때 자동으로 넣습니다)
-- 내용은 시안 web/public/scene-jeju.html 의 SPOTS·WORKS·PHOTOS 를 옮긴 것입니다. 시안을 고치면 이 파일도 다시 만듭니다.
--
-- spots 테이블 칸을 이 주제에 맞춰 이렇게 씁니다. (테이블 모양은 그대로 둡니다)
--   category   = 풍경 종류 (바다 · 산 · 들 · 마을)
--   area       = 지도 구역 (제주시 서쪽 · 제주시 동쪽 · 서귀포시 서쪽 · 서귀포시 동쪽)
--   theme_tags = [작품 이름, 풍경 종류]
--   one_liner  = 《작품》 회차 / overview = 장면 설명 + 사진 팁
--   image_*    = 위키미디어 공용의 공개 라이선스 사진과 출처 (사진이 없는 곳은 null)
--   lat·lng    = 대략의 좌표 (지도에 핀을 찍을 정도. 정확한 촬영 지점은 아닙니다)
-- source 를 'scene' 으로 따로 두어 2일차 임시 데이터('sample')와 섞이지 않게 합니다.

-- 2026-12-01 재검증: 가시리(F11)·섭지코지(F13)는 《폭싹 속았수다》 촬영지라는 공식 근거를 찾지 못해 뺐습니다.
-- 예전에 넣은 DB 에서도 지웁니다. (이 두 곳의 찜도 함께 지워집니다)
delete from public.spots where source = 'scene' and source_id in ('F11', 'F13');

insert into public.spots
  (source, source_id, title, category, area, address, lat, lng, image_url, image_credit, image_source_url, overview, one_liner, theme_tags, indoor)
values
  ('scene', 'F01', '제주목관아', '마을', '제주시 서쪽', '제주특별자치도 제주시 원도심', 33.513, 126.5222, 'https://commons.wikimedia.org/wiki/Special:FilePath/Jejumok-Gwana_01.JPG?width=640', 'Abasaa · 퍼블릭 도메인', 'https://commons.wikimedia.org/wiki/File:Jejumok-Gwana_01.JPG', '8화 ''한라춘사제'' 백일장 장면. 애순이 엄마를 그리워하며 시를 써 내려가던 곳이에요. 사진 팁: 정문에서 망경루까지 이어지는 길을 가운데 두고 좌우 대칭으로 찍어 보세요. 처마 끝을 화면 위쪽 테두리처럼 걸치면 옛 관아 느낌이 살아요.', '《폭싹 속았수다》 8화 촬영지', array['폭싹 속았수다', '마을']::text[], false),
  ('scene', 'F02', '김녕해변', '바다', '제주시 동쪽', '제주특별자치도 구좌읍 김녕리', 33.5579, 126.7593, 'https://commons.wikimedia.org/wiki/Special:FilePath/%EA%B9%80%EB%85%95%EC%84%B1%EC%84%B8%EA%B8%B0%ED%95%B4%EB%B3%80.JPG?width=640', 'Bohyunlee · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:%EA%B9%80%EB%85%95%EC%84%B1%EC%84%B8%EA%B8%B0%ED%95%B4%EB%B3%80.JPG', '1화 첫머리, 민요 ''이어도 사나''와 함께 애순의 엄마 광례와 해녀들이 물질하던 바다. 3화에도 나와요. 사진 팁: 해가 높은 오전 10시~오후 2시에 물빛이 가장 맑은 옥색이에요. 몸을 낮춰 얕은 물과 하늘을 반반 담으면 색이 또렷해요.', '《폭싹 속았수다》 1·3화 촬영지', array['폭싹 속았수다', '바다']::text[], false),
  ('scene', 'F03', '세기알해변', '바다', '제주시 동쪽', '제주특별자치도 구좌읍 김녕리', 33.559, 126.7465, null, null, null, '12화, 삼달이 용필의 아버지에게 용필과 헤어질 수 없다고 애원하던 김녕 바다. 사진 팁: 빨간 등대와 멀리 풍력발전기를 한 화면에 넣어 보세요. 해 질 녘 역광에 등대를 실루엣으로 두면 드라마 장면처럼 쓸쓸한 느낌이 나요.', '《웰컴투 삼달리》 12화 촬영지', array['웰컴투 삼달리', '바다']::text[], false),
  ('scene', 'F04', '종달 마을길', '마을', '제주시 동쪽', '제주특별자치도 구좌읍 종달리', 33.4967, 126.8994, null, null, null, '14·15화, 은명이 찹쌀떡·메밀묵을 팔러 다니던 동네이자 관식과 은명이 식당 전단지를 돌리던 돌담 마을길이에요. 사진 팁: 돌담이 화면 한쪽에서 안쪽으로 길게 이어지게 대각선으로 두세요. 사람을 돌담 끝에 작게 세우면 길이 깊어 보이고, 오후의 낮은 해가 돌담 결을 살려 줘요.', '《폭싹 속았수다》 14·15화 촬영지', array['폭싹 속았수다', '마을']::text[], false),
  ('scene', 'F05', '신창 풍차해안도로', '바다', '제주시 서쪽', '제주특별자치도 한경면 신창리', 33.346, 126.178, 'https://commons.wikimedia.org/wiki/Special:FilePath/Sinchang_Windmill_Coastal_Road_10.jpg?width=640', 'Grapesurgeon · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Sinchang_Windmill_Coastal_Road_10.jpg', '13화, 기상청 사진작가가 된 삼달이 촬영하러 간 곳. 용필의 8년 동안 변치 않은 마음을 확인하던 장면이에요. 사진 팁: 서쪽 끝이라 일몰 명소예요. 바다 위 다리에 서서 풍차 줄이 사선으로 멀어지게 찍고, 해가 지면 풍차를 검은 실루엣으로 남겨 보세요.', '《웰컴투 삼달리》 13화 촬영지', array['웰컴투 삼달리', '바다']::text[], false),
  ('scene', 'F06', '도두봉', '산', '제주시 서쪽', '제주특별자치도 제주시 도두동', 33.5076, 126.4669, 'https://commons.wikimedia.org/wiki/Special:FilePath/Dodubong_04.jpg?width=640', 'Grapesurgeon · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Dodubong_04.jpg', '1화, 어린 삼달과 용필이 나란히 앉아 이륙하는 비행기를 보며 서울을 꿈꾸던 오름. 사진 팁: 정상의 나무 사이로 하늘이 둥글게 뚫린 ''키세스존''이 유명해요. 비행기가 지나갈 때 연속 촬영으로 찍으면 장면 그대로를 담을 수 있어요.', '《웰컴투 삼달리》 1화 촬영지', array['웰컴투 삼달리', '산']::text[], false),
  ('scene', 'F07', '오라동 메밀밭', '들', '제주시 서쪽', '제주특별자치도 제주시 오라동', 33.46, 126.5014, null, null, null, '16화 마지막 장면, 애순과 관식이 서로의 꿈을 이야기하며 함께 달려가던 밭이에요. 드라마에서는 노란 유채꽃이 핀 모습으로 나왔어요. 사진 팁: 실제로는 5월과 가을에 하얀 메밀꽃이 피어요(드라마 속 노란 꽃과 달라요). 바람 부는 날 몸을 낮춰 이삭을 앞에 흐리게 두고 한라산을 뒤로 담아 보세요.', '《폭싹 속았수다》 16화 촬영지', array['폭싹 속았수다', '들']::text[], false),
  ('scene', 'F08', '신도포구', '바다', '서귀포시 서쪽', '제주특별자치도 대정읍 신도리', 33.28, 126.166, null, null, null, '7화, 지찬이 해달에게 500원을 빌려 망원경으로 돌고래를 찾던 포구예요. 사진 팁: 수평선을 화면 가운데가 아니라 위쪽 3분의 1에 두면 바다가 넓어 보여요. 신도리 앞바다는 돌고래가 자주 지나가니 줌을 당겨 두세요.', '《웰컴투 삼달리》 7화 촬영지', array['웰컴투 삼달리', '바다']::text[], false),
  ('scene', 'F09', '송악산 둘레길', '산', '서귀포시 서쪽', '제주특별자치도 대정읍 상모리', 33.2005, 126.2895, 'https://commons.wikimedia.org/wiki/Special:FilePath/Songaksan.jpg?width=640', 'Lcarrion88 · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Songaksan.jpg', '15화, ''학씨 아저씨'' 상길과 영란이 헤어지기 전 마지막으로 자전거를 타던 길. 사진 팁: 둘레길 전망대에서 형제섬과 산방산을 함께 담을 수 있어요. 햇빛을 등지는 오전에 가면 바다색이 진하게 나와요.', '《폭싹 속았수다》 15화 촬영지', array['폭싹 속았수다', '산']::text[], false),
  ('scene', 'F10', '가파도', '바다', '서귀포시 서쪽', '제주특별자치도 대정읍 (운진항에서 배)', 33.172, 126.272, 'https://commons.wikimedia.org/wiki/Special:FilePath/Gapado_scenery.JPG?width=640', 'Naturehead · CC BY-SA 3.0', 'https://commons.wikimedia.org/wiki/File:Gapado_scenery.JPG', '11·12화, 영옥과 정준이 단둘이 떠난 섬 여행. 자전거를 타고 짜장면을 먹던 곳이에요. 사진 팁: 4~5월 청보리 사이 길에서 제주 본섬(한라산·산방산) 쪽을 바라보고 찍으세요. 자전거를 빌려 길 위에 세워 두면 드라마 장면이 돼요.', '《우리들의 블루스》 11·12화 촬영지', array['우리들의 블루스', '바다']::text[], false),
  ('scene', 'F12', '고성오일시장', '마을', '서귀포시 동쪽', '제주특별자치도 성산읍 고성리', 33.4459, 126.9126, null, null, null, '드라마 속 오일장 장면을 찍은 시장이에요. 옥동·호식 등 주인공들이 오가던 장터 풍경이 여기서 나왔어요(은희네 가게가 있는 시장은 서귀포 매일올레시장이라 달라요). 사진 팁: 장이 서는 날 오전에 가야 북적이는 모습을 담을 수 있어요. 상인 얼굴이 나오게 찍을 땐 먼저 양해를 구하고, 좌판의 귤·생선을 가까이 담아 보세요.', '《우리들의 블루스》 회차 확인 중 촬영지', array['우리들의 블루스', '마을']::text[], false),
  ('scene', 'F14', '성산일출봉', '산', '서귀포시 동쪽', '제주특별자치도 성산읍 성산리', 33.4581, 126.9426, 'https://commons.wikimedia.org/wiki/Special:FilePath/Seongsan_Ilchulbong_01.jpg?width=640', 'Bernard Gagnon · CC0', 'https://commons.wikimedia.org/wiki/File:Seongsan_Ilchulbong_01.jpg', '2화 등 애순과 관식의 어린 시절 제주 장면 곳곳에 비치는 봉우리. 사진 팁: 봉우리 전체를 담으려면 가까이보다 광치기해변에서 찍으세요. 썰물 때 드러나는 초록 이끼 바위를 앞에 두면 그림 같아요.', '《폭싹 속았수다》 2화 촬영지', array['폭싹 속았수다', '산']::text[], false),
  ('scene', 'F15', '오조포구', '바다', '서귀포시 동쪽', '제주특별자치도 성산읍 오조리', 33.463, 126.923, null, null, null, '1화, ''독수리 5형제''가 자주 가던 럭키편의점과 삼달리 정류장이 있던 포구(편의점은 촬영용 세트). 사진 팁: 바람 없는 이른 아침, 잔잔한 물 위에 성산일출봉이 거울처럼 비쳐요. 물가에 가까이 서서 봉우리와 반영을 위아래로 맞춰 찍어 보세요.', '《웰컴투 삼달리》 1화 촬영지', array['웰컴투 삼달리', '바다']::text[], false)
on conflict (source, source_id) do update set
  title = excluded.title, category = excluded.category, area = excluded.area, address = excluded.address,
  lat = excluded.lat, lng = excluded.lng, image_url = excluded.image_url, image_credit = excluded.image_credit,
  image_source_url = excluded.image_source_url, overview = excluded.overview, one_liner = excluded.one_liner,
  theme_tags = excluded.theme_tags, indoor = excluded.indoor, updated_at = now();

-- 방문 정보 (003_visit_info.sql 다음에 실행되어야 합니다)
-- 2026-12-01 에 한국관광공사 관광정보(TourAPI)를 옮겨 실은 자료와 운항사·언론 자료로 확인했습니다.
-- 공식 자료를 찾지 못한 곳은 needs_check 로 두고 이유를 visit_note 에 적습니다.
update public.spots s set
  road_address = v.road_address, hours = v.hours, closed_days = v.closed_days, fee = v.fee, parking = v.parking,
  visit_note = v.visit_note, visit_status = v.visit_status, visit_checked_on = date '2026-12-01', visit_sources = v.visit_sources
from (values
  ('F01', '제주특별자치도 제주시 관덕로 25', '09:00~18:00 (야간 개장은 시기마다 달라요)', '연중무휴', '어른 1,500원 · 청소년 800원 · 어린이 400원', '무료 주차', null, 'checked', array['https://www.ktriptips.com/kor/tourspot/128641']::text[]),
  ('F02', '제주특별자치도 제주시 구좌읍 구좌해안로 237', '상시 개방', '연중무휴', '무료', '주차 가능 (요금 표기 없음)', null, 'checked', array['https://www.ktriptips.com/kor/tourspot/129400']::text[]),
  ('F03', '제주특별자치도 제주시 구좌읍 김녕리 1200-5', '상시 개방', '연중무휴', '무료', '주차 가능 (요금 표기 없음)', null, 'checked', array['https://www.ktriptips.com/kor/tourspot/3097814']::text[]),
  ('F04', '제주특별자치도 제주시 구좌읍 종달논길 22', '상시 (마을길)', null, '무료', '전용 주차장 없음', '드라마 장면은 이 주소 근처의 돌담 마을길이에요. 주민이 사는 마을이니 조용히 둘러보세요.', 'checked', array['https://www.visitjeju.net/kr/themtour/view?contentsid=CNTS_300000000013461']::text[]),
  ('F05', '제주특별자치도 제주시 한경면 한경해안로 485 (신창리 1322-1)', '상시 개방', '연중무휴', null, '주차 가능 (요금 표기 없음)', null, 'checked', array['https://www.ktriptips.com/kor/tourspot/2663250']::text[]),
  ('F06', '제주특별자치도 제주시 도두항길 4-17', '상시 개방 (상황에 따라 출입 통제)', '연중무휴', '무료', '주차 가능', null, 'checked', array['https://www.ktriptips.com/kor/tourspot/2738665']::text[]),
  ('F07', '제주특별자치도 제주시 오라이동 산76', '꽃 피는 시기에만 개방 (해마다 달라요)', null, '유료 (금액은 해마다 달라요)', '주차장 있음', '촬영지 위치는 비짓제주로 확인했지만 개방 기간·입장료는 블로그 글로만 확인했어요. 12월에는 개방 기간이 아닐 가능성이 높아요.', 'needs_check', array['https://www.visitjeju.net/kr/themtour/view?contentsid=CNTS_300000000013461', 'https://www.jeju.com/blog/jeju-oradong-buckwheat']::text[]),
  ('F08', null, '상시 개방', '연중무휴', '무료', null, '포구만 따로 소개한 관광 자료가 없어 주소·주차를 확인하지 못했어요. 바로 옆(약 350m) 뿔소라공원은 주차장·화장실이 없어요.', 'needs_check', array['https://www.visitjeju.net/kr/themtour/view?contentsid=CNTS_300000000012949', 'https://www.ktriptips.com/kor/tourspot/4071128']::text[]),
  ('F09', '제주특별자치도 서귀포시 대정읍 송악관광로 421-1', '상시 개방 (둘레길)', '연중무휴', '무료', '무료 주차', '정상부는 2027년 7월 31일까지 자연휴식년으로 출입 제한이에요. 2025년 9월 해안 절벽 일부가 무너졌다는 보도가 있어 통제 구간을 현장에서 확인하세요.', 'checked', array['https://www.ktriptips.com/kor/tourspot/3013283', 'https://www.ktriptips.com/kor/tourspot/126672', 'https://www.seoul.co.kr/news/society/accident/2025/09/23/20250923500142']::text[]),
  ('F10', '제주특별자치도 서귀포시 대정읍 최남단해안로 120 (운진항)', '운진항에서 하루 여러 차례 배 (계절·날씨에 따라 바뀜)', '기상이 나쁘면 결항', '배삯은 운항사 누리집에서 확인', '운진항 주차 가능', '시간표와 예매는 운항사 누리집에서 확인하세요. 돌아오는 마지막 배를 꼭 확인하세요.', 'checked', array['https://www.ktriptips.com/kor/tourspot/2621914', 'https://wonderfulis.co.kr/boarding_guide/time/']::text[]),
  ('F12', '제주특별자치도 서귀포시 성산읍 고성오조로 93', '장날 08:00~14:00 무렵 (점포마다 달라요)', '장날(날짜 끝자리 4·9일)에만 열려요', '무료', '주차 가능 (요금 표기 없음)', null, 'checked', array['https://www.ktriptips.com/kor/shopping/132159']::text[]),
  ('F14', '제주특별자치도 서귀포시 성산읍 일출로 284-12', '11~2월 06:00~18:00 · 3·4·9·10월 05:00~19:00 · 5~8월 04:30~20:00 (매표는 1시간 전 마감)', '매월 첫째 월요일 (공휴일이면 다음 날)', '어른 5,000원 · 청소년·어린이 2,500원', '무료 주차', null, 'checked', array['https://www.ktriptips.com/kor/tourspot/126435']::text[]),
  ('F15', '제주특별자치도 서귀포시 성산읍 오조로80번길 47', '상시 개방', '연중무휴', '무료', '주차 가능 (요금 표기 없음)', null, 'checked', array['https://www.ktriptips.com/kor/tourspot/2742256']::text[])
) as v(source_id, road_address, hours, closed_days, fee, parking, visit_note, visit_status, visit_sources)
where s.source = 'scene' and s.source_id = v.source_id;
