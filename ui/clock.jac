"""The page's clock: the moment, and times said the way the reader's own locale says them."""

def now_s -> float;

def hhmm(at: float) -> str;

def day_of(at: float) -> str;

def short_day(at: float) -> str;

def day_key(at: float) -> str;

def back_at(until: float, now: float) -> str;

def morning_of(day: str) -> float;

def day_after(now: float, days: int) -> str;

def span_of(seconds: float) -> str;
