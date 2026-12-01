import { describe, expect, it } from "vitest";
import { needsRefresh, parseSession, toSession } from "./anonAuth";

describe("parseSession", () => {
  it("쿠키 글자를 세션으로 읽습니다", () => {
    const raw = JSON.stringify({ access_token: "a", refresh_token: "r", expires_at: 100 });
    expect(parseSession(raw)).toEqual({ access_token: "a", refresh_token: "r", expires_at: 100 });
  });
  it("없거나 깨졌거나 모양이 틀리면 null", () => {
    expect(parseSession(undefined)).toBeNull();
    expect(parseSession("{깨짐")).toBeNull();
    expect(parseSession(JSON.stringify({ access_token: "a" }))).toBeNull();
  });
});

describe("needsRefresh", () => {
  const s = { access_token: "a", refresh_token: "r", expires_at: 1000 };
  it("만료 60초 전부터 새로 받아야 합니다", () => {
    expect(needsRefresh(s, 900)).toBe(false);
    expect(needsRefresh(s, 940)).toBe(true);
    expect(needsRefresh(s, 2000)).toBe(true);
  });
});

describe("toSession", () => {
  it("expires_at 이 있으면 그대로, 없으면 expires_in 으로 계산합니다", () => {
    expect(toSession({ access_token: "a", refresh_token: "r", expires_at: 5 }, 0)?.expires_at).toBe(5);
    expect(toSession({ access_token: "a", refresh_token: "r", expires_in: 3600 }, 100)?.expires_at).toBe(3700);
  });
  it("토큰이 없으면 null", () => {
    expect(toSession({ error: "x" }, 0)).toBeNull();
    expect(toSession(null, 0)).toBeNull();
  });
});
