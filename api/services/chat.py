"""챗봇의 일: 질문 + 이 사이트 관광지 목록 → Gemini → 답과 추천 관광지.

Gemini 는 지어내는 일이 있어서, 답에 붙은 관광지 번호가 DB 목록에 없으면 버립니다.
Gemini 를 부르는 함수(call_gemini)는 인자로 받습니다. 테스트에서는 가짜로 바꿔 끼웁니다.
"""

import json
import re

import httpx

from config import settings

HISTORY_LIMIT = 10      # 서버에 보낼 이전 대화 개수
MAX_PICKS = 5           # 카드로 붙일 관광지 최대 개수
GEMINI_URL = "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"


class ChatUnavailable(Exception):
    """키가 없거나 Gemini 가 답하지 못했을 때. 주소(라우터)에서 503 으로 바꿉니다."""


class BadApiKey(Exception):
    """사용자가 보낸 본인 키를 Gemini 가 받아 주지 않을 때. (400)"""


class FreeLimitReached(Exception):
    """무료 횟수를 다 썼을 때. 본인 키를 넣어야 합니다. (429)"""


class RateLimited(Exception):
    """짧은 시간에 너무 많이 불렀을 때. (429)"""


# 본인 키 모양: 영문·숫자·-·_ 20~100자. 모양이 틀리면 Gemini 에 보내지도 않습니다.
_KEY_PATTERN = re.compile(r"[A-Za-z0-9_-]{20,100}")


def clean_own_key(raw: str | None) -> str | None:
    """헤더로 받은 본인 키를 다듬습니다. 없으면 None, 모양이 틀리면 BadApiKey."""
    if raw is None or not raw.strip():
        return None
    key = raw.strip()
    if not _KEY_PATTERN.fullmatch(key):
        raise BadApiKey("키 모양이 올바르지 않습니다.")
    return key


def build_system_prompt(briefs: list[dict]) -> str:
    lines = [
        f"{b['id']}|{b['title']}|{b['area']}|{b['category']}|{b.get('one_liner') or ''}|{','.join(b.get('theme_tags') or [])}"
        for b in briefs
    ]
    return (
        "너는 제주 여행 사이트 '제주 한 바퀴'의 안내 챗봇이다. 한국어로 짧고 친근하게 답한다.\n"
        "규칙:\n"
        "1. 아래 [관광지 목록]에 있는 곳만 추천한다. 목록에 없는 장소는 이름도 꺼내지 않는다.\n"
        "2. 추천할 때는 그 곳의 id 를 spot_ids 에 넣는다(최대 5개). 추천할 곳이 없으면 빈 배열.\n"
        "3. 제주 여행과 상관없는 질문에는 정중히 거절하고, 제주 여행 질문을 권한다.\n"
        "4. 목록에 없는 정보(영업시간, 가격 등)는 모른다고 말한다.\n"
        '답은 JSON {"answer": 글, "spot_ids": [번호]} 로만 낸다.\n\n'
        "[관광지 목록] id|이름|지역|분류|한 줄 소개|주제\n" + "\n".join(lines)
    )


CHAT_SCHEMA = {
    "type": "OBJECT",
    "properties": {
        "answer": {"type": "STRING"},
        "spot_ids": {"type": "ARRAY", "items": {"type": "INTEGER"}},
    },
    "required": ["answer", "spot_ids"],
}


