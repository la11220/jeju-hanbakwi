"""주소(라우터)들이 함께 쓰는 "주입할 것"들. (의존성 주입)

FastAPI 의 Depends(...) 에 넣는 함수입니다. 주소는 "무엇이 필요한지"만 적고,
실제로 무엇을 줄지는 여기서 정합니다. 그래서 테스트에서는 가짜로 바꿔 끼울 수 있습니다.

  DB      → repo.get_repo
  로그인  → auth.get_current_user  (토큰으로 확인한 사용자. 없거나 틀리면 401)

  날씨    → services.weather.get_weather  (테스트에서는 가짜 날씨로 바꿔 끼움)

앞으로 주소들이 함께 쓸 것이 생기면 여기에 함수를 더합니다.
"""

from fastapi import Depends, HTTPException

from auth import get_current_user
from repo import get_repo
from schemas import User
from services.weather import get_weather


def get_active_user(user: User = Depends(get_current_user), repo=Depends(get_repo)) -> User:
    """로그인하고 이용 정지되지 않은 사용자만 통과. 정지되었으면 403.
    찜·후기처럼 저장하는 주소에 붙입니다. (읽기는 막지 않습니다)"""
    if repo.is_suspended(user.id):
        raise HTTPException(status_code=403, detail="이용이 정지된 계정입니다.")
    return user


def get_weather_service():
    """날씨를 받아 오는 함수를 돌려줍니다. 주소는 이것을 Depends 로 받습니다."""
    return get_weather

