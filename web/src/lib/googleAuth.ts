// 이 파일이 하는 일: 구글 로그인(Supabase OAuth, PKCE 방식)의 주소 만들기 · 받은 코드를 세션으로 바꾸기 · 세션 갱신.
// 토큰은 Next 서버 route(app/auth/google, app/admin-api)에서만 다루고, 브라우저에는 httpOnly 쿠키로만 둡니다.
// 공개 키(anon)만 씁니다. 비밀 키(service_role)는 웹에 두지 않습니다.
import { toSession, type Session } from "@/lib/anonAuth";

const SUPABASE_URL = (process.env.NEXT_PUBLIC_SUPABASE_URL || "").replace(/\/+$/, "");
const ANON_KEY = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || "";

export const googleAuthConfigured = () => Boolean(SUPABASE_URL && ANON_KEY);

function base64url(bytes: Uint8Array): string {
  let text = "";
  for (const b of bytes) text += String.fromCharCode(b);
  return btoa(text).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

/** PKCE 짝: verifier 는 쿠키에 숨겨 두고, challenge 만 구글 쪽 주소에 실어 보냅니다. */
export async function makePkce(): Promise<{ verifier: string; challenge: string }> {
  const verifier = base64url(crypto.getRandomValues(new Uint8Array(32)));
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(verifier));
  return { verifier, challenge: base64url(new Uint8Array(digest)) };
}

/** 구글 로그인 화면으로 보내는 주소. redirectTo 는 Supabase 대시보드의 Redirect URLs 에 등록돼 있어야 합니다. */
export function authorizeUrl(redirectTo: string, challenge: string): string {
  const query = new URLSearchParams({
    provider: "google",
    redirect_to: redirectTo,
    code_challenge: challenge,
    code_challenge_method: "s256",
  });
  return `${SUPABASE_URL}/auth/v1/authorize?${query.toString()}`;
}

async function tokenRequest(path: string, body: object, what: string): Promise<Session> {
  const res = await fetch(`${SUPABASE_URL}/auth/v1/${path}`, {
    method: "POST",
    headers: { apikey: ANON_KEY, "Content-Type": "application/json" },
    body: JSON.stringify(body),
    cache: "no-store",
    signal: AbortSignal.timeout(10_000), // Supabase 가 멈춰도 10초 뒤에는 오류로 돌려보냄
  });
  if (!res.ok) throw new Error(`${what} 실패 (${res.status})`);
  const session = toSession(await res.json(), Math.floor(Date.now() / 1000));
  if (!session) throw new Error(`${what} 응답 모양이 다릅니다.`);
  return session;
}

/** 구글에서 돌아온 코드 + 숨겨 둔 verifier → 세션. */
export const exchangeCode = (code: string, verifier: string) =>
  tokenRequest("token?grant_type=pkce", { auth_code: code, code_verifier: verifier }, "구글 로그인");

/** 만료된 세션을 refresh_token 으로 새로 받습니다. */
export const refreshGoogleSession = (refreshToken: string) =>
  tokenRequest("token?grant_type=refresh_token", { refresh_token: refreshToken }, "로그인 갱신");
