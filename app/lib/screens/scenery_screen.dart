import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';
import '../widgets/gyul.dart';
import '../widgets/scene_card.dart';
import '../widgets/state_views.dart';

/// 풍경: 바다 · 산 · 오름 · 들 · 기타 칩과 작품 칩으로 촬영지 카드를 거릅니다.
class SceneryScreen extends StatelessWidget {
  const SceneryScreen({super.key});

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
                _ChipRow(
                  label: '풍경',
                  options: [(allSceneries, '전체'), for (final k in sceneries.keys) (k, k)],
                  selected: shell.scenery,
                  onSelect: shell.selectScenery,
                ),
                const SizedBox(height: 6),
                _ChipRow(
                  label: '작품',
                  options: [(allWorks, '전체'), for (final w in works) (w.key, w.name)],
                  selected: shell.work,
                  onSelect: shell.selectWork,
                ),
                const SizedBox(height: 12),
                SpotsGate(builder: (context, spots) {
                  final list = filterScenery(spots, scenery: shell.scenery, work: shell.work);
                  if (list.isEmpty) {
                    final workName = workByKey(shell.work)?.name;
                    return GyulEmpty(
                      title: '아직 이 조합은 없어요',
                      message: workName == null
                          ? "'${shell.scenery}' 촬영지가 아직 등록되지 않았어요."
                          : "《$workName》에는 '${shell.scenery}' 촬영지가 아직 등록되지 않았어요.",
                      actionLabel: shell.work == allWorks ? null : '모든 작품 보기',
                      onAction: () => shell.selectWork(allWorks),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text('${shell.scenery} · ${list.length}곳', style: const TextStyle(color: AppColors.muted)),
                        ),
                        _LayoutToggle(grid: shell.gridView, onSelect: shell.selectGridView),
                      ]),
                      const SizedBox(height: 10),
                      if (shell.gridView)
                        // 바둑식: 폭에 맞춰 250px 안팎의 카드를 여러 칸에 놓습니다(웹 시안의 격자와 같음)
                        LayoutBuilder(builder: (context, c) {
                          const gap = 16.0;
                          final cols = (c.maxWidth / 250).floor().clamp(1, 4);
                          final w = (c.maxWidth - gap * (cols - 1)) / cols;
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [for (final s in list) SizedBox(width: w, child: SceneCard(spot: s))],
                          );
                        })
                      else
                        // 나열식: 한 줄에 카드 하나
                        for (final s in list)
                          Padding(padding: const EdgeInsets.only(bottom: 16), child: SceneCard(spot: s)),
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
      _LayoutButton(icon: Icons.view_agenda_outlined, tip: '나열식', selected: !grid, onTap: () => onSelect(false)),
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

/// 이름표 + 가로로 넘기는 칩 한 줄. options 는 (값, 보이는 글자)
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.label, required this.options, required this.selected, required this.onSelect});
  final String label;
  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SizedBox(width: 40, child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
          for (final (value, text) in options)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(text),
                selected: value == selected,
                onSelected: (_) => onSelect(value),
              ),
            ),
        ],
      ),
    );
  }
}
