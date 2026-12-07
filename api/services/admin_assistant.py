"""관리자 AI 도우미: 관리자가 한 말 → Gemini 가 여행지를 어떻게 바꿀지 '제안'.

여기서는 DB 를 바꾸지 않습니다. 제안을 돌려주면 화면이 확인을 받은 뒤 기존 주소
(POST/PATCH /admin/spots)로 저장합니다. 그래서 AI 가 틀려도 관리자가 막을 수 있습니다.
Gemini 가 낸 제안은 믿지 않고, 저장할 때와 같은 규칙으로 한 줄씩 다시 확인합니다.
"""

import json

from fastapi import HTTPException
from pydantic import ValidationError

from constants import AREAS, CATEGORIES, THEMES
from schemas import SpotCreate, SpotPatch
from services.admin_spots import check_values
from services.chat import ChatUnavailable

MAX_ACTIONS = 10   # 한 번에 제안받을 최대 개수 (화면에서 확인하기 쉬운 양)
VALUE_KEYS = ("title", "category", "area", "address", "one_liner", "overview", "theme_tags", "indoor")

# Gemini 가 지켜야 할 답의 모양. 좌표·사진 칸은 일부러 넣지 않습니다(AI 가 지어내기 쉬운 칸).
ADMIN_SCHEMA = {
    "type": "OBJECT",
    "properties": {
        "reply": {"type": "STRING"},
        "actions": {
            "type": "ARRAY",
            "items": {
                "type": "OBJECT",
                "properties": {
                    "op": {"type": "STRING", "enum": ["create", "update", "hide", "show"]},
                    "spot_id": {"type": "INTEGER", "nullable": True},
                    "values": {
                        "type": "OBJECT",
                        "properties": {
                            "title": {"type": "STRING"},
                            "category": {"type": "STRING"},
                            "area": {"type": "STRING"},
                            "address": {"type": "STRING"},
                            "one_liner": {"type": "STRING"},
                            "overview": {"type": "STRING"},
                            "theme_tags": {"type": "ARRAY", "items": {"type": "STRING"}},
                            "indoor": {"type": "BOOLEAN"},
                        },
                    },
                },
                "required": ["op"],
            },
        },
    },
    "required": ["reply", "actions"],
}


def build_admin_prompt(spots: list[dict]) -> str:
    lines = [
        f"{s['id']}|{s['title']}|{s['area']}|{s['category']}|{'숨김' if s.get('hidden') else '보임'}|{s.get('one_liner') or ''}"
        for s in spots
    ]
    return (
        "너는 제주 여행 사이트 '제주 한 바퀴'의 관리자 도우미다. 관리자가 한 말을 읽고 여행지 목록을 어떻게 바꿀지 정한다.\n"
        "규칙:\n"
        '1. 답은 JSON {"reply": 글, "actions": [...]} 로만 낸다. reply 는 관리자에게 하는 짧은 한국어 설명.\n'
        "2. op 는 create(추가), update(고치기), hide(숨기기), show(다시 보이기) 중 하나. 한 번에 최대 10개.\n"
        "3. update/hide/show 는 아래 [여행지 목록]에 있는 번호(spot_id)만 쓴다. 목록에 없는 곳을 지어내지 않는다.\n"
        "4. values 에는 고칠 칸만 넣는다. 쓸 수 있는 칸: title, category, area, address, one_liner, overview, theme_tags, indoor.\n"
        "   create 는 title, category, area 가 꼭 있어야 한다. category 는 [분류 목록], area 는 [지역 목록], "
        "theme_tags 는 [테마 목록]에서 골라 최대 5개.\n"
        "5. 좌표와 사진은 넣지 않는다. overview 는 300자 이내로 짧게 쓴다.\n"
        "6. 정리를 부탁받으면(중복, 잘못된 분류 등) 근거가 분명한 것만 바꾼다. 확신이 없으면 actions 를 비우고 reply 에 이유를 쓴다.\n"
        "7. 제주 여행 사이트와 상관없는 요청은 actions 없이 정중히 거절한다.\n\n"
        f"[분류 목록] {', '.join(CATEGORIES)}\n"
        f"[지역 목록] {', '.join(AREAS)}\n"
        f"[테마 목록] {', '.join(THEMES)}\n\n"
        "[여행지 목록] id|이름|지역|분류|보임·숨김|한 줄 소개\n" + "\n".join(lines)
    )


def _check_action(item: dict, known: dict[int, dict]) -> dict:
    """제안 한 줄을 저장 규칙으로 확인합니다. 안 되는 것은 ok=false 와 이유(note)를 붙입니다."""
    out = {"op": item.get("op"), "spot_id": None, "title": None, "values": {}, "ok": False, "note": ""}
    if out["op"] not in ("create", "update", "hide", "show"):
        out["note"] = "알 수 없는 작업이에요."
        return out

    raw_values = item.get("values") if isinstance(item.get("values"), dict) else {}
    values = {k: v for k, v in raw_values.items() if k in VALUE_KEYS}

    if out["op"] == "create":
        out["title"] = values.get("title")
        try:
            checked = SpotCreate(**values).model_dump()   # 필수 칸·길이·태그 개수 확인
            check_values(checked)                          # 분류·지역·테마 목록 확인
        except HTTPException as e:
            out["note"] = str(e.detail)
            return out
        except (ValidationError, TypeError):
            out["note"] = "추가에 필요한 칸(제목·분류·지역)을 확인해 주세요."
            return out
        out["values"] = checked
        out["ok"] = True
        return out

    try:
        spot_id = int(item.get("spot_id"))
    except (TypeError, ValueError):
        out["note"] = "고칠 여행지를 찾지 못했어요."
        return out
    if spot_id not in known:
        out["note"] = "목록에 없는 여행지예요."
        return out
    out["spot_id"] = spot_id
    out["title"] = known[spot_id]["title"]

    if out["op"] in ("hide", "show"):
        out["values"] = {"hidden": out["op"] == "hide"}
        out["ok"] = True
        return out

    if not values:
        out["note"] = "고칠 내용이 없어요."
        return out
    try:
        checked = SpotPatch(**values).model_dump(exclude_unset=True)
        check_values(checked)
    except HTTPException as e:
        out["note"] = str(e.detail)
        return out
    except (ValidationError, TypeError):
        out["note"] = "고칠 내용을 다시 확인해 주세요."
        return out
    out["values"] = checked
    out["ok"] = True
    return out


def propose(message: str, repo, gemini) -> dict:
    """→ {"reply": 글, "actions": [제안 ...]}. DB 는 바꾸지 않습니다."""
    spots = repo.admin_spot_briefs()
    known = {s["id"]: s for s in spots}
    contents = [{"role": "user", "parts": [{"text": message}]}]

    raw = gemini(build_admin_prompt(spots), contents, None, schema=ADMIN_SCHEMA)   # 서버 키만 씁니다
    try:
        data = json.loads(raw)
        reply = str(data["reply"]).strip()
        items = data.get("actions") or []
        if not isinstance(items, list):
            raise TypeError("actions 가 목록이 아님")
    except (ValueError, KeyError, TypeError) as e:
        raise ChatUnavailable("AI 답을 읽지 못했습니다.") from e
    if not reply:
        raise ChatUnavailable("AI 가 빈 답을 줬습니다.")

    actions = [_check_action(item, known) for item in items[:MAX_ACTIONS] if isinstance(item, dict)]
    return {"reply": reply, "actions": actions}
