// /auth/google/start — 구글 로그인 화면으로 보냅니다. PKCE 의 verifier 는 httpOnly 쿠키에 숨깁니다.
import { NextRequest, NextResponse } from "next/server";
import { authorizeUrl, googleAuthConfigured, makePkce } from "@/lib/googleAuth";
import { PKCE_COOKIE } from "@/lib/googleSession";

export const dynamic = "force-dynamic";

export async function GET(req: NextRequest) {
  if (!googleAuthConfigured()) return NextResponse.redirect(new URL("/admin?error=config", req.nextUrl.origin));
  const { verifier, challenge } = await makePkce();
  const redirectTo = `${req.nextUrl.origin}/auth/google/callback`;
  const res = NextResponse.redirect(authorizeUrl(redirectTo, challenge));
  res.cookies.set(PKCE_COOKIE, verifier, {
    httpOnly: true,
    sameSite: "lax", // 구글에서 돌아올 때 쿠키가 같이 와야 합니다
    secure: process.env.NODE_ENV === "production",
    path: "/auth/google",
    maxAge: 10 * 60, // 10분 안에 돌아와야 합니다
  });
  return res;
}
