impl Rings(
    desk: Desk,
    answer: Callable[[str, bool], Coroutine[any, any, None]],
    decline: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement | None {
    if not desk.rings {
        return None;
    }
    return <div className="rings">
        {[
            <article key={c.line} className="ring">
                <Face who={desk.person(c.starter)} size={44} />
                <div>
                    <b>{desk.person(c.starter).name} is calling</b>
                    <small>
                        {"a video call" if c.video else "a call"}
                        {f" on #{desk.lines[c.line].name}"
                            if c.line in desk.lines and desk.lines[c.line].kind == "channel"
                            else ""}
                    </small>
                </div>
                <button
                    className="btn btn-strong"
                    onClick={lambda { answer(c.line, False) }}
                >Pick up</button>
                <button
                    className="btn"
                    onClick={lambda { answer(c.line, True) }}
                >With video</button>
                <button
                    className="btn btn-quiet"
                    onClick={lambda { decline(c.line) }}
                >Not now</button>
            </article>
            for c in desk.rings
        ]}
    </div>;
}

impl Catchup(
    desk: Desk, show_line: Callable[[str], Coroutine[any, any, None]], dismiss: Callable[[], None]
) -> JsxElement | None {
    d = desk.digest;
    if d is None {
        return None;
    }
    return <section className={"catchup tone-" + d.state}>
        <header>
            <div>
                <h3>While you were out</h3>
                <p>{state_label(d.state)} for {span_of(
                        d.until - d.since
                    )}. Nothing rang; here is what waited.</p>
            </div>
            <button className="link" onClick={dismiss}>done</button>
        </header>
        <ul>
            {[
                <li key={m.line}>
                    <button onClick={lambda { show_line(m.line) }}>
                        <b>{desk.person(m.name).name if m.kind == "direct" else "#" + m.name}</b>
                        <span className="catchup-counts">
                            {<em>{m.unread} new</em> if m.unread > 0 else None}
                            {<em className="catchup-at">{m.mentions} for you</em>
                                if m.mentions > 0
                                else None}
                            {<em className="catchup-call">{m.calls} missed {"call"
                                    if m.calls == 1
                                    else "calls"}</em>
                                if m.calls > 0
                                else None}
                        </span>
                        <span className="catchup-faces">
                            {[<Face key={v} who={desk.person(v)} size={20} /> for v in m.voices]}
                        </span>
                        {<q>{desk.person(m.last.author).name}: {m.last.text[:120]}</q>
                            if m.last is not None
                            else None}
                    </button>
                </li>
                for m in d.missed
            ]}
        </ul>
    </section>;
}

impl LineBook(
    desk: Desk,
    found: list[Line],
    join: Callable[[str], Coroutine[any, any, None]],
    open_new: Callable[[str, str], Coroutine[any, any, None]],
    close: Callable[[], None],
) -> JsxElement {
    has name: str = "";
    has topic: str = "";

    async def make(e: any) {
        e.preventDefault();
        if line_slug(name) == "" {
            return;
        }
        await open_new(name, topic);
    }

    return <div className="veil" onClick={close}>
        <section className="book" onClick={lambda (e: any) { e.stopPropagation(); }}>
            <header><h3>Lines</h3><button className="link" onClick={close}>close</button></header>
            <ul>
                {[
                    <li key={l.id}>
                        <span className="row-hash">#</span>
                        <div>
                            <b>{l.name}</b>
                            <small>{l.topic if l.topic != "" else "No topic yet"} · {len(
                                    l.members
                                )} here</small>
                        </div>
                        <button className="btn btn-small" onClick={lambda { join(l.id) }}>
                            {"Open" if l.joined else "Join"}
                        </button>
                    </li>
                    for l in found
                ]}
            </ul>
            <form onSubmit={make}>
                <p>Open a new line</p>
                <input
                    className="input"
                    value={name}
                    maxLength={32}
                    placeholder="its name, like design-review"
                    onInput={lambda (e: any) { name = e.target.value; }}
                />
                <input
                    className="input"
                    value={topic}
                    maxLength={120}
                    placeholder="what it is for (optional)"
                    onInput={lambda (e: any) { topic = e.target.value; }}
                />
                <button className="btn btn-strong" type="submit" disabled={line_slug(name) == ""}>
                    {"Open #" + line_slug(name) if line_slug(name) != "" else "Open line"}
                </button>
            </form>
        </section>
    </div>;
}
