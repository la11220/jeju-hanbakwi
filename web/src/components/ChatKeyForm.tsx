"use client";
// 무료 이용이 끝났을 때 본인 Gemini 키를 받는 칸. 키는 useChat 이 이 탭에만 보관합니다.
import { KeyRound } from "lucide-react";
import { useState } from "react";
import { CHAT } from "@/lib/brand";

type Props = { onSave: (key: string) => boolean; error: string | null };

export function ChatKeyForm({ onSave, error }: Props) {
  const [draft, setDraft] = useState("");
  return (
    <form
      className="space-y-2 border-t border-line bg-surface p-3"
      onSubmit={(e) => {
        e.preventDefault();
        if (onSave(draft)) setDraft("");
      }}
    >
      <p className="flex items-center gap-1.5 text-sm font-bold">
        <KeyRound size={16} aria-hidden="true" />
        {CHAT.keyTitle}
      </p>
      <p className="text-xs text-muted">{CHAT.keyHelp}</p>
      <a href={CHAT.keyLink} target="_blank" rel="noopener noreferrer" className="text-xs font-semibold text-secondary underline">
        {CHAT.keyLinkText}
        <span className="sr-only"> (새 창)</span>
      </a>
      <div className="flex gap-2">
        <input
          type="password"
          autoComplete="off"
          spellCheck={false}
          value={draft}
          onChange={(e) => setDraft(e.target.value)}
          placeholder={CHAT.keyPlaceholder}
          aria-label="Gemini API 키"
          className="min-w-0 flex-1 rounded-pill border border-line px-4 py-2 text-sm"
        />
        <button
          type="submit"
          disabled={draft.trim().length === 0}
          className="shrink-0 rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary-dark disabled:opacity-50"
        >
          {CHAT.keySave}
        </button>
      </div>
      {error && (
        <p role="alert" className="text-xs text-red-600">
          {error}
        </p>
      )}
    </form>
  );
}
