import { createHash } from "node:crypto";
import { afterEach, describe, expect, it, vi } from "vitest";
import { authorizeUrl, exchangeCode, makePkce } from "./googleAuth";

afterEach(() => vi.unstubAllGlobals());

describe("makePkce", () => {
  it("challenge 은 verifier 의 SHA-256 을 base64url 로 적은 것입니다", async () => {
    const { verifier, challenge } = await makePkce();
    const expected = createHash("sha256").update(verifier).digest("base64url");
    expect(challenge).toBe(expected);
    expect(verifier).toMatch(/^[A-Za-z0-9_-]{43}$/);
  });

  it("매번 다른 verifier 를 만듭니다", async () => {
    expect((await makePkce()).verifier).not.toBe((await makePkce()).verifier);
  });
});

describe("authorizeUrl", () => {
  it("구글 로그인 주소에 PKCE 조건을 실어 보냅니다", () => {
    const url = new URL(authorizeUrl("http://localhost:3000/auth/google/callback", "abc"), "http://x");
    expect(url.pathname).toBe("/auth/v1/authorize");
    expect(url.searchParams.get("provider")).toBe("google");
    expect(url.searchParams.get("redirect_to")).toBe("http://localhost:3000/auth/google/callback");
    expect(url.searchParams.get("code_challenge")).toBe("abc");
    expect(url.searchParams.get("code_challenge_method")).toBe("s256");
  });
});

describe("exchangeCode", () => {
  it("코드와 verifier 로 세션을 받습니다", async () => {
    const f = vi.fn(async () => new Response(JSON.stringify({ access_token: "a", refresh_token: "r", expires_in: 3600 })));
    vi.stubGlobal("fetch", f);
    const session = await exchangeCode("the-code", "the-verifier");
    const [url, init] = f.mock.calls[0] as unknown as [string, RequestInit];
    expect(url).toContain("/auth/v1/token?grant_type=pkce");
    expect(JSON.parse(String(init.body))).toEqual({ auth_code: "the-code", code_verifier: "the-verifier" });
    expect(session.access_token).toBe("a");
    expect(session.expires_at).toBeGreaterThan(Date.now() / 1000);
  });

  it("실패하면 오류를 던집니다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => new Response("no", { status: 400 })));
    await expect(exchangeCode("c", "v")).rejects.toThrow("구글 로그인 실패 (400)");
  });
});
