"""챗봇 주소: 로그인 · 무료 3번 · 본인 키 · 호출 제한. Gemini 는 가짜로 바꿔 끼워 약속만 확인합니다."""

import json

import httpx
import pytest

import main
from config import settings
from routers.chat import get_gemini, get_limiter
from services import chat as chat_service
from services.chat import BadApiKey, ChatUnavailable
from services.ratelimit import RateLimiter

A = {"Authorization": "Bearer token-a"}   # conftest 의 가짜 로그인 사용자
B = {"Authorization": "Bearer token-b"}
OWN = "AIzaSyOwnKeyOwnKeyOwnKeyOwnKeyOwnKey123"   # 본인 키 모양(영문·숫자 20자 이상)


def fake_gemini(reply):
    """호출 내용을 calls 에 모으고, reply(글자 또는 예외)를 돌려주는 가짜."""
    calls = []

    def call(system_prompt, contents, api_key=None):
        calls.append((system_prompt, contents, api_key))
        if isinstance(reply, Exception):
            raise reply
        return reply

    call.calls = calls
    return call


@pytest.fixture(autouse=True)
def server_key(monkeypatch):
    """서버 Gemini 키가 있는 상태로 시작합니다. (진짜 키는 쓰지 않음)"""
    monkeypatch.setattr(settings, "gemini_api_key", "server-key")
    monkeypatch.setattr(settings, "chat_free_limit", 3)


@pytest.fixture
def use_gemini():
    def _use(reply):
        fake = fake_gemini(reply)
        main.app.dependency_overrides[get_gemini] = lambda: fake
        return fake

    # 테스트마다 새 호출 제한기 (서로 영향을 주지 않게)
    limiter = RateLimiter(max_calls=100)
    main.app.dependency_overrides[get_limiter] = lambda: limiter
    yield _use
    main.app.dependency_overrides.pop(get_gemini, None)
    main.app.dependency_overrides.pop(get_limiter, None)


def ok(answer="김녕해변을 추천해요.", ids=(2,)):
    return json.dumps({"answer": answer, "spot_ids": list(ids)}, ensure_ascii=False)


def ask(client, headers=A, message="바다 추천해 줘", **extra):
    return client.post("/chat", json={"message": message, **extra}, headers=headers)


# ---------------------------------------------------------------- 로그인

def test_login_is_required(client, use_gemini):
    fake = use_gemini(ok())
    assert client.post("/chat", json={"message": "x"}).status_code == 401
    assert client.post("/chat", json={"message": "x"}, headers={"Authorization": "Bearer wrong-token"}).status_code == 401
    assert client.get("/chat/usage").status_code == 401
    assert fake.calls == []   # 로그인 안 한 요청은 Gemini 에 닿지 않음


# ---------------------------------------------------------------- 답과 카드

def test_answer_with_spot_cards(client, use_gemini):
    use_gemini(ok())
    body = ask(client).json()
    assert body["answer"] == "김녕해변을 추천해요."
    assert [s["id"] for s in body["spots"]] == [2]
    assert body["spots"][0]["title"] == "김녕해변"
    assert body["free_left"] == 2 and body["own_key"] is False


def test_invented_and_duplicate_ids_are_dropped(client, use_gemini):
    use_gemini(ok(ids=[999, 2, 2, 0]))
    assert [s["id"] for s in ask(client).json()["spots"]] == [2]


def test_at_most_five_cards(client, use_gemini):
    use_gemini(ok(ids=range(1, 10)))
    assert len(ask(client).json()["spots"]) == 5


def test_prompt_has_only_site_spots_and_history_is_trimmed(client, use_gemini):
    fake = use_gemini(ok())
    history = [{"role": "user" if i % 2 == 0 else "model", "text": f"말{i}"} for i in range(14)]
    ask(client, message="지금 질문", history=history)
    prompt, contents, _ = fake.calls[0]
    assert "제주목관아" in prompt and "고성오일시장" in prompt
    assert len(contents) == 11                       # 이전 10개 + 지금 질문
    assert contents[0]["parts"][0]["text"] == "말4"   # 오래된 것부터 잘림
    assert contents[-1] == {"role": "user", "parts": [{"text": "지금 질문"}]}


