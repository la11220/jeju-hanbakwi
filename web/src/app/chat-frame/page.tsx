"use client";

// 첫 화면 시안(public/scene-jeju.html)의 떠 있는 챗봇 창 안에 끼워지는 화면입니다.
// 시안은 Next 레이아웃을 쓰지 않는 정적 파일이라, 챗봇을 iframe 으로 가져옵니다.
// 레이아웃의 머리글·본문이 비치지 않도록 화면 전체를 덮습니다.
import { ChatPanel } from "@/components/ChatPanel";
import { useChat } from "@/hooks/useChat";

export default function ChatFramePage() {
  const chat = useChat();
  // 닫기는 바깥 화면(시안)이 합니다. 같은 주소의 화면에게만 알립니다.
  const close = () => window.parent.postMessage({ type: "chat-close" }, window.location.origin);
  return <ChatPanel chat={chat} onClose={close} inFrame className="fixed inset-0 z-[100] h-full" />;
}
