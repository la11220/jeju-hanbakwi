import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../scene_data.dart';
import '../theme.dart';
import '../widgets/state_views.dart';

/// 작품: 드라마 3편 소개 카드. "제주 촬영지 n곳 보기" 를 누르면 풍경 탭에서 그 작품만 보여 줍니다.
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
                  for (final w in works)
                    _WorkCard(
                      work: w,
                      // 아직 못 받았으면 숫자 대신 "촬영지 보기"
                      count: scope.spots.loaded ? spots.where((s) => s.work == w.key).length : null,
                      onGo: () => scope.shell.goWork(w.key, spots),
                    ),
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
  const _WorkCard({required this.work, required this.count, required this.onGo});
  final Work work;
  final int? count;
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    final (color, _) = toneColor(work.tone);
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
            Container(width: 6, color: color), // 작품 색 띠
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