@pytest.mark.parametrize(
    "reply", [ChatUnavailable("키 없음"), "JSON 아님", json.dumps({"answer": " ", "spot_ids": []}), "[1]"]
)
def test_gemini_trouble_is_503(client, use_gemini, reply):
    use_gemini(reply)
    r = ask(client)
    assert r.status_code == 503 and r.json()["detail"]["code"] == "unavailable"


def test_bad_request_is_422(client, use_gemini):
    use_gemini(ok())
    assert ask(client, message="").status_code == 422
    assert ask(client, message="가" * 501).status_code == 422
    assert ask(client, history=[{"role": "bot", "text": "a"}]).status_code == 422


# ---------------------------------------------------------------- 무료 3번

def test_three_free_then_blocked(client, repo, use_gemini):
    fake = use_gemini(ok())
    assert [ask(client).json()["free_left"] for _ in range(3)] == [2, 1, 0]
    r = ask(client)
    assert r.status_code == 429 and r.json()["detail"]["code"] == "free_limit_reached"
    assert len(fake.calls) == 3          # 4번째는 Gemini 를 부르지 않음
    assert repo.chat_used == {"user-a": 3}


def test_free_count_is_per_user(client, use_gemini):
    use_gemini(ok())
    for _ in range(3):
        ask(client, A)
    assert ask(client, A).status_code == 429
    assert ask(client, B).json()["free_left"] == 2   # 다른 사람은 그대로 3번


def test_failed_answer_gives_the_free_try_back(client, repo, use_gemini):
    use_gemini(ChatUnavailable("Gemini 장애"))
    assert ask(client).status_code == 503
    assert repo.chat_used == {"user-a": 0}


def test_no_server_key_is_503_and_costs_nothing(client, repo, use_gemini, monkeypatch):
    fake = use_gemini(ok())
    monkeypatch.setattr(settings, "gemini_api_key", "")
    assert ask(client).status_code == 503
    assert repo.chat_used == {} and fake.calls == []


def test_usage_endpoint(client, use_gemini):
    use_gemini(ok())
    assert client.get("/chat/usage", headers=A).json() == {"free_limit": 3, "free_used": 0, "free_left": 3}
    ask(client)
    assert client.get("/chat/usage", headers=A).json() == {"free_limit": 3, "free_used": 1, "free_left": 2}
    assert client.get("/chat/usage", headers=B).json()["free_left"] == 3


# ---------------------------------------------------------------- 본인 키

def test_own_key_is_used_and_not_counted(client, repo, use_gemini):
    fake = use_gemini(ok())
    body = ask(client, headers={**A, "X-Gemini-Key": OWN}).json()
    assert body["free_left"] is None and body["own_key"] is True
    assert fake.calls[0][2] == OWN       # Gemini 호출에 본인 키가 쓰임
    assert repo.chat_used == {}          # 무료 횟수는 그대로


def test_own_key_works_after_free_is_used_up(client, use_gemini):
    use_gemini(ok())
    for _ in range(3):
        ask(client)
    assert ask(client).status_code == 429
    assert ask(client, headers={**A, "X-Gemini-Key": OWN}).status_code == 200


def test_own_key_works_even_without_server_key(client, use_gemini, monkeypatch):
    use_gemini(ok())
    monkeypatch.setattr(settings, "gemini_api_key", "")
    assert ask(client, headers={**A, "X-Gemini-Key": OWN}).status_code == 200


def test_malformed_own_key_is_rejected_before_gemini(client, repo, use_gemini):
    fake = use_gemini(ok())
    for bad in ["short", "a" * 19, "a" * 101, "has space " + "a" * 20, "key;drop table"]:
        r = ask(client, headers={**A, "X-Gemini-Key": bad})
        assert r.status_code == 400 and r.json()["detail"]["code"] == "bad_key", bad
    assert fake.calls == [] and repo.chat_used == {}


