// /scene-reviews — 시안(public/scene-jeju.html)의 촬영지 후기.
//   GET ?spot_id=12            → { reviews: [...] }   누구나 (로그인 토큰이 있으면 내 글 표시)
//   POST { spot_id, body, image_urls, video_url } → 201 후기   익명 로그인 사용자 (사진은 /scene-reviews/image 로 먼저 올림)
//   DELETE ?review_id=7        → 204                  내 후기만
// 토큰은 httpOnly 쿠키에 있고, 이 길이 FastAPI 를 부를 때만 붙입니다. 브라우저 스크립트는 토큰을 보지 않습니다.
import { NextRequest, NextResponse } from "next/server";
import { addReview, ApiError, fetchReviews, removeReview } from "@/lib/api";
import { authConfigured } from "@/lib/anonAuth";
import { getSession, withCookie } from "@/lib/anonSession";

export const dynamic = "force-dynamic";

const notConfigured = () => NextResponse.json({ error: "로그인 설정이 아직 없어요." }, { status: 503 });
const validId = (n: number) => Number.isInteger(n) && n >= 1;

function fail(error: unknown) {
  if (error instanceof ApiError && error.status === 422) return NextResponse.json({ error: error.message }, { status: 422 });
  if (error instanceof ApiError && error.status === 404) return NextResponse.json({ error: error.message }, { status: 404 });
  const message = error instanceof ApiError ? error.message : "후기를 서버에 저장하지 못했어요.";
  return NextResponse.json({ error: message }, { status: 502 });
}

// 읽기는 로그인이 안 돼도 되니, 토큰을 못 얻으면 로그인 없이 읽습니다.
async function readToken(req: NextRequest): Promise<string | undefined> {
  try {
    return (await getSession(req)).session.access_token;
  } catch {
    return undefined;
  }
}

export async function GET(req: NextRequest) {
  const spotId = Number(req.nextUrl.searchParams.get("spot_id"));
  if (!validId(spotId)) return NextResponse.json({ error: "spot_id 가 필요해요." }, { status: 422 });
  try {
    // 로그인 정보가 없어도 후기는 읽을 수 있어야 합니다. 있으면 내 글 표시를 위해 토큰을 씁니다.
    const token = authConfigured() ? await readToken(req) : undefined;
    return NextResponse.json({ reviews: await fetchReviews(spotId, token) });
  } catch (error) {
    return fail(error);
  }
}

export async function POST(req: NextRequest) {
  if (!authConfigured()) return notConfigured();
  const body = (await req.json().catch(() => null)) as
    | { spot_id?: unknown; body?: unknown; image_urls?: unknown; video_url?: unknown }
    | null;
  const spotId = Number(body?.spot_id);
  if (!validId(spotId)) return NextResponse.json({ error: "spot_id 가 필요해요." }, { status: 422 });
  try {
    const { session, changed } = await getSession(req);
    const review = await addReview(session.access_token, spotId, {
      body: typeof body?.body === "string" ? body.body : "",
      image_urls: Array.isArray(body?.image_urls) ? body.image_urls.filter((u): u is string => typeof u === "string") : [],
      video_url: typeof body?.video_url === "string" ? body.video_url : null,
    });
    return withCookie(NextResponse.json(review, { status: 201 }), session, changed);
  } catch (error) {
    return fail(error);
  }
}

export async function DELETE(req: NextRequest) {
  if (!authConfigured()) return notConfigured();
  const reviewId = Number(req.nextUrl.searchParams.get("review_id"));
  if (!validId(reviewId)) return NextResponse.json({ error: "review_id 가 필요해요." }, { status: 422 });
  try {
    const { session, changed } = await getSession(req);
    await removeReview(session.access_token, reviewId);
    return withCookie(new NextResponse(null, { status: 204 }), session, changed);
  } catch (error) {
    return fail(error);
  }
}
