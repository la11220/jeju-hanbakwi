import 'package:flutter/material.dart';

import '../brand.dart';
import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';
import '../widgets/gyul.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_section.dart';

/// 홈: 계절 그림 위의 귤복이 인사 + "제주는 이런 곳이에요"(주제 버튼 → 자세한 설명). 서버 없이도 그대로 보입니다.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.now});

  /// 오늘 날짜. 테스트에서 계절을 고정하려고 밖에서 넣을 수 있게 했습니다.
  final DateTime? now;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 고른 주제. 이 화면 안에서만 쓰는 값이라 컨트롤러 없이 여기서 들고 있습니다.
  String _topic = jejuTopics.first.key;
  // '제주는요'를 골랐을 때 그 안에서 고른 주제(웹과 같음: 기본은 한라산)
  String _sub = jejuSubKeys.first;

  @override
  Widget build(BuildContext context) {
    final month = (widget.now ?? DateTime.now()).month;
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
              _TopicTabs(
                topics: jejuTopics.where((t) => !jejuSubKeys.contains(t.key)).toList(),
                selected: _topic,
                onSelect: (k) => setState(() => _topic = k),
              ),
              const SizedBox(height: 12),
              if (_topic == 'jeju') ...[
                // 제주는요: 여섯 주제를 아래 줄 탭으로 고르고, 고른 주제의 설명을 보여 줍니다(웹과 같음)
                Text(jejuTopics.firstWhere((t) => t.key == 'jeju').lead, style: const TextStyle(height: 1.6)),
                const SizedBox(height: 10),
                _TopicTabs(
                  topics: [for (final k in jejuSubKeys) jejuTopics.firstWhere((t) => t.key == k)],
                  selected: _sub,
                  onSelect: (k) => setState(() => _sub = k),
                ),
                const SizedBox(height: 12),
                _TopicPanel(topic: jejuTopics.firstWhere((t) => t.key == _sub), season: season),
              ] else
                _TopicPanel(topic: jejuTopics.firstWhere((t) => t.key == _topic), season: season),
              const SizedBox(height: 24),
              // 웹 시안과 같이 "제주 날씨"는 주제 설명 아래에 둡니다(서버가 없으면 안내 한 줄만 보입니다)
              const WeatherSection(),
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

/// 주제 버튼 묶음. 좁은 화면에서는 줄을 바꿔 모두 보이게 합니다(가로 스크롤에 숨지 않게).
class _TopicTabs extends StatelessWidget {
  const _TopicTabs({required this.topics, required this.selected, required this.onSelect});
  final List<JejuTopic> topics;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final t in topics) _TopicButton(topic: t, on: t.key == selected, onTap: () => onSelect(t.key)),
      ],
    );
  }
}

class _TopicButton extends StatelessWidget {
  const _TopicButton({required this.topic, required this.on, required this.onTap});
  final JejuTopic topic;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // '제주 팁'은 감귤색 테두리로 눈에 띄게 둡니다.
    final tip = topic.key == 'tip';
    final accent = tip ? AppColors.tangerine : AppColors.ink;
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? accent : AppColors.soft,
        shape: StadiumBorder(side: BorderSide(color: on || tip ? accent : AppColors.line)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              topic.tab,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                // 웹 .itabs 와 같이 '제주 팁'을 고르면 감귤색 바탕에 흰 글자
                color: on ? (tip ? Colors.white : AppColors.bg) : (tip ? AppColors.tangerine : AppColors.muted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 고른 주제의 자세한 설명. '지금 제주'는 이번 계절의 제목·문장을 씁니다.
class _TopicPanel extends StatelessWidget {
  const _TopicPanel({required this.topic, required this.season});
  final JejuTopic topic;
  final Season season;

  @override
  Widget build(BuildContext context) {
    final now = topic.key == 'now';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: now ? AppColors.tangerineSoft : AppColors.bg,
        border: Border.all(color: now ? AppColors.tangerineSoft : AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.box),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(now ? '지금 제주 · ${season.name}' : topic.title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(now ? season.note : topic.lead, style: const TextStyle(height: 1.6)),
          for (final (title, body) in topic.points) ...[
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(body, style: TextStyle(height: 1.55, color: now ? AppColors.ink : AppColors.muted)),
          ],
        ],
      ),
    );
  }
}
