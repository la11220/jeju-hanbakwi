import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';

/// 동선 화면의 제주 지도 그림(가로 600 × 세로 320 기준). 웹 시안의 drawMap 과 같은 그림입니다.
/// 고른 지역 칸을 칠하고, 그 지역 촬영지를 도는 순서대로 번호 핀과 선으로 잇습니다.
/// 칸을 누르면 [onSelect] 로 그 지역 열쇠를 넘깁니다. (점의 위치는 대략이에요)
class IslandMap extends StatelessWidget {
  const IslandMap({super.key, required this.spots, required this.focus, required this.onSelect});
  final List<SceneSpot> spots;
  final String focus; // 고른 지역 열쇠
  final ValueChanged<String> onSelect;

  static const double mapW = 600, mapH = 320;

  @override
  Widget build(BuildContext context) {
    final course = inArea(spots, focus);
    final area = areaByKey(focus);
    return Semantics(
      label: '제주 지도. ${area?.name ?? ''} 코스: ${[for (var i = 0; i < course.length; i++) '${i + 1}. ${course[i].name}'].join(', ')}',
      child: AspectRatio(
        aspectRatio: mapW / mapH,
        child: LayoutBuilder(
          builder: (context, box) => GestureDetector(
            onTapUp: (d) {
              // 누른 자리를 지도 좌표로 바꿔 어느 칸인지 찾습니다.
              final x = d.localPosition.dx / box.maxWidth * mapW;
              final y = d.localPosition.dy / box.maxHeight * mapH;
              for (final a in areas) {
                if (x >= a.x && x < a.x + a.w && y >= a.y && y < a.y + a.h) {
                  onSelect(a.key);
                  return;
                }
              }
            },
            child: CustomPaint(size: Size(box.maxWidth, box.maxHeight), painter: _MapPainter(spots, focus, course)),
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.spots, this.focus, this.course);
  final List<SceneSpot> spots;
  final String focus;
  final List<SceneSpot> course;

  static final Path island = Path()
    ..moveTo(40, 170)
    ..cubicTo(40, 110, 140, 60, 300, 56)
    ..cubicTo(470, 52, 572, 110, 566, 160)
    ..cubicTo(560, 220, 470, 268, 300, 270)
    ..cubicTo(140, 272, 40, 232, 40, 170)
    ..close();

  void _text(Canvas canvas, String text, Offset center, {double size = 15, FontWeight weight = FontWeight.w500, Color color = AppColors.muted}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: 'Pretendard', fontSize: size, fontWeight: weight, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / IslandMap.mapW, size.height / IslandMap.mapH);
    final stroke = Paint()..style = PaintingStyle.stroke;

    // 섬 바탕과 가파도
    canvas.drawPath(island, Paint()..color = AppColors.soft);
    final gapado = Rect.fromCenter(center: const Offset(112, 294), width: 36, height: 20);
    canvas.drawOval(gapado, Paint()..color = AppColors.soft);
    canvas.drawOval(gapado, stroke..color = AppColors.line..strokeWidth = 2);

    // 지역 칸(섬 모양으로 자름). 고른 칸은 색에 더해 굵은 안쪽 테두리로도 표시합니다(색을 구별하기 어려운 사람도 알아보게).
    canvas.save();
    canvas.clipPath(island);
    for (final a in areas) {
      final rect = Rect.fromLTWH(a.x, a.y, a.w, a.h);
      if (a.key == focus) {
        canvas.drawRect(rect, Paint()..color = toneColor(a.tone).$2);
        canvas.drawRect(rect.deflate(2), Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = AppColors.ink);
      }
    }
    final grid = Paint()..color = AppColors.line..strokeWidth = 2;
    canvas.drawLine(const Offset(300, 40), const Offset(300, 290), grid);
    canvas.drawLine(const Offset(30, 163), const Offset(580, 163), grid);
    canvas.restore();
    for (final a in areas) {
      final on = a.key == focus;
      _text(canvas, a.name, Offset(a.lx, a.ly - 5), weight: on ? FontWeight.w800 : FontWeight.w500, color: on ? AppColors.ink : AppColors.muted);
    }

    // 섬 테두리와 한라산
    canvas.drawPath(island, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = AppColors.ink.withValues(alpha: 0.7));
    canvas.drawPath(Path()..moveTo(288, 160)..lineTo(300, 140)..lineTo(312, 160),
        Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = AppColors.muted);
    _text(canvas, '한라산', const Offset(300, 174), size: 11);

    // 코스 선
    if (course.length > 1) {
      final line = Path()..moveTo(course.first.x, course.first.y);
      for (final s in course.skip(1)) {
        line.lineTo(s.x, s.y);
      }
      canvas.drawPath(line, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = AppColors.route);
    }

    // 다른 지역 점(흐리게) → 고른 지역 번호 핀
    for (final s in spots.where((s) => s.area != focus)) {
      canvas.drawCircle(Offset(s.x, s.y), 3.5, Paint()..color = AppColors.muted.withValues(alpha: 0.45));
    }
    for (var i = 0; i < course.length; i++) {
      final c = Offset(course[i].x, course[i].y);
      canvas.drawCircle(c, 11, Paint()..color = AppColors.bg);
      canvas.drawCircle(c, 11, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = AppColors.route);
      _text(canvas, '${i + 1}', c, size: 12.5, weight: FontWeight.w800, color: AppColors.ink);
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.focus != focus || old.spots != spots;
}
