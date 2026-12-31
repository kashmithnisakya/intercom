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
    total = 2166136261;
    for ch in handle {
        total = ((total ^ ord(ch)) * 16777619) % 4294967296;
    }
    return (total % 12) * 30 + 15;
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

impl link_in(piece: str) -> str {
    out = piece;
    while out != "" {
        last = out[-1];
        if last in ".,!?:;'\"" or (last == ")" and out.count(")") > out.count("(")) {
            out = out[:-1];
            continue;
        }
        break;
    }
    return out;
}

impl inked(text: str) -> list[list[str]] {
    out: list[list[str]] = [];
    plain = "";
    at = 0;
    while at < len(text) {
        mark = "";
        if text[at] == "`" {
            mark = "`";
        } elif text[at:at + 2] == "**" {
            mark = "**";
        }
        if mark != "" {
            start = at + len(mark);
            close = text.find(mark, start);
            inner = text[start:close] if close > start else "";
            if inner.strip() != "" and "\n" not in inner and inner == inner.strip() {
                if plain != "" {
                    out.append(["text", plain]);
                    plain = "";
                }
                out.append(["code" if mark == "`" else "bold", inner]);
                at = close + len(mark);
                continue;
            }
        }
        plain += text[at];
        at += 1;
    }
    if plain != "" {
        out.append(["text", plain]);
    }
    return out;
}

impl blocks(text: str) -> list[list[str]] {
    out: list[list[str]] = [];
    parts = text.split("```");
    if len(parts) % 2 == 0 {
        parts = parts[:-2] + [parts[-2] + "```" + parts[-1]];
    }
    for (n, part) in enumerate(parts) {
        if n % 2 == 1 {
            out.append(["pre", part.strip("\n")]);
            continue;
        }
        words: list[str] = [];
        points: list[str] = [];
        lines = part.split("\n");
        if n > 0 and lines and lines[0].strip() == "" {
            lines = lines[1:];
        }
        if n < len(parts) - 1 and lines and lines[-1].strip() == "" {
            lines = lines[:-1];
        }
        for l in lines {
            if l.startswith("- ") and l[2:].strip() != "" {
                if words {
                    out.append(["text", "\n".join(words)]);
                    words = [];
                }
                points.append(l[2:]);
                continue;
            }
            if points {
                out.append(["list", "\n".join(points)]);
                points = [];
            }
            words.append(l);
        }
        if points {
            out.append(["list", "\n".join(points)]);
        }
        if words {
            out.append(["text", "\n".join(words)]);
        }
    }
    return out;
}

impl left_of(since: float, until: float, now: float) -> float {
    if until <= since {
        return 0.0;
    }
    return max(0.0, min(1.0, (until - now) / (until - since)));
}

impl jumbo(text: str) -> bool {
    words = text.strip();
    if words == "" or len(words) > 6 {
        return False;
    }
    for ch in words {
        n = ord(ch);
        joins = n == 0x200D or n == 0xFE0F;
        picture = (n >= 0x2600 and n <= 0x27BF) or (n >= 0x1F000 and n <= 0x1FAFF);
        if not joins and not picture {
            return False;
        }
    }
    return True;
}

impl handle_from(name: str) -> str {
    out = "";
    for ch in name.strip().lower() {
        if ch in "abcdefghijklmnopqrstuvwxyz0123456789" {
            out += ch;
        } elif (ch.isspace() or ch in "._-") and out != "" and not out.endswith(".") {
            out += ".";
        }
    }
    return out[:32].strip(".");
}

impl handle_ok(handle: str) -> bool {
    if len(handle) < 3 or len(handle) > 32 {
        return False;
    }
    for ch in handle {
        if ch not in "abcdefghijklmnopqrstuvwxyz0123456789._-" {
            return False;
        }
    }
    return True;
}

impl initials(name: str) -> str {
    words = name.split();
    if not words {
        return "?";
    }
    if len(words) == 1 {
        return words[0][:1].upper();
    }
    return (words[0][:1] + words[-1][:1]).upper();
}

impl named_in(names: str, handle: str) -> bool {
    return handle != ""
        and handle.lower() in [n.strip().lower() for n in names.split(",")];
}
