impl now_s -> float {
    return Date.now() / 1000.0;
}

impl hhmm(at: float) -> str {
    d: any = new(Date, at * 1000.0);
    text: str = d.toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"});
    return text;
}

impl day_of(at: float) -> str {
    d: any = new(Date, at * 1000.0);
    text: str = d.toLocaleDateString(
        [], {"weekday": "long", "day": "numeric", "month": "long"}
    );
    return text;
}

impl short_day(at: float) -> str {
    d: any = new(Date, at * 1000.0);
    text: str = d.toLocaleDateString(
        [], {"weekday": "short", "day": "numeric", "month": "short"}
    );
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

impl at_time(day: str, hm: str) -> float {
    d: any = new(Date, day + "T" + hm + ":00");
    at: float = d.getTime() / 1000.0;
    return at if at == at else 0.0;
}

impl hm_of(at: float) -> str {
    d: any = new(Date, at * 1000.0);
    h: int = d.getHours();
    m: int = d.getMinutes();
    return f"{h:02d}:{m:02d}";
}

impl next_at(hm: str, now: float) -> float {
    if hm == "" {
        return 0.0;
    }
    at = at_time(day_after(now, 0), hm);
    return at if at > now else at_time(day_after(now, 1), hm);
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

impl stamp(at: float, now: float) -> str {
    if day_key(at) == day_key(now) {
        return "Today";
    }
    if day_key(at) == day_key(now - 86400.0) {
        return "Yesterday";
    }
    return short_day(at) if now - at < 300.0 * 86400.0 else day_of(at);
}

impl timer(seconds: float) -> str {
    whole = max(0, int(seconds));
    hours = whole // 3600;
    minutes = (whole % 3600) // 60;
    if hours > 0 {
        return f"{hours}:{minutes:02d}:{whole % 60:02d}";
    }
    return f"{minutes}:{whole % 60:02d}";
}

impl ticks(now: float, span: float) -> list[float] {
    step = 7200.0;
    if span <= 4500.0 {
        step = 900.0;
    } elif span <= 10800.0 {
        step = 1800.0;
    } elif span <= 25200.0 {
        step = 3600.0;
    }
    d: any = new(Date, now * 1000.0);
    ahead: float = d.getTimezoneOffset() * 60.0;
    mark = (((now - ahead) // step) + 1.0) * step + ahead;
    out: list[float] = [];
    while mark < now + span {
        if mark - now > span * 0.15 {
            out.append(mark);
        }
        mark += step;
    }
    return out;
}

impl next_monday(now: float) -> str {
    d: any = new(Date, now * 1000.0);
    today: int = d.getDay();
    return day_after(now, (8 - today) % 7 or 7);
}

impl back_brief(until: float, now: float) -> str {
    if day_key(until) == day_key(now) {
        return hhmm(until);
    }
    d: any = new(Date, until * 1000.0);
    near = until - now < 6.0 * 86400.0;
    text: str = d.toLocaleDateString(
        [], {"weekday": "short"} if near else {"day": "numeric", "month": "short"}
    );
    return text;
}
