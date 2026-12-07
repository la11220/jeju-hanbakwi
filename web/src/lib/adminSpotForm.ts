// 이 파일이 하는 일: 관리자 여행지 폼의 입력 확인 · 보낼 모양 만들기. 화면 없이 테스트합니다.
// 서버(services/admin_spots.py)도 같은 규칙을 다시 확인합니다. 여기서는 사용자가 바로 알 수 있게 문장을 먼저 보여 줍니다.
import type { AdminSpot, SpotInput } from "@/lib/types";

export const JEJU_LAT: [number, number] = [33.1, 33.6];
export const JEJU_LNG: [number, number] = [126.1, 127.0];
export const MAX_THEMES = 5;

export type SpotFormValues = {
  title: string;
  category: string;
  area: string;
  themes: string[];
  indoor: boolean;
  address: string;
  one_liner: string;
  overview: string;
  lat: string; // 입력칸은 글자로 받습니다
  lng: string;
  image_url: string;
  image_credit: string;
  image_source_url: string;
};

export type SpotFormErrors = Partial<Record<keyof SpotFormValues, string>>;

export const emptySpotForm: SpotFormValues = {
  title: "", category: "", area: "", themes: [], indoor: false, address: "", one_liner: "",
  overview: "", lat: "", lng: "", image_url: "", image_credit: "", image_source_url: "",
};

/** 입력 글자 → 숫자. 비어 있거나 숫자가 아니면 null. */
function num(text: string): number | null {
  const t = text.trim();
  if (t === "") return null;
  const n = Number(t);
  return Number.isFinite(n) ? n : null;
}

export function validateSpotForm(v: SpotFormValues): SpotFormErrors {
  const errors: SpotFormErrors = {};
  const title = v.title.trim();
  if (!title) errors.title = "제목을 적어 주세요.";
  else if (title.length > 60) errors.title = "제목은 60자 이하로 적어 주세요.";
  if (!v.category) errors.category = "분류를 골라 주세요.";
  if (!v.area) errors.area = "지역을 골라 주세요.";
  if (v.themes.length > MAX_THEMES) errors.themes = `테마는 ${MAX_THEMES}개까지 고를 수 있어요.`;

  const hasLat = v.lat.trim() !== "";
  const hasLng = v.lng.trim() !== "";
  if (hasLat !== hasLng) {
    errors.lat = "위도와 경도는 둘 다 넣거나 둘 다 비워 주세요.";
  } else if (hasLat) {
    const lat = num(v.lat), lng = num(v.lng);
    if (lat === null || lng === null) errors.lat = "위도·경도는 숫자로 적어 주세요.";
    else if (lat < JEJU_LAT[0] || lat > JEJU_LAT[1] || lng < JEJU_LNG[0] || lng > JEJU_LNG[1]) {
      errors.lat = "제주 바깥의 좌표예요. 제주도 안의 위치를 넣어 주세요.";
    }
  }

  for (const key of ["image_url", "image_source_url"] as const) {
    const value = v[key].trim();
    if (value && !value.startsWith("https://")) errors[key] = "주소는 https:// 로 시작해야 합니다.";
  }
  return errors;
}

/** 폼 → 서버로 보낼 모양. original 이 있으면(수정) 바뀐 칸만 보냅니다. */
export function toSpotInput(v: SpotFormValues, original?: AdminSpot): SpotInput {
  const full: SpotInput = {
    title: v.title.trim(),
    category: v.category,
    area: v.area,
    theme_tags: v.themes,
    indoor: v.indoor,
    address: v.address.trim(),
    one_liner: v.one_liner.trim(),
    overview: v.overview.trim(),
    lat: num(v.lat),
    lng: num(v.lng),
    image_url: v.image_url.trim() || null,
    image_credit: v.image_credit.trim() || null,
    image_source_url: v.image_source_url.trim() || null,
  };
  if (!original) return full;

  const before: Record<string, unknown> = { ...original };
  const changed: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(full)) {
    if (JSON.stringify(value) !== JSON.stringify(before[key] ?? (typeof value === "string" ? "" : null))) {
      changed[key] = value;
    }
  }
  return changed as SpotInput;
}

/** 관리자 여행지 한 줄을 폼 값으로 바꿉니다 (수정 화면을 채울 때). */
export function formFromSpot(s: AdminSpot): SpotFormValues {
  return {
    title: s.title,
    category: s.category,
    area: s.area,
    themes: s.theme_tags ?? [],
    indoor: s.indoor,
    address: s.address ?? "",
    one_liner: s.one_liner ?? "",
    overview: s.overview ?? "",
    lat: s.lat === null ? "" : String(s.lat),
    lng: s.lng === null ? "" : String(s.lng),
    image_url: s.image_url ?? "",
    image_credit: s.image_credit ?? "",
    image_source_url: s.image_source_url ?? "",
  };
}
