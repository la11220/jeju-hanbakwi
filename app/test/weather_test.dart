import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/storage/local_marks.dart';

import 'controllers_test.dart' show FakeAuth;
import 'support.dart';

void main() {
  test('날씨 응답을 모델로 읽는다 (지역 · 오늘/내일 · 특보)', () {
    final w = sampleWeather();
    expect(w.areas.map((a) => a.area), ['제주시', '서귀포시']);
    expect(w.areas.first.days.first.icon, 'sun');
    expect(w.areas.first.days.last.rainProb, 70);
    expect(w.kmaOk, isTrue);
    expect(w.kmaAlerts.single.level, '주의보');
  });

  testWidgets('홈: 날씨가 오면 지역별 오늘·내일과 특보 제목을 보여 준다', (tester) async {
    tester.view.physicalSize = const Size(900, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = FakeApi()..failWeather = false;
    await tester.pumpWidget(JejuApp(api: api, auth: FakeAuth(false), store: MemoryMarks()));
    await tester.pumpAndSettle();
    expect(find.text('제주 날씨'), findsOneWidget);
    expect(find.text('오늘 · 맑음'), findsNWidgets(2)); // 제주시 · 서귀포시
    expect(find.text('[기상특보] 기상청 발표 · 제주 1건'), findsOneWidget);
  });
}
