"use client";
// 챗봇 대화창 본문(머리글·말풍선·입력). 떠 있는 버튼(ChatWidget)과 시안에 끼우는 화면(/chat-frame)이 같이 씁니다.
import { Send, X } from "lucide-react";
import { useEffect, useRef, useState } from "react";
import type { useChat } from "@/hooks/useChat";
import { CHAT } from "@/lib/brand";
import { MAX_MESSAGE } from "@/lib/chat";
import type { Spot } from "@/lib/types";
import { ChatKeyForm } from "./ChatKeyForm";
import { chip } from "./ui";

// 관광지 카드는 첫 화면(시안)의 그 촬영지로 보냅니다. 상세 화면(/spots/[id])은 아직 예전 샘플 자료라 쓰지 않습니다.
// 시안은 Next 화면이 아니라 정적 파일이라 Link 가 아닌 일반 링크로 새로 읽습니다.
function MiniSpot({ spot, inFrame, onNavigate }: { spot: Spot; inFrame: boolean; onNavigate: () => void }) {
  return (
    <a
      href={`/#spot/${spot.id}`}
      target={inFrame ? "_top" : undefined} // 안쪽 틀(iframe)이면 바깥 화면을 움직입니다
      onClick={onNavigate}
      className="block rounded-card border border-line bg-surface px-3 py-2 hover:border-primary"
    >
      <p className="text-xs text-muted">
        {spot.category} · {spot.area}
      </p>
      <p className="text-sm font-bold">{spot.title}</p>
      {spot.one_liner && <p className="line-clamp-1 text-xs text-muted">{spot.one_liner}</p>}
    </a>
  );
}

type Props = {
  chat: ReturnType<typeof useChat>;
  onClose: () => void;
  className?: string;
  inFrame?: boolean;
};

export function ChatPanel({ chat, onClose, className = "", inFrame = false }: Props) {
  const { messages, sending, send, retry, freeLeft, hasOwnKey, needKey, keyError, saveKey, clearKey } = chat;
  const [draft, setDraft] = useState("");
  const endRef = useRef<HTMLDivElement>(null);

  // 새 말이 생기면 맨 아래로
  useEffect(() => {
    endRef.current?.scrollIntoView?.({ block: "end" });
  }, [messages, sending]);

  async function submit(text: string) {
    if (await send(text)) setDraft("");
  }

  const failedLast = messages[messages.length - 1]?.failed;

  return (
    <section role="dialog" aria-label={CHAT.title} className={`flex flex-col overflow-hidden bg-sand ${className}`}>
      <header className="flex items-center justify-between bg-primary px-4 py-3 text-white">
        <div>
          <h2 className="text-sm font-bold">{CHAT.title}</h2>
          {/* 남은 무료 횟수, 또는 내 키로 쓰는 중 */}
          <p className="text-xs text-white/85" data-testid="chat-quota">
            {hasOwnKey ? (
              <>
                {CHAT.usingOwnKey}{" "}
                <button type="button" onClick={clearKey} className="underline">
                  {CHAT.clearKey}
                </button>
              </>
            ) : freeLeft !== null ? (
              CHAT.freeLeft(freeLeft)
            ) : null}
          </p>
        </div>
        <button type="button" onClick={onClose} aria-label="챗봇 닫기">
          <X size={18} aria-hidden="true" />
        </button>
      </header>

      <div className="flex-1 space-y-3 overflow-y-auto p-3" aria-live="polite">
        <p className="rounded-card bg-surface px-3 py-2 text-sm">{CHAT.greeting}</p>
        {messages.length === 0 && (
          <div className="flex flex-wrap gap-2">
            {CHAT.examples.map((q) => (
              <button key={q} type="button" className={chip(false)} onClick={() => submit(q)} disabled={sending}>
                {q}
              </button>
            ))}
          </div>
        )}
        {messages.map((m) =>
          m.role === "user" ? (
            <div key={m.id} className="flex flex-col items-end gap-1">
              <p className="max-w-[85%] whitespace-pre-wrap rounded-card bg-primary px-3 py-2 text-sm text-white">{m.text}</p>
              {m.failed && <p className="max-w-[90%] text-right text-xs text-red-600">{m.error || CHAT.error}</p>}
            </div>
          ) : (
            <div key={m.id} className="space-y-2">
              <p className="max-w-[90%] whitespace-pre-wrap rounded-card bg-surface px-3 py-2 text-sm">{m.text}</p>
              {m.spots?.map((s) => <MiniSpot key={s.id} spot={s} inFrame={inFrame} onNavigate={onClose} />)}
            </div>
          ),
        )}
        {sending && (
          <p role="status" className="text-sm text-muted">
            {CHAT.thinking}
          </p>
        )}
        {failedLast && !sending && !needKey && (
          <button type="button" onClick={retry} className={chip(false)}>
            다시 시도
          </button>
        )}
        <div ref={endRef} />
      </div>

      {needKey ? (
        <ChatKeyForm onSave={saveKey} error={keyError} />
      ) : (
        <form
          className="flex gap-2 border-t border-line bg-surface p-3"
          onSubmit={(e) => {
            e.preventDefault();
            void submit(draft);
          }}
        >
          <input
            value={draft}
            onChange={(e) => setDraft(e.target.value)}
            maxLength={MAX_MESSAGE}
            placeholder={CHAT.placeholder}
            aria-label="질문 입력"
            className="min-w-0 flex-1 rounded-pill border border-line px-4 py-2 text-sm"
          />
          <button
            type="submit"
            disabled={sending || draft.trim().length === 0}
            aria-label="보내기"
            className="inline-flex size-10 shrink-0 items-center justify-center rounded-pill bg-primary text-white hover:bg-primary-dark disabled:opacity-50"
          >
            <Send size={16} aria-hidden="true" />
          </button>
        </form>
      )}
    </section>
  );
}
