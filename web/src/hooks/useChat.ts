"use client";
// 챗봇 대화 상태. 새로고침하면 사라지게 화면 메모리(state)에만 둡니다.
import { useCallback, useRef, useState } from "react";
import { sendChat } from "@/lib/api";
import { cleanMessage, toHistory, type ChatMessage } from "@/lib/chat";

export function useChat() {
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [sending, setSending] = useState(false);
  const nextId = useRef(1);
  const busy = useRef(false); // 연타해도 두 번 보내지 않게 (state 는 다음 그림에서야 바뀌므로 ref)

  /** 질문을 보냅니다. history 는 이 질문 이전의 대화. 질문이 못 쓰는 글이면 false. */
  const ask = useCallback(async (raw: string, base: ChatMessage[]): Promise<boolean> => {
    const text = cleanMessage(raw);
    if (!text || busy.current) return false;
    busy.current = true;
    const mine: ChatMessage = { id: nextId.current++, role: "user", text };
    setMessages([...base, mine]);
    setSending(true);
    try {
      const reply = await sendChat(text, toHistory(base));
      setMessages((prev) => [...prev, { id: nextId.current++, role: "model", text: reply.answer, spots: reply.spots }]);
    } catch {
      setMessages((prev) => prev.map((m) => (m.id === mine.id ? { ...m, failed: true } : m)));
    } finally {
      busy.current = false;
      setSending(false);
    }
    return true;
  }, []);

  const send = useCallback((raw: string) => ask(raw, messages), [ask, messages]);

  /** 실패한 마지막 질문을 다시 보냅니다. */
  const retry = useCallback(() => {
    const last = messages[messages.length - 1];
    if (last?.failed) void ask(last.text, messages.slice(0, -1));
  }, [ask, messages]);

  return { messages, sending, send, retry };
}
