// 이 파일이 하는 일: 브라우저의 익명 로그인 세션(httpOnly 쿠키)을 꺼내고 갱신하는 Next 서버용 도우미.
// 하트(app/scene-likes)와 챗봇(app/chat-send)의 길이 같이 씁니다. 토큰은 브라우저 스크립트에 넘기지 않습니다.
import { NextRequest, NextResponse } from "next/server";
import { needsRefresh, parseSession, refreshSession, signUpAnonymous, type Session } from "@/lib/anonAuth";

const COOKIE = "anon_session";
const ONE_YEAR = 60 * 60 * 24 * 365;

/** 쿠키의 세션을 꺼내고, 없으면 익명 사용자를 새로 만들고, 곧 만료되면 새로 받습니다. */
export async function getSession(req: NextRequest): Promise<{ session: Session; changed: boolean }> {
  const saved = parseSession(req.cookies.get(COOKIE)?.value);
  const now = Math.floor(Date.now() / 1000);
  if (!saved) return { session: await signUpAnonymous(), changed: true };
  if (needsRefresh(saved, now)) return { session: await refreshSession(saved.refresh_token), changed: true };
  return { session: saved, changed: false };
}

export function withCookie(res: NextResponse, session: Session, changed: boolean) {
  if (changed) {
    res.cookies.set(COOKIE, JSON.stringify(session), {
      httpOnly: true, // 스크립트로 읽을 수 없게
      sameSite: "lax", // 다른 사이트가 몰래 요청을 보내지 못하게
      secure: process.env.NODE_ENV === "production",
      path: "/",
      maxAge: ONE_YEAR,
    });
  }
  return res;
}
