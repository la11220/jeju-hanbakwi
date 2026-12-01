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
    });
  });

  it("회차를 모르면 null, '마을'은 풍경 없음, 사진이 없으면 null", () => {
    const s = toSceneSpot({ ...base, category: "마을", one_liner: "《폭싹 속았수다》 회차 확인 중 촬영지", image_url: null });
    expect(s?.ep).toBeNull();
    expect(s?.scenery).toBeNull();
    expect(s?.photo).toBeNull();
  });

  it("사진 팁이 없으면 소개 전체가 장면 설명입니다", () => {
    const s = toSceneSpot({ ...base, overview: "장면만 있어요." });
    expect(s?.scene).toBe("장면만 있어요.");
    expect(s?.tip).toBe("");
  });

  it("시안이 모르는 작품·지역은 버립니다", () => {
    const list = toSceneSpots([base, { ...base, theme_tags: ["다른 작품"] }, { ...base, area: "동부" }]);
    expect(list).toHaveLength(1);
  });
});
