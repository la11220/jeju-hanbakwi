// /admin-api/... — 관리자 화면이 부르는 길. Next 서버가 구글 세션 토큰을 붙여 FastAPI 의 /admin/... 으로 넘깁니다.
// 토큰은 브라우저에 가지 않습니다. 관리자인지 확인하는 일은 FastAPI(get_admin_user)가 합니다.
import { NextRequest, NextResponse } from "next/server";
import { API_URL } from "@/lib/api";
import { getGoogleSession, setSessionCookie } from "@/lib/googleSession";

export const dynamic = "force-dynamic";

// 넘겨도 되는 주소만 통과시킵니다. (아무 주소나 넘기는 통로가 되지 않게)
const ALLOWED = [
  /^me$/,
  /^spots$/,
  /^spots\/\d+$/,
  /^users$/,
  /^users\/[0-9a-f-]{36}$/,
];
const METHODS = new Set(["GET", "POST", "PATCH"]);

type Ctx = { params: Promise<{ path: string[] }> };

async function forward(req: NextRequest, ctx: Ctx) {
  if (!METHODS.has(req.method)) return NextResponse.json({ error: "지원하지 않는 방법이에요." }, { status: 405 });
  const sub = (await ctx.params).path.join("/");
  if (!ALLOWED.some((rule) => rule.test(sub))) return NextResponse.json({ error: "없는 주소예요." }, { status: 404 });

  const got = await getGoogleSession(req);
  if (!got) return NextResponse.json({ error: "로그인이 필요합니다." }, { status: 401 });

  const hasBody = req.method !== "GET";
  let res: Response;
  try {
    res = await fetch(`${API_URL}/admin/${sub}${req.nextUrl.search}`, {
      method: req.method,
      headers: { Authorization: `Bearer ${got.session.access_token}`, "Content-Type": "application/json" },
      body: hasBody ? await req.text() : undefined,
      cache: "no-store",
      signal: AbortSignal.timeout(10_000), // 서버가 멈춰도 화면이 무한정 기다리지 않게 (api.ts 의 일반 요청과 같은 10초)
    });
  } catch {
    return NextResponse.json({ error: "서버에 연결하지 못했어요." }, { status: 502 });
  }
  const out = new NextResponse(await res.text(), {
    status: res.status,
    headers: { "Content-Type": res.headers.get("content-type") ?? "application/json; charset=utf-8" },
  });
  return got.changed ? setSessionCookie(out, got.session) : out;
}

export const GET = forward;
export const POST = forward;
export const PATCH = forward;
