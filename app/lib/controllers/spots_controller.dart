import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../scene.dart';
import 'safe_notifier.dart';

/// 서버에서 받은 촬영지 목록. 동선 · 풍경 · 마이페이지 · 작품 화면이 같은 목록을 봅니다.
/// 촬영지가 수십 곳이라 앱을 켤 때 한 번 받아 두고, 화면에서 거릅니다(웹과 같은 방식).
class SpotsController extends ChangeNotifier with SafeNotifier {
  SpotsController({required this.api});

  final ApiClient api;

  List<SceneSpot> spots = [];
  bool loading = false;
  String? error;

  /// 한 번이라도 받아 왔는지. 화면은 이 값으로 "불러오는 중"과 "결과 없음"을 가립니다.
  bool loaded = false;

  /// 요청 순번. "다시 시도"를 여러 번 눌러도 마지막 응답만 씁니다.
  int _requestId = 0;

  Future<void> load() async {
    final id = ++_requestId;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final fetched = toSceneSpots(await api.getAllSpots());
      if (isDisposed || id != _requestId) return;
      spots = fetched;
      loaded = true;
    } on ApiException catch (e) {
      if (isDisposed || id != _requestId) return;
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  SceneSpot? byId(int id) => spots.where((s) => s.id == id).firstOrNull;
}
