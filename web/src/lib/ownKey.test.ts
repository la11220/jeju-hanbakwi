import { describe, expect, it } from "vitest";
import { clearOwnKey, loadOwnKey, saveOwnKey } from "./ownKey";

function memoryStore() {
  const m = new Map<string, string>();
  return {
    getItem: (k: string) => m.get(k) ?? null,
    setItem: (k: string, v: string) => void m.set(k, v),
    removeItem: (k: string) => void m.delete(k),
  };
}

describe("ownKey", () => {
  it("저장 → 읽기 → 지우기", () => {
    const s = memoryStore();
    expect(loadOwnKey(s)).toBeNull();
    saveOwnKey("AIzaSyExampleExampleExample1234", s);
    expect(loadOwnKey(s)).toBe("AIzaSyExampleExampleExample1234");
    clearOwnKey(s);
    expect(loadOwnKey(s)).toBeNull();
  });
  it("저장소가 없거나 막혀도 오류를 던지지 않습니다", () => {
    expect(loadOwnKey(null)).toBeNull();
    expect(() => saveOwnKey("k", null)).not.toThrow();
    const broken = {
      getItem: () => { throw new Error("blocked"); },
      setItem: () => { throw new Error("blocked"); },
      removeItem: () => { throw new Error("blocked"); },
    };
    expect(loadOwnKey(broken)).toBeNull();
    expect(() => saveOwnKey("k", broken)).not.toThrow();
    expect(() => clearOwnKey(broken)).not.toThrow();
  });
});

describe("subscribeOwnKey", () => {
  it("저장·지우기 때 구독자에게 알리고, 구독을 풀면 알리지 않습니다", async () => {
    const { subscribeOwnKey } = await import("./ownKey");
    const s = memoryStore();
    let calls = 0;
    const off = subscribeOwnKey(() => calls++);
    saveOwnKey("AIzaSyExampleExampleExample1234", s);
    clearOwnKey(s);
    expect(calls).toBe(2);
    off();
    saveOwnKey("AIzaSyExampleExampleExample1234", s);
    expect(calls).toBe(2);
  });
});
