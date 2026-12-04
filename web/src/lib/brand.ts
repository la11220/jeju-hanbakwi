// 서비스 이름과 문구를 한 곳에 모았습니다. 브랜드를 바꾸려면 여기만 고치세요.
export const BRAND = {
  name: "장면 따라 제주",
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
  freeLeft: (n: number) => `무료 ${n}회 남음`,
  usingOwnKey: "내 키로 사용 중",
  clearKey: "키 지우기",
  keyTitle: "무료 이용이 끝났어요",
  keyHelp: "본인의 Gemini API 키를 넣으면 계속 쓸 수 있어요. 키는 이 탭에만 저장되고 서버에는 남지 않아요. 탭을 닫으면 지워져요.",
  keyPlaceholder: "Gemini API 키 붙여넣기",
  keyBadShape: "키 모양이 맞지 않아요. 영문·숫자·-·_ 로 된 20자 이상의 키를 넣어 주세요.",
  keySave: "저장하고 계속",
  keyLinkText: "Google AI Studio 에서 키 받기",
  keyLink: "https://aistudio.google.com/apikey",
} as const;
