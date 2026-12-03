import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../scene.dart';
import '../scene_data.dart';
import '../theme.dart';

/// 동선 화면의 제주 지도 그림(가로 600 × 세로 360 기준). 웹 시안의 drawMap 과 같은 그림입니다.
/// 실제 해안선 위에 고른 지역을 칠하고 그 지역이 꽉 차게 확대한 뒤, 도는 순서대로 번호 핀과 선으로 잇습니다.
/// 칸을 누르면 [onSelect] 로 그 지역 열쇠를 넘깁니다.
class IslandMap extends StatelessWidget {
  const IslandMap({super.key, required this.spots, required this.focus, required this.onSelect});
  final List<SceneSpot> spots;
  final String focus; // 고른 지역 열쇠
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final course = inArea(spots, focus);
    final area = areaByKey(focus);
    final box = zoomBox(course);
    return Semantics(
      label: '제주 지도. ${area?.name ?? ''} 코스: ${[for (var i = 0; i < course.length; i++) '${i + 1}. ${course[i].name}'].join(', ')}',
      child: AspectRatio(
        aspectRatio: mapW / mapH,
        child: LayoutBuilder(
          builder: (context, size) => GestureDetector(
            onTapUp: (d) {
              // 누른 자리를 (확대한) 지도 좌표로 바꿔 어느 구역인지 찾습니다.
              final p = Offset(box.left + d.localPosition.dx / size.maxWidth * box.width,
                  box.top + d.localPosition.dy / size.maxHeight * box.height);
              for (final a in areas) {
                if (zonePaths[a.key]!.contains(p)) {
                  onSelect(a.key);
                  return;
                }
              }
            },
            child: CustomPaint(
              size: Size(size.maxWidth, size.maxHeight),
              painter: _MapPainter(spots, focus, course, box),
            ),
          ),
        ),
      ),
    );
  }
}

Offset _xy((double, double) p) {
  final (x, y) = latLngToMap(p.$1, p.$2);
  return Offset(x, y);
}

Path _polygon(List<Offset> pts) => Path()..addPolygon(pts, true);

/// 섬 모양과 이웃 섬, 구역 경계선(지도 좌표)
final Path islandPath = _polygon([for (final p in coast) _xy(p)]);
final List<Path> isletPaths = [for (final i in islets) _polygon([for (final p in i) _xy(p)])];
final Map<String, List<Offset>> divideLines = {for (final e in divides.entries) e.key: [for (final p in e.value) _xy(p)]};

/// 네 구역의 칸 모양: 경계선을 지도 가장자리까지 늘려 나눕니다(웹 시안의 ZONE_SHAPE).
final Map<String, Path> zonePaths = () {
  final w = divideLines['west']!, e = divideLines['east']!, n = divideLines['north']!, s = divideLines['south']!;
  List<Offset> rev(List<Offset> l) => l.reversed.toList();
  final wE = Offset(0, w.first.dy), eE = Offset(mapW, e.last.dy);
  final nE = Offset(n.last.dx, 0), sE = Offset(s.last.dx, mapH);
  return {
    'jeju-west': _polygon([Offset.zero, nE, ...rev(n), ...rev(w).skip(1), wE]),
    'jeju-east': _polygon([nE, const Offset(mapW, 0), eE, ...rev(e), ...n.skip(1)]),
    'seogwipo-west': _polygon([wE, ...w, ...s.skip(1), sE, const Offset(0, mapH)]),
    'seogwipo-east': _polygon([...e, eE, const Offset(mapW, mapH), sE, ...rev(s)]),
  };
}();

/// 고른 구역의 촬영지가 지도 칸에 꽉 차도록 확대할 창. 가로·세로 비율(600:360)은 그대로, 최대 2.4배.
Rect zoomBox(List<SceneSpot> list) {
  if (list.isEmpty) return const Rect.fromLTWH(0, 0, mapW, mapH);
  const pad = 34.0;
  final xs = list.map((s) => s.x), ys = list.map((s) => s.y);
  final minX = xs.reduce(math.min), maxX = xs.reduce(math.max), minY = ys.reduce(math.min), maxY = ys.reduce(math.max);
  final z = [2.4, mapW / (maxX - minX + pad * 2), mapH / (maxY - minY + pad * 2)].reduce(math.min).clamp(1.0, 2.4);
  final w = mapW / z, h = mapH / z;
  final left = ((minX + maxX) / 2 - w / 2).clamp(0.0, mapW - w), top = ((minY + maxY) / 2 - h / 2).clamp(0.0, mapH - h);
  return Rect.fromLTWH(left, top, w, h);
}

