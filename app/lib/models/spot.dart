/// 촬영지 한 곳. 서버 `Spot` 모양(docs/api.md)과 1:1 로 맞춥니다.
/// 칸의 뜻(작품 · 풍경 · 지역)은 docs/api.md 의 "이 저장소의 주제" 를 따릅니다.
class Spot {
  final int id;
  final String title;
  final String category; // 풍경 종류: 바다 · 산 · 오름 · 들 · 기타
  final String area; // 지도 구역: 제주시 서쪽 …
  final String address;
  final double? lat;
  final double? lng;
  final String? imageUrl; // 없을 수 있음 → 화면에서 선 그림
  final String? imageCredit; // 사진 저작자·라이선스. 있으면 사진 아래에 반드시 표시
  final String? imageSourceUrl; // 사진 원본 페이지
  final String overview; // "장면 설명 사진 팁: 찍는 요령"
  final String oneLiner; // "《작품》 8화 촬영지"
  final List<String> themeTags; // [작품 이름, 풍경 종류]
  final bool indoor;

  // 방문 정보. 아직 확인하지 않은 곳은 모두 null(목록은 빈 목록)입니다.
  final String? roadAddress;
  final String? hours;
  final String? closedDays;
  final String? fee;
  final String? parking;
  final String? visitNote;
  final String? visitStatus; // checked · needs_check · null
  final String? visitCheckedOn; // "2026-12-01"
  final List<String> visitSources;

  // 강아지 동반 · 무장애관광지 · 출입 안내 (docs/api.md). false 는 "안 된다"가 아니라 "확인한 자료가 없다"
  final bool petOk;
  final String? petNote, petSource;
  final bool barrierFree;
  final String? barrierFreeNote, barrierFreeSource;
  final String? entryNotice, entryNoticeSource;

  const Spot({
    required this.id,
    required this.title,
    required this.category,
    required this.area,
    required this.address,
    this.lat,
    this.lng,
    this.imageUrl,
    this.imageCredit,
    this.imageSourceUrl,
    required this.overview,
    required this.oneLiner,
    required this.themeTags,
    this.indoor = false,
    this.roadAddress,
    this.hours,
    this.closedDays,
    this.fee,
    this.parking,
    this.visitNote,
    this.visitStatus,
    this.visitCheckedOn,
    this.visitSources = const [],
    this.petOk = false,
    this.petNote,
    this.petSource,
    this.barrierFree = false,
    this.barrierFreeNote,
    this.barrierFreeSource,
    this.entryNotice,
    this.entryNoticeSource,
    this.likeCount = 0,
  });

  /// 하트 수(서버 like_count). BEST 촬영지를 고를 때 씁니다.
  final int likeCount;

  factory Spot.fromJson(Map<String, dynamic> json) {
    return Spot(
      id: json['id'] as int,
      likeCount: (json['like_count'] ?? 0) as int,
      title: json['title'] as String,
      category: (json['category'] ?? '') as String,
      area: (json['area'] ?? '') as String,
      address: (json['address'] ?? '') as String,
      // 서버가 정수(33)로 줄 수도 있어서 num 으로 받아 double 로 바꿉니다.
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      imageUrl: json['image_url'] as String?,
      imageCredit: json['image_credit'] as String?,
      imageSourceUrl: json['image_source_url'] as String?,
      overview: (json['overview'] ?? '') as String,
      oneLiner: (json['one_liner'] ?? '') as String,
      themeTags: ((json['theme_tags'] ?? const []) as List).cast<String>(),
      indoor: (json['indoor'] ?? false) as bool,
      // 방문 정보 · 표시 · 안내 칸은 예전 DB 에는 없을 수 있어 모두 없어도 되게 읽습니다.
      roadAddress: json['road_address'] as String?,
      hours: json['hours'] as String?,
      closedDays: json['closed_days'] as String?,
      fee: json['fee'] as String?,
      parking: json['parking'] as String?,
      visitNote: json['visit_note'] as String?,
      visitStatus: json['visit_status'] as String?,
      visitCheckedOn: json['visit_checked_on'] as String?,
      visitSources: ((json['visit_sources'] ?? const []) as List).cast<String>(),
      petOk: (json['pet_ok'] ?? false) as bool,
      petNote: json['pet_note'] as String?,
      petSource: json['pet_source'] as String?,
      barrierFree: (json['barrier_free'] ?? false) as bool,
      barrierFreeNote: json['barrier_free_note'] as String?,
      barrierFreeSource: json['barrier_free_source'] as String?,
      entryNotice: json['entry_notice'] as String?,
      entryNoticeSource: json['entry_notice_source'] as String?,
    );
  }
}

/// `GET /spots` 의 응답: 목록 + 다음 묶음의 커서(없으면 null).
class SpotList {
  final List<Spot> items;
  final int? nextCursor;

  const SpotList({required this.items, required this.nextCursor});

  factory SpotList.fromJson(Map<String, dynamic> json) {
    return SpotList(
      items: (json['items'] as List).map((e) => Spot.fromJson(e as Map<String, dynamic>)).toList(),
      nextCursor: json['next_cursor'] as int?,
    );
  }
}
