"""테스트용 가짜 DB. repo.SupabaseRepo 와 같은 함수를 메모리 안에서 흉내 냅니다."""


def make_spot(spot_id: int, title: str, category: str, area: str, theme_tags: list[str], indoor: bool) -> dict:
    """필드는 schemas.Spot 과 같습니다."""
    return {
        "id": spot_id,
        "title": title,
        "category": category,
        "area": area,
        "address": f"제주특별자치도 {title}",
        "lat": 33.4,
        "lng": 126.5,
        "image_url": None,
        "image_credit": None,
        "image_source_url": None,
        "overview": f"{title} 소개 글입니다.",
        "one_liner": f"{title} 한 줄 소개입니다.",
        "theme_tags": theme_tags,
        "indoor": indoor,
    }


# 테스트 안에 직접 적은 촬영지 12건 (내 주제: 넷플릭스·드라마 제주 촬영지)
SPOTS = [
    make_spot(1, "제주목관아", "기타", "제주시 서쪽", ["폭싹 속았수다", "기타"], False),
    make_spot(2, "김녕해변", "바다", "제주시 동쪽", ["폭싹 속았수다", "바다"], False),
    make_spot(3, "세기알해변", "바다", "제주시 동쪽", ["웰컴투 삼달리", "바다"], False),
    make_spot(4, "종달리 논길", "들", "제주시 동쪽", ["웰컴투 삼달리", "들"], False),
    make_spot(5, "신창 풍차해안도로", "바다", "제주시 서쪽", ["웰컴투 삼달리", "바다"], False),
    make_spot(6, "도두봉", "오름", "제주시 서쪽", ["웰컴투 삼달리", "오름"], False),
    make_spot(7, "오라동 청보리밭", "들", "제주시 서쪽", ["폭싹 속았수다", "들"], False),
    make_spot(8, "뿔소라공원 전망대", "바다", "서귀포시 서쪽", ["웰컴투 삼달리", "바다"], False),
    make_spot(9, "송악산 둘레길", "산", "서귀포시 서쪽", ["폭싹 속았수다", "산"], False),
    make_spot(10, "가파도", "바다", "서귀포시 서쪽", ["우리들의 블루스", "바다"], False),
    make_spot(11, "가시리", "들", "서귀포시 동쪽", ["폭싹 속았수다", "들"], False),
    make_spot(12, "고성오일시장", "기타", "서귀포시 동쪽", ["우리들의 블루스", "기타"], False),
]

# 1번만 방문 정보를 확인한 곳으로 둡니다. 나머지는 003 이전처럼 방문 정보 칸이 아예 없는 줄입니다.
SPOTS[0].update({
    "road_address": "제주특별자치도 제주시 관덕로 25",
    "hours": "09:00~18:00",
    "closed_days": "연중무휴",
    "fee": "어른 1,500원",
    "parking": "무료 주차",
    "visit_note": None,
    "visit_status": "checked",
    "visit_checked_on": "2026-12-01",
    "visit_sources": ["https://example.org/jejumok"],
})

# 2번은 강아지 동반, 9번은 무장애관광지로 둡니다. 나머지는 004 이전처럼 칸이 없는 줄입니다.
SPOTS[1].update({"pet_ok": True, "pet_note": "목줄을 해 주세요.", "pet_source": "https://example.org/pet"})
SPOTS[8].update({"barrier_free": True, "barrier_free_note": "일부 구간은 도움이 필요해요.", "barrier_free_source": "https://example.org/able"})
# 4번은 정해진 때에만 예약해서 들어가는 곳으로 둡니다. 나머지는 005 이전처럼 칸이 없는 줄입니다.
SPOTS[3].update({"entry_notice": "축제 기간에만 사전예약 후 입장 가능", "entry_notice_source": "https://example.org/notice"})


