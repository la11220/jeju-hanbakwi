// 이 파일이 하는 일: 구글 로그인 세션을 httpOnly 쿠키에서 꺼내고(필요하면 갱신), 저장하고, 지웁니다. (Next 서버용)
// 익명 세션(anon_session 쿠키)과는 따로 둡니다. 관리자 화면은 구글 로그인 세션만 씁니다.
import type { NextRequest, NextResponse } from "next/server";
import { needsRefresh, parseSession, type Session } from "@/lib/anonAuth";
import { refreshGoogleSession } from "@/lib/googleAuth";

export const SESSION_COOKIE = "google_session";
export const PKCE_COOKIE = "google_pkce";
const ONE_HOUR = 60 * 60;

/** 쿠키의 구글 세션을 꺼냅니다. 곧 만료되면 갱신하고, 갱신도 안 되면 null(로그인 필요). */
export async function getGoogleSession(req: NextRequest): Promise<{ session: Session; changed: boolean } | null> {
  const saved = parseSession(req.cookies.get(SESSION_COOKIE)?.value);
  if (!saved) return null;
  if (!needsRefresh(saved, Math.floor(Date.now() / 1000))) return { session: saved, changed: false };
  try {
    return { session: await refreshGoogleSession(saved.refresh_token), changed: true };
  } catch {
    return null;
  }
}

const cookieBase = {
  httpOnly: true, // 스크립트로 읽을 수 없게
  sameSite: "lax" as const, // 다른 사이트가 몰래 요청을 보내지 못하게
  secure: process.env.NODE_ENV === "production",
  path: "/",
};

/** 로그인 성공 또는 갱신 때 세션을 쿠키에 둡니다. */
export function setSessionCookie(res: NextResponse, session: Session) {
  res.cookies.set(SESSION_COOKIE, JSON.stringify(session), { ...cookieBase, maxAge: ONE_HOUR * 24 * 30 });
  return res;
}

export function clearSessionCookie(res: NextResponse) {
  res.cookies.set(SESSION_COOKIE, "", { ...cookieBase, maxAge: 0 });
  return res;
}
