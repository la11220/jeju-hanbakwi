"""환경변수(.env)를 한 곳에서 읽습니다.

비밀 값은 코드에 적지 않고 api/.env 파일에 둡니다. (.env 는 git 에 올라가지 않습니다)
처음에는 .env.example 을 .env 로 복사해서 값을 채우세요.
"""

import os
from pathlib import Path

from dotenv import load_dotenv

# 어디서 실행하든 api/.env 를 읽도록 이 파일 위치를 기준으로 찾습니다.
load_dotenv(Path(__file__).parent / ".env")


def _env(name: str, default: str = "") -> str:
    return os.getenv(name, default).strip()


class Settings:
    # Supabase (DB)
    supabase_url = _env("SUPABASE_URL").rstrip("/")
    supabase_service_role_key = _env("SUPABASE_SERVICE_ROLE_KEY")

    # Gemini (챗봇). 키가 비어 있으면 /chat 은 503 을 돌려줍니다.
    gemini_api_key = _env("GEMINI_API_KEY")
    gemini_model = _env("GEMINI_MODEL", "gemini-2.5-flash")

    # 챗봇 이용 한도: 사람마다 무료 횟수, 그 뒤에는 본인 Gemini 키. 1분에 부를 수 있는 횟수도 막습니다.
    chat_free_limit = int(_env("CHAT_FREE_LIMIT", "3") or 3)
    chat_rate_per_minute = int(_env("CHAT_RATE_PER_MINUTE", "10") or 10)

    # 관리자 이메일(쉼표로 구분). 이 이메일로 로그인한 사람만 /admin 주소를 쓸 수 있습니다.
    admin_emails = {e.strip().lower() for e in _env("ADMIN_EMAILS").split(",") if e.strip()}

    # 이 서버를 불러도 되는 화면 주소들(쉼표로 구분). 배포한 웹·앱 주소를 여기에 추가합니다.
    allowed_origins = [o.strip() for o in _env("ALLOWED_ORIGINS", "http://localhost:3000").split(",") if o.strip()]


settings = Settings()
