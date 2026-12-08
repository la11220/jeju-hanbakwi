import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/models/spot.dart';
import 'package:jeju_hanbakwi/scene_data.dart';
import 'package:jeju_hanbakwi/storage/local_marks.dart';
import 'package:jeju_hanbakwi/theme.dart';

import 'controllers_test.dart' show FakeAuth;
import 'support.dart';

/// 화면 테스트: 서버 대신 FakeApi 를 넣고 탭을 오가며 웹 시안과 같은 흐름이 되는지 봅니다.
void main() {
  Future<FakeApi> pumpApp(WidgetTester tester, {FakeApi? api, MemoryMarks? store}) async {
    // 긴 화면도 스크롤 없이 한 번에 보이게 화면을 길게 잡습니다.
    tester.view.physicalSize = const Size(900, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = api ?? FakeApi();
    await tester.pumpWidget(JejuApp(api: fake, auth: FakeAuth(false), store: store ?? MemoryMarks()));
    await tester.pumpAndSettle();
    return fake;
  }

  Future<void> goTab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await tester.pumpAndSettle();
  }

  testWidgets('홈: 귤복이 인사와 제주 소개, 서버 없이도 보인다', (tester) async {
    await pumpApp(tester, api: FakeApi(failSpots: true));
    expect(find.text('내가 제주를 알려줄게.'), findsOneWidget);
    expect(find.text('제주는 이런 곳이에요'), findsOneWidget);
    expect(find.text('제주는요'), findsOneWidget); // 한라산 등 여섯 주제는 '제주는요' 안에 묶입니다
  });

  testWidgets('홈: 주제 버튼을 누르면 설명이 바뀌고, 제주 팁에 탐나는전이 보인다', (tester) async {
    await pumpApp(tester, api: FakeApi(failSpots: true));
    expect(find.text('옷차림'), findsOneWidget); // 처음은 '지금 제주'
    await tester.ensureVisible(find.text('제주 팁'));
    await tester.tap(find.text('제주 팁'));
    await tester.pumpAndSettle();
    expect(find.text('탐나는전'), findsOneWidget);
    expect(find.text('옷차림'), findsNothing);
    await tester.tap(find.text('제주는요'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, '한라산'));
    await tester.pumpAndSettle();
    expect(find.text('정상 코스'), findsOneWidget);
  });

  testWidgets('작품: 묶음별 작품과 촬영지 수, 누르면 풍경 탭에서 그 작품만', (tester) async {
    await pumpApp(tester);
    await goTab(tester, '작품');
    expect(find.text('《폭싹 속았수다》'), findsOneWidget);
    expect(find.text('제주 촬영지 2곳 보기 →'), findsOneWidget); // 성산일출봉 · 김녕해변
    // 같은 묶음('넷플릭스에서 볼 수 있는 작품')의 블루스와 삼달리 카드 띠 색이 묶음 색(oreum)으로 같다
    Color stripeColorOf(String title) {
      final row = find.ancestor(of: find.text(title), matching: find.byType(Row)).first;
      return tester.widget<Container>(find.descendant(of: row, matching: find.byType(Container)).first).color!;
    }
    expect(stripeColorOf('《폭싹 속았수다》'), toneColor(Tone.tangerine).$1);
    expect(stripeColorOf('《수리남》'), toneColor(Tone.tangerine).$1);
    expect(stripeColorOf('《우리들의 블루스》'), toneColor(Tone.oreum).$1);
    expect(stripeColorOf('《웰컴투 삼달리》'), toneColor(Tone.oreum).$1);
    await tester.tap(find.text('제주 촬영지 1곳 보기 →').last); // 웰컴투 삼달리 (블루스도 1곳이라 마지막 카드)
    await tester.pumpAndSettle();
    // 풍경 기본값이 '전체'라서 작품 카드에서 와도 풍경은 그대로 '전체'로 남습니다.
    expect(find.text('전체 · 1곳'), findsOneWidget);
    expect(find.text('오조포구'), findsOneWidget);
    expect(find.text('김녕해변'), findsNothing);
  });

  testWidgets('풍경: 칩으로 거르고, 없는 조합은 귤복이 안내와 "전체 보기"', (tester) async {
    await pumpApp(tester);
    await goTab(tester, '풍경');
    expect(find.textContaining('전체 · '), findsOneWidget); // 처음 열면 풍경 '전체'
    await tester.tap(find.widgetWithText(InkWell, '바다'));
    await tester.pumpAndSettle();
    expect(find.text('바다 · 2곳'), findsOneWidget);
    expect(find.text('2화'), findsNothing); // 산인 성산일출봉은 바다 칩에서 안 보임
    expect(find.text('회차 확인 중'), findsNothing);

    // 작품 칩은 풍경 화면에서 뺐으므로, 없는 검색어로 빈 결과를 만듭니다
    await tester.enterText(find.byType(TextField), 'zzzz없는검색');
    await tester.pumpAndSettle();
    expect(find.text('아직 이 조합은 없어요'), findsOneWidget);
    await tester.tap(find.text('전체 보기'));
    await tester.pumpAndSettle();
    expect(find.text('바다 · 2곳'), findsOneWidget);
  });

  testWidgets('풍경 카드: 줄거리는 접혀 있고 눌러야 보인다, 방문 정보도 접힘', (tester) async {
    await pumpApp(tester);
    await goTab(tester, '풍경');
    await tester.tap(find.widgetWithText(InkWell, '산'));
    await tester.pumpAndSettle();
    expect(find.text('애순과 관식의 어린 시절 장면.'), findsNothing);
    await tester.tap(find.textContaining('어떤 장면인지 보기', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('애순과 관식의 어린 시절 장면.'), findsOneWidget);
    expect(find.text('방문 정보 확인 · 2026-12-01'), findsOneWidget);
    expect(find.text('무료 주차장'), findsNothing);
    await tester.tap(find.text('방문 정보'));
    await tester.pumpAndSettle();
    expect(find.text('무료 주차장'), findsOneWidget);
    expect(find.text('자료 없음'), findsOneWidget); // 휴무 칸이 비어 있음
  });

  testWidgets('동선: 지역 코스 순서와 이동 줄, 지역 버튼으로 바꾸기', (tester) async {
    await pumpApp(tester);
    await goTab(tester, '동선');
    // 서버 촬영지 수(3곳)가 안내의 단계 수(8)와 달라 이동 시간은 숨기고 하루 코스로 둔다
    expect(find.text('서귀포시 동쪽 하루 코스'), findsOneWidget);
    expect(find.textContaining('STEP 1 · 성산읍'), findsOneWidget);
    expect(find.textContaining('(추정)'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, '제주시 동쪽 1곳'));
    await tester.pumpAndSettle();
    expect(find.text('제주시 동쪽 하루 코스'), findsOneWidget);
    expect(find.text('김녕해변'), findsOneWidget);
  });

  testWidgets('동선: 촬영지가 안내와 같으면 이동 줄과 날 나누기, 출입 안내·표시도 보인다', (tester) async {
    // 서귀포시 서쪽 6곳 = 웹 시안의 2일 코스
    const names = ['신도포구', '용머리해안', '송악산 둘레길', '가파도', '새연교', '서귀포 치유의 숲'];
    final spots = [
      for (var i = 0; i < names.length; i++)
        Spot.fromJson({
          ...spotJson(id: 100 + i, title: names[i], area: '서귀포시 서쪽', category: '바다'),
          if (i == 0) ...{'entry_notice': '배가 쉬는 날이 있어요', 'pet_ok': true, 'barrier_free': true, 'barrier_free_note': '경사로가 가팔라요.'},
        }),
    ];
    await pumpApp(tester, api: FakeApi(spots: spots));
    await goTab(tester, '동선');
    await tester.tap(find.widgetWithText(ChoiceChip, '서귀포시 서쪽 6곳'));
    await tester.pumpAndSettle();
    expect(find.text('서귀포시 서쪽 2일 코스'), findsOneWidget);
    expect(find.textContaining('1일째 · STEP 1 · 09:00'), findsOneWidget);
    expect(find.text('서귀포 시내 → 신도포구 · 차량 45~60분 (추정) · 잔잔한 오전 바다'), findsOneWidget);
    expect(find.text('[배가 쉬는 날이 있어요]'), findsOneWidget);
    expect(find.text('강아지 동반가능'), findsOneWidget);
    expect(find.text('무장애 · 경사로가 가팔라요.'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('2일째 · STEP 6'), 500);
    expect(find.textContaining('서귀포 시내 → 서귀포 치유의 숲'), findsOneWidget); // 새 날은 그날 출발지에서
  });

  testWidgets('하트 → 마이페이지 목록과 탭 숫자, 코스에서 보기로 동선 이동', (tester) async {
    final store = MemoryMarks();
    await pumpApp(tester, store: store);
    await goTab(tester, '마이페이지');
    expect(find.text('아직 하트를 누른 촬영지가 없어요.\n촬영지 카드의 하트 버튼을 눌러 보세요.'), findsOneWidget);

    await goTab(tester, '풍경');
    await tester.tap(find.byTooltip('오조포구 하트 누르기'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('오조포구 하트 빼기'), findsOneWidget);
    expect(store.data[LocalMarks.likedKey], {15});

    await goTab(tester, '마이페이지');
    expect(find.text('오조포구'), findsOneWidget);
    expect(find.descendant(of: find.byType(Badge), matching: find.text('1')), findsWidgets);
    await tester.tap(find.text('코스에서 보기 →'));
    await tester.pumpAndSettle();
    expect(find.text('서귀포시 동쪽 하루 코스'), findsOneWidget);
  });

  testWidgets('서버가 꺼져 있으면 "다시 시도", 켜진 뒤 누르면 목록이 나온다', (tester) async {
    final api = FakeApi(failSpots: true);
    await pumpApp(tester, api: api);
    await goTab(tester, '풍경');
    expect(find.text('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
    api.failSpots = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, '바다'));
    await tester.pumpAndSettle();
    expect(find.text('바다 · 2곳'), findsOneWidget);
  });
}
