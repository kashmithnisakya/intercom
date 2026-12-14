impl column_title(lamp: str) -> str {
    if lamp == "in" {
        return "On the line";
    }
    if lamp == "off" {
        return "Off the line";
    }
    return state_label(lamp);
}

impl column_hint(lamp: str) -> str {
    if lamp == "in" {
        return "Here now. Calls ring, messages arrive.";
    }
    if lamp == "focus" {
        return "Working without interruption.";
    }
    if lamp == "lunch" {
        return "Eating. Back shortly.";
    }
    if lamp == "away" {
        return "Away from the desk for a bit.";
    }
    if lamp == "leave" {
        return "Away for the day or longer.";
    }
    return "Not connected right now.";
}

impl Board(
    desk: Desk,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement {
    everyone = sorted(desk.people.values(), key=lambda (p: Person) -> str { p.name.lower() });
    due = sorted(
        [p for p in everyone if p.state != "in" and p.until > 0.0],
        key=lambda (p: Person) -> float { p.until },
    );
    around = len([p for p in everyone if lamp_of(p) == "in"]);
    return <section className="board">
        <header className="board-head">
            <div>
                <h2>Whereabouts</h2>
                <p>{len(everyone)} {"person"
                        if len(everyone) == 1
                        else "people"} · {around} on the line ·
                    {" "}{len([p for p in everyone if p.state != "in"])} stepped out
                </p>
            </div>
            {<ol className="due">
                <li className="due-title">Back next</li>
                {[
                    <li key={p.handle} className={"tone-" + p.state}>
                        <Lamp who={p} />
                        <b>{p.name}</b>
                        <span>{back_at(p.until, now)}</span>
                    </li>
                    for p in due[:5]
                ]}
            </ol>
                if due
                else None}
        </header>
        <div className="board-cols">
            {[
                <section key={lamp} className={"col tone-" + lamp}>
                    <header>
                        <i className={"lamp lamp-" + lamp} />
                        <b>{column_title(lamp)}</b>
                        <span>{len([p for p in everyone if lamp_of(p) == lamp])}</span>
                    </header>
                    <p className="col-hint">{column_hint(lamp)}</p>
                    {[
                        <Card
                            key={p.handle}
                            desk={desk}
                            who={p}
                            now={now}
                            show_person={show_person}
                            dial={dial}
                        />
                        for p in everyone
                        if lamp_of(p) == lamp
                    ]}
                </section>
                for lamp in ["in", "focus", "lunch", "away", "leave", "off"]
            ]}
        </div>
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
    exact = back_at(who.until, now);
    return <article className={"card" + (" card-me" if mine else "")}>
        <header>
            <Face who={who} size={38} />
            <div><b>{who.name}{" (you)" if mine else ""}</b><small>@{who.handle}</small></div>
        </header>
        {<p className="card-back"><b>{back_in(who.until, now)}</b><span>{exact}</span></p>
            if who.state != "in" and who.until > 0.0
            else None}
        {<p className="card-note">“{who.note}”</p> if who.note != "" else None}
        {<button className="card-cover" onClick={lambda { show_person(who.cover) }}><Face
                who={desk.person(who.cover)}
                size={18}
            />{desk.person(who.cover).name} is covering
            </button>
            if who.cover != ""
            else None}
        {<footer>
            <button
                className="btn btn-small"
                onClick={lambda { show_person(who.handle) }}
            >Message</button>
            {<button className="btn btn-small" onClick={lambda { dial(who.handle) }}>Call</button>
                if who.state == "in" and who.online
                else None}
        </footer>
            if not mine
            else None}
    </article>;
}
