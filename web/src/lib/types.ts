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
  // 강아지 동반 · 무장애관광지 (docs/api.md). 004 이전 DB 에는 칸이 없을 수 있습니다.
  pet_ok?: boolean;
  pet_note?: string | null;
  pet_source?: string | null;
  barrier_free?: boolean;
  barrier_free_note?: string | null;
  barrier_free_source?: string | null;
  // 꼭 알아야 할 출입 안내 (docs/api.md). 005 이전 DB 에는 칸이 없을 수 있습니다.
  entry_notice?: string | null;
  entry_notice_source?: string | null;
};

// GET /spots 의 응답 (docs/api.md)
export type SpotList = {
  items: (Spot & { like_count?: number })[]; // like_count: 하트 수 (목록에서만)
  next_cursor: number | null;
};

/** 챗봇 대화 한 줄. docs/api.md 의 POST /chat 의 history 와 같은 모양 */
export type ChatTurn = { role: "user" | "model"; text: string };

/** POST /chat 응답 */
export type ChatReply = {
  answer: string;
  spots: Spot[];
  free_left: number | null; // 남은 무료 횟수. 본인 키로 쓴 요청이면 null
  own_key: boolean;
};

/** GET /chat/usage 응답 */
export type ChatUsage = { free_limit: number; free_used: number; free_left: number };

/** GET /weather 의 하루치 (docs/api.md). wind·gust 는 m/s, 없으면 null */
export type WeatherDay = {
  date: string; // "2026-12-04"
  label: string;
  icon: "sun" | "cloud" | "rain" | "snow" | "fog";
  temp_min: number;
  temp_max: number;
  rain_prob: number | null;
  wind_max: number | null;
  gust_max: number | null;
};

/** 강풍 참고 표시 한 건. 공식 특보가 아니라 예보 값으로 계산한 것 */
export type WeatherAdvisory = {
  area: string;
  date: string;
  kind: "wind";
  level: "caution" | "warning";
  text: string;
};

/** 기상청이 발표한 제주 관련 특보 한 건 (docs/api.md). text 는 화면에 그대로 보이는 한 줄 */
export type KmaAlert = {
  kind: string; // "강풍" · "풍랑" ...
  level: string; // "주의보" · "경보" · "예비"
  area: string;
  issued_at: string;
  effective_at: string;
  release_note: string | null;
  text: string;
};

/** GET /weather 응답 (docs/api.md) */
export type Weather = {
  rainy_today: boolean;
  message: string;
  advisories: WeatherAdvisory[];
  kma_alerts: KmaAlert[];
  kma_ok: boolean; // false 면 특보를 읽지 못한 것 ("없음"과 다름)
  areas: { area: string; days: WeatherDay[] }[];
};

/** 촬영지 후기 한 건 (docs/api.md 의 후기). mine 은 지금 요청한 사람이 쓴 글인지 */
export type Review = {
  id: number;
  spot_id: number;
  body: string;
  image_urls: string[];
  video_url: string | null;
  created_at: string;
  mine: boolean;
};

// ---------- 관리자 (docs/api.md 의 관리자 주소) ----------

/** 관리자 목록의 여행지: 숨긴 곳도 옵니다. 좌표는 비어 있을 수 있습니다. */
export type AdminSpot = Omit<Spot, "lat" | "lng"> & { lat: number | null; lng: number | null; hidden: boolean };
export type AdminSpotPage = { items: AdminSpot[]; next_cursor: number | null };

/** 관리자 AI 도우미가 제안한 한 줄. ok=false 면 저장할 수 없고 note 에 이유가 있습니다. */
export type AssistantAction = {
  op: "create" | "update" | "hide" | "show" | string;
  spot_id: number | null;
  title: string | null;
  values: Record<string, unknown>;
  ok: boolean;
  note: string;
};
export type AssistantOut = { reply: string; actions: AssistantAction[] };

/** 추가·수정에 보내는 칸. 수정은 보낸 칸만 고칩니다. */
export type SpotInput = Partial<{
  title: string;
  category: string;
  area: string;
  address: string;
  one_liner: string;
  overview: string;
  theme_tags: string[];
  indoor: boolean;
  lat: number | null;
  lng: number | null;
  image_url: string | null;
  image_credit: string | null;
  image_source_url: string | null;
  hidden: boolean;
}>;

export type AdminUser = {
  id: string;
  email: string | null;
  suspended: boolean;
  created_at: string | null;
  favorite_count: number;
};
export type AdminUserPage = { items: AdminUser[]; next_cursor: number | null };

/** GET /meta 의 선택지 (서버 constants.py 와 같음) */
export type ServerMeta = { themes: string[]; areas: string[]; categories: string[] };
