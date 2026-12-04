"use client";
// 모든 Next 화면 오른쪽 아래에 떠 있는 챗봇 버튼. 대화창 본문은 ChatPanel, 상태는 useChat.
// (첫 화면 시안은 Next 화면이 아니라서 public/scene-jeju.html 이 /chat-frame 을 따로 끼웁니다)
import { MessageCircle, X } from "lucide-react";
import { usePathname } from "next/navigation";
import { useState } from "react";
import { useChat } from "@/hooks/useChat";
import { ChatPanel } from "./ChatPanel";

export function ChatWidget() {
  const [open, setOpen] = useState(false);
  const chat = useChat(); // 닫아도 대화가 남도록 대화창 밖에서 들고 있습니다
  const pathname = usePathname();

  // 시안 안에 끼워지는 /chat-frame 은 자기 버튼이 필요 없습니다.
  if (pathname === "/chat-frame") return null;

  return (
    <>
      {open && (
        <ChatPanel
          chat={chat}
          onClose={() => setOpen(false)}
          className="fixed bottom-36 right-4 z-50 h-[min(70vh,540px)] w-[calc(100vw-2rem)] max-w-sm rounded-card border border-line shadow-xl md:bottom-24"
        />
      )}

      {/* 좁은 화면에서는 하단 탭(약 56px)에 가리지 않게 bottom-20 */}
      <button
        type="button"
        onClick={() => setOpen((v) => !v)}
        aria-label={open ? "챗봇 닫기" : "챗봇 열기"}
        aria-expanded={open}
        className="fixed bottom-20 right-4 z-50 inline-flex size-14 items-center justify-center rounded-pill bg-primary text-white shadow-lg hover:bg-primary-dark md:bottom-6"
      >
        {open ? <X size={24} aria-hidden="true" /> : <MessageCircle size={24} aria-hidden="true" />}
      </button>
    </>
  );
}
