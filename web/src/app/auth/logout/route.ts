// /auth/logout — 구글 세션 쿠키를 지웁니다. (Supabase 쪽 세션은 그대로 두고, 이 브라우저에서만 나갑니다)
import { NextResponse } from "next/server";
import { clearSessionCookie } from "@/lib/googleSession";

export const dynamic = "force-dynamic";

export async function POST() {
  return clearSessionCookie(NextResponse.json({ ok: true }));
}
