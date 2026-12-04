"""날씨 테스트. 진짜 Open-Meteo 를 부르지 않고 가짜 응답으로 확인합니다."""

from fastapi.testclient import TestClient

import main
from deps import get_weather_service
from services import weather as w
from services.weather import WeatherUnavailable


def make_open_meteo(times, codes, wind, gust=None):
    """Open-Meteo 응답 모양(날짜별 배열)을 흉내 냅니다."""
    n = len(times)
    return {
        "daily": {
            "time": times,
            "weather_code": codes,
            "temperature_2m_max": [12.0] * n,
            "temperature_2m_min": [8.0] * n,
            "precipitation_probability_max": [10] * n,
            "wind_speed_10m_max": wind,
            "wind_gusts_10m_max": gust or [v + 3 for v in wind],
        }
    }


def test_describe_maps_codes_to_icons():
    assert w.describe(0) == ("맑음", "sun")
    assert w.describe(61) == ("비", "rain")
    assert w.describe(75) == ("눈", "snow")
    assert w.describe(45) == ("안개", "fog")


def test_parse_days_returns_seven_days_with_wind():
    times = [f"2026-12-{d:02d}" for d in range(4, 11)]
    data = make_open_meteo(times, [0] * 7, [5.0, 14.0, 21.0, 3.0, 2.0, 1.0, 9.5])
    days = w.parse_days(data)
    assert len(days) == 7
    assert days[0]["date"] == "2026-12-04"
    assert days[2]["wind_max"] == 21.0
    assert days[2]["gust_max"] == 24.0


def test_wind_advisory_levels():
    base = {"date": "2026-12-05"}
    assert w.wind_advisory("제주시", {**base, "wind_max": 13.9}) is None
    assert w.wind_advisory("제주시", {**base, "wind_max": None}) is None
    caution = w.wind_advisory("제주시", {**base, "wind_max": 14.0})
    assert caution["level"] == "caution" and caution["kind"] == "wind"
    warning = w.wind_advisory("서귀포시", {**base, "wind_max": 21.0})
    assert warning["level"] == "warning" and warning["area"] == "서귀포시"


def test_build_weather_collects_advisories_and_rain_message():
    times = ["2026-12-04", "2026-12-05"]
    jeju = w.parse_days(make_open_meteo(times, [61, 0], [6.0, 15.0]))
    seogwipo = w.parse_days(make_open_meteo(times, [0, 0], [4.0, 22.0]))
    value = w.build_weather([{"area": "제주시", "days": jeju}, {"area": "서귀포시", "days": seogwipo}])
    assert value["rainy_today"] is True
    assert "실내 코스" in value["message"]
    assert [(a["area"], a["level"]) for a in value["advisories"]] == [("제주시", "caution"), ("서귀포시", "warning")]


def test_weather_endpoint_uses_injected_service():
    fake = lambda: {
        "rainy_today": False,
        "message": "오늘 제주는 맑음. 바깥 나들이 하기 좋아요.",
        "advisories": [],
        "areas": [{"area": "제주시", "days": []}],
    }
    main.app.dependency_overrides[get_weather_service] = lambda: fake
    try:
        res = TestClient(main.app).get("/weather")
    finally:
        main.app.dependency_overrides.clear()
    assert res.status_code == 200
    assert res.json()["advisories"] == []


def test_weather_endpoint_returns_503_when_service_down():
    def down():
        raise WeatherUnavailable("timeout")

    main.app.dependency_overrides[get_weather_service] = lambda: down
    try:
        res = TestClient(main.app).get("/weather")
    finally:
        main.app.dependency_overrides.clear()
    assert res.status_code == 503
