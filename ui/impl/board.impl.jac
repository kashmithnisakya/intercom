impl crowd(desk: Desk, group: str) -> list[Person] {
    everyone = sorted(
        desk.people.values(), key=lambda (p: Person) -> str { p.name.lower() }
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

impl until_words(who: Person, now: float) -> str {
    if who.until <= 0.0 {
        return state_label(who.state);
    }
    far = who.until - now > AHEAD;
    return state_label(who.state)
        + " until "
        + (short_day(who.until) if far else back_at(who.until, now));
}

impl Track(
    desk: Desk, now: float, show_person: Callable[[str], Coroutine[any, any, None]]
) -> JsxElement | None {
    soon = desk.due(now, AHEAD)[:7];
    known = {p.handle for p in soon};
    later = [p for p in desk.due(now, 1.0e9) if p.handle not in known][:5];
    if not soon and not later {
        return None;
    }
    span = max(3600.0, (soon[-1].until - now) * 1.12) if soon else 3600.0;
    spots = spread([(p.until - now) / span for p in soon], 0.13);
    return <section className="track" aria-label="Back next">
        <header>
            <h2>Back next</h2>
            {<ul className="track-later">
                {[
                    <li key={p.handle}>
                        <button
                            className={"later tone-" + p.state}
                            onClick={lambda { show_person(p.handle) }}
                        >
                            <Face who={p} size={22} />
                            <b>{p.name.split(" ")[0]}</b>
                            <span>{short_day(p.until)}</span>
                        </button>
                    </li>
                    for p in later
                ]}
            </ul>
                if later
                else None}
        </header>
        {<div className="track-run">
            <i className="track-now" />
            <span className="track-label track-label-now">Now</span>
            {[
                <span
                    key={t}
                    className="track-label"
                    style={{"left": f"{(t - now) / span * 100.0}%"}}
                >{hhmm(t)}</span>
                for t in ticks(now, span)
            ]}
            {[
                <button
                    key={p.handle}
                    className={"due tone-" + p.state}
                    style={{"left": f"{spots[i] * 100.0}%"}}
                    title={where_of(p, now)}
                    onClick={lambda { show_person(p.handle) }}
                >
                    <span className="due-time">{hhmm(p.until)}</span>
                    <Face
                        who={p}
                        size={40}
                        badge={True}
                        left={left_of(p.since, p.until, now)}
                    />
                    <span className="due-name">
                        {"You" if p.handle == desk.me else p.name.split(" ")[0]}
                    </span>
                </button>
                for (i, p) in enumerate(soon)
            ]}
        </div>
            if soon
            else None}
    </section>;
}

impl Board(
    desk: Desk,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
    go_home: Callable[[], None],
    children: any,
) -> JsxElement {
    return <section className="board">
        <header className="board-head">
            <button className="back" aria-label="Back" onClick={go_home}>
                <ChevronLeft size={24} aria-hidden="true" />
            </button>
            <div><h1>Whereabouts</h1><p>{day_of(now)}</p></div>
        </header>
        {children}
        <Track desk={desk} now={now} show_person={show_person} />
        {[
            <section key={group} className="group">
                <h2>{group}<small>{len(crowd(desk, group))}</small></h2>
                <div className="cards">
                    {[
                        <Card
                            key={p.handle}
                            desk={desk}
                            who={p}
                            now={now}
                            show_person={show_person}
                            dial={dial}
                        />
                        for p in crowd(desk, group)
                    ]}
                </div>
            </section>
            for group in ["Available", "Out", "Offline"]
            if crowd(desk, group)
        ]}
    </section>;
}

impl Card(
    desk: Desk,
    who: Person,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement {
    mine = who.handle == desk.me;
    out = who.state != "in";
    return <article className={"card tone-" + lamp_of(who)}>
        <Face
            who={who}
            size={44}
            badge={True}
            left={left_of(who.since, who.until, now) if out and who.until > 0.0 else -1.0}
        />
        <div className="card-words">
            <b>{who.name}{<em>You</em> if mine else None}</b>
            {<p className="card-back">{until_words(who, now)}</p>
                if out
                else <p>@{who.handle}</p>}
            {<p className="card-note">{who.note}</p> if who.note != "" else None}
            {<button
                className="cover"
                onClick={lambda { show_person(who.cover) }}
            ><UserCheck size={13} aria-hidden="true" />{"You are"
                    if who.cover == desk.me
                    else desk.person(who.cover).name.split(" ")[0] + " is"} covering
            </button>
                if who.cover != ""
                else None}
        </div>
        {<div className="card-acts">
            <button
                className="round"
                aria-label={"Message " + who.name}
                title="Message"
                onClick={lambda { show_person(who.handle) }}
            ><MessageCircle size={17} aria-hidden="true" /></button>
            {<button
                className="round"
                aria-label={"Call " + who.name}
                title="Call"
                onClick={lambda { dial(who.handle) }}
            ><Phone size={16} aria-hidden="true" /></button>
                if not out and who.online
                else None}
        </div>
            if not mine
            else None}
    </article>;
}
