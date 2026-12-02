import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'auth/auth_service.dart';
import 'controllers/marks_controller.dart';
import 'controllers/shell_controller.dart';
import 'controllers/spots_controller.dart';

/// 화면 어디서든 촬영지 목록 · 하트/북마크 · 탭 컨트롤러를 꺼내 쓰게 해 주는 통로.
/// (provider 같은 패키지 없이 Flutter 기본 InheritedWidget 만 씁니다.)
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.api,
    required this.auth,
    required this.spots,
    required this.marks,
    required this.shell,
    required super.child,
  });

  final ApiClient api;
  final AuthService auth;
  final SpotsController spots;
  final MarksController marks;
  final ShellController shell;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 가 위젯 트리에 없어요.');
    return scope!;
  }

  // 안에 든 객체들은 바뀌지 않으므로 다시 그릴 필요가 없습니다.
  // (값이 바뀌는 것은 각 컨트롤러를 ListenableBuilder 로 듣습니다)
  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
