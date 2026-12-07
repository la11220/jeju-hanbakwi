import { describe, expect, it } from "vitest";
import { emptySpotForm, formFromSpot, toSpotInput, validateSpotForm, type SpotFormValues } from "./adminSpotForm";
import type { AdminSpot } from "./types";

const ok: SpotFormValues = { ...emptySpotForm, title: "새 해변", category: "바다", area: "제주시 동쪽" };

describe("validateSpotForm", () => {
  it("필수 칸이 맞으면 오류가 없습니다", () => {
    expect(validateSpotForm(ok)).toEqual({});
  });

  it("빈 제목(공백만 있어도)은 안내 문구를 냅니다", () => {
    expect(validateSpotForm({ ...ok, title: "   " }).title).toBe("제목을 적어 주세요.");
  });

  it("분류·지역을 안 고르면 안내합니다", () => {
    const e = validateSpotForm({ ...emptySpotForm, title: "x" });
    expect(e.category).toBeTruthy();
    expect(e.area).toBeTruthy();
  });

  it("제주 바깥 좌표는 안내합니다", () => {
    expect(validateSpotForm({ ...ok, lat: "37.5", lng: "127.0" }).lat).toContain("제주 바깥");
  });

  it("위도만 넣으면 안내합니다", () => {
    expect(validateSpotForm({ ...ok, lat: "33.5", lng: "" }).lat).toContain("둘 다");
  });

  it("테마 6개는 안내합니다", () => {
    expect(validateSpotForm({ ...ok, themes: ["바다", "오름", "숲", "폭포", "카페", "시장"] }).themes).toBeTruthy();
  });

  it("http 사진 주소는 안내합니다", () => {
    expect(validateSpotForm({ ...ok, image_url: "http://a.jpg" }).image_url).toContain("https://");
  });
});

describe("toSpotInput", () => {
  it("추가할 때는 모든 칸을 보내고 빈 사진 칸은 null 로", () => {
    const input = toSpotInput({ ...ok, lat: "33.5", lng: "126.7" });
    expect(input).toMatchObject({ title: "새 해변", lat: 33.5, lng: 126.7, image_credit: null });
  });

  const original: AdminSpot = {
    id: 2, title: "김녕해변", category: "바다", area: "제주시 동쪽", address: "", lat: 33.5, lng: 126.7,
    image_url: null, image_credit: "홍길동 · CC BY", image_source_url: null, overview: "", one_liner: "소개",
    theme_tags: ["바다"], indoor: false, hidden: false,
  };

  it("수정할 때는 바뀐 칸만 보냅니다", () => {
    const form = { ...formFromSpot(original), one_liner: "바뀐 소개" };
    expect(toSpotInput(form, original)).toEqual({ one_liner: "바뀐 소개" });
  });

  it("출처를 지우면 null 을 보냅니다", () => {
    const form = { ...formFromSpot(original), image_credit: "" };
    expect(toSpotInput(form, original)).toEqual({ image_credit: null });
  });

  it("아무것도 안 바꾸면 빈 객체", () => {
    expect(toSpotInput(formFromSpot(original), original)).toEqual({});
  });
});
