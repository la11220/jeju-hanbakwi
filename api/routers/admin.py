"""관리자만 쓰는 주소. 모든 주소에 get_admin_user 를 붙입니다(router 의 dependencies).

관리자인지는 서버가 정합니다. 환경변수 ADMIN_EMAILS 에 적힌 이메일로 로그인한 사람만 통과합니다.
지우는 주소는 만들지 않습니다. 여행지는 숨기고, 사용자는 정지합니다. 둘 다 되돌릴 수 있습니다.
"""

import uuid

from fastapi import APIRouter, Depends, HTTPException, Query

from auth import get_admin_user
from repo import get_repo
from schemas import AdminMe, AdminSpot, AdminSpotPage, AdminUser, AdminUserPage, AdminUserPatch, AssistantIn, AssistantOut, SpotCreate, SpotPatch, User
from services.admin_assistant import propose
from services.admin_spots import check_values, clean_for_save, cut_page
from services.chat import ChatUnavailable, call_gemini

router = APIRouter(prefix="/admin", tags=["관리자"], dependencies=[Depends(get_admin_user)])


@router.get("/me", response_model=AdminMe)
def admin_me(admin: User = Depends(get_admin_user)):
    """화면이 관리자 메뉴를 보여도 되는지 확인할 때 씁니다. 관리자가 아니면 403."""
    return {"id": admin.id, "email": admin.email}


# ---------------------------------------------------------------- AI 도우미 (제안만. 저장은 아래 여행지 주소로)

def get_admin_gemini():
    """관리자 도우미가 부르는 Gemini. 테스트에서는 가짜로 바꿔 끼웁니다. 본인 키는 받지 않습니다."""
    return call_gemini


@router.post("/assistant", response_model=AssistantOut)
def admin_assistant(body: AssistantIn, repo=Depends(get_repo), gemini=Depends(get_admin_gemini)):
    """관리자가 한 말 → AI 가 바꿀 여행지 목록을 제안합니다. DB 는 바꾸지 않습니다."""
    try:
        return propose(body.message, repo, gemini)
    except ChatUnavailable:
        raise HTTPException(status_code=503, detail="지금은 AI 를 쓸 수 없어요. 잠시 뒤 다시 해 주세요.")


# ---------------------------------------------------------------- 사용자 (지우기는 없음: 정지만)

def _with_counts(rows: list[dict], repo) -> list[dict]:
    counts = repo.count_favorites([row["id"] for row in rows])
    return [dict(row, favorite_count=counts.get(row["id"], 0)) for row in rows]


@router.get("/users", response_model=AdminUserPage)
def list_users(
    q: str | None = Query(default=None, max_length=50, description="이메일 일부"),
    cursor: int | None = Query(default=None, ge=0, description="이전 응답의 next_cursor"),
    size: int = Query(default=20, ge=1, le=50),
    repo=Depends(get_repo),
):
    rows = repo.list_users(q=q, after_no=cursor, size=size)
    items, next_cursor = cut_page(rows, size, key="no")
    return {"items": _with_counts(items, repo), "next_cursor": next_cursor}


@router.patch("/users/{user_id}", response_model=AdminUser)
def set_suspended(
    user_id: uuid.UUID,
    body: AdminUserPatch,
    admin: User = Depends(get_admin_user),
    repo=Depends(get_repo),
):
    # 관리자가 자기 자신을 정지하면 풀어 줄 사람이 없을 수 있어 막습니다.
    if body.suspended and str(user_id) == admin.id:
        raise HTTPException(status_code=400, detail="자기 자신은 정지할 수 없습니다.")
    row = repo.set_suspended(str(user_id), body.suspended)
    if row is None:
        raise HTTPException(status_code=404, detail="사용자를 찾을 수 없습니다.")
    return _with_counts([row], repo)[0]


# ---------------------------------------------------------------- 여행지 (지우기는 없음: 숨기기만)

@router.get("/spots", response_model=AdminSpotPage)
def list_spots(
    q: str | None = Query(default=None, max_length=50, description="이름 또는 한 줄 소개에 든 글자"),
    hidden: bool | None = Query(default=None, description="true = 숨긴 곳만, false = 보이는 곳만"),
    cursor: int | None = Query(default=None, ge=0, description="이전 응답의 next_cursor"),
    size: int = Query(default=20, ge=1, le=50),
    repo=Depends(get_repo),
):
    rows = repo.admin_list_spots(q=q, hidden=hidden, after_id=cursor, size=size)
    items, next_cursor = cut_page(rows, size)
    return {"items": items, "next_cursor": next_cursor}


@router.post("/spots", response_model=AdminSpot, status_code=201)
def add_spot(body: SpotCreate, repo=Depends(get_repo)):
    values = body.model_dump()
    check_values(values)
    # 관리자가 손으로 넣은 곳은 source 를 admin 으로 적어 받아 온 데이터와 구분합니다.
    row = {**values, "source": "admin", "source_id": uuid.uuid4().hex, "hidden": False}
    return repo.add_spot(row)


@router.patch("/spots/{spot_id}", response_model=AdminSpot)
def update_spot(spot_id: int, body: SpotPatch, repo=Depends(get_repo)):
    changes = body.model_dump(exclude_unset=True)   # 보낸 칸만
    if not changes:
        raise HTTPException(status_code=400, detail="고칠 내용이 없습니다.")
    check_values(changes)
    row = repo.update_spot(spot_id, clean_for_save(changes))
    if row is None:
        raise HTTPException(status_code=404, detail="관광지를 찾을 수 없습니다.")
    return row
