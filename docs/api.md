# API 명세 — 제주 한 바퀴

웹(Next.js)과 앱(Flutter)이 함께 쓰는 약속입니다. 서버(FastAPI)는 이 문서대로 응답합니다.

- 로컬 주소: `http://localhost:8000` (안드로이드 에뮬레이터에서는 `http://10.0.2.2:8000`)
- 직접 눌러 보기: `http://localhost:8000/docs`
- 모든 응답은 JSON, 오류는 `{ "detail": "설명" }`
- 로그인이 필요한 주소는 `Authorization: Bearer <Supabase 액세스 토큰>` 헤더가 있어야 하고, 없거나 틀리면 `401`

## 자료 모양

### Spot (관광지)

```json
{
  "id": 1,
  "title": "성산일출봉",
  "category": "산",
  "area": "서귀포시 동쪽",
  "address": "제주특별자치도 성산읍 성산리",
  "lat": 33.4581,
  "lng": 126.9426,
  "image_url": "https://commons.wikimedia.org/wiki/Special:FilePath/Seongsan_Ilchulbong_01.jpg?width=640",
  "image_credit": "Bernard Gagnon · CC0",
  "image_source_url": "https://commons.wikimedia.org/wiki/File:Seongsan_Ilchulbong_01.jpg",
  "overview": "장면 설명. 사진 팁: 찍는 요령",
  "one_liner": "《폭싹 속았수다》 2화 촬영지",
  "theme_tags": ["폭싹 속았수다", "산"],
  "indoor": false,
  "road_address": "제주특별자치도 서귀포시 성산읍 일출로 284-12",
  "hours": "11~2월 06:00~18:00 · 3·4·9·10월 05:00~19:00 · 5~8월 04:30~20:00 (매표는 1시간 전 마감)",
  "closed_days": "매월 첫째 월요일 (공휴일이면 다음 날)",
  "fee": "어른 5,000원 · 청소년·어린이 2,500원",
  "parking": "무료 주차장",
  "visit_note": null,
  "visit_status": "checked",
  "visit_checked_on": "2026-12-01",
  "visit_sources": ["https://www.ktriptips.com/kor/tourspot/126435"],
  "pet_ok": false,
  "pet_note": null,
  "pet_source": null,
  "barrier_free": true,
  "barrier_free_note": "보장구를 쓰면 동암사 옆 경사로와 주 출입 접근로가 가팔라요. 초입 경사로와 일부 관람로는 도움이 필요하고, 정상까지는 계단이에요.",
  "barrier_free_source": "https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500349",
  "entry_notice": null,
  "entry_notice_source": null
}
```

- **방문 정보**(`road_address` ~ `visit_sources`)는 촬영지를 "예시"에서 "확인된 정보"로 하나씩 바꾸기 위한 칸입니다. 모두 `null`(목록은 `[]`)일 수 있습니다.
  - `road_address`: 찾아갈 실제 주소. (`address` 는 지역 표시용 짧은 주소로 그대로 둡니다)
  - `hours` · `closed_days` · `fee` · `parking`: 운영 시간 · 휴무일 · 입장료 · 주차. 출처에 없으면 `null` → 화면은 "자료 없음".
  - `visit_note`: 출입 통제, 계절 개방처럼 꼭 알아야 할 점.
  - `visit_status`: `checked`(공공 자료로 확인함) · `needs_check`(공식 자료를 찾지 못해 확인이 더 필요함) · `null`(아직 살펴보지 않음).
  - `visit_checked_on`: 마지막으로 확인한 날(`YYYY-MM-DD`). `visit_sources`: 확인에 쓴 자료 주소 목록.
