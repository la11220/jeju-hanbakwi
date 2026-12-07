-- seed_scene.sql — 내 주제 데이터: 넷플릭스·드라마 제주 촬영지 37곳
-- 001·002·003 다음에 실행합니다. (로컬 Docker 는 dev/docker-compose.yml 이 처음 켤 때 자동으로 넣습니다)
-- 내용은 시안 web/public/scene-jeju.html 의 SPOTS·WORKS·PHOTOS 를 옮긴 것입니다. 시안을 고치면 이 파일도 다시 만듭니다.
--
-- spots 테이블 칸을 이 주제에 맞춰 이렇게 씁니다. (테이블 모양은 그대로 둡니다)
--   category   = 풍경 종류 (바다 · 산 · 오름 · 들 · 기타)
--   area       = 지도 구역 (제주시 서쪽 · 제주시 동쪽 · 서귀포시 서쪽 · 서귀포시 동쪽)
--   theme_tags = [작품 이름, 풍경 종류]
--   one_liner  = 《작품》 회차 / overview = 장면 설명 + 사진 팁
--   image_*    = 위키미디어 공용의 공개 라이선스 사진과 출처 (사진이 없는 곳은 null)
--   lat·lng    = 대략의 좌표 (지도에 핀을 찍을 정도. 정확한 촬영 지점은 아닙니다)
-- source 를 'scene' 으로 따로 두어 2일차 임시 데이터('sample')와 섞이지 않게 합니다.

-- 2026-12-01 재검증: 가시리(F11)·섭지코지(F13)는 《폭싹 속았수다》 촬영지라는 공식 근거를 찾지 못해 뺐습니다.
-- 예전에 넣은 DB 에서도 지웁니다. (이 두 곳의 찜도 함께 지워집니다)
-- 2026-12-02 범위 확장: 넷플릭스 작품 + 넷플릭스에서 볼 수 있는 다른 방송사 작품. 후보 40곳 가운데 공식 자료·언론으로
--   장면이 확인된 5곳(F16~F20)만 더했습니다. 섭지코지는 《올인》 촬영지로 다시 넣되, 지운 F13 과 섞이지 않게 새 번호 F19 를 씁니다.
-- 2026-12-07: 섭지코지(F19, 《올인》)·마라도(F35, 《무한도전》)·성산포항(F37)은 회차 근거를 찾지 못해 뺐습니다.
delete from public.spots where source = 'scene' and source_id in ('F11', 'F13', 'F19', 'F35', 'F37');

insert into public.spots
  (source, source_id, title, category, area, address, lat, lng, image_url, image_credit, image_source_url, overview, one_liner, theme_tags, indoor)
