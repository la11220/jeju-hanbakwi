// /chat-send — 챗봇 화면이 부르는 길. 로그인 토큰은 여기(Next 서버)에서만 다룹니다.
//   GET              → { free_limit, free_used, free_left }   남은 무료 횟수
//   POST { message, history }  (+ 헤더 X-Gemini-Key: 본인 키, 선택) → { answer, spots, free_left, own_key }
// 구글 로그인 없이 Supabase 익명 로그인으로 "이 브라우저의 사용자"를 만들고, 세션은 httpOnly 쿠키에 둡니다.
// 무료 3번 · 호출 제한 · 본인 키 검사는 모두 FastAPI(POST /chat)가 합니다. 이 길은 토큰을 붙여 넘기기만 합니다.
// 본인 키는 이 요청에만 실어 넘기고 저장·기록하지 않습니다.
import { NextRequest, NextResponse } from "next/server";
import { ApiError, callChat, callChatUsage } from "@/lib/api";
import { authConfigured } from "@/lib/anonAuth";
import { getSession, withCookie } from "@/lib/anonSession";
import type { ChatTurn } from "@/lib/types";

export const dynamic = "force-dynamic";

function fail(error: unknown) {
  if (error instanceof ApiError && error.status > 0) {
    // 서버가 정한 상태(429 한도, 400 키 오류, 503 …)와 오류 이름을 그대로 화면에 전합니다.
    return NextResponse.json({ error: error.message, code: error.code }, { status: error.status });
  }
  return NextResponse.json({ error: "서버에 연결하지 못했어요.", code: "unreachable" }, { status: 502 });
}
const notConfigured = () =>
  NextResponse.json({ error: "로그인 설정이 아직 없어요.", code: "unavailable" }, { status: 503 });

export async function GET(req: NextRequest) {
  if (!authConfigured()) return notConfigured();
  try {
    const { session, changed } = await getSession(req);
    return withCookie(NextResponse.json(await callChatUsage(session.access_token)), session, changed);
  } catch (error) {
    return fail(error);
  }
}

export async function POST(req: NextRequest) {
  if (!authConfigured()) return notConfigured();
  const body = (await req.json().catch(() => null)) as { message?: unknown; history?: unknown } | null;
  if (typeof body?.message !== "string" || !Array.isArray(body.history ?? [])) {
    return NextResponse.json({ error: "message 가 필요해요." }, { status: 422 });
  }
  try {
    const { session, changed } = await getSession(req);
    const reply = await callChat(
      session.access_token,
      body.message,
      (body.history ?? []) as ChatTurn[],
      req.headers.get("x-gemini-key"),
    );
    return withCookie(NextResponse.json(reply), session, changed);
  } catch (error) {
    return fail(error);
  }
}
