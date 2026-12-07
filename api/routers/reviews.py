"""촬영지 후기 주소: 읽기는 누구나, 쓰기·지우기·사진 올리기는 로그인한 사람만.

규칙(사진 주소·영상 링크·글 길이)은 services/reviews.py 가 확인합니다. 여기서는 받아 넘기고 돌려주기만 합니다.
"""

from fastapi import APIRouter, Depends, File, HTTPException, Response, UploadFile

from auth import get_current_user, get_optional_user
from config import settings
from deps import get_active_user
from repo import get_repo
from schemas import Review, ReviewImage, ReviewIn, User
from services import reviews as rules

router = APIRouter(tags=["후기"])


def _own_prefix(user: User) -> str:
    return f"{settings.supabase_url}/storage/v1/object/public/{rules.BUCKET}/{user.id}/"


@router.get("/spots/{spot_id}/reviews", response_model=list[Review])
def list_reviews(spot_id: int, user: User | None = Depends(get_optional_user), repo=Depends(get_repo)):
    if repo.get_spot(spot_id) is None:
        raise HTTPException(status_code=404, detail="관광지를 찾을 수 없습니다.")
    return _public(repo.list_reviews(spot_id, user.id if user else None))


@router.post("/spots/{spot_id}/reviews", response_model=Review, status_code=201)
def add_review(spot_id: int, body: ReviewIn, user: User = Depends(get_active_user), repo=Depends(get_repo)):
    if repo.get_spot(spot_id) is None:
        raise HTTPException(status_code=404, detail="관광지를 찾을 수 없습니다.")
    try:
        fields = rules.check_review(body, _own_prefix(user))
    except rules.ReviewRejected as error:
        raise HTTPException(status_code=422, detail=str(error))
    return _public([repo.add_review(user.id, spot_id, fields)])[0]


@router.delete("/reviews/{review_id}", status_code=204)
def delete_review(review_id: int, user: User = Depends(get_current_user), repo=Depends(get_repo)):
    deleted = repo.delete_review(user.id, review_id)
    if not deleted:
        raise HTTPException(status_code=404, detail="후기를 찾을 수 없습니다.")
    paths = rules.image_paths(deleted.get("image_urls") or [], user.id)
    if paths:
        try:
            repo.remove_review_images(paths)
        except Exception:  # noqa: BLE001 — 후기는 이미 지워졌으니, 사진 정리가 실패해도 사용자에게 오류를 내지 않습니다
            pass
    return Response(status_code=204)


@router.post("/reviews/images", response_model=ReviewImage, status_code=201)
async def upload_image(file: UploadFile = File(...), user: User = Depends(get_current_user), repo=Depends(get_repo)):
    data = await file.read(rules.MAX_IMAGE_BYTES + 1)   # 한도보다 1바이트 더 읽어 "넘었는지"만 압니다
    try:
        rules.check_image(file.content_type, len(data))
    except rules.ReviewRejected as error:
        raise HTTPException(status_code=422, detail=str(error))
    url = repo.upload_review_image(rules.image_path(user.id, file.content_type), data, file.content_type)
    return {"url": url}


def _public(rows: list[dict]) -> list[dict]:
    """DB 의 user_id 는 화면에 내보내지 않습니다. (글쓴이 번호를 드러내지 않으려고)"""
    return [{k: v for k, v in row.items() if k != "user_id"} for row in rows]
