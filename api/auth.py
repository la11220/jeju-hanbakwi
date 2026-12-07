"""로그인 확인.

화면이 받은 토큰을 `Authorization: Bearer <토큰>` 으로 보내면,
서버가 Supabase 에 "이 토큰 주인이 누구냐"고 물어 사용자를 확인합니다.
구글 로그인이든 익명 로그인이든 토큰을 확인하는 방법은 같습니다.
화면이 보낸 사용자 ID 를 그대로 믿지 않는 것이 핵심입니다. (남의 ID 를 적어 보내면 남의 찜을 보게 되므로)
"""

import httpx
from fastapi import Depends, Header, HTTPException

from config import settings
from schemas import User

# 연결은 한 번만 만들어 계속 씁니다. 부를 때마다 새로 만들면 매번 0.2초쯤 더 걸립니다.
_http = httpx.Client(timeout=5)


def verify_token(token: str) -> User | None:
    """Supabase 에 토큰을 확인받습니다. 틀리거나 만료됐거나 Supabase 에 닿지 못하면 None."""
    if not settings.supabase_url or not token:
        return None
    try:
        response = _http.get(
            f"{settings.supabase_url}/auth/v1/user",
            headers={"apikey": settings.supabase_service_role_key, "Authorization": f"Bearer {token}"},
        )
    except httpx.HTTPError:
        return None
    if response.status_code != 200:
        return None
    data = response.json()
    if not data.get("id"):
        return None
    return User(id=data["id"], email=data.get("email") or None)


def get_current_user(authorization: str | None = Header(default=None)) -> User:
    """로그인이 필요한 주소에 붙이는 문지기. 통과 못 하면 401."""
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=401, detail="로그인이 필요합니다.")
    user = verify_token(authorization[7:].strip())
    if user is None:
        raise HTTPException(status_code=401, detail="로그인 정보가 올바르지 않거나 만료되었습니다.")
    return user


def get_admin_user(user: User = Depends(get_current_user)) -> User:
    """관리자 주소의 문지기. 로그인은 했어도 관리자 이메일이 아니면 403.
    화면에서 메뉴를 숨기는 것은 편의일 뿐, 막는 일은 이 함수가 합니다."""
    if not user.email or user.email.lower() not in settings.admin_emails:
        raise HTTPException(status_code=403, detail="관리자만 쓸 수 있습니다.")
    return user


def get_optional_user(authorization: str | None = Header(default=None)) -> User | None:
    """로그인하지 않아도 되는 주소용. 토큰이 있고 맞으면 사용자, 없거나 틀리면 None (본인 글 표시에만 씀)."""
    if not authorization or not authorization.lower().startswith("bearer "):
        return None
    return verify_token(authorization[7:].strip())