- **강아지 동반**(`pet_ok` · `pet_note` · `pet_source`): 비짓제주 관광지 쪽에 `#반려동물동반입장` 태그가 있거나 공공 자료에 반려견 동반이 적혀 있으면 `pet_ok: true` 와 그 자료 주소(`pet_source`)를 둡니다. 자료가 없으면 `false` 입니다(= "안 된다"가 아니라 "확인한 자료가 없다"). 화면은 `true` 일 때만 **[강아지 동반가능]** 표시를 붙입니다.
- **무장애관광지**(`barrier_free` · `barrier_free_note` · `barrier_free_source`): 비짓제주 「모두를 위한 제주(무장애)」의 무장애 시설 제공 관광지 목록이나 무장애 추천코스에 들어 있으면 `true` 입니다. 일부 구간이 어렵다는 안내가 있으면 `barrier_free_note` 에 적습니다. 화면은 `true` 일 때 **[무장애관광지]** 표시를 붙입니다.
- **출입 안내**(`entry_notice` · `entry_notice_source`): 평소 출입이 막혀 정해진 때에만 예약해서 들어갈 수 있는 곳처럼, 가기 전에 꼭 알아야 할 짧은 안내와 그 근거 주소입니다(예: 벵뒤굴 "세계유산축전 시기에만 사전예약 후 입장 가능"). 대부분 `null` 입니다. 값이 있으면 화면은 장소 이름 아래에 **빨간 글씨**로 바로 보여 줍니다.
- `image_url` 은 `null` 일 수 있습니다(화면은 대체 그림을 보여 줍니다). 값이 있으면 항상 `http` 로 시작하는 완성된 주소입니다. 우리 서버에 있는 사진은 요청이 들어온 서버 주소가 앞에 붙어 옵니다(예: `http://localhost:8000/photos/S001.jpg`, 에뮬레이터에서는 `http://10.0.2.2:8000/photos/S001.jpg`).
- `image_credit` 은 사진의 저작자와 라이선스입니다(예: `"홍길동 · CC BY-SA 4.0"`). 값이 있으면 **상세 화면의 사진 아래에 반드시 보여 줍니다.** `image_source_url` 이 있으면 그 글자를 원본 쪽으로 가는 링크로 만듭니다. 둘 다 `null` 일 수 있습니다.
- 이 저장소의 주제는 **넷플릭스·드라마 제주 촬영지**입니다. 관광지 칸을 그대로 쓰되 뜻을 이렇게 맞춥니다.
- `category`: 풍경 종류 — 바다 · 산 · 오름 · 들 · 기타 (기타 = 관아·절·시장·가게·마을길처럼 풍경으로 나누기 어려운 곳. 예전 값 `마을` 은 `기타` 로 바꿨습니다)
- `area`: 지도 구역 — 제주시 서쪽 · 제주시 동쪽 · 서귀포시 서쪽 · 서귀포시 동쪽
- `theme_tags`: `[작품 이름, 풍경 종류]` (작품: 폭싹 속았수다 · 우리들의 블루스 · 웰컴투 삼달리 · 낙원의 밤 · 킹덤: 아신전 · 수리남 · 이상한 변호사 우영우 · 환혼 · 효리네 민박 · 맨도롱 또똣 · 봄날 · 건축학개론 · 킹덤 · 사랑의 불시착. 넷플릭스 작품과 넷플릭스·티빙·웨이브 등에서 볼 수 있는 작품)
- `one_liner`: 《작품》 회차 / `overview`: 장면 설명 + 사진 팁
- `lat`·`lng`: 지도에 핀을 찍을 정도의 대략 좌표입니다(정확한 촬영 지점이 아님)

### Itinerary (일정)

```json
[
  {
    "day": 1,
    "date": "2026-12-01",
    "weather": "비",
    "items": [
      { "time": "오전", "spot_id": 12, "title": "아쿠아플라넷 제주", "reason": "비가 와도 즐길 수 있는 실내 코스" }
    ]
  }
]
```

- `time`: 오전 · 점심 · 오후 · 저녁
- `date`, `weather` 는 `null` 일 수 있습니다.

## 주소 목록

| 방법 | 주소 | 로그인 | 설명 |
|---|---|---|---|
| GET | `/health` | - | `{ "status": "ok" }` |
| GET | `/status` | - | 무엇이 연결됐는지 (운영 확인용) |
| GET | `/meta` | - | 화면에서 쓰는 선택지 |
| GET | `/spots` | - | 관광지 목록 |
| GET | `/spots/{id}` | - | 관광지 한 곳 (없으면 404) |
| GET | `/weather` | - | 제주시·서귀포시 오늘부터 7일 날씨 + 강풍 참고 표시 + 기상청 제주 특보 |
| POST | `/agent/plan` | - | AI 일정 짜기 |
| GET | `/me` | 필요 | 로그인한 사용자 |
| GET | `/me/favorites` | 필요 | 찜한 관광지 목록 |
| POST | `/me/favorites` | 필요 | 찜 추가 |
| DELETE | `/me/favorites/{spot_id}` | 필요 | 찜 삭제 |
| GET | `/me/trips` | 필요 | 저장한 일정 목록 |
| POST | `/me/trips` | 필요 | 일정 저장 |
| DELETE | `/me/trips/{id}` | 필요 | 일정 삭제 |