def test_gemini_rejecting_own_key_is_400(client, repo, use_gemini):
    use_gemini(BadApiKey("거절"))
    r = ask(client, headers={**A, "X-Gemini-Key": OWN})
    assert r.status_code == 400 and r.json()["detail"]["code"] == "bad_key"
    assert repo.chat_used == {}


def test_own_key_is_never_in_the_response(client, use_gemini):
    use_gemini(ok())
    r = ask(client, headers={**A, "X-Gemini-Key": OWN})
    assert OWN not in r.text


# ---------------------------------------------------------------- 호출 제한

def test_rate_limit_per_user(client, use_gemini):
    use_gemini(ok())
    limiter = RateLimiter(max_calls=2)
    main.app.dependency_overrides[get_limiter] = lambda: limiter
    assert ask(client, A).status_code == 200
    assert ask(client, A).status_code == 200
    r = ask(client, A)
    assert r.status_code == 429 and r.json()["detail"]["code"] == "rate_limited"
    assert ask(client, B).status_code == 200                                       # 다른 사람은 영향 없음
    assert ask(client, {**A, "X-Gemini-Key": OWN}).status_code == 429             # 본인 키도 같은 제한


def test_rate_limited_call_does_not_use_a_free_try(client, repo, use_gemini):
    use_gemini(ok())
    limiter = RateLimiter(max_calls=1)
    main.app.dependency_overrides[get_limiter] = lambda: limiter
    ask(client)
    ask(client)   # 막힘
    assert repo.chat_used == {"user-a": 1}


def test_limiter_window_expires():
    now = [0.0]
    limiter = RateLimiter(max_calls=2, per_seconds=60, clock=lambda: now[0])
    assert limiter.allow("u") and limiter.allow("u") and not limiter.allow("u")
    now[0] = 59
    assert not limiter.allow("u")
    now[0] = 61
    assert limiter.allow("u")


# ---------------------------------------------------------------- 진짜 호출부(call_gemini) — 네트워크 없이

class FakeResponse:
    def __init__(self, status, text="{}"):
        self.status_code, self.text = status, text

    def raise_for_status(self):
        if self.status_code >= 400:
            raise httpx.HTTPStatusError("x", request=httpx.Request("POST", "https://example.org"), response=self)

    def json(self):
        return {"candidates": [{"content": {"parts": [{"text": ok()}]}}]}


def patch_post(monkeypatch, response):
    seen = {}

    def post(url, headers, json, timeout):
        seen.update(url=url, headers=headers)
        return response

    monkeypatch.setattr(chat_service.httpx, "post", post)
    return seen


def test_call_gemini_sends_key_in_header_not_url(monkeypatch):
    seen = patch_post(monkeypatch, FakeResponse(200))
    assert chat_service.call_gemini("sys", [], OWN) == ok()
    assert seen["headers"]["x-goog-api-key"] == OWN and OWN not in seen["url"]
    chat_service.call_gemini("sys", [])
    assert seen["headers"]["x-goog-api-key"] == "server-key"   # 본인 키가 없으면 서버 키


@pytest.mark.parametrize("status,text", [(401, ""), (403, ""), (400, "API key not valid. Please pass a valid API key.")])
def test_call_gemini_maps_rejected_own_key(monkeypatch, status, text):
    patch_post(monkeypatch, FakeResponse(status, text))
    with pytest.raises(BadApiKey):
        chat_service.call_gemini("sys", [], OWN)
    with pytest.raises(ChatUnavailable):          # 서버 키가 거절당한 것은 사용자 잘못이 아님
        chat_service.call_gemini("sys", [])


def test_call_gemini_other_errors_are_unavailable_and_hide_key(monkeypatch):
    patch_post(monkeypatch, FakeResponse(503))
    with pytest.raises(ChatUnavailable) as e:
        chat_service.call_gemini("sys", [], OWN)
    assert OWN not in str(e.value)
