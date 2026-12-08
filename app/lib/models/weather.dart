// 날씨 응답(서버 GET /weather, api/schemas.py 의 Weather 와 같은 모양)

class WeatherDay {
  const WeatherDay({
    required this.date,
    required this.label,
    required this.icon,
    required this.tempMin,
    required this.tempMax,
    this.rainProb,
    this.windMax,
    this.gustMax,
  });

  final String date; // 2026-12-08
  final String label; // 맑음 · 구름 · 비 …
  final String icon; // sun · cloud · rain · snow · fog (수채화 그림 이름)
  final double tempMin;
  final double tempMax;
  final int? rainProb;
  final double? windMax;
  final double? gustMax;

  factory WeatherDay.fromJson(Map<String, dynamic> j) => WeatherDay(
        date: j['date'] as String,
        label: j['label'] as String,
        icon: j['icon'] as String,
        tempMin: (j['temp_min'] as num).toDouble(),
        tempMax: (j['temp_max'] as num).toDouble(),
        rainProb: (j['rain_prob'] as num?)?.toInt(),
        windMax: (j['wind_max'] as num?)?.toDouble(),
        gustMax: (j['gust_max'] as num?)?.toDouble(),
      );
}

class WeatherArea {
  const WeatherArea({required this.area, required this.days});
  final String area; // 제주시 · 서귀포시
  final List<WeatherDay> days;

  factory WeatherArea.fromJson(Map<String, dynamic> j) => WeatherArea(
        area: j['area'] as String,
        days: [for (final d in j['days'] as List) WeatherDay.fromJson(d as Map<String, dynamic>)],
      );
}

/// 강풍 참고 표시(예보 값으로 계산한 것. 공식 특보가 아님)
class WeatherAdvisory {
  const WeatherAdvisory({required this.area, required this.date, required this.level, required this.text});
  final String area;
  final String date;
  final String level; // caution · warning
  final String text;

  factory WeatherAdvisory.fromJson(Map<String, dynamic> j) => WeatherAdvisory(
        area: j['area'] as String,
        date: j['date'] as String,
        level: j['level'] as String,
        text: j['text'] as String,
      );
}

/// 기상청이 발표한 제주 특보 한 줄
class KmaAlert {
  const KmaAlert({required this.kind, required this.level, required this.area, required this.text});
  final String kind; // 강풍 · 풍랑 · 호우 …
  final String level; // 주의보 · 경보 · 예비
  final String area;
  final String text; // 화면에 그대로 보이는 한 줄

  factory KmaAlert.fromJson(Map<String, dynamic> j) => KmaAlert(
        kind: j['kind'] as String,
        level: j['level'] as String,
        area: j['area'] as String,
        text: j['text'] as String,
      );
}

class Weather {
  const Weather({
    required this.rainyToday,
    required this.message,
    required this.advisories,
    required this.kmaAlerts,
    required this.kmaOk,
    required this.areas,
  });

  final bool rainyToday;
  final String message;
  final List<WeatherAdvisory> advisories;
  final List<KmaAlert> kmaAlerts;
  final bool kmaOk; // false 면 "없음"이 아니라 "불러오지 못함"
  final List<WeatherArea> areas;

  factory Weather.fromJson(Map<String, dynamic> j) => Weather(
        rainyToday: j['rainy_today'] as bool,
        message: j['message'] as String,
        advisories: [for (final a in (j['advisories'] as List? ?? [])) WeatherAdvisory.fromJson(a as Map<String, dynamic>)],
        kmaAlerts: [for (final a in (j['kma_alerts'] as List? ?? [])) KmaAlert.fromJson(a as Map<String, dynamic>)],
        kmaOk: j['kma_ok'] as bool? ?? false,
        areas: [for (final a in j['areas'] as List) WeatherArea.fromJson(a as Map<String, dynamic>)],
      );
}