### GET /status

배포한 뒤 문제가 생기면 가장 먼저 여는 주소입니다. 키 값은 나오지 않고 "있다/없다"만 나옵니다.

```json
{ "database": "ok", "spots": 68, "ai": "ai", "login": "on", "photos": 55 }
```

- `database`: `ok` 또는 `error`(DB 주소·키가 틀렸거나 테이블이 없음). `error` 면 `spots` 는 `null`.
- `spots`: 관광지 수. `0` 이면 데이터를 아직 넣지 않은 것.
- `ai`: `ai`(AI 키가 있어 AI 로 일정을 짬) 또는 `rule`(키가 없어 규칙으로만 짬).
- `login`: `on` 또는 `off`(Supabase 설정이 비어 있음).
- `photos`: 서버에 들어 있는 사진 수.

### GET /meta

```json
{
  "themes": ["폭싹 속았수다", "우리들의 블루스", "웰컴투 삼달리", "낙원의 밤", "킹덤: 아신전", "수리남", "이상한 변호사 우영우", "환혼", "효리네 민박", "맨도롱 또똣", "봄날", "건축학개론", "킹덤", "사랑의 불시착"],
  "areas": ["제주시 서쪽", "제주시 동쪽", "서귀포시 서쪽", "서귀포시 동쪽"],
  "categories": ["바다", "산", "오름", "들", "기타"]
}
```

### GET /spots

쿼리(모두 선택):

| 이름 | 예 | 뜻 |
|---|---|---|
| `q` | `폭포` | 이름·한 줄 소개에서 찾기 |
| `theme` | `바다` | 테마 태그 하나 |
| `area` | `동부` | 지역 |
| `category` | `관광지` | 분류 |
| `indoor` | `true` / `false` | 실내 / 실외 |
| `cursor` | `12` | 이어 받기 위치. 앞 쪽 응답의 `next_cursor` 값을 그대로 넣습니다. 처음에는 넣지 않습니다. |
| `size` | `20` | 한 번에 받는 개수(1~50, 기본 20) |

응답:

```json
{ "items": [ Spot + like_count, ... ], "next_cursor": 12 }
```

- `like_count` 는 그 촬영지를 하트(찜)한 사람 수입니다. 목록에서만 붙고, 상세(`/spots/{id}`)에는 없습니다.
- `items` 는 번호(id) 순서입니다. `next_cursor` 는 다음 묶음이 있으면 마지막 촬영지 번호, 없으면 `null` 입니다.
- `next_cursor` 가 `null` 이면 끝입니다. 전체 개수는 주지 않습니다.
- 숨긴 촬영지는 목록에서 빠집니다.

### GET /weather

```json
{
  "rainy_today": true,
  "message": "오늘 제주는 비 소식이 있어요. 실내 코스를 추천해요.",
  "advisories": [
    { "area": "제주시", "date": "2026-12-05", "kind": "wind", "level": "caution", "text": "강풍 주의 (최대 풍속 15.2m/s)" }
  ],
  "kma_ok": true,
  "kma_alerts": [
    {
      "kind": "강풍", "level": "주의보", "area": "제주도(추자도)",
      "issued_at": "2026-12-07 08:00", "effective_at": "2026-12-07 09:00", "release_note": "8일 오전(09시~12시)",
      "text": "강풍 주의보 · 제주도(추자도) · 12/07 09:00 발효 · 해제예고 8일 오전(09시~12시)"
    }
  ],
  "areas": [
    {
      "area": "제주시",
      "days": [
        { "date": "2026-12-01", "label": "비", "icon": "rain", "temp_min": 8.1, "temp_max": 12.4, "rain_prob": 80, "wind_max": 9.3, "gust_max": 16.0 }
      ]
    },
    { "area": "서귀포시", "days": [ ... ] }
  ]
}
```

- `icon`: `sun` · `cloud` · `rain` · `snow` · `fog`
- `days` 는 오늘(접속일)부터 7일. 풍속·돌풍 단위는 m/s. `wind_max` 는 하루 최대 풍속, `gust_max` 는 하루 최대 돌풍.
- `advisories`: 7일 안에서 강풍 기준을 넘는 날만 담습니다(지역·날짜별 한 건). `level`: `caution`(주의) · `warning`(경보). 없으면 `[]`.
- ⚠️ `advisories` 는 **예보 값으로 계산한 참고 표시**입니다. 기상청이 발표한 공식 특보가 아니므로 화면에 "공식 특보는 기상청에서 확인" 문구를 함께 보입니다.
  - 기준: 하루 최대 풍속 14m/s 이상 `caution`, 21m/s 이상 `warning` (기상청 육상 강풍 기준을 따름)
