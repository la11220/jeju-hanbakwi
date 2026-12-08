import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../scene.dart';
import '../theme.dart';

/// 하트(마음에 든 곳) · 북마크(가 볼 곳) 버튼 두 개. 누르면 아래에 짧은 안내가 뜹니다.
class MarkButtons extends StatelessWidget {
  const MarkButtons({super.key, required this.spot});
  final SceneSpot spot;

  @override
  Widget build(BuildContext context) {
    final marks = AppScope.of(context).marks;
    return ListenableBuilder(
      listenable: marks,
      builder: (context, _) {
        final liked = marks.isLiked(spot.id);
        final marked = marks.isMarked(spot.id);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: '${spot.name} ${liked ? '하트 빼기' : '하트 누르기'}',
              isSelected: liked,
              icon: const Icon(Icons.favorite_border, color: AppColors.muted),
              selectedIcon: const Icon(Icons.favorite, color: AppColors.heart),
              onPressed: () async {
                final ok = await marks.toggleLike(spot.id);
                if (!context.mounted) return;
                _toast(
                  context,
                  ok
                      ? '${spot.name} — ${liked ? '하트를 뺐어요' : '하트를 눌렀어요'}.'
                      : '하트를 서버에 저장하지 못했어요. 잠시 뒤 다시 눌러 주세요.',
                );
              },
            ),
            IconButton(
              tooltip: '${spot.name} ${marked ? '북마크 빼기' : '북마크하기'}',
              isSelected: marked,
              icon: const Icon(Icons.bookmark_border, color: AppColors.muted),
              selectedIcon: const Icon(Icons.bookmark, color: AppColors.ink),
              onPressed: () async {
                await marks.toggleMark(spot.id);
                if (!context.mounted) return;
                _toast(context, '${spot.name} — ${marked ? '북마크에서 뺐어요' : '북마크했어요'}.');
              },
            ),
            // 내 동선: 하트나 북마크한 촬영지에만 나옵니다(웹과 같은 규칙)
            if (liked || marked)
              IconButton(
                tooltip: '${spot.name} ${marks.inRoute(spot.id) ? '내 동선에서 빼기' : '내 동선에 넣기'}',
                isSelected: marks.inRoute(spot.id),
                icon: const Icon(Icons.route, color: AppColors.muted),
                selectedIcon: const Icon(Icons.route, color: Color(0xFF16A34A)),
                onPressed: () async {
                  final on = !marks.inRoute(spot.id);
                  await marks.toggleRoute(spot.id);
                  if (!context.mounted) return;
                  _toast(context, '${spot.name} — ${on ? '내 동선에 넣었어요' : '내 동선에서 뺐어요'}.');
                },
              ),
          ],
        );
      },
    );
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(milliseconds: 2200)));
  }
}
