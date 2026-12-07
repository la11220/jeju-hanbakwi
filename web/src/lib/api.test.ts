import { afterEach, describe, expect, it, vi } from "vitest";
import { ApiError, fetchSpots } from "./api";

// 서버 대신 커서(마지막 번호 다음부터)로 목록을 돌려주는 가짜 fetch
function fakeServer(total: number) {
  return vi.fn(async (url: string) => {
    const q = new URL(url).searchParams;
    const size = Number(q.get("size"));
    const start = Number(q.get("cursor") ?? 0);
    const count = Math.max(0, Math.min(size, total - start));
    const items = Array.from({ length: count }, (_, i) => ({ id: start + i + 1 }));
    const next_cursor = start + count < total ? start + count : null;
    return new Response(JSON.stringify({ items, next_cursor }));
  });
}

afterEach(() => vi.unstubAllGlobals());

describe("fetchSpots", () => {
  it("한 쪽에 다 들어가면 한 번만 부릅니다", async () => {
    const f = fakeServer(29);
    vi.stubGlobal("fetch", f);
    const { items } = await fetchSpots();
    expect(items).toHaveLength(29);
    expect(f).toHaveBeenCalledTimes(1);
  });

  it("50곳을 넘으면 다음 쪽을 이어 받아 합칩니다", async () => {
    const f = fakeServer(120);
    vi.stubGlobal("fetch", f);
    const { items } = await fetchSpots();
    expect(items.map((s) => s.id)).toEqual(Array.from({ length: 120 }, (_, i) => i + 1));
    expect(f).toHaveBeenCalledTimes(3);
  });

  it("서버에 닿지 못하면 status 0 오류", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => { throw new TypeError("fail"); }));
    await expect(fetchSpots()).rejects.toMatchObject({ status: 0 } satisfies Partial<ApiError>);
  });
});

const reply = { answer: "네", spots: [], free_left: 2, own_key: false };

describe("sendChat (브라우저 → /chat-send)", () => {
  it("질문과 이전 대화를 POST 로 보내고 답을 돌려줍니다", async () => {
    const f = vi.fn(async (_url: string, init?: RequestInit) => {
      expect(JSON.parse(String(init?.body))).toEqual({ message: "안녕", history: [{ role: "user", text: "a" }] });
      return new Response(JSON.stringify(reply));
    });
    vi.stubGlobal("fetch", f);
    const { sendChat } = await import("./api");
    expect(await sendChat("안녕", [{ role: "user", text: "a" }])).toEqual(reply);
    expect((f.mock.calls[0] as unknown as [string])[0]).toBe("/chat-send");
  });
  it("본인 키가 있을 때만 X-Gemini-Key 헤더를 붙입니다", async () => {
    const f = vi.fn(async () => new Response(JSON.stringify(reply)));
    vi.stubGlobal("fetch", f);
    const { sendChat } = await import("./api");
    await sendChat("x", []);
    await sendChat("x", [], "AIzaSyExampleExampleExample1234");
    const headers = (i: number) => (f.mock.calls[i] as unknown as [string, RequestInit])[1].headers as Record<string, string>;
    expect(headers(0)["X-Gemini-Key"]).toBeUndefined();
    expect(headers(1)["X-Gemini-Key"]).toBe("AIzaSyExampleExampleExample1234");
  });
  it("서버의 오류 이름(code)과 글을 오류에 담습니다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => new Response(JSON.stringify({ error: "다 썼어요", code: "free_limit_reached" }), { status: 429 })));
    const { sendChat } = await import("./api");
    await expect(sendChat("x", [])).rejects.toMatchObject({ status: 429, code: "free_limit_reached", message: "다 썼어요" });
  });
  it("FastAPI 모양({detail:{code,message}})도 읽습니다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => new Response(JSON.stringify({ detail: { code: "bad_key", message: "키 오류" } }), { status: 400 })));
    const { sendChat } = await import("./api");
    await expect(sendChat("x", [])).rejects.toMatchObject({ status: 400, code: "bad_key", message: "키 오류" });
  });
  it("응답이 JSON 이 아니어도 상태로 오류를 만듭니다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => new Response("<html>", { status: 500 })));
    const { sendChat } = await import("./api");
    await expect(sendChat("x", [])).rejects.toMatchObject({ status: 500 });
  });
  it("서버에 닿지 못하면 status 0 오류", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => { throw new TypeError("fail"); }));
    const { sendChat } = await import("./api");
    await expect(sendChat("x", [])).rejects.toMatchObject({ status: 0 });
  });
});

describe("fetchChatUsage", () => {
  it("남은 무료 횟수를 /chat-send 에서 받습니다", async () => {
    const f = vi.fn(async () => new Response(JSON.stringify({ free_limit: 3, free_used: 1, free_left: 2 })));
    vi.stubGlobal("fetch", f);
    const { fetchChatUsage } = await import("./api");
    expect(await fetchChatUsage()).toEqual({ free_limit: 3, free_used: 1, free_left: 2 });
    expect((f.mock.calls[0] as unknown as [string])[0]).toBe("/chat-send");
  });
});

describe("callChat (Next 서버 → FastAPI)", () => {
  it("로그인 토큰과 본인 키를 헤더에 실어 FastAPI 의 /chat 을 부릅니다", async () => {
    const f = vi.fn(async () => new Response(JSON.stringify(reply)));
    vi.stubGlobal("fetch", f);
    const { callChat } = await import("./api");
    await callChat("tok", "안녕", [], "AIzaSyExampleExampleExample1234");
    const [url, init] = f.mock.calls[0] as unknown as [string, RequestInit];
    expect(url).toMatch(/\/chat$/);
    expect(init.headers).toMatchObject({ Authorization: "Bearer tok", "X-Gemini-Key": "AIzaSyExampleExampleExample1234" });
  });
});

import { adminListQuery } from "./api";
describe("adminListQuery", () => {
  it("빈 칸은 빼고 쿼리를 만듭니다", () => {
    expect(adminListQuery({ q: "", hidden: true, cursor: null, size: 20 })).toBe("?hidden=true&size=20");
    expect(adminListQuery({ q: "김녕", cursor: 12 })).toBe("?q=%EA%B9%80%EB%85%95&cursor=12");
    expect(adminListQuery({})).toBe("");
  });
});