- `kma_alerts`: **기상청이 발표해 지금 발효·예고 중인 제주 관련 특보**(강풍·풍랑·호우·대설 등, 육상과 바다, 예비특보 포함). 없으면 `[]`.
  - `level`: `주의보` · `경보` · `예비`(예비특보). `release_note` 는 해제예고가 있을 때만(없으면 `null`).
  - `text` 는 화면에 그대로 보이는 한 줄 문구입니다. 해당지역에 "제주도"가 들어간 줄만 담습니다(여러 해역이 한 줄이면 제주도 쪽만).
  - 출처는 기상청 날씨누리 '기상특보' 공개 페이지(`weather.go.kr/w/wnuri-fct/weather/warning.do`)이고, 서버가 5분 동안 모아 둡니다. 표 모양이 바뀌어 읽지 못하면 `kma_ok` 가 `false`, `kma_alerts` 는 `[]` 입니다. 이때 화면은 "없음"이 아니라 "불러오지 못함 · 기상청에서 확인" 으로 보입니다.
- 날씨 서비스가 응답하지 않으면 `503`. (특보만 실패하면 날씨는 그대로 `200`)

### POST /agent/plan

요청:

```json
{ "message": "부모님과 2박 3일, 많이 걷지 않는 코스", "days": 2, "companions": "부모님", "start_date": "2026-12-01" }
```

- `message` 필수(1~500자). `days` 1~3(기본 2). `companions`, `start_date` 는 선택.

응답:

```json
{
  "mode": "ai",
  "answer": "짧은 설명 글",
  "itinerary": [ ... Itinerary ... ],
  "sources": [ Spot, ... ]
}
```

- `mode`: `ai`(AI 가 짠 일정) 또는 `rule`(AI 를 쓸 수 없을 때 규칙으로 짠 일정). 화면은 `rule` 일 때 "간단 추천" 표시를 붙입니다.
- `sources` 는 일정에 나온 관광지입니다. 일정의 `spot_id` 는 항상 `sources` 안에 있습니다.
- 하루 안의 항목은 오전 → 점심 → 오후 → 저녁 순으로 옵니다.
- 글에서 말한 관광지는 먼저 넣습니다(규칙 방식은 하루 3곳까지). 다 넣지 못하면 `answer` 에 넣지 못한 곳을 적어 줍니다.

### POST /chat

챗봇. **로그인이 필요합니다**(`Authorization: Bearer <토큰>`, 구글·익명 모두). 대화는 서버에 저장하지 않습니다. (화면이 이전 대화를 `history` 로 함께 보냅니다)

이용 한도 — 무분별한 호출을 막기 위한 규칙입니다.
- 사람마다 **무료 3번**(`CHAT_FREE_LIMIT`)까지 서버의 Gemini 키로 답합니다. 횟수는 DB(`chat_usage`)에 사용자별로 세고, AI 가 답하지 못한 요청은 횟수에서 빼 줍니다.
- 그 뒤에는 **본인의 Gemini API 키**를 `X-Gemini-Key` 헤더로 보내면 계속 쓸 수 있습니다. 이 키는 한도에 세지 않고, 서버는 저장하거나 기록하지 않습니다. (그 요청의 Gemini 호출에만 씁니다)
- 사용자마다 1분에 10번까지만 부를 수 있습니다(`CHAT_RATE_PER_MINUTE`). 서버 한 대 안에서 세는 값이라 여러 대로 늘리면 대수만큼 느슨해집니다.

요청:

```json
{ "message": "바다 보기 좋은 곳 알려 줘", "history": [ { "role": "user", "text": "안녕" }, { "role": "model", "text": "안녕하세요!" } ] }
```

- `message` 필수(1~500자). `history` 는 선택(최대 20개, 서버는 최근 10개만 씀). `role` 은 `user` 또는 `model`, `text` 는 1~2000자.
- 헤더 `X-Gemini-Key`(선택): 본인의 키. 20~100자의 영문·숫자·`-`·`_` 만.

응답:

```json
{ "answer": "김녕해변을 추천해요.", "spots": [ Spot, ... ], "free_left": 2, "own_key": false }
```

