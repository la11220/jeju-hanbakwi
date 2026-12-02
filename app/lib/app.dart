import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'app_scope.dart';
import 'auth/auth_service.dart';
import 'brand.dart';
import 'controllers/marks_controller.dart';
import 'controllers/shell_controller.dart';
import 'controllers/spots_controller.dart';
import 'screens/home_shell.dart';
import 'storage/local_marks.dart';
import 'theme.dart';

/// 앱의 뿌리. api · auth · 저장소를 밖에서 받으므로 테스트에서 가짜를 넣을 수 있습니다.
class JejuApp extends StatefulWidget {
  const JejuApp({super.key, required this.api, required this.auth, required this.store});
  final ApiClient api;
  final AuthService auth;
  final LocalMarks store;

  @override
  State<JejuApp> createState() => _JejuAppState();
}

class _JejuAppState extends State<JejuApp> {
  late final ShellController _shell = ShellController();
  late final SpotsController _spots = SpotsController(api: widget.api);
  late final MarksController _marks = MarksController(api: widget.api, auth: widget.auth, store: widget.store);

  @override
  void initState() {
    super.initState();
    // 촬영지와 하트·북마크를 앱을 켤 때 한 번 불러옵니다. (실패해도 앱은 그대로, 화면이 "다시 시도"를 보여 줌)
    _spots.load();
    _marks.init();
  }

  @override
  void dispose() {
    _marks.dispose();
    _spots.dispose();
    _shell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: widget.api,
      auth: widget.auth,
      spots: _spots,
      marks: _marks,
      shell: _shell,
      child: MaterialApp(
        title: Brand.name,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeShell(),
      ),
    );
  }
}
