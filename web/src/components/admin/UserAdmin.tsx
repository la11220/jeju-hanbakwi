"use client";
// 관리자 사용자 탭: 이메일 검색 · 더 보기 · 이용 정지·해제 (지우기는 없음). 자기 자신은 정지할 수 없습니다.
import { useState } from "react";
import { ApiError, setUserSuspended } from "@/lib/api";
import { useAdminUsers } from "@/hooks/useAdmin";
import { btnOutline, card, inputClass } from "@/components/ui";
import { Empty, Loading } from "@/components/States";
import type { AdminUser } from "@/lib/types";

export function UserAdmin({ adminId }: { adminId: string }) {
  const [typed, setTyped] = useState("");
  const [q, setQ] = useState("");
  const [rowError, setRowError] = useState<string | null>(null);
  const list = useAdminUsers(q);

  const toggle = async (user: AdminUser) => {
    setRowError(null);
    try {
      const saved = await setUserSuspended(user.id, !user.suspended);
      list.setItems((prev) => prev.map((u) => (u.id === saved.id ? { ...u, ...saved } : u)));
    } catch (e) {
      setRowError(e instanceof ApiError ? e.message : "바꾸지 못했어요.");
    }
  };

  return (
    <section className="flex flex-col gap-4">
      <form className="flex gap-2" onSubmit={(e) => { e.preventDefault(); setQ(typed.trim()); }}>
        <input className={inputClass} value={typed} maxLength={50} onChange={(e) => setTyped(e.target.value)} placeholder="이메일 일부로 찾기" aria-label="사용자 검색" />
        <button type="submit" className={btnOutline}>찾기</button>
      </form>

      {rowError && <p role="alert" className="text-sm text-red-600">{rowError}</p>}

      {list.loading && <Loading />}
      {!list.loading && list.error && (
        <div role="alert" className="flex flex-col items-center gap-2 py-10 text-center">
          <p>{list.error}</p>
          <button type="button" className={btnOutline} onClick={list.reload}>다시 시도</button>
        </div>
      )}
      {!list.loading && !list.error && list.items.length === 0 && <Empty title="보여 줄 사용자가 없어요." hint="검색어를 바꿔 보세요." />}

      {!list.loading && list.items.length > 0 && (
        <ul className="flex flex-col gap-2">
          {list.items.map((user) => {
            const isMe = user.id === adminId;
            return (
              <li key={user.id} className={`${card} flex flex-col gap-2 p-3 sm:flex-row sm:items-center sm:justify-between`}>
                <div className="min-w-0">
                  <p className="truncate font-semibold">
                    {user.email ?? "(이메일 없음)"} {user.suspended && <span className="ml-1 rounded-pill bg-sand px-2 py-0.5 text-xs">정지됨</span>}
                    {isMe && <span className="ml-1 text-xs text-muted">(나)</span>}
                  </p>
                  <p className="text-sm text-muted">
                    가입 {user.created_at ? user.created_at.slice(0, 10) : "-"} · 찜 {user.favorite_count}개
                  </p>
                </div>
                <button
                  type="button"
                  className={btnOutline}
                  disabled={isMe}
                  title={isMe ? "자기 자신은 정지할 수 없어요" : undefined}
                  onClick={() => toggle(user)}
                >
                  {user.suspended ? "정지 풀기" : "이용 정지"}
                </button>
              </li>
            );
          })}
        </ul>
      )}

      {!list.loading && list.hasMore && (
        <div className="flex justify-center">
          <button type="button" className={btnOutline} onClick={list.loadMore} disabled={list.loadingMore}>
            {list.loadingMore ? "불러오는 중..." : "더 보기"}
          </button>
        </div>
      )}
    </section>
  );
}
