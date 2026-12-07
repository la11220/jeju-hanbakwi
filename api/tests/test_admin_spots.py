"""관리자 여행지: 추가·수정·숨기기, 검색·나눠 받기, 숨긴 곳이 일반 화면에서 빠지는지."""

import pytest

import auth
from config import settings
from schemas import User

ADMIN_HEADERS = {"Authorization": "Bearer token-admin"}
GUEST_HEADERS = {"Authorization": "Bearer token-guest"}
USER_A_HEADERS = {"Authorization": "Bearer token-a"}


@pytest.fixture(autouse=True)
def admin_setup(monkeypatch):
    monkeypatch.setattr(settings, "admin_emails", {"admin@example.com"})
    tokens = {
        "token-admin": User(id="admin-1", email="admin@example.com"),
        "token-guest": User(id="guest-1", email="guest@example.com"),
        "token-a": User(id="user-a"),
    }
    monkeypatch.setattr(auth, "verify_token", lambda token: tokens.get(token))


def new_spot(**overrides):
    body = {"title": "새 해변", "category": "바다", "area": "제주시 동쪽", "lat": 33.5, "lng": 126.7}
    body.update(overrides)
    return body


# ---------- 권한 ----------

def test_guest_gets_403_on_admin_spots(client):
    assert client.get("/admin/spots", headers=GUEST_HEADERS).status_code == 403
    assert client.post("/admin/spots", json=new_spot(), headers=GUEST_HEADERS).status_code == 403


def test_no_token_gets_401_on_admin_spots(client):
    assert client.get("/admin/spots").status_code == 401


# ---------- 추가 ----------

def test_add_spot_returns_201_and_marks_source_admin(client, repo):
    res = client.post("/admin/spots", json=new_spot(), headers=ADMIN_HEADERS)
    assert res.status_code == 201
    body = res.json()
    assert body["title"] == "새 해변" and body["hidden"] is False
    assert repo.spots[-1]["source"] == "admin"


def test_add_spot_rejects_empty_title(client):
    res = client.post("/admin/spots", json=new_spot(title="   "), headers=ADMIN_HEADERS)
    assert res.status_code == 422
    assert res.json()["detail"] == "제목을 적어 주세요."


def test_add_spot_rejects_coordinates_outside_jeju(client):
    res = client.post("/admin/spots", json=new_spot(lat=37.5, lng=127.0), headers=ADMIN_HEADERS)
    assert res.status_code == 422
    assert "제주 바깥" in res.json()["detail"]


def test_add_spot_rejects_lat_without_lng(client):
    res = client.post("/admin/spots", json=new_spot(lng=None), headers=ADMIN_HEADERS)
    assert res.status_code == 422


def test_add_spot_rejects_unknown_category(client):
    res = client.post("/admin/spots", json=new_spot(category="우주"), headers=ADMIN_HEADERS)
    assert res.status_code == 422
    assert "분류" in res.json()["detail"]


def test_add_spot_rejects_too_many_themes(client):
    res = client.post("/admin/spots", json=new_spot(theme_tags=["올인"] * 6), headers=ADMIN_HEADERS)
    assert res.status_code == 422


def test_add_spot_rejects_non_https_image(client):
    res = client.post("/admin/spots", json=new_spot(image_url="http://example.org/a.jpg"), headers=ADMIN_HEADERS)
    assert res.status_code == 422
    assert "https://" in res.json()["detail"]


# ---------- 수정: 보낸 칸만 ----------

def test_patch_changes_only_sent_fields(client, repo):
    res = client.patch("/admin/spots/2", json={"one_liner": "바뀐 소개"}, headers=ADMIN_HEADERS)
    assert res.status_code == 200
    spot = repo.get_spot(2, include_hidden=True)
    assert spot["one_liner"] == "바뀐 소개"
    assert spot["title"] == "김녕해변"   # 보내지 않은 칸은 그대로


def test_patch_empty_body_is_400(client):
    assert client.patch("/admin/spots/2", json={}, headers=ADMIN_HEADERS).status_code == 400


def test_patch_null_title_is_422(client):
    res = client.patch("/admin/spots/2", json={"title": None}, headers=ADMIN_HEADERS)
    assert res.status_code == 422


def test_patch_missing_spot_is_404(client):
    res = client.patch("/admin/spots/999", json={"one_liner": "x"}, headers=ADMIN_HEADERS)
    assert res.status_code == 404


def test_patch_empty_credit_clears_it(client, repo):
    client.patch("/admin/spots/2", json={"image_credit": "홍길동 · CC BY"}, headers=ADMIN_HEADERS)
    client.patch("/admin/spots/2", json={"image_credit": ""}, headers=ADMIN_HEADERS)
    assert repo.get_spot(2, include_hidden=True)["image_credit"] is None


# ---------- 숨기기 · 다시 보이기 ----------

def test_hidden_spot_disappears_from_public_list_and_detail(client):
    client.patch("/admin/spots/1", json={"hidden": True}, headers=ADMIN_HEADERS)
    assert client.get("/spots/1").status_code == 404
    ids = [s["id"] for s in client.get("/spots").json()["items"]]
    assert 1 not in ids


def test_hidden_spot_still_in_admin_list_and_unhide_restores(client):
    client.patch("/admin/spots/1", json={"hidden": True}, headers=ADMIN_HEADERS)
    hidden_ids = [s["id"] for s in client.get("/admin/spots?hidden=true", headers=ADMIN_HEADERS).json()["items"]]
    assert hidden_ids == [1]

    client.patch("/admin/spots/1", json={"hidden": False}, headers=ADMIN_HEADERS)
    assert client.get("/spots/1").status_code == 200
    assert client.get("/admin/spots?hidden=true", headers=ADMIN_HEADERS).json()["items"] == []


def test_hidden_spot_is_removed_from_user_favorites_view(client):
    client.post("/me/favorites", json={"spot_id": 3}, headers=USER_A_HEADERS)
    client.patch("/admin/spots/3", json={"hidden": True}, headers=ADMIN_HEADERS)
    assert client.get("/me/favorites", headers=USER_A_HEADERS).json() == []


# ---------- 검색 · 나눠 받기 ----------

def test_admin_search_by_title(client):
    items = client.get("/admin/spots?q=해변", headers=ADMIN_HEADERS).json()["items"]
    assert items and all("해변" in s["title"] or "해변" in s["one_liner"] for s in items)


def test_admin_list_pages_with_cursor(client):
    first = client.get("/admin/spots?size=5", headers=ADMIN_HEADERS).json()
    assert len(first["items"]) == 5 and first["next_cursor"] is not None
    second = client.get(f"/admin/spots?size=5&cursor={first['next_cursor']}", headers=ADMIN_HEADERS).json()
    assert second["items"][0]["id"] > first["items"][-1]["id"]


def test_admin_list_last_page_has_no_cursor(client):
    body = client.get("/admin/spots?size=50", headers=ADMIN_HEADERS).json()
    assert body["next_cursor"] is None
