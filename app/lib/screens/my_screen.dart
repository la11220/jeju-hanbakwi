import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/shell_controller.dart';
import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';
import '../widgets/gyul.dart';
import '../widgets/mark_buttons.dart';
import '../widgets/scenery_art.dart';
import '../widgets/state_views.dart';

/// 마이페이지: 하트한 촬영지와 북마크한 촬영지를 따로 보여 줍니다.
class MyScreen extends StatelessWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final marks = AppScope.of(context).marks;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CenteredBody(
          child: ListenableBuilder(
            listenable: marks,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ViewHead(title: '마이페이지', sub: marks.serverMode ? Brand.myNoteServer : Brand.myNoteLocal),
                SpotsGate(
                  builder: (context, spots) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _MyList(
                        icon: const Icon(Icons.favorite, color: AppColors.heart, size: 20),
                        label: '하트',
                        title: '하트한 촬영지',
                        list: spots.where((s) => marks.isLiked(s.id)).toList(),
                      ),
                      const SizedBox(height: 20),
                      _MyList(
                        icon: const Icon(Icons.bookmark, color: AppColors.ink, size: 20),
                        label: '북마크',
                        title: '북마크한 촬영지',
                        list: spots.where((s) => marks.isMarked(s.id)).toList(),
                      ),
                      const SizedBox(height: 20),
                      // 내 동선: 넣은 순서가 코스 순서입니다(웹의 내 동선 패널과 같음). 지도는 아직 없습니다.
                      _MyList(
                        icon: const Icon(Icons.route, color: Color(0xFF16A34A), size: 20),
                        label: '내 동선',
                        title: '내 동선',
                        emptyMessage: '아직 내 동선에 넣은 촬영지가 없어요.\n하트나 북마크한 촬영지의 내 동선 버튼을 눌러 보세요.',
                        list: [for (final id in marks.route) ...spots.where((s) => s.id == id)],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MyList extends StatelessWidget {
  const _MyList({required this.icon, required this.label, required this.title, required this.list, this.emptyMessage});
  final Widget icon;
  final String label;
  final String title;
  final List<SceneSpot> list;
  final String? emptyMessage; // 비었을 때 안내 문구(없으면 기본 문구)

  @override
  Widget build(BuildContext context) {
    final shell = AppScope.of(context).shell;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          icon,
          const SizedBox(width: 6),
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(width: 6),
          Text('${list.length}곳', style: const TextStyle(color: AppColors.muted)),
        ]),
        const SizedBox(height: 8),
        if (list.isEmpty)
          GyulEmpty(
            title: '아직 비어 있어요',
            message: emptyMessage ?? '아직 $label를 누른 촬영지가 없어요.\n촬영지 카드의 $label 버튼을 눌러 보세요.',
            actionLabel: '촬영지 둘러보기',
            onAction: () => shell.goTab(AppTab.scenery),
          )
        else
          for (final s in list) _MyRow(spot: s),
      ],
    );
  }
}

/// 한 줄: 풍경 선 그림(사진 대신 — 작게 보여 주므로 출처 표시가 필요 없게) · 이름 · 작품·지역 · 버튼
class _MyRow extends StatelessWidget {
  const _MyRow({required this.spot});
  final SceneSpot spot;

  @override
  Widget build(BuildContext context) {
    final area = areaByKey(spot.area);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.box),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(width: 64, height: 48, child: SceneryArt(kind: spot.kind)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(spot.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('《${workByKey(spot.work)?.name ?? ''}》 · ${area?.name ?? ''} · ${spot.kind}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                GestureDetector(
                  onTap: () => AppScope.of(context).shell.goCourse(spot.area),
                  child: const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('코스에서 보기 →', style: TextStyle(color: AppColors.route, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          MarkButtons(spot: spot),
        ],
      ),
    );
  }
}
