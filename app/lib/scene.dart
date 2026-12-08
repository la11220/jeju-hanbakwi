// 서버의 Spot 을 화면이 쓰는 촬영지(SceneSpot) 모양으로 바꾸고, 거르고, 줄 세우는 순수 함수들.
// 같은 입력 → 같은 출력이라 화면 없이 테스트합니다(test/scene_test.dart).
// 웹의 web/src/lib/scene.ts 와 시안(scene-jeju.html)의 mergeServer 를 합친 것입니다.

import 'models/spot.dart';
import 'scene_data.dart';

/// 방문 정보. status 가 null 이면 아직 살펴보지 않은 곳 → 화면은 "예시 · 확인 전"
class SceneVisit {
  final String? address, hours, closed, fee, parking, note;
  final String? status; // checked · needs_check · null
  final String? checkedOn;
  final List<String> sources;

  const SceneVisit({
    this.address,
    this.hours,
    this.closed,
    this.fee,
    this.parking,
    this.note,
    this.status,
    this.checkedOn,
    this.sources = const [],
  });
}

/// [강아지 동반가능] · [무장애관광지] 표시. note 는 함께 알아야 할 점, source 는 근거 주소(http(s)만)
class SceneBadge {
  final String? note, source;
  const SceneBadge({this.note, this.source});
}

/// 출입 안내(빨간 글씨). 평소 출입이 막혀 정해진 때에만 예약해서 들어가는 곳처럼 가기 전에 꼭 알아야 할 것.
class SceneNotice {
  final String text;
  final String? source;
  const SceneNotice(this.text, [this.source]);
}

/// 화면이 쓰는 촬영지 한 곳.
class SceneSpot {
  final int id; // 서버(DB)의 촬영지 번호. 하트를 서버에 저장할 때 씁니다.
  final String name;
  final String work; // 작품 열쇠(폭싹 · 블루스 · 삼달리 …)
  final String? ep; // 회차를 모르면 null → 화면은 '회차 확인 중'
  final String scenery; // 바다 · 산 · 오름 · 들 · 기타
  final String area; // 지역 열쇠(jeju-west …)
  final String town;
  final String scene; // 장면 설명(줄거리)
  final String tip; // 사진 팁
  final int order; // 동선 안에서 도는 순서
  final double x, y; // 지도 그림 위의 대략 자리
  final String? photoUrl, photoCredit, photoSource;
  final SceneVisit visit;
  final SceneBadge? pet, able; // 없으면 표시하지 않음
  final SceneNotice? notice;

  const SceneSpot({
    required this.id,
    required this.name,
    required this.work,
    this.ep,
    this.scenery = otherScenery,
    required this.area,
    required this.town,
    required this.scene,
    required this.tip,
    required this.order,
    required this.x,
    required this.y,
    this.photoUrl,
    this.photoCredit,
    this.photoSource,
    this.visit = const SceneVisit(),
    this.pet,
    this.able,
    this.notice,
    this.likes = 0,
  });

  /// 하트 수(서버). BEST 촬영지 순서를 정할 때 씁니다.
  final int likes;

  /// 풍경 이름(그림·글자에 씀)
  String get kind => scenery;
}

const _tipMark = ' 사진 팁: ';
final _httpUrl = RegExp(r'^https?://');

/// 지도 칸 크기. 국토 최남단 마라도까지 들어가도록 세로를 360 으로 둡니다.
const double mapW = 600, mapH = 360;

/// 위도·경도 → 지도 칸(가로 600 × 세로 360) 위의 자리. 웹 시안의 toXY 와 같은 식입니다.
/// 제주 위도에서는 경도 1도가 위도 1도의 약 0.84배 길이라 가로·세로 배율을 600 : 718 로 두어 섬이 옆으로 늘어나지 않게 합니다.
(double, double) latLngToMap(double lat, double lng) =>
    ((300 + (lng - 126.555) * 600).roundToDouble(), (18 + (33.57 - lat) * 718).roundToDouble());

String? _httpOnly(String? u) => u != null && _httpUrl.hasMatch(u) ? u : null;
SceneBadge? _badge(bool ok, String? note, String? source) => ok ? SceneBadge(note: note, source: _httpOnly(source)) : null;

