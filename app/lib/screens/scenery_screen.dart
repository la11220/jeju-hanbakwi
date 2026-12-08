import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/shell_controller.dart';
import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';
import '../widgets/gyul.dart';
import '../widgets/scene_card.dart';
import '../widgets/state_views.dart';

/// 풍경: 풍경·작품·분위기 칩과 검색으로 촬영지 카드를 거릅니다(웹 풍경 화면과 같은 구성).
class SceneryScreen extends StatefulWidget {
  const SceneryScreen({super.key});

  @override
  State<SceneryScreen> createState() => _SceneryScreenState();
}

class _SceneryScreenState extends State<SceneryScreen> {
  final _search = TextEditingController();
  // 검색어(소문자, 띄어쓰기 없이). 있으면 칩과 상관없이 전체 촬영지에서 찾습니다(웹과 같음).
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // 웹 '전체 보기'와 같이 작품·분위기만 되돌립니다(풍경은 그대로). 검색 중이면 검색도 지웁니다.
  void _resetFilters(ShellController shell) {
    if (_query.isNotEmpty) {
      _search.clear();
      setState(() => _query = '');
    }
    shell.selectWork(allWorks);
    shell.selectMood(allMoods);
  }

  @override
  Widget build(BuildContext context) {
    final shell = AppScope.of(context).shell;
    return ListenableBuilder(
      listenable: shell,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CenteredBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ViewHead(title: '풍경', sub: Brand.scenerySub),
                _SearchBox(controller: _search, onChanged: (v) => setState(() => _query = _norm(v))),
                const SizedBox(height: 10),
                _ChipRow(
                  label: '풍경',
                  options: [(allSceneries, '전체'), for (final k in sceneries.keys) (k, k)],
                  selected: shell.scenery,
                  onSelect: shell.selectScenery,
                  // 풍경 칩은 풍경마다 제 색(바다=파랑 …)으로 고른 상태를 보여 줍니다(웹과 같음)
                  toneOf: (v) => v == allSceneries ? null : sceneryColor(v),
                ),
                const SizedBox(height: 6),
                _ChipRow(
                  label: '분위기',
                  options: [(allMoods, '전체'), for (final m in moodTags) (m, m)],
                  selected: shell.mood,
                  onSelect: shell.selectMood,
                ),
                const SizedBox(height: 12),
                SpotsGate(builder: (context, spots) {
                  final searching = _query.isNotEmpty;
                  final list = searching
                      ? spots
                          .where((s) => _norm('${s.name}${workByKey(s.work)?.name ?? ''}${areaByKey(s.area)?.name ?? ''}')
                              .contains(_query))
                          .toList()
                      : filterScenery(spots, scenery: shell.scenery, work: shell.work, mood: shell.mood);
                  if (list.isEmpty) {
                    final what = [
                      if (shell.mood != allMoods) shell.mood,
                      if (shell.work != allWorks) '《${workByKey(shell.work)?.name ?? ''}》',
                    ].join(' · ');
                    return GyulEmpty(
                      title: '아직 이 조합은 없어요',
                      message: searching
                          ? '검색 결과가 없어요.'
                          : "'${shell.scenery}'${what.isEmpty ? '' : ' · $what'} 촬영지가 아직 없어요.",
                      actionLabel: '전체 보기',
                      onAction: () => _resetFilters(shell),
                    );
                  }
                  // BEST: 검색 중이 아니고 풍경·분위기·작품이 모두 '전체'일 때만 보여 줍니다(웹과 같음)
                  final best = !searching && shell.scenery == allSceneries && shell.mood == allMoods && shell.work == allWorks;
                  final workName = shell.work == allWorks ? null : workByKey(shell.work)?.name;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (best) ..._bestBlock(spots),
                      Row(children: [
                        Expanded(
                          child: Text(
                            searching ? '검색 결과 · ${list.length}곳' : '${shell.scenery} · ${list.length}곳',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ),
                        _LayoutToggle(grid: shell.gridView, onSelect: shell.selectGridView),
                      ]),
                      // 작품 카드의 "촬영지 보기"로 들어와 작품만 보는 중이면 알려 주고 전체 보기로 되돌립니다
                      if (workName != null && !searching)
                        Row(children: [
                          Expanded(
                            child: Text('《$workName》만 보는 중',
                                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                          ),
                          TextButton(onPressed: () => shell.selectWork(allWorks), child: const Text('전체 보기')),
                        ]),
                      const SizedBox(height: 10),
                      _sceneCards(list, shell.gridView),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 검색 줄: 둥근 테두리 안에 돋보기 아이콘과 입력칸(웹 풍경 검색창과 같은 자리)
class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line, width: 1.5),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(children: [
        const Icon(Icons.search, size: 18, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            decoration: const InputDecoration(hintText: '촬영지·작품 검색', border: InputBorder.none, isDense: true),
          ),
        ),
      ]),
    );
  }
}

/// 검색 비교용: 띄어쓰기와 대소문자를 무시합니다.
String _norm(String s) => s.toLowerCase().replaceAll(' ', '');

/// 촬영지 카드 묶음. 바둑식(grid)이면 폭에 맞춰 250px 안팎의 카드를 여러 칸에, 나열식이면 한 줄에 하나씩 놓습니다.
Widget _sceneCards(List<SceneSpot> list, bool grid) {
  if (!grid) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in list) Padding(padding: const EdgeInsets.only(bottom: 16), child: SceneCard(spot: s)),
      ],
    );
  }
  return LayoutBuilder(builder: (context, c) {
    const gap = 16.0;
    final cols = (c.maxWidth / 250).floor().clamp(1, 4);
    final w = (c.maxWidth - gap * (cols - 1)) / cols;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [for (final s in list) SizedBox(width: w, child: SceneCard(spot: s))],
    );
  });
}

