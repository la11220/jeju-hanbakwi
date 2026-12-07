import { describe, expect, it } from "vitest";
import { toSceneSpot, toSceneSpots } from "./scene";
import type { Spot } from "./types";

const base: Spot = {
  id: 14,
  title: "성산일출봉",
  category: "산",
  area: "서귀포시 동쪽",
  address: "제주특별자치도 성산읍 성산리",
  lat: 33.4581,
  lng: 126.9426,
  image_url: "https://example.org/a.jpg",
  image_credit: "Bernard Gagnon · CC0",
  image_source_url: "https://example.org/File:a.jpg",
  overview: "애순과 관식의 장면. 사진 팁: 광치기해변에서 찍으세요.",
  one_liner: "《폭싹 속았수다》 2화 촬영지",
  theme_tags: ["폭싹 속았수다", "산"],
  indoor: false,
};

describe("toSceneSpot", () => {
  it("서버 칸을 시안 모양으로 나눕니다", () => {
    expect(toSceneSpot(base)).toEqual({
      id: 14,
      likes: 0,
      name: "성산일출봉",
      work: "폭싹",
      ep: "2화",
      scenery: "산",
      area: "seogwipo-east",
      town: "성산읍 성산리",
      scene: "애순과 관식의 장면.",
      tip: "광치기해변에서 찍으세요.",
      lat: 33.4581,
      lng: 126.9426,
      photo: { url: "https://example.org/a.jpg", credit: "Bernard Gagnon · CC0", source: "https://example.org/File:a.jpg" },
      visit: { address: null, hours: null, closed: null, fee: null, parking: null, note: null, status: null, checkedOn: null, sources: [] },
      pet: null,
      able: null,
      notice: null,
    });
  });

  it("회차를 모르면 null, 사진이 없으면 null", () => {
    const s = toSceneSpot({ ...base, one_liner: "《폭싹 속았수다》 회차 확인 중 촬영지", image_url: null });
    expect(s?.ep).toBeNull();
    expect(s?.photo).toBeNull();
  });

  it("풍경: 오름·기타는 그대로, 예전 '마을'과 모르는 분류는 '기타' 탭으로", () => {
    expect(toSceneSpot({ ...base, category: "오름" })?.scenery).toBe("오름");
    expect(toSceneSpot({ ...base, category: "기타" })?.scenery).toBe("기타");
    expect(toSceneSpot({ ...base, category: "마을" })?.scenery).toBe("기타");
    expect(toSceneSpot({ ...base, category: "관광지" })?.scenery).toBe("기타");
  });

  it("강아지 동반·무장애는 true 일 때만 표시하고, 출처는 http 주소만 남깁니다", () => {
    const s = toSceneSpot({
      ...base,
      pet_ok: true,
      pet_note: "목줄 2m 이하",
      pet_source: "https://example.org/pet",
      barrier_free: true,
      barrier_free_note: null,
      barrier_free_source: "javascript:alert(1)",
    });
    expect(s?.pet).toEqual({ note: "목줄 2m 이하", source: "https://example.org/pet" });
    expect(s?.able).toEqual({ note: null, source: null });
    const none = toSceneSpot({ ...base, pet_ok: false, pet_source: "https://example.org/pet" });
    expect(none?.pet).toBeNull();
    expect(none?.able).toBeNull();
  });

  it("출입 안내는 글이 있을 때만 남기고, 근거는 http 주소만 남깁니다", () => {
    const s = toSceneSpot({ ...base, entry_notice: " 세계유산축전 시기에만 사전예약 후 입장 가능 ", entry_notice_source: "https://example.org/n" });
    expect(s?.notice).toEqual({ text: "세계유산축전 시기에만 사전예약 후 입장 가능", source: "https://example.org/n" });
    const bad = toSceneSpot({ ...base, entry_notice: "예약 필요", entry_notice_source: "javascript:alert(1)" });
    expect(bad?.notice).toEqual({ text: "예약 필요", source: null });
    expect(toSceneSpot({ ...base, entry_notice: "  " })?.notice).toBeNull();
    expect(toSceneSpot(base)?.notice).toBeNull();
  });

  it("사진 팁이 없으면 소개 전체가 장면 설명입니다", () => {
    const s = toSceneSpot({ ...base, overview: "장면만 있어요." });
    expect(s?.scene).toBe("장면만 있어요.");
    expect(s?.tip).toBe("");
  });

  it("넷플릭스·다른 OTT 에서 볼 수 있는 작품도 시안 열쇠로 바꿉니다", () => {
    expect(toSceneSpot({ ...base, theme_tags: ["환혼", "바다"] })?.work).toBe("환혼");
    expect(toSceneSpot({ ...base, theme_tags: ["이상한 변호사 우영우", "마을"] })?.work).toBe("우영우");
    expect(toSceneSpot({ ...base, theme_tags: ["효리네 민박", "산"] })?.work).toBe("효리");
    expect(toSceneSpot({ ...base, theme_tags: ["맨도롱 또똣", "기타"] })?.work).toBe("맨도롱");
    expect(toSceneSpot({ ...base, theme_tags: ["봄날", "바다"] })?.work).toBe("봄날");
    expect(toSceneSpot({ ...base, theme_tags: ["건축학개론", "기타"] })?.work).toBe("건축학개론");
    expect(toSceneSpot({ ...base, theme_tags: ["킹덤", "기타"] })?.work).toBe("킹덤");
    expect(toSceneSpot({ ...base, theme_tags: ["사랑의 불시착", "산"] })?.work).toBe("불시착");
  });

  it("시안이 모르는 작품·지역은 버립니다", () => {
    // 회차 근거가 없어 뺀 작품(2026-12-07)
    expect(toSceneSpot({ ...base, theme_tags: ["올인", "바다"] })).toBeNull();
    expect(toSceneSpot({ ...base, theme_tags: ["무한도전", "바다"] })).toBeNull();
    const list = toSceneSpots([base, { ...base, theme_tags: ["다른 작품"] }, { ...base, area: "동부" }]);
    expect(list).toHaveLength(1);
  });
  it("방문 정보를 옮기고, 출처는 http 주소만 남깁니다", () => {
    const s = toSceneSpot({
      ...base,
      road_address: "제주특별자치도 서귀포시 성산읍 일출로 284-12",
      hours: "06:00~18:00",
      closed_days: "매월 첫째 월요일",
      fee: "어른 5,000원",
      parking: "무료 주차",
      visit_note: null,
      visit_status: "checked",
      visit_checked_on: "2026-12-01",
      visit_sources: ["https://example.org/a", "javascript:alert(1)"],
    });
    expect(s?.visit).toEqual({
      address: "제주특별자치도 서귀포시 성산읍 일출로 284-12",
      hours: "06:00~18:00",
      closed: "매월 첫째 월요일",
      fee: "어른 5,000원",
      parking: "무료 주차",
      note: null,
      status: "checked",
      checkedOn: "2026-12-01",
      sources: ["https://example.org/a"],
    });
  });
});
