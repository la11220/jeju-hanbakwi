// 챗봇 계산(화면 없이 테스트할 수 있게 순수 함수로 뺐습니다).
import type { ChatTurn, Spot } from "./types";

export const MAX_MESSAGE = 500;   // 서버가 받는 질문 최대 길이
export const HISTORY_SENT = 10;   // 서버로 보낼 이전 대화 개수

export type ChatMessage = {
  id: number;
  role: "user" | "model";
  text: string;
  spots?: Spot[];
  failed?: boolean;   // 답을 못 받은 질문 (다시 시도 버튼을 붙임)
};

/** 보낼 질문으로 쓸 수 있는지 확인하고, 앞뒤 공백을 뗀 글을 돌려줍니다. 안 되면 null. */
export function cleanMessage(raw: string): string | null {
  const text = raw.trim();
  return text.length === 0 || text.length > MAX_MESSAGE ? null : text;
}

/** 화면의 대화를 서버에 보낼 history 로 바꿉니다. 실패한 질문은 빼고 최근 10개만. */
export function toHistory(messages: ChatMessage[]): ChatTurn[] {
  return messages
    .filter((m) => !m.failed)
    .slice(-HISTORY_SENT)
    .map((m) => ({ role: m.role, text: m.text }));
}
