"""기상청 날씨누리 '기상특보' 페이지에서 제주 관련 특보만 골라 옵니다.

왜 이 페이지인가: 공공데이터포털의 특보 API 는 인증키가 있어야 하지만,
날씨누리 특보 페이지는 키 없이 열리는 기상청 공식 공개 페이지입니다.
표 모양(특보·수준·해당지역·발표시각·발효시각·해제예고)이 바뀌면 읽을 수 없으므로,
실패하면 빈 목록과 kma_ok=False 를 돌려주고 화면은 "기상청에서 확인하세요" 안내를 보입니다.
(특보를 못 읽어도 날씨 7일 목록은 그대로 보여 줍니다.)
"""

import re
import time
from html.parser import HTMLParser

import httpx

URL = "https://www.weather.go.kr/w/wnuri-fct/weather/warning.do"
CACHE_SECONDS = 300  # 5분 동안은 다시 묻지 않습니다
FAIL_CACHE_SECONDS = 60  # 실패했을 때는 1분 뒤에 다시 시도합니다
HEADER = ["특보", "수준", "해당지역", "발표시각", "발효시각", "해제예고"]
KEYWORD = "제주도"  # 해당지역 글자에 이 말이 들어간 줄만 가져옵니다 (제주도산지·앞바다·먼바다 등)

_cache: dict = {"at": 0.0, "ttl": 0, "value": None}
_http = httpx.Client(timeout=5, headers={"User-Agent": "Mozilla/5.0 (compatible; jeju-hanbakwi)"})


class KmaUnavailable(Exception):
    """특보 페이지를 읽지 못했거나 표 모양이 달라졌을 때."""


class _TableParser(HTMLParser):
    """HTML 안의 표를 [행[(글자, rowspan)]] 로 모읍니다. (표준 라이브러리만 사용)"""

    def __init__(self):
        super().__init__()
        self.tables: list[list[list[tuple[str, int]]]] = []
        self._rows = None
        self._row = None
        self._cell = None

    def handle_starttag(self, tag, attrs):
        if tag == "table":
            self._rows = []
        elif tag == "tr" and self._rows is not None:
            self._row = []
        elif tag in ("td", "th") and self._row is not None:
            span = dict(attrs).get("rowspan") or "1"
            self._cell = ["", int(span) if span.isdigit() else 1]

    def handle_endtag(self, tag):
        if tag in ("td", "th") and self._cell is not None and self._row is not None:
            self._row.append((re.sub(r"\s+", " ", self._cell[0]).strip(), self._cell[1]))
            self._cell = None
        elif tag == "tr" and self._row is not None and self._rows is not None:
            self._rows.append(self._row)
            self._row = None
        elif tag == "table" and self._rows is not None:
            self.tables.append(self._rows)
            self._rows = None

    def handle_data(self, data):
        if self._cell is not None:
            self._cell[0] += data


def split_areas(text: str) -> list[str]:
    """"남해서부먼바다(...),제주도앞바다(...)" → 괄호 밖 쉼표로만 나눈 목록"""
    parts, depth, start = [], 0, 0
    for i, ch in enumerate(text):
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth = max(0, depth - 1)
        elif ch == "," and depth == 0:
            parts.append(text[start:i].strip())
            start = i + 1
    parts.append(text[start:].strip())
    return [p for p in parts if p]


def _short(value: str) -> str:
    """"2026-12-07 09:00" → "12/07 09:00" (올해 안의 일이라 연도는 뺍니다)"""
    m = re.match(r"^\d{4}-(\d\d)-(\d\d)\s*(.*)$", value)
    return f"{m.group(1)}/{m.group(2)} {m.group(3)}".strip() if m else value


def make_text(kind: str, level: str, area: str, effective: str, note: str | None) -> str:
    if level == "예비":
        return f"{kind} 예비특보 · {area} · 발효 예정 {_short(effective)}"
    tail = f" · 해제예고 {note}" if note else ""
    return f"{kind} {level} · {area} · {_short(effective)} 발효{tail}"


def parse_alerts(html: str) -> list[dict]:
    """특보 표에서 제주 관련 줄만 골라 모양을 맞춥니다. 표를 못 찾으면 KmaUnavailable."""
    parser = _TableParser()
    parser.feed(html)
    rows = next(
        (t for t in parser.tables if t and [c[0] for c in t[0]][: len(HEADER)] == HEADER),
        None,
    )
    if rows is None:
        raise KmaUnavailable("특보 표를 찾지 못했어요.")
    alerts, carry_kind, carry_left = [], "", 0
    for row in rows[1:]:
        cells = [c[0] for c in row]
        if len(row) == len(HEADER) - 1 and carry_left > 0:  # 위 칸과 합쳐진(rowspan) 줄은 특보 이름이 빠져 있음
            cells.insert(0, carry_kind)
            carry_left -= 1
        elif len(row) == len(HEADER):
            carry_kind, carry_left = cells[0], max(row[0][1] - 1, 0)
        else:
            continue
        kind, level, area, issued, effective, note = cells
        mine = [a for a in split_areas(area) if KEYWORD in a]
        if not mine:
            continue
        area_text = ",".join(mine)
        note = note or None
        alerts.append(
            {
                "kind": kind,
                "level": level,
                "area": area_text,
                "issued_at": issued,
                "effective_at": effective,
                "release_note": note,
                "text": make_text(kind, level, area_text, effective, note),
            }
        )
    return alerts


def get_alerts() -> dict:
    """{"kma_ok": 읽었는지, "kma_alerts": 제주 특보 목록}. 실패해도 예외를 던지지 않습니다."""
    if _cache["value"] is not None and time.time() - _cache["at"] < _cache["ttl"]:
        return _cache["value"]
    try:
        response = _http.get(URL)
        response.raise_for_status()
        value = {"kma_ok": True, "kma_alerts": parse_alerts(response.text)}
        ttl = CACHE_SECONDS
    except (httpx.HTTPError, KmaUnavailable):
        value = {"kma_ok": False, "kma_alerts": []}
        ttl = FAIL_CACHE_SECONDS
    _cache.update(at=time.time(), ttl=ttl, value=value)
    return value