/// BEST 칸: 하트(likes)가 많은 순 1~3위. 하트가 하나도 없으면 칸을 그리지 않습니다.
List<Widget> _bestBlock(List<SceneSpot> spots) {
  final best = spots.where((s) => s.likes > 0).toList()
    ..sort((a, b) => b.likes != a.likes ? b.likes.compareTo(a.likes) : a.id.compareTo(b.id));
  final top = best.take(3).toList();
  if (top.isEmpty) return const [];
  return [
    const Text('BEST · 하트가 많은 촬영지', style: TextStyle(fontWeight: FontWeight.w800)),
    const SizedBox(height: 8),
    _sceneCards(top, true),
    const SizedBox(height: 18),
  ];
}

/// 바둑식 · 나열식 보기 전환 아이콘 두 개(고른 쪽은 주황 테두리)
class _LayoutToggle extends StatelessWidget {
  const _LayoutToggle({required this.grid, required this.onSelect});
  final bool grid;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _LayoutButton(icon: Icons.grid_view, tip: '바둑식', selected: grid, onTap: () => onSelect(true)),
      const SizedBox(width: 6),
      // 나열식: 웹 시안과 같이 가로 줄 세 개
      _LayoutButton(icon: Icons.view_headline, tip: '나열식', selected: !grid, onTap: () => onSelect(false)),
    ]);
  }
}

class _LayoutButton extends StatelessWidget {
  const _LayoutButton({required this.icon, required this.tip, required this.selected, required this.onTap});
  final IconData icon;
  final String tip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.tangerine : AppColors.muted;
    return Tooltip(
      message: tip,
      child: Semantics(
        button: true,
        selected: selected,
        label: tip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.box),
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(AppRadius.box),
              border: Border.all(color: selected ? AppColors.tangerine : AppColors.line, width: 1.5),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }
}

/// 이름표 + 가로로 넘기는 칩 한 줄. options 는 (값, 보이는 글자).
/// [toneOf] 가 있으면 고른 칩을 그 색(글자·테두리)과 옅은 바탕으로 칠합니다.
class _ChipRow extends StatelessWidget {
  const _ChipRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.toneOf,
  });
  final String label;
  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onSelect;
  final (Color, Color)? Function(String value)? toneOf;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SizedBox(width: 44, child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
          for (final (value, text) in options)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _FilterChip(
                text: text,
                on: value == selected,
                tone: toneOf?.call(value),
                onTap: () => onSelect(value),
              ),
            ),
        ],
      ),
    );
  }
}

/// 웹 .chip 과 같은 모양: 모서리 6px, 고르지 않은 칩은 옅은 회색 바탕.
class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.text, required this.on, required this.onTap, this.tone});
  final String text;
  final bool on;
  final VoidCallback onTap;
  final (Color, Color)? tone; // (글자·테두리 색, 옅은 바탕색)

  @override
  Widget build(BuildContext context) {
    final (fg, bg, border) = on
        ? (tone == null
            ? (AppColors.bg, AppColors.ink, AppColors.ink)
            : (tone!.$1, tone!.$2, tone!.$1))
        : (AppColors.muted, AppColors.soft, Colors.transparent);
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: BorderSide(color: border)),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Text(text, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, color: fg)),
          ),
        ),
      ),
    );
  }
}
