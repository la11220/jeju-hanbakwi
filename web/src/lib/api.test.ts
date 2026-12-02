import { afterEach, describe, expect, it, vi } from "vitest";
import { ApiError, fetchSpots } from "./api";

// 서버 대신 쪽마다 정해진 목록을 돌려주는 가짜 fetch
function fakeServer(total: number) {
  return vi.fn(async (url: string) => {
    const q = new URL(url).searchParams;
    const page = Number(q.get("page")), size = Number(q.get("size"));
    const start = (page - 1) * size;
    const items = Array.from({ length: Math.max(0, Math.min(size, total - start)) }, (_, i) => ({ id: start + i + 1 }));
    return new Response(JSON.stringify({ items, total, page, size }));
  });
}

afterEach(() => vi.unstubAllGlobals());

describe("fetchSpots", () => {
  it("한 쪽에 다 들어가면 한 번만 부릅니다", async () => {
    const f = fakeServer(29);
    vi.stubGlobal("fetch", f);
    const { items, total } = await fetchSpots();
    expect(items).toHaveLength(29);
    expect(total).toBe(29);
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
