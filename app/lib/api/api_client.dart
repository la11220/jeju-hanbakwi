// 서버와 통하는 유일한 문: 화면과 컨트롤러는 http 를 직접 부르지 않고 여기 메서드만 씁니다.
// 새 서버 주소를 쓰려면 docs/api.md 를 먼저 고치고 이 파일에 메서드를 하나 더하세요.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/spot.dart';
import '../models/weather.dart';

/// 서버가 돌려준 오류(또는 서버에 닿지 못한 상황)를 한국어 메시지로 담습니다.
class ApiException implements Exception {
  final String message;
  final int? statusCode; // 서버에 닿지 못했으면 null

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// 로그인(익명 포함)한 사용자의 액세스 토큰을 돌려주는 함수. 로그인 전이면 null.
typedef TokenProvider = String? Function();

/// 서버(FastAPI)와 통하는 **유일한 문**. docs/api.md 의 주소를 하나씩 메서드로 만들었습니다.
/// [client] 를 밖에서 넣을 수 있게 해 두면 테스트에서 가짜 서버를 꽂을 수 있습니다.
class ApiClient {
  final http.Client _client;
  final String baseUrl;
  final TokenProvider? tokenProvider;

  ApiClient({http.Client? client, String? baseUrl, this.tokenProvider})
      : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? Config.apiUrl;

  // ---- 공개 주소 ----

  /// 촬영지 전부. 서버가 한 번에 50건까지 주므로, 더 있으면 다음 쪽을 이어 받습니다.
  /// (촬영지는 수십 곳이라 한 번에 받아 두고 화면에서 거릅니다. 웹도 같은 방식)
  Future<List<Spot>> getAllSpots({int size = 50}) async {
    final all = <Spot>[];
    String? cursor;
    for (var i = 0; i < 20; i++) {
      final query = <String, String>{'size': '$size'};
      if (cursor != null) query['cursor'] = cursor;
      final json = await _send('GET', '/spots', query: query);
      final list = SpotList.fromJson(json as Map<String, dynamic>);
      all.addAll(list.items);
      // next_cursor 가 null 이면 끝. 빈 쪽이 와도 끝 (끝없이 돌지 않게)
      if (list.nextCursor == null || list.items.isEmpty) break;
      cursor = '${list.nextCursor}';
    }
    return all;
  }

  /// 제주 날씨(오늘 · 내일 · 7일 · 특보). 웹도 같은 주소를 씁니다.
  Future<Weather> getWeather() async {
    final json = await _send('GET', '/weather') as Map<String, dynamic>;
    return Weather.fromJson(json);
  }

  // ---- 로그인이 필요한 주소 (익명 로그인 토큰도 그대로 통합니다) ----

  /// 내가 하트한 촬영지의 번호들(최근에 누른 순).
  Future<List<int>> getFavoriteIds() async {
    final json = await _send('GET', '/me/favorites') as List;
    return json.map((e) => (e as Map<String, dynamic>)['id'] as int).toList();
  }

  Future<void> addFavorite(int spotId) async {
    await _send('POST', '/me/favorites', body: {'spot_id': spotId});
  }

  Future<void> removeFavorite(int spotId) async {
    await _send('DELETE', '/me/favorites/$spotId');
  }

  // ---- 공통 처리 ----

  Future<dynamic> _send(String method, String path, {Map<String, String>? query, Object? body}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: (query == null || query.isEmpty) ? null : query);
    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    // 로그인 상태면 토큰을 붙입니다. 공개 주소에 붙어도 서버는 무시합니다.
    final token = tokenProvider?.call();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _client.send(request).timeout(const Duration(seconds: 30)));
    } catch (_) {
      // 서버가 꺼져 있거나 주소가 틀린 경우. 앱이 죽지 않고 안내 문구를 보여 주게 합니다.
      throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    }

    // 한글이 깨지지 않도록 바이트를 직접 UTF-8 로 풉니다.
    final text = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.statusCode == 204 || text.isEmpty) return null;
      return jsonDecode(text);
    }
    throw ApiException(_detailOf(text, response.statusCode), statusCode: response.statusCode);
  }

  /// 오류 본문 `{detail: "..."}` 에서 설명을 꺼냅니다. 모양이 다르면 기본 문구.
  String _detailOf(String text, int status) {
    try {
      final json = jsonDecode(text);
      if (json is Map && json['detail'] is String) return json['detail'] as String;
    } catch (_) {}
    if (status == 401) return '로그인이 필요해요.';
    if (status == 404) return '찾을 수 없어요.';
    return '문제가 생겼어요. (오류 $status)';
  }

  void close() => _client.close();
}
