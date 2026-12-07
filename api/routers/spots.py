"""관광지 주소: 선택지, 목록(쪽 나눔), 상세. 누구나 볼 수 있습니다."""

from fastapi import APIRouter, Depends, HTTPException, Query

from constants import AREAS, CATEGORIES, THEMES
from repo import get_repo
from schemas import Meta, Spot, SpotList
from services.admin_spots import cut_page

router = APIRouter(tags=["관광지"])


@router.get("/meta", response_model=Meta)
def meta():
    return {"themes": THEMES, "areas": AREAS, "categories": CATEGORIES}


@router.get("/spots", response_model=SpotList)
def list_spots(
    cursor: int | None = Query(default=None, ge=0),
    size: int = Query(default=20, ge=1, le=50),
    repo=Depends(get_repo),
):
    rows = repo.list_spots(after_id=cursor, size=size)
    items, next_cursor = cut_page(rows, size)
    # 하트 수는 목록 한 쪽에 든 촬영지만 셉니다 (admin 목록의 favorite_count 와 같은 방식)
    likes = repo.count_spot_likes([s["id"] for s in items])
    items = [dict(s, like_count=likes.get(s["id"], 0)) for s in items]
    return {"items": items, "next_cursor": next_cursor}


@router.get("/spots/{spot_id}", response_model=Spot)
def get_spot(spot_id: int, repo=Depends(get_repo)):
    spot = repo.get_spot(spot_id)
    if spot is None:
        raise HTTPException(status_code=404, detail="관광지를 찾을 수 없습니다.")
    return spot
