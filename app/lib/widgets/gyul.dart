import 'package:flutter/material.dart';

import '../theme.dart';

/// 감귤 캐릭터 귤복이. 모든 자리에서 assets/img/gyul.webp(가운데 캐릭터 그림)를 씁니다.
/// 그림을 못 불러오면 손그림(CustomPaint)을 대신 씁니다. 화면이 죽지 않게 하려는 안전장치입니다.
class Gyul extends StatelessWidget {
  const Gyul({super.key, this.size = 64, this.label});
  final double size;
  final String? label; // 화면 읽기 프로그램이 읽을 이름

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label ?? '감귤 캐릭터 귤복이',
      image: true,
      child: Image.asset(
        'assets/img/gyul.webp',
        width: size,
        height: size,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stack) =>
            CustomPaint(size: Size.square(size), painter: _GyulPainter()),
      ),
    );
  }
}

class _GyulPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 몸(귤)
    canvas.drawCircle(const Offset(50, 56), 34, Paint()..color = AppColors.tangerineSoft);
    canvas.drawCircle(const Offset(50, 56), 34, stroke);
    // 꼭지와 잎
    canvas.drawPath(Path()..moveTo(50, 22)..quadraticBezierTo(48, 14, 53, 10), stroke);
    final leaf = Path()..moveTo(53, 16)..quadraticBezierTo(65, 6, 77, 14)..quadraticBezierTo(66, 23, 53, 16);
    canvas.drawPath(leaf, Paint()..color = AppColors.oreumSoft);
    canvas.drawPath(leaf, stroke);
    // 눈, 웃는 입, 볼
    final dot = Paint()..color = AppColors.ink;
    canvas.drawCircle(const Offset(39, 54), 3, dot);
    canvas.drawCircle(const Offset(61, 54), 3, dot);
    canvas.drawPath(Path()..moveTo(43, 65)..quadraticBezierTo(50, 71, 57, 65), stroke);
    final cheek = Paint()
      ..color = AppColors.route
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(30, 63), const Offset(34, 63), cheek);
    canvas.drawLine(const Offset(66, 63), const Offset(70, 63), cheek);
  }

  @override
  bool shouldRepaint(_GyulPainter old) => false;
}

/// 결과 없음: 귤복이 + 제목 + 설명 + (있으면) 버튼 하나
class GyulEmpty extends StatelessWidget {
  const GyulEmpty({super.key, required this.title, required this.message, this.actionLabel, this.onAction});
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Gyul(size: 72),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, height: 1.5)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