class FakeRepo:
    def __init__(self):
        self.spots = [dict(spot) for spot in SPOTS]
        self.favorites = []  # [(user_id, spot_id)] 찜한 순서대로
        self.chat_used = {}  # {user_id: 쓴 무료 횟수}
        self.reviews = []    # 후기 (글 순서대로)
        self.next_review_id = 1
        self.suspended = set()  # 이용 정지된 사용자 ID
        self.users = []         # 관리자 사용자 목록용 [{"no", "id", "email", "created_at"}] (가입 순서)

    def _visible(self):
        return [s for s in self.spots if not s.get("hidden", False)]

    def list_spots(self, after_id=None, size=20):
        visible = sorted(self._visible(), key=lambda s: s["id"])
        if after_id is not None:
            visible = [s for s in visible if s["id"] > after_id]
        return visible[: size + 1]

    def count_spot_likes(self, spot_ids):
        counts = {}
        for _, spot_id in self.favorites:
            if spot_id in spot_ids:
                counts[spot_id] = counts.get(spot_id, 0) + 1
        return counts

    def get_spot(self, spot_id, include_hidden=False):
        pool = self.spots if include_hidden else self._visible()
        return next((s for s in pool if s["id"] == spot_id), None)

    def list_spot_briefs(self):
        keys = ("id", "title", "category", "area", "one_liner", "theme_tags")
        return [{k: s[k] for k in keys} for s in self._visible()]

    def admin_spot_briefs(self):
        keys = ("id", "title", "category", "area", "one_liner", "hidden")
        return [{k: s.get(k, False if k == "hidden" else "") for k in keys} for s in sorted(self.spots, key=lambda s: s["id"])]

    # ---------- 관리자 여행지 (repo.SupabaseRepo 와 같은 모양) ----------
    def admin_list_spots(self, q=None, hidden=None, after_id=None, size=20):
        rows = self.spots
        if q:
            rows = [s for s in rows if q in s["title"] or q in s["one_liner"]]
        if hidden is not None:
            rows = [s for s in rows if s.get("hidden", False) == hidden]
        if after_id is not None:
            rows = [s for s in rows if s["id"] > after_id]
        return [dict(s) for s in sorted(rows, key=lambda s: s["id"])][: size + 1]

    def add_spot(self, row):
        new = {"id": max(s["id"] for s in self.spots) + 1, "hidden": False, **row}
        self.spots.append(new)
        return dict(new)

    def update_spot(self, spot_id, changes):
        spot = next((s for s in self.spots if s["id"] == spot_id), None)
        if spot is None:
            return None
        spot.update(changes)
        return dict(spot)

    # ---------- 챗봇 무료 횟수 (repo.SupabaseRepo 와 같은 모양) ----------
    def consume_free_chat(self, user_id, limit):
        used = self.chat_used.get(user_id, 0)
        if used >= limit:
            return -1
        self.chat_used[user_id] = used + 1
        return used + 1

    def refund_free_chat(self, user_id):
        self.chat_used[user_id] = max(self.chat_used.get(user_id, 0) - 1, 0)

    def get_free_chat_used(self, user_id):
        return self.chat_used.get(user_id, 0)

    def is_suspended(self, user_id):
        return user_id in self.suspended

    # ---------- 관리자 사용자 (repo.SupabaseRepo 와 같은 모양) ----------
    def list_users(self, q=None, after_no=None, size=20):
        rows = [dict(u, suspended=u["id"] in self.suspended) for u in self.users]
        if q:
            rows = [u for u in rows if u["email"] and q.lower() in u["email"].lower()]
        if after_no is not None:
            rows = [u for u in rows if u["no"] < after_no]
        return sorted(rows, key=lambda u: u["no"], reverse=True)[: size + 1]

    def set_suspended(self, user_id, suspended):
        user = next((u for u in self.users if u["id"] == user_id), None)
        if user is None:
            return None
        (self.suspended.add if suspended else self.suspended.discard)(user_id)
        return dict(user, suspended=suspended)

    def count_favorites(self, user_ids):
        counts = {}
        for uid, _ in self.favorites:
            if uid in user_ids:
                counts[uid] = counts.get(uid, 0) + 1
        return counts

    # ---------- 찜 (repo.SupabaseRepo 와 같은 모양) ----------
    def list_favorites(self, user_id):
        ids = [spot_id for uid, spot_id in reversed(self.favorites) if uid == user_id]   # 최근에 찜한 순
        return [spot for spot_id in ids if (spot := self.get_spot(spot_id))]   # 숨긴 곳은 뺍니다

    def add_favorite(self, user_id, spot_id):
        if (user_id, spot_id) not in self.favorites:
            self.favorites.append((user_id, spot_id))

    # ---------- 후기 ----------
    def list_reviews(self, spot_id, viewer_id, limit=50):
        rows = [r for r in reversed(self.reviews) if r["spot_id"] == spot_id][:limit]
        return [dict(r, mine=r["user_id"] == viewer_id) for r in rows]

    def add_review(self, user_id, spot_id, fields):
        row = {"id": self.next_review_id, "spot_id": spot_id, "user_id": user_id, "created_at": "2026-12-07T03:00:00+00:00", **fields}
        self.next_review_id += 1
        self.reviews.append(row)
        return dict(row, mine=True)

    def delete_review(self, user_id, review_id):
        hit = next((r for r in self.reviews if r["id"] == review_id and r["user_id"] == user_id), None)
        if hit:
            self.reviews.remove(hit)
        return hit

    def remove_review_images(self, paths):
        if getattr(self, "fail_remove", False):
            raise RuntimeError("저장소 끊김")
        self.removed = getattr(self, "removed", []) + list(paths)

    def upload_review_image(self, path, data, content_type):
        self.uploaded = getattr(self, "uploaded", []) + [path]
        return f"https://fake.supabase.test/storage/v1/object/public/review-images/{path}"

    def remove_favorite(self, user_id, spot_id):
        self.favorites = [f for f in self.favorites if f != (user_id, spot_id)]
