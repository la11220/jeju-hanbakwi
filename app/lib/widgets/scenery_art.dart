import 'package:flutter/material.dart';

import '../theme.dart';

/// 사진이 없는 촬영지에 까는 풍경 선 그림(바다 · 산 · 오름 · 들 · 기타). 웹 시안의 #sc-* 그림과 같은 모양입니다.
/// 옅은 색 바탕에 진한 색 선으로 그려서, 사진이 없어도 카드끼리 풍경 종류가 구별됩니다.
class SceneryArt extends StatelessWidget {
  const SceneryArt({super.key, required this.kind, this.height});
  final String kind; // 바다 · 산 · 오름 · 들 · 기타
  final double? height;

  @override
  Widget build(BuildContext context) {
    final (color, soft) = sceneryColor(kind);
    return Container(
      height: height,
      width: double.infinity,
      color: soft,
      child: CustomPaint(painter: _SceneryPainter(kind, color)),
    );
  }
}

class _SceneryPainter extends CustomPainter {
  _SceneryPainter(this.kind, this.color);
  final String kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // 300 × 120 그림을 칸에 꽉 차게(가운데 기준으로 잘라) 맞춥니다.
    final scale = (size.width / 300) > (size.height / 120) ? size.width / 300 : size.height / 120;
    canvas.translate((size.width - 300 * scale) / 2, (size.height - 120 * scale) / 2);
    canvas.scale(scale);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final faint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Path waves(double startX, double y, int count) {
      final p = Path()..moveTo(startX, y);
      for (var i = 0; i < count; i++) {
        final x = startX + i * 40;
        p.quadraticBezierTo(x + 10, y - 12, x + 20, y);
        p.quadraticBezierTo(x + 30, y + 12, x + 40, y);
      }
      return p;
    }

    switch (kind) {
      case '바다':
        canvas.drawCircle(const Offset(228, 40), 14, line);
        canvas.drawPath(waves(20, 78, 7), line);
        canvas.drawPath(waves(0, 96, 8), faint);
      case '산':
        canvas.drawCircle(const Offset(70, 38), 12, line);
        canvas.drawPath(
            Path()
              ..moveTo(60, 110)
              ..lineTo(140, 48)
              ..quadraticBezierTo(150, 41, 160, 48)
              ..lineTo(240, 110),
            line);
        canvas.drawPath(Path()..moveTo(136, 52)..lineTo(148, 60)..lineTo(160, 52), line);
        canvas.drawPath(Path()..moveTo(200, 110)..lineTo(234, 84)..lineTo(274, 110), faint);
      case '오름': // 꼭대기가 움푹 팬(분화구) 낮은 봉우리 둘
        canvas.drawCircle(const Offset(236, 34), 12, line);
        canvas.drawPath(
            Path()
              ..moveTo(30, 110)
              ..quadraticBezierTo(80, 58, 110, 56)
              ..quadraticBezierTo(126, 64, 142, 56)
              ..quadraticBezierTo(172, 58, 222, 110),
            line);
        canvas.drawPath(Path()..moveTo(190, 110)..quadraticBezierTo(228, 74, 280, 110), faint);
      case '들':
        canvas.drawCircle(const Offset(236, 36), 12, line);
        canvas.drawPath(Path()..moveTo(0, 92)..quadraticBezierTo(150, 62, 300, 88), faint);
        for (final (x, top) in const [(60.0, 86.0), (72.0, 80.0), (84.0, 90.0), (180.0, 84.0), (192.0, 92.0), (204.0, 78.0)]) {
          canvas.drawLine(Offset(x, 112), Offset(x, top), line);
        }
        canvas.drawPath(Path()..moveTo(67, 74)..lineTo(72, 80)..lineTo(77, 74), line);
        canvas.drawPath(Path()..moveTo(199, 72)..lineTo(204, 78)..lineTo(209, 72), line);
      default: // 기타(관아·절·시장·가게·마을길)
        canvas.drawPath(Path()..moveTo(80, 112)..lineTo(80, 74)..lineTo(116, 48)..lineTo(152, 74)..lineTo(152, 112)..close(), line);
        canvas.drawPath(Path()..moveTo(104, 112)..lineTo(104, 92)..lineTo(128, 92)..lineTo(128, 112), line);
        canvas.drawPath(Path()..moveTo(170, 112)..lineTo(170, 82)..lineTo(198, 62)..lineTo(226, 82)..lineTo(226, 112)..close(), faint);
        canvas.drawCircle(const Offset(248, 36), 12, line);
    }
  }

  @override
  bool shouldRepaint(_SceneryPainter old) => old.kind != kind || old.color != color;
}
