import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/models/spot.dart';
import 'package:jeju_hanbakwi/models/weather.dart';

/// 테스트용 날씨 한 벌(docs/api.md 의 Weather 모양): 제주시 · 서귀포시, 오늘 · 내일 · 7일 중 2일, 특보 1건
Weather sampleWeather() => Weather.fromJson({
      'rainy_today': false,
      'message': '오늘은 대체로 맑아요.',
      'advisories': <Map<String, dynamic>>[],
      'kma_alerts': [
        {'kind': '강풍', 'level': '주의보', 'area': '제주도', 'issued_at': '', 'effective_at': '', 'text': '강풍주의보 (제주도)'},
      ],
      'kma_ok': true,
      'areas': [
        for (final area in ['제주시', '서귀포시'])
          {
            'area': area,
            'days': [
              {'date': '2026-12-08', 'label': '맑음', 'icon': 'sun', 'temp_min': 2.0, 'temp_max': 9.0, 'rain_prob': 10},
              {'date': '2026-12-09', 'label': '비', 'icon': 'rain', 'temp_min': 4.0, 'temp_max': 8.0, 'rain_prob': 70},
            ],
          },
      ],
    });

/// 테스트에서 쓰는 촬영지 JSON (docs/api.md 의 Spot 모양).
Map<String, dynamic> spotJson({
  int id = 14,
  String title = '성산일출봉',
  String work = '폭싹 속았수다',
  String category = '산',
  String area = '서귀포시 동쪽',
  String oneLiner = '《폭싹 속았수다》 2화 촬영지',
  String overview = '애순과 관식의 어린 시절 장면. 사진 팁: 광치기해변에서 찍으세요.',
  String? imageUrl = 'https://commons.wikimedia.org/x.jpg',
  String? visitStatus = 'checked',
}) =>
    {
      'id': id,
      'title': title,
      'category': category,
      'area': area,
      'address': '제주특별자치도 성산읍 성산리',
      'lat': 33.4581,
      'lng': 126.9426,
      'image_url': imageUrl,
      'image_credit': 'Bernard Gagnon · CC0',
      'image_source_url': 'https://commons.wikimedia.org/wiki/File:x.jpg',
      'overview': overview,
      'one_liner': oneLiner,
      'theme_tags': [work, category],
      'indoor': false,
      'road_address': '제주특별자치도 서귀포시 성산읍 일출로 284-12',
      'hours': '06:00~18:00',
      'closed_days': null,
      'fee': '어른 5,000원',
      'parking': '무료 주차장',
      'visit_note': null,
      'visit_status': visitStatus,
      'visit_checked_on': '2026-12-01',
      'visit_sources': ['https://www.example.com/a', 'javascript:alert(1)'],
    };

/// 화면 테스트에 쓰는 촬영지 4곳 (세 작품, 세 지역)
List<Spot> sampleSpots() => [
      Spot.fromJson(spotJson()),
      Spot.fromJson(spotJson(
          id: 15, title: '오조포구', work: '웰컴투 삼달리', category: '바다', oneLiner: '《웰컴투 삼달리》 1화 촬영지', imageUrl: null)),
      Spot.fromJson(spotJson(
          id: 12, title: '고성오일시장', work: '우리들의 블루스', category: '기타', oneLiner: '《우리들의 블루스》 회차 확인 중 촬영지', visitStatus: null)),
      Spot.fromJson(spotJson(id: 2, title: '김녕해변', category: '바다', area: '제주시 동쪽', oneLiner: '《폭싹 속았수다》 1·3화 촬영지')),
    ];

/// 서버 없이 화면·컨트롤러를 시험하기 위한 가짜 ApiClient.
class FakeApi extends ApiClient {
  FakeApi({List<Spot>? spots, this.failSpots = false, this.favorites, this.failFavorites = false})
      : spots = spots ?? sampleSpots(),
        super(baseUrl: 'http://fake');

  List<Spot> spots;
  bool failSpots;

  /// 서버 찜. null 이면 찜 주소가 늘 실패(로그인 안 된 서버처럼)
  Set<int>? favorites;
  bool failFavorites;

  final List<String> calls = [];

  @override
  Future<List<Spot>> getAllSpots({int size = 50}) async {
    calls.add('spots');
    if (failSpots) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    return spots;
  }

  /// 날씨 주소. 기본은 실패(서버 없음)로 두어 화면 테스트가 안내 문구를 보게 합니다.
  bool failWeather = true;

  @override
  Future<Weather> getWeather() async {
    calls.add('weather');
    if (failWeather) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    return sampleWeather();
  }

  @override
  Future<List<int>> getFavoriteIds() async {
    calls.add('favorites');
    if (favorites == null) throw const ApiException('로그인이 필요해요.', statusCode: 401);
    return favorites!.toList();
  }

  @override
  Future<void> addFavorite(int spotId) async {
    calls.add('add $spotId');
    if (failFavorites || favorites == null) throw const ApiException('문제가 생겼어요.', statusCode: 500);
    favorites!.add(spotId);
  }

  @override
  Future<void> removeFavorite(int spotId) async {
    calls.add('remove $spotId');
    if (failFavorites || favorites == null) throw const ApiException('문제가 생겼어요.', statusCode: 500);
    favorites!.remove(spotId);
  }
}
