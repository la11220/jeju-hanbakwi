"""후기 테스트: 쓰기·읽기·지우기, 본인 것만 지우기, 사진·영상 규칙. 진짜 DB·저장소는 부르지 않습니다."""

import pytest

from config import settings
from services import reviews as rules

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


def test_image_upload_checks_type_and_size(client):
    h = {"Authorization": "Bearer token-a"}
    ok = client.post("/reviews/images", files={"file": ("a.png", b"\x89PNG", "image/png")}, headers=h)
    assert ok.status_code == 201
    url = ok.json()["url"]
    assert "/review-images/user-a/" in url and url.endswith(".png")
    assert client.post("/reviews/images", files={"file": ("a.gif", b"GIF", "image/gif")}, headers=h).status_code == 422
    assert client.post("/reviews/images", files={"file": ("a.jpg", b"", "image/jpeg")}, headers=h).status_code == 422
    big = b"0" * (rules.MAX_IMAGE_BYTES + 1)
    assert client.post("/reviews/images", files={"file": ("a.jpg", big, "image/jpeg")}, headers=h).status_code == 422
    assert client.post("/reviews/images", files={"file": ("a.jpg", b"x", "image/jpeg")}).status_code == 401


def test_uploaded_image_can_be_attached_to_review(client):
    h = {"Authorization": "Bearer token-a"}
    url = client.post("/reviews/images", files={"file": ("a.jpg", b"jpg", "image/jpeg")}, headers=h).json()["url"]
    r = client.post("/spots/1/reviews", json={"body": "사진 후기", "image_urls": [url]}, headers=h)
    assert r.status_code == 201 and r.json()["image_urls"] == [url]
    # 다른 사람은 이 사진 주소를 자기 후기에 붙일 수 없음
    other = client.post("/spots/1/reviews", json={"body": "남의 사진", "image_urls": [url]}, headers={"Authorization": "Bearer token-b"})
    assert other.status_code == 422


def test_deleting_review_also_removes_its_photos(client, repo):
    h = {"Authorization": "Bearer token-a"}
    url = client.post("/reviews/images", files={"file": ("a.jpg", b"jpg", "image/jpeg")}, headers=h).json()["url"]
    rid = client.post("/spots/1/reviews", json={"body": "사진", "image_urls": [url]}, headers=h).json()["id"]
    assert client.delete(f"/reviews/{rid}", headers=h).status_code == 204
    assert repo.removed == repo.uploaded  # 올린 그 파일이 지워짐


def test_photo_cleanup_failure_still_deletes_review(client, repo):
    h = {"Authorization": "Bearer token-a"}
    url = client.post("/reviews/images", files={"file": ("a.jpg", b"jpg", "image/jpeg")}, headers=h).json()["url"]
    rid = client.post("/spots/1/reviews", json={"body": "사진", "image_urls": [url]}, headers=h).json()["id"]
    repo.fail_remove = True
    assert client.delete(f"/reviews/{rid}", headers=h).status_code == 204
    assert client.get("/spots/1/reviews").json() == []


def test_image_paths_only_from_own_folder():
    base = f"{BASE}/storage/v1/object/public/review-images/"
    urls = [base + "user-a/x.jpg", base + "user-b/y.jpg", "https://evil.example/review-images/user-a/z.jpg?x=1", base + "user-a/../user-b/w.jpg"]
    assert rules.image_paths(urls, "user-a") == ["user-a/x.jpg", "user-a/z.jpg"]
