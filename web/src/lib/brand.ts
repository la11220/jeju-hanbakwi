// 서비스 이름과 문구를 한 곳에 모았습니다. 브랜드를 바꾸려면 여기만 고치세요.
export const BRAND = {
  name: "제주 한 바퀴",
  tagline: "나만의 제주 여행 길잡이",
  description:
    "취향에 맞는 제주 관광지를 찾아볼 수 있어요.",
  greeting: "어디로 한 바퀴 돌까요?",
};

// 상단 메뉴·하단 탭에서 함께 쓰는 메뉴 목록
export const NAV_ITEMS = [
  { href: "/", label: "홈", icon: "home" },
  { href: "/explore", label: "탐색", icon: "compass" },
] as const;

// 챗봇 문구
export const CHAT = {
  title: "제주 길잡이 챗봇",
  greeting: "안녕하세요! 이 사이트에 있는 제주 촬영지 안에서 여행지를 추천해 드려요.",
  placeholder: "궁금한 걸 물어보세요",
  examples: ["바다 보기 좋은 곳 추천해 줘", "서귀포에서 갈 만한 곳은?", "비 오는 날 가기 좋은 곳은?"],
  thinking: "답을 쓰는 중...",
  error: "지금은 답할 수 없어요.",
} as const;