- `spots` 는 답에서 추천한 관광지(최대 5개)입니다. **이 사이트 DB 에 있는 곳만** 담기고, AI 가 지어낸 번호는 버립니다. 추천할 곳이 없으면 빈 배열.
- `free_left`: 남은 무료 횟수. 본인 키로 쓴 요청이면 `null`, `own_key` 는 `true`.
- 제주 여행과 상관없는 질문은 AI 가 정중히 거절합니다.

오류 — `detail` 은 `{ "code": ..., "message": ... }` 모양입니다.

| 상태 | code | 뜻 |
|---|---|---|
| 401 | (글자) | 로그인이 없거나 만료 |
| 429 | `free_limit_reached` | 무료 3번을 다 씀 → 본인 키를 넣어야 함 |
| 429 | `rate_limited` | 1분에 너무 많이 부름 |
| 400 | `bad_key` | 보낸 본인 키를 Gemini 가 받아 주지 않음 |
| 503 | `unavailable` | 서버 키가 없거나 AI 가 답하지 못함 |

### GET /chat/usage

로그인 필요. 챗봇을 열 때 남은 무료 횟수를 보여 주려고 부릅니다.

```json
{ "free_limit": 3, "free_used": 1, "free_left": 2 }
```

### GET /me

```json
{ "id": "사용자 UUID", "email": "user@example.com" }
```

- 로그인은 구글 로그인 또는 **Supabase 익명 로그인**입니다. 서버는 둘을 구분하지 않고 토큰으로 사용자를 확인합니다.
- 익명 로그인 사용자는 `email` 이 `null` 입니다. 그 브라우저에만 묶여 있어 다른 기기에서는 같은 사람이 아닙니다.
- 웹(my-jeju)은 구글 로그인 화면 없이 익명 로그인으로 하트를 찜에 저장합니다(북마크는 브라우저에만).

### 찜

- `GET /me/favorites` → `[ Spot, ... ]` (최근에 찜한 순)
- `POST /me/favorites` 요청 `{ "spot_id": 12 }` → `201` `{ "spot_id": 12 }` (이미 찜했어도 201, 없는 관광지면 404)
- `DELETE /me/favorites/12` → `204` (본문 없음)

### 저장한 일정

- `GET /me/trips` → `[ { "id": 3, "title": "부모님과 제주", "itinerary": [ ... ], "created_at": "2026-12-01T03:00:00+00:00" } ]`
- `POST /me/trips` 요청 `{ "title": "부모님과 제주", "itinerary": [ ... ] }` → `201` 저장된 일정
- `DELETE /me/trips/3` → `204` (내 일정이 아니면 404)

## 후기 (촬영지 후기)

촬영지마다 사람들이 쓴 후기입니다. 글·사진·영상 링크를 함께 올릴 수 있어요. 누구나 읽고, 쓰기·지우기는 로그인(익명 포함)한 사람만 합니다.

### 후기 자료 모양

```json
{
  "id": 7,
  "spot_id": 12,
  "body": "노을이 정말 예뻤어요.",
  "image_urls": ["https://.../storage/v1/object/public/review-images/USER/abc.jpg"],
  "video_url": "https://youtu.be/xxxx",
  "created_at": "2026-12-07T03:00:00+00:00",
  "mine": true
}
```

- `body` 1~500자. `image_urls` 는 최대 3장이며, `POST /reviews/images` 로 **본인이 올린** 사진 주소만 받습니다. `video_url` 은 `https://` 로 시작하는 유튜브(youtube.com·youtu.be)·비메오 주소만 받습니다(영상 파일 직접 올리기는 아직 없음).
- `mine` 은 지금 요청한 사람이 쓴 후기인지. 읽기만 할 때(로그인 없음)는 `false`.

### 후기 주소

- `GET /spots/12/reviews` → `[ 후기, ... ]` (최근 순, 최대 50건, 없는 촬영지면 404)
- `POST /spots/12/reviews` 요청 `{ "body": "...", "image_urls": [...], "video_url": null }` → `201` 저장된 후기. 로그인 필요, 형식이 틀리면 `422`.
- `DELETE /reviews/7` → `204`. 내 후기가 아니면 `404`(남의 후기는 지울 수 없음). 후기에 붙은 사진 파일도 저장소에서 함께 지웁니다(사진 정리가 실패해도 후기 삭제는 `204`).
- `POST /reviews/images` (multipart, 필드 `file`) → `201` `{ "url": "..." }`. 로그인 필요. jpg·png·webp, 5MB 이하(아니면 `422`). 사진은 공개 버킷 `review-images` 의 `사용자번호/무작위이름` 에 저장됩니다(`009_review_images.sql`).

