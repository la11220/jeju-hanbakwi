// /scene-likes — 시안(public/scene-jeju.html)의 하트를 서버 찜에 저장하는 길.
//   GET                → { ids: [관광지 번호, ...] }   내가 하트한 곳
//   POST { spot_id }   → 201 { spot_id }              하트 누르기
//   DELETE ?spot_id=12 → 204                          하트 빼기
// 구글 로그인 없이 Supabase 익명 로그인으로 "이 브라우저의 사용자"를 만들고, 세션은 httpOnly 쿠키에 둡니다.
// 브라우저 스크립트는 토큰을 볼 수 없고, FastAPI 에는 Next 서버가 토큰을 붙여 부릅니다.
import { NextRequest, NextResponse } from "next/server";
import { addFavorite, ApiError, fetchFavoriteIds, removeFavorite } from "@/lib/api";
import { authConfigured } from "@/lib/anonAuth";
import { getSession, withCookie } from "@/lib/anonSession";

export const dynamic = "force-dynamic";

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
