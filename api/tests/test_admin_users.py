"""관리자 사용자: 목록(검색·나눠 받기), 이용 정지·해제, 자기 자신은 정지 못 함."""

import uuid

import pytest

import auth
from config import settings
from schemas import User

ADMIN_ID = str(uuid.UUID(int=1))
A_ID = str(uuid.UUID(int=2))
B_ID = str(uuid.UUID(int=3))
ADMIN_HEADERS = {"Authorization": "Bearer token-admin"}
A_HEADERS = {"Authorization": "Bearer token-a"}
GUEST_HEADERS = {"Authorization": "Bearer token-guest"}


@pytest.fixture(autouse=True)
def admin_setup(monkeypatch, repo):
    monkeypatch.setattr(settings, "admin_emails", {"admin@example.com"})
    tokens = {
        "token-admin": User(id=ADMIN_ID, email="admin@example.com"),
        "token-guest": User(id="guest-1", email="guest@example.com"),
        "token-a": User(id=A_ID, email="a@example.com"),
    }
    monkeypatch.setattr(auth, "verify_token", lambda token: tokens.get(token))
    repo.users = [
        {"no": 1, "id": ADMIN_ID, "email": "admin@example.com", "created_at": "2026-12-01T00:00:00+00:00"},
        {"no": 2, "id": A_ID, "email": "a@example.com", "created_at": "2026-12-02T00:00:00+00:00"},
        {"no": 3, "id": B_ID, "email": "bee@example.com", "created_at": "2026-12-03T00:00:00+00:00"},
    ]


def test_guest_gets_403_on_admin_users(client):
    assert client.get("/admin/users", headers=GUEST_HEADERS).status_code == 403


def test_users_newest_first_with_favorite_count(client, repo):
    repo.favorites += [(A_ID, 1), (A_ID, 2)]
    items = client.get("/admin/users", headers=ADMIN_HEADERS).json()["items"]
    assert [u["id"] for u in items] == [B_ID, A_ID, ADMIN_ID]
    assert next(u for u in items if u["id"] == A_ID)["favorite_count"] == 2


def test_users_search_by_email(client):
    items = client.get("/admin/users?q=bee", headers=ADMIN_HEADERS).json()["items"]
    assert [u["email"] for u in items] == ["bee@example.com"]


def test_users_paging_with_cursor(client):
    first = client.get("/admin/users?size=2", headers=ADMIN_HEADERS).json()
    assert len(first["items"]) == 2 and first["next_cursor"] == 2
    second = client.get(f"/admin/users?size=2&cursor={first['next_cursor']}", headers=ADMIN_HEADERS).json()
    assert [u["id"] for u in second["items"]] == [ADMIN_ID]
    assert second["next_cursor"] is None


def test_suspend_then_user_cannot_save_favorite(client, repo):
    res = client.patch(f"/admin/users/{A_ID}", json={"suspended": True}, headers=ADMIN_HEADERS)
    assert res.status_code == 200 and res.json()["suspended"] is True
    assert client.post("/me/favorites", json={"spot_id": 1}, headers=A_HEADERS).status_code == 403


def test_unsuspend_restores_saving(client):
    client.patch(f"/admin/users/{A_ID}", json={"suspended": True}, headers=ADMIN_HEADERS)
    res = client.patch(f"/admin/users/{A_ID}", json={"suspended": False}, headers=ADMIN_HEADERS)
    assert res.json()["suspended"] is False
    assert client.post("/me/favorites", json={"spot_id": 1}, headers=A_HEADERS).status_code == 201


def test_admin_cannot_suspend_self(client, repo):
    res = client.patch(f"/admin/users/{ADMIN_ID}", json={"suspended": True}, headers=ADMIN_HEADERS)
    assert res.status_code == 400
    assert ADMIN_ID not in repo.suspended


def test_suspend_missing_user_is_404(client):
    res = client.patch(f"/admin/users/{uuid.UUID(int=99)}", json={"suspended": True}, headers=ADMIN_HEADERS)
    assert res.status_code == 404


def test_patch_without_suspended_is_422(client):
    assert client.patch(f"/admin/users/{A_ID}", json={}, headers=ADMIN_HEADERS).status_code == 422
