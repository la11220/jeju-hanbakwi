// 촬영지 카드와 코스 단계가 함께 쓰는 작은 조각들.
// 회차 배지 · 출입 안내 · 강아지/무장애 표시 · 줄거리 접기 · 사진 팁 · 방문 정보 · 길찾기 버튼 · 사진(출처 표시)

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';
import 'scenery_art.dart';

/// 바깥 브라우저·지도 앱으로 엽니다. 열지 못하면 안내만 띄우고 앱은 그대로 둡니다.
Future<void> openLink(BuildContext context, Uri url) async {
  final ok = await launchUrl(url, mode: LaunchMode.externalApplication).catchError((_) => false);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('링크를 열지 못했어요.')));
  }
}

/// 《작품》 + 회차 배지. 회차를 못 찾은 곳은 지어내지 않고 '회차 확인 중'으로 둡니다.
class WorkLine extends StatelessWidget {
  const WorkLine({super.key, required this.spot});
  final SceneSpot spot;

  @override
  Widget build(BuildContext context) {
    final work = workByKey(spot.work);
    return Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('《${work?.name ?? spot.work}》', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: spot.ep == null ? AppColors.soft : AppColors.tangerineSoft,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(
            spot.ep ?? '회차 확인 중',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: spot.ep == null ? AppColors.muted : AppColors.route,
            ),
          ),
        ),
      ],
    );
  }
}

/// 테두리가 있는 접는 상자(줄거리 · 방문 정보가 같은 모양)
class _FoldBox extends StatelessWidget {
  const _FoldBox({required this.title, required this.children, this.trailing});
  final Widget title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.box),
      ),
      child: ExpansionTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        title: title,
        subtitle: trailing,
        children: children,
      ),
    );
  }
}

/// 출입 안내: 근거가 있는 곳에만, 장소 이름 바로 아래에 빨간 글씨로 [안내] 를 보여 줍니다.
class NoticeLine extends StatelessWidget {
  const NoticeLine({super.key, required this.spot});
  final SceneSpot spot;

  @override
  Widget build(BuildContext context) {
    final n = spot.notice;
    if (n == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('[${n.text}]', style: const TextStyle(color: AppColors.danger, fontSize: 13.5, fontWeight: FontWeight.w700, height: 1.5)),
          if (n.source != null)
            TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger, visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 6)),
              onPressed: () => openLink(context, Uri.parse(n.source!)),
              child: const Text('근거 보기', style: TextStyle(fontSize: 12.5)),
            ),
        ],
      ),
    );
  }
}

/// [강아지 동반가능] · [무장애관광지] 표시. 근거가 있으면 눌러서 비짓제주 자료를 열고, 함께 알아야 할 점은 아래에 적습니다.
class BadgeTags extends StatelessWidget {
  const BadgeTags({super.key, required this.spot});
  final SceneSpot spot;

  @override
  Widget build(BuildContext context) {
    final tags = [
      if (spot.pet != null) (spot.pet!, Icons.pets, '강아지 동반가능', '강아지'),
      if (spot.able != null) (spot.able!, Icons.accessible, '무장애관광지', '무장애'),
    ];
    if (tags.isEmpty) return const SizedBox.shrink();
    final notes = [for (final (b, _, _, short) in tags) if (b.note != null) '$short · ${b.note}'];
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final (b, icon, label, _) in tags)
              ActionChip(
                visualDensity: VisualDensity.compact,
                avatar: Icon(icon, size: 16, color: AppColors.oreum),
                label: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                tooltip: b.source == null ? null : '근거 보기 (비짓제주)',
                onPressed: b.source == null ? null : () => openLink(context, Uri.parse(b.source!)),
              ),
          ]),
          if (notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(notes.join('\n'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.5)),
            ),
        ],
      ),
    );
  }
}

/// 줄거리 보호: 드라마를 아직 안 본 사람도 쓰니, 장면 설명은 접어 두고 눌러야 보이게 합니다.
class SpoilerBox extends StatelessWidget {
  const SpoilerBox({super.key, required this.spot});
  final SceneSpot spot;

  @override
  Widget build(BuildContext context) {
    if (spot.scene.isEmpty) return const SizedBox.shrink();
    return _FoldBox(
      title: const Text.rich(TextSpan(children: [
        TextSpan(text: '어떤 장면인지 보기  ', style: TextStyle(fontWeight: FontWeight.w600)),
        TextSpan(text: '줄거리 포함', style: TextStyle(color: AppColors.muted, fontSize: 12)),
      ])),
      children: [Text(spot.scene, style: const TextStyle(height: 1.6))],
    );
  }
}

/// 사진 팁
class TipBox extends StatelessWidget {
  const TipBox({super.key, required this.spot});
  final SceneSpot spot;

