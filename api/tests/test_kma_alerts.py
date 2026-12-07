"""기상청 제주 특보 테스트. 진짜 날씨누리를 부르지 않고 가짜 HTML 로 확인합니다."""

import httpx
import pytest
from fastapi.testclient import TestClient

import main
from deps import get_weather_service
from services import kma_alerts as k
from services import weather as w

HEAD = "<tr><th>특보</th><th>수준</th><th>해당지역</th><th>발표시각</th><th>발효시각</th><th>해제예고</th></tr>"


def row(kind, level, area, issued, effective, note="", span=1):
    return (
        f'<tr><td rowspan="{span}">{kind}</td><td><span>{level}</span></td><td class="txt-left">{area}</td>'
        f"<td>{issued}</td><td>{effective}</td><td>{note}</td></tr>"
    )


def page(*rows):
    return f"<html><body><table>{HEAD}{''.join(rows)}</table></body></html>"


SAMPLE = page(
    row("강풍", "주의보", "제주도(추자도)", "2026-12-07 08:00", "2026-12-07 09:00", "8일 오전(09시~12시)"),
    row("강풍", "주의보", "울릉도.독도", "2026-12-05 21:00", "2026-12-05 21:00", "10일 밤(21시~24시)"),
    row("강풍", "예비", "제주도(제주도산지)", "2026-12-06 16:00", "2026-12-07 오후(12~18시)"),
    row("풍랑", "주의보", "남해서부먼바다(남해서부서쪽먼바다),제주도앞바다(제주도동부앞바다,제주도서부앞바다)", "2026-12-07 08:00", "2026-12-07 10:00", "8일 밤(21시 ~ 24시)"),
)


@pytest.fixture(autouse=True)
def clear_cache():
    k._cache.update(at=0.0, ttl=0, value=None)
    yield
    k._cache.update(at=0.0, ttl=0, value=None)


def test_parse_keeps_only_jeju_rows():
    alerts = k.parse_alerts(SAMPLE)
    assert [a["area"] for a in alerts] == [
        "제주도(추자도)",
        "제주도(제주도산지)",
        "제주도앞바다(제주도동부앞바다,제주도서부앞바다)",  # 다른 해역은 빠지고 제주도 쪽만
    ]


def test_text_for_active_and_preliminary_alerts():
    alerts = k.parse_alerts(SAMPLE)
    assert alerts[0]["text"] == "강풍 주의보 · 제주도(추자도) · 12/07 09:00 발효 · 해제예고 8일 오전(09시~12시)"
    assert alerts[0]["release_note"] == "8일 오전(09시~12시)"
    assert alerts[1]["level"] == "예비"
    assert alerts[1]["text"] == "강풍 예비특보 · 제주도(제주도산지) · 발효 예정 12/07 오후(12~18시)"
    assert alerts[1]["release_note"] is None


def test_split_areas_ignores_commas_inside_parentheses():
    assert k.split_areas("가(나,다),제주도앞바다(라,마)") == ["가(나,다)", "제주도앞바다(라,마)"]


def test_rowspan_rows_inherit_the_kind():
    merged = (
        '<tr><td rowspan="2">대설</td><td>주의보</td><td>제주도(제주도산지)</td><td>a</td><td>2026-12-07 09:00</td><td></td></tr>'
        "<tr><td>경보</td><td>제주도(제주도산지)</td><td>b</td><td>2026-12-07 12:00</td><td></td></tr>"
    )
    alerts = k.parse_alerts(page(merged))
    assert [(a["kind"], a["level"]) for a in alerts] == [("대설", "주의보"), ("대설", "경보")]


def test_no_jeju_alerts_gives_empty_list():
    assert k.parse_alerts(page(row("강풍", "주의보", "울릉도.독도", "x", "y"))) == []


def test_changed_page_raises():
    with pytest.raises(k.KmaUnavailable):
        k.parse_alerts("<html><body><table><tr><td>다른 표</td></tr></table></body></html>")


class FakeResponse:
    def __init__(self, text, status=200):
        self.text, self.status = text, status

    def raise_for_status(self):
        if self.status >= 400:
            raise httpx.HTTPStatusError("x", request=None, response=None)


def test_get_alerts_reads_and_caches(monkeypatch):
    calls = []
    monkeypatch.setattr(k._http, "get", lambda url: calls.append(url) or FakeResponse(SAMPLE))
    first = k.get_alerts()
    assert first["kma_ok"] is True and len(first["kma_alerts"]) == 3
    k.get_alerts()
    assert len(calls) == 1  # 5분 안에는 다시 묻지 않음


def test_get_alerts_failure_is_not_an_error(monkeypatch):
    def boom(url):
        raise httpx.ConnectError("끊김")

    monkeypatch.setattr(k._http, "get", boom)
    assert k.get_alerts() == {"kma_ok": False, "kma_alerts": []}


def test_get_alerts_changed_page_marks_not_ok(monkeypatch):
    monkeypatch.setattr(k._http, "get", lambda url: FakeResponse("<html>점검 중</html>"))
    assert k.get_alerts() == {"kma_ok": False, "kma_alerts": []}


def test_get_weather_adds_alerts_even_when_forecast_is_cached(monkeypatch):
    monkeypatch.setattr(w, "_get_forecast", lambda: {"rainy_today": False, "message": "m", "advisories": [], "areas": []})
    monkeypatch.setattr(k._http, "get", lambda url: FakeResponse(SAMPLE))
    value = w.get_weather()
    assert value["kma_ok"] is True and value["message"] == "m"
    assert value["kma_alerts"][0]["kind"] == "강풍"


def test_weather_endpoint_includes_kma_fields():
    fake = lambda: {
        "rainy_today": False,
        "message": "m",
        "advisories": [],
        "kma_ok": True,
        "kma_alerts": k.parse_alerts(SAMPLE),
        "areas": [{"area": "제주시", "days": []}],
    }
    main.app.dependency_overrides[get_weather_service] = lambda: fake
    try:
        body = TestClient(main.app).get("/weather").json()
    finally:
        main.app.dependency_overrides.clear()
    assert body["kma_ok"] is True
    assert body["kma_alerts"][0]["text"].startswith("강풍 주의보")
    assert set(body["kma_alerts"][0]) == {"kind", "level", "area", "issued_at", "effective_at", "release_note", "text"}
