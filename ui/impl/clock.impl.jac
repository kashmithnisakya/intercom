impl now_s -> float {
    return Date.now() / 1000.0;
}

impl hhmm(at: float) -> str {
    d: any = new(Date, at * 1000.0);
    text: str = d.toLocaleTimeString([], {"hour": "2-digit", "minute": "2-digit"});
    return text;
}

impl day_of(at: float) -> str {
    d: any = new(Date, at * 1000.0);
    text: str = d.toLocaleDateString([], {"weekday": "long", "day": "numeric", "month": "long"});
    return text;
}

impl short_day(at: float) -> str {
    d: any = new(Date, at * 1000.0);
    text: str = d.toLocaleDateString([], {"weekday": "short", "day": "numeric", "month": "short"});
    return text;
}

impl day_key(at: float) -> str {
    d: any = new(Date, at * 1000.0);
    text: str = d.toDateString();
    return text;
}

impl back_at(until: float, now: float) -> str {
    if until <= 0.0 {
        return "";
    }
    if day_key(until) == day_key(now) {
        return hhmm(until);
    }
    if until - now < 6.0 * 86400.0 {
        return short_day(until) + ", " + hhmm(until);
    }
    return short_day(until);
}

impl morning_of(day: str) -> float {
    d: any = new(Date, day + "T09:00:00");
    at: float = d.getTime() / 1000.0;
    return at;
}

impl day_after(now: float, days: int) -> str {
    d: any = new(Date, (now + days * 86400.0) * 1000.0);
    y: int = d.getFullYear();
    m: int = d.getMonth() + 1;
    n: int = d.getDate();
    return f"{y}-{m:02d}-{n:02d}";
}

impl span_of(seconds: float) -> str {
    minutes = int(seconds // 60.0);
    if minutes < 1 {
        return "a moment";
    }
    if minutes < 90 {
        return f"{minutes} min";
    }
    hours = int((seconds + 1800.0) // 3600.0);
    if hours < 36 {
        return f"{hours} h";
    }
    return f"{int((seconds + 43200.0) // 86400.0)} days";
}
