impl told(e: RemoteError) -> str {
    if isinstance(e, RemoteUnavailable) {
        return "Intercom can’t be reached. Check your connection and try again.";
    }
    words = e.detail.strip().rstrip(".");
    return words[:1].upper() + words[1:] + "."
        if words != ""
        else "Something went wrong. Try again.";
}

impl lamp_of(who: Person) -> str {
    if who.state != "in" {
        return who.state;
    }
    return "in" if who.online else "off";
}

impl place_of(who: Person) -> str {
    if who.gone {
        return "Removed from the team";
    }
    if who.state == "in" {
        return "Available" if who.online else "Offline";
    }
    return state_label(who.state);
}

impl where_of(who: Person, now: float) -> str {
    left = back_in(who.until, now) if who.state != "in" else "";
    return place_of(who) if left == "" else place_of(who) + ", " + left;
}

impl Mark(size: int = 28) -> JsxElement {
    return <svg
        className="mark"
        width={size}
        height={size}
        viewBox="0 0 64 64"
        aria-hidden="true"
    >
        <rect className="mark-case" width="64" height="64" rx="15" />
        {[
            <circle
                key={f"{x}-{y}"}
                className="mark-hole"
                cx={17 + x * 10}
                cy={17 + y * 9}
                r="2.7"
                style={{"animationDelay": f"{(3 - x + 2 - y) * 70}ms"}}
            />
            for y in range(3)
            for x in range(4)
        ]}
        <rect className="mark-key" x="14.5" y="43.5" width="22" height="7" rx="3.5" />
        <circle className="mark-lamp" cx="47" cy="47" r="3.8" />
    </svg>;
}

impl Place(lamp: str, size: int = 16) -> JsxElement | None {
    if lamp == "focus" {
        return <Headphones size={size} strokeWidth={2.2} aria-hidden="true" />;
    }
    if lamp == "lunch" {
        return <Utensils size={size} strokeWidth={2.2} aria-hidden="true" />;
    }
    if lamp == "away" {
        return <Footprints size={size} strokeWidth={2.2} aria-hidden="true" />;
    }
    if lamp == "leave" {
        return <TreePalm size={size} strokeWidth={2.2} aria-hidden="true" />;
    }
    if lamp == "off" {
        return <Power size={size} strokeWidth={2.2} aria-hidden="true" />;
    }
    return None;
}

impl Face(
    who: Person, size: int = 32, badge: bool = False, left: float = -1.0
) -> JsxElement {
    lamp = lamp_of(who);
    glyph = badge and size >= 40 and lamp != "in" and lamp != "off";
    name = who.name if who.name != "" else who.handle;
    return <span
        className={"face tone-" + lamp + (" face-badged" if badge else "") + (" face-glyph" if glyph else "") + (" face-ringed" if left >= 0.0 else "") + f" paint-{who.hue // 30 % 12}"}
        style={{"--size": f"{size}px", "--left": str(left)}}
        aria-hidden="true"
    >
        <span className="face-disc">{initials(name)}</span>
        {<i className={"lamp lamp-" + lamp}>
            {<Place lamp={lamp} size={max(9, int(size * 0.22))} /> if glyph else None}
        </i>
            if badge
            else None}
    </span>;
}
