import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/shell_controller.dart';
import '../theme.dart';
import '../widgets/gyul.dart';
import 'home_screen.dart';
import 'my_screen.dart';
import 'route_screen.dart';
import 'scenery_screen.dart';
import 'works_screen.dart';

/// 앱의 뼈대: 위쪽 로고(누르면 홈) + 아래쪽 탭 5개(홈 · 작품 · 동선 · 풍경 · 마이페이지).
/// 웹은 홈을 로고로만 가지만, 앱은 손가락으로 오가기 쉽게 홈도 탭에 넣었습니다.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  // 탭 순서는 웹 시안과 같습니다: 작품 · 동선 · 홈 · 풍경 · 마이페이지 (AppTab 순서와 맞춰 둡니다)
  static const _pages = <Widget>[WorksScreen(), RouteScreen(), HomeScreen(), SceneryScreen(), MyScreen()];

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final shell = scope.shell;
    return ListenableBuilder(
      listenable: shell,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          titleSpacing: 8,
          title: InkWell(
            onTap: () => shell.goTab(AppTab.home),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Gyul(size: 30, label: '홈으로'),
                SizedBox(width: 8),
                Text(Brand.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              ]),
            ),
          ),
        ),
        // 탭을 오가도 스크롤 위치·접은 상자가 그대로 남도록 IndexedStack 으로 모두 들고 있습니다.
        // 뒤에 제주 수채화 지도를 깔고, 그 위에 화면을 올립니다(웹 시안의 하단 지도 배경과 같은 그림).
        // 그림은 폭에 맞춰 잘리지 않게 두고, 흰 막(70%)으로 글자 대비를 확보합니다.
        body: Stack(fit: StackFit.expand, children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: IgnorePointer(
              child: AspectRatio(
                aspectRatio: 1376 / 768,
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset('assets/img/jeju-map-bg.webp', fit: BoxFit.fill),
                  ColoredBox(color: AppColors.bg.withValues(alpha: 0.7)),
                ]),
              ),
            ),
          ),
          IndexedStack(index: shell.tab.index, children: _pages),
        ]),
        bottomNavigationBar: ListenableBuilder(
          listenable: Listenable.merge([scope.marks, scope.spots]),
          builder: (context, _) {
            // 마이페이지 탭 위의 숫자: 지금 목록에 있는 촬영지 가운데 하트나 북마크한 곳의 수
            final count = scope.marks.countIn(scope.spots.spots.map((s) => s.id));
            return NavigationBar(
              selectedIndex: shell.tab.index,
              onDestinationSelected: (i) => shell.goTab(AppTab.values[i]),
              destinations: [
                const NavigationDestination(icon: Icon(Icons.movie_outlined), selectedIcon: Icon(Icons.movie), label: '작품'),
                const NavigationDestination(icon: Icon(Icons.route_outlined), selectedIcon: Icon(Icons.route), label: '동선'),
                const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '홈'),
                const NavigationDestination(icon: Icon(Icons.landscape_outlined), selectedIcon: Icon(Icons.landscape), label: '풍경'),
                NavigationDestination(
                  icon: Badge(isLabelVisible: count > 0, label: Text('$count'), child: const Icon(Icons.person_outline)),
                  selectedIcon: Badge(isLabelVisible: count > 0, label: Text('$count'), child: const Icon(Icons.person)),
                  label: '마이페이지',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
