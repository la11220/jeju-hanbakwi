import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';

/// 로그인 상태를 들고 있는 곳. Supabase 는 "로그인"에만 씁니다(데이터는 전부 API 서버를 거칩니다).
///
/// 웹(my-jeju)과 같이 **구글 로그인 화면 없이 익명 로그인**만 합니다.
/// 앱을 처음 켜면 "이 기기의 사용자"를 하나 만들고, 하트를 그 사용자의 찜으로 서버에 저장합니다.
/// 세션은 supabase_flutter 가 기기에 보관하고 토큰도 알아서 새로 받습니다.
class AuthService extends ChangeNotifier {
  AuthService({required this.configured});

  /// 설정 값이 없는 상태(테스트나 env.json 을 비워 둔 경우)용. 하트는 기기에만 저장됩니다.
  AuthService.disabled() : configured = false;

  final bool configured;
  Session? _session;
  StreamSubscription<AuthState>? _subscription;

  bool get loggedIn => _session != null;

  /// API 요청의 `Authorization: Bearer` 에 넣을 토큰.
  String? get accessToken => _session?.accessToken;

  /// Supabase.initialize 가 끝난 뒤에 불러 주세요. 세션이 없으면 익명 사용자를 만듭니다.
  Future<void> start() async {
    if (!configured) return;
    final auth = Supabase.instance.client.auth;
    _session = auth.currentSession;
    // 토큰 갱신이 일어날 때마다 세션이 바뀝니다.
    _subscription = auth.onAuthStateChange.listen(
      (data) {
        _session = data.session;
        notifyListeners();
      },
      // 오프라인이면 토큰 갱신 실패가 이 스트림으로 옵니다. 다음 갱신 때 다시 시도되므로 넘깁니다.
      onError: (_) {},
    );
    if (_session == null) {
      try {
        // Supabase 대시보드 > Authentication > Sign In / Providers 에서 Anonymous sign-ins 를 켜야 합니다.
        final res = await auth.signInAnonymously();
        _session = res.session;
        notifyListeners();
      } catch (_) {
        // 익명 로그인이 꺼져 있거나 오프라인이면 하트를 기기에만 저장합니다(앱은 그대로 씁니다).
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// main.dart 에서 한 번 부르는 준비 함수.
Future<AuthService> createAuthService() async {
  if (Config.hasSupabase) {
    // 패키지 최신 버전은 anonKey 대신 publishableKey 라는 이름을 씁니다(같은 공개 키 자리).
    await Supabase.initialize(url: Config.supabaseUrl, publishableKey: Config.supabaseAnonKey);
  }
  final auth = AuthService(configured: Config.hasSupabase);
  // 익명 가입을 기다리느라 첫 화면이 늦게 뜨지 않게 기다리지 않습니다. 끝나면 알림으로 하트를 맞춥니다.
  unawaited(auth.start());
  return auth;
}
