# 장면 따라 제주 — 앱 (Flutter)

《폭싹 속았수다》《우리들의 블루스》《웰컴투 삼달리》의 제주 촬영지와 지역별 하루 코스를 보여 주는 앱입니다.
웹(`web/public/scene-jeju.html`, 배포 주소의 첫 화면)과 같은 화면 다섯 개를 앱으로 옮겼습니다.
`main` 의 샘플 앱(`app/`)을 뼈대로 가져와, 이 주제에 쓰지 않는 기능(AI 일정 · 기업 주제 · 3D 지도 · 구글 로그인)은 덜어 냈습니다.

| 탭 | 웹 시안의 화면 | 하는 일 |
|---|---|---|
| 홈 | `view-home` | 계절 그림 위 귤복이 인사, "제주는 이런 곳이에요", 자료 출처 안내 |
| 작품 | `view-works` | 드라마 3편 소개 → "제주 촬영지 n곳 보기" 를 누르면 풍경 탭에서 그 작품만 |
| 동선 | `view-route` | 제주 지도에서 지역 고르기 → 하루 코스(추천 시간대 · 왜 이곳 · 왜 이 순서 · STEP · 같은 지역 다른 촬영지), 코스 복사 |
| 풍경 | `view-scenery` | 바다·산·들 + 작품 칩으로 촬영지 카드 거르기 (줄거리 접기 · 사진 팁 · 방문 정보 · 카카오맵/네이버 지도) |
| 마이페이지 | `view-my` | 하트한 곳 · 북마크한 곳 따로. 탭 위에 개수 |

웹과 다른 점(앱이라서): 홈도 탭에 넣음(웹은 로고로만), "코스 주소 복사" 대신 코스 내용을 글로 복사, 서버가 꺼져 있으면 웹은 화면 속 예시 데이터를 보여 주지만 앱은 "다시 시도"를 보여 줌(데이터는 서버에서만 받는다는 규칙 — `AGENTS.md`), 어두운 화면(다크 모드)은 아직 없음.

## 실행 방법

```bash
flutter pub get
cp env.example.json env.json        # Windows PowerShell 은 copy 를 쓰세요
flutter run --dart-define-from-file=env.json                 # 안드로이드 에뮬레이터
flutter run -d chrome --dart-define-from-file=env.json       # 크롬
```

### 에뮬레이터에서 처음 실행할 때 (한 번만)

Flutter 3.50 은 안드로이드 빌드에 Gradle 9.3.1 이상과 JDK 17~21 이 필요합니다. `android/` 는 Gradle 9.5 · AGP 9.3.1 로 맞춰 두었고,
PC 의 Java 가 25 라면 Gradle 과 맞지 않아 빌드가 실패하므로 JDK 21 을 따로 지정합니다.

```powershell
# 1) JDK 21 을 받아 C:\dev\jdk-21 에 풀고 Flutter 에 알려 주기 (안드로이드 스튜디오의 JBR 이 25 일 때)
flutter config --jdk-dir="C:\dev\jdk-21"

# 2) 에뮬레이터 켜기 (이름은 flutter emulators 로 확인)
flutter emulators
flutter emulators --launch Medium_Phone_API_37.0
flutter devices                      # emulator-5554 가 보이면 준비 끝
```

NDK 가 없다는 오류가 나면 `"%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\android.exe" sdk install ndk/28.2.13676358` 로 설치합니다(약 2GB).

### 실행

```powershell
cd app
flutter pub get
copy env.example.json env.json       # 처음 한 번. 배포 서버를 쓰려면 API_URL 을 배포 주소로 바꿈

# 내 PC 의 서버(uvicorn, 8000번)를 켠 상태에서 — 에뮬레이터는 10.0.2.2 로 내 PC 에 닿습니다
flutter run -d emulator-5554 --dart-define-from-file=env.json

# 서버를 켜지 않고 배포 서버 데이터로 보기
flutter run -d emulator-5554 --dart-define=API_URL=https://my-jeju-api-theta.vercel.app

# 크롬
flutter run -d chrome --dart-define-from-file=env.json
```

