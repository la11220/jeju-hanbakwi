import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../app_scope.dart';
import '../models/weather.dart';
import '../theme.dart';
import 'state_views.dart';

/// 홈의 "제주 날씨" (웹 시안 홈 맨 아래와 같은 내용).
/// 위에는 오늘 · 내일만 보이고, 기상특보와 7일 표는 접어 둡니다.
/// 날씨를 못 받아도 홈의 나머지 화면은 그대로 보입니다.
class WeatherSection extends StatefulWidget {
  const WeatherSection({super.key});

  @override
  State<WeatherSection> createState() => _WeatherSectionState();
}

class _WeatherSectionState extends State<WeatherSection> {
  Weather? _weather;
  String? _error;
  bool _loading = true;
  int _requestId = 0; // 다시 시도를 여러 번 눌러도 마지막 응답만 씁니다

  // 서버 주소는 InheritedWidget(AppScope)에서 꺼내므로 initState 가 아니라 여기서 처음 한 번만 부릅니다.
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _load();
  }

  Future<void> _load() async {
    final id = ++_requestId;
    final api = AppScope.of(context).api;
    try {
      final w = await api.getWeather();
      if (!mounted || id != _requestId) return;
      setState(() {
        _weather = w;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('제주 날씨', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        if (_loading)
          const LoadingView(message: '날씨를 불러오는 중이에요…')
        else if (_error != null)
          ErrorView(message: '날씨를 불러오지 못했어요. 잠시 뒤에 다시 열어 주세요.', onRetry: _retry)
        else
          _WeatherBody(weather: _weather!),
      ],
    );
  }
}

class _WeatherBody extends StatelessWidget {
  const _WeatherBody({required this.weather});
  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final alerts = weather.kmaAlerts;
    // 경보가 있으면 특보를 펼쳐 두고, 없으면 제목만 보여 줍니다
    final hasWarning = alerts.any((a) => a.level == '경보');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(weather.message, style: const TextStyle(height: 1.6)),
        const SizedBox(height: 10),
        for (final a in weather.areas) _AreaToday(area: a),
        const SizedBox(height: 6),
        _Box(
          child: ExpansionTile(
            initiallyExpanded: hasWarning,
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 8),
            title: Text(
              weather.kmaOk ? '[기상특보] 기상청 발표 · 제주 ${alerts.length}건' : '[기상특보] 기상청 발표 · 제주',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            children: [
              if (!weather.kmaOk)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('기상청 특보를 불러오지 못했어요. 기상청 날씨누리에서 확인하세요.',
                      style: TextStyle(color: AppColors.muted)),
                )
              else if (alerts.isEmpty)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('지금 제주 지역에 발효 중인 특보가 없어요.', style: TextStyle(color: AppColors.muted)),
                )
              else
                for (final a in alerts) _AlertLine(alert: a),
            ],
          ),
        ),
        for (final a in weather.advisories)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '[강풍 참고] ${a.area} ${_wxDate(a.date)} · ${a.text}',
              style: TextStyle(color: a.level == 'warning' ? AppColors.danger : AppColors.ink, height: 1.5),
            ),
          ),
        if (weather.advisories.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('※ 예보 값으로 계산한 참고 표시예요. 공식 특보는 위 [기상특보]와 기상청에서 확인하세요.',
                style: TextStyle(color: AppColors.muted, fontSize: 12)),
          ),
        const SizedBox(height: 6),
        _Box(
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 8),
            title: const Text('7일 날씨 보기', style: TextStyle(fontWeight: FontWeight.w800)),
            children: [for (final a in weather.areas) _WeekTable(area: a)],
          ),
        ),
      ],
    );
  }
}

/// 한 지역의 오늘 · 내일 칸
class _AreaToday extends StatelessWidget {
  const _AreaToday({required this.area});
  final WeatherArea area;

  @override
  Widget build(BuildContext context) {
    final days = area.days;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _Box(
        soft: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(area.area, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Row(children: [
              if (days.isNotEmpty) Expanded(child: _DayCell(label: '오늘', day: days[0])),
              if (days.length > 1) Expanded(child: _DayCell(label: '내일', day: days[1])),
            ]),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.label, required this.day});
  final String label;
  final WeatherDay day;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Image.asset('assets/img/weather/${day.icon}.webp', width: 40, height: 40, semanticLabel: day.label),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$label · ${day.label}', style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(
              '${_temp(day)}${day.rainProb == null ? '' : ' · 강수 ${day.rainProb}%'}',
              style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
            ),
          ],
        ),
      ),
    ]);
  }
}

class _AlertLine extends StatelessWidget {
  const _AlertLine({required this.alert});
  final KmaAlert alert;

  @override
  Widget build(BuildContext context) {
    // 경보는 빨강, 주의보는 주황, 예비특보는 회색으로 표시합니다(웹과 같은 구분)
    final (label, color) = switch (alert.level) {
      '경보' => ('경보', AppColors.danger),
      '주의보' => ('주의보', AppColors.route),
      _ => ('예비특보', AppColors.muted),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(AppRadius.pill)),
          child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(alert.text, style: const TextStyle(height: 1.5))),
      ]),
    );
  }
}

/// 7일 표 한 지역 (날짜 · 날씨 · 기온 · 강수 · 최대 풍속 · 최대 돌풍)
class _WeekTable extends StatelessWidget {
  const _WeekTable({required this.area});
  final WeatherArea area;

  @override
  Widget build(BuildContext context) {
    const head = TextStyle(fontWeight: FontWeight.w800, fontSize: 12);
    const cell = TextStyle(fontSize: 12.5);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${area.area} 7일 날씨', style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(children: [
                for (final h in ['날짜', '날씨', '기온', '강수', '최대 풍속', '최대 돌풍'])
                  Padding(padding: const EdgeInsets.all(6), child: Text(h, style: head)),
              ]),
              for (final d in area.days)
                TableRow(children: [
                  Padding(padding: const EdgeInsets.all(6), child: Text(_wxDate(d.date), style: cell)),
                  Padding(
                    padding: const EdgeInsets.all(6),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Image.asset('assets/img/weather/${d.icon}.webp', width: 22, height: 22, semanticLabel: d.label),
                      const SizedBox(width: 4),
                      Text(d.label, style: cell),
                    ]),
                  ),
                  Padding(padding: const EdgeInsets.all(6), child: Text(_temp(d), style: cell)),
                  Padding(padding: const EdgeInsets.all(6), child: Text(d.rainProb == null ? '-' : '${d.rainProb}%', style: cell)),
                  Padding(padding: const EdgeInsets.all(6), child: Text(_wind(d.windMax), style: cell)),
                  Padding(padding: const EdgeInsets.all(6), child: Text(_wind(d.gustMax), style: cell)),
                ]),
            ],
          ),
        ),
      ]),
    );
  }
}

/// 회색 상자(접기 목록을 감싸는 용도). soft 면 옅은 바탕을 씁니다.
class _Box extends StatelessWidget {
  const _Box({required this.child, this.soft = false});
  final Widget child;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      decoration: BoxDecoration(
        color: soft ? AppColors.soft : AppColors.bg,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: child,
    );
  }
}

const _weekNames = ['월', '화', '수', '목', '금', '토', '일'];

/// 2026-12-08 → 12/8(화) (웹의 wxDate 와 같은 모양)
String _wxDate(String iso) {
  final d = DateTime.parse(iso);
  return '${d.month}/${d.day}(${_weekNames[d.weekday - 1]})';
}

String _temp(WeatherDay d) => '${d.tempMin.round()}° / ${d.tempMax.round()}°';

String _wind(double? v) => v == null ? '-' : '${v}m/s';
