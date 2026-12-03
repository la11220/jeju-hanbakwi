import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';
import '../widgets/gyul.dart';
import '../widgets/island_map.dart';
import '../widgets/mark_buttons.dart';
import '../widgets/scene_parts.dart';
import '../widgets/state_views.dart';

/// 동선: 지도에서 지역을 고르면 그 지역을 한 방향으로 도는 하루 코스를 보여 줍니다.
/// 지도 → 지역 버튼 → 코스 제목 · 공유 → 왜 이곳·이 순서 → 단계(STEP) → 같은 지역 다른 촬영지
class RouteScreen extends StatelessWidget {
  const RouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shell = AppScope.of(context).shell;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CenteredBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ViewHead(title: '동선', sub: Brand.routeSub),
              SpotsGate(
                builder: (context, spots) => ListenableBuilder(
                  listenable: shell,
                  builder: (context, _) => _Course(spots: spots, areaKey: shell.area, onSelect: shell.selectArea),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Course extends StatelessWidget {
  const _Course({required this.spots, required this.areaKey, required this.onSelect});
  final List<SceneSpot> spots;
  final String areaKey;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final area = areaByKey(areaKey) ?? areas.last;
    final guide = guides[area.key]!;
    final list = inArea(spots, area.key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 지도 카드
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(AppRadius.card)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IslandMap(spots: spots, focus: area.key, onSelect: onSelect),
              const SizedBox(height: 8),
              // 지역 버튼 4개(하나만 고르는 묶음). 지도 칸을 눌러도 같은 값이 바뀝니다.
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final a in areas)
                    ChoiceChip(
                      label: Text('${a.name} ${inArea(spots, a.key).length}곳'),
                      tooltip: '${a.name} (${a.hint})',
                      selected: a.key == area.key,
                      onSelected: (_) => onSelect(a.key),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              const Text('지도 칸을 누르거나 지역 버튼을 고르세요. 점의 위치는 대략이에요.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(area.hint, style: const TextStyle(color: AppColors.route, fontWeight: FontWeight.w700)),
        Text(courseTitle(area, list), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('촬영지 ${list.length}곳 · 출발 기준 ${guide.start} · 정보 기준일 $infoDate',
            style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('코스 복사'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: courseText(area, list)));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${area.name} 코스를 복사했어요. 메신저에 붙여 넣어 보세요.')));
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        _GuideBox(children: [
          Row(children: [
            const Icon(Icons.schedule, size: 18, color: AppColors.route),
            const SizedBox(width: 6),
            Expanded(child: Text('추천 시간대 · ${guide.best}', style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
          _QA(q: '왜 이 ${list.length}곳인가요?', a: guide.why),
          _QA(q: '왜 이 순서인가요?', a: guide.order),
        ]),
        const SizedBox(height: 14),
        if (list.isEmpty)
          const GyulEmpty(title: '아직 이 지역 촬영지가 없어요', message: '다른 지역을 골라 보세요.')
        else
          for (var i = 0; i < list.length; i++) _Step(index: i, spot: list[i], leg: legLine(guide, list, i)),
        const SizedBox(height: 6),
        _GuideBox(children: [
          // 다른 촬영지를 모두 코스에 넣은 지역은 목록을 빼고 설명만 둡니다.
          if (guide.others.isNotEmpty) const Text('같은 지역의 다른 촬영지', style: TextStyle(fontWeight: FontWeight.w800)),
          for (final (name, where) in guide.others)
            Text.rich(TextSpan(children: [
              TextSpan(text: '· $name  '),
              TextSpan(text: where, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            ])),
          _Labeled(label: '코스 끝', text: guide.end),
          Text(guide.othersWhy, style: const TextStyle(height: 1.6)),
          _Labeled(label: '알아 두세요', text: guide.tipEnd),
          const Text('정보 기준일 $infoDate · 이동 시간은 지도 앱 실측이 아닌 추정 범위예요.',
              style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ]),
      ],
    );
  }
}

/// 코스 한 단계: 번호 · 시각 · 동네 → 이동 줄 → 이름·하트/북마크 → 작품 → 줄거리 · 팁 · 방문 정보 · 길찾기 → 사진
class _Step extends StatelessWidget {
  const _Step({required this.index, required this.spot, required this.leg});
  final int index;
  final SceneSpot spot;
  final ({String at, String text, int day}) leg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.bg,
            child: Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.route, width: 2.5)),
              alignment: Alignment.center,
              child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${leg.day > 0 ? '${leg.day}일째 · ' : ''}STEP ${index + 1}${leg.at.isEmpty ? '' : ' · ${leg.at}'} · ${spot.town}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700),
                ),
                if (leg.text.isNotEmpty)
                  Text(leg.text, style: const TextStyle(color: AppColors.route, fontSize: 12.5)),
                Row(children: [
                  Expanded(child: Text(spot.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                  MarkButtons(spot: spot),
                ]),
                WorkLine(spot: spot),
                NoticeLine(spot: spot),
                BadgeTags(spot: spot),
                SpoilerBox(spot: spot),
                TipBox(spot: spot),
                VisitBox(spot: spot),
                MapLinks(spot: spot),
                if (spot.photoUrl != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.box),
                      child: SpotPhoto(spot: spot, height: 170),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideBox extends StatelessWidget {
  const _GuideBox({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: children,
      ),
    );
  }
}

class _QA extends StatelessWidget {
  const _QA({required this.q, required this.a});
  final String q, a;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(q, style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(a, style: const TextStyle(height: 1.6)),
    ]);
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.text});
  final String label, text;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: '$label  ', style: const TextStyle(fontWeight: FontWeight.w800)),
        TextSpan(text: text),
      ]),
      style: const TextStyle(height: 1.6),
    );
  }
}
