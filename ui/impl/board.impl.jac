impl crowd(desk: Desk, group: str) -> list[Person] {
    if group == "Removed" {
        return sorted(
            [p for p in desk.people.values() if p.gone],
            key=lambda (p: Person) -> str { p.name.lower() },
        )
            if desk.myself().admin
            else [];
    }
    everyone = sorted(
        [p for p in desk.people.values() if not p.gone],
        key=lambda (p: Person) -> str { p.name.lower() },
    );
    if group == "Available" {
        return [p for p in everyone if lamp_of(p) == "in"];
    }
    if group == "Offline" {
        return [p for p in everyone if lamp_of(p) == "off"];
    }
    timed = [p for p in everyone if p.state != "in" and p.until > 0.0];
    return sorted(timed, key=lambda (p: Person) -> float { p.until }) + [
        p
        for p in everyone
        if p.state != "in" and p.until <= 0.0
    ];
}

impl reach_of(desk: Desk, now: float) -> float {
    soon = desk.due(now, AHEAD);
    return max(3600.0, (soon[-1].until - now) * 1.12) if soon else 3600.0;
}

impl Axis(now: float, span: float) -> JsxElement {
    return <span className="axis" aria-hidden="true">
        <i>Now</i>
        {[
            <i key={t} style={{"left": f"{(t - now) / span * 100.0}%"}}>{hhmm(t)}</i>
            for t in ticks(now, span)
        ]}
    </span>;
}

impl Back(who: Person, now: float, span: float) -> JsxElement {
    if who.until <= 0.0 {
        return <span className="back-by back-open">No time set</span>;
    }
    far = who.until - now > AHEAD;
    part = 100.0 if far else max(1.0, min(100.0, (who.until - now) / span * 100.0));
    wide = part > 50.0;
    return <span className="back-by">
        <i style={{"width": f"{part}%"}} />
        <b
            style={{"right": f"calc({100.0 - part}% + 8px)"} if wide else {"left": f"calc({part}% + 8px)"}}
        >
            <span className="sr">Back </span>
            {short_day(who.until) if far else back_at(who.until, now)}
        </b>
    </span>;
}

impl Board(
    desk: Desk,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
    go_home: Callable[[], None],
    set_status: Callable[[], None],
    restore: Callable[[str], Coroutine[any, any, None]],
    children: any,
) -> JsxElement {
    span = reach_of(desk, now);
    timed = len(desk.due(now, AHEAD)) > 0;
    return <section className="board">
        <header className="bar">
            <button className="back" aria-label="Back" onClick={go_home}>
                <ChevronLeft size={24} aria-hidden="true" />
            </button>
            <h1>Whereabouts</h1>
            <small>{day_of(now)}</small>
            <div className="bar-acts">
                <button
                    className="btn btn-main"
                    onClick={set_status}
                >Set my status</button>
            </div>
        </header>
        <div className="board-in">
            {children}
            {[
                <section key={group} className="group">
                    <header className="group-head">
                        <h2>{group}<small>{len(crowd(desk, group))}</small></h2>
                        {<Axis now={now} span={span} />
                            if group == "Out" and timed
                            else None}
                    </header>
                    {[
                        <Row
                            key={p.handle}
                            desk={desk}
                            who={p}
                            now={now}
                            span={span}
                            show_person={show_person}
                            dial={dial}
                            restore={restore}
                        />
                        for p in crowd(desk, group)
                    ]}
                </section>
                for group in ["Out", "Available", "Offline", "Removed"]
                if crowd(desk, group)
            ]}
        </div>
    </section>;
}

impl Row(
    desk: Desk,
    who: Person,
    now: float,
    span: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
    restore: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement {
    mine = who.handle == desk.me;
    out = who.state != "in";
    return <article
        className={"who tone-" + lamp_of(who) + (" who-out" if out else "")}
    >
        <div className="who-name">
            <Face who={who} size={32} badge={True} />
            <p>
                <b>{who.name}{<em>You</em> if mine else None}</b>
                <small>@{who.handle}</small>
            </p>
        </div>
        <div className="who-place">
            <p>
                {<Place lamp={who.state} size={15} /> if out else None}
                {place_of(who)}
            </p>
            {<small>{who.note}</small> if who.note != "" else None}
            {<button
                className="cover"
                onClick={lambda { show_person(who.cover) }}
            >{"You are"
                    if who.cover == desk.me
                    else desk.person(who.cover).name.split(" ")[0] + " is"} covering
            </button>
                if who.cover != ""
                else None}
        </div>
        {<Back who={who} now={now} span={span} /> if out else None}
        {<div className="who-acts who-back">
            <button className="btn btn-small" onClick={lambda { restore(who.handle) }}>
                Let back in
            </button>
        </div>
            if who.gone
            else None}
        {<div className="who-acts">
            <button
                className="round"
                aria-label={"Message " + who.name}
                title="Message"
                onClick={lambda { show_person(who.handle) }}
            ><MessageSquare size={18} aria-hidden="true" /></button>
            {<button
                className="round"
                aria-label={"Call " + who.name}
                title="Call"
                onClick={lambda { dial(who.handle) }}
            ><Phone size={17} aria-hidden="true" /></button>
                if not out and who.online
                else None}
        </div>
            if not mine and not who.gone
            else None}
    </article>;
}
