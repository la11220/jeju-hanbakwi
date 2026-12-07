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
    # 강아지 동반 · 무장애관광지 (004). false 는 "안 된다"가 아니라 "확인한 자료가 없다"입니다.
    pet_ok: bool = False
    pet_note: str | None = None
    pet_source: str | None = None
    barrier_free: bool = False
    barrier_free_note: str | None = None
    barrier_free_source: str | None = None
    # 꼭 알아야 할 출입 안내 (005). 예: 세계유산축전 시기에만 사전예약 후 입장 가능. 대부분 null.
    entry_notice: str | None = None
    entry_notice_source: str | None = None


class SpotListItem(Spot):
    like_count: int = 0  # 하트(찜)한 사람 수. 목록에서만 붙습니다.


class SpotList(BaseModel):
    items: list[SpotListItem]
    next_cursor: int | None  # 다음 묶음의 시작 번호(마지막 촬영지 id). 없으면 null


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


class AdminMe(Me):
    """관리자 확인 응답. 관리자일 때만 내려갑니다."""


class FavoriteIn(BaseModel):
    spot_id: int = Field(ge=1)


class ChatTurn(BaseModel):
    role: Literal["user", "model"]
    text: str = Field(min_length=1, max_length=2000)


class ChatIn(BaseModel):
    message: str = Field(min_length=1, max_length=500)
    history: list[ChatTurn] = Field(default=[], max_length=20)   # 서버가 최근 10개만 씁니다


class ChatOut(BaseModel):
    answer: str
    spots: list[Spot]
    free_left: int | None = None   # 남은 무료 횟수. 본인 키로 쓴 요청이면 null
    own_key: bool = False          # 본인 키로 답했는지


class ChatUsage(BaseModel):
    free_limit: int
    free_used: int
    free_left: int


class WeatherDay(BaseModel):
    date: str
    label: str
    icon: Literal["sun", "cloud", "rain", "snow", "fog"]
    temp_min: float
    temp_max: float
    rain_prob: int | None = None
    wind_max: float | None = None   # 하루 최대 풍속 (m/s)
    gust_max: float | None = None   # 하루 최대 돌풍 (m/s)


class WeatherAdvisory(BaseModel):
    area: str
    date: str
    kind: Literal["wind"]
    level: Literal["caution", "warning"]
    text: str


class KmaAlert(BaseModel):
    """기상청이 발표한 제주 관련 특보 한 건 (날씨누리 '기상특보' 표의 한 줄)"""
    kind: str                      # 강풍 · 풍랑 · 호우 · 대설 ...
    level: str                     # 주의보 · 경보 · 예비
    area: str
    issued_at: str
    effective_at: str
    release_note: str | None = None
    text: str                      # 화면에 그대로 보이는 한 줄


class WeatherArea(BaseModel):
    area: str
    days: list[WeatherDay]


class Weather(BaseModel):
    rainy_today: bool
    message: str
    advisories: list[WeatherAdvisory] = []   # 강풍 참고 표시 (공식 특보 아님)
    kma_alerts: list[KmaAlert] = []          # 기상청이 발표한 제주 특보
    kma_ok: bool = False                     # 특보를 읽었는지 (False 면 "없음"이 아니라 "불러오지 못함")
    areas: list[WeatherArea]


class ReviewIn(BaseModel):
    """후기 한 건 쓰기 (docs/api.md 의 후기). 사진 주소는 services/reviews.py 에서 한 번 더 확인합니다."""
    body: str = Field(min_length=1, max_length=500)
    image_urls: list[str] = Field(default=[], max_length=3)
    video_url: str | None = None


class ReviewImage(BaseModel):
    """올린 사진의 공개 주소. 후기를 쓸 때 image_urls 에 넣습니다."""
    url: str


class Review(BaseModel):
    id: int
    spot_id: int
    body: str
    image_urls: list[str] = []
    video_url: str | None = None
    created_at: str
    mine: bool = False



# ---------- 관리자 여행지 (routers/admin.py) ----------

class AdminSpot(Spot):
    """관리자 화면용. 숨긴 곳인지(hidden)를 더 보여 줍니다. 일반 화면의 Spot 에는 나가지 않습니다."""
    hidden: bool = False


class AdminSpotPage(BaseModel):
    items: list[AdminSpot]
    next_cursor: int | None = None   # 다음 묶음을 부를 때 cursor 로 넘길 번호. 끝이면 null


class AssistantIn(BaseModel):
    message: str = Field(min_length=1, max_length=500)


class AssistantAction(BaseModel):
    """AI 가 제안한 한 줄. ok=false 면 저장할 수 없고 note 에 이유가 적힙니다."""
    op: str                       # create·update·hide·show (모르는 작업이면 ok=false 로 같이 나갑니다)
    spot_id: int | None = None
    title: str | None = None
    values: dict = {}
    ok: bool
    note: str = ""


class AssistantOut(BaseModel):
    reply: str
    actions: list[AssistantAction]


class SpotCreate(BaseModel):
    """여행지 추가. 제목·분류·지역은 필수. 나머지는 비워도 됩니다."""
    title: str = Field(min_length=1, max_length=60)
    category: str
    area: str
    address: str = Field(default="", max_length=200)
    one_liner: str = Field(default="", max_length=200)
    overview: str = Field(default="", max_length=3000)
    theme_tags: list[str] = Field(default=[], max_length=5)
    indoor: bool = False
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = Field(default=None, max_length=500)
    image_credit: str | None = Field(default=None, max_length=200)
    image_source_url: str | None = Field(default=None, max_length=500)


class SpotPatch(BaseModel):
    """여행지 수정. 보낸 칸만 고칩니다(routers 에서 exclude_unset 으로 거름)."""
    title: str | None = Field(default=None, min_length=1, max_length=60)
    category: str | None = None
    area: str | None = None
    address: str | None = Field(default=None, max_length=200)
    one_liner: str | None = Field(default=None, max_length=200)
    overview: str | None = Field(default=None, max_length=3000)
    theme_tags: list[str] | None = Field(default=None, max_length=5)
    indoor: bool | None = None
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = Field(default=None, max_length=500)
    image_credit: str | None = Field(default=None, max_length=200)
    image_source_url: str | None = Field(default=None, max_length=500)
    hidden: bool | None = None       # true 숨기기, false 다시 보이기


# ---------- 관리자 사용자 (routers/admin.py) ----------

class AdminUser(BaseModel):
    id: str
    email: str | None = None
    suspended: bool = False
    created_at: str | None = None
    favorite_count: int = 0


class AdminUserPage(BaseModel):
    items: list[AdminUser]
    next_cursor: int | None = None   # 다음 묶음의 커서(가입 순서 번호). 끝이면 null


class AdminUserPatch(BaseModel):
    suspended: bool
