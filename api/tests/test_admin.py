"""관리자 문지기 테스트: 관리자 이메일만 /admin 을 쓸 수 있고, 나머지는 막힙니다."""

import pytest

import auth
from config import settings
from schemas import User

ADMIN = User(id="admin-1", email="Admin@Example.com")
GUEST = User(id="user-b", email="guest@example.com")
ANON = User(id="anon-1")  # 익명 로그인: 이메일이 없습니다.
TOKENS = {"token-admin": ADMIN, "token-guest": GUEST, "token-anon": ANON}


@pytest.fixture(autouse=True)
def admin_setup(monkeypatch):
    monkeypatch.setattr(settings, "admin_emails", {"admin@example.com"})
    monkeypatch.setattr(auth, "verify_token", lambda token: TOKENS.get(token))


def test_admin_email_can_call_admin_address(client):
    res = client.get("/admin/me", headers={"Authorization": "Bearer token-admin"})
    assert res.status_code == 200
    assert res.json()["email"] == "Admin@Example.com"


def test_non_admin_gets_403(client):
    res = client.get("/admin/me", headers={"Authorization": "Bearer token-guest"})
    assert res.status_code == 403


def test_anonymous_user_without_email_gets_403(client):
    res = client.get("/admin/me", headers={"Authorization": "Bearer token-anon"})
    assert res.status_code == 403


def test_no_token_gets_401(client):
    assert client.get("/admin/me").status_code == 401


def test_empty_admin_list_blocks_everyone(client, monkeypatch):
    monkeypatch.setattr(settings, "admin_emails", set())
    res = client.get("/admin/me", headers={"Authorization": "Bearer token-admin"})
    assert res.status_code == 403