/// 서버 Spot → 화면 촬영지. 화면이 모르는 작품·지역이면 null (화면이 깨지지 않게 버립니다).
SceneSpot? toSceneSpot(Spot spot) {
  Work? work;
  for (final tag in spot.themeTags) {
    work ??= works.where((w) => w.name == tag).firstOrNull;
  }
  final area = areas.where((a) => a.name == spot.area).firstOrNull;
  if (work == null || area == null) return null;

  // one_liner 는 "《작품》 8화 촬영지" 모양입니다.
  final ep = RegExp(r'》\s*(.+?)\s*촬영지$').firstMatch(spot.oneLiner)?.group(1);
  // overview 는 "장면 설명 사진 팁: 찍는 요령" 모양입니다. 팁이 없으면 전부 장면 설명입니다.
  final cut = spot.overview.indexOf(_tipMark);

  // 지도 위 자리와 코스 순서: 이름이 같은 곳은 정해 둔 값, 아니면 위도·경도로 계산
  final known = placeOnMap[spot.title];
  final (double x, double y) = known != null
      ? (known.$2, known.$3)
      : (spot.lat != null && spot.lng != null ? latLngToMap(spot.lat!, spot.lng!) : (300.0, 180.0));
  final order = known?.$1 ?? (100 + x).round();

  final hasPhoto = spot.imageUrl != null && _httpUrl.hasMatch(spot.imageUrl!);
  return SceneSpot(
    id: spot.id,
    name: spot.title,
    work: work.key,
    ep: (ep == null || ep == '회차 확인 중') ? null : ep,
    scenery: sceneries.containsKey(spot.category) ? spot.category : otherScenery,
    area: area.key,
    town: spot.address.replaceFirst(RegExp(r'^제주특별자치도\s*'), ''),
    scene: cut < 0 ? spot.overview : spot.overview.substring(0, cut),
    tip: cut < 0 ? '' : spot.overview.substring(cut + _tipMark.length),
    order: order,
    x: x,
    y: y,
    photoUrl: hasPhoto ? spot.imageUrl : null,
    photoCredit: hasPhoto ? spot.imageCredit : null,
    photoSource: hasPhoto ? spot.imageSourceUrl : null,
    likes: spot.likeCount,
    visit: SceneVisit(
      address: spot.roadAddress,
      hours: spot.hours,
      closed: spot.closedDays,
      fee: spot.fee,
      parking: spot.parking,
      note: spot.visitNote,
      status: const ['checked', 'needs_check'].contains(spot.visitStatus) ? spot.visitStatus : null,
      checkedOn: spot.visitCheckedOn,
      // 화면에서 링크로 여므로 http(s) 주소만 넘깁니다.
      sources: spot.visitSources.where(_httpUrl.hasMatch).toList(),
    ),
    pet: _badge(spot.petOk, spot.petNote, spot.petSource),
    able: _badge(spot.barrierFree, spot.barrierFreeNote, spot.barrierFreeSource),
    notice: (spot.entryNotice ?? '').trim().isEmpty ? null : SceneNotice(spot.entryNotice!.trim(), _httpOnly(spot.entryNoticeSource)),
  );
}

List<SceneSpot> toSceneSpots(List<Spot> spots) => spots.map(toSceneSpot).whereType<SceneSpot>().toList();

/// 풍경 화면: 고른 풍경 + 고른 작품('전체' 면 모든 작품)의 촬영지
List<SceneSpot> filterScenery(List<SceneSpot> all, {required String scenery, required String work, String mood = allMoods}) =>
    all
        .where((s) =>
            (scenery == allSceneries || s.scenery == scenery) &&
            (work == allWorks || s.work == work) &&
            (mood == allMoods || moodOf(s).contains(mood)))
        .toList();

/// 분위기 칩의 '전체'
const String allMoods = '전체';

/// 분위기 칩 세 가지. 장소의 성격으로 짐작한 처음 기준이라 확인해서 고쳐 주세요(웹 시안 MOOD_TAGS 와 같음).
const List<String> moodTags = ['비 오는 날', '아이 동반', '나홀로 힐링'];

/// 촬영지 이름 → 분위기 (웹 시안 MOOD 표와 같음)
const Map<String, List<String>> _moodByName = {
  '벵뒤굴': ['비 오는 날'],
  '카페 서연의집': ['비 오는 날', '나홀로 힐링'],
  '봄날카페': ['비 오는 날'],
  '에브리바디빈티지': ['비 오는 날'],
  '5·16도로 숲터널': ['비 오는 날', '나홀로 힐링'],
  '관음사': ['비 오는 날', '나홀로 힐링'],
  '서귀포 치유의 숲': ['비 오는 날', '아이 동반', '나홀로 힐링'],
  '제주민속오일시장': ['비 오는 날', '아이 동반'],
  '고성오일시장': ['비 오는 날', '아이 동반'],
  '제주돌문화공원': ['아이 동반'],
  '월정리 밭담테마공원 바닷가': ['아이 동반'],
  '광치기해변': ['아이 동반'],
  '새연교': ['아이 동반'],
  '한담해안산책로': ['아이 동반', '나홀로 힐링'],
  '아끈다랑쉬오름': ['나홀로 힐링'],
  '금오름': ['나홀로 힐링'],
  '오조포구': ['나홀로 힐링'],
  '비양도': ['나홀로 힐링'],
};

List<String> moodOf(SceneSpot s) => _moodByName[s.name] ?? const [];

/// 작품 칩의 '전체'
const String allWorks = '전체';

/// 풍경 칩의 '전체' (웹 시안과 같이 처음 열면 모든 풍경을 보여 줍니다)
const String allSceneries = '전체';

