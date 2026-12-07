"""관리자 AI 도우미: 말 → 제안만 돌려주고, 제안은 저장 규칙으로 한 줄씩 확인합니다. Gemini 는 가짜로 바꿔 끼웁니다."""

import json

import pytest

import auth
import main
from config import settings
from routers.admin import get_admin_gemini
from schemas import User

ADMIN_HEADERS = {"Authorization": "Bearer token-admin"}
GUEST_HEADERS = {"Authorization": "Bearer token-guest"}


@pytest.fixture(autouse=True)
def admin_setup(monkeypatch):
    monkeypatch.setattr(settings, "admin_emails", {"admin@example.com"})
    monkeypatch.setattr(settings, "gemini_api_key", "server-key")
    tokens = {
        "token-admin": User(id="admin-1", email="admin@example.com"),
        "token-guest": User(id="guest-1", email="guest@example.com"),
    }
    monkeypatch.setattr(auth, "verify_token", lambda token: tokens.get(token))


def fake_gemini(reply):
    """호출 내용을 calls 에 모으고, reply(글자 또는 예외)를 돌려주는 가짜."""
    calls = []

    def call(system_prompt, contents, api_key=None, schema=None):
        calls.append({"prompt": system_prompt, "api_key": api_key, "schema": schema})
        if isinstance(reply, Exception):
            raise reply
        return reply

    call.calls = calls
    return call


def use_gemini(fake):
    main.app.dependency_overrides[get_admin_gemini] = lambda: fake


@pytest.fixture(autouse=True)
def clear_overrides():
    yield
    main.app.dependency_overrides.pop(get_admin_gemini, None)


def ask(client, message="테스트", headers=ADMIN_HEADERS):
    return client.post("/admin/assistant", json={"message": message}, headers=headers)


# ---------- 권한 ----------

def test_guest_gets_403(client):
    use_gemini(fake_gemini("{}"))
    assert ask(client, headers=GUEST_HEADERS).status_code == 403


def test_no_token_gets_401(client):
    assert client.post("/admin/assistant", json={"message": "x"}).status_code == 401


# ---------- 제안 ----------

def test_proposal_is_returned_but_db_is_not_changed(client, repo):
    target = repo.spots[0]
    original_title = target["title"]
    reply = json.dumps({
        "reply": "추가하고 고쳤어요.",
        "actions": [
            {"op": "create", "values": {"title": "새 해변", "category": "바다", "area": "제주시 동쪽", "theme_tags": ["봄날"]}},
            {"op": "update", "spot_id": target["id"], "values": {"one_liner": "바다가 맑아요"}},
            {"op": "hide", "spot_id": target["id"]},
        ],
    }, ensure_ascii=False)
    use_gemini(fake_gemini(reply))

    res = ask(client, "새 해변 추가하고 첫 곳 소개 고쳐 줘")
    assert res.status_code == 200
    body = res.json()
    assert body["reply"] == "추가하고 고쳤어요."
    assert [a["ok"] for a in body["actions"]] == [True, True, True]
    assert body["actions"][0]["values"]["title"] == "새 해변"
    assert body["actions"][2]["values"] == {"hidden": True}

    # 제안만 돌려줍니다. 저장은 화면이 기존 주소로 합니다.
    assert repo.get_spot(target["id"], include_hidden=True)["title"] == original_title
    assert not any(s["title"] == "새 해변" for s in repo.spots)


def test_bad_proposals_are_marked_not_ok(client, repo):
    target = repo.spots[0]["id"]
    reply = json.dumps({
        "reply": "정리했어요.",
        "actions": [
            {"op": "create", "values": {"title": "가짜 분류", "category": "우주", "area": "제주시 동쪽"}},
            {"op": "update", "spot_id": 999999, "values": {"title": "없는 곳"}},
            {"op": "update", "spot_id": target, "values": {"lat": 10.0, "lng": 10.0}},
            {"op": "delete", "spot_id": target},
        ],
    }, ensure_ascii=False)
    use_gemini(fake_gemini(reply))

    actions = ask(client).json()["actions"]
    assert [a["ok"] for a in actions] == [False, False, False, False]
    assert "분류" in actions[0]["note"]
    assert "목록에 없는" in actions[1]["note"]
    assert "고칠 내용" in actions[2]["note"]   # 좌표는 AI 에게 맡기지 않아 버려집니다
    assert "알 수 없는" in actions[3]["note"]


def test_actions_are_capped_at_ten(client, repo):
    target = repo.spots[0]["id"]
    reply = json.dumps({"reply": "많아요.", "actions": [{"op": "hide", "spot_id": target}] * 15})
    use_gemini(fake_gemini(reply))
    assert len(ask(client).json()["actions"]) == 10


def test_uses_server_key_and_schema(client):
    fake = fake_gemini(json.dumps({"reply": "좋아요.", "actions": []}))
    use_gemini(fake)
    assert ask(client).status_code == 200
    call = fake.calls[0]
    assert call["api_key"] is None          # 관리자 도우미는 서버 키만 씁니다
    assert call["schema"] is not None
    assert "[분류 목록]" in call["prompt"]


# ---------- 실패 ----------

@pytest.mark.parametrize("raw", ["이건 JSON 이 아님", json.dumps({"reply": "", "actions": []})])
def test_unreadable_or_empty_answer_gives_503(client, raw):
    use_gemini(fake_gemini(raw))
    res = ask(client)
    assert res.status_code == 503


def test_no_server_key_gives_503(client, monkeypatch):
    monkeypatch.setattr(settings, "gemini_api_key", "")
    res = ask(client)
    assert res.status_code == 503
    assert "AI" in res.json()["detail"]
