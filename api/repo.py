"""DB(Supabase)에 묻고 답을 받아 오는 곳. (저장소 패턴)

서버의 다른 파일은 DB 를 직접 만지지 않고 여기 있는 함수만 부릅니다.
=> DB 가 바뀌어도 이 파일만 고치면 되고, 테스트에서는 가짜(tests/fakes.py)로 바꿔 끼울 수 있습니다.

다른 파일이 기대하는 함수는 아래가 전부입니다. 가짜 DB 도 이 이름과 모양만 맞추면 됩니다.
  list_spots(after_id, size) → 행 목록 (size+1 개까지, 커서 방식)
  get_spot(spot_id) → 한 곳 또는 None
  list_spot_briefs() → 챗봇에 넘길 전체 관광지의 짧은 정보(번호·이름·지역·분류·한 줄·주제)
  consume_free_chat(user_id, limit) → 새 사용 횟수 또는 -1(한도) / refund_free_chat / get_free_chat_used  (챗봇 무료 횟수)
  list_favorites(user_id) → 찜한 관광지 목록(최근에 찜한 순) / add_favorite / remove_favorite
  list_reviews / add_review / delete_review(지운 줄 또는 None) / upload_review_image / remove_review_images  (후기, 007·009)
"""

import re
from functools import lru_cache

from supabase import Client, create_client

from config import settings


@lru_cache
def clean_email_word(q: str) -> str:
    """이메일 검색어에는 @ . _ - 까지만 더 허용합니다."""
    return re.sub(r"[^0-9A-Za-z@._\-]", "", q).strip()[:50]


def clean_search_word(q: str) -> str:
    """검색어에서 필터 문법에 쓰이는 기호를 지웁니다. (검색어로 필터를 조작하지 못하게)"""
    return re.sub(r"[^0-9A-Za-z가-힣ㄱ-ㅎ·\- ]", "", q).strip()[:30]


def get_client() -> Client:
    """Supabase 연결은 한 번만 만들어 계속 씁니다."""
    if not settings.supabase_url or not settings.supabase_service_role_key:
        raise RuntimeError("api/.env 에 SUPABASE_URL 과 SUPABASE_SERVICE_ROLE_KEY 를 넣어 주세요.")
    return create_client(settings.supabase_url, settings.supabase_service_role_key)


