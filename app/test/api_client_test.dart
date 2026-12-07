import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';

import 'support.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

void main() {
  test('촬영지를 50건씩 받아, next_cursor 가 null 이 될 때까지 이어 받는다', () async {
    final queries = <String>[];
    final api = ApiClient(
      baseUrl: 'http://api',
      client: MockClient((req) async {
        queries.add(req.url.query);
        final cursor = req.url.queryParameters['cursor'];
        final items = cursor == null ? List.generate(50, (i) => spotJson(id: i + 1)) : [spotJson(id: 51)];
        return jsonResponse({'items': items, 'next_cursor': cursor == null ? 50 : null});
      }),
    );
    final spots = await api.getAllSpots();
    expect(spots.length, 51);
    expect(queries, ['size=50', 'size=50&cursor=50']);
    expect(spots.first.visitSources.length, 2); // 방문 정보 칸도 읽힌다
  });

  test('찜 주소에는 로그인 토큰을 붙이고, 응답에서 번호만 꺼낸다', () async {
    late http.BaseRequest seen;
    final api = ApiClient(
      baseUrl: 'http://api',
      tokenProvider: () => 'tok',
      client: MockClient((req) async {
        seen = req;
        return jsonResponse([spotJson(id: 3), spotJson(id: 1)]);
      }),
    );
    expect(await api.getFavoriteIds(), [3, 1]);
    expect(seen.headers['Authorization'], 'Bearer tok');
    expect(seen.url.path, '/me/favorites');
  });

  test('찜 추가는 POST 본문에 spot_id, 삭제는 DELETE 와 204', () async {
    final log = <String>[];
    final api = ApiClient(
      baseUrl: 'http://api',
      client: MockClient((req) async {
        log.add('${req.method} ${req.url.path} ${req.body}');
        return req.method == 'DELETE' ? http.Response('', 204) : jsonResponse({'spot_id': 7}, 201);
      }),
    );
    await api.addFavorite(7);
    await api.removeFavorite(7);
    expect(log, ['POST /me/favorites {"spot_id":7}', 'DELETE /me/favorites/7 ']);
  });

  test('서버 오류는 detail 문구를 담은 ApiException, 연결 실패도 앱이 죽지 않게 ApiException', () async {
    final failing = ApiClient(
      baseUrl: 'http://api',
      client: MockClient((req) async => jsonResponse({'detail': '관광지를 찾을 수 없습니다.'}, 404)),
    );
    await expectLater(
      failing.addFavorite(999),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404).having((e) => e.message, 'msg', '관광지를 찾을 수 없습니다.')),
    );
    final offline = ApiClient(baseUrl: 'http://api', client: MockClient((req) async => throw Exception('끊김')));
    await expectLater(offline.getAllSpots(), throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', isNull)));
  });
}
