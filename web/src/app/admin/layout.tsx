import type { Metadata } from "next";

// 화면 파일(page.tsx)이 "use client" 라서, 제목과 검색 제외는 이 layout 에서 지정합니다.
export const metadata: Metadata = {
  title: "관리자",
  description: "관리자 전용 화면입니다.",
  robots: { index: false, follow: false },
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}
