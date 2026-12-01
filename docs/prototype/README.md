# 화면 시안 — 장면 따라 제주

넷플릭스에서 볼 수 있는 제주 배경 드라마의 촬영지를 **풍경(바다·산·들)** 과 **동선(제주시 동·서, 서귀포시 동·서)** 으로 골라 보는 페이지의 시안입니다.

- 파일: [`scene-jeju.html`](scene-jeju.html) — 브라우저로 바로 열면 됩니다(서버 없이 동작).
- 실제 서비스(`web/`)가 아니라 **디자인을 정하기 위한 시안**입니다. 데이터는 파일 안에 예시로 들어 있습니다.
  실제로 옮길 때는 `AGENTS.md` 규칙대로 `docs/api.md` → 서버(`api/`) → 웹(`web/`) 순서로 만들고, 촬영지 데이터는 서버가 DB 에서 내려줍니다.
- 촬영지 정보는 언론 기사·여행 매체에 소개된 내용을 바탕으로 한 예시입니다. 서비스 전에 출처를 다시 확인해야 합니다.
- 배포용 사본은 `web/public/scene-jeju.html` 과 `web/public/img/` 입니다. 고치면 두 곳을 함께 맞춥니다.

## 사진

- 모두 [위키미디어 공용](https://commons.wikimedia.org)의 공개 라이선스 사진입니다(`docs/photo-credits.md` 와 같은 규칙).
  원본을 가로 960 × 세로 640 으로 줄이고 잘라 `img/spot-<번호>.webp` 로 저장했습니다.
- 화면에서는 사진 오른쪽 아래에 저작자와 라이선스를 보여 주고, 누르면 원본 페이지로 갑니다.
- CC BY-SA 사진은 고쳐서(줄이고 자른 것 포함) 다시 배포할 때 같은 라이선스를 따릅니다. 저장소의 다른 코드와 별개입니다.
- 그 장소를 찍은 공개 사진을 찾지 못한 6곳은 **다른 곳 사진으로 대신하지 않고** 선 그림을 둡니다.
  (세기알해변, 종달 마을길, 오라동 메밀밭, 신도포구, 고성오일시장, 오조포구)
  직접 찍은 사진이나 공공누리 1유형 사진을 찾으면 같은 이름으로 넣고 `PHOTOS` 에 한 줄 더하면 됩니다.

| 파일 | 촬영지 | 저작자 | 라이선스 | 원본 |
|---|---|---|---|---|
| `spot-1.webp` | 제주목관아 | Abasaa | 퍼블릭 도메인 | [보기](https://commons.wikimedia.org/wiki/File:Jejumok-Gwana_01.JPG) |
| `spot-2.webp` | 김녕해변(김녕성세기해변) | Bohyunlee | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:%EA%B9%80%EB%85%95%EC%84%B1%EC%84%B8%EA%B8%B0%ED%95%B4%EB%B3%80.JPG) |
| `spot-5.webp` | 신창 풍차해안도로 | Grapesurgeon | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Sinchang_Windmill_Coastal_Road_10.jpg) |
| `spot-6.webp` | 도두봉 | Grapesurgeon | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Dodubong_04.jpg) |
| `spot-9.webp` | 송악산 둘레길 | Lcarrion88 | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Songaksan.jpg) |
| `spot-10.webp` | 가파도 | Naturehead | CC BY-SA 3.0 | [보기](https://commons.wikimedia.org/wiki/File:Gapado_scenery.JPG) |
| `spot-14.webp` | 성산일출봉 | Bernard Gagnon | CC0 | [보기](https://commons.wikimedia.org/wiki/File:Seongsan_Ilchulbong_01.jpg) |

## 서버 데이터로 그리기 (2026-12-01)

웹에서 열면(`/` 또는 `/scene-jeju.html`) 시안이 같은 주소의 `/scene-data` 를 불러 **서버 DB 의 촬영지**로 다시 그립니다.

```
시안(정적 HTML) → /scene-data (web/src/app/scene-data/route.ts)
               → lib/api.ts → FastAPI GET /spots → DB(spots)
               → lib/scene.ts 로 시안 모양으로 바꿈
```

- 시안은 정적 파일이라 서버 주소(환경변수)를 모릅니다. 그래서 같은 웹 주소의 `/scene-data` 를 부르고, 서버 주소는 웹의 `NEXT_PUBLIC_API_URL` 로 정합니다. 브라우저가 FastAPI 를 직접 부르지 않으므로 CORS 설정이 필요 없습니다.
- 지도 위 자리(x, y)와 코스 순서는 화면에만 있는 값이라 **이름이 같은 촬영지**에서 이어 받습니다. DB 에만 있는 새 촬영지는 위도·경도로 대략의 자리를 계산합니다.
- 화면 위쪽 숫자 아래에 어디서 온 데이터인지 한 줄로 보여 줍니다. 서버가 꺼져 있거나 파일로 직접 열면 "서버에 연결하지 못해서…" 라고 쓰고 화면 속 데이터(`SPOTS`)로 그립니다.
- 사진은 서버가 준 주소(위키미디어 원본)를 씁니다. 서버에 닿지 못했을 때만 `img/` 의 사진을 씁니다.

## 화면 구조 (2026-12-01)

앱처럼 한 화면씩 보여 줍니다. 주소 끝의 `#works` · `#route` · `#scenery` · `#my` 로 화면을 바로 열 수 있습니다.

| 화면 | 들어가는 길 | 내용 |
|---|---|---|
| 홈 | 처음 열 때, 위쪽 로고 | 귤복이(이번 달 계절의 제주 그림 위) + 제주 소개 |
| 작품 · 동선 · 풍경 · 마이페이지 | 하단 고정 탭바 | 작품 소개 / 지역별 하루 코스 / 풍경·작품으로 고르는 촬영지 / 하트·북마크 목록 |

- **계절 그림**: 3~5월 봄(유채꽃·벚꽃·성산일출봉), 6~8월 여름(바다·수국), 9~11월 가을(오름·억새), 12~2월 겨울(눈 덮인 한라산·귤나무·동백·돌담). 수채화 그림(`img/season-spring|summer|autumn|winter.webp`, 960px webp — 사용자가 준 AI 생성 그림의 종이 가장자리를 잘라 줄임)을 보여 주고, 그림을 못 불러오면 SVG 그림(색은 `:root` 의 `--s-*` 토큰)이 대신 보입니다. 주소에 `?season=spring` 처럼 붙이면 다른 계절을 미리 볼 수 있습니다.
- **하트 · 북마크**: 하트는 마음에 든 곳, 북마크는 가 볼 곳. 북마크는 이 브라우저(localStorage)에만 저장합니다.
- **하트는 서버 찜에도 저장**합니다(2026-12-01). 구글 로그인 화면 없이 Supabase **익명 로그인**을 씁니다.
  `시안 → /scene-likes (web/src/app/scene-likes/route.ts) → 익명 세션(httpOnly 쿠키) → FastAPI /me/favorites`.
  익명 계정은 이 브라우저에 묶여 있어 다른 기기에서는 보이지 않습니다. 서버에 닿지 못하면 하트도 브라우저에만 저장하고, 다시 연결되면 그사이 누른 하트를 서버로 올립니다(서버 기준이라, 끊긴 동안 뺀 하트는 되살아납니다).

## 촬영지 재검증 (2026-12-01)

비짓제주 《폭싹 속았수다》·《웰컴투 삼달리》 테마 본문과 언론 기사로 근거가 약한 곳을 다시 확인해 15곳 → 13곳이 됐습니다.
뿔소라공원 → 바로 옆 신도포구(삼달리 7화), 종달리 논길(삼달리) → 종달 마을길(폭싹 14·15화), 오라동 → 메밀밭(폭싹 16화),
가시리·섭지코지는 촬영지 근거가 없어 뺐습니다(섭지코지 사진 `spot-13.webp` 도 지움).
