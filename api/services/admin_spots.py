"""관리자가 여행지를 넣고 고칠 때 확인하는 규칙. 주소(routers)는 이 함수를 불러 확인만 받습니다.

화면에서도 같은 것을 먼저 확인하지만, 믿을 수 있는 확인은 여기입니다.
잘못된 값이면 422 와 함께 사람이 읽을 문장을 돌려줍니다. 화면은 그 문장을 그대로 보여 줍니다.
"""

from fastapi import HTTPException

from constants import AREAS, CATEGORIES, THEMES

# 제주도 대략의 범위 (본섬·우도·가파도·마라도를 덮는 넉넉한 상자). 이 밖의 좌표는 잘못 넣은 것으로 봅니다.
JEJU_LAT = (33.1, 33.6)
JEJU_LNG = (126.1, 127.0)

REQUIRED = ("title", "category", "area")


def check_values(values: dict) -> None:
    """보낸 칸만 확인합니다. 빠진 칸은 확인하지 않고, 보낸 칸이 틀리면 422."""
    for key in REQUIRED:
        if key in values and values[key] is None:
            raise HTTPException(status_code=422, detail="빈 값(null)으로는 고칠 수 없습니다.")

    if "title" in values and not values["title"].strip():
        raise HTTPException(status_code=422, detail="제목을 적어 주세요.")
    if "category" in values and values["category"] not in CATEGORIES:
        raise HTTPException(status_code=422, detail="분류는 정해 둔 목록에서만 고를 수 있습니다.")
    if "area" in values and values["area"] not in AREAS:
        raise HTTPException(status_code=422, detail="지역은 정해 둔 목록에서만 고를 수 있습니다.")
    if "theme_tags" in values and values["theme_tags"] is not None:
        if any(tag not in THEMES for tag in values["theme_tags"]):
            raise HTTPException(status_code=422, detail="테마는 정해 둔 목록에서만 고를 수 있습니다.")

    if "lat" in values or "lng" in values:
        lat, lng = values.get("lat"), values.get("lng")
        if (lat is None) != (lng is None):
            raise HTTPException(status_code=422, detail="위도와 경도는 둘 다 넣거나, 둘 다 비워 주세요.")
        if lat is not None and not (JEJU_LAT[0] <= lat <= JEJU_LAT[1] and JEJU_LNG[0] <= lng <= JEJU_LNG[1]):
            raise HTTPException(status_code=422, detail="제주 바깥의 좌표예요. 제주도 안의 위치를 넣어 주세요.")

    for key in ("image_url", "image_source_url"):
        value = values.get(key)
        if value and not value.startswith("https://"):
            raise HTTPException(status_code=422, detail="주소는 https:// 로 시작해야 합니다.")


def clean_for_save(changes: dict) -> dict:
    """출처 칸을 빈 글자로 보내면 '출처 없음'(null)으로 저장합니다. 사진을 바꿀 때 옛 출처가 남지 않게 합니다."""
    for key in ("image_credit", "image_source_url"):
        if changes.get(key) == "":
            changes[key] = None
    return changes


def cut_page(rows: list[dict], size: int, key: str = "id") -> tuple[list[dict], int | None]:
    """size+1 개를 받아 와서, size 개만 돌려주고 다음 묶음의 커서(key 칸의 마지막 값)를 정합니다."""
    if len(rows) > size:
        items = rows[:size]
        return items, items[-1][key]
    return rows, None
