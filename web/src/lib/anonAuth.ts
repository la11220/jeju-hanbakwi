// 이 파일이 하는 일: Supabase 익명 로그인. 구글 로그인 화면 없이 "이 브라우저의 사용자"를 하나 만듭니다.
// 토큰은 Next 서버(app/scene-likes/route.ts)만 다루고, 브라우저에는 httpOnly 쿠키로만 둡니다.
// 화면(정적 시안)이 토큰을 만지지 않으므로 스크립트로 토큰을 훔쳐 갈 수 없습니다.

// 공개 키(anon)만 씁니다. 비밀 키(service_role)는 웹에 두지 않습니다.
const SUPABASE_URL = (process.env.NEXT_PUBLIC_SUPABASE_URL || "").replace(/\/+$/, "");
const ANON_KEY = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || "";

export type Session = {
  access_token: string;
  refresh_token: string;
  expires_at: number; // 초 단위 시각(Unix). 이때가 지나면 access_token 을 새로 받아야 합니다.
};

export const authConfigured = () => Boolean(SUPABASE_URL && ANON_KEY);

/** 쿠키에 넣어 둔 글자 → 세션. 모양이 틀리면 null (새로 만들게 됩니다). */
export function parseSession(raw: string | undefined | null): Session | null {
  if (!raw) return null;
  try {
    const s = JSON.parse(raw);
    if (typeof s?.access_token === "string" && typeof s?.refresh_token === "string" && Number.isFinite(s?.expires_at)) {
      return { access_token: s.access_token, refresh_token: s.refresh_token, expires_at: s.expires_at };
    }
  } catch {
    // 깨진 쿠키는 없는 것으로 봅니다.
  }
  return null;
}

/** 곧 만료되면(기본 60초 전부터) 새로 받아야 합니다. 서버로 가는 사이에 만료되지 않게 여유를 둡니다. */
export function needsRefresh(session: Session, nowSec: number, marginSec = 60): boolean {
  return session.expires_at - marginSec <= nowSec;
}

/** Supabase 응답 → 세션. expires_at 이 없으면 expires_in 으로 계산합니다. */
export function toSession(data: unknown, nowSec: number): Session | null {
  const d = data as { access_token?: unknown; refresh_token?: unknown; expires_at?: unknown; expires_in?: unknown } | null;
  if (typeof d?.access_token !== "string" || typeof d?.refresh_token !== "string") return null;
  const expiresAt =
    typeof d.expires_at === "number" ? d.expires_at : nowSec + (typeof d.expires_in === "number" ? d.expires_in : 3600);
  return { access_token: d.access_token, refresh_token: d.refresh_token, expires_at: expiresAt };
}

async function authRequest(path: string, body: object): Promise<Session> {
  const res = await fetch(`${SUPABASE_URL}/auth/v1/${path}`, {
    method: "POST",
    headers: { apikey: ANON_KEY, "Content-Type": "application/json" },
    body: JSON.stringify(body),
    cache: "no-store",
    signal: AbortSignal.timeout(10_000), // Supabase 가 멈춰도 10초 뒤에는 오류로 돌려보냄
  });
  if (!res.ok) throw new Error(`익명 로그인 실패 (${res.status})`);
  const session = toSession(await res.json(), Math.floor(Date.now() / 1000));
  if (!session) throw new Error("익명 로그인 응답 모양이 다릅니다.");
  return session;
}

/** 새 익명 사용자를 만듭니다. (Supabase 대시보드에서 Anonymous sign-ins 를 켜야 합니다) */
export const signUpAnonymous = () => authRequest("signup", {});

/** 만료된 access_token 을 refresh_token 으로 새로 받습니다. */
export const refreshSession = (refreshToken: string) =>
  authRequest("token?grant_type=refresh_token", { refresh_token: refreshToken });
