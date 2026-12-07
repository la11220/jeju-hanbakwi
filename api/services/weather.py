"""날씨: Open-Meteo(무료, 키 없음)에서 받아 우리 화면에 맞는 모양으로 바꿉니다."""

import time

import httpx

from services import kma_alerts

# 날씨를 볼 두 곳 (위도, 경도)
PLACES = {"제주시": (33.4996, 126.5312), "서귀포시": (33.2541, 126.5600)}

URL = "https://api.open-meteo.com/v1/forecast"
FORECAST_DAYS = 7  # 오늘(접속일)부터 일주일
CACHE_SECONDS = 600  # 10분 동안은 다시 묻지 않습니다 (속도 + 상대 서버 배려)
_cache: dict = {"at": 0.0, "value": None}

# 연결은 한 번만 만들어 두 지역을 이어서 받습니다. (매번 새로 만들면 지역마다 1초쯤 걸립니다)
# 응답이 5초 넘게 없으면 포기합니다. 날씨가 없어도 나머지 화면은 보여 줄 수 있기 때문입니다.
_http = httpx.Client(timeout=5)

# 강풍 참고 기준 (m/s). 기상청 육상 강풍 주의보·경보 기준과 같은 숫자입니다.
# 다만 우리는 예보 값으로 계산하므로 공식 특보가 아닙니다. (docs/api.md 참고)
WIND_CAUTION = 14.0
WIND_WARNING = 21.0


class WeatherUnavailable(Exception):
    """날씨 서비스가 응답하지 않을 때."""


def describe(code: int) -> tuple[str, str]:
    """날씨 번호(WMO 코드) → (한글 이름, 아이콘 이름)"""
    if code == 0:
        return "맑음", "sun"
    if code == 1:
        return "대체로 맑음", "sun"
    if code == 2:
        return "구름 조금", "cloud"
    if code == 3:
        return "흐림", "cloud"
    if code in (45, 48):
        return "안개", "fog"
    if 51 <= code <= 57:
        return "이슬비", "rain"
    if 61 <= code <= 67:
        return "비", "rain"
    if 71 <= code <= 77 or code in (85, 86):
        return "눈", "snow"
    if 80 <= code <= 82:
        return "소나기", "rain"
    if code >= 95:
        return "뇌우", "rain"
    return "흐림", "cloud"


def parse_days(data: dict) -> list[dict]:
    """Open-Meteo 응답(날짜별 배열 여러 개) → 날짜 하나에 값이 모인 목록"""
    daily = data["daily"]
    count = len(daily["time"])
    rain_probs = daily.get("precipitation_probability_max", [None] * count)
    wind_max = daily.get("wind_speed_10m_max", [None] * count)
    gust_max = daily.get("wind_gusts_10m_max", [None] * count)
    days = []
    for i, day in enumerate(daily["time"]):
        label, icon = describe(int(daily["weather_code"][i]))
        rain = rain_probs[i]
        days.append(
            {
                "date": day,
                "label": label,
                "icon": icon,
                "temp_min": daily["temperature_2m_min"][i],
                "temp_max": daily["temperature_2m_max"][i],
                "rain_prob": int(rain) if rain is not None else None,
                "wind_max": _round1(wind_max[i]),
                "gust_max": _round1(gust_max[i]),
            }
        )
    return days


def _round1(value):
    return round(float(value), 1) if value is not None else None


def is_rainy(day: dict) -> bool:
    """비·눈이 오거나 강수 확률이 60% 이상이면 "실내가 좋은 날"로 봅니다."""
    return day["icon"] in ("rain", "snow") or (day.get("rain_prob") or 0) >= 60


def wind_advisory(area: str, day: dict) -> dict | None:
    """하루 최대 풍속이 기준을 넘으면 참고 표시 한 건. 기준 아래면 None."""
    wind = day.get("wind_max")
    if wind is None or wind < WIND_CAUTION:
        return None
    level = "warning" if wind >= WIND_WARNING else "caution"
    name = "강풍 경보" if level == "warning" else "강풍 주의"
    return {
        "area": area,
        "date": day["date"],
        "kind": "wind",
        "level": level,
        "text": f"{name} (최대 풍속 {wind}m/s)",
    }


def build_weather(areas: list[dict]) -> dict:
    today = [area["days"][0] for area in areas if area["days"]]
    rainy = any(is_rainy(day) for day in today)
    if rainy:
        message = "오늘 제주는 비 소식이 있어요. 실내 코스를 추천해요."
    else:
        label = today[0]["label"] if today else "알 수 없음"
        message = f"오늘 제주는 {label}. 바깥 나들이 하기 좋아요."
    advisories = [
        advisory
        for area in areas
        for day in area["days"]
        if (advisory := wind_advisory(area["area"], day)) is not None
    ]
    return {"rainy_today": rainy, "message": message, "advisories": advisories, "areas": areas}


def get_weather() -> dict:
    """7일 날씨·강풍 참고 표시에 기상청 제주 특보를 덧붙입니다. 특보는 따로(더 짧게) 모아 두고, 못 읽어도 날씨는 그대로."""
    return {**_get_forecast(), **kma_alerts.get_alerts()}


def _get_forecast() -> dict:
    """제주시·서귀포시 오늘부터 7일 날씨와 강풍 참고 표시."""
    if _cache["value"] and time.time() - _cache["at"] < CACHE_SECONDS:
        return _cache["value"]
    areas = []
    try:
        for name, (lat, lng) in PLACES.items():
            response = _http.get(
                URL,
                params={
                    "latitude": lat,
                    "longitude": lng,
                    "daily": "weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max,wind_gusts_10m_max",
                    "wind_speed_unit": "ms",
                    "timezone": "Asia/Seoul",
                    "forecast_days": FORECAST_DAYS,
                },
            )
            response.raise_for_status()
            areas.append({"area": name, "days": parse_days(response.json())})
    except (httpx.HTTPError, KeyError, ValueError) as error:
        raise WeatherUnavailable(str(error)) from error
    value = build_weather(areas)
    _cache.update(at=time.time(), value=value)
    return value
