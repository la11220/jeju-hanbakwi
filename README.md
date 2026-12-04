# 장면 따라 제주

드라마·영화·예능의 **촬영지**를 작품과 풍경별로 찾아보고, 머무는 지역에 맞춰 한 방향으로 도는 하루 코스를 짜 주는 제주 여행 길잡이입니다.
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

## 주요 기능

- **작품별 보기** — 작품 16편의 장면을 회차와 함께 보고, 촬영지를 한 곳씩 찾아갑니다.
- **풍경별 보기** — 바다 · 산 · 오름 · 들 · 기타 가운데 보고 싶은 풍경으로 촬영지를 고릅니다.
- **하루 코스** — 머무는 지역을 고르면 앞 장소에서 오는 이동 시간을 어림해 날짜별로 나눠 보여 줍니다.
- **안내 표시** — 강아지와 함께 갈 수 있는 곳, 무장애관광지, 출입 안내를 카드에 따로 표시합니다.
- **찜과 북마크** — 로그인하면 하트는 서버에 저장되고, 북마크는 이 기기에 저장됩니다.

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
copy .env.example .env
uvicorn main:app --reload
```

`http://localhost:8000/docs` 에서 주소를 직접 눌러 볼 수 있습니다. 테스트는 `pytest`.

### 3. 웹 (web)

```powershell
cd web
npm install
copy .env.local.example .env.local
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

- 에뮬레이터는 `flutter emulators --launch <이름>` 으로 켠 뒤 `flutter run --dart-define-from-file=env.json` 을 실행합니다.
- `API_URL` 이 `http://10.0.2.2:8000` 이면 에뮬레이터가 PC 의 서버를 찾아갑니다.

## VS Code 에서 작업하기

1. VS Code 에서 **이 저장소 폴더 하나**를 엽니다. (`파일 > 폴더 열기`) 오른쪽 아래에 뜨는 "권장 확장 설치"를 누릅니다.
2. `Ctrl+Shift+P` → `Tasks: Run Task` 에서 고릅니다.

| 작업 | 하는 일 |
|---|---|
| 서버 + 웹 함께 실행 | 터미널 두 개에 서버(8000)와 웹(3000)을 띄움 |
| 검사: 서버 테스트 / 웹 / 앱 | 고친 뒤 깨진 곳이 없는지 확인 |

3. 로컬에서 확인하는 주소: 웹 `http://localhost:3000` · 서버 `http://localhost:8000/docs`

## 데이터 가져오기

```powershell
cd api
python -m tools.sync_spots --sample        # 샘플 촬영지 (키 없이 가능)
python -m tools.sync_spots --dry-run       # TourAPI 에서 받아 결과만 보기 (TOUR_API_KEY 필요)
```

원본에 **테마 태그 · 실내/실외 · 지역 · 한 줄 소개**를 붙이는 규칙은 [`api/transform.py`](api/transform.py) 에 있습니다. 데이터를 틀리게 분류한 곳은 [`transform.py`](api/transform.py) 의 `CORRECTIONS` 표에 한 줄 더합니다.

> 샘플 데이터(`api/data/sample_spots.json`)의 글은 수업용으로 직접 쓴 것이며 좌표와 주소는 대략값입니다. 방문 전에는 반드시 공식 자료로 다시 확인하세요.
> 샘플 사진(`api/static/photos/`)은 위키미디어 공용의 공개 라이선스 사진이며, 사진별 저작자와 라이선스는 [docs/photo-credits.md](docs/photo-credits.md) 에 있습니다.

## 내 주제로 바꾸기 — 세 가지만

| 바꾸는 것 | 고치는 파일 |
|---|---|
| ① 데이터 | `api/constants.py`(테마 목록) · `api/transform.py`(태그 규칙) · `api/data/sample_spots.json` |
| ② 브랜드 | `web/src/lib/brand.ts` · `web/src/app/globals.css`(색) · `app/lib/brand.dart` · `app/lib/theme.dart` |
| ③ 문구 | 서비스 이름과 안내 문구 (`brand.ts` · `brand.dart` 한 곳에서만 고칩니다) |

더 많은 "이걸 바꾸려면 어디를"은 [운영과 수정](docs/operations.md)에, 올리는 방법은 [배포 안내](docs/deploy.md)에 있습니다.

## 쓰는 외부 서비스 (모두 무료 등급)

Supabase · Vercel · Google 로그인 · 위키미디어 공용 사진 · OpenStreetMap
