import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';
import 'mark_buttons.dart';
import 'scene_parts.dart';

/// 풍경 화면의 촬영지 카드 한 장.
/// 사진 → 《작품》·회차 → 이름 → 출입 안내 · 표시 → 줄거리(접힘) → 사진 팁 → 방문 정보 → 길찾기 → 코스에서 보기 → 지역·하트·북마크
class SceneCard extends StatelessWidget {
  const SceneCard({super.key, required this.spot});
  final SceneSpot spot;

  @override
  Widget build(BuildContext context) {
    final area = areaByKey(spot.area);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpotPhoto(spot: spot),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WorkLine(spot: spot),
                const SizedBox(height: 4),
                Text(spot.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                NoticeLine(spot: spot),
                BadgeTags(spot: spot),
                SpoilerBox(spot: spot),
                TipBox(spot: spot),
                VisitBox(spot: spot),
                MapLinks(spot: spot),
                TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: AppColors.route),
                  onPressed: () => AppScope.of(context).shell.goCourse(spot.area),
                  child: Text('${area?.name ?? ''} 코스에서 보기 →'),
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text('${area?.name ?? ''} · ${spot.town}',
                      style: const TextStyle(color: AppColors.muted, fontSize: 13), overflow: TextOverflow.ellipsis),
                ),
                MarkButtons(spot: spot),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
