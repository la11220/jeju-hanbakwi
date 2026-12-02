import 'package:flutter/material.dart';

import '../brand.dart';
import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';
import '../widgets/gyul.dart';
import '../widgets/state_views.dart';

/// 홈: 계절 그림 위의 귤복이 인사 + "제주는 이런 곳이에요". 서버 없이도 그대로 보입니다.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.now});

  /// 오늘 날짜. 테스트에서 계절을 고정하려고 밖에서 넣을 수 있게 했습니다.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final month = (now ?? DateTime.now()).month;
    final season = seasons[seasonOf(month)]!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CenteredBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Greeting(season: season, month: month),
              const SizedBox(height: 24),
              const Text('제주는 이런 곳이에요', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              _Fact(title: '지금 제주 · ${season.name}', body: season.note, highlight: true),
              for (final (title, body) in jejuFacts) _Fact(title: title, body: body),
              const SizedBox(height: 20),
              // 웹의 바닥글: 자료 출처와 확인 방법
              Text('정보 기준일: $infoDate', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              for (final n in Brand.notices)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(n, style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.season, required this.month});
  final Season season;
  final int month;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: SizedBox(
        height: 300,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 계절 수채화(assets/img/season-*.webp). 못 불러오면 옅은 하늘색 바탕만 둡니다.
            Image.asset(
              'assets/img/season-${season.key}.webp',
              fit: BoxFit.cover,
              alignment: Alignment(0, season.alignY),
              semanticLabel: '${season.name} 제주 — ${season.alt}',
              errorBuilder: (context, error, stack) => Container(color: AppColors.seaSoft),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: _Pill(text: '$month월 · ${season.name} 제주'),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 14,
              child: Column(
                children: [
                  _Pill(text: Brand.speech, big: true),
                  const SizedBox(height: 6),
                  const Gyul(size: 96),
                  const SizedBox(height: 6),
                  _Pill(text: '${Brand.mascot} · ${Brand.mascotRole}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.big = false});
  final String text;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: big ? 16 : 10, vertical: big ? 8 : 4),
      decoration: BoxDecoration(
        color: AppColors.bg.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: big ? Border.all(color: AppColors.ink, width: 1.5) : null,
      ),
      child: Text(text, style: TextStyle(fontSize: big ? 17 : 12, fontWeight: big ? FontWeight.w800 : FontWeight.w600)),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.title, required this.body, this.highlight = false});
  final String title;
  final String body;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? AppColors.tangerineSoft : AppColors.soft,
        borderRadius: BorderRadius.circular(AppRadius.box),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }
}
