"""챗봇 주소: 로그인한 사람이 이 사이트 관광지 안에서 묻고 답합니다.

한도: 사람마다 무료 3번, 그 뒤에는 헤더 X-Gemini-Key 로 보낸 본인 키 (docs/api.md).
본인 키는 그 요청의 Gemini 호출에만 쓰고 저장·기록하지 않습니다.
"""

from fastapi import APIRouter, Depends, Header, HTTPException

from auth import get_current_user
from config import settings
from repo import get_repo
from schemas import ChatIn, ChatOut, ChatUsage, User
from services.chat import (
    BadApiKey,
    ChatUnavailable,
    FreeLimitReached,
    RateLimited,
    call_gemini,
    clean_own_key,
    free_usage,
    run_chat,
)
from services.ratelimit import RateLimiter

router = APIRouter(tags=["챗봇"])

_limiter = RateLimiter(max_calls=settings.chat_rate_per_minute)


def get_gemini():
    """Gemini 를 부르는 함수. 테스트에서는 가짜로 바꿔 끼웁니다."""
    return call_gemini


def get_limiter():
    return _limiter


def _error(status: int, code: str, message: str) -> HTTPException:
    return HTTPException(status_code=status, detail={"code": code, "message": message})


@router.post("/chat", response_model=ChatOut)
def chat(
    body: ChatIn,
    x_gemini_key: str | None = Header(default=None),
    user: User = Depends(get_current_user),
    repo=Depends(get_repo),
    gemini=Depends(get_gemini),
    limiter=Depends(get_limiter),
):
    history = [t.model_dump() for t in body.history]
    try:
        own_key = clean_own_key(x_gemini_key)
        return run_chat(user.id, body.message, history, own_key, repo, gemini, limiter)
    except RateLimited:
        raise _error(429, "rate_limited", "너무 빨라요. 잠시 뒤 다시 해 주세요.")
    except FreeLimitReached:
        raise _error(429, "free_limit_reached", "무료 이용 횟수를 다 썼어요. 본인의 Gemini API 키를 넣으면 계속 쓸 수 있어요.")
    except BadApiKey:
        raise _error(400, "bad_key", "입력한 API 키를 사용할 수 없어요. 키를 다시 확인해 주세요.")
    except ChatUnavailable:
        raise _error(503, "unavailable", "지금은 답할 수 없어요. 잠시 뒤 다시 해 주세요.")


@router.get("/chat/usage", response_model=ChatUsage)
def chat_usage(user: User = Depends(get_current_user), repo=Depends(get_repo)):
    return free_usage(user.id, repo)
