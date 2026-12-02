import 'package:flutter/material.dart';

import '../theme.dart';

/// 감귤 캐릭터 귤복이. 웹 시안의 SVG(#gyul, #gyul-sad)를 같은 좌표로 옮겨 그립니다(100 × 100 기준).
/// [sad] 면 돋보기를 든 시무룩한 얼굴 — "결과 없음" 상태에 씁니다.
class Gyul extends StatelessWidget {
  const Gyul({super.key, this.size = 64, this.sad = false, this.label});
  final double size;
  final bool sad;
  final String? label; // 화면 읽기 프로그램이 읽을 이름

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label ?? (sad ? '돋보기를 든 귤복이' : '감귤 캐릭터 귤복이'),
      image: true,
      child: CustomPaint(size: Size.square(size), painter: _GyulPainter(sad)),
    );
  }
}

class _GyulPainter extends CustomPainter {
  _GyulPainter(this.sad);
  final bool sad;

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
    final leaf = sad
        ? (Path()..moveTo(53, 16)..quadraticBezierTo(62, 13, 69, 22)..quadraticBezierTo(58, 25, 53, 16))
        : (Path()..moveTo(53, 16)..quadraticBezierTo(65, 6, 77, 14)..quadraticBezierTo(66, 23, 53, 16));
    canvas.drawPath(leaf, Paint()..color = AppColors.oreumSoft);
    canvas.drawPath(leaf, stroke);

    if (sad) {
      // 감은 눈, 시무룩한 입, 돋보기
      canvas.drawPath(Path()..moveTo(34, 54)..quadraticBezierTo(39, 50, 44, 54), stroke);
      canvas.drawPath(Path()..moveTo(56, 54)..quadraticBezierTo(61, 50, 66, 54), stroke);
      canvas.drawPath(Path()..moveTo(44, 70)..quadraticBezierTo(50, 65, 56, 70), stroke);
      canvas.drawCircle(const Offset(84, 30), 7, stroke);
      canvas.drawLine(const Offset(89, 35), const Offset(95, 41), stroke);
    } else {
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
  }

  @override
  bool shouldRepaint(_GyulPainter old) => old.sad != sad;
}

/// 결과 없음: 시무룩한 귤복이 + 제목 + 설명 + (있으면) 버튼 하나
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
          const Gyul(size: 72, sad: true),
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