values
  ('scene', 'F01', '제주목관아', '기타', '제주시 서쪽', '제주특별자치도 제주시 원도심', 33.513, 126.5222, 'https://commons.wikimedia.org/wiki/Special:FilePath/Jejumok-Gwana_01.JPG?width=640', 'Abasaa · 퍼블릭 도메인', 'https://commons.wikimedia.org/wiki/File:Jejumok-Gwana_01.JPG', '8화 ''한라춘사제'' 백일장 장면. 애순이 엄마를 그리워하며 시를 써 내려가던 곳이에요. 사진 팁: 정문에서 망경루까지 이어지는 길을 가운데 두고 좌우 대칭으로 찍어 보세요. 처마 끝을 화면 위쪽 테두리처럼 걸치면 옛 관아 느낌이 살아요.', '《폭싹 속았수다》 8화 촬영지', array['폭싹 속았수다', '기타']::text[], false),
  ('scene', 'F02', '김녕해변', '바다', '제주시 동쪽', '제주특별자치도 구좌읍 김녕리', 33.5579, 126.7593, 'https://commons.wikimedia.org/wiki/Special:FilePath/%EA%B9%80%EB%85%95%EC%84%B1%EC%84%B8%EA%B8%B0%ED%95%B4%EB%B3%802.JPG?width=640', 'Bohyunlee · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:%EA%B9%80%EB%85%95%EC%84%B1%EC%84%B8%EA%B8%B0%ED%95%B4%EB%B3%802.JPG', '1화 첫머리, 민요 ''이어도 사나''와 함께 애순의 엄마 광례와 해녀들이 물질하던 바다. 3화에도 나와요. 사진 팁: 해가 높은 오전 10시~오후 2시에 물빛이 가장 맑은 옥색이에요. 몸을 낮춰 얕은 물과 하늘을 반반 담으면 색이 또렷해요.', '《폭싹 속았수다》 1·3화 촬영지', array['폭싹 속았수다', '바다']::text[], false),
  ('scene', 'F03', '세기알해변', '바다', '제주시 동쪽', '제주특별자치도 구좌읍 김녕리', 33.559, 126.7465, null, null, null, '12화, 삼달이 용필의 아버지에게 용필과 헤어질 수 없다고 애원하던 김녕 바다. 사진 팁: 빨간 등대와 멀리 풍력발전기를 한 화면에 넣어 보세요. 해 질 녘 역광에 등대를 실루엣으로 두면 드라마 장면처럼 쓸쓸한 느낌이 나요.', '《웰컴투 삼달리》 12화 촬영지', array['웰컴투 삼달리', '바다']::text[], false),
  ('scene', 'F04', '종달 마을길', '기타', '제주시 동쪽', '제주특별자치도 구좌읍 종달리', 33.4967, 126.8994, null, null, null, '14·15화, 은명이 찹쌀떡·메밀묵을 팔러 다니던 동네이자 관식과 은명이 식당 전단지를 돌리던 돌담 마을길이에요. 사진 팁: 돌담이 화면 한쪽에서 안쪽으로 길게 이어지게 대각선으로 두세요. 사람을 돌담 끝에 작게 세우면 길이 깊어 보이고, 오후의 낮은 해가 돌담 결을 살려 줘요.', '《폭싹 속았수다》 14·15화 촬영지', array['폭싹 속았수다', '기타']::text[], false),
  ('scene', 'F05', '신창 풍차해안도로', '바다', '제주시 서쪽', '제주특별자치도 한경면 신창리', 33.346, 126.178, 'https://commons.wikimedia.org/wiki/Special:FilePath/Sinchang_Windmill_Coastal_Road_10.jpg?width=640', 'Grapesurgeon · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Sinchang_Windmill_Coastal_Road_10.jpg', '13화, 기상청 사진작가가 된 삼달이 촬영하러 간 곳. 용필의 8년 동안 변치 않은 마음을 확인하던 장면이에요. 사진 팁: 서쪽 끝이라 일몰 명소예요. 바다 위 다리에 서서 풍차 줄이 사선으로 멀어지게 찍고, 해가 지면 풍차를 검은 실루엣으로 남겨 보세요.', '《웰컴투 삼달리》 13화 촬영지', array['웰컴투 삼달리', '바다']::text[], false),
  ('scene', 'F06', '도두봉', '오름', '제주시 서쪽', '제주특별자치도 제주시 도두동', 33.5076, 126.4669, 'https://commons.wikimedia.org/wiki/Special:FilePath/Dodubong_04.jpg?width=640', 'Grapesurgeon · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Dodubong_04.jpg', '1화, 어린 삼달과 용필이 나란히 앉아 이륙하는 비행기를 보며 서울을 꿈꾸던 오름. 사진 팁: 정상의 나무 사이로 하늘이 둥글게 뚫린 ''키세스존''이 유명해요. 비행기가 지나갈 때 연속 촬영으로 찍으면 장면 그대로를 담을 수 있어요.', '《웰컴투 삼달리》 1화 촬영지', array['웰컴투 삼달리', '오름']::text[], false),
  ('scene', 'F07', '오라동 메밀밭', '들', '제주시 서쪽', '제주특별자치도 제주시 오라동', 33.46, 126.5014, null, null, null, '16화 마지막 장면, 애순과 관식이 서로의 꿈을 이야기하며 함께 달려가던 밭이에요. 드라마에서는 노란 유채꽃이 핀 모습으로 나왔어요. 사진 팁: 실제로는 5월과 가을에 하얀 메밀꽃이 피어요(드라마 속 노란 꽃과 달라요). 바람 부는 날 몸을 낮춰 이삭을 앞에 흐리게 두고 한라산을 뒤로 담아 보세요.', '《폭싹 속았수다》 16화 촬영지', array['폭싹 속았수다', '들']::text[], false),
  ('scene', 'F08', '신도포구', '바다', '서귀포시 서쪽', '제주특별자치도 대정읍 신도리', 33.28, 126.166, null, null, null, '7화, 지찬이 해달에게 500원을 빌려 망원경으로 돌고래를 찾던 포구예요. 사진 팁: 수평선을 화면 가운데가 아니라 위쪽 3분의 1에 두면 바다가 넓어 보여요. 신도리 앞바다는 돌고래가 자주 지나가니 줌을 당겨 두세요.', '《웰컴투 삼달리》 7화 촬영지', array['웰컴투 삼달리', '바다']::text[], false),
  ('scene', 'F09', '송악산 둘레길', '산', '서귀포시 서쪽', '제주특별자치도 대정읍 상모리', 33.2005, 126.2895, 'https://commons.wikimedia.org/wiki/Special:FilePath/Songaksan.jpg?width=640', 'Lcarrion88 · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Songaksan.jpg', '15화, ''학씨 아저씨'' 상길과 영란이 헤어지기 전 마지막으로 자전거를 타던 길. 사진 팁: 둘레길 전망대에서 형제섬과 산방산을 함께 담을 수 있어요. 햇빛을 등지는 오전에 가면 바다색이 진하게 나와요.', '《폭싹 속았수다》 15화 촬영지', array['폭싹 속았수다', '산']::text[], false),
  ('scene', 'F10', '가파도', '바다', '서귀포시 서쪽', '제주특별자치도 대정읍 (운진항에서 배)', 33.172, 126.272, 'https://commons.wikimedia.org/wiki/Special:FilePath/Gapado_scenery.JPG?width=640', 'Naturehead · CC BY-SA 3.0', 'https://commons.wikimedia.org/wiki/File:Gapado_scenery.JPG', '11·12화, 영옥과 정준이 단둘이 떠난 섬 여행. 자전거를 타고 짜장면을 먹던 곳이에요. 사진 팁: 4~5월 청보리 사이 길에서 제주 본섬(한라산·산방산) 쪽을 바라보고 찍으세요. 자전거를 빌려 길 위에 세워 두면 드라마 장면이 돼요.', '《우리들의 블루스》 11·12화 촬영지', array['우리들의 블루스', '바다']::text[], false),
  ('scene', 'F12', '고성오일시장', '기타', '서귀포시 동쪽', '제주특별자치도 성산읍 고성리', 33.4459, 126.9126, null, null, null, '드라마 속 오일장 장면을 찍은 시장이에요. 옥동·호식 등 주인공들이 오가던 장터 풍경이 여기서 나왔어요(은희네 가게가 있는 시장은 서귀포 매일올레시장이라 달라요). 사진 팁: 장이 서는 날 오전에 가야 북적이는 모습을 담을 수 있어요. 상인 얼굴이 나오게 찍을 땐 먼저 양해를 구하고, 좌판의 귤·생선을 가까이 담아 보세요.', '《우리들의 블루스》 대부분 회차 등장 촬영지', array['우리들의 블루스', '기타']::text[], false),
  ('scene', 'F14', '성산일출봉', '산', '서귀포시 동쪽', '제주특별자치도 성산읍 성산리', 33.4581, 126.9426, 'https://commons.wikimedia.org/wiki/Special:FilePath/Seongsan_Ilchulbong_01.jpg?width=640', 'Bernard Gagnon · CC0', 'https://commons.wikimedia.org/wiki/File:Seongsan_Ilchulbong_01.jpg', '2화 등 애순과 관식의 어린 시절 제주 장면 곳곳에 비치는 봉우리. 사진 팁: 봉우리 전체를 담으려면 가까이보다 광치기해변에서 찍으세요. 썰물 때 드러나는 초록 이끼 바위를 앞에 두면 그림 같아요.', '《폭싹 속았수다》 2화 촬영지', array['폭싹 속았수다', '산']::text[], false),
  ('scene', 'F15', '오조포구', '바다', '서귀포시 동쪽', '제주특별자치도 성산읍 오조리', 33.463, 126.923, null, null, null, '1화, ''독수리 5형제''가 자주 가던 럭키편의점과 삼달리 정류장이 있던 포구(편의점은 촬영용 세트). 사진 팁: 바람 없는 이른 아침, 잔잔한 물 위에 성산일출봉이 거울처럼 비쳐요. 물가에 가까이 서서 봉우리와 반영을 위아래로 맞춰 찍어 보세요.', '《웰컴투 삼달리》 1화 촬영지', array['웰컴투 삼달리', '바다']::text[], false),
  ('scene', 'F16', '관음사', '기타', '제주시 서쪽', '제주특별자치도 제주시 아라동', 33.4237, 126.5581, 'https://commons.wikimedia.org/wiki/Special:FilePath/Jeju_Gwaneumsa_01.jpg?width=640', 'Grapesurgeon · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Jeju_Gwaneumsa_01.jpg', '13·14화, 로펌 식구들이 제주에서 맡은 문화재 관람료 소송의 무대 ''황지사''로 나온 절이에요. 돌부처가 늘어선 입구 길과 일주문, 경내 돌탑이 화면에 나왔어요. 사진 팁: 입구 길 가운데에 서서 양옆 돌부처 줄이 멀리 한 점으로 모이게 찍어 보세요. 한라산 중턱이라 시내보다 서늘하고 안개가 잦으니 겉옷을 챙기세요. 절이니 예불 중인 곳은 조용히 지나가요.', '《이상한 변호사 우영우》 13·14화 촬영지', array['이상한 변호사 우영우', '기타']::text[], false),
  ('scene', 'F17', '제주돌문화공원', '들', '제주시 동쪽', '제주특별자치도 조천읍 교래리', 33.4496, 126.6588, 'https://commons.wikimedia.org/wiki/Special:FilePath/Jeju_Stone_Park_02.jpg?width=640', 'Bernard Gagnon · CC0', 'https://commons.wikimedia.org/wiki/File:Jeju_Stone_Park_02.jpg', '10화, 아버지 제삿날 어린 애순이 뛰어가던 제주의 돌담길을 이곳에서 찍었어요. 사진 팁: 돌담 사이 길을 몸을 낮춰 길게 담고, 사람은 길 끝에 작게 세우면 장면처럼 보여요. 넓은 공원이라 돌담길만 보려면 안내도에서 돌담 구역을 먼저 찾아 두세요.', '《폭싹 속았수다》 10화 촬영지', array['폭싹 속았수다', '들']::text[], false),
  ('scene', 'F18', '광치기해변', '바다', '서귀포시 동쪽', '제주특별자치도 성산읍 고성리', 33.4514, 126.9234, null, null, null, '8화, 삼달과 용필이 기상청 사진전에 가며 지나가던 성산일출봉 앞 해안이에요. 사진 팁: 썰물 때 드러나는 초록 이끼 바위를 앞에 두고 성산일출봉을 뒤로 담아 보세요. 해 뜰 무렵 일출봉 옆으로 해가 올라와 일출 사진 명소예요. 바위가 미끄러우니 운동화를 신으세요.', '《웰컴투 삼달리》 8화 촬영지', array['웰컴투 삼달리', '바다']::text[], false),
  ('scene', 'F20', '용머리해안', '바다', '서귀포시 서쪽', '제주특별자치도 안덕면 사계리', 33.2316, 126.3145, 'https://commons.wikimedia.org/wiki/Special:FilePath/Cliff_at_Yongmeori_Beach_%282025-01%29_2.jpg?width=640', 'Sadopaul · CC BY 4.0', 'https://commons.wikimedia.org/wiki/File:Cliff_at_Yongmeori_Beach_%282025-01%29_2.jpg', '2화, 장욱이 경천대호에 빠진 무덕이를 찾아 헤매다 다다른 바닷가예요. 파도가 오래 깎아 낸 층층의 바위 절벽이 나와요. 사진 팁: 산방산 쪽 언덕에서 내려다보면 용의 머리 모양이 잘 보여요. 해안 길에서는 몸을 낮춰 층층이 쌓인 바위 결을 화면 가득 담아 보세요.', '《환혼》 2화 촬영지', array['환혼', '바다']::text[], false),
  ('scene', 'F21', '창꼼', '바다', '제주시 동쪽', '제주특별자치도 조천읍 북촌리', 33.552, 126.7, null, null, null, '제주 편(13·14화)에서 정명석 변호사가 옛 추억을 떠올리던 바닷가 바위예요. 창문처럼 구멍이 뚫린 바위라 ''창꼼''이라 불러요. 사진 팁: 바위 구멍 너머로 바다와 수평선을 액자처럼 담아 보세요. 다듬지 않은 현무암 길이라 미끄러우니 운동화를 신고, 어두울 때는 가지 마세요.', '《이상한 변호사 우영우》 13·14화 촬영지', array['이상한 변호사 우영우', '바다']::text[], false),
  ('scene', 'F22', '새연교', '바다', '서귀포시 서쪽', '제주특별자치도 서귀포시 서귀동', 33.2392, 126.5603, 'https://commons.wikimedia.org/wiki/Special:FilePath/Saeyeongyo_Bridge_01.jpg?width=640', 'Bernard Gagnon · CC0', 'https://commons.wikimedia.org/wiki/File:Saeyeongyo_Bridge_01.jpg', '제주 편(13·14화)에서 최수연과 권민우가 나란히 걷던 서귀포항의 다리예요. 다리의 밤 풍경도 나왔어요. 사진 팁: 해가 진 뒤 조명이 켜지면 새섬 쪽에서 돛 모양 탑을 올려다보며 찍어 보세요. 몸을 낮춰 물에 비친 불빛까지 담으면 좋아요.', '《이상한 변호사 우영우》 13·14화 촬영지', array['이상한 변호사 우영우', '바다']::text[], false),
  ('scene', 'F23', '5·16도로 숲터널', '산', '서귀포시 동쪽', '제주특별자치도 남원읍 신례리', 33.364, 126.62, null, null, null, '제주 편(13·14화)에 나온 5·16도로의 숲터널이에요. 사계절이 뚜렷한 숲길로 소개됐어요(어느 인물의 장면인지는 자료에 없어요). 사진 팁: 주차할 곳이 없는 좁은 산길이라 차를 세우지 말고 천천히 지나가며 보세요. 조수석에서 앞 유리 너머로 나무 터널이 길게 이어지게 찍으면 돼요.', '《이상한 변호사 우영우》 13·14화 촬영지', array['이상한 변호사 우영우', '산']::text[], false),
  ('scene', 'F24', '아끈다랑쉬오름', '오름', '제주시 동쪽', '제주특별자치도 구좌읍 세화리', 33.4746, 126.8315, 'https://commons.wikimedia.org/wiki/Special:FilePath/%EB%8B%A4%EB%9E%91%EC%89%AC%EC%98%A4%EB%A6%84%EC%97%90%EC%84%9C_%EB%B0%94%EB%9D%BC%EB%B3%B8_%EC%95%84%EB%81%88%EB%8B%A4%EB%9E%91%EC%89%AC%EC%98%A4%EB%A6%84.JPG?width=640', 'Commekiss · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:%EB%8B%A4%EB%9E%91%EC%89%AC%EC%98%A4%EB%A6%84%EC%97%90%EC%84%9C_%EB%B0%94%EB%9D%BC%EB%B3%B8_%EC%95%84%EB%81%88%EB%8B%A4%EB%9E%91%EC%89%AC%EC%98%A4%EB%A6%84.JPG', '조선군과 파저위가 좀비 호랑이를 쫓던 장면을 찍은 작은 오름이에요. 사진 팁: 정상의 둥근 분화구 둘레를 따라 걸으며 억새 너머로 바로 옆 다랑쉬오름을 담아 보세요. 억새는 가을이 가장 좋아요.', '《킹덤: 아신전》 스페셜 촬영지', array['킹덤: 아신전', '오름']::text[], false),
  ('scene', 'F25', '월정리 밭담테마공원 바닷가', '바다', '제주시 동쪽', '제주특별자치도 구좌읍 월정리', 33.563, 126.7794, null, null, null, '영주와 현이 남몰래 사랑을 키우던 바닷가예요. 두 사람이 앉았던 분홍 벤치가 카약 체험장 옆에 남아 있어요. 사진 팁: 분홍 벤치를 화면 한쪽에 두고 옥빛 바다를 넓게 담아 보세요. 월정리 해수욕장에서 서쪽으로 1.6km쯤 떨어져 있으니 주소로 찾아가세요.', '《우리들의 블루스》 5회 촬영지', array['우리들의 블루스', '바다']::text[], false),
  ('scene', 'F26', '소길별하', '기타', '제주시 서쪽', '제주특별자치도 애월읍 소길리', 33.43, 126.3753, null, null, null, '이효리·이상순 부부의 집이자 민박의 무대였던 곳이에요. 지금은 제주 소품을 파는 가게로 바뀌어 안을 둘러볼 수 있어요. 사진 팁: 마당에서 집 전체가 들어오게 몸을 낮춰 찍어 보세요. 운영 시간과 예약 방식이 자주 바뀌니 가기 전에 확인하세요.', '《효리네 민박》 시즌1·2 촬영지', array['효리네 민박', '기타']::text[], false),
  ('scene', 'F27', '금오름', '오름', '제주시 서쪽', '제주특별자치도 한림읍 금악리', 33.353, 126.3139, 'https://commons.wikimedia.org/wiki/Special:FilePath/Geumoreum%28%EA%B8%88%EC%98%A4%EB%A6%84%29.jpg?width=640', 'Yeon So Jeong · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Geumoreum%28%EA%B8%88%EC%98%A4%EB%A6%84%29.jpg', '이효리가 아이유를 ''Seoul'' 뮤직비디오를 찍은 오름에 데려가 노을 속에서 함께 춤추던 곳이에요. 사진 팁: 정상에서 분화구를 내려다보며 능선을 따라 찍어 보세요. 해 질 녘 서쪽 하늘이 열려 장면처럼 노을을 담을 수 있어요. 사유지 오름이니 길을 벗어나지 마세요.', '《효리네 민박》 시즌1 11화 촬영지', array['효리네 민박', '오름']::text[], false),
  ('scene', 'F28', '한담해안산책로', '바다', '제주시 서쪽', '제주특별자치도 애월읍 곽지리', 33.4591, 126.3106, 'https://commons.wikimedia.org/wiki/Special:FilePath/Jeju_Olle_Route_15-B.jpg?width=640', 'Jeju Olle Foundation · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Jeju_Olle_Route_15-B.jpg', '이효리와 아이유가 반려견과 걷다가 바위에 앉아 노을을 보던 바닷가 산책로예요. 사진 팁: 산책로가 해안을 따라 휘어지는 곳에서 길이 바다로 이어지게 담아 보세요. 해 질 녘 바위에 앉은 뒷모습을 역광으로 찍으면 장면 같아요.', '《효리네 민박》 시즌1 4화 촬영지', array['효리네 민박', '바다']::text[], false),
  ('scene', 'F29', '천왕사', '기타', '제주시 서쪽', '제주특별자치도 제주시 1100로', 33.4076, 126.4949, null, null, null, '손님이 모두 떠난 특별휴가 날, 아이유가 절에 가고 싶다고 해서 세 사람이 찾아간 한라산 기슭의 절이에요. 사진 팁: 숲에 둘러싸인 절이라 오후 햇빛이 나무 사이로 들어올 때가 좋아요. 예불 중에는 조용히 둘러보세요.', '《효리네 민박》 시즌1 8화 촬영지', array['효리네 민박', '기타']::text[], false),
  ('scene', 'F30', '제주민속오일시장', '기타', '제주시 서쪽', '제주특별자치도 제주시 도두일동', 33.4966, 126.4747, null, null, null, '특별휴가 날 세 사람이 가장 먼저 들러 종이컵 호떡을 먹던 오일장이에요. 사진 팁: 장날 오전에 가야 활기찬 모습을 담을 수 있어요. 상인 얼굴이 나올 땐 먼저 양해를 구하고, 호떡을 들고 장터를 배경으로 찍어 보세요.', '《효리네 민박》 시즌1 8화 촬영지', array['효리네 민박', '기타']::text[], false),
  ('scene', 'F31', '에브리바디빈티지', '기타', '제주시 서쪽', '제주특별자치도 제주시 원도심', 33.5105, 126.5234, null, null, null, '구제주 나들이에서 이효리가 아이유와 손님을 데려가 모자와 옷을 고르던 빈티지숍이에요. 사진 팁: 가게 안을 찍을 땐 먼저 물어보세요. 원도심 골목이라 제주목관아까지 걸어서 갈 수 있어요.', '《효리네 민박》 시즌1 10화 촬영지', array['효리네 민박', '기타']::text[], false),
  ('scene', 'F32', '봄날카페', '기타', '제주시 서쪽', '제주특별자치도 애월읍 애월리', 33.4626, 126.3099, null, null, null, '극 중 레스토랑 ''맨도롱 또똣''의 바깥 모습으로 나온 애월 바닷가 카페예요. 가게 안 장면은 따로 지은 세트에서 찍었어요. 사진 팁: 마당 그네 의자에 앉아 애월 바다를 배경으로 찍어 보세요. 해 질 무렵에 가면 바로 옆 한담해안산책로의 노을까지 함께 담을 수 있어요.', '《맨도롱 또똣》 대부분 회차 등장 촬영지', array['맨도롱 또똣', '기타']::text[], false),
  ('scene', 'F33', '비양도', '바다', '제주시 서쪽', '제주특별자치도 한림읍 비양리 (한림항에서 배)', 33.4068, 126.2276, 'https://commons.wikimedia.org/wiki/Special:FilePath/%EC%A0%9C%EC%A3%BC%EB%8F%84%20%EB%B9%84%EC%96%91%EB%8F%84%20220130.jpg?width=640', '베르니사주 · CC BY 4.0', 'https://commons.wikimedia.org/wiki/File:%EC%A0%9C%EC%A3%BC%EB%8F%84%20%EB%B9%84%EC%96%91%EB%8F%84%20220130.jpg', '주인공이 지내는 섬으로 나온 곳이에요. 포구에는 촬영을 기념하는 필름 모양 조형물이 서 있어요. 사진 팁: 배에서 내리면 포구의 《봄날》 조형물부터 찍어 보세요. 섬 전체 모습은 협재·금능 해변에서 바라볼 때 더 잘 나와요.', '《봄날》 마지막 회 촬영지', array['봄날', '바다']::text[], false),
  ('scene', 'F34', '카페 서연의집', '기타', '서귀포시 동쪽', '제주특별자치도 남원읍 위미리', 33.2694, 126.6559, null, null, null, '승민이 서연을 위해 지은 바닷가 집이에요. 촬영 뒤 철거한 세트를 영화 속 폴딩도어와 잔디 옥상을 살려 다시 지어 카페로 열었어요. 사진 팁: 1층 폴딩도어 앞에서 바다를 배경으로 찍으면 영화 속 구도가 나와요. 2층 테라스에서 위미 바다를 내려다보며 찍어도 좋아요.', '《건축학개론》 영화 촬영지', array['건축학개론', '기타']::text[], false),
  ('scene', 'F36', '벵뒤굴', '기타', '제주시 동쪽', '제주특별자치도 조천읍 선흘리', 33.4734, 126.7179, 'https://commons.wikimedia.org/wiki/Special:FilePath/%EC%A0%9C%EC%A3%BC%20%EC%84%A0%ED%9D%98%EB%A6%AC%20%EB%B2%B5%EB%92%A4%EA%B5%B4%20%283%29.jpg?width=640', '문화재청(국가유산청) · KOGL 제1유형', 'https://commons.wikimedia.org/wiki/File:%EC%A0%9C%EC%A3%BC%20%EC%84%A0%ED%9D%98%EB%A6%AC%20%EB%B2%B5%EB%92%A4%EA%B5%B4%20%283%29.jpg', '벵뒤굴 용암동굴의 일부가 넷플릭스 《킹덤》의 배경이 됐다고 기사에 나와요. 어느 시즌·어떤 장면인지는 아직 확인하지 못했어요. 사진 팁: 축전 탐험 때만 들어갈 수 있으니 안내하는 분께 사진을 찍어도 되는 구간인지 먼저 물어보세요. 동굴 안은 어두워 플래시 대신 휴대폰 야간 모드로 찍는 게 좋아요.', '《킹덤》 회차 확인 중 촬영지', array['킹덤', '기타']::text[], false),
  ('scene', 'F38', '서귀포 치유의 숲', '산', '서귀포시 서쪽', '제주특별자치도 서귀포시 호근동', 33.292, 126.5294, null, null, null, '패러글라이딩을 하다 불시착한 윤세리(손예진)가 리정혁(현빈)을 처음 만나는 비무장지대 숲 장면을 찍은 두 곳 가운데 하나예요. 사진 팁: 편백·삼나무가 곧게 선 숲길이 멀리 이어지도록 세로로 찍어 보세요. 숲이 깊어 한낮에도 어두우니 밝은 옷이 잘 나와요.', '《사랑의 불시착》 1화 촬영지', array['사랑의 불시착', '산']::text[], false),
  ('scene', 'F39', '칼다리폭포 (아라동 역사문화탐방로)', '산', '제주시 서쪽', '제주특별자치도 제주시 아라동', 33.4398, 126.562, null, null, null, '윤세리와 리정혁이 처음 만나는 숲 장면을 찍은 또 다른 곳이에요. 비짓제주는 촬영 지점을 칼다리폭포 부근으로 소개해요. 사진 팁: 한국관광공사 안내에 따르면 세리가 부딪힌 큰 나무가 아직 그 자리에 있어요. 계곡 숲길을 따라 나무와 바위가 겹치게 찍어 보세요.', '《사랑의 불시착》 1화 촬영지', array['사랑의 불시착', '산']::text[], false)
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
  ('F15', '제주특별자치도 서귀포시 성산읍 오조로80번길 47', '상시 개방', '연중무휴', '무료', '주차 가능 (요금 표기 없음)', null, 'checked', array['https://www.ktriptips.com/kor/tourspot/2742256']::text[]),
  ('F16', '제주특별자치도 제주시 산록북로 660', '09:00~18:00', '연중무휴', '무료 (체험은 따로 내요)', '주차 가능 (요금 표기 없음)', null, 'checked', array['https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000020182', 'http://www.ibulgyo.com/news/articleView.html?idxno=437279', 'https://www.ktriptips.com/kor/tourspot/126456']::text[]),
  ('F17', '제주특별자치도 제주시 조천읍 남조로 2023', '09:00~18:00 (매표는 17:00까지)', '월요일(공휴일이면 다음 평일) · 1월 1일 · 설 · 추석', '어른 5,000원 · 청소년 3,500원', null, '주차 정보는 공식 자료에서 확인하지 못했어요.', 'needs_check', array['https://www.visitjeju.net/kr/themtour/view?contentsid=CNTS_300000000013461', 'https://www.ktriptips.com/eng/culture/1909483']::text[]),
  ('F18', '제주특별자치도 서귀포시 성산읍 고성리 224-33 (지번)', '상시 개방', '연중무휴', '무료', '무료 주차', '이끼 바위는 썰물 때 드러나요. 바위가 미끄러우니 조심하세요.', 'checked', array['https://www.visitjeju.net/kr/themtour/view?contentsid=CNTS_300000000012949', 'https://www.ktriptips.com/eng/tourspot/3485912']::text[]),
  ('F20', '제주특별자치도 서귀포시 안덕면 사계리 112-3 (지번)', '09:00~17:00 (만조·기상 악화 때 통제)', '연중무휴 (통제일 있음)', '어른 2,000원 · 청소년·어린이 1,000원', '공영주차장 무료 (민영 주차장은 유료)', '물때와 날씨에 따라 출입을 자주 막아요. 가기 전에 관람 가능 여부를 확인하세요.', 'checked', array['https://english.visitkorea.or.kr/svc/whereToGo/locIntrdn/rgnContentsView.do?vcontsId=110862', 'https://www.ktriptips.com/kor/tourspot/228854']::text[]),
  ('F21', '제주특별자치도 제주시 조천읍 북촌15길 15 (북촌리 403-9)', '상시 개방', '연중무휴', '무료', null, '자료마다 주차 안내가 달라요(가능 · 없음). 바위로 가는 길은 다듬지 않은 현무암이라 미끄러워요.', 'needs_check', array['https://www.ktriptips.com/kor/tourspot/2858656', 'https://www.jejumaeil.net/news/articleView.html?idxno=318271', 'https://english.visitkorea.or.kr/svc/whereToGo/hdrdslt/hdrdsltView.do?crsSn=396342']::text[]),
  ('F22', '제주특별자치도 서귀포시 남성중로 40', '상시 개방 (날씨가 나쁘면 출입 통제)', '연중무휴', '무료', '주차 가능 (요금 표기 없음)', '해 뜰 때부터 밤 10시까지 연다는 안내도 있어요. 늦은 밤에는 확인하고 가세요.', 'checked', array['https://www.ktriptips.com/kor/tourspot/879234', 'https://english.visitkorea.or.kr/svc/whereToGo/hdrdslt/hdrdsltView.do?crsSn=396342', 'https://www.jejumaeil.net/news/articleView.html?idxno=318271']::text[]),
  ('F23', '제주특별자치도 서귀포시 남원읍 신례천로 267-110', '상시 (차가 다니는 도로)', '연중무휴', '무료', '주차 불가', '성판악휴게소에서 서귀포 쪽으로 약 2.6km 지점부터 1.2km 이어지는 좁고 굽은 길이에요. 천천히 지나가세요. 화장실은 성판악휴게소에 있어요.', 'checked', array['https://www.ktriptips.com/kor/tourspot/2740067', 'https://www.jejumaeil.net/news/articleView.html?idxno=318271', 'https://nownews.seoul.co.kr/news/newsView.php?id=20220823601006']::text[]),
  ('F24', '제주특별자치도 제주시 구좌읍 세화리 2593 (지번)', '상시 (일부 통제될 수 있어 방문 전 문의 064-740-6000)', '연중무휴', '무료', '주차 가능 (요금 표기 없음)', null, 'checked', array['https://www.ktriptips.com/kor/tourspot/2740133', 'https://www.jemin.com/news/articleView.html?idxno=731812']::text[]),
  ('F25', '제주특별자치도 제주시 구좌읍 월정리 1400-14 (지번)', '상시 (바닷가)', null, null, null, '공원의 운영·주차 정보는 공식 자료에서 찾지 못했고, 주소도 자료마다 달라요(월정서로 162). 회차는 여행 사이트에 5화로 적혀 있어 5회로 적었어요.', 'needs_check', array['https://v.daum.net/v/20220519050123088', 'https://www.ktriptips.com/kor/tourspot/1918639']::text[]),
  ('F26', '제주특별자치도 제주시 애월읍 소길남길 34-37', '공식 누리집에 12:00~17:00 과 10:30~17:30 이 함께 적혀 있어요', '일요일 또는 수요일 (안내가 엇갈려요)', '입장료 있음 (금액 확인 필요)', '마당 주차, 주차장에서 걸어서 약 3분', '촬영지였던 집이 지금은 소품 가게예요. 현장 입장과 예약제 안내가 섞여 있으니 가기 전에 꼭 확인하세요.', 'needs_check', array['https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_200000000015089', 'https://www.sogilbyeolha.com/', 'https://www.harpersbazaar.co.kr/article/64984']::text[]),
  ('F27', '제주특별자치도 제주시 한림읍 금악리 산1-1 (지번)', '상시 개방', '연중무휴', '무료', '공용 주차장', '사유지 오름이에요. 정해진 길로만 다니세요.', 'checked', array['https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000019460', 'https://v.daum.net/v/L8IFCAzjRY', 'https://www.slist.kr/news/articleView.html?idxno=19663']::text[]),
  ('F28', '제주특별자치도 제주시 애월읍 곽지리 1359 (지번)', '상시 개방', '연중무휴', '무료', '주차 가능 (요금 표기 없음)', '반려견은 목줄(2m 이하)을 하면 함께 걸을 수 있어요.', 'checked', array['https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000020159', 'https://www.ktriptips.com/kor/tourspot/2930935', 'https://www.slist.kr/news/articleView.html?idxno=19663', 'https://www.insight.co.kr/news/117093']::text[]),
  ('F29', '제주특별자치도 제주시 1100로 2528-111', null, null, null, null, '운영 시간·주차는 공식 자료에 없어요. 가기 전에 전화(064-748-8811)로 확인하세요.', 'needs_check', array['https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000022631', 'https://www.hankookilbo.com/news/article/201708132279042768']::text[]),
  ('F30', '제주특별자치도 제주시 오일장서길 26', '08:00~18:00 (장날만)', '장날(날짜 끝자리 2·7일)에만 열려요', '무료', '공영 주차장 있음', null, 'checked', array['https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500748', 'https://www.hankookilbo.com/news/article/201708132279042768', 'https://www.slist.kr/news/articleView.html?idxno=19663']::text[]),
  ('F31', '제주특별자치도 제주시 관덕로8길 31 2층', '11:00~19:00', '연중 영업 (확인 필요)', '무료', '주차 불가', '가게라 영업시간이 바뀔 수 있어요.', 'checked', array['https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_200000000008021', 'https://www.ktriptips.com/eng/shopping/4031634', 'https://www.hankookilbo.com/news/article/201708272193271550']::text[]),
  ('F32', '제주특별자치도 제주시 애월읍 애월로1길 25', '09:00~21:30 (마지막 주문 21:00)', '연중무휴', '무료 (카페라 음료 주문)', '주차 가능', 'MBC 기사는 ''애월읍의 카페''까지만 적었고 가게 이름은 다른 언론 기사에 있어요. 영업시간은 바뀔 수 있어요.', 'checked', array['https://enews.imbc.com/News/ViewAmp/135967', 'https://www.wikitree.co.kr/articles/321436', 'https://www.ktriptips.com/kor/food/3080165']::text[]),
  ('F33', '제주특별자치도 제주시 한림읍 한림해안로 146 (한림항 도선대합실)', '배 시간에 맞춰 (계절·날씨에 따라 바뀌어요)', '연중 (날씨가 나쁘면 배가 쉬어요)', '뱃삯 있음 (금액은 선사에 확인)', '한림항 주차 가능', '한림항에서 배로 약 15분이에요. 섬 안은 걸어서 돌아봐요. 배 시간은 도선대합실(064-796-7522)에 확인하세요.', 'needs_check', array['https://www.ktriptips.com/kor/tourspot/127529', 'https://www.seoul.co.kr/news/2007/02/12/20070212018004', 'https://m.seoul.co.kr/news/2024/01/19/20240119500197']::text[]),
  ('F34', '제주특별자치도 서귀포시 남원읍 위미해안로 86', '10:00~19:00 (마지막 주문 18:00)', '연중무휴', '무료 (카페라 음료 주문)', '주차 가능', '2층 잔디 공간은 운영 상황에 따라 들어갈 수 있는 범위가 달라요.', 'checked', array['https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000018357', 'https://www.tenasia.co.kr/article/2020012346664', 'https://www.ktriptips.com/kor/food/2753045']::text[]),
  ('F36', '제주특별자치도 제주시 조천읍 선흘리 365 일대', '평소 출입 불가 (세계유산축전 탐험 프로그램 때만 공개)', '평소 공개 제한', '축전 프로그램 안내 확인', null, '국가유산청이 정한 공개제한지역이라 평소에는 허가 없이 들어갈 수 없어요. 2020·2021·2025년 세계유산축전 때 사전예약 탐험 프로그램으로 공개됐어요. 2026년 축전에 들어갔는지는 확인하지 못했어요. 지도 자리는 국가유산청의 대표 좌표예요.', 'checked', array['https://www.khs.go.kr/cha/SearchKindOpenapiDt.do?ccbaKdcd=16&ccbaAsno=04900000&ccbaCtcd=50&ccbaCpno=1363904900000', 'https://www.newsis.com/view/NISX20250622_0003222361', 'https://www.mt.co.kr/policy/2021/05/04/2021050416268290585', 'https://www.fnnews.com/news/202008311409426531']::text[]),
  ('F38', '제주특별자치도 서귀포시 산록남로 2271', '4~10월 08:00~16:00 입장 · 11~3월 09:00~16:00 입장', '연중무휴 (기상특보 때 입산 통제)', '어른 1,000원 · 청소년 600원 (제주도민·어린이 등 무료)', '주차장 66대 (경형 1,000원 · 중소형 2,000원)', '사전 예약제예요(서귀포시 이티켓, 매월 1일·16일 오전 9시에 열려요). 반려견은 들어갈 수 없고, 샌들·슬리퍼로는 입장할 수 없어요.', 'checked', array['https://www.seogwipo.go.kr/healing/info/forest/forest.htm', 'https://www.seogwipo.go.kr/healing/info/forest/caution.htm', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000018311', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_200000000010773', 'https://www.biztribune.co.kr/news/articleView.html?idxno=230676']::text[]),
  ('F39', '제주특별자치도 제주시 아라1동 392-3 (아라동 역사문화탐방로)', '늘 열려 있어요', '연중무휴', '무료', '전용 주차장 없음', '칼다리폭포로 바로 가는 중간 출입구가 있어요(비짓제주 안내). 지도 자리는 비짓제주 삼의악트레킹코스 좌표로 대략 잡았어요. 숲길이라 운동화를 신으세요.', 'needs_check', array['https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_200000000010773', 'https://english.visitkorea.or.kr/svc/contents/contentsView.do?vcontsId=187126', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000021516']::text[])
) as v(source_id, road_address, hours, closed_days, fee, parking, visit_note, visit_status, visit_sources)
where s.source = 'scene' and s.source_id = v.source_id;
-- 2026-12-02 에 더한 16곳(F16~F31)은 그날 확인했습니다.
-- F21~F31: 《효리네 민박》(웨이브·티빙)과 우영우(창꼼·새연교·숲터널)·아신전(아끈다랑쉬오름)·블루스(월정리) 촬영지.
-- F32~F35: 'OTT 촬영지 40선' 문서에서 근거를 찾은 4곳 — 맨도롱 또똣(봄날카페)·봄날(비양도)·건축학개론(서연의집)·무한도전(마라도).
-- F36~F39: 킹덤(벵뒤굴 — 평소 출입 불가)·우리들의 블루스(성산포항 경매)·사랑의 불시착(치유의 숲·아라동 칼다리폭포).
update public.spots set visit_checked_on = date '2026-12-02'
where source = 'scene' and source_id >= 'F16';

-- 강아지 동반 · 무장애관광지 (004 칸). 2026-12-02 에 비짓제주에서 확인했습니다.
--   강아지: 관광지 쪽에 #반려동물동반입장 태그가 있는 곳만 true. 없으면 false(= 확인한 자료가 없음).
--   무장애: 「모두를 위한 제주(무장애)」 무장애 시설 제공 관광지 목록이나 무장애 추천코스에 든 곳.
--           도두봉·금오름은 추천코스에 있지만 코스 글이 "이 곳을 제외하면 이동이 편하다"고 적어 넣지 않았어요.
update public.spots set pet_ok = false, pet_note = null, pet_source = null,
  barrier_free = false, barrier_free_note = null, barrier_free_source = null
where source = 'scene';
update public.spots s set
  pet_ok = v.pet_ok, pet_note = v.pet_note, pet_source = v.pet_source,
  barrier_free = v.barrier_free, barrier_free_note = v.barrier_free_note, barrier_free_source = v.barrier_free_source
from (values
  ('F02', true, null, 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500083', false, null, null),
  ('F05', true, null, 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_200000000007676', true, '비짓제주 무장애 목록에는 ''신창~차귀해안도로''로 올라 있어요.', 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500403'),
  ('F06', true, null, 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500143', false, null, null),
  ('F09', false, null, null, true, '비짓제주 무장애 목록에는 ''송악산''으로 올라 있어요. 둘레길 어느 구간까지 편한지는 현장 안내를 확인하세요.', 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500378'),
  ('F14', false, null, null, true, '보장구를 쓰면 동암사 옆 경사로와 주 출입 접근로가 가팔라요. 초입 경사로와 일부 관람로는 도움이 필요하고, 정상까지는 계단이에요.', 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500349'),
  ('F15', false, null, null, true, '무장애 추천코스(같이가치 제주여행 05)에 들어 있어요. 일부 관람로는 난간이 부족하고, 만조 때 관람로 초입에 바닷물이 얕게 들어와요. 전용 주차장은 없어요.', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_200000000011138'),
  ('F17', false, null, null, true, '돌담길 탐방로는 크고 작은 돌길이라 보장구를 쓰면 도움이 필요해요. 주차장과 입구가 멀어 입구에서 먼저 내리는 게 좋아요.', 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500547'),
  ('F18', true, null, 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000018413', true, null, 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000018413'),
  ('F20', false, null, null, true, null, 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500471'),
  ('F22', false, null, null, true, '다리 경사가 가팔라 휠체어는 동행자의 도움이 필요해요.', 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500312'),
  ('F28', true, '목줄(2m 이하)을 해 주세요.', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000020159', true, '무장애 추천코스(같이가치 제주여행 08)에 ''한담해변''으로 들어 있어요. 주 출입구 경사로가 가팔라 휠체어는 주의가 필요해요.', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_200000000011141'),
  ('F30', false, null, null, true, null, 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500748')
) as v(source_id, pet_ok, pet_note, pet_source, barrier_free, barrier_free_note, barrier_free_source)
where s.source = 'scene' and s.source_id = v.source_id;

-- 출입 안내 (005 칸). 화면이 장소 이름 아래에 빨간 글씨로 바로 보여 줍니다.
--   벵뒤굴은 국가유산청 공개제한지역이라 평소에는 들어갈 수 없고, 세계유산축전 때 사전예약 프로그램으로만 공개됐어요.
update public.spots set entry_notice = null, entry_notice_source = null where source = 'scene';
update public.spots set entry_notice = '세계유산축전 시기에만 사전예약 후 입장 가능', entry_notice_source = 'https://www.newsis.com/view/NISX20250622_0003222361'
where source = 'scene' and source_id = 'F36';

-- 2026-12-04 《재혼 황후》(디즈니+) 추가: 공식 안내 자료의 회차 표 기준. 위치·좌표는 대략이며 ⏳ 확인 필요.
-- 제주돌문화공원(F17)에는 새 장면 설명만 덧붙이고(이미 있으면 다시 붙이지 않음), 나머지 6곳은 새 행으로 넣습니다.
update public.spots set overview = overview || ' 《재혼 황후》 4화(보물찾기 장면)와 7~8화 장면의 배경으로도 나왔어요.'
  where source = 'scene' and source_id = 'F17' and overview not like '%재혼 황후%';

insert into public.spots
  (source, source_id, title, category, area, address, lat, lng, image_url, image_credit, image_source_url, overview, one_liner, theme_tags, indoor)
values
  ('scene', 'F40', '효돈천 (물고랑소)', '기타', '서귀포시 동쪽', '제주특별자치도 서귀포시 효돈동 일대', 33.2535, 126.6080, null, null, null, '1·3화, 나비에와 소비에슈의 어린 시절을 회상하는 장면의 맑은 계곡이에요(하례리 물고랑소).', '《재혼 황후》 1·3화 촬영지', array['재혼 황후', '기타']::text[], false),
  ('scene', 'F41', '물영아리오름', '오름', '서귀포시 동쪽', '제주특별자치도 서귀포시 남원읍 일대', 33.3375, 126.6000, null, null, null, '1·3화 제주 풍경 장면에 나온 오름이에요.', '《재혼 황후》 1·3화 촬영지', array['재혼 황후', '오름']::text[], false),
  ('scene', 'F42', '천미천', '기타', '서귀포시 서쪽', '제주특별자치도 서귀포시 일대', 33.2468, 126.5455, null, null, null, '4화 보물찾기 에피소드의 계곡·자연 하천 배경이에요. 나비에와 하인리가 야외 보물찾기를 한 곳이에요.', '《재혼 황후》 4화 촬영지', array['재혼 황후', '기타']::text[], false),
  ('scene', 'F43', '쌍룡굴 (한림공원)', '기타', '제주시 서쪽', '제주특별자치도 제주시 한림읍 한림로 300 (한림공원)', 33.4129, 126.2640, null, null, null, '5~6화, 구금되었던 하인리와 나비에가 서왕국으로 탈출하는 비밀통로 장면의 용암동굴이에요.', '《재혼 황후》 5·6화 촬영지', array['재혼 황후', '기타']::text[], false),
  ('scene', 'F44', '상효원', '기타', '서귀포시 서쪽', '제주특별자치도 서귀포시 일대', 33.2530, 126.5100, null, null, null, '5~6화, 숲속 추격전 장면의 배경이에요.', '《재혼 황후》 5·6화 촬영지', array['재혼 황후', '기타']::text[], false),
  ('scene', 'F45', '렛츠런팜제주목장', '들', '제주시 서쪽', '제주특별자치도 (위치 확인 필요)', 33.4000, 126.3500, null, null, null, '7~8화, 황실 마필이 이동하는 목장 배경이에요. 재혼 서사가 전개되는 대화 장면도 여기서 나와요.', '《재혼 황후》 7·8화 촬영지', array['재혼 황후', '들']::text[], false)
on conflict (source, source_id) do update set
  title = excluded.title, category = excluded.category, area = excluded.area, address = excluded.address,
  lat = excluded.lat, lng = excluded.lng, overview = excluded.overview, one_liner = excluded.one_liner,
  theme_tags = excluded.theme_tags, indoor = excluded.indoor, updated_at = now();

-- 2026-12-04 보강: 제주 돌문화공원(=설문대할망전시관, 조천읍 남조로 2023, 09:00~18:00, 064-710-7762)에 4·8화 물장오리 장면을,
-- 렛츠런팜제주목장(한국마사회 종마 목장)에 소개 내용을 더합니다. 각 문장은 한 번만 붙습니다.
update public.spots set overview = overview || ' 4·8화 ''물장오리 야외공연장''에서 나비에가 하인리에게 속마음을 고백하는 장면도 이곳(설문대할망전시관)에서 찍었어요.'
  where source = 'scene' and source_id = 'F17' and overview not like '%물장오리%';
update public.spots set overview = overview || ' 한국마사회가 운영하는 종마(씨수말) 목장이에요. 3~10월 주말 트랙터 마차 투어가 있고, 여름에는 해바라기 꽃밭과 한라산 전망대를 볼 수 있어요. 교배시즌에는 출입이 전면 금지되니 방문 전에 문의하세요.'
  where source = 'scene' and source_id = 'F45' and overview not like '%종마%';

-- 2026-12-04 렛츠런팜제주목장(=렛츠런파크 제주) 정보: 공식 페이지(park.kra.co.kr) 기준. 사용자가 준 polle 주소(조천읍 남조로 1660)와 달라 공식 주소를 씀.
update public.spots set address = '제주특별자치도 제주시 애월읍 평화로 2144',
  overview = overview || ' 운영시간: 공원 시설 11:30~17:00 (주간경마 금·토·일 입장 9:30, 야간경마 기간은 별도 공지). 문의: 고객센터 1566-3333 (화~일 09~18시, 월·공휴일 휴무). 입장료: 경마일 2,000원(현금만), 비경마일 무료.'
  where source = 'scene' and source_id = 'F45' and overview not like '%1566-3333%';
