import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';
import '../widgets/state_views.dart';

/// 작품: 묶음(넷플릭스 시리즈 · 넷플릭스 영화 · 넷플릭스에서 볼 수 있는 작품 · 다른 OTT)별 소개 카드.
/// "제주 촬영지 n곳 보기" 를 누르면 풍경 탭에서 그 작품만 보여 줍니다.
/// 소개 글은 화면에 들어 있어 서버가 꺼져도 보이고, 촬영지 수만 서버 목록에서 셉니다.
class WorksScreen extends StatelessWidget {
  const WorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return ListenableBuilder(
      listenable: scope.spots,
      builder: (context, _) {
        final spots = scope.spots.spots;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CenteredBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ViewHead(title: '작품', sub: Brand.worksSub),
                  for (final (kind, list) in worksByKind()) ...[
                    // 묶음 제목과 카드 색을 한 묶음 색으로 맞춥니다.
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 2),
                      child: Semantics(
                        header: true,
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(color: toneColor(kind.tone).$1, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(kind.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(kind.note, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5)),
                    ),
                    for (final w in list)
                      _WorkCard(
                        work: w,
                        color: toneColor(kind.tone).$1,
                        // 아직 못 받았으면 숫자 대신 "촬영지 보기"
                        count: scope.spots.loaded ? spots.where((s) => s.work == w.key).length : null,
                        onGo: () => scope.shell.goWork(w.key, spots),
                      ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WorkCard extends StatelessWidget {
  const _WorkCard({required this.work, required this.color, required this.count, required this.onGo});
  final Work work;
  final Color color;
  final int? count;
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, color: color), // 묶음 색 띠
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(work.meta, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('《${work.name}》', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(work.intro, style: const TextStyle(height: 1.6)),
                    const SizedBox(height: 8),
                    Text('출연 ${work.cast}', style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                    const SizedBox(height: 6),
                    // 촬영지가 아직 없는 작품은 버튼 대신 안내를 둡니다(결과 없음 화면으로 가지 않게).
                    if (count == 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text('제주 촬영지를 확인하는 중이에요.', style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
                      )
                    else
                      TextButton(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: color),
                        onPressed: onGo,
                        child: Text(count == null ? '제주 촬영지 보기 →' : '제주 촬영지 $count곳 보기 →',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
