"""주소별 동작. docs/api.md 의 약속을 지키는지 확인합니다."""


def test_health_and_meta(client):
    assert client.get("/health").json() == {"status": "ok"}
    meta = client.get("/meta").json()
    assert "폭싹 속았수다" in meta["themes"]
    assert meta["areas"] == ["제주시 서쪽", "제주시 동쪽", "서귀포시 서쪽", "서귀포시 동쪽"]
    assert meta["categories"] == ["바다", "산", "들", "마을"]


# ---------------------------------------------------------------- 관광지

def test_spots_default_page(client):
    body = client.get("/spots").json()
    assert body["page"] == 1 and body["size"] == 20
    assert len(body["items"]) == 12
    assert body["total"] == 12
    first = body["items"][0]
    assert set(first) == {"id", "title", "category", "area", "address", "lat", "lng", "image_url", "image_credit", "image_source_url", "overview", "one_liner", "theme_tags", "indoor",
                          "road_address", "hours", "closed_days", "fee", "parking", "visit_note", "visit_status", "visit_checked_on", "visit_sources"}


def test_spots_paging(client):
    last = client.get("/spots", params={"page": 3, "size": 5}).json()
    assert [s["id"] for s in last["items"]] == [11, 12]
    assert last["total"] == 12
    assert client.get("/spots", params={"page": 4, "size": 5}).json()["items"] == []


def test_spots_bad_query_is_rejected(client):
    assert client.get("/spots", params={"size": 0}).status_code == 422
    assert client.get("/spots", params={"size": 51}).status_code == 422
    assert client.get("/spots", params={"page": 0}).status_code == 422


def test_spot_detail_and_404(client):
    assert client.get("/spots/1").json()["title"] == "제주목관아"
    missing = client.get("/spots/9999")
    assert missing.status_code == 404
    assert "detail" in missing.json()


def test_spot_visit_info(client):
    """방문 정보: 확인한 곳은 값과 확인한 날·출처가, 아직 안 본 곳은 null 과 빈 목록이 나옵니다."""
    checked = client.get("/spots/1").json()
    assert checked["road_address"] == "제주특별자치도 제주시 관덕로 25"
    assert checked["visit_status"] == "checked"
    assert checked["visit_checked_on"] == "2026-12-01"
    assert checked["visit_sources"] == ["https://example.org/jejumok"]

    unknown = client.get("/spots/2").json()
    assert unknown["hours"] is None
    assert unknown["visit_status"] is None
    assert unknown["visit_checked_on"] is None
    assert unknown["visit_sources"] == []
