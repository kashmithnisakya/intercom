impl word(desk: Desk, piece: str, n: int) -> any {
    if piece.startswith("@") and len(piece) > 1 {
        named = piece.rstrip(".,!?:;");
        handle = named[1:].lower();
        if handle in desk.people {
            return <span key={n}>
                <b className={"at" + (" at-me" if handle == desk.me else "")}>{named}</b>
                {piece[len(named):]}
            </span>;
        }
    }
    if piece.startswith("https://") or piece.startswith("http://") {
        return <a key={n} href={piece} target="_blank" rel="noreferrer noopener">{piece}</a>;
    }
    return piece;
}

impl rows_of(
    desk: Desk,
    entries: list[Entry],
    line: Line,
    call: Callable[[str, bool], Coroutine[any, any, None]],
) -> list[any] {
    out: list[any] = [];
    last_day = "";
    last_author = "";
    last_at = 0.0;
    last_call = 0;
    for e in entries {
        if e.kind == "call" {
            last_call = e.seq;
        }
    }
    for e in entries {
        day = day_key(e.at);
        if day != last_day {
            out.append(<p key={f"d{e.seq}"} className="day"><span>{day_of(e.at)}</span></p>);
            last_day = day;
            last_author = "";
        }
        who = desk.person(e.author);
        if e.kind != "text" {
            live = e.kind == "call"
                and e.seq == last_call
                and line.id in desk.calls
                and desk.me not in desk.calls[line.id].peers;
            out.append(
                <p key={e.seq} className={"note note-" + e.kind}>
                    <i className="note-dot" />
                    {<span><b>{who.name}</b> {e.text[0].lower() + e.text[1:]}</span>
                        if e.kind == "call"
                        else <span>{e.text}</span>}
                    <time>{hhmm(e.at)}</time>
                    {<button
                        className="btn btn-small"
                        onClick={lambda { call(line.id, False) }}
                    >Join</button>
                        if live
                        else None}
                </p>,
            );
            last_author = "";
            continue;
        }
        joined = e.author == last_author and e.at - last_at < 300.0;
        out.append(
            <article
                key={e.seq}
                className={"said" + (" said-more" if joined else "") + (" said-me" if mentions(e.text, desk.me) else "")}
            >
                {<time className="said-gutter">{hhmm(e.at)}</time>
                    if joined
                    else <Face who={who} size={34} />}
                <div className="said-body">
                    {None
                        if joined
                        else <header><b>{who.name}</b><time>{hhmm(e.at)}</time></header>}
                    <p>{[word(desk, piece, n) for (n, piece) in enumerate(pieces(e.text))]}</p>
                </div>
            </article>,
        );
        last_author = e.author;
        last_at = e.at;
    }
    return out;
}

impl names_of(desk: Desk, handles: list[str]) -> str {
    names = [desk.person(h).name for h in handles];
    if len(names) <= 1 {
        return "".join(names);
    }
    return ", ".join(names[:-1]) + " and " + names[-1];
}

impl Thread(
    desk: Desk,
    line: Line,
    now: float,
    send: Callable[[str], Coroutine[any, any, None]],
    earlier: Callable[[], Coroutine[any, any, None]],
    call: Callable[[str, bool], Coroutine[any, any, None]],
    show_person: Callable[[str], Coroutine[any, any, None]],
    quit_line: Callable[[str], Coroutine[any, any, None]],
    typing_now: Callable[[], None],
) -> JsxElement {
    has draft: str = "";
    has box: Ref[any] = Ref(None);

    entries = desk.said.get(line.id, []);
    newest = entries[-1].seq if entries else 0;
    direct = line.kind == "direct";
    peer = desk.person(desk.peer(line));
    away = direct and peer.state != "in" and peer.handle != desk.me;
    live = desk.calls.get(line.id);
    in_it = live is not None and desk.me in live.peers;
    typers = desk.typers(line.id, now);

    can with [newest] entry {
        el = box.current;
        if el is not None and el is not JsNull {
            el.scrollTop = el.scrollHeight;
        }
    }

    async def submit {
        text = draft.strip();
        if text == "" {
            return;
        }
        draft = "";
        await send(text);
    }

    async def on_key(e: any) {
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            await submit();
        }
    }

    def on_input(e: any) {
        draft = e.target.value;
        typing_now();
    }

    return <section className="thread">
        <header className="thread-head">
            {<Face who={peer} size={36} /> if direct else <span className="thread-hash">#</span>}
            <div className="thread-title">
                <h2>{desk.title(line)}</h2>
                {<Tag who={peer} now={now} />
                    if direct
                    else <small>
                        {line.topic if line.topic != "" else f"{len(line.members)} on this line"}
                    </small>}
            </div>
            <div className="thread-acts">
                <button className="btn" disabled={in_it} onClick={lambda { call(line.id, False) }}>
                    {"Join call" if live is not None and not in_it else "Call"}
                </button>
                <button
                    className="btn"
                    disabled={in_it}
                    onClick={lambda { call(line.id, True) }}
                >Video</button>
                {<button
                    className="btn btn-quiet"
                    onClick={lambda { quit_line(line.id) }}
                >Leave</button>
                    if not direct and line.name != "lobby"
                    else None}
            </div>
        </header>
        {<p className={"banner tone-" + peer.state}>
            <span><b>{peer.name}</b> is {state_label(
                    peer.state
                ).lower()}{f", {back_in(peer.until, now)}"
                    if peer.until > 0.0
                    else ""}{f" ({back_at(peer.until, now)})" if peer.until > 0.0 else ""}.
                    {f" “{peer.note}”"
                    if peer.note != ""
                    else ""}{" What you send lands quietly and waits in their catch-up."}</span>
            {<button className="btn btn-small" onClick={lambda { show_person(peer.cover) }}>
                        Ask {desk.person(peer.cover).name}, who is covering
                    </button>
                if peer.cover != "" and peer.cover != desk.me
                else None}
            {<b className="banner-you">You are covering.</b> if peer.cover == desk.me else None}
        </p>
            if away
            else None}
        {<p className="banner banner-call">
            <span><i className="row-live" /> A call is on with {names_of(desk, live.peers)}.</span>
            <button
                className="btn btn-small btn-strong"
                onClick={lambda { call(line.id, False) }}
            >Join</button>
            <button
                className="btn btn-small"
                onClick={lambda { call(line.id, True) }}
            >Join with video</button>
        </p>
            if live is not None and not in_it
            else None}
        <div className="thread-scroll" ref={box}>
            {<button className="link thread-earlier" onClick={earlier}>Show earlier</button>
                if entries and not desk.whole(line.id)
                else None}
            {<p className="empty">Nothing has been said here yet. Say the first thing.</p>
                if not entries
                else None}
            {rows_of(desk, entries, line, call)}
        </div>
        <p className="typing">
            {f"{names_of(desk, typers)} {'is' if len(typers) == 1 else 'are'} typing…"
                if typers
                else ""}
        </p>
        <footer className="composer">
            <textarea
                value={draft}
                rows={1}
                placeholder={f"Say something to {desk.title(line)}" if direct else f"Say something on #{line.name}"}
                onInput={on_input}
                onKeyDown={on_key}
            />
            <button
                className="btn btn-strong"
                disabled={draft.strip() == ""}
                onClick={submit}
            >Send</button>
        </footer>
    </section>;
}
