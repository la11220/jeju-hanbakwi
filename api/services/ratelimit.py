"""호출 횟수 제한 (슬라이딩 창). 사람마다 1분에 몇 번까지만 허용합니다.

서버 프로세스 메모리에 세므로 서버가 여러 대(또는 서버리스 여러 개)면 대수만큼 느슨해집니다.
정확한 한도는 DB 에 세는 무료 횟수(chat_usage)가 맡고, 이것은 짧은 시간의 연타를 막는 안전망입니다.
"""

import time
from collections import defaultdict, deque


class RateLimiter:
    def __init__(self, max_calls: int, per_seconds: float = 60, clock=time.monotonic):
        self.max_calls = max_calls
        self.per_seconds = per_seconds
        self.clock = clock               # 테스트에서 시계를 바꿔 끼웁니다
        self.calls = defaultdict(deque)  # {키: 최근 호출 시각들}

    def allow(self, key: str) -> bool:
        """호출을 허용하면 기록하고 True, 한도를 넘으면 False."""
        now = self.clock()
        q = self.calls[key]
        while q and now - q[0] >= self.per_seconds:
            q.popleft()
        if len(q) >= self.max_calls:
            return False
        q.append(now)
        return True
