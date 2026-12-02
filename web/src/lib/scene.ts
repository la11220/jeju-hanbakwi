// 서버의 Spot 을 시안(public/scene-jeju.html)이 쓰는 촬영지 모양으로 바꾸는 순수 함수.
// 칸의 뜻은 docs/api.md 의 Spot 설명(이 저장소의 주제)을 따릅니다.
import type { Spot } from "./types";

// 시안 안의 작품·지역 열쇠. 서버 값(이름) → 시안 열쇠
// 넷플릭스 작품뿐 아니라 다른 OTT 에서 볼 수 있는 작품도 여기에 더합니다(시안 WORKS 와 같은 열쇠).
const WORK_KEYS: Record<string, string> = {
  "폭싹 속았수다": "폭싹",
  "우리들의 블루스": "블루스",
  "웰컴투 삼달리": "삼달리",
  "낙원의 밤": "낙원",
  "킹덤: 아신전": "아신전",
  수리남: "수리남",
  "이상한 변호사 우영우": "우영우",
  올인: "올인",
  환혼: "환혼",
  "효리네 민박": "효리",
};
const AREA_KEYS: Record<string, string> = {
  "제주시 서쪽": "jeju-west",
  "제주시 동쪽": "jeju-east",
  "서귀포시 서쪽": "seogwipo-west",
  "서귀포시 동쪽": "seogwipo-east",
};
// 시안의 풍경 탭. 여기에 없는 분류('마을')는 풍경 없음(null)으로 둡니다.
const SCENERIES = ["바다", "산", "들"];
const TIP_MARK = " 사진 팁: ";

export type ScenePhoto = { url: string; credit: string; source: string | null };

// 방문 정보. status 가 null 이면 아직 살펴보지 않은 곳 → 화면은 "예시 · 확인 전"
export type SceneVisit = {
  address: string | null;
  hours: string | null;
  closed: string | null;
  fee: string | null;
  parking: string | null;
  note: string | null;
  status: "checked" | "needs_check" | null;
  checkedOn: string | null;
  sources: string[];
};

export type SceneSpot = {
  id: number; // 서버(DB)의 관광지 번호. 하트를 서버 찜에 저장할 때 씁니다.
  name: string;
  work: string;
  ep: string | null; // 회차를 모르면 null → 화면은 '회차 확인 중'
  scenery: string | null;
  area: string;
  town: string;
  scene: string;
  tip: string;
  lat: number | null;
  lng: number | null;
  photo: ScenePhoto | null;
  visit: SceneVisit;
};

/** 시안이 알 수 없는 작품·지역이면 null (화면이 깨지지 않게 버립니다). */
export function toSceneSpot(spot: Spot): SceneSpot | null {
  const work = spot.theme_tags.map((t) => WORK_KEYS[t]).find(Boolean);
  const area = AREA_KEYS[spot.area];
  if (!work || !area) return null;

  // one_liner 는 "《작품》 8화 촬영지" 모양입니다.
  const ep = spot.one_liner.match(/》\s*(.+?)\s*촬영지$/)?.[1] ?? null;
  // overview 는 "장면 설명 사진 팁: 찍는 요령" 모양입니다. 팁이 없으면 전부 장면 설명입니다.
  const cut = spot.overview.indexOf(TIP_MARK);

  return {
    id: spot.id,
    name: spot.title,
    work,
    ep: ep === "회차 확인 중" ? null : ep,
    scenery: SCENERIES.includes(spot.category) ? spot.category : null,
    area,
    town: spot.address.replace(/^제주특별자치도\s*/, ""),
    scene: cut < 0 ? spot.overview : spot.overview.slice(0, cut),
    tip: cut < 0 ? "" : spot.overview.slice(cut + TIP_MARK.length),
    lat: spot.lat ?? null,
    lng: spot.lng ?? null,
    photo: spot.image_url
      ? { url: spot.image_url, credit: spot.image_credit ?? "", source: spot.image_source_url }
      : null,
    visit: {
      address: spot.road_address ?? null,
      hours: spot.hours ?? null,
      closed: spot.closed_days ?? null,
      fee: spot.fee ?? null,
      parking: spot.parking ?? null,
      note: spot.visit_note ?? null,
      status: spot.visit_status ?? null,
      checkedOn: spot.visit_checked_on ?? null,
      // 화면에서 링크로 쓰므로 http(s) 주소만 넘깁니다.
      sources: (spot.visit_sources ?? []).filter((u) => /^https?:\/\//.test(u)),
    },
  };
}

export function toSceneSpots(spots: Spot[]): SceneSpot[] {
  return spots.map(toSceneSpot).filter((s): s is SceneSpot => s !== null);
}