  @override
  Widget build(BuildContext context) {
    if (spot.tip.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(AppRadius.box)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.photo_camera_outlined, size: 18, color: AppColors.route),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                const TextSpan(text: '사진 팁  ', style: TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: spot.tip),
              ]),
              style: const TextStyle(fontSize: 13.5, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

/// 방문 정보: 확인한 곳은 "확인 · 날짜", 공식 자료가 부족한 곳은 "확인 필요", 아직 안 본 곳은 "예시 · 확인 전"
class VisitBox extends StatelessWidget {
  const VisitBox({super.key, required this.spot});
  final SceneSpot spot;

  static const _labels = {'checked': '방문 정보 확인', 'needs_check': '방문 정보 확인 필요'};

  @override
  Widget build(BuildContext context) {
    final v = spot.visit;
    final status = v.status;
    final badge = status == null ? '예시 · 확인 전' : '${_labels[status]}${v.checkedOn != null ? ' · ${v.checkedOn}' : ''}';
    final badgeColor = switch (status) {
      'checked' => (AppColors.oreum, AppColors.oreumSoft),
      'needs_check' => (AppColors.field, AppColors.fieldSoft),
      _ => (AppColors.muted, AppColors.soft),
    };
    return _FoldBox(
      title: const Text('방문 정보', style: TextStyle(fontWeight: FontWeight.w600)),
      trailing: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: badgeColor.$2, borderRadius: BorderRadius.circular(AppRadius.pill)),
          child: Text(badge, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: badgeColor.$1)),
        ),
      ),
      children: status == null
          ? const [Text('아직 운영 여부·주소·주차를 확인하지 않은 곳이에요. 방문 전 꼭 확인하세요.', style: TextStyle(color: AppColors.muted))]
          : [
              for (final (k, val) in [('주소', v.address), ('운영', v.hours), ('휴무', v.closed), ('입장료', v.fee), ('주차', v.parking)])
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 52, child: Text(k, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
                    Expanded(child: Text(val ?? '자료 없음', style: const TextStyle(fontSize: 13, height: 1.5))),
                  ]),
                ),
              if (v.note != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(v.note!, style: const TextStyle(fontSize: 13, color: AppColors.route, height: 1.5)),
                ),
              if (v.sources.isNotEmpty)
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('확인한 자료: ', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                    for (var i = 0; i < v.sources.length; i++)
                      TextButton(
                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 6)),
                        onPressed: () => openLink(context, Uri.parse(v.sources[i])),
                        child: Text('자료 ${i + 1}', style: const TextStyle(fontSize: 12)),
                      ),
                    const Text('운영 정보는 바뀔 수 있어요.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  ],
                ),
            ],
    );
  }
}

/// 길찾기: 지도 앱의 검색 주소로만 연결합니다(우리 쪽에서 위치나 개인 정보를 보내지 않아요).
class MapLinks extends StatelessWidget {
  const MapLinks({super.key, required this.spot});
  final SceneSpot spot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 8, runSpacing: 8, children: [
        OutlinedButton.icon(
          onPressed: () => openLink(context, kakaoMapUrl(spot)),
          icon: const Icon(Icons.place_outlined, size: 18),
          label: const Text('카카오맵'),
        ),
        OutlinedButton.icon(
          onPressed: () => openLink(context, naverMapUrl(spot)),
          icon: const Icon(Icons.place_outlined, size: 18),
          label: const Text('네이버 지도'),
        ),
      ]),
    );
  }
}

/// 사진(있으면) 또는 풍경 선 그림. 사진에는 저작자·라이선스를 꼭 붙이고, 누르면 원본 페이지로 갑니다.
class SpotPhoto extends StatelessWidget {
  const SpotPhoto({super.key, required this.spot, this.height = 190});
  final SceneSpot spot;
  final double height;

  @override
  Widget build(BuildContext context) {
    final art = SceneryArt(kind: spot.kind, height: height);
    final url = spot.photoUrl;
    return Stack(
      children: [
        if (url == null)
          art
        else
          SizedBox(
            height: height,
            width: double.infinity,
            child: Image.network(
              url,
              fit: BoxFit.cover,
              semanticLabel: '${spot.name} 풍경 사진',
              // 크롬(웹) 실행: 위키미디어 사진 주소는 CORS 없이 한 번 다른 주소로 넘어가서 그림으로 못 읽습니다.
              // 그럴 때 브라우저의 <img> 로 대신 보여 줍니다. (안드로이드에는 영향 없음)
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              // 받아 오는 동안과 실패했을 때는 선 그림을 보여 줍니다. 출처는 사진이 보일 때만 붙입니다.
              loadingBuilder: (context, child, progress) =>
                  progress == null ? Stack(fit: StackFit.expand, children: [child, _credit(context)]) : art,
              errorBuilder: (context, error, stack) => art,
            ),
          ),
        Positioned(
          left: 10,
          top: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(AppRadius.pill)),
            child: Text(spot.kind, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  /// 사진 저작자·라이선스. 누르면 원본 페이지로 갑니다.
  Widget _credit(BuildContext context) {
    final credit = spot.photoCredit ?? '';
    if (credit.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: GestureDetector(
          onTap: spot.photoSource == null ? null : () => openLink(context, Uri.parse(spot.photoSource!)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            color: Colors.black54,
            child: Text('사진: $credit', style: const TextStyle(fontSize: 10.5, color: Colors.white)),
          ),
        ),
      ),
    );
  }
}
