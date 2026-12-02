/// 서비스 이름과 화면 문구. 웹(scene-jeju.html)과 같은 글을 씁니다. 바꿀 때는 여기만 고치세요.
class Brand {
  static const String name = '장면 따라 제주';
  static const String mascot = '귤복이';
  static const String mascotRole = '촬영지를 안내하는 감귤 길잡이';
  static const String speech = '내가 제주를 알려줄게.';

  static const String worksSub = '어떤 이야기인지 알고 가면 같은 풍경도 다르게 보여요.';
  static const String routeSub = '머무는 지역을 고르면 한 방향으로 도는 하루 코스를 보여 줘요.';
  static const String scenerySub = '바다 · 산 · 들 가운데 보고 싶은 풍경과 작품으로 촬영지를 골라 보세요.';

  static const String myNoteServer = '하트는 서버에 저장돼요(이 기기용 익명 계정이라 다른 기기에서는 보이지 않아요). 북마크는 이 기기에만 저장돼요.';
  static const String myNoteLocal = '지금은 서버에 연결하지 못해 하트와 북마크 모두 이 기기에만 저장돼요.';

  /// 웹의 바닥글과 같은 안내(출처 · 추정값 · 확인 필요)
  static const List<String> notices = [
    "촬영 장면은 언론 기사와 여행 매체에 소개된 내용을 바탕으로 했어요. 장소의 주소·운영 시간·휴무·주차는 촬영지마다 '방문 정보'에 확인한 날과 자료를 함께 적었고, 공식 자료를 찾지 못한 곳은 '확인 필요'로 표시했어요. 방문 전 꼭 다시 확인하세요.",
    '장소 사진은 위키미디어 공용의 공개 라이선스(CC BY-SA · CC0 · 퍼블릭 도메인) 사진이에요. 사진마다 저작자와 라이선스를 적었고, 누르면 원본 페이지로 가요. 알맞은 공개 사진이 없는 곳은 선 그림으로 두었어요.',
    "회차는 비짓제주, 제주특별자치도 공식 블로그, 언론 기사에 적힌 것만 옮겼어요. 회차를 찾지 못한 곳은 '회차 확인 중'으로 두었어요.",
    '코스의 이동 시간은 앞 장소(첫 단계는 출발 기준지)에서 오는 시간을 거리로 어림한 범위예요. 지도 앱으로 잰 값이 아니니 계절, 주말 정체, 물때, 배 시간표에 맞춰 바꿔 주세요.',
  ];
}
