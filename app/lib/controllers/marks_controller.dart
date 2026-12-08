import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../auth/auth_service.dart';
import '../storage/local_marks.dart';
import 'safe_notifier.dart';

/// 하트 = 마음에 든 곳, 북마크 = 가 볼 곳. 따로 저장하고 마이페이지에서도 따로 보여 줍니다.
///
/// - 하트: 익명 로그인이 되면 서버 찜(`/me/favorites`)에 저장, 아니면 이 기기에만 저장
/// - 북마크: 늘 이 기기에만 저장 (웹과 같은 규칙)
class MarksController extends ChangeNotifier with SafeNotifier {
  MarksController({required this.api, required this.auth, required this.store}) {
    auth.addListener(_onAuthChanged);
  }

  final ApiClient api;
  final AuthService auth;
  final LocalMarks store;

  Set<int> liked = {};
  Set<int> marked = {};

  /// 내 동선: 촬영지를 넣은 순서대로. 이 기기에만 저장합니다(웹과 같은 규칙).
  Set<int> route = {};

  /// true 면 하트가 서버에 저장되는 중(서버와 맞춘 상태), false 면 이 기기에만.
  bool serverMode = false;

  /// 같은 촬영지의 요청이 끝나기 전에 또 누르면 무시합니다(요청이 엇갈려 값이 꼬이지 않게).
  final _busy = <int>{};

  /// 앱을 켤 때 한 번: 기기에 저장해 둔 값을 읽고, 로그인돼 있으면 서버와 맞춥니다.
  Future<void> init() async {
    liked = await store.read(LocalMarks.likedKey);
    marked = await store.read(LocalMarks.markedKey);
    route = await store.read(LocalMarks.routeKey);
    notifyListeners();
    await syncLikes();
  }

  void _onAuthChanged() {
    if (auth.loggedIn && !serverMode) syncLikes();
  }

  /// 서버 찜과 맞춥니다. 서버에 연결되기 전에 이 기기에서 누른 하트는 서버로 올립니다.
  Future<void> syncLikes() async {
    if (!auth.loggedIn) return;
    try {
      final server = (await api.getFavoriteIds()).toSet();
      for (final id in liked.difference(server)) {
        try {
          await api.addFavorite(id);
          server.add(id);
        } on ApiException {
          // 서버에서 지워진 촬영지(404) 등은 올리지 않고 버립니다.
        }
      }
      if (isDisposed) return;
      liked = server;
      serverMode = true;
      await store.write(LocalMarks.likedKey, liked);
    } on ApiException {
      serverMode = false;
    }
    notifyListeners();
  }

  bool isLiked(int id) => liked.contains(id);
  bool isMarked(int id) => marked.contains(id);

  /// 하트한 곳과 북마크한 곳을 합친 수(마이페이지 탭의 숫자). [known] 은 지금 목록에 있는 촬영지 번호.
  int countIn(Iterable<int> known) => known.where((id) => liked.contains(id) || marked.contains(id)).length;

  /// 하트 누르기/빼기. 먼저 바꿔 보여 주고(빠르게 느껴지게), 서버 저장이 실패하면 되돌린 뒤 false.
  Future<bool> toggleLike(int id) async {
    if (!_busy.add(id)) return true;
    try {
      final on = !liked.contains(id);
      await _apply(LocalMarks.likedKey, liked, id, on);
      if (!serverMode) return true;
      try {
        on ? await api.addFavorite(id) : await api.removeFavorite(id);
        return true;
      } on ApiException {
        await _apply(LocalMarks.likedKey, liked, id, !on);
        return false;
      }
    } finally {
      _busy.remove(id);
    }
  }

  /// 북마크하기/빼기. 기기에만 저장합니다.
  Future<void> toggleMark(int id) => _apply(LocalMarks.markedKey, marked, id, !marked.contains(id));

  /// 내 동선에 넣기/빼기. 넣은 순서가 코스 순서가 됩니다.
  bool inRoute(int id) => route.contains(id);
  Future<void> toggleRoute(int id) => _apply(LocalMarks.routeKey, route, id, !route.contains(id));

  Future<void> _apply(String key, Set<int> set, int id, bool on) async {
    on ? set.add(id) : set.remove(id);
    notifyListeners();
    await store.write(key, set);
  }

  @override
  void dispose() {
    auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
