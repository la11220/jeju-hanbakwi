import { describe, expect, it } from "vitest";
import { defaultPicks, describeValues, opLabel, toSaveRequest } from "./adminAssistant";
import type { AssistantAction } from "./types";

const base: AssistantAction = { op: "update", spot_id: 3, title: "함덕", values: {}, ok: true, note: "" };

describe("describeValues", () => {
  it("칸 이름을 한국어로 붙이고 테마는 쉼표로 잇습니다", () => {
    expect(describeValues({ category: "바다", theme_tags: ["봄날", "킹덤"] })).toBe("분류: 바다 · 테마: 봄날, 킹덤");
  });

  it("숨김 칸은 숨김·보임으로 씁니다", () => {
    expect(describeValues({ hidden: true })).toBe("상태: 숨김");
    expect(describeValues({ hidden: false })).toBe("상태: 보임");
  });
});

describe("opLabel", () => {
  it("모르는 작업은 그대로 보여 줍니다", () => {
    expect(opLabel("hide")).toBe("숨기기");
    expect(opLabel("delete")).toBe("delete");
  });
});

describe("defaultPicks", () => {
  it("저장할 수 있는(ok) 줄만 미리 고릅니다", () => {
    const actions = [base, { ...base, ok: false, note: "목록에 없는 여행지예요." }, { ...base, op: "create", spot_id: null }];
    expect(defaultPicks(actions)).toEqual([0, 2]);
  });
});

describe("toSaveRequest", () => {
  it("create 는 추가 요청이 됩니다", () => {
    const req = toSaveRequest({ ...base, op: "create", spot_id: null, values: { title: "새 해변" } });
    expect(req).toEqual({ kind: "create", input: { title: "새 해변" } });
  });

  it("update·hide 는 spot_id 를 고치는 요청이 됩니다", () => {
    expect(toSaveRequest({ ...base, op: "hide", values: { hidden: true } })).toEqual({ kind: "update", id: 3, input: { hidden: true } });
  });

  it("spot_id 가 없으면 저장 요청을 만들지 않습니다", () => {
    expect(toSaveRequest({ ...base, spot_id: null })).toBeNull();
  });
});
