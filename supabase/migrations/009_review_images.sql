-- 009: 후기 사진을 두는 공개 저장소 버킷
-- 올리기는 서버(FastAPI, 비밀 키)만 합니다. 누구나 주소로 사진을 볼 수 있게 공개(public)로 둡니다.
-- 저장소 쪽에서도 5MB · jpg/png/webp 만 받게 한 번 더 막습니다. 여러 번 실행해도 안전합니다.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('review-images', 'review-images', true, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;
