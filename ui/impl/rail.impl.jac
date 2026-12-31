impl keys_for_find -> str {
    where: str = navigator.platform;
    return "⌘K" if "Mac" in where or "iP" in where else "Ctrl K";
}

impl Rail(
    desk: Desk,
    now: float,
    at: str,
    linked: bool,
    show_line: Callable[[str], Coroutine[any, any, None]],
    show_person: Callable[[str], Coroutine[any, any, None]],
    show_board: Callable[[], None],
    show_talk: Callable[[], None],
    open_over: Callable[[str], None],
    browse_lines: Callable[[], Coroutine[any, any, None]],
    foot: any,
) -> JsxElement {
    has whole: bool = False;

    me = desk.myself();
    out = len([p for p in desk.people.values() if p.state != "in"]);
    waiting = desk.loud_all();
    talked = desk.talked();
    everyone = desk.roster();
    others = everyone[len(talked):];
    room = len(others) if whole else max(0, SHOWN - len(talked));
    return <div className={"ways" + ("" if linked else " ways-cut")}>
        <nav className="rail" aria-label="Main">
            <span className="rail-mark"><Mark size={36} /></span>
            <button
                className={"rail-item" + ("" if at == "board" else " is-on")}
                aria-current={None if at == "board" else "page"}
                aria-label={"Messages" + (f", {waiting} for you" if waiting > 0 else "")}
                title="Messages"
                onClick={show_talk}
            >
                <MessageSquare size={20} aria-hidden="true" />
                {<b className="count">{waiting if waiting < 100 else "99+"}</b>
                    if waiting > 0
                    else None}
            </button>
            <button
                className={"rail-item" + (" is-on" if at == "board" else "")}
                aria-current={"page" if at == "board" else None}
                aria-label={"Whereabouts" + (f", {out} out" if out > 0 else "")}
                title={"Whereabouts" + (f", {out} out" if out > 0 else "")}
                onClick={show_board}
            >
                <MapPin size={20} aria-hidden="true" />
                {<i
                    className="rail-dot"
                    role="img"
                    aria-label="Something waited for you"
                />
                    if desk.digest is not None
                    else None}
            </button>
            <button
                className="rail-item"
                aria-label="Search"
                title={"Search (" + keys_for_find() + ")"}
                onClick={lambda { open_over("find"); }}
            ><Search size={20} aria-hidden="true" /></button>
            <button
                className="rail-item rail-me"
                aria-label={f"You: {place_of(me)}. Change your status"}
                title="Your status"
                onClick={lambda { open_over("you"); }}
            >
                <Face
                    who={me}
                    size={32}
                    badge={True}
                    left={left_of(me.since, me.until, now) if me.state != "in" and me.until > 0.0 else -1.0}
                />
            </button>
        </nav>
        <aside className="side">
            <header className="side-top">
                <b>Intercom</b>
                <small role="status">
                    {place_of(me) if linked else "Reconnecting…"}
                    {", back " + back_at(me.until, now)
                        if linked and me.state != "in" and me.until > 0.0
                        else ""}
                </small>
            </header>
            <nav className="side-scroll" aria-label="Lines and people">
                <h2 className="side-head">
                    Lines
                    <button
                        className="dot-btn"
                        aria-label="Browse lines or open a new one"
                        title="Browse lines or open a new one"
                        onClick={browse_lines}
                    ><Plus size={16} aria-hidden="true" /></button></h2>
                {[
                    <button
                        key={l.id}
                        className={"item" + (" is-on" if at == l.id else "") + (" is-fresh" if desk.unread(l) > 0 else "")}
                        aria-current={"page" if at == l.id else None}
                        onClick={lambda { show_line(l.id) }}
                    >
                        <span className="item-icon">
                            <Hash size={16} aria-hidden="true" />
                        </span>
                        <span className="item-name">{l.name}</span>
                        {<i className="live" role="img" aria-label="Call in progress" />
                            if l.id in desk.calls
                            else None}
                        {<b
                            className="count"
                            aria-label={f"{desk.loud(l)} for you"}
                        >@{desk.loud(l)}</b>
                            if desk.loud(l) > 0
                            else <i
                                className="item-dot"
                                role="img"
                                aria-label={f"{desk.unread(l)} unread"}
                            />
                                if desk.unread(l) > 0
                                else None}
                    </button>
                    for l in desk.ordered("channel")
                ]}
                {<h2 className="side-head">Direct messages</h2> if talked else None}
                {[
                    <PersonRow
                        key={p.handle}
                        desk={desk}
                        who={p}
                        now={now}
                        at={at}
                        show_person={show_person}
                    />
                    for p in (talked if whole else talked[:SHOWN])
                ]}
                {<h2 className="side-head">
                    {"Everyone else" if talked else "People"}
                </h2>
                    if others and room > 0
                    else None}
                {[
                    <PersonRow
                        key={p.handle}
                        desk={desk}
                        who={p}
                        now={now}
                        at={at}
                        show_person={show_person}
                    />
                    for p in others[:room]
                ]}
                {<button
                    className="item item-more"
                    onClick={lambda { whole = not whole; }}
                >
                    {"Show fewer" if whole else f"Show everyone ({len(everyone)})"}
                </button>
                    if len(everyone) > SHOWN
                    else None}
                {<p
                    className="side-none"
                >Nobody else has signed in yet. Share this page’s address with your team.</p>
                    if not everyone
                    else None}
            </nav>
            {foot}
        </aside>
    </div>;
}

impl PersonRow(
    desk: Desk,
    who: Person,
    now: float,
    at: str,
    show_person: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement {
    direct = desk.direct_with(who.handle);
    unread = desk.unread(direct) if direct is not None else 0;
    live = direct is not None and direct.id in desk.calls;
    on = direct is not None and direct.id == at;
    return <button
        className={"item item-person tone-" + lamp_of(who) + (" is-on" if on else "") + (" is-fresh" if unread > 0 else "")}
        aria-current={"page" if on else None}
        title={where_of(who, now)}
        onClick={lambda { show_person(who.handle) }}
    >
        <Face who={who} size={20} badge={True} />
        <span className="item-name">{who.name}</span>
        <span className="sr">{where_of(who, now)}</span>
        {<i className="live" role="img" aria-label="Call in progress" />
            if live
            else None}
        {<b className="count">{unread}</b>
            if unread > 0
            else <small className="item-back">
                {back_brief(who.until, now) if who.until > 0.0 else "Out"}
            </small>
                if who.state != "in"
                else None}
    </button>;
}
