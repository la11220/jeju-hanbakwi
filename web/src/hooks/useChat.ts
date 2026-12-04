"use client";
// 챗봇 대화 상태. 대화는 새로고침하면 사라지게 화면 메모리(state)에만 둡니다.
// 무료 횟수가 끝나면(needKey) 본인 Gemini 키를 받아 이어 갑니다. 키는 이 탭(sessionStorage)에만 둡니다.
import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from "react";
import { fetchChatUsage, sendChat } from "@/lib/api";
import { cleanApiKey, cleanMessage, describeChatError, toHistory, type ChatMessage } from "@/lib/chat";
import { CHAT } from "@/lib/brand";
import { clearOwnKey, loadOwnKey, saveOwnKey, subscribeOwnKey } from "@/lib/ownKey";

export function useChat() {
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [sending, setSending] = useState(false);
  const [freeLeft, setFreeLeft] = useState<number | null>(null); // 모르면 null
  // 내 키는 탭 저장소에 있으므로 바뀔 때 알림을 받아 읽습니다. (서버 그림에서는 항상 없음 → 화면이 어긋나지 않음)
  const ownKey = useSyncExternalStore(subscribeOwnKey, () => loadOwnKey(), () => null);
  const [limitHit, setLimitHit] = useState(false); // 서버가 "무료 끝"이라고 알려 줌
  const [keyError, setKeyError] = useState<string | null>(null);
  const nextId = useRef(1);
  const busy = useRef(false); // 연타해도 두 번 보내지 않게 (state 는 다음 그림에서야 바뀌므로 ref)

  // 처음 열 때 남은 무료 횟수를 물어봅니다. (못 물어봐도 대화는 됩니다)
  useEffect(() => {
    fetchChatUsage()
      .then((u) => setFreeLeft(u.free_left))
      .catch(() => {});
  }, []);

  /** 질문을 보냅니다. base 는 이 질문 이전의 대화. 질문이 못 쓰는 글이면 false. */
  const ask = useCallback(async (raw: string, base: ChatMessage[], key: string | null): Promise<boolean> => {
    const text = cleanMessage(raw);
    if (!text || busy.current) return false;
    busy.current = true;
    const mine: ChatMessage = { id: nextId.current++, role: "user", text };
    setMessages([...base, mine]);
    setSending(true);
    try {
      const reply = await sendChat(text, toHistory(base), key);
      setMessages((prev) => [...prev, { id: nextId.current++, role: "model", text: reply.answer, spots: reply.spots }]);
      setFreeLeft(reply.free_left); // 내 키로 쓰면 null
      setLimitHit(false);
      setKeyError(null);
    } catch (e) {
      const failure = describeChatError(e);
      if (failure.kind === "limit") {
        setFreeLeft(0);
        setLimitHit(true);
      } else if (failure.kind === "badKey") {
        // 거절당한 내 키는 버리고 다시 받습니다.
        clearOwnKey();
        setLimitHit(true);
        setKeyError(failure.text);
      }
      setMessages((prev) => prev.map((m) => (m.id === mine.id ? { ...m, failed: true, error: failure.text } : m)));
    } finally {
      busy.current = false;
      setSending(false);
    }
    return true;
  }, []);

  const send = useCallback((raw: string) => ask(raw, messages, ownKey), [ask, messages, ownKey]);

  /** 실패한 마지막 질문을 다시 보냅니다. */
  const retry = useCallback(() => {
    const last = messages[messages.length - 1];
    if (last?.failed) void ask(last.text, messages.slice(0, -1), ownKey);
  }, [ask, messages, ownKey]);

  /** 입력한 내 키를 저장하고, 막혀 있던 마지막 질문을 그 키로 다시 보냅니다. 키 모양이 틀리면 false. */
  const saveKey = useCallback(
    (raw: string): boolean => {
      const key = cleanApiKey(raw);
      if (!key) {
        setKeyError(CHAT.keyBadShape);
        return false;
      }
      saveOwnKey(key);
      setKeyError(null);
      setLimitHit(false);
      const last = messages[messages.length - 1];
      if (last?.failed) void ask(last.text, messages.slice(0, -1), key);
      return true;
    },
    [ask, messages],
  );

  /** 내 키를 지우고 무료 횟수 상태로 돌아갑니다. */
  const clearKey = useCallback(() => {
    clearOwnKey();
    fetchChatUsage()
      .then((u) => setFreeLeft(u.free_left))
      .catch(() => {});
  }, []);

  const needKey = !ownKey && (limitHit || freeLeft === 0);

  return { messages, sending, send, retry, freeLeft, hasOwnKey: Boolean(ownKey), needKey, keyError, saveKey, clearKey };
}
