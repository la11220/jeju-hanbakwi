"use client";
// 관리자 AI 도우미: 말로 시키면 AI 가 바꿀 목록을 보여 주고, 관리자가 고른 것만 기존 주소로 저장합니다.
import { useState } from "react";
import { ApiError, askAdminAssistant, createAdminSpot, updateAdminSpot } from "@/lib/api";
import { defaultPicks, describeValues, opLabel, toSaveRequest } from "@/lib/adminAssistant";
import { btnOutline, btnPrimary, card, inputClass } from "@/components/ui";
import type { AssistantOut } from "@/lib/types";

type Props = { onApplied: () => void };

export function SpotAssistant({ onApplied }: Props) {
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  const [result, setResult] = useState<AssistantOut | null>(null);
  const [picked, setPicked] = useState<number[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  const ask = async () => {
    const text = message.trim();
    if (!text || busy) return;
    setBusy(true);
    setError(null);
    setNotice(null);
    setResult(null);
    try {
      const out = await askAdminAssistant(text);
      setResult(out);
      setPicked(defaultPicks(out.actions));
    } catch (e) {
      setError(e instanceof ApiError ? e.message : "AI 에게 묻지 못했어요.");
    } finally {
      setBusy(false);
    }
  };

  const toggle = (index: number) =>
    setPicked((prev) => (prev.includes(index) ? prev.filter((i) => i !== index) : [...prev, index]));

  // 고른 줄만 저장합니다. 하나가 실패해도 나머지는 계속하고, 실패한 이유를 모아 보여 줍니다.
  const apply = async () => {
    if (!result || busy || picked.length === 0) return;
    setBusy(true);
    setError(null);
    let saved = 0;
    const failed: string[] = [];
    for (const index of [...picked].sort((a, b) => a - b)) {
      const action = result.actions[index];
      const req = toSaveRequest(action);
      if (!req) continue;
      try {
        if (req.kind === "create") await createAdminSpot(req.input);
        else await updateAdminSpot(req.id, req.input);
        saved += 1;
      } catch (e) {
        failed.push(`${action.title ?? "여행지"}: ${e instanceof ApiError ? e.message : "저장하지 못했어요."}`);
      }
    }
    setBusy(false);
    setResult(null);
    setPicked([]);
    setNotice(`${saved}개 저장했어요.`);
    if (failed.length > 0) setError(failed.join("\n"));
    onApplied();
  };

  return (
    <section className={`${card} flex flex-col gap-3 p-4`} aria-label="AI 에게 시키기">
      <h2 className="font-semibold">AI 에게 시키기</h2>
      <p className="text-sm text-muted">예: &quot;함덕해수욕장을 바다 분류로 추가하고 한 줄 소개를 써 줘&quot; · &quot;이름이 같은 곳을 찾아 숨겨 줘&quot;</p>
      <textarea
        className={inputClass}
        rows={3}
        maxLength={500}
        value={message}
        onChange={(e) => setMessage(e.target.value)}
        placeholder="AI 에게 바라는 것을 적어 주세요"
        aria-label="AI 에게 시킬 내용"
      />
      <div className="flex justify-end">
        <button type="button" className={btnPrimary} onClick={ask} disabled={busy || !message.trim()}>
          {busy && !result ? "AI 가 생각하는 중..." : "AI 에게 시키기"}
        </button>
      </div>

      {error && <p role="alert" className="whitespace-pre-line text-sm text-red-600">{error}</p>}
      {notice && !result && <p className="text-sm">{notice}</p>}

      {result && (
        <div className="flex flex-col gap-3">
          <p className="text-sm">{result.reply}</p>
          {result.actions.length === 0 ? (
            <p className="text-sm text-muted">저장할 변경이 없어요.</p>
          ) : (
            <ul className="flex flex-col gap-2">
              {result.actions.map((action, index) => (
                <li key={index} className="flex items-start gap-2 text-sm">
                  <input
                    type="checkbox"
                    className="mt-1"
                    disabled={!action.ok || busy}
                    checked={picked.includes(index)}
                    onChange={() => toggle(index)}
                    aria-label={`${opLabel(action.op)} ${action.title ?? ""}`}
                  />
                  <div className="min-w-0">
                    <p className="font-semibold">
                      {opLabel(action.op)} · {action.title ?? "(제목 없음)"}
                    </p>
                    {action.ok ? (
                      <p className="text-muted">{describeValues(action.values)}</p>
                    ) : (
                      <p className="text-red-600">저장할 수 없어요: {action.note}</p>
                    )}
                  </div>
                </li>
              ))}
            </ul>
          )}
          <div className="flex justify-end gap-2">
            <button type="button" className={btnOutline} onClick={() => setResult(null)} disabled={busy}>취소</button>
            <button type="button" className={btnPrimary} onClick={apply} disabled={busy || picked.length === 0}>
              {busy ? "저장하는 중..." : `고른 ${picked.length}개 저장`}
            </button>
          </div>
        </div>
      )}
    </section>
  );
}
