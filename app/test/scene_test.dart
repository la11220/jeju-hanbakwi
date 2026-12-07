import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/models/spot.dart';
import 'package:jeju_hanbakwi/scene.dart';
import 'package:jeju_hanbakwi/scene_data.dart';

import 'support.dart';

/// 서버 Spot → 화면 촬영지로 바꾸고, 거르고, 줄 세우는 순수 함수들 (웹 scene.test.ts 와 같은 규칙)
void main() {
  group('toSceneSpot', () {
    test('작품·회차·풍경·지역·동네·장면/팁을 나눈다', () {
      final s = toSceneSpot(Spot.fromJson(spotJson()))!;
      expect(s.id, 14);
      expect(s.work, '폭싹');
      expect(s.ep, '2화');
      expect(s.scenery, '산');
      expect(s.area, 'seogwipo-east');
      expect(s.town, '성산읍 성산리'); // '제주특별자치도' 는 뗀다
      expect(s.scene, '애순과 관식의 어린 시절 장면.');
      expect(s.tip, '광치기해변에서 찍으세요.');
      expect(s.photoCredit, 'Bernard Gagnon · CC0');
    });

    test("회차가 '회차 확인 중' 이면 ep 는 null, 모르는 풍경 값(예전 '마을')은 기타", () {
      final s = toSceneSpot(Spot.fromJson(spotJson(category: '마을', oneLiner: '《폭싹 속았수다》 회차 확인 중 촬영지')))!;
      expect(s.ep, isNull);
      expect(s.scenery, '기타');
      expect(toSceneSpot(Spot.fromJson(spotJson(category: '오름')))!.scenery, '오름');
    });

    test('강아지·무장애 표시는 true 일 때만, 근거 주소는 http(s) 만', () {
      final plain = toSceneSpot(Spot.fromJson(spotJson()))!;
      expect((plain.pet, plain.able, plain.notice), (null, null, null)); // 예전 DB 처럼 칸이 없어도 된다
      final s = toSceneSpot(Spot.fromJson({
        ...spotJson(),
        'pet_ok': true,
        'pet_note': '목줄을 해 주세요.',
        'pet_source': 'javascript:alert(1)',
        'barrier_free': true,
        'barrier_free_source': 'https://www.visitjeju.net/a',
      }))!;
      expect((s.pet!.note, s.pet!.source), ('목줄을 해 주세요.', null));
      expect((s.able!.note, s.able!.source), (null, 'https://www.visitjeju.net/a'));
    });

    test('출입 안내: 글이 있으면 앞뒤 공백을 떼고, 빈 글이면 없음', () {
      final s = toSceneSpot(Spot.fromJson({
        ...spotJson(),
        'entry_notice': ' 세계유산축전 시기에만 사전예약 후 입장 가능 ',
        'entry_notice_source': 'https://www.example.com/n',
      }))!;
      expect((s.notice!.text, s.notice!.source), ('세계유산축전 시기에만 사전예약 후 입장 가능', 'https://www.example.com/n'));
      expect(toSceneSpot(Spot.fromJson({...spotJson(), 'entry_notice': '  '}))!.notice, isNull);
    });

    test('팁 표시가 없으면 전부 장면 설명', () {
      final s = toSceneSpot(Spot.fromJson(spotJson(overview: '장면만 있어요')))!;
      expect(s.scene, '장면만 있어요');
      expect(s.tip, '');
    });

    test('모르는 작품이나 지역이면 버린다', () {
      expect(toSceneSpot(Spot.fromJson(spotJson(work: '다른 드라마'))), isNull);
      expect(toSceneSpot(Spot.fromJson(spotJson(area: '동부'))), isNull);
    });

    test('정해 둔 촬영지는 지도 자리·순서를 이름으로 이어 받고, 새 곳은 위도·경도로 계산한다', () {
      final known = toSceneSpot(Spot.fromJson(spotJson()))!;
      expect((known.order, known.x, known.y), (6, 533.0, 98.0));
      final fresh = toSceneSpot(Spot.fromJson(spotJson(title: '새 촬영지')))!;
      expect((fresh.x, fresh.y), latLngToMap(33.4581, 126.9426));
      expect(fresh.order, greaterThan(100)); // 정해 둔 곳들 뒤로
    });

    test('방문 정보: 링크는 http(s) 만, 모르는 상태 값은 null', () {
      final s = toSceneSpot(Spot.fromJson(spotJson()))!;
      expect(s.visit.sources, ['https://www.example.com/a']);
      expect(s.visit.status, 'checked');
      expect(toSceneSpot(Spot.fromJson(spotJson(visitStatus: 'weird')))!.visit.status, isNull);
    });

    test('사진 주소가 없으면 사진·출처 모두 null', () {
      final s = toSceneSpot(Spot.fromJson(spotJson(imageUrl: null)))!;
      expect(s.photoUrl, isNull);
      expect(s.photoCredit, isNull);
    });
  });

  group('거르기·줄 세우기', () {
    final all = toSceneSpots(sampleSpots());

    test('풍경 + 작품으로 거른다 (전체면 작품 무시)', () {
      expect(filterScenery(all, scenery: '바다', work: allWorks).map((s) => s.name), ['오조포구', '김녕해변']);
      expect(filterScenery(all, scenery: '바다', work: '삼달리').map((s) => s.name), ['오조포구']);
      expect(filterScenery(all, scenery: '들', work: allWorks), isEmpty);
    });

    test('작품 카드로 갈 때 그 작품의 촬영지가 있는 풍경으로 맞춘다', () {
      expect(sceneryForWork(all, work: '삼달리', current: '산'), '바다');
      expect(sceneryForWork(all, work: '폭싹', current: '산'), '산'); // 이미 있으면 그대로
      expect(sceneryForWork(all, work: '블루스', current: '산'), '기타'); // 기타뿐이면 기타로
    });

    test('지역 코스는 정해 둔 순서대로', () {
      expect(inArea(all, 'seogwipo-east').map((s) => s.name), ['고성오일시장', '성산일출봉', '오조포구']);
    });

    // 실제 안내 글은 바뀔 수 있어서, 이동 줄 규칙은 시험용 안내로 확인합니다.
    Guide guideWith(List<Leg> legs) => Guide(
        best: '', why: '', order: '', tipEnd: '', others: const [], othersWhy: '', start: '서귀포 시내', end: '', legs: legs);
    final list = inArea(all, 'seogwipo-east'); // 고성오일시장 → 성산일출봉 → 오조포구

    test('이동 줄: 첫 단계는 출발지에서, 코스 길이가 안내와 다르면 숨긴다', () {
      final guide = guideWith(const [Leg('10:00', '차량', '45~60분', '장터가 활기찬 오전'), Leg('13:30', '차량', '5~10분'), Leg('17:00', '차량', '5~10분')]);
      final first = legLine(guide, list, 0);
      expect(first.at, '10:00');
      expect(first.text, '서귀포 시내 → 고성오일시장 · 차량 45~60분 (추정) · 장터가 활기찬 오전');
      expect(first.day, 0); // 하루 코스면 며칠째를 붙이지 않는다
      expect(legLine(guide, list, 1).text, '고성오일시장 → 성산일출봉 · 차량 5~10분 (추정)');
      expect(legLine(guide, list.take(2).toList(), 0).text, '');
      expect(dayCount(guide, list.take(2).toList()), 1);
    });

    test('새 날 출발지가 있는 단계부터 2일째, 그날 출발지에서 온다', () {
      final guide = guideWith(const [
        Leg('10:00', '차량', '45~60분'),
        Leg('09:00', '차량', '50~60분', '', '성산 숙소'),
        Leg('10:30', '차량', '5~10분'),
      ]);
      expect(dayCount(guide, list), 2);
      expect([for (var i = 0; i < 3; i++) legLine(guide, list, i).day], [1, 2, 2]);
      expect(legLine(guide, list, 1).text, startsWith('성산 숙소 → 성산일출봉'));
    });

    test('코스 안내의 단계 수는 지도 자리를 정해 둔 그 지역 촬영지 수와 같다(웹 시안과 같은 데이터)', () {
      // 지도 자리를 정해 둔 34곳 = 웹 시안의 촬영지(섭지코지·마라도·성산포항은 2026-12-07 뺌). 단계 수가 다르면 화면에서 이동 시간이 숨겨집니다.
      expect(placeOnMap.length, 34);
      expect({for (final e in guides.entries) e.key: e.value.legs.length},
          {'jeju-west': 14, 'jeju-east': 8, 'seogwipo-west': 6, 'seogwipo-east': 6});
      expect(dayCount(guides['jeju-west']!, List.filled(14, list.first)), 2);
    });

    test('작품 묶음은 시리즈 → 영화 → 넷플릭스에서 볼 수 있는 작품 → 다른 OTT 순서, 모든 작품이 한 번씩', () {
      final groups = worksByKind();
      expect(groups.map((g) => g.$1.key), ['series', 'film', 'stream', 'ott']);
      expect(groups.map((g) => g.$1.tone).toSet().length, 4); // 묶음마다 서로 다른 색으로 구분
      expect(groups.expand((g) => g.$2).length, works.length);
      expect(groups.first.$2.map((w) => w.key), contains('폭싹'));
    });
  });

  group('길찾기·계절·복사 글', () {
    final spot = toSceneSpot(Spot.fromJson(spotJson()))!;

    test('확인한 주소가 있으면 주소로, 괄호와 일대는 뺀다', () {
      expect(mapQuery(spot), '제주특별자치도 서귀포시 성산읍 일출로 284-12');
      final noAddr = toSceneSpot(Spot.fromJson({...spotJson(), 'road_address': null}))!;
      expect(mapQuery(noAddr), '제주 성산일출봉');
      final paren = toSceneSpot(Spot.fromJson({...spotJson(), 'road_address': '성산읍 오조리 (오조포구) 일대'}))!;
      expect(mapQuery(paren), '성산읍 오조리');
      expect(kakaoMapUrl(noAddr).toString(), 'https://map.kakao.com/link/search/${Uri.encodeComponent('제주 성산일출봉')}');
    });

    test('달 → 계절', () {
      expect([1, 3, 6, 9, 12].map(seasonOf), ['winter', 'spring', 'summer', 'autumn', 'winter']);
    });

    test('코스 복사 글에 번호·작품·회차가 들어간다', () {
      final all = toSceneSpots(sampleSpots());
      final text = courseText(areaByKey('seogwipo-east')!, inArea(all, 'seogwipo-east'));
      expect(text, contains('서귀포시 동쪽 하루 코스'));
      expect(text, isNot(contains('일째]')));
      expect(text, contains('1. 고성오일시장 — 《우리들의 블루스》 회차 확인 중'));
      expect(text, contains('2. 성산일출봉 — 《폭싹 속았수다》 2화'));
    });
  });
}
