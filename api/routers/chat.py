"""챗봇 주소: 질문을 받아 이 사이트 관광지 안에서 답합니다. 누구나 쓸 수 있습니다."""

from fastapi import APIRouter, Depends, HTTPException

from repo import get_repo
from schemas import ChatIn, ChatOut
from services.chat import ChatUnavailable, answer_chat, call_gemini

router = APIRouter(tags=["챗봇"])


def get_gemini():
    """Gemini 를 부르는 함수. 테스트에서는 가짜로 바꿔 끼웁니다."""
    return call_gemini


@router.post("/chat", response_model=ChatOut)
def chat(body: ChatIn, repo=Depends(get_repo), gemini=Depends(get_gemini)):
    history = [t.model_dump() for t in body.history]
    try:
        return answer_chat(body.message, history, repo, gemini)
    except ChatUnavailable:
        raise HTTPException(status_code=503, detail="지금은 답할 수 없어요. 잠시 뒤 다시 해 주세요.")
