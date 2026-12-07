"""후기 규칙: 사진은 우리 저장소 주소만, 영상은 유튜브·비메오 링크만, 사진 파일은 종류·크기를 확인합니다."""

import uuid
from urllib.parse import urlparse

from schemas import ReviewIn

VIDEO_HOSTS = {"youtube.com", "www.youtube.com", "m.youtube.com", "youtu.be", "vimeo.com", "www.vimeo.com"}
BUCKET = "review-images"  # 사진을 두는 공개 저장소 버킷 (009_review_images.sql)
MAX_IMAGE_BYTES = 5 * 1024 * 1024
IMAGE_TYPES = {"image/jpeg": "jpg", "image/png": "png", "image/webp": "webp"}


class ReviewRejected(Exception):
    """규칙에 맞지 않는 후기·사진. 메시지는 화면에 그대로 보입니다."""


def check_review(body: ReviewIn, own_image_prefix: str) -> dict:
    """own_image_prefix: 이 사용자의 사진 주소 앞부분. 다른 사람 사진이나 아무 주소는 받지 않습니다."""
    """저장하기 전에 모양을 확인하고, 저장할 칸 모양으로 바꿔 돌려줍니다."""
    text = body.body.strip()
    if not text:
        raise ReviewRejected("후기 내용을 적어 주세요.")
    for url in body.image_urls:
        if not url.startswith(own_image_prefix):
            raise ReviewRejected("사진은 이 서비스에 올린 것만 붙일 수 있어요.")
    video = (body.video_url or "").strip() or None
    if video and not (video.startswith("https://") and urlparse(video).netloc.lower() in VIDEO_HOSTS):
        raise ReviewRejected("영상은 유튜브나 비메오 주소(https://)만 붙일 수 있어요.")
    return {"body": text, "image_urls": list(body.image_urls), "video_url": video}


def check_image(content_type: str | None, size: int) -> None:
    """사진 파일 확인: 종류(jpg·png·webp)와 크기(5MB 이하)."""
    if content_type not in IMAGE_TYPES:
        raise ReviewRejected("사진은 jpg·png·webp 만 올릴 수 있어요.")
    if size == 0:
        raise ReviewRejected("빈 파일이에요.")
    if size > MAX_IMAGE_BYTES:
        raise ReviewRejected("사진은 5MB 이하로 올려 주세요.")


def image_path(user_id: str, content_type: str) -> str:
    """저장 위치: 사용자 번호 폴더 아래 무작위 이름. 이 폴더 주소만 후기에 붙일 수 있게 해서 남의 사진을 못 씁니다."""
    return f"{user_id}/{uuid.uuid4().hex}.{IMAGE_TYPES[content_type]}"


def image_paths(urls: list[str], user_id: str) -> list[str]:
    """후기의 사진 주소 → 버킷 안 위치. 이 사용자 폴더의 사진만 돌려줘서, 혹시라도 남의 파일을 지우지 않게 합니다."""
    marker = f"/{BUCKET}/"
    paths = []
    for url in urls:
        if marker not in url:
            continue
        path = url.split(marker, 1)[1].split("?", 1)[0]
        if path.startswith(f"{user_id}/") and ".." not in path:
            paths.append(path)
    return paths
