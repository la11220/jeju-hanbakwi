"use client";
// 관리자 여행지 추가·수정 폼. 입력 확인은 lib/adminSpotForm.ts, 저장은 lib/api.ts 가 맡습니다.
import { useEffect, useState } from "react";
import { ApiError, createAdminSpot, fetchMeta, updateAdminSpot } from "@/lib/api";
import { emptySpotForm, formFromSpot, MAX_THEMES, toSpotInput, validateSpotForm, type SpotFormErrors, type SpotFormValues } from "@/lib/adminSpotForm";
import { btnOutline, btnPrimary, chip, inputClass } from "@/components/ui";
import { Loading } from "@/components/States";
import type { AdminSpot, ServerMeta } from "@/lib/types";

type Props = {
  original?: AdminSpot; // 있으면 수정, 없으면 추가
  onDone: (spot: AdminSpot) => void;
  onCancel: () => void;
};

export function SpotForm({ original, onDone, onCancel }: Props) {
  const [values, setValues] = useState<SpotFormValues>(original ? formFromSpot(original) : emptySpotForm);
  const [errors, setErrors] = useState<SpotFormErrors>({});
  const [meta, setMeta] = useState<ServerMeta | null>(null);
  const [metaError, setMetaError] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<string | null>(null);

  const onMetaError = (e: unknown) => setMetaError(e instanceof ApiError ? e.message : "선택지를 불러오지 못했어요.");
  // 처음 한 번: 바깥 서버의 응답을 받아 상태에 넣습니다. (언마운트되면 결과를 버립니다)
  useEffect(() => {
    let alive = true;
    fetchMeta()
      .then((m) => alive && setMeta(m))
      .catch((e) => alive && onMetaError(e));
    return () => {
      alive = false;
    };
  }, []);
  const retryMeta = () => {
    setMetaError(null);
    fetchMeta().then(setMeta).catch(onMetaError);
  };

  const set = <K extends keyof SpotFormValues>(key: K, value: SpotFormValues[K]) =>
    setValues((prev) => ({ ...prev, [key]: value }));

  const toggleTheme = (theme: string) => {
    const has = values.themes.includes(theme);
    if (!has && values.themes.length >= MAX_THEMES) return;
    set("themes", has ? values.themes.filter((t) => t !== theme) : [...values.themes, theme]);
  };

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    const found = validateSpotForm(values);
    setErrors(found);
    setMessage(null);
    if (Object.keys(found).length > 0) return;
    const input = toSpotInput(values, original);
    if (original && Object.keys(input).length === 0) return onCancel(); // 바뀐 칸이 없음
    setSaving(true);
    try {
      const saved = original ? await updateAdminSpot(original.id, input) : await createAdminSpot(input);
      onDone(saved);
    } catch (error) {
      setMessage(error instanceof ApiError ? error.message : "저장하지 못했어요.");
    } finally {
      setSaving(false);
    }
  };

  const field = (key: keyof SpotFormValues, label: string, input: React.ReactNode) => (
    <label className="flex flex-col gap-1 text-sm">
      <span className="font-semibold">{label}</span>
      {input}
      {errors[key] && <span role="alert" className="text-xs text-red-600">{errors[key]}</span>}
    </label>
  );

  return (
    <form onSubmit={submit} className="card flex flex-col gap-4 p-4" aria-label={original ? "여행지 수정" : "여행지 추가"}>
      <h2 className="font-bold">{original ? `수정: ${original.title}` : "새 여행지"}</h2>

      {metaError && (
        <div role="alert" className="text-sm text-red-600">
          {metaError} <button type="button" className="underline" onClick={retryMeta}>다시 시도</button>
        </div>
      )}
      {!meta && !metaError && <Loading text="선택지를 불러오는 중이에요..." />}

      {meta && (
        <>
          {field("title", "제목 (필수, 60자 이하)", <input className={inputClass} value={values.title} maxLength={60} onChange={(e) => set("title", e.target.value)} />)}
          <div className="grid gap-4 md:grid-cols-2">
            {field("category", "분류 (필수)", (
              <select className={inputClass} value={values.category} onChange={(e) => set("category", e.target.value)}>
                <option value="">고르세요</option>
                {meta.categories.map((c) => <option key={c} value={c}>{c}</option>)}
              </select>
            ))}
            {field("area", "지역 (필수)", (
              <select className={inputClass} value={values.area} onChange={(e) => set("area", e.target.value)}>
                <option value="">고르세요</option>
                {meta.areas.map((a) => <option key={a} value={a}>{a}</option>)}
              </select>
            ))}
          </div>

          <fieldset className="flex flex-col gap-2 text-sm">
            <legend className="font-semibold">테마 (최대 {MAX_THEMES}개) — 지금 {values.themes.length}개</legend>
            <div className="flex flex-wrap gap-2">
              {meta.themes.map((t) => (
                <button key={t} type="button" aria-pressed={values.themes.includes(t)} onClick={() => toggleTheme(t)} className={chip(values.themes.includes(t))}>
                  {t}
                </button>
              ))}
            </div>
            {errors.themes && <span role="alert" className="text-xs text-red-600">{errors.themes}</span>}
          </fieldset>

          <label className="flex items-center gap-2 text-sm">
            <input type="checkbox" checked={values.indoor} onChange={(e) => set("indoor", e.target.checked)} /> 실내
          </label>

          {field("one_liner", "한 줄 소개", <input className={inputClass} value={values.one_liner} maxLength={200} onChange={(e) => set("one_liner", e.target.value)} />)}
          {field("address", "주소", <input className={inputClass} value={values.address} maxLength={200} onChange={(e) => set("address", e.target.value)} />)}
          {field("overview", "소개 글", <textarea className={inputClass} rows={3} value={values.overview} maxLength={3000} onChange={(e) => set("overview", e.target.value)} />)}

          <div className="grid gap-4 md:grid-cols-2">
            {field("lat", "위도 (제주 안, 경도와 함께)", <input inputMode="decimal" className={inputClass} value={values.lat} onChange={(e) => set("lat", e.target.value)} placeholder="예: 33.5" />)}
            {field("lng", "경도", <input inputMode="decimal" className={inputClass} value={values.lng} onChange={(e) => set("lng", e.target.value)} placeholder="예: 126.7" />)}
          </div>

          {field("image_url", "사진 주소 (https://)", <input className={inputClass} value={values.image_url} onChange={(e) => set("image_url", e.target.value)} />)}
          {field("image_credit", "사진 출처 (저작자 · 라이선스)", <input className={inputClass} value={values.image_credit} maxLength={200} onChange={(e) => set("image_credit", e.target.value)} />)}
          {field("image_source_url", "사진 원본 주소 (https://)", <input className={inputClass} value={values.image_source_url} onChange={(e) => set("image_source_url", e.target.value)} />)}
        </>
      )}

      {message && <p role="alert" className="text-sm text-red-600">{message}</p>}
      <div className="flex flex-wrap gap-2">
        <button type="submit" className={btnPrimary} disabled={!meta || saving}>{saving ? "저장하는 중..." : "저장"}</button>
        <button type="button" className={btnOutline} onClick={onCancel}>취소</button>
      </div>
    </form>
  );
}
