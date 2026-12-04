import { describe, expect, it } from "vitest";
import { cleanApiKey, cleanMessage, describeChatError, HISTORY_SENT, MAX_MESSAGE, toHistory, type ChatMessage } from "./chat";

describe("cleanMessage", () => {
  it("앞뒤 공백을 떼고 돌려줍니다", () => expect(cleanMessage("  안녕  ")).toBe("안녕"));
  it("빈 글·공백만 있는 글은 null", () => {
    expect(cleanMessage("")).toBeNull();
    expect(cleanMessage("   ")).toBeNull();
  });
  it("500자까지만 허용합니다", () => {
    expect(cleanMessage("가".repeat(MAX_MESSAGE))).not.toBeNull();
    expect(cleanMessage("가".repeat(MAX_MESSAGE + 1))).toBeNull();
  });
});

describe("toHistory", () => {
  const msg = (id: number, role: "user" | "model", failed = false): ChatMessage => ({ id, role, text: `말${id}`, failed });

  it("최근 10개만, 오래된 것부터 자릅니다", () => {
    const all = Array.from({ length: 14 }, (_, i) => msg(i, i % 2 === 0 ? "user" : "model"));
    const h = toHistory(all);
    expect(h).toHaveLength(HISTORY_SENT);
    expect(h[0].text).toBe("말4");
  });
  it("실패한 질문은 빼고, 카드 같은 값은 보내지 않습니다", () => {
    const h = toHistory([msg(1, "user"), { ...msg(2, "model"), spots: [] }, msg(3, "user", true)]);
    expect(h).toEqual([{ role: "user", text: "말1" }, { role: "model", text: "말2" }]);
  });
});

describe("cleanApiKey", () => {
  const good = "AIzaSyExampleExampleExample1234";
  it("공백을 떼고 모양이 맞으면 돌려줍니다", () => expect(cleanApiKey(`  ${good}
`)).toBe(good));
  it("짧거나 길거나 이상한 글자가 있으면 null", () => {
    for (const bad of ["", "short", "a".repeat(19), "a".repeat(101), `${good} x`, "한글키".repeat(10), "key;drop-table-xxxxxxxx"]) {
      expect(cleanApiKey(bad)).toBeNull();
    }
    expect(cleanApiKey("a".repeat(20))).not.toBeNull();
    expect(cleanApiKey("a".repeat(100))).not.toBeNull();
  });
});

describe("describeChatError", () => {
  it("서버의 오류 이름을 화면 반응으로 바꿉니다", () => {
    expect(describeChatError({ code: "free_limit_reached", message: "다 썼어요" })).toEqual({ kind: "limit", text: "다 썼어요" });
    expect(describeChatError({ code: "bad_key", message: "키 오류" }).kind).toBe("badKey");
    expect(describeChatError({ code: "rate_limited", message: "빨라요" }).kind).toBe("rate");
    expect(describeChatError({ code: "unavailable", message: "x" }).kind).toBe("other");
  });
  it("모르는 오류도 글을 돌려줍니다", () => {
    expect(describeChatError(new TypeError("boom"))).toEqual({ kind: "other", text: "boom" });
    expect(describeChatError(null).text).toBe("지금은 답할 수 없어요.");
  });
});
