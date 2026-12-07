// /auth/google/callback — 구글에서 돌아온 코드를 세션으로 바꿔 httpOnly 쿠키에 둡니다. 끝나면 /admin 으로.
import { NextRequest, NextResponse } from "next/server";
import { exchangeCode } from "@/lib/googleAuth";
import { PKCE_COOKIE, setSessionCookie } from "@/lib/googleSession";

export const dynamic = "force-dynamic";

function back(req: NextRequest, error?: string) {
  const url = new URL("/admin", req.nextUrl.origin);
  if (error) url.searchParams.set("error", error);
  const res = NextResponse.redirect(url);
  res.cookies.delete({ name: PKCE_COOKIE, path: "/auth/google" });
  return res;
}

export async function GET(req: NextRequest) {
  const code = req.nextUrl.searchParams.get("code");
  const verifier = req.cookies.get(PKCE_COOKIE)?.value;
  if (!code || !verifier) return back(req, "login");   // 주소를 직접 열었거나 10분이 지난 경우
  try {
    const session = await exchangeCode(code, verifier);
    return setSessionCookie(back(req), session);
  } catch {
    return back(req, "login");
  }
}
