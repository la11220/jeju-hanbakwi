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
                  options: [for (final k in sceneries.keys) (k, k)],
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
                      Text('${shell.scenery} · ${list.length}곳', style: const TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 10),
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
