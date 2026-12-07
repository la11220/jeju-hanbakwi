"""후기 규칙: 사진은 우리 저장소 주소만, 영상은 유튜브·비메오 링크만 받습니다. (사진 올리기는 아직 없음)"""

from urllib.parse import urlparse

from schemas import ReviewIn

VIDEO_HOSTS = {"youtube.com", "www.youtube.com", "m.youtube.com", "youtu.be", "vimeo.com", "www.vimeo.com"}
BUCKET = "review-images"  # 사진 올리기를 붙일 때 쓸 저장소 버킷 이름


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
