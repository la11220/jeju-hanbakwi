import 'package:flutter/foundation.dart';

import '../scene.dart';

/// 하단 탭의 순서. 웹 시안의 화면(view) 이름과 같습니다.
enum AppTab { works, route, home, scenery, my }

/// 탭 이동과 탭 사이에 넘기는 고른 값(풍경 · 작품 · 지역)을 맡는 작은 컨트롤러.
/// 예: 작품 카드의 "촬영지 보기" → 풍경 탭으로 가면서 작품을 골라 둠
class ShellController extends ChangeNotifier {
  AppTab tab = AppTab.home;
  String scenery = allSceneries;
  String work = allWorks;
  String mood = allMoods;
  String area = 'seogwipo-east';
  /// 풍경 목록 보기: true = 바둑식(카드 격자, 기본), false = 나열식(한 줄에 하나)
  bool gridView = true;

  void goTab(AppTab next) {
    tab = next;
    notifyListeners();
  }

  void selectScenery(String value) {
    scenery = value;
    notifyListeners();
  }

  void selectWork(String value) {
    work = value;
    notifyListeners();
  }

  void selectMood(String value) {
    mood = value;
    notifyListeners();
  }

  void selectGridView(bool value) {
    gridView = value;
    notifyListeners();
  }

  void selectArea(String value) {
    area = value;
    notifyListeners();
  }

  /// 작품 카드 → 그 작품의 촬영지가 있는 풍경으로 맞춰 풍경 탭 열기
  void goWork(String workKey, List<SceneSpot> spots) {
    work = workKey;
    scenery = sceneryForWork(spots, work: workKey, current: scenery);
    tab = AppTab.scenery;
    notifyListeners();
  }

  /// 촬영지 카드의 "코스에서 보기" → 그 지역을 골라 동선 탭 열기
  void goCourse(String areaKey) {
    area = areaKey;
    tab = AppTab.route;
    notifyListeners();
  }
}