/// 실제 위치가 가까운 촬영지는 번호 동그라미가 겹쳐서, 겹치는 것끼리 조금씩 밀어 냅니다.
List<Offset> spread(List<SceneSpot> list, double gap) {
  final at = [for (final s in list) Offset(s.x, s.y)];
  for (var round = 0; round < 40; round++) {
    var moved = false;
    for (var i = 0; i < at.length; i++) {
      for (var j = i + 1; j < at.length; j++) {
        final dx = at[j].dx - at[i].dx, dy = at[j].dy - at[i].dy;
        final d = math.max(math.sqrt(dx * dx + dy * dy), 0.01);
        if (d >= gap) continue;
        final push = (gap - d) / 2, ux = d > 0.01 ? dx / d : 1.0, uy = d > 0.01 ? dy / d : 0.0;
        at[i] = at[i] - Offset(ux * push, uy * push);
        at[j] = at[j] + Offset(ux * push, uy * push);
        moved = true;
      }
    }
    if (!moved) break;
  }
  return at;
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.spots, this.focus, this.course, this.box);
  final List<SceneSpot> spots;
  final String focus;
  final List<SceneSpot> course;
  final Rect box;

  void _text(Canvas canvas, String text, Offset center, {required double size, FontWeight weight = FontWeight.w500, Color color = AppColors.muted}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: 'Pretendard', fontSize: size, fontWeight: weight, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 확대해도 글자·핀 크기가 그대로 보이도록 크기 값에 k(= 1/배율)를 곱합니다.
    final z = mapW / box.width, k = 1 / z;
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / mapW * z, size.height / mapH * z);
    canvas.translate(-box.left, -box.top);
    Paint stroke(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = c;

    // 바다 · 섬 바탕 · 이웃 섬
    canvas.drawRect(const Rect.fromLTWH(-20, -20, mapW + 40, mapH + 40), Paint()..color = AppColors.seaSoft);
    canvas.drawPath(islandPath, Paint()..color = AppColors.bg);
    for (final p in isletPaths) {
      canvas.drawPath(p, Paint()..color = AppColors.bg);
      canvas.drawPath(p, stroke(AppColors.ink.withValues(alpha: 0.9), 1.5));
    }

    // 섬 안쪽: 한라산 둘레 등고선(장식) · 고른 구역 · 구역 경계(점선)
    final peak = _xy(halla);
    canvas.save();
    canvas.clipPath(islandPath);
    for (final (rx, ry) in const [(34.0, 15.0), (72.0, 32.0), (118.0, 52.0)]) {
      canvas.drawOval(Rect.fromCenter(center: peak, width: rx * 2, height: ry * 2), stroke(AppColors.line, 1.5));
    }
    final area = areaByKey(focus);
    if (area != null) {
      // 고른 칸은 색에 더해 굵은 테두리로도 표시합니다(색을 구별하기 어려운 사람도 알아보게).
      canvas.drawPath(zonePaths[focus]!, Paint()..color = toneColor(area.tone).$2);
      canvas.drawPath(zonePaths[focus]!, stroke(AppColors.ink, 4));
    }
    for (final line in divideLines.values) {
      _dashed(canvas, line, stroke(AppColors.muted.withValues(alpha: 0.7), 1.5), 4 * k, 5 * k);
    }
    canvas.restore();

    // 섬 테두리와 한라산
    canvas.drawPath(islandPath, stroke(AppColors.ink.withValues(alpha: 0.8), 1.5));
    canvas.drawPath(
        Path()
          ..moveTo(peak.dx - 12 * k, peak.dy + 8 * k)
          ..relativeLineTo(12 * k, -18 * k)
          ..relativeLineTo(12 * k, 18 * k),
        stroke(AppColors.muted, 2));
    _text(canvas, '한라산', peak + Offset(0, 20 * k), size: 11 * k);

    // 코스 선
    if (course.length > 1) {
      canvas.drawPath(_polyline([for (final s in course) Offset(s.x, s.y)]), stroke(AppColors.route, 3));
    }

    // 다른 지역 점(흐리게) → 고른 지역 번호 핀. 밀어 낸 핀은 실제 자리에 작은 점과 가는 선을 남깁니다.
    for (final s in spots.where((s) => s.area != focus)) {
      canvas.drawCircle(Offset(s.x, s.y), 3.5 * k, Paint()..color = AppColors.muted.withValues(alpha: 0.45));
    }
    final pins = spread(course, 23 * k);
    for (var i = 0; i < course.length; i++) {
      final real = Offset(course[i].x, course[i].y), c = pins[i];
      if ((c - real).distance > 2 * k) {
        canvas.drawLine(real, c, stroke(AppColors.route, 1.2));
        canvas.drawCircle(real, 2.5 * k, Paint()..color = AppColors.route);
      }
      canvas.drawCircle(c, 11 * k, Paint()..color = AppColors.bg);
      canvas.drawCircle(c, 11 * k, stroke(AppColors.route, 2.5));
      _text(canvas, '${i + 1}', c, size: 12.5 * k, weight: FontWeight.w800, color: AppColors.ink);
    }
  }

  Path _polyline(List<Offset> pts) {
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final o in pts.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    return p;
  }

  void _dashed(Canvas canvas, List<Offset> pts, Paint paint, double dash, double gap) {
    for (final metric in _polyline(pts).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, math.min(d + dash, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.focus != focus || old.spots != spots;
}
