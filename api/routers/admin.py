"""관리자만 쓰는 주소. 모든 주소에 get_admin_user 를 붙입니다(router 의 dependencies).

관리자인지는 서버가 정합니다. 환경변수 ADMIN_EMAILS 에 적힌 이메일로 로그인한 사람만 통과합니다.
지우는 주소는 만들지 않습니다. 여행지는 숨기고, 사용자는 정지합니다. 둘 다 되돌릴 수 있습니다.
"""

from fastapi import APIRouter, Depends

from auth import get_admin_user
from schemas import AdminMe, User

router = APIRouter(prefix="/admin", tags=["관리자"], dependencies=[Depends(get_admin_user)])


@router.get("/me", response_model=AdminMe)
def admin_me(admin: User = Depends(get_admin_user)):
    """화면이 관리자 메뉴를 보여도 되는지 확인할 때 씁니다. 관리자가 아니면 403."""
    return {"id": admin.id, "email": admin.email}
