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

/// 화면이 쓰는 촬영지 한 곳.
class SceneSpot {
  final int id; // 서버(DB)의 촬영지 번호. 하트를 서버에 저장할 때 씁니다.
  final String name;
  final String work; // 작품 열쇠(폭싹 · 블루스 · 삼달리)
  final String? ep; // 회차를 모르면 null → 화면은 '회차 확인 중'
  final String? scenery; // 바다 · 산 · 들. 마을이면 null
  final String area; // 지역 열쇠(jeju-west …)
  final String town;
  final String scene; // 장면 설명(줄거리)
  final String tip; // 사진 팁
  final int order; // 동선 안에서 도는 순서
  final double x, y; // 지도 그림 위의 대략 자리
  final String? photoUrl, photoCredit, photoSource;
  final SceneVisit visit;

  const SceneSpot({
    required this.id,
    required this.name,
    required this.work,
    this.ep,
    this.scenery,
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
  });

  /// 풍경 이름. 바다·산·들이 아니면 '마을'
  String get kind => scenery ?? '마을';
}

const _tipMark = ' 사진 팁: ';
final _httpUrl = RegExp(r'^https?://');

/// 위도·경도 → 지도 그림(600 × 320) 위의 대략 자리. 자리가 정해지지 않은 새 촬영지에 씁니다.
(double, double) latLngToMap(double lat, double lng) =>
    ((40 + (lng - 126.15) / 0.8 * 526).roundToDouble(), (56 + (33.57 - lat) / 0.46 * 214).roundToDouble());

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
      : (spot.lat != null && spot.lng != null ? latLngToMap(spot.lat!, spot.lng!) : (300.0, 160.0));
  final order = known?.$1 ?? (100 + x).round();

  final hasPhoto = spot.imageUrl != null && _httpUrl.hasMatch(spot.imageUrl!);
  return SceneSpot(
    id: spot.id,
    name: spot.title,
    work: work.key,
    ep: (ep == null || ep == '회차 확인 중') ? null : ep,
    scenery: sceneries.containsKey(spot.category) ? spot.category : null,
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
  );
}

List<SceneSpot> toSceneSpots(List<Spot> spots) => spots.map(toSceneSpot).whereType<SceneSpot>().toList();

/// 풍경 화면: 고른 풍경 + 고른 작품('전체' 면 모든 작품)의 촬영지
List<SceneSpot> filterScenery(List<SceneSpot> all, {required String scenery, required String work}) =>
    all.where((s) => s.scenery == scenery && (work == allWorks || s.work == work)).toList();

/// 작품 칩의 '전체'
const String allWorks = '전체';

/// 작품 카드의 "촬영지 보기": 그 작품의 촬영지가 있는 풍경으로 맞춰 '결과 없음'이 먼저 뜨지 않게 합니다.
String sceneryForWork(List<SceneSpot> all, {required String work, required String current}) {
  if (all.any((s) => s.work == work && s.scenery == current)) return current;
  for (final k in sceneries.keys) {
    if (all.any((s) => s.work == work && s.scenery == k)) return k;
  }
  return current;
}

/// 동선 화면: 한 지역의 촬영지를 서쪽→동쪽 도는 순서로
List<SceneSpot> inArea(List<SceneSpot> all, String areaKey) =>
    all.where((s) => s.area == areaKey).toList()..sort((a, b) => a.order.compareTo(b.order));

/// 이동 줄: "앞 장소 → 이 장소 · 차량 15~25분 (추정)".
/// 서버에서 촬영지가 늘어 코스 길이가 안내와 다르면 시간을 숨깁니다(틀린 안내보다 없는 게 나아서).
({String at, String text}) legLine(Guide guide, List<SceneSpot> list, int i) {
  if (i >= guide.legs.length || guide.legs.length != list.length) return (at: '', text: '');
  final leg = guide.legs[i];
  final from = i == 0 ? guide.start : list[i - 1].name;
  final memo = leg.memo.isEmpty ? '' : ' · ${leg.memo}';
  return (at: leg.at, text: '$from → ${list[i].name} · ${leg.by} ${leg.takes} (추정)$memo');
}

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
    '장면 따라 제주 · ${area.name} 하루 코스',
    for (var i = 0; i < list.length; i++)
      '${i + 1}. ${list[i].name} — 《${workByKey(list[i].work)?.name ?? ''}》 ${list[i].ep ?? '회차 확인 중'}',
    '(정보 기준일 $infoDate · 방문 전 운영 정보를 꼭 다시 확인하세요)',
  ];
  return lines.join('\n');
}
