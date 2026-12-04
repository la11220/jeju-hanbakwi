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
  error?: string;     // 못 받은 까닭 (화면에 보여 줄 글)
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

// 본인 Gemini 키 모양: 영문·숫자·-·_ 20~100자. 서버(api/services/chat.py)와 같은 규칙입니다.
const KEY_PATTERN = /^[A-Za-z0-9_-]{20,100}$/;

/** 입력한 키의 앞뒤 공백을 떼고, 모양이 맞으면 돌려줍니다. 틀리면 null. */
export function cleanApiKey(raw: string): string | null {
  const key = raw.trim();
  return KEY_PATTERN.test(key) ? key : null;
}

export type ChatFailure = {
  kind: "limit" | "badKey" | "rate" | "other";
  text: string; // 화면에 보여 줄 글
};

/** 서버가 준 오류 이름(code) → 화면이 어떻게 반응할지. (docs/api.md 의 POST /chat 오류 표) */
export function describeChatError(err: unknown): ChatFailure {
  const e = err as { code?: string; message?: string } | null;
  const text = e?.message || "지금은 답할 수 없어요.";
  switch (e?.code) {
    case "free_limit_reached":
      return { kind: "limit", text };
    case "bad_key":
      return { kind: "badKey", text };
    case "rate_limited":
      return { kind: "rate", text };
    default:
      return { kind: "other", text };
  }
}
