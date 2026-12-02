import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/auth/auth_service.dart';
import 'package:jeju_hanbakwi/controllers/marks_controller.dart';
import 'package:jeju_hanbakwi/controllers/shell_controller.dart';
import 'package:jeju_hanbakwi/controllers/spots_controller.dart';
import 'package:jeju_hanbakwi/scene.dart';
import 'package:jeju_hanbakwi/storage/local_marks.dart';

import 'support.dart';

/// 로그인된 것처럼 보이게 하는 가짜 로그인(토큰만 있음)
class FakeAuth extends AuthService {
  FakeAuth(this._loggedIn) : super(configured: false);
  bool _loggedIn;

  @override
  bool get loggedIn => _loggedIn;

  @override
  String? get accessToken => _loggedIn ? 'tok' : null;

  void login() {
    _loggedIn = true;
    notifyListeners();
  }
}

void main() {
  group('SpotsController', () {
    test('불러오면 화면 촬영지로 바꿔 들고 있는다', () async {
      final c = SpotsController(api: FakeApi());
      await c.load();
      expect(c.loaded, isTrue);
      expect(c.error, isNull);
      expect(c.spots.map((s) => s.name), contains('오조포구'));
      expect(c.byId(15)?.work, '삼달리');
    });

    test('서버가 꺼져 있으면 오류 문구, 다시 시도하면 받아 온다', () async {
      final api = FakeApi(failSpots: true);
      final c = SpotsController(api: api);
      await c.load();
      expect(c.loaded, isFalse);
      expect(c.error, contains('서버에 연결할 수 없어요'));
      api.failSpots = false;
      await c.load();
      expect(c.loaded, isTrue);
      expect(c.error, isNull);
    });
  });

  group('MarksController', () {
    test('로그인 전: 하트·북마크 모두 기기에만 저장한다', () async {
      final store = MemoryMarks();
      final api = FakeApi();
      final c = MarksController(api: api, auth: FakeAuth(false), store: store);
      await c.init();
      expect(c.serverMode, isFalse);
      expect(await c.toggleLike(14), isTrue);
      await c.toggleMark(15);
      expect(c.isLiked(14), isTrue);
      expect(c.isMarked(15), isTrue);
      expect(store.data[LocalMarks.likedKey], {14});
      expect(store.data[LocalMarks.markedKey], {15});
      expect(api.calls.where((x) => x.startsWith('add')), isEmpty); // 서버로 가지 않음
    });

    test('로그인되면 서버 찜과 맞추고, 기기에만 있던 하트는 서버로 올린다', () async {
      final api = FakeApi(favorites: {2});
      final c = MarksController(api: api, auth: FakeAuth(true), store: MemoryMarks({LocalMarks.likedKey: {14}}));
      await c.init();
      expect(c.serverMode, isTrue);
      expect(c.liked, {2, 14});
      expect(api.favorites, {2, 14});
    });

    test('나중에 로그인돼도(익명 가입이 늦게 끝나도) 서버와 맞춘다', () async {
      final auth = FakeAuth(false);
      final api = FakeApi(favorites: {12});
      final c = MarksController(api: api, auth: auth, store: MemoryMarks());
      await c.init();
      expect(c.serverMode, isFalse);
      auth.login();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.serverMode, isTrue);
      expect(c.liked, {12});
    });

    test('서버 모드에서 하트 저장이 실패하면 되돌리고 false', () async {
      final api = FakeApi(favorites: {});
      final c = MarksController(api: api, auth: FakeAuth(true), store: MemoryMarks());
      await c.init();
      api.failFavorites = true;
      expect(await c.toggleLike(14), isFalse);
      expect(c.isLiked(14), isFalse);
      api.failFavorites = false;
      expect(await c.toggleLike(14), isTrue);
      expect(api.favorites, {14});
      expect(await c.toggleLike(14), isTrue); // 다시 누르면 빼기
      expect(api.favorites, isEmpty);
    });

    test('북마크는 서버 모드여도 서버로 보내지 않는다', () async {
      final api = FakeApi(favorites: {});
      final c = MarksController(api: api, auth: FakeAuth(true), store: MemoryMarks());
      await c.init();
      await c.toggleMark(15);
      expect(c.isMarked(15), isTrue);
      expect(api.calls.where((x) => x.contains('15')), isEmpty);
    });

    test('마이페이지 숫자는 지금 목록에 있는 촬영지만 센다', () async {
      final c = MarksController(
          api: FakeApi(), auth: FakeAuth(false), store: MemoryMarks({LocalMarks.likedKey: {14, 999}, LocalMarks.markedKey: {14, 15}}));
      await c.init();
      expect(c.countIn([14, 15, 12]), 2);
    });
  });

  group('ShellController', () {
    test('작품 카드 → 풍경 탭, 그 작품이 있는 풍경으로 맞춘다', () {
      final shell = ShellController()..scenery = '산';
      shell.goWork('삼달리', toSceneSpots(sampleSpots()));
      expect(shell.tab, AppTab.scenery);
      expect(shell.work, '삼달리');
      expect(shell.scenery, '바다');
    });

    test('코스에서 보기 → 동선 탭과 지역', () {
      final shell = ShellController()..goCourse('jeju-east');
      expect(shell.tab, AppTab.route);
      expect(shell.area, 'jeju-east');
    });
  });
}
