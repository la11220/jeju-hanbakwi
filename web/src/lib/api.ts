// 이 파일이 하는 일: 서버(FastAPI)와 통하는 유일한 문입니다.
// 화면은 fetch 를 직접 부르지 않고 여기 함수만 씁니다. 주소·응답 모양은 docs/api.md 를 따릅니다.
import type {
  AdminSpot,
  AdminSpotPage,
  AssistantOut,
  AdminUser,
  AdminUserPage,
  ChatReply,
  ChatTurn,
  ChatUsage,
  Review,
  ServerMeta,
  Spot,
  SpotInput,
  SpotList,
  Weather,
} from "./types";

// 배포에서는 Vercel 환경변수 NEXT_PUBLIC_API_URL 에 서버 주소를 넣습니다. 비어 있으면 내 PC 의 서버를 부릅니다.
export const API_URL = (process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000").replace(/\/+$/, "");

/** 서버가 오류를 돌려줬거나 서버에 닿지 못했을 때 던지는 오류. status 0 은 닿지 못한 것. */
export class ApiError extends Error {
  status: number;
  code?: string; // 서버가 준 오류 이름. 예: free_limit_reached (docs/api.md 의 POST /chat)
  constructor(status: number, message: string, code?: string) {
    super(message);
    this.name = "ApiError";
    this.status = status;
    this.code = code;
  }
}

// 서버(또는 날씨·AI)가 응답하지 않으면 화면이 "불러오는 중"에 영원히 머물 수 있어 시간 제한을 둡니다.
// AI 챗봇은 답하는 데 시간이 더 걸려 조금 길게 둡니다.
const TIMEOUT_MS = 10_000;
const CHAT_TIMEOUT_MS = 30_000;
function timedFetch(input: string, init: RequestInit = {}): Promise<Response> {
  const ms = input.includes("/chat") ? CHAT_TIMEOUT_MS : TIMEOUT_MS;
  return fetch(input, { ...init, signal: AbortSignal.timeout(ms) });
}

async function fetchSpotPage(cursor: number | null, size: number): Promise<SpotList> {
  const query = new URLSearchParams({ size: String(size) });
  if (cursor !== null) query.set("cursor", String(cursor));
  let res: Response;
  try {
    // 촬영지를 DB 에서 고치면 바로 보이도록 캐시하지 않습니다.
    res = await timedFetch(`${API_URL}/spots?${query}`, { cache: "no-store" });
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
  const items: SpotList["items"] = [];
  let cursor: number | null = null;
  for (let i = 0; i < maxPages; i++) {
    const page = await fetchSpotPage(cursor, size);
    items.push(...page.items);
    // next_cursor 가 null 이면 끝. 빈 쪽이 와도 끝 (그사이 DB 가 줄었을 때 끝없이 돌지 않게)
    if (page.next_cursor === null || page.items.length === 0) break;
    cursor = page.next_cursor;
  }
  return { items, next_cursor: null };
}

// ---------- 찜 (로그인 필요: 토큰을 Authorization 헤더로) ----------
async function authed(path: string, token: string, init: RequestInit = {}): Promise<Response> {
  let res: Response;
  try {
    res = await timedFetch(`${API_URL}${path}`, {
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

// ---------- 후기 (읽기는 누구나, 쓰기·지우기는 로그인 토큰) ----------
/** 촬영지 후기 목록(최근 순). token 이 있으면 내 글에 mine 표시가 붙습니다. */
export async function fetchReviews(spotId: number, token?: string): Promise<Review[]> {
  const headers: Record<string, string> = token ? { Authorization: `Bearer ${token}` } : {};
  let res: Response;
  try {
    res = await timedFetch(`${API_URL}/spots/${spotId}/reviews`, { headers, cache: "no-store" });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) throw new ApiError(res.status, `서버가 오류를 돌려줬어요. (${res.status})`);
  return (await res.json()) as Review[];
}

/** 후기 쓰기. 규칙에 어긋나면 서버가 준 설명(422)을 그대로 오류 글로 보냅니다. */
export async function addReview(
  token: string,
  spotId: number,
  body: { body: string; image_urls?: string[]; video_url?: string | null },
): Promise<Review> {
  let res: Response;
  try {
    res = await timedFetch(`${API_URL}/spots/${spotId}/reviews`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${token}` },
      body: JSON.stringify({ body: body.body, image_urls: body.image_urls ?? [], video_url: body.video_url ?? null }),
      cache: "no-store",
    });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) {
    const data = (await res.json().catch(() => null)) as { detail?: string } | null;
    throw new ApiError(res.status, typeof data?.detail === "string" ? data.detail : `서버가 오류를 돌려줬어요. (${res.status})`);
  }
  return (await res.json()) as Review;
}

/** 후기 사진 한 장 올리기 → 공개 주소. 종류·크기가 틀리면 서버 설명(422)을 오류 글로 보냅니다. */
export async function uploadReviewImage(token: string, file: Blob, name: string): Promise<string> {
  const form = new FormData();
  form.append("file", file, name);
  let res: Response;
  try {
    res = await timedFetch(`${API_URL}/reviews/images`, {
      method: "POST",
      headers: { Authorization: `Bearer ${token}` },
      body: form,
      cache: "no-store",
    });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) {
    const data = (await res.json().catch(() => null)) as { detail?: string } | null;
    throw new ApiError(res.status, typeof data?.detail === "string" ? data.detail : `서버가 오류를 돌려줬어요. (${res.status})`);
  }
  return ((await res.json()) as { url: string }).url;
}

export async function removeReview(token: string, reviewId: number): Promise<void> {
  await authed(`/reviews/${reviewId}`, token, { method: "DELETE" });
}

// ---------- 챗봇 ----------
// 로그인 토큰(httpOnly 쿠키)은 Next 서버의 /chat-send 길만 만집니다. 브라우저 화면은 그 길을 부르고,
// 그 길이 아래 callChat·callChatUsage 로 FastAPI 를 부릅니다.

/** 길이 돌려주는 오류 글 → ApiError. 길의 모양은 { error, code }, FastAPI 의 모양은 { detail: { code, message } }. */
async function chatError(res: Response, fallback: string): Promise<ApiError> {
  const body = (await res.json().catch(() => null)) as {
    error?: string;
    code?: string;
    detail?: { code?: string; message?: string } | string;
  } | null;
  const detail = typeof body?.detail === "object" ? body.detail : undefined;
  return new ApiError(res.status, body?.error || detail?.message || fallback, body?.code || detail?.code);
}

/** (브라우저) 질문과 이전 대화를 보내 답과 추천 관광지를 받습니다. ownKey 는 본인의 Gemini 키(무료 횟수 뒤에 씀). */
export async function sendChat(message: string, history: ChatTurn[], ownKey?: string | null): Promise<ChatReply> {
  let res: Response;
  try {
    res = await timedFetch("/chat-send", {
      method: "POST",
      headers: { "Content-Type": "application/json", ...(ownKey ? { "X-Gemini-Key": ownKey } : {}) },
      body: JSON.stringify({ message, history }),
      cache: "no-store",
    });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) throw await chatError(res, `서버가 오류를 돌려줬어요. (${res.status})`);
  return (await res.json()) as ChatReply;
}

/** (브라우저) 남은 무료 횟수. */
export async function fetchChatUsage(): Promise<ChatUsage> {
  let res: Response;
  try {
    res = await timedFetch("/chat-send", { cache: "no-store" });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) throw await chatError(res, `서버가 오류를 돌려줬어요. (${res.status})`);
  return (await res.json()) as ChatUsage;
}

/** (Next 서버 전용) 로그인 토큰을 붙여 FastAPI 의 POST /chat 을 부릅니다. 본인 키는 이 요청에만 실어 보내고 남기지 않습니다. */
export async function callChat(token: string, message: string, history: ChatTurn[], ownKey?: string | null): Promise<ChatReply> {
  let res: Response;
  try {
    res = await timedFetch(`${API_URL}/chat`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${token}`, ...(ownKey ? { "X-Gemini-Key": ownKey } : {}) },
      body: JSON.stringify({ message, history }),
      cache: "no-store",
    });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) throw await chatError(res, `서버가 오류를 돌려줬어요. (${res.status})`);
  return (await res.json()) as ChatReply;
}

/** 제주시·서귀포시 7일 날씨와 강풍 참고 표시 (GET /weather). 서버가 꺼져 있으면 ApiError. */
export async function getWeather(): Promise<Weather> {
  let res: Response;
  try {
    res = await timedFetch(`${API_URL}/weather`, { cache: "no-store" });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) throw new ApiError(res.status, `날씨 서버가 오류를 돌려줬어요. (${res.status})`);
  return (await res.json()) as Weather;
}

/** (Next 서버 전용) FastAPI 의 GET /chat/usage. */
export async function callChatUsage(token: string): Promise<ChatUsage> {
  return (await (await authed("/chat/usage", token)).json()) as ChatUsage;
}

// ---------- 관리자 화면 (브라우저 → Next 의 /admin-api → FastAPI) ----------
// 브라우저는 토큰을 보지 않습니다. Next 서버(app/admin-api)가 구글 세션 쿠키로 토큰을 붙입니다.

/** 관리자 주소의 응답 오류를 사람이 읽을 문장으로 바꿉니다. 422 의 기술적인 내용은 보여 주지 않습니다. */
function adminMessage(status: number, data: unknown): string {
  const d = data as { error?: unknown; detail?: unknown } | null;
  if (typeof d?.error === "string") return d.error;
  if (typeof d?.detail === "string") return d.detail;
  if (status === 422) return "입력한 내용을 다시 확인해 주세요.";
  return `서버가 오류를 돌려줬어요. (${status})`;
}

async function adminCall<T>(path: string, init: RequestInit = {}): Promise<T> {
  let res: Response;
  try {
    res = await timedFetch(`/admin-api${path}`, {
      ...init,
      headers: { "Content-Type": "application/json" },
      cache: "no-store",
    });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  const data = await res.json().catch(() => null);
  if (!res.ok) throw new ApiError(res.status, adminMessage(res.status, data));
  return data as T;
}

/** 목록 주소의 쿼리 문자열. 빈 칸은 빼서 보냅니다. */
export function adminListQuery(params: Record<string, string | number | boolean | null | undefined>): string {
  const q = new URLSearchParams();
  for (const [key, value] of Object.entries(params)) {
    if (value !== null && value !== undefined && value !== "") q.set(key, String(value));
  }
  const text = q.toString();
  return text ? `?${text}` : "";
}

export const fetchAdminMe = () => adminCall<{ id: string; email: string | null }>("/me");

export const fetchAdminSpots = (params: { q?: string; hidden?: boolean; cursor?: number | null }) =>
  adminCall<AdminSpotPage>(`/spots${adminListQuery({ size: 20, ...params })}`);

export const createAdminSpot = (input: SpotInput) =>
  adminCall<AdminSpot>("/spots", { method: "POST", body: JSON.stringify(input) });

export const updateAdminSpot = (id: number, changes: SpotInput) =>
  adminCall<AdminSpot>(`/spots/${id}`, { method: "PATCH", body: JSON.stringify(changes) });

/** AI 도우미에게 말을 전하고 제안을 받습니다. 저장하지 않습니다(저장은 createAdminSpot·updateAdminSpot). */
export const askAdminAssistant = (message: string) =>
  adminCall<AssistantOut>("/assistant", { method: "POST", body: JSON.stringify({ message }) });

export const fetchAdminUsers = (params: { q?: string; cursor?: number | null }) =>
  adminCall<AdminUserPage>(`/users${adminListQuery({ size: 20, ...params })}`);

export const setUserSuspended = (id: string, suspended: boolean) =>
  adminCall<AdminUser>(`/users/${id}`, { method: "PATCH", body: JSON.stringify({ suspended }) });

/** 이 브라우저의 구글 세션 쿠키를 지웁니다. */
export async function signOutGoogle(): Promise<void> {
  await fetch("/auth/logout", { method: "POST", cache: "no-store" });
}

/** 선택지(분류·지역·테마)는 공개 주소 /meta 에서 받습니다. */
export async function fetchMeta(): Promise<ServerMeta> {
  let res: Response;
  try {
    res = await timedFetch(`${API_URL}/meta`, { cache: "no-store" });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요.");
  }
  if (!res.ok) throw new ApiError(res.status, `서버가 오류를 돌려줬어요. (${res.status})`);
  return (await res.json()) as ServerMeta;
}
