// 관리자 AI 도우미 화면의 순수 함수. 제안 한 줄을 사람이 읽을 글로 바꾸고, 저장할 칸을 고릅니다.
import type { AssistantAction, SpotInput } from "@/lib/types";

const OP_LABEL: Record<string, string> = { create: "추가", update: "고치기", hide: "숨기기", show: "다시 보이기" };
const KEY_LABEL: Record<string, string> = {
  title: "제목",
  category: "분류",
  area: "지역",
  address: "주소",
  one_liner: "한 줄 소개",
  overview: "소개",
  theme_tags: "테마",
  indoor: "실내",
  hidden: "상태",
};

export function opLabel(op: string): string {
  return OP_LABEL[op] ?? op;
}

/** 제안된 칸을 "분류: 바다 · 테마: 봄날" 꼴의 글로 바꿉니다. 상태(hidden)는 숨김·보임으로 씁니다. */
export function describeValues(values: Record<string, unknown>): string {
  return Object.entries(values)
    .map(([key, value]) => {
      if (key === "hidden") return `${KEY_LABEL[key]}: ${value ? "숨김" : "보임"}`;
      const text = Array.isArray(value) ? value.join(", ") : String(value);
      return `${KEY_LABEL[key] ?? key}: ${text}`;
    })
    .join(" · ");
}

/** 처음에 미리 고를 줄의 번호: 저장할 수 있는(ok) 것만. */
export function defaultPicks(actions: AssistantAction[]): number[] {
  return actions.flatMap((a, i) => (a.ok ? [i] : []));
}

/** 제안 한 줄을 기존 저장 주소에 보낼 모양으로 바꿉니다. create 는 추가, 나머지는 spot_id 를 고칩니다. */
export function toSaveRequest(action: AssistantAction): { kind: "create"; input: SpotInput } | { kind: "update"; id: number; input: SpotInput } | null {
  if (action.op === "create") return { kind: "create", input: action.values as SpotInput };
  if (action.spot_id === null) return null;
  return { kind: "update", id: action.spot_id, input: action.values as SpotInput };
}
