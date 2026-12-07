"use client";
// 관리자 여행지 탭: 검색 · 보이는 곳/숨긴 곳 거르기 · 더 보기 · 추가 · 수정 · 숨기기 (지우기는 없음).
import { useState } from "react";
import { ApiError, updateAdminSpot } from "@/lib/api";
import { useAdminSpots } from "@/hooks/useAdmin";
import { btnOutline, btnPrimary, card, chip, inputClass } from "@/components/ui";
import { Empty, Loading } from "@/components/States";
import { SpotForm } from "@/components/admin/SpotForm";
import { SpotAssistant } from "@/components/admin/SpotAssistant";
import type { AdminSpot } from "@/lib/types";

type Filter = "all" | "shown" | "hidden";
const FILTERS: { key: Filter; label: string; hidden: boolean | undefined }[] = [
  { key: "all", label: "전체", hidden: undefined },
  { key: "shown", label: "보이는 곳", hidden: false },
  { key: "hidden", label: "숨긴 곳", hidden: true },
];

export function SpotAdmin() {
  const [typed, setTyped] = useState("");
  const [q, setQ] = useState("");
  const [filter, setFilter] = useState<Filter>("all");
  const [editing, setEditing] = useState<AdminSpot | "new" | null>(null);
  const [rowError, setRowError] = useState<string | null>(null);
  const hiddenFilter = FILTERS.find((f) => f.key === filter)?.hidden;
  const list = useAdminSpots(q, hiddenFilter);

  const toggleHidden = async (spot: AdminSpot) => {
    setRowError(null);
    try {
      const saved = await updateAdminSpot(spot.id, { hidden: !spot.hidden });
      // 지금 거르기(보이는 곳/숨긴 곳)에 더 안 맞으면 목록에서 바로 뺍니다.
      const stays = hiddenFilter === undefined || hiddenFilter === saved.hidden;
      list.setItems((prev) => (stays ? prev.map((s) => (s.id === saved.id ? saved : s)) : prev.filter((s) => s.id !== saved.id)));
    } catch (e) {
      setRowError(e instanceof ApiError ? e.message : "바꾸지 못했어요.");
    }
  };

  // 추가·수정 뒤에는 목록을 다시 받아, 거르기와 순서를 서버 기준에 맞춥니다.
  const onSaved = () => {
    setEditing(null);
    list.reload();
  };

  return (
    <section className="flex flex-col gap-4">
      <SpotAssistant onApplied={list.reload} />

      <div className="flex flex-wrap items-center gap-2">
        <form className="flex flex-1 gap-2" onSubmit={(e) => { e.preventDefault(); setQ(typed.trim()); }}>
          <input className={inputClass} value={typed} maxLength={50} onChange={(e) => setTyped(e.target.value)} placeholder="이름이나 소개로 찾기" aria-label="여행지 검색" />
          <button type="submit" className={btnOutline}>찾기</button>
        </form>
        <button type="button" className={btnPrimary} onClick={() => setEditing("new")}>새 여행지</button>
      </div>

      <div className="flex flex-wrap gap-2" role="group" aria-label="보기 거르기">
        {FILTERS.map((f) => (
          <button key={f.key} type="button" aria-pressed={filter === f.key} className={chip(filter === f.key)} onClick={() => setFilter(f.key)}>
            {f.label}
          </button>
        ))}
      </div>

      {editing === "new" && <SpotForm onDone={onSaved} onCancel={() => setEditing(null)} />}
      {editing && editing !== "new" && <SpotForm original={editing} onDone={onSaved} onCancel={() => setEditing(null)} />}

      {rowError && <p role="alert" className="text-sm text-red-600">{rowError}</p>}

      {list.loading && <Loading />}
      {!list.loading && list.error && (
        <div role="alert" className="flex flex-col items-center gap-2 py-10 text-center">
          <p>{list.error}</p>
          <button type="button" className={btnOutline} onClick={list.reload}>다시 시도</button>
        </div>
      )}
      {!list.loading && !list.error && list.items.length === 0 && <Empty title="보여 줄 여행지가 없어요." hint="검색어나 거르기를 바꿔 보세요." />}

      {!list.loading && list.items.length > 0 && (
        <ul className="flex flex-col gap-2">
          {list.items.map((spot) => (
            <li key={spot.id} className={`${card} flex flex-col gap-2 p-3 sm:flex-row sm:items-center sm:justify-between`}>
              <div className="min-w-0">
                <p className="truncate font-semibold">
                  {spot.title} {spot.hidden && <span className="ml-1 rounded-pill bg-sand px-2 py-0.5 text-xs">숨김</span>}
                </p>
                <p className="truncate text-sm text-muted">{spot.area} · {spot.category}</p>
              </div>
              <div className="flex gap-2">
                <button type="button" className={btnOutline} onClick={() => setEditing(spot)}>수정</button>
                <button type="button" className={btnOutline} onClick={() => toggleHidden(spot)}>{spot.hidden ? "다시 보이기" : "숨기기"}</button>
              </div>
            </li>
          ))}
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
