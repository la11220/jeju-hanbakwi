"""로그인이 필요한 주소. docs/api.md 의 "GET /me", "찜" 약속을 지키는지 확인합니다."""

A = {"Authorization": "Bearer token-a"}
B = {"Authorization": "Bearer token-b"}


def test_login_required(client):
    assert client.get("/me").status_code == 401
    assert client.get("/me/favorites").status_code == 401
    assert client.post("/me/favorites", json={"spot_id": 1}).status_code == 401
    assert client.delete("/me/favorites/1").status_code == 401


def test_wrong_token_is_rejected(client):
    bad = {"Authorization": "Bearer nope"}
    assert client.get("/me", headers=bad).status_code == 401
    assert client.get("/me", headers={"Authorization": "token-a"}).status_code == 401   # Bearer 없이


def test_me(client):
    assert client.get("/me", headers=A).json() == {"id": "user-a", "email": None}


def test_favorite_add_list_remove(client):
    assert client.get("/me/favorites", headers=A).json() == []
    assert client.post("/me/favorites", json={"spot_id": 3}, headers=A).status_code == 201
    response = client.post("/me/favorites", json={"spot_id": 7}, headers=A)
    assert response.status_code == 201 and response.json() == {"spot_id": 7}
    # 이미 찜한 곳을 다시 눌러도 201, 한 줄만
    assert client.post("/me/favorites", json={"spot_id": 3}, headers=A).status_code == 201
    titles = [s["title"] for s in client.get("/me/favorites", headers=A).json()]
    assert titles == ["오라동 청보리밭", "세기알해변"]   # 최근에 찜한 순

    assert client.delete("/me/favorites/3", headers=A).status_code == 204
    assert [s["id"] for s in client.get("/me/favorites", headers=A).json()] == [7]


def test_favorite_unknown_spot_is_404(client):
    response = client.post("/me/favorites", json={"spot_id": 9999}, headers=A)
    assert response.status_code == 404 and "detail" in response.json()
    assert client.post("/me/favorites", json={"spot_id": 0}, headers=A).status_code == 422


def test_users_do_not_see_each_others_favorites(client):
    client.post("/me/favorites", json={"spot_id": 2}, headers=A)
    assert client.get("/me/favorites", headers=B).json() == []
    # B 가 A 의 찜을 지우려 해도 A 의 찜은 그대로
    assert client.delete("/me/favorites/2", headers=B).status_code == 204
    assert [s["id"] for s in client.get("/me/favorites", headers=A).json()] == [2]