/// 작품 카드의 "촬영지 보기": 그 작품의 촬영지가 있는 풍경으로 맞춰 '결과 없음'이 먼저 뜨지 않게 합니다.
String sceneryForWork(List<SceneSpot> all, {required String work, required String current}) {
  if (current == allSceneries) return current;
  if (all.any((s) => s.work == work && s.scenery == current)) return current;
  for (final k in sceneries.keys) {
    if (all.any((s) => s.work == work && s.scenery == k)) return k;
  }
  return current;
}

/// 동선 화면: 한 지역의 촬영지를 서쪽→동쪽 도는 순서로
List<SceneSpot> inArea(List<SceneSpot> all, String areaKey) =>
    all.where((s) => s.area == areaKey).toList()..sort((a, b) => a.order.compareTo(b.order));

/// 코스가 며칠짜리인지. 촬영지가 많은 지역은 legs 에 새 날 출발지(dayFrom)를 두어 날을 나눕니다.
/// 서버에서 촬영지가 늘어 코스 길이가 안내와 다르면 날 나누기도 하지 않고 1일로 봅니다.
int dayCount(Guide guide, List<SceneSpot> list) =>
    guide.legs.length != list.length ? 1 : 1 + guide.legs.where((l) => l.dayFrom != null).length;

/// 이동 줄: "앞 장소 → 이 장소 · 차량 15~25분 (추정)". 새 날의 첫 단계는 그날 출발지에서 옵니다.
/// day 는 며칠째인지(하루 코스면 0). 코스 길이가 안내와 다르면 시간을 숨깁니다(틀린 안내보다 없는 게 나아서).
({String at, String text, int day}) legLine(Guide guide, List<SceneSpot> list, int i) {
  if (i >= guide.legs.length || guide.legs.length != list.length) return (at: '', text: '', day: 0);
  final leg = guide.legs[i];
  final from = i == 0 ? guide.start : (leg.dayFrom ?? list[i - 1].name);
  final memo = leg.memo.isEmpty ? '' : ' · ${leg.memo}';
  final day = dayCount(guide, list) > 1 ? 1 + guide.legs.take(i + 1).where((l) => l.dayFrom != null).length : 0;
  return (at: leg.at, text: '$from → ${list[i].name} · ${leg.by} ${leg.takes} (추정)$memo', day: day);
}

/// 코스 제목: "제주시 서쪽 2일 코스" 또는 "… 하루 코스"
String courseTitle(Area area, List<SceneSpot> list) {
  final days = dayCount(guides[area.key]!, list);
  return '${area.name} ${days > 1 ? '$days일 코스' : '하루 코스'}';
}

/// 작품 화면: 묶음 순서대로 (묶음, 그 묶음의 작품들). 작품이 없는 묶음은 뺍니다.
List<(WorkKind, List<Work>)> worksByKind() => [
      for (final k in workKinds)
        if (works.any((w) => w.kind == k.key)) (k, works.where((w) => w.kind == k.key).toList()),
    ];

/// 길찾기 검색어: 확인한 실제 주소가 있으면 주소로, 없으면 "제주 + 장소 이름".
/// 괄호와 '일대' 는 지도 검색에 방해돼 뺍니다.
String mapQuery(SceneSpot s) {
  final addr = (s.visit.address ?? '').replaceAll(RegExp(r'\s*\(.*?\)'), '').replaceFirst(RegExp(r'\s*일대$'), '');
  return addr.isNotEmpty ? addr : '제주 ${s.name}';
}

Uri kakaoMapUrl(SceneSpot s) => Uri.parse('https://map.kakao.com/link/search/${Uri.encodeComponent(mapQuery(s))}');
Uri naverMapUrl(SceneSpot s) => Uri.parse('https://map.naver.com/p/search/${Uri.encodeComponent(mapQuery(s))}');

/// 이번 달(1~12)의 계절 열쇠
String seasonOf(int month) => const [
      'winter', 'winter', 'spring', 'spring', 'spring', 'summer', //
      'summer', 'summer', 'autumn', 'autumn', 'autumn', 'winter',
    ][month - 1];

/// 코스를 메신저로 보낼 글. 앱에는 웹처럼 주소창이 없어서, 코스 내용을 글로 복사합니다.
String courseText(Area area, List<SceneSpot> list) {
  final lines = [
    '장면 따라 제주 · ${courseTitle(area, list)}',
    for (var i = 0; i < list.length; i++)
      '${_dayMark(area, list, i)}${i + 1}. ${list[i].name} — 《${workByKey(list[i].work)?.name ?? ''}》 ${list[i].ep ?? '회차 확인 중'}',
    '(정보 기준일 $infoDate · 방문 전 운영 정보를 꼭 다시 확인하세요)',
  ];
  return lines.join('\n');
}

// 날이 바뀌는 단계 앞에 "[2일째] " 를 붙입니다.
String _dayMark(Area area, List<SceneSpot> list, int i) {
  final guide = guides[area.key]!;
  final day = legLine(guide, list, i).day;
  final prev = i == 0 ? 0 : legLine(guide, list, i - 1).day;
  return day > 0 && day != prev ? '[$day일째] ' : '';
}
