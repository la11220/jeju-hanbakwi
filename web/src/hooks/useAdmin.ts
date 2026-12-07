"use client";
// 관리자 화면의 상태·불러오기. 화면(page, components/admin)은 여기 훅과 lib/api.ts 만 씁니다.
import { useCallback, useEffect, useRef, useState } from "react";
import { ApiError, fetchAdminMe, fetchAdminSpots, fetchAdminUsers } from "@/lib/api";
import type { AdminSpot, AdminUser } from "@/lib/types";

export type SessionState =
  | { state: "loading" }
  | { state: "anon" }                       // 구글 로그인 안 됨 (401)
  | { state: "forbidden" }                  // 로그인은 했지만 관리자가 아님 (403)
  | { state: "error"; message: string }
  | { state: "ok"; id: string; email: string | null };

/** 지금 이 브라우저가 관리자인지 확인합니다. */
export function useAdminSession() {
  const [session, setSession] = useState<SessionState>({ state: "loading" });
  const check = useCallback(async () => {
    setSession({ state: "loading" });
    try {
      const me = await fetchAdminMe();
      setSession({ state: "ok", id: me.id, email: me.email });
    } catch (error) {
      if (error instanceof ApiError && error.status === 401) setSession({ state: "anon" });
      else if (error instanceof ApiError && error.status === 403) setSession({ state: "forbidden" });
      else setSession({ state: "error", message: error instanceof ApiError ? error.message : "확인하지 못했어요." });
    }
  }, []);
  useEffect(() => {
    // 처음 한 번 확인합니다 (외부 서버 응답을 기다리는 것이므로 여기서 상태를 바꿔도 됩니다)
    // eslint-disable-next-line react-hooks/set-state-in-effect
    void check();
  }, [check]);
  return { session, recheck: check };
}

type Page<T> = { items: T[]; next_cursor: number | null };

/**
 * 커서(다음 묶음 번호) 방식 목록. key 가 바뀌면(검색어·필터) 처음부터 다시 받습니다.
 * 늦게 도착한 옛 응답은 버립니다.
 */
function useCursorList<T extends { id: number | string }>(
  key: string,
  fetchPage: (cursor: number | null) => Promise<Page<T>>,
) {
  const [items, setItems] = useState<T[]>([]);
  const [next, setNext] = useState<number | null>(null);
  const [loading, setLoading] = useState(true);
  const [loadingMore, setLoadingMore] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const run = useRef(0);

  const load = useCallback(
    async (cursor: number | null) => {
      const id = ++run.current;
      if (cursor === null) setLoading(true);
      else setLoadingMore(true);
      setError(null);
      try {
        const page = await fetchPage(cursor);
        if (id !== run.current) return;
        setItems((prev) => (cursor === null ? page.items : [...prev, ...page.items]));
        setNext(page.next_cursor);
      } catch (e) {
        if (id !== run.current) return;
        setError(e instanceof ApiError ? e.message : "목록을 불러오지 못했어요.");
      } finally {
        if (id === run.current) {
          setLoading(false);
          setLoadingMore(false);
        }
      }
    },
    [fetchPage],
  );

  useEffect(() => {
    // 검색어·필터가 바뀌면 처음부터 다시 받습니다.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    void load(null);
  }, [key, load]);

  return {
    items,
    setItems,
    hasMore: next !== null,
    loading,
    loadingMore,
    error,
    reload: () => load(null),
    loadMore: () => (next !== null ? load(next) : undefined),
  };
}

export function useAdminSpots(q: string, hidden: boolean | undefined) {
  const fetchPage = useCallback(
    (cursor: number | null) => fetchAdminSpots({ q, hidden, cursor }) as Promise<Page<AdminSpot>>,
    [q, hidden],
  );
  return useCursorList<AdminSpot>(`spots|${q}|${String(hidden)}`, fetchPage);
}

export function useAdminUsers(q: string) {
  const fetchPage = useCallback(
    (cursor: number | null) => fetchAdminUsers({ q, cursor }) as Promise<Page<AdminUser>>,
    [q],
  );
  return useCursorList<AdminUser>(`users|${q}`, fetchPage);
}