## 관리자 주소

서버 환경변수 `ADMIN_EMAILS`(쉼표 구분)에 적힌 이메일로 로그인한 사람만 씁니다. 토큰이 없으면 `401`, 로그인은 했지만 관리자가 아니면 `403`. 화면에서 메뉴를 숨기는 것은 편의일 뿐이고, 막는 일은 서버가 합니다. 지우는 주소는 없습니다. 여행지는 숨기고 사용자는 정지합니다(둘 다 되돌릴 수 있음).

### 관리자 확인

- `GET /admin/me` → `200` `{ "id": "...", "email": "..." }`. 관리자가 아니면 `403`. 화면이 관리자 메뉴를 보여도 되는지 여기로 확인합니다.

### 관리자 여행지

- `GET /admin/spots?q=&hidden=&cursor=&size=20` → `{ "items": [ AdminSpot, ... ], "next_cursor": 12 }`. 숨긴 곳도 함께 옵니다. `q` 는 이름·한 줄 소개에서 찾고, `hidden=true` 면 숨긴 곳만, `hidden=false` 면 보이는 곳만. 끝이면 `next_cursor` 는 `null`.
- AdminSpot 은 Spot 에 `hidden`(숨김 여부)이 더해진 모양입니다.
- `POST /admin/spots` → `201` AdminSpot. 필수는 `title`(1~60자), `category`, `area`. 선택은 `address`, `one_liner`, `overview`, `theme_tags`(5개까지), `indoor`, `lat`·`lng`(둘 다 또는 둘 다 없음), `image_url`, `image_credit`, `image_source_url`. 제주 바깥 좌표·빈 제목·정해 둔 목록 밖의 값은 `422` 와 안내 문장(`detail`).
- `PATCH /admin/spots/{id}` → 고친 뒤의 AdminSpot. 보낸 칸만 고칩니다. `{ "hidden": true }` 로 숨기고 `{ "hidden": false }` 로 다시 보입니다. 출처 칸은 `""` 로 보내면 지워집니다. 없는 번호면 `404`, 보낸 칸이 없으면 `400`, 필수 칸을 `null` 로 보내면 `422`.
- 지우기 주소는 없습니다. 숨긴 여행지는 `/spots`, `/spots/{id}`, 찜 목록, 챗봇 추천에서 빠집니다.

### 이용 정지

- 정지된 사용자는 찜 추가(`POST /me/favorites`)와 후기 쓰기(`POST /spots/{id}/reviews`)가 `403` 입니다. 읽기와 지우기는 그대로 됩니다.

### 관리자 사용자

- `POST /admin/assistant` 요청 `{ "message": "..." }` (1~500자) → `200` `{ "reply": "...", "actions": [ ... ] }`. 관리자가 말로 시키면 Gemini(서버 키만 씀)가 바꿀 목록을 **제안**합니다. DB 는 바꾸지 않습니다. `actions` 한 줄은 `op`(`create`·`update`·`hide`·`show`), `spot_id`, `title`, `values`(저장할 칸), `ok`, `note` 입니다. `ok=false` 인 줄은 저장할 수 없고 `note` 에 이유가 있습니다. 한 번에 최대 10줄. 저장은 화면이 확인을 받은 뒤 위의 `POST /admin/spots`·`PATCH /admin/spots/{id}` 로 합니다. AI 답이 읽히지 않거나 서버에 Gemini 키가 없으면 `503`.
- `GET /admin/users?q=&cursor=&size=20` → `{ "items": [ AdminUser, ... ], "next_cursor": 2 }`. 최근에 가입한 순. `q` 는 이메일 일부. `AdminUser` 는 `id`, `email`, `suspended`, `created_at`, `favorite_count`(찜 개수).
- `PATCH /admin/users/{id}` 요청 `{ "suspended": true }` → 고친 뒤의 AdminUser. 정지하면 찜·후기 저장이 `403` 이 되고, `false` 로 풀면 다시 됩니다. 없는 사용자면 `404`, 자기 자신을 정지하려 하면 `400`, `suspended` 칸이 없으면 `422`.
- 사용자를 지우는 주소는 없습니다.
