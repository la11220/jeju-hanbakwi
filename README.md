# 장면 따라 제주

> OTT 작품 속 그 장면, 찾아보는 제주 여행 길잡이

**배포 주소** · https://my-jeju-web-amber.vercel.app

## 목차

- [화면](#화면)
- [주요 기능](#주요-기능)
- [쓴 기술](#쓴-기술)
- [내가 한 일](#내가-한-일)
- [막힌 것과 해결](#막힌-것과-해결)
- [포트폴리오 · 시연 영상](#포트폴리오--시연-영상)
- [문서](#문서)
- [지키는 규칙](#지키는-규칙)
- [처음 실행하기](#처음-실행하기)
- [VS Code 에서 작업하기](#vs-code-에서-작업하기)
- [데이터 가져오기](#데이터-가져오기)
- [구글 · 익명 로그인 켜기](#구글--익명-로그인-켜기)
- [내 주제로 바꾸기](#내-주제로-바꾸기--세-가지만)
- [쓰는 외부 서비스](#쓰는-외부-서비스-모두-무료-등급)

OTT 작품 속 그 장면. 찾아보는 제주 여행 길잡이입니다. 드라마·영화·예능의 **촬영지**를 작품과 풍경별로 찾아보고, 머무는 지역에 맞춰 한 방향으로 도는 하루 코스를 짜 줍니다.
웹과 앱이 **같은 서버, 같은 DB** 를 쓰는 구조를 처음부터 끝까지 따라 만들어 보는 수업용 샘플입니다.

```
[web  Next.js] ─┐
                ├─→ [api  FastAPI] ───→ Supabase (PostgreSQL · 구글·익명 로그인)
[app  Flutter] ─┘
```

| 폴더 | 내용 |
|---|---|
| `web/` | 웹 화면 (Next.js, Tailwind) |
| `app/` | 앱 화면 (Flutter — 안드로이드 · 웹) |
| `api/` | 서버 (FastAPI) · 데이터 가져오기 도구 · 테스트 |
| `supabase/` | DB 테이블 정의 (SQL) |
| `docs/` | 문서 (아래 "문서" 표) |
| `dev/` | (강사용) Docker 로 띄우는 로컬 DB |

## 화면

| 첫 화면 | 작품별 보기 | 하루 코스 |
|---|---|---|
| ![첫 화면](portfolio/screens/home.png) | ![작품별 보기](portfolio/screens/works.png) | ![하루 코스](portfolio/screens/route.png) |

## 주요 기능

- **작품별 보기** — 작품 13편의 장면을 회차와 함께 보고, 촬영지를 한 곳씩 찾아갑니다.
- **풍경별 보기** — 바다 · 산 · 오름 · 들 · 기타 가운데 보고 싶은 풍경으로 촬영지를 고릅니다.
- **하루 코스** — 머무는 지역을 고르면 앞 장소에서 오는 이동 시간을 어림해 날짜별로 나눠 보여 줍니다.
- **안내 표시** — 강아지와 함께 갈 수 있는 곳, 무장애관광지, 출입 안내를 카드에 따로 표시합니다.
- **찜과 북마크** — 로그인하면 하트는 서버에 저장되고, 북마크는 이 기기에 저장됩니다.
- **챗봇** — 화면 오른쪽 아래 버튼으로 엽니다. 무료로 3번 쓸 수 있고, 그다음부터는 본인 Gemini 키를 넣어 씁니다.

## 쓴 기술

| 부분 | 기술 |
|---|---|
| 웹 | Next.js · TypeScript · Tailwind CSS |
| 앱 | Flutter (안드로이드 · 웹) |
| 서버 | FastAPI (Python) · pytest |
| DB · 로그인 | Supabase (PostgreSQL · 구글 · 익명 로그인) |
| AI | Google Gemini (챗봇) |
| 외부 데이터 | 한국관광공사 TourAPI · Open-Meteo 날씨 |
| 배포 | Vercel |

## 내가 한 일

웹을 구상하고, 고치며 다듬었습니다.

- **구상** — 첫 화면과 메뉴 순서(작품 · 동선 · 홈 · 풍경 · 마이)를 정했습니다.
- **수정** — 풍경 보기 방식(바둑식 · 나열식)과 첫 화면 지도 배경 높이를 고쳤습니다.
- **보완** — 날씨 · 분위기 칩, BEST, 하트 · 북마크, 내 동선을 더했습니다.

## 막힌 것과 해결

| 막힌 것 | 해결한 방법 |
|---|---|
| 넷플릭스 작품만으로는 근거가 확인된 촬영지가 적었습니다. | 디즈니+ · 웨이브 · 티빙까지 여러 OTT로 넓혔습니다. 근거가 확인된 곳만 넣는 규칙은 그대로 두었습니다. 지금 촬영지 37곳 · 작품 13편입니다. (2026-12-08 배포 사이트 기준) |

## 포트폴리오 · 시연 영상

| 파일 | 내용 |
|---|---|
| [발표 자료 (PPT)](portfolio/장면따라제주_발표.pptx) | 소개 · 문제 · 시연 · 구조 · 내가 한 일 · 막힌 것과 해결 · 다음 계획 |
| [시연 영상 (mp4)](portfolio/장면따라제주_발표영상.mp4) | 귤복이가 화면을 소개하는 약 2분 영상 |
| [영상 자막 (srt)](portfolio/장면따라제주_발표영상_자막.srt) | 시연 영상 자막 |
| [`portfolio/screens/`](portfolio/screens/) | 위 "화면"에 쓴 캡처 |

## 문서

| 문서 | 내용 |
|---|---|
| [구조와 설계](docs/architecture.md) | 층 나누기, 쓰인 설계 패턴, 자료가 흐르는 길, 테스트 전략 |
| [API 명세](docs/api.md) | 서버 주소와 응답 모양 (웹·앱이 함께 쓰는 약속) |
| [화면·디자인 기준](docs/design.md) | 디자인 토큰, 화면 구성 |
| [배포 안내](docs/deploy.md) | Supabase + Vercel 무료 등급에 올리는 순서 |
| [운영과 수정](docs/operations.md) | 올린 뒤 살펴보기, 데이터 바꾸기, "이걸 바꾸려면 어디를", 사고 대응 |
| [일차별 브랜치](docs/steps.md) | `step-1` ~ `step-7` 쓰는 방법 |
| [체크리스트](docs/CHECKLIST.md) | 무엇을 확인했고 무엇이 남았는지 |
| [코드 분석 기록](docs/code-analysis-2026-11-20.md) | 고친 것, 보류·기각한 것과 이유 |
| [사진 출처](docs/photo-credits.md) | 장소 사진의 저작자와 라이선스 |

## 지키는 규칙

1. 화면(web, app)은 DB·AI·외부 API 를 직접 부르지 않고 **반드시 서버(api)를 거칩니다.**
2. **로그인만 예외**입니다. 화면이 Supabase 로 구글·익명 로그인을 하고, 받은 토큰을 서버에 보내 확인받습니다.
3. **비밀 키는 `api/.env` 에만** 둡니다. `.env` 파일은 git 에 올라가지 않습니다.
4. 촬영지 정보는 출처를 적고, 확인하지 못한 값은 **'확인 필요'** 로 표시합니다.

## 처음 실행하기

준비물: Node.js 22 이상 · Python 3.12 이상 · Flutter 3.35 이상 · Supabase 프로젝트
폴더는 `C:\work\jeju-hanbakwi` 처럼 **영문 경로**에 두세요.

### 1. DB 만들기

Supabase 대시보드 > SQL Editor 에 [`supabase/migrations/`](supabase/migrations) 의 SQL 파일을 **번호 순서대로** 붙여 넣고 실행합니다.

### 2. 서버 (api)

```powershell
cd api
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements-dev.txt
copy .env.example .env            # 그다음 .env 를 열어 값을 채웁니다
uvicorn main:app --reload
```

`http://localhost:8000/docs` 에서 주소를 직접 눌러 볼 수 있습니다. 테스트는 `pytest`.
`.env` 의 `SUPABASE_SERVICE_ROLE_KEY` · `GEMINI_API_KEY` 는 비밀 값이라 `api/.env` 에만 둡니다.

### 3. 웹 (web)

```powershell
cd web
npm install
copy .env.example .env.local      # 그다음 .env.local 을 열어 값을 채웁니다
npm run dev
```

`http://localhost:3000`

### 4. 앱 (app)

**서버(2번)를 먼저 켜 둡니다.** 앱은 서버가 없으면 "서버에 연결할 수 없어요"만 보여 줍니다.

```powershell
cd app
flutter pub get
copy env.example.json env.json
flutter run -d chrome --dart-define-from-file=env.json
```

- 에뮬레이터는 아래 순서로 켭니다. 에뮬레이터를 먼저 켜 둡니다.

```powershell
flutter emulators                      # 만들어 둔 에뮬레이터 이름 보기
flutter emulators --launch <이름>      # 켜기
flutter devices                        # emulator-5554 같은 줄이 보이면 켜진 것
flutter run --dart-define-from-file=env.json
```

- `env.json` 의 `API_URL` 이 `http://10.0.2.2:8000` 이면 에뮬레이터가 PC 의 서버를 찾아갑니다. 크롬으로 실행할 때는 `localhost` 를 씁니다.
- 에뮬레이터 창이 떴다가 바로 꺼지면 저장된 상태 대신 새로 부팅합니다. 안드로이드 SDK 의 `emulator` 폴더에서 실행합니다.

```powershell
emulator -avd <이름> -no-snapshot -gpu swiftshader_indirect
```

## VS Code 에서 작업하기

1. VS Code 에서 **이 저장소 폴더 하나**를 엽니다. (`파일 > 폴더 열기`) 오른쪽 아래에 뜨는 "권장 확장 설치"를 누릅니다.
2. `Ctrl+Shift+P` → `Tasks: Run Task` 에서 고릅니다.

| 작업 | 하는 일 |
|---|---|
| 1. 서버 실행 (api · localhost:8000) | 서버만 띄움 |
| 2. 웹 실행 (web · localhost:3000) | 웹만 띄움 |
| 서버 + 웹 함께 실행 | 터미널 두 개에 서버(8000)와 웹(3000)을 띄움 |
| 검사: 서버 테스트 (pytest) | 고친 뒤 서버 테스트가 모두 통과하는지 확인 |
| 검사: 웹 (lint · 타입 · 테스트) | 고친 뒤 웹 검사가 통과하는지 확인 |

3. 로컬에서 확인하는 주소: 웹 `http://localhost:3000` · 서버 `http://localhost:8000/docs`

## 데이터 가져오기

테마 목록은 [`api/constants.py`](api/constants.py) 에 있습니다.

> 이 저장소에는 아직 샘플 데이터 파일(`api/data/sample_spots.json`)과 가져오기 도구가 없습니다. 추가하면 이 자리에 실행 명령을 적습니다.
> 촬영지 정보는 출처를 적고, 확인하지 못한 값은 **'확인 필요'** 로 표시합니다. 방문 전에는 반드시 공식 자료로 다시 확인하세요.
> 사진을 쓰면 저작자와 라이선스를 [docs/photo-credits.md](docs/photo-credits.md) 에 적습니다.

## 구글 · 익명 로그인 켜기

화면별 자세한 순서는 [docs/deploy.md](docs/deploy.md) 에 있습니다.

1. Google Cloud Console 의 "Google 인증 플랫폼"에서 동의 화면을 만들고 OAuth 클라이언트(웹 애플리케이션)를 만듭니다. 승인된 리디렉션 URI 에 `https://<프로젝트>.supabase.co/auth/v1/callback` 을 넣습니다.
2. Supabase > Authentication > Sign In / Providers 에서 Google 을 켜고 클라이언트 ID 와 비밀을 넣습니다. 익명 로그인(Anonymous)도 켭니다.
3. Supabase > Authentication > URL Configuration 의 Redirect URLs 에 추가합니다.
   - 웹: `http://localhost:3000` (배포 후에는 배포 주소도)
   - 앱: `com.goldmagnet.jejuhanbakwi://login-callback`
4. `web/.env.local` 과 `app/env.json` 에 Supabase URL 과 공개 키(anon)를 넣습니다. 비밀 키는 넣지 않습니다.
5. 익명 로그인 토큰은 웹 서버(Next 의 route)가 httpOnly 쿠키로만 다룹니다. 브라우저 스크립트에 넘기지 않습니다 ([`web/src/lib/anonAuth.ts`](web/src/lib/anonAuth.ts)).

## 내 주제로 바꾸기 — 세 가지만

| 바꾸는 것 | 고치는 파일 |
|---|---|
| ① 데이터 | `api/constants.py`(테마 목록) · 촬영지 데이터 가져오기 도구 (아직 없음) |
| ② 브랜드 | `web/src/lib/brand.ts` · `web/src/app/globals.css`(색) · `app/lib/brand.dart` · `app/lib/theme.dart` |
| ③ 문구 | 서비스 이름과 안내 문구 (`brand.ts` · `brand.dart` 한 곳에서만 고칩니다) |

더 많은 "이걸 바꾸려면 어디를"은 [운영과 수정](docs/operations.md)에, 올리는 방법은 [배포 안내](docs/deploy.md)에 있습니다.

## 쓰는 외부 서비스 (모두 무료 등급)

Supabase (DB · 구글·익명 로그인) · Google Gemini (챗봇) · Vercel · 위키미디어 공용 사진 · OpenStreetMap