def call_gemini(system_prompt: str, contents: list[dict], api_key: str | None = None, schema: dict | None = None) -> str:
    """Gemini 를 한 번 불러 JSON 글자를 돌려줍니다. api_key 가 없으면 서버 키를 씁니다.
    schema 를 주면 그 모양의 JSON 을 받습니다(관리자 도우미). 기본은 챗봇 모양.
    실패하면 ChatUnavailable. 본인 키가 거절당하면 BadApiKey. (키는 기록하지 않습니다)"""
    key = api_key or settings.gemini_api_key
    if not key:
        raise ChatUnavailable("GEMINI_API_KEY 가 없습니다.")
    body = {
        "systemInstruction": {"parts": [{"text": system_prompt}]},
        "contents": contents,
        "generationConfig": {
            "maxOutputTokens": 1024,   # 답이 끝없이 길어져 비용이 새지 않게
            "responseMimeType": "application/json",
            "responseSchema": schema or CHAT_SCHEMA,
        },
    }
    try:
        res = httpx.post(
            GEMINI_URL.format(model=settings.gemini_model),
            headers={"x-goog-api-key": key},   # 키는 주소에 넣지 않습니다(로그에 남기 때문)
            json=body,
            timeout=30,
        )
        res.raise_for_status()
        return res.json()["candidates"][0]["content"]["parts"][0]["text"]
    except httpx.HTTPStatusError as e:
        code = e.response.status_code
        # 본인 키가 틀리면 Google 은 400(API key not valid) 또는 401·403 을 줍니다.
        if api_key and (code in (401, 403) or (code == 400 and "API key" in e.response.text)):
            raise BadApiKey("본인 키를 Gemini 가 받아 주지 않습니다.") from e
        raise ChatUnavailable(f"Gemini 호출 실패: HTTP {code}") from e
    except (httpx.HTTPError, KeyError, IndexError, ValueError) as e:
        raise ChatUnavailable(f"Gemini 호출 실패: {type(e).__name__}") from e


def answer_chat(message: str, history: list[dict], repo, gemini=call_gemini, api_key: str | None = None) -> dict:
    """→ {"answer": 글, "spots": [DB 관광지...]}"""
    briefs = repo.list_spot_briefs()
    contents = [{"role": t["role"], "parts": [{"text": t["text"]}]} for t in history[-HISTORY_LIMIT:]]
    contents.append({"role": "user", "parts": [{"text": message}]})

    raw = gemini(build_system_prompt(briefs), contents, api_key)
    try:
        data = json.loads(raw)
        answer = str(data["answer"]).strip()
        ids = [int(i) for i in data.get("spot_ids", [])]
    except (ValueError, KeyError, TypeError, AttributeError) as e:
        raise ChatUnavailable("Gemini 답을 읽지 못했습니다.") from e
    if not answer:
        raise ChatUnavailable("Gemini 가 빈 답을 줬습니다.")

    # 지어낸 번호·중복은 버리고, DB 에 있는 곳만 순서대로 담습니다.
    valid = {b["id"] for b in briefs}
    picked = []
    for i in ids:
        if i in valid and i not in picked:
            picked.append(i)
    spots = [s for s in (repo.get_spot(i) for i in picked[:MAX_PICKS]) if s]
    return {"answer": answer, "spots": spots}


def run_chat(user_id: str, message: str, history: list[dict], own_key: str | None, repo, gemini, limiter) -> dict:
    """한도를 지키며 챗봇을 한 번 돌립니다.

    1) 1분 호출 한도  2) 본인 키가 없으면 무료 횟수를 하나 쓰고(한도면 FreeLimitReached)
    3) Gemini 호출. 서버 키로 답하지 못했으면 쓴 횟수를 돌려줍니다.
    """
    if not limiter.allow(user_id):
        raise RateLimited()

    if own_key:
        free_left = None
    else:
        if not settings.gemini_api_key:
            raise ChatUnavailable("서버에 Gemini 키가 없습니다.")  # 횟수를 쓰기 전에 거릅니다
        used = repo.consume_free_chat(user_id, settings.chat_free_limit)
        if used < 0:
            raise FreeLimitReached()
        free_left = settings.chat_free_limit - used

    try:
        result = answer_chat(message, history, repo, gemini, api_key=own_key)
    except (ChatUnavailable, BadApiKey):
        if not own_key:
            repo.refund_free_chat(user_id)
        raise
    return {**result, "free_left": free_left, "own_key": bool(own_key)}


def free_usage(user_id: str, repo) -> dict:
    used = repo.get_free_chat_used(user_id)
    limit = settings.chat_free_limit
    return {"free_limit": limit, "free_used": min(used, limit), "free_left": max(limit - used, 0)}
