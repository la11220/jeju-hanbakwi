// /scene-likes — 시안(public/scene-jeju.html)의 하트를 서버 찜에 저장하는 길.
//   GET                → { ids: [관광지 번호, ...] }   내가 하트한 곳
//   POST { spot_id }   → 201 { spot_id }              하트 누르기
//   DELETE ?spot_id=12 → 204                          하트 빼기
// 구글 로그인 없이 Supabase 익명 로그인으로 "이 브라우저의 사용자"를 만들고, 세션은 httpOnly 쿠키에 둡니다.
// 브라우저 스크립트는 토큰을 볼 수 없고, FastAPI 에는 Next 서버가 토큰을 붙여 부릅니다.
import { NextRequest, NextResponse } from "next/server";
import { addFavorite, ApiError, fetchFavoriteIds, removeFavorite } from "@/lib/api";
import {
  authConfigured,
  needsRefresh,
  parseSession,
  refreshSession,
  signUpAnonymous,
  type Session,
} from "@/lib/anonAuth";

export const dynamic = "force-dynamic";

const COOKIE = "anon_session";
const ONE_YEAR = 60 * 60 * 24 * 365;

/** 쿠키의 세션을 꺼내고, 없으면 익명 사용자를 새로 만들고, 곧 만료되면 새로 받습니다. */
async function getSession(req: NextRequest): Promise<{ session: Session; changed: boolean }> {
  const saved = parseSession(req.cookies.get(COOKIE)?.value);
  const now = Math.floor(Date.now() / 1000);
  if (!saved) return { session: await signUpAnonymous(), changed: true };
  if (needsRefresh(saved, now)) return { session: await refreshSession(saved.refresh_token), changed: true };
  return { session: saved, changed: false };
}

function withCookie(res: NextResponse, session: Session, changed: boolean) {
  if (changed) {
    res.cookies.set(COOKIE, JSON.stringify(session), {
      httpOnly: true, // 스크립트로 읽을 수 없게
      sameSite: "lax", // 다른 사이트가 몰래 하트를 누르게 하지 못하게
      secure: process.env.NODE_ENV === "production",
      path: "/",
      maxAge: ONE_YEAR,
    });
  }
  return res;
}

// 화면은 이 응답이 실패하면 하트를 브라우저에만 저장합니다.
function fail(error: unknown) {
  const status = error instanceof ApiError && error.status === 404 ? 404 : 502;
  const message = error instanceof ApiError ? error.message : "하트를 서버에 저장하지 못했어요.";
  return NextResponse.json({ error: message }, { status });
}
const notConfigured = () => NextResponse.json({ error: "로그인 설정이 아직 없어요." }, { status: 503 });
const badSpot = () => NextResponse.json({ error: "spot_id 가 필요해요." }, { status: 422 });
const validSpot = (n: number) => Number.isInteger(n) && n >= 1;

export async function GET(req: NextRequest) {
  if (!authConfigured()) return notConfigured();
  try {
    const { session, changed } = await getSession(req);
    const ids = await fetchFavoriteIds(session.access_token);
    return withCookie(NextResponse.json({ ids }), session, changed);
  } catch (error) {
    return fail(error);
  }
}

export async function POST(req: NextRequest) {
  if (!authConfigured()) return notConfigured();
  const body = (await req.json().catch(() => null)) as { spot_id?: unknown } | null;
  const spotId = Number(body?.spot_id);
  if (!validSpot(spotId)) return badSpot();
  try {
    const { session, changed } = await getSession(req);
    await addFavorite(session.access_token, spotId);
    return withCookie(NextResponse.json({ spot_id: spotId }, { status: 201 }), session, changed);
  } catch (error) {
    return fail(error);
  }
}

export async function DELETE(req: NextRequest) {
  if (!authConfigured()) return notConfigured();
  const spotId = Number(req.nextUrl.searchParams.get("spot_id"));
  if (!validSpot(spotId)) return badSpot();
  try {
    const { session, changed } = await getSession(req);
    await removeFavorite(session.access_token, spotId);
    return withCookie(new NextResponse(null, { status: 204 }), session, changed);
  } catch (error) {
    return fail(error);
  }
}
