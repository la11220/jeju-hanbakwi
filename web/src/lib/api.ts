// 이 파일이 하는 일: 서버(FastAPI)와 통하는 유일한 문입니다.
// 화면은 fetch 를 직접 부르지 않고 여기 함수만 씁니다. 주소·응답 모양은 docs/api.md 를 따릅니다.
import type { ChatReply, ChatTurn, Spot, SpotList } from "./types";

// 배포에서는 Vercel 환경변수 NEXT_PUBLIC_API_URL 에 서버 주소를 넣습니다. 비어 있으면 내 PC 의 서버를 부릅니다.
export const API_URL = (process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000").replace(/\/+$/, "");

/** 서버가 오류를 돌려줬거나 서버에 닿지 못했을 때 던지는 오류. status 0 은 닿지 못한 것. */
export class ApiError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.name = "ApiError";
    this.status = status;
  }
}

async function fetchSpotPage(page: number, size: number): Promise<SpotList> {
  let res: Response;
  try {
    // 촬영지를 DB 에서 고치면 바로 보이도록 캐시하지 않습니다.
    res = await fetch(`${API_URL}/spots?page=${page}&size=${size}`, { cache: "no-store" });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) throw new ApiError(res.status, `서버가 오류를 돌려줬어요. (${res.status})`);
  return (await res.json()) as SpotList;
}

/**
 * 관광지(촬영지) 목록 전체. 서버가 한 번에 주는 최대치가 50건이라,
 * 촬영지가 50곳을 넘으면 다음 쪽을 이어 받아 합칩니다. (작품을 계속 더해도 뒤쪽이 빠지지 않게)
 */
export async function fetchSpots(size = 50, maxPages = 20): Promise<SpotList> {
  const first = await fetchSpotPage(1, size);
  const items = [...first.items];
  for (let page = 2; items.length < first.total && page <= maxPages; page++) {
    const next = await fetchSpotPage(page, size);
    if (next.items.length === 0) break; // 그사이 DB 가 줄었을 때 끝없이 돌지 않게
    items.push(...next.items);
  }
  return { items, total: first.total, page: 1, size: items.length };
}

// ---------- 찜 (로그인 필요: 토큰을 Authorization 헤더로) ----------
async function authed(path: string, token: string, init: RequestInit = {}): Promise<Response> {
  let res: Response;
  try {
    res = await fetch(`${API_URL}${path}`, {
      ...init,
      headers: { ...(init.headers || {}), Authorization: `Bearer ${token}` },
      cache: "no-store",
    });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) throw new ApiError(res.status, `서버가 오류를 돌려줬어요. (${res.status})`);
  return res;
}

/** 내가 찜한 관광지의 번호들 (최근에 찜한 순). */
export async function fetchFavoriteIds(token: string): Promise<number[]> {
  const spots = (await (await authed("/me/favorites", token)).json()) as Spot[];
  return spots.map((s) => s.id);
}

export async function addFavorite(token: string, spotId: number): Promise<void> {
  await authed("/me/favorites", token, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ spot_id: spotId }),
  });
}

export async function removeFavorite(token: string, spotId: number): Promise<void> {
  await authed(`/me/favorites/${spotId}`, token, { method: "DELETE" });
}

// ---------- 챗봇 (로그인 없이) ----------
/** 질문과 이전 대화를 보내 답과 추천 관광지를 받습니다. */
export async function sendChat(message: string, history: ChatTurn[]): Promise<ChatReply> {
  let res: Response;
  try {
    res = await fetch(`${API_URL}/chat`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ message, history }),
      cache: "no-store",
    });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (res.status === 503) throw new ApiError(503, "지금은 답할 수 없어요. 잠시 뒤 다시 해 주세요.");
  if (!res.ok) throw new ApiError(res.status, `서버가 오류를 돌려줬어요. (${res.status})`);
  return (await res.json()) as ChatReply;
}
