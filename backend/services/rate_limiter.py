import time
from collections import defaultdict, deque
from threading import Lock

from core.errors import AppError


class RateLimiter:
    """Bounded in-memory sliding-window rate limiter keyed by client IP."""

    def __init__(
        self,
        *,
        max_requests: int = 10,
        window_seconds: int = 60,
        max_tracked_keys: int = 2000,
    ) -> None:
        self.max_requests = max_requests
        self.window_seconds = window_seconds
        self.max_tracked_keys = max_tracked_keys
        self._hits: dict[str, deque[float]] = defaultdict(deque)
        self._lock = Lock()

    def check(self, key: str) -> None:
        now = time.time()
        with self._lock:
            if len(self._hits) >= self.max_tracked_keys:
                self._prune_expired(now)

            hits = self._hits[key]
            while hits and now - hits[0] > self.window_seconds:
                hits.popleft()
            if len(hits) >= self.max_requests:
                raise AppError(
                    message="Too many requests. Please wait a minute and try again.",
                    code="RATE_LIMIT_EXCEEDED",
                    status_code=429,
                )
            hits.append(now)

    def _prune_expired(self, now: float) -> None:
        stale_keys = [
            k
            for k, q in self._hits.items()
            if not q or now - q[-1] > self.window_seconds
        ]
        for k in stale_keys:
            del self._hits[k]
        while len(self._hits) >= self.max_tracked_keys:
            oldest_key = next(iter(self._hits))
            del self._hits[oldest_key]
