"""후기 테스트: 쓰기·읽기·지우기, 본인 것만 지우기, 사진·영상 규칙. 진짜 DB·저장소는 부르지 않습니다."""

import pytest

from config import settings

BASE = "https://fake.supabase.test"
PREFIX = f"/storage/v1/object/public/review-images/user-a/"


@pytest.fixture(autouse=True)
def supabase_url(monkeypatch):
    monkeypatch.setattr(settings, "supabase_url", BASE)


def own_image(name="x.jpg"):
    return f"{BASE}{PREFIX}{name}"


def test_anonymous_can_read_and_empty_list(client):
    r = client.get("/spots/1/reviews")
    assert r.status_code == 200 and r.json() == []


def test_unknown_spot_is_404(client):
    assert client.get("/spots/999/reviews").status_code == 404
    assert client.post("/spots/999/reviews", json={"body": "a"}, headers={"Authorization": "Bearer token-a"}).status_code == 404


def test_write_requires_login(client):
    assert client.post("/spots/1/reviews", json={"body": "좋아요"}).status_code == 401


def test_write_then_read_marks_mine_and_hides_user(client):
    r = client.post("/spots/1/reviews", json={"body": "  노을이 예뻤어요  "}, headers={"Authorization": "Bearer token-a"})
    assert r.status_code == 201
    body = r.json()
    assert body["body"] == "노을이 예뻤어요" and body["mine"] is True and "user_id" not in body
    other = client.get("/spots/1/reviews", headers={"Authorization": "Bearer token-b"}).json()
    assert other[0]["mine"] is False and "user_id" not in other[0]
    anon = client.get("/spots/1/reviews").json()
    assert anon[0]["mine"] is False


def test_reviews_are_newest_first_and_per_spot(client):
    for text in ["첫째", "둘째"]:
        client.post("/spots/1/reviews", json={"body": text}, headers={"Authorization": "Bearer token-a"})
    client.post("/spots/2/reviews", json={"body": "다른 곳"}, headers={"Authorization": "Bearer token-a"})
    assert [r["body"] for r in client.get("/spots/1/reviews").json()] == ["둘째", "첫째"]


def test_delete_only_my_own(client):
    rid = client.post("/spots/1/reviews", json={"body": "내 글"}, headers={"Authorization": "Bearer token-a"}).json()["id"]
    assert client.delete(f"/reviews/{rid}", headers={"Authorization": "Bearer token-b"}).status_code == 404
    assert client.delete(f"/reviews/{rid}", headers={"Authorization": "Bearer token-a"}).status_code == 204
    assert client.get("/spots/1/reviews").json() == []


def test_empty_body_and_too_long_rejected(client):
    h = {"Authorization": "Bearer token-a"}
    assert client.post("/spots/1/reviews", json={"body": "   "}, headers=h).status_code == 422
    assert client.post("/spots/1/reviews", json={"body": "가" * 501}, headers=h).status_code == 422


def test_only_own_image_urls_and_max_three(client):
    h = {"Authorization": "Bearer token-a"}
    other = {"body": "x", "image_urls": [f"{BASE}/storage/v1/object/public/review-images/user-b/a.jpg"]}
    assert client.post("/spots/1/reviews", json=other, headers=h).status_code == 422
    assert client.post("/spots/1/reviews", json={"body": "x", "image_urls": ["https://evil.example/a.jpg"]}, headers=h).status_code == 422
    four = {"body": "x", "image_urls": [own_image(f"{i}.jpg") for i in range(4)]}
    assert client.post("/spots/1/reviews", json=four, headers=h).status_code == 422
    ok = {"body": "x", "image_urls": [own_image()]}
    assert client.post("/spots/1/reviews", json=ok, headers=h).status_code == 201


@pytest.mark.parametrize("url", ["https://youtu.be/abc", "https://www.youtube.com/watch?v=abc", "https://vimeo.com/123"])
def test_video_allowed_hosts(client, url):
    r = client.post("/spots/1/reviews", json={"body": "영상", "video_url": url}, headers={"Authorization": "Bearer token-a"})
    assert r.status_code == 201 and r.json()["video_url"] == url


@pytest.mark.parametrize("url", ["http://youtu.be/abc", "https://evil.example/youtube.com", "javascript:alert(1)", "https://youtube.com.evil.example/x"])
def test_video_rejected_for_other_hosts(client, url):
    r = client.post("/spots/1/reviews", json={"body": "영상", "video_url": url}, headers={"Authorization": "Bearer token-a"})
    assert r.status_code == 422
