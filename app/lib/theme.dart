import 'package:flutter/material.dart';

import 'scene_data.dart';

/// 디자인 토큰(docs/design.md "장면 따라 제주"). 웹 시안(scene-jeju.html)의 :root 색과 같은 값입니다.
/// 색은 이 파일에서만 정의하고, 화면에서는 AppColors.xxx 로 꺼내 씁니다.
class AppColors {
  static const bg = Color(0xFFFFFFFF); // 페이지 바탕(흰 문서)
  static const soft = Color(0xFFF6F6F4); // 옅은 회색 상자
  static const ink = Color(0xFF1C1C1C); // 본문 글자
  static const muted = Color(0xFF6B6B68); // 보조 글자
  static const line = Color(0xFFE4E4E0); // 테두리
  static const tabOn = Color(0xFFECECEA); // 고른 탭 바탕

  static const route = Color(0xFFD9772E); // 코스 선 · 강조(감귤)
  static const heart = Color(0xFFD9484C); // 하트
  static const danger = Color(0xFFC62828); // 출입 안내(빨간 글씨)

  static const sea = Color(0xFF3F8FB8);
  static const seaSoft = Color(0xFFE4EFF5);
  static const oreum = Color(0xFF5A8F48);
  static const oreumSoft = Color(0xFFE8F0E3);
  static const field = Color(0xFFB88A2A);
  static const fieldSoft = Color(0xFFF5EEDB);
  static const cone = Color(0xFF8A5A3B); // 오름(작은 화산)
  static const coneSoft = Color(0xFFF3E6DC);
  static const tangerine = Color(0xFFD9772E);
  static const tangerineSoft = Color(0xFFF8E9DC);
}

/// 색 계열(Tone) → (진한 색, 옅은 색)
(Color, Color) toneColor(Tone tone) => switch (tone) {
      Tone.sea => (AppColors.sea, AppColors.seaSoft),
      Tone.oreum => (AppColors.oreum, AppColors.oreumSoft),
      Tone.cone => (AppColors.cone, AppColors.coneSoft),
      Tone.field => (AppColors.field, AppColors.fieldSoft),
      Tone.tangerine => (AppColors.tangerine, AppColors.tangerineSoft),
    };

/// 풍경 이름(바다·산·오름·들·기타) → 색. 모르는 값은 기타와 같은 감귤색.
(Color, Color) sceneryColor(String? scenery) => toneColor(sceneries[scenery] ?? Tone.tangerine);

class AppRadius {
  static const double card = 14;
  static const double box = 10;
  static const double pill = 999;
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.route, brightness: Brightness.light).copyWith(
    primary: AppColors.route,
    secondary: AppColors.sea,
    surface: AppColors.bg,
    onSurface: AppColors.ink,
    outline: AppColors.line,
  );
  const pill = StadiumBorder();
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    // 글꼴은 앱에 함께 넣은 Pretendard 를 씁니다. (pubspec.yaml 의 fonts)
    // textTheme 은 따로 주지 않습니다. Typography.xxx 를 넣으면 Roboto 가 fontFamily 를 덮어써 한글 너비가 틀어집니다.
    fontFamily: 'Pretendard',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: AppColors.line)),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
    cardTheme: CardThemeData(
      color: AppColors.bg,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        backgroundColor: const WidgetStatePropertyAll(AppColors.ink),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColors.line)),
        foregroundColor: const WidgetStatePropertyAll(AppColors.ink),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
      ),
    ),
    chipTheme: const ChipThemeData(
      shape: StadiumBorder(side: BorderSide(color: AppColors.line)),
      backgroundColor: AppColors.bg,
      selectedColor: AppColors.ink,
      // 칩 글자 스타일에는 글꼴과 크기를 꼭 함께 적습니다(웹 실행에서 한글이 잘리지 않게).
      labelStyle: TextStyle(fontFamily: 'Pretendard', fontSize: 14, color: AppColors.ink),
      secondaryLabelStyle: TextStyle(fontFamily: 'Pretendard', fontSize: 14, color: Colors.white),
      showCheckmark: false,
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
      tilePadding: EdgeInsets.symmetric(horizontal: 12),
      childrenPadding: EdgeInsets.fromLTRB(12, 0, 12, 12),
      expandedAlignment: Alignment.centerLeft,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.bg,
      indicatorColor: AppColors.tabOn,
      labelTextStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: 'Pretendard', fontSize: 12)),
    ),
  );
}
