// docs/api.md 의 "자료 모양"을 그대로 옮긴 타입입니다. (임시 데이터 sample-spots.json 도 이 모양입니다)

export type Spot = {
  id: number;
  title: string;
  category: string;
  area: string;
  address: string;
  lat: number;
  lng: number;
  image_url: string | null; // 사진이 없으면 null → 대체 그림
  image_credit: string | null; // 사진 저작자·라이선스. 있으면 상세에서 반드시 표시
  image_source_url: string | null; // 사진 원본 설명 쪽 주소
  overview: string;
  one_liner: string;
  theme_tags: string[];
  indoor: boolean;
  // 방문 정보 (docs/api.md). 003 이전 DB 에는 칸이 없을 수 있어 모두 선택 칸입니다.
  road_address?: string | null;
  hours?: string | null;
  closed_days?: string | null;
  fee?: string | null;
  parking?: string | null;
  visit_note?: string | null;
  visit_status?: "checked" | "needs_check" | null;
  visit_checked_on?: string | null; // "2026-12-01"
  visit_sources?: string[];
};

// GET /spots 의 응답 (docs/api.md)
export type SpotList = {
  items: Spot[];
  total: number;
  page: number;
  size: number;
};