실행 중 터미널에서 `r` 은 화면 새로 그리기(hot reload), `R` 은 처음부터 다시, `q` 는 끝내기입니다.

## 설정 값 (`env.json`)

- `API_URL`: 서버(FastAPI) 주소. 안드로이드 에뮬레이터에서는 `http://10.0.2.2:8000`, 크롬에서는 `http://localhost:8000` (비워 두면 이 값을 알아서 고름). 배포 서버를 쓰려면 배포 주소를 적습니다.
- `SUPABASE_URL`, `SUPABASE_ANON_KEY`: Supabase 주소와 **공개(anon) 키**. 웹처럼 구글 로그인 화면 없이 **익명 로그인**을 해서 하트를 서버 찜(`/me/favorites`)에 저장하는 데만 씁니다. 비워 두면 하트·북마크 모두 기기에만 저장됩니다. (Supabase 대시보드에서 Anonymous sign-ins 가 켜져 있어야 합니다)

## 검사 명령

```bash
flutter analyze   # 정적 분석
flutter test      # 단위·위젯 테스트
```

## 폴더 안내 (`lib/`)

| 폴더·파일 | 하는 일 |
|---|---|
| `main.dart`, `app.dart` | 시작점과 기본 틀. `app_scope.dart` 는 화면 어디서든 촬영지 목록 · 하트/북마크 · 탭 이동을 꺼내 쓰는 통로 |
| `screens/` | 탭 화면 다섯 개와 뼈대(`home_shell.dart`: 위쪽 로고 + 아래쪽 탭) |
| `controllers/` | `spots_controller`(촬영지 목록 불러오기), `marks_controller`(하트·북마크), `shell_controller`(탭 이동과 고른 풍경·작품·지역) |
| `widgets/` | 촬영지 카드(`scene_card`), 카드 조각(`scene_parts`: 회차 · 줄거리 · 팁 · 방문 정보 · 길찾기 · 사진), 제주 지도(`island_map`), 귤복이(`gyul`), 풍경 선 그림(`scenery_art`), 상태 화면 |
| `scene.dart` | 서버 Spot → 화면 촬영지로 바꾸고 거르고 줄 세우는 **순수 함수** (웹 `web/src/lib/scene.ts` 와 같은 규칙) |
| `scene_data.dart` | 화면에만 있는 안내 글: 작품 소개 · 지역 코스 안내 · 계절 · 제주 소개 · 지도 위 자리 |
| `api/api_client.dart` | 서버와 통하는 **유일한 문**. 화면과 컨트롤러는 http 를 직접 부르지 않음 |
| `auth/auth_service.dart` | Supabase 익명 로그인(토큰만 들고 있음) |
| `storage/local_marks.dart` | 하트·북마크를 기기에 저장(웹의 localStorage 자리) |
| `config.dart`, `brand.dart`, `theme.dart` | 설정 값 읽기 / 서비스 이름·문구 / 색·모서리 |

## 이걸 바꾸려면 어디를 고치나

| 바꾸고 싶은 것 | 고칠 곳 |
|---|---|
| 서비스 이름, 귤복이 말, 화면 머리 설명, 바닥 안내 | `lib/brand.dart` |
| 색, 모서리 둥글기 | `lib/theme.dart` (`AppColors`, `AppRadius`) — 값은 이 한 곳에서만 정의 |
| 작품 소개 · 지역 코스 안내 · 계절 문구 | `lib/scene_data.dart` (웹 시안의 `WORKS` · `GUIDE` · `SEASONS` 도 함께 고치세요) |
| 새 촬영지의 지도 위 자리 · 코스 순서 | `lib/scene_data.dart` 의 `placeOnMap` (없으면 위도·경도로 자동 계산) |
| 촬영지 이름 · 회차 · 장면 · 사진 · 방문 정보 | 서버 DB (`supabase/` 의 SQL). 앱은 받은 값을 그대로 보여 줌 |
| 하단 탭 | `lib/controllers/shell_controller.dart` 의 `AppTab` 과 `lib/screens/home_shell.dart` 의 `_pages` · `destinations` (순서를 같게) |

전체 설명은 저장소 루트 README 참고.
