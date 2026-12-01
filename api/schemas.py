"""주고받는 자료의 모양. docs/api.md 와 같아야 합니다."""

from datetime import date
from typing import Literal

from pydantic import BaseModel, Field


class Spot(BaseModel):
    id: int
    title: str
    category: str
    area: str
    address: str = ""
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = None
    image_credit: str | None = None       # 사진 출처 표시 (저작자 · 라이선스)
    image_source_url: str | None = None   # 사진 원본 설명 쪽 주소
    overview: str = ""
    one_liner: str = ""
    theme_tags: list[str] = []
    indoor: bool = False
    # 방문 정보 — 촬영지를 "예시"에서 "확인된 정보"로 바꾸기 위한 칸 (docs/api.md)
    road_address: str | None = None
    hours: str | None = None
    closed_days: str | None = None
    fee: str | None = None
    parking: str | None = None
    visit_note: str | None = None
    visit_status: Literal["checked", "needs_check"] | None = None
    visit_checked_on: date | None = None    # JSON 에서는 "2026-12-01" 처럼 나갑니다
    visit_sources: list[str] = []


class SpotList(BaseModel):
    items: list[Spot]
    total: int
    page: int
    size: int


class Meta(BaseModel):
    themes: list[str]
    areas: list[str]
    categories: list[str]


class User(BaseModel):
    """Supabase 가 토큰으로 확인해 준 사용자. 익명 로그인이면 email 이 없습니다."""
    id: str
    email: str | None = None


class Me(BaseModel):
    id: str
    email: str | None = None


class FavoriteIn(BaseModel):
    spot_id: int = Field(ge=1)
