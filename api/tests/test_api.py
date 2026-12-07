"""주소별 동작. docs/api.md 의 약속을 지키는지 확인합니다."""


def test_health_and_meta(client):
    assert client.get("/health").json() == {"status": "ok"}
    meta = client.get("/meta").json()
    assert "폭싹 속았수다" in meta["themes"]
    assert meta["areas"] == ["제주시 서쪽", "제주시 동쪽", "서귀포시 서쪽", "서귀포시 동쪽"]
    assert meta["categories"] == ["바다", "산", "오름", "들", "기타"]


# ---------------------------------------------------------------- 관광지

def test_spots_default_page(client):
    body = client.get("/spots").json()
    assert len(body["items"]) == 12
    assert body["next_cursor"] is None
    first = body["items"][0]
    assert set(first) == {"id", "title", "category", "area", "address", "lat", "lng", "image_url", "image_credit", "image_source_url", "overview", "one_liner", "theme_tags", "indoor",
                          "road_address", "hours", "closed_days", "fee", "parking", "visit_note", "visit_status", "visit_checked_on", "visit_sources",
                          "pet_ok", "pet_note", "pet_source", "barrier_free", "barrier_free_note", "barrier_free_source",
                          "entry_notice", "entry_notice_source", "like_count"}


def test_spots_cursor_walks_all_without_overlap_or_gap(client):
    ids, cursor = [], None
    while True:
        params = {"size": 5} | ({"cursor": cursor} if cursor is not None else {})
        body = client.get("/spots", params=params).json()
        assert set(body) == {"items", "next_cursor"}
        assert len(body["items"]) <= 5
        ids += [s["id"] for s in body["items"]]
        cursor = body["next_cursor"]
        if cursor is None:
            break
    assert ids == list(range(1, 13))  # 겹침·빠짐 없이 전부


def test_spots_count_hearts_per_spot(client, repo):
    repo.favorites += [("u1", 2), ("u2", 2), ("u3", 5)]
    items = {s["id"]: s for s in client.get("/spots", params={"size": 50}).json()["items"]}
    assert items[2]["like_count"] == 2
    assert items[5]["like_count"] == 1
    assert items[1]["like_count"] == 0


def test_spots_last_page_has_no_cursor(client):
    body = client.get("/spots", params={"cursor": 10, "size": 5}).json()
    assert [s["id"] for s in body["items"]] == [11, 12]
    assert body["next_cursor"] is None
    assert client.get("/spots", params={"cursor": 12}).json() == {"items": [], "next_cursor": None}


def test_spots_bad_query_is_rejected(client):
    assert client.get("/spots", params={"size": 0}).status_code == 422
    assert client.get("/spots", params={"size": 51}).status_code == 422
    assert client.get("/spots", params={"cursor": -1}).status_code == 422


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


def test_spot_pet_and_barrier_free(client):
    """강아지 동반·무장애: 근거가 있는 곳만 true 와 출처가, 칸이 없는 옛 줄은 false 와 null 이 나옵니다."""
    pet = client.get("/spots/2").json()
    assert pet["pet_ok"] is True and pet["pet_source"] == "https://example.org/pet"
    assert pet["barrier_free"] is False and pet["barrier_free_source"] is None

    able = client.get("/spots/9").json()
    assert able["barrier_free"] is True and able["barrier_free_note"] == "일부 구간은 도움이 필요해요."
    assert able["pet_ok"] is False and able["pet_note"] is None

    old = client.get("/spots/3").json()
    assert old["pet_ok"] is False and old["barrier_free"] is False


def test_spot_entry_notice(client):
    """출입 안내: 값이 있는 곳만 안내와 근거가, 칸이 없는 옛 줄은 null 이 나옵니다."""
    closed = client.get("/spots/4").json()
    assert closed["entry_notice"] == "축제 기간에만 사전예약 후 입장 가능"
    assert closed["entry_notice_source"] == "https://example.org/notice"

    old = client.get("/spots/3").json()
    assert old["entry_notice"] is None and old["entry_notice_source"] is None
