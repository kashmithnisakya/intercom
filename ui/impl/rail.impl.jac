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
    open_over: Callable[[str], None],
    browse_lines: Callable[[], Coroutine[any, any, None]],
) -> JsxElement {
    me = desk.myself();
    out = len([p for p in desk.people.values() if p.state != "in"]);
    everyone = desk.roster();
    return <aside className="side">
        <div className="side-top">
            <button
                className={"me tone-" + lamp_of(me)}
                onClick={lambda { open_over("you"); }}
            >
                <Face
                    who={me}
                    size={36}
                    badge={True}
                    left={left_of(me.since, me.until, now) if me.state != "in" and me.until > 0.0 else -1.0}
                />
                <span className="me-words">
                    <b>{me.name}</b>
                    <small>
                        {place_of(me) if linked else "Reconnecting…"}
                        {", back " + back_at(me.until, now)
                            if linked and me.state != "in" and me.until > 0.0
                            else ""}
                    </small>
                </span>
                <ChevronsUpDown size={15} aria-hidden="true" />
            </button>
            <button className="seek" onClick={lambda { open_over("find"); }}>
                <Search size={15} aria-hidden="true" />
                <span>Search</span>
                <kbd>{keys_for_find()}</kbd>
            </button>
        </div>
        <nav className="side-scroll" aria-label="Lines and people">
            <button
                className={"item" + (" is-on" if at == "board" else "")}
                aria-current={"page" if at == "board" else None}
                onClick={show_board}
            >
                <span className="item-icon item-icon-main">
                    <MapPin size={16} aria-hidden="true" />
                </span>
                <span className="item-name">Whereabouts</span>
                {<small>{out} out</small> if out > 0 else None}
            </button>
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
                    {<b className="count">{desk.unread(l)}</b>
                        if desk.unread(l) > 0
                        else None}
                </button>
                for l in desk.ordered("channel")
            ]}
            <h2 className="side-head">People</h2>
            {[
                <PersonRow
                    key={p.handle}
                    desk={desk}
                    who={p}
                    now={now}
                    at={at}
                    show_person={show_person}
                />
                for p in everyone[:SHOWN]
            ]}
            {<button className="item item-more" onClick={lambda { open_over("find"); }}>
                Show everyone ({len(everyone)})
            </button>
                if len(everyone) > SHOWN
                else None}
            {<p
                className="side-none"
            >Nobody else has signed in yet. Share this page’s address with your team.</p>
                if not everyone
                else None}
        </nav>
    </aside>;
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
        <Face who={who} size={26} badge={True} />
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
