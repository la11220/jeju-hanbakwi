// POST /scene-reviews/image — 시안의 후기 사진 한 장 올리기 (multipart, 필드 file) → 201 { url }
// 토큰은 httpOnly 쿠키에 있고 이 길이 FastAPI 를 부를 때만 붙입니다. 종류·크기는 서버가 다시 확인합니다.
import { NextRequest, NextResponse } from "next/server";
import { ApiError, uploadReviewImage } from "@/lib/api";
import { authConfigured } from "@/lib/anonAuth";
import { getSession, withCookie } from "@/lib/anonSession";

export const dynamic = "force-dynamic";

// 서버 한도(5MB)보다 큰 파일은 여기서 먼저 돌려보냅니다. (쓸데없이 서버까지 보내지 않게)
const MAX_BYTES = 5 * 1024 * 1024;

export async function POST(req: NextRequest) {
  if (!authConfigured()) return NextResponse.json({ error: "로그인 설정이 아직 없어요." }, { status: 503 });
  const form = await req.formData().catch(() => null);
  const file = form?.get("file");
  if (!(file instanceof Blob) || file.size === 0) return NextResponse.json({ error: "사진 파일이 필요해요." }, { status: 422 });
  if (file.size > MAX_BYTES) return NextResponse.json({ error: "사진은 5MB 이하로 올려 주세요." }, { status: 422 });
  try {
    const { session, changed } = await getSession(req);
    const name = file instanceof File ? file.name : "photo";
    const url = await uploadReviewImage(session.access_token, file, name);
    return withCookie(NextResponse.json({ url }, { status: 201 }), session, changed);
  } catch (error) {
    if (error instanceof ApiError && error.status === 422) return NextResponse.json({ error: error.message }, { status: 422 });
    const message = error instanceof ApiError ? error.message : "사진을 올리지 못했어요.";
    return NextResponse.json({ error: message }, { status: 502 });
  }
}
