"""챗봇 주소: Gemini 는 가짜로 바꿔 끼워 약속만 확인합니다."""

import json

import pytest

import main
from routers.chat import get_gemini
from services.chat import ChatUnavailable


def fake_gemini(reply):
    """호출 내용을 calls 에 모으고, reply(글자 또는 예외)를 돌려주는 가짜."""
    calls = []

    def call(system_prompt, contents):
        calls.append((system_prompt, contents))
        if isinstance(reply, Exception):
            raise reply
        return reply

    call.calls = calls
    return call


@pytest.fixture
def use_gemini():
    def _use(reply):
        fake = fake_gemini(reply)
        main.app.dependency_overrides[get_gemini] = lambda: fake
        return fake

    yield _use
    main.app.dependency_overrides.pop(get_gemini, None)


def ok(answer="김녕해변을 추천해요.", ids=(2,)):
    return json.dumps({"answer": answer, "spot_ids": list(ids)}, ensure_ascii=False)


def test_answer_with_spot_cards(client, use_gemini):
    use_gemini(ok())
    body = client.post("/chat", json={"message": "바다 추천해 줘"}).json()
    assert body["answer"] == "김녕해변을 추천해요."
    assert [s["id"] for s in body["spots"]] == [2]
    assert body["spots"][0]["title"] == "김녕해변"


def test_invented_and_duplicate_ids_are_dropped(client, use_gemini):
    use_gemini(ok(ids=[999, 2, 2, 0]))
    assert [s["id"] for s in client.post("/chat", json={"message": "x"}).json()["spots"]] == [2]


def test_at_most_five_cards(client, use_gemini):
    use_gemini(ok(ids=range(1, 10)))
    assert len(client.post("/chat", json={"message": "x"}).json()["spots"]) == 5


def test_prompt_has_only_site_spots_and_history_is_trimmed(client, use_gemini):
    fake = use_gemini(ok())
    history = [{"role": "user" if i % 2 == 0 else "model", "text": f"말{i}"} for i in range(14)]
    client.post("/chat", json={"message": "지금 질문", "history": history})
    prompt, contents = fake.calls[0]
    assert "제주목관아" in prompt and "고성오일시장" in prompt
    assert len(contents) == 11                       # 이전 10개 + 지금 질문
    assert contents[0]["parts"][0]["text"] == "말4"   # 오래된 것부터 잘림
    assert contents[-1] == {"role": "user", "parts": [{"text": "지금 질문"}]}


@pytest.mark.parametrize(
    "reply", [ChatUnavailable("키 없음"), "JSON 아님", json.dumps({"answer": " ", "spot_ids": []}), "[1]"]
)
def test_gemini_trouble_is_503(client, use_gemini, reply):
    use_gemini(reply)
    assert client.post("/chat", json={"message": "x"}).status_code == 503


def test_bad_request_is_422(client, use_gemini):
    use_gemini(ok())
    assert client.post("/chat", json={"message": ""}).status_code == 422
    assert client.post("/chat", json={"message": "가" * 501}).status_code == 422
    assert client.post("/chat", json={"message": "x", "history": [{"role": "bot", "text": "a"}]}).status_code == 422


def test_no_key_is_503(client, monkeypatch):
    from config import settings

    monkeypatch.setattr(settings, "gemini_api_key", "")
    assert client.post("/chat", json={"message": "x"}).status_code == 503
