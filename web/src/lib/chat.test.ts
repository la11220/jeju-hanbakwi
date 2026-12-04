import { describe, expect, it } from "vitest";
import { cleanMessage, HISTORY_SENT, MAX_MESSAGE, toHistory, type ChatMessage } from "./chat";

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
