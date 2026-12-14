impl by_presence(people: list[Person], me: str) -> list[Person] {
    others = [p for p in people if p.handle != me];
    others.sort(key=lambda (p: Person) -> str { ("0" if p.online else "1") + p.name.lower() });
    return others;
}

impl Rail(
    desk: Desk,
    now: float,
    open_id: str,
    pane: str,
    show_line: Callable[[str], Coroutine[any, any, None]],
    show_person: Callable[[str], Coroutine[any, any, None]],
    show_board: Callable[[], None],
    browse_lines: Callable[[], Coroutine[any, any, None]],
    leave: Callable[[], Coroutine[any, any, None]],
    rename: Callable[[str], Coroutine[any, any, None]],
    children: any,
) -> JsxElement {
    has naming: bool = False;
    has draft: str = "";

    async def save_name(e: any) {
        e.preventDefault();
        naming = False;
        if draft.strip() != "" {
            await rename(draft.strip());
        }
    }

    me = desk.myself();
    everyone = list(desk.people.values());
    around = len([p for p in everyone if p.online and p.state == "in"]);
    out = len([p for p in everyone if p.state != "in"]);
    return <aside className="rail">
        <header className="brand">
            <span className="brand-mark"><i /><i /><i /></span>
            <b>Intercom</b>
        </header>
        <button className={"nav" + (" nav-on" if pane == "board" else "")} onClick={show_board}>
            <span className="nav-name">Whereabouts</span>
            <span className="nav-sub">{around} on the line · {out} out</span>
        </button>
        {children}
        <nav className="rail-scroll">
            <p className="rail-head">
                Lines
                <button className="link" onClick={browse_lines}>browse or open</button></p>
            {[
                <button
                    key={l.id}
                    className={"row" + (" row-on" if pane == "line" and open_id == l.id else "")}
                    onClick={lambda { show_line(l.id) }}
                >
                    <span className="row-hash">#</span>
                    <span className="row-name">{l.name}</span>
                    {<i className="row-live" title="A call is on" />
                        if l.id in desk.calls
                        else None}
                    {<b className="count">{desk.unread(l)}</b> if desk.unread(l) > 0 else None}
                </button>
                for l in desk.ordered("channel")
            ]}
            <p className="rail-head">People</p>
            {[
                <PersonRow
                    key={p.handle}
                    desk={desk}
                    who={p}
                    now={now}
                    open_id={open_id if pane == "line" else ""}
                    show_person={show_person}
                />
                for p in by_presence(everyone, desk.me)
            ]}
        </nav>
        <footer className="rail-foot">
            <Face who={me} size={30} />
            {<form className="rail-name" onSubmit={save_name}>
                <input
                    className="input"
                    value={draft}
                    maxLength={40}
                    autoFocus
                    aria-label="Your name"
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onBlur={lambda { naming = False; }}
                />
            </form>
                if naming
                else <button
                    className="rail-me"
                    title="Change the name people see"
                    onClick={lambda {
                        draft = me.name;
                        naming = True;
                    }}
                ><b>{me.name}</b><small>@{me.handle}</small></button>}
            <button className="link" onClick={leave}>sign out</button>
        </footer>
    </aside>;
}

impl PersonRow(
    desk: Desk,
    who: Person,
    now: float,
    open_id: str,
    show_person: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement {
    direct = desk.direct_with(who.handle);
    unread = desk.unread(direct) if direct is not None else 0;
    live = direct is not None and direct.id in desk.calls;
    on = direct is not None and direct.id == open_id;
    return <button
        className={"row row-person" + (" row-on" if on else "")}
        onClick={lambda { show_person(who.handle) }}
    >
        <Face who={who} size={26} />
        <span className="row-who">
            <span className="row-name">{who.name}</span>
            <small className={"row-where tone-" + lamp_of(who)}>
                <Lamp who={who} />
                {where_of(who, now)}
            </small>
        </span>
        {<i className="row-live" title="A call is on" /> if live else None}
        {<b className="count">{unread}</b> if unread > 0 else None}
    </button>;
}
