"""The page's clock: the moment, and times said the way the reader's own locale says
them."""

def now_s -> float;

def hhmm(at: float) -> str;

def day_of(at: float) -> str;

def short_day(at: float) -> str;

def day_key(at: float) -> str;

def back_at(until: float, now: float) -> str;

def at_time(day: str, hm: str) -> float;

def hm_of(at: float) -> str;

def next_at(hm: str, now: float) -> float;

def day_after(now: float, days: int) -> str;

def span_of(seconds: float) -> str;

def stamp(at: float, now: float) -> str;

def timer(seconds: float) -> str;

def ticks(now: float, span: float) -> list[float];

def next_monday(now: float) -> str;

def back_brief(until: float, now: float) -> str;