class SupabaseRepo:
    def __init__(self, client: Client):
        self.db = client

    # ---------- 관광지 ----------
    def list_spots(self, after_id=None, size=20):
        """보이는 관광지를 id 순서로 커서 방식으로 돌려줍니다. 숨긴 곳은 뺍니다.
        after_id 보다 큰 id 만 가져오고, size+1 개를 가져와 다음 묶음이 있는지 알립니다. → 행 목록"""
        query = self.db.table("spots").select("*").eq("hidden", False)
        if after_id is not None:
            query = query.gt("id", after_id)
        return query.order("id").limit(size + 1).execute().data

    def count_spot_likes(self, spot_ids: list[int]) -> dict:
        """촬영지마다 하트(찜)한 사람 수를 셉니다. → {촬영지 번호: 수}
        주의: 한 번에 받는 행 수에 상한(기본 1000)이 있어, 찜이 아주 많아지면 집계용 DB 함수로 바꿉니다."""
        if not spot_ids:
            return {}
        rows = self.db.table("favorites").select("spot_id").in_("spot_id", spot_ids).execute().data
        counts: dict = {}
        for row in rows:
            counts[row["spot_id"]] = counts.get(row["spot_id"], 0) + 1
        return counts

    def get_spot(self, spot_id: int, include_hidden=False):
        query = self.db.table("spots").select("*").eq("id", spot_id)
        if not include_hidden:
            query = query.eq("hidden", False)   # 숨긴 곳은 일반 상세에서 없는 것으로 칩니다
        result = query.limit(1).execute()
        return result.data[0] if result.data else None

    def admin_list_spots(self, q=None, hidden=None, after_id=None, size=20):
        """관리자 목록: 숨긴 곳도 포함. 검색(q)·숨김 여부(hidden)로 거르고, 번호(id) 작은 순 커서 방식.
        size+1 개를 가져옵니다(다음 묶음이 있는지 알기 위해). → 행 목록"""
        query = self.db.table("spots").select("*")
        word = clean_search_word(q) if q else ""
        if word:
            query = query.or_(f"title.ilike.*{word}*,one_liner.ilike.*{word}*")
        if hidden is not None:
            query = query.eq("hidden", hidden)
        if after_id is not None:
            query = query.gt("id", after_id)
        return query.order("id").limit(size + 1).execute().data

    def add_spot(self, row: dict):
        return self.db.table("spots").insert(row).execute().data[0]

    def update_spot(self, spot_id: int, changes: dict):
        """고친 뒤의 한 줄. 없는 번호면 None."""
        result = self.db.table("spots").update(changes).eq("id", spot_id).execute()
        return result.data[0] if result.data else None

    def list_spot_briefs(self):
        """챗봇 AI 에게 "추천할 수 있는 곳" 목록으로 넘길 짧은 정보. 한 번에 1000건까지만 오므로 나눠 읽습니다."""
        rows, start, step = [], 0, 1000
        while True:
            result = (
                self.db.table("spots")
                .select("id, title, category, area, one_liner, theme_tags")
                .eq("hidden", False)
                .order("id")
                .range(start, start + step - 1)
                .execute()
            )
            rows += result.data
            if len(result.data) < step:
                return rows
            start += step

    def admin_spot_briefs(self):
        """관리자 AI 도우미에게 넘길 전체 목록(숨긴 곳 포함). 1000건씩 나눠 읽습니다."""
        rows, start, step = [], 0, 1000
        while True:
            result = (
                self.db.table("spots")
                .select("id, title, category, area, one_liner, hidden")
                .order("id")
                .range(start, start + step - 1)
                .execute()
            )
            rows += result.data
            if len(result.data) < step:
                return rows
            start += step

    # ---------- 챗봇 무료 횟수 (006_chat_usage.sql) ----------
    def consume_free_chat(self, user_id: str, limit: int) -> int:
        """무료 횟수를 하나 씁니다. 새 사용 횟수를 돌려주고, 한도에 닿았으면 -1. (DB 안에서 한 번에 처리해 동시에 눌러도 안전)"""
        result = self.db.rpc("consume_free_chat", {"p_user": user_id, "p_limit": limit}).execute()
        return int(result.data)

    def refund_free_chat(self, user_id: str) -> None:
        self.db.rpc("refund_free_chat", {"p_user": user_id}).execute()

    def get_free_chat_used(self, user_id: str) -> int:
        result = self.db.table("chat_usage").select("free_used").eq("user_id", user_id).limit(1).execute()
        return int(result.data[0]["free_used"]) if result.data else 0

    # ---------- 사용자 (008_admin.sql 의 profiles) ----------
    def list_users(self, q=None, after_no=None, size=20):
        """가입 순서 번호(no) 큰 순(최근 가입 먼저). size+1 개를 가져옵니다."""
        query = self.db.table("profiles").select("no, id, email, suspended, created_at")
        word = clean_email_word(q) if q else ""
        if word:
            query = query.ilike("email", f"%{word}%")
        if after_no is not None:
            query = query.lt("no", after_no)
        return query.order("no", desc=True).limit(size + 1).execute().data

    def set_suspended(self, user_id: str, suspended: bool):
        """이용 정지(또는 해제). 고친 뒤의 한 줄. 없는 사용자면 None."""
        result = self.db.table("profiles").update({"suspended": suspended}).eq("id", user_id).execute()
        return result.data[0] if result.data else None

    def count_favorites(self, user_ids: list[str]) -> dict:
        """사용자마다 찜한 개수. {사용자 ID: 개수}"""
        if not user_ids:
            return {}
        rows = self.db.table("favorites").select("user_id").in_("user_id", user_ids).execute().data
        counts: dict = {}
        for row in rows:
            counts[row["user_id"]] = counts.get(row["user_id"], 0) + 1
        return counts

    def is_suspended(self, user_id: str) -> bool:
        """이용 정지된 사용자인지. 표에 줄이 없으면(아주 옛 계정) 정지되지 않은 것으로 봅니다."""
        result = self.db.table("profiles").select("suspended").eq("id", user_id).limit(1).execute()
        return bool(result.data and result.data[0]["suspended"])

    # ---------- 찜 ----------
    # 모든 질의에 user_id 조건을 붙입니다. 서버는 비밀 키로 접속해 RLS 를 건너뛰므로,
    # "내 것만" 보이게 하는 책임은 이 조건에 있습니다.
    def list_favorites(self, user_id: str):
        """최근에 찜한 순으로 관광지를 돌려줍니다. favorites 와 연결된 spots 를 한 번에 가져옵니다."""
        result = (
            self.db.table("favorites")
            .select("created_at, spots(*)")
            .eq("user_id", user_id)
            .order("created_at", desc=True)
            .execute()
        )
        # 찜한 뒤에 숨겨진 곳은 목록에서 뺍니다 (찜 기록은 그대로 둡니다)
        return [row["spots"] for row in result.data if row.get("spots") and not row["spots"]["hidden"]]

    def add_favorite(self, user_id: str, spot_id: int) -> None:
        """이미 찜했으면 그대로 둡니다. (같은 곳을 두 번 눌러도 한 줄)"""
        self.db.table("favorites").upsert(
            {"user_id": user_id, "spot_id": spot_id}, on_conflict="user_id,spot_id", ignore_duplicates=True
        ).execute()

    def remove_favorite(self, user_id: str, spot_id: int) -> None:
        self.db.table("favorites").delete().eq("user_id", user_id).eq("spot_id", spot_id).execute()


    # ---------- 후기 (007_reviews.sql) ----------
    # 읽기는 누구나. 쓰기·지우기는 user_id 조건을 붙여 본인 것만 건드립니다.
    def list_reviews(self, spot_id: int, viewer_id: str | None, limit: int = 50):
        result = (
            self.db.table("reviews")
            .select("id, spot_id, body, image_urls, video_url, created_at, user_id")
            .eq("spot_id", spot_id)
            .order("created_at", desc=True)
            .limit(limit)
            .execute()
        )
        return [dict(row, mine=row["user_id"] == viewer_id) for row in result.data]

    def add_review(self, user_id: str, spot_id: int, fields: dict):
        result = self.db.table("reviews").insert({**fields, "user_id": user_id, "spot_id": spot_id}).execute()
        return dict(result.data[0], mine=True)

    def delete_review(self, user_id: str, review_id: int):
        """내 후기를 지우고 지운 줄을 돌려줍니다(사진 정리에 씀). 내 것이 아니거나 없으면 None."""
        result = self.db.table("reviews").delete().eq("id", review_id).eq("user_id", user_id).execute()
        return result.data[0] if result.data else None


    def remove_review_images(self, paths: list[str]) -> None:
        """저장소에서 사진 파일을 지웁니다. paths 는 버킷 안의 위치(사용자번호/이름)."""
        self.db.storage.from_("review-images").remove(paths)

    def upload_review_image(self, path: str, data: bytes, content_type: str) -> str:
        """사진을 공개 저장소 버킷에 올리고 공개 주소를 돌려줍니다."""
        bucket = self.db.storage.from_("review-images")
        bucket.upload(path, data, {"content-type": content_type})
        return bucket.get_public_url(path)


def get_repo() -> SupabaseRepo:
    return SupabaseRepo(get_client())
