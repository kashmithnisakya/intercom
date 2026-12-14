impl known_state(state: str) -> bool {
    return state in STATES;
}

impl effective(state: str, until: float, now: float) -> str {
    if state == "in" or not known_state(state) {
        return "in";
    }
    if until > 0.0 and now >= until {
        return "in";
    }
    return state;
}

impl reachable(state: str, until: float, now: float) -> bool {
    return effective(state, until, now) == "in";
}

impl default_minutes(state: str) -> int {
    if state == "focus" {
        return 60;
    }
    if state == "lunch" {
        return 45;
    }
    if state == "away" {
        return 20;
    }
    return 0;
}

impl state_label(state: str) -> str {
    if state == "focus" {
        return "Heads down";
    }
    if state == "lunch" {
        return "At lunch";
    }
    if state == "away" {
        return "Stepped out";
    }
    if state == "leave" {
        return "On leave";
    }
    return "On the line";
}

impl back_in(until: float, now: float) -> str {
    if until <= 0.0 {
        return "";
    }
    left = until - now;
    if left <= 0.0 {
        return "due back now";
    }
    if left < 90.0 {
        return "back any moment";
    }
    minutes = int((left + 59.0) // 60.0);
    if minutes < 90 {
        return f"back in {minutes} min";
    }
    hours = int((left + 1799.0) // 3600.0);
    if hours < 36 {
        return f"back in {hours} h";
    }
    days = int((left + 43199.0) // 86400.0);
    return f"back in {days} days";
}

impl mentions(text: str, handle: str) -> bool {
    if handle == "" {
        return False;
    }
    low = text.lower();
    tag = "@" + handle.lower();
    at = low.find(tag);
    while at >= 0 {
        after = at + len(tag);
        if after >= len(low) or not (low[after].isalnum() or low[after] in "._-") {
            return True;
        }
        at = low.find(tag, after);
    }
    return False;
}

impl direct_key(a: str, b: str) -> str {
    if a <= b {
        return a + "|" + b;
    }
    return b + "|" + a;
}

impl hue_of(handle: str) -> int {
    total = 7;
    for ch in handle {
        total = (total * 31 + ord(ch)) % 360;
    }
    return total;
}

impl line_slug(name: str) -> str {
    out = "";
    for ch in name.strip().lower() {
        if ch.isalnum() {
            out += ch;
        } elif ch in " -_." and out != "" and not out.endswith("-") {
            out += "-";
        }
    }
    return out.strip("-")[:32];
}

impl pieces(text: str) -> list[str] {
    out: list[str] = [];
    current = "";
    gap = False;
    for ch in text {
        if current != "" and ch.isspace() != gap {
            out.append(current);
            current = "";
        }
        current += ch;
        gap = ch.isspace();
    }
    if current != "" {
        out.append(current);
    }
    return out;
}
