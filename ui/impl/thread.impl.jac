impl word(desk: Desk, piece: str, n: int) -> any {
    if piece.startswith("@") and len(piece) > 1 {
        named = piece.rstrip(".,!?:;");
        handle = named[1:].lower();
        if handle in desk.people {
            return <span key={n}>
                <b className={"at" + (" at-me" if handle == desk.me else "")}>
                    {named}
                </b>
                {piece[len(named):]}
            </span>;
        }
    }
    if piece.startswith("https://") or piece.startswith("http://") {
        return <a key={n} href={piece} target="_blank" rel="noreferrer noopener">
            {piece}
        </a>;
    }
    return piece;
}

impl names_of(desk: Desk, handles: list[str]) -> str {
    names = [desk.person(h).name for h in handles];
    if len(names) <= 1 {
        return "".join(names);
    }
    return ", ".join(names[:-1]) + " and " + names[-1];
}

impl runs_on(a: Entry, b: Entry) -> bool {
    return a.kind == "text"
        and b.kind == "text"
        and a.author == b.author
        and b.at - a.at < 300.0;
}

impl Bubble(desk: Desk, text: str) -> JsxElement {
    return <div className={"bubble" + (" bubble-jumbo" if jumbo(text) else "")}>
        {[word(desk, piece, n) for (n, piece) in enumerate(pieces(text))]}
    </div>;
}

impl rows_of(
    desk: Desk,
    entries: list[Entry],
    line: Line,
    now: float,
    fresh: int,
    settled: int,
    call: Callable[[str, bool], Coroutine[any, any, None]],
    show_person: Callable[[str], Coroutine[any, any, None]],
) -> list[any] {
    out: list[any] = [];
    group = line.kind != "direct";
    last_call = max([e.seq for e in entries if e.kind == "call"] + [0]);
    news = [
        e.seq
        for e in entries
        if e.seq > fresh and e.seq <= settled and e.author != desk.me
    ]
        if fresh > 0
        else [];
    first_new = news[0] if news else 0;
    for (i, e) in enumerate(entries) {
        prev = entries[i - 1] if i > 0 else None;
        after = entries[i + 1] if i + 1 < len(entries) else None;
        gap = prev is None
            or e.at - prev.at > 1800.0
            or day_key(e.at) != day_key(prev.at);
        if gap {
            out.append(
                <p key={f"t{e.seq}"} className="when"><b>{stamp(e.at, now)}</b> {hhmm(
                        e.at
                    )}</p>,
            );
        }
        if e.seq == first_new {
            out.append(<p key="new" className="newline"><span>New</span></p>);
        }
        who = desk.person(e.author);
        mine = e.author == desk.me;
        if e.kind != "text" {
            live = e.seq == last_call
                and line.id in desk.calls
                and desk.me not in desk.calls[line.id].peers;
            out.append(
                <p key={e.seq} className={"note note-" + e.kind}>
                    {<Video size={14} aria-hidden="true" />
                        if "video" in e.text
                        else <Phone size={13} aria-hidden="true" />}
                    <span>
                        {("You" if mine else who.name)
                            + " "
                            + e.text[0].lower()
                            + e.text[1:].rstrip(".")
                            if e.kind == "call"
                            else e.text.rstrip(".")}
                    </span>
                    <time>{hhmm(e.at)}</time>
                    {<button
                        className="btn btn-go btn-small"
                        onClick={lambda { call(line.id, False) }}
                    >Join</button>
                        if live
                        else None}
                </p>,
            );
            continue;
        }
        first = gap or prev is None or e.seq == first_new or not runs_on(prev, e);
        last = after is None
            or not runs_on(e, after)
            or after.seq == first_new
            or after.at - e.at > 1800.0
            or day_key(after.at) != day_key(e.at);
        out.append(
            <article
                key={e.seq}
                className={"said" + (" said-mine" if mine else "") + (" said-first" if first else "") + (" said-last" if last else "") + (" said-in" if e.seq > settled else "") + (" said-at" if not mine and group and mentions(e.text, desk.me) else "")}
            >
                {<span className="said-face">
                    {<button
                        aria-label={"Message " + who.name}
                        tabIndex={-1}
                        onClick={lambda { show_person(e.author) }}
                    ><Face who={who} size={28} /></button>
                        if last
                        else None}
                </span>
                    if group and not mine
                    else None}
                <div className="said-col">
                    {<b className="said-who">{who.name}</b>
                        if group and not mine and first
                        else None}
                    <Bubble desk={desk} text={e.text} />
                </div>
                <time>{hhmm(e.at)}</time>
            </article>,
        );
    }
    return out;
}

impl Opening(desk: Desk, line: Line, now: float) -> JsxElement {
    if line.kind == "direct" {
        who = desk.person(desk.peer(line));
        return <div className="opening">
            <Face who={who} size={88} badge={True} />
            <h3>{who.name}</h3>
            <p>@{who.handle}</p>
            <p>This is the start of your conversation.</p>
        </div>;
    }
    return <div className="opening">
        <span className="hash hash-big"><Hash size={38} aria-hidden="true" /></span>
        <h3>{line.name}</h3>
        {<p>{line.topic}</p> if line.topic != "" else None}
        <p>This is the start of the line. Everyone on it can read what you say here.</p>
    </div>;
}

impl Thread(
    desk: Desk,
    line: Line,
    now: float,
    fresh: int,
    loading: bool,
    oncall: bool,
    send: Callable[[str, str], Coroutine[any, any, bool]],
    earlier: Callable[[str], Coroutine[any, any, None]],
    call: Callable[[str, bool], Coroutine[any, any, None]],
    show_person: Callable[[str], Coroutine[any, any, None]],
    about: Callable[[], None],
    typing_now: Callable[[], None],
    go_home: Callable[[], None],
) -> JsxElement {
    has draft: str = drafts.get(line.id, ""),
        waiting: list[str] = [],
        below: int = 0,
        more: bool = False,
        picked: int = 0,
        hushed: bool = False,
        box: Ref[any] = Ref(None),
        field: Ref[any] = Ref(None),
        queue: Ref[any] = Ref(None),
        settled: Ref[int] = Ref(0),
        base: Ref[int] = Ref(0),
        missed: Ref[int] = Ref(0);

    entries = desk.said.get(line.id, []);
    newest = entries[-1].seq if entries else 0;
    if not loading and settled.current == 0 {
        settled.current = max(newest, 1);
    }
    direct = line.kind == "direct";
    peer = desk.person(desk.peer(line));
    away = direct and peer.state != "in" and peer.handle != desk.me;
    live = desk.calls.get(line.id);
    typers = desk.typers(line.id, now);
    title = desk.title(line);
    sent = [
        e.text
        for e in entries
        if e.author == desk.me and e.seq > (base.current or 0)
    ];
    ghosts = [t for t in waiting if t not in sent];
    tail = draft.split(" ")[-1].split("\n")[-1];
    asked = tail[1:].lower()
        if not direct and tail.startswith("@") and not hushed
        else "";
    hits: list[Person] = [];
    if tail.startswith("@") and not direct and not hushed {
        crowd = [desk.person(h) for h in line.members if h != desk.me];
        hits = [
            p
            for p in crowd
            if p.handle.startswith(asked) or p.name.lower().startswith(asked)
        ][:5];
        if len(hits) == 1 and hits[0].handle == asked {
            hits = [];
        }
    }
    at_hit = min(picked, max(0, len(hits) - 1));

    def near -> bool {
        el = box.current;
        if el is None or el is JsNull {
            return True;
        }
        top: float = el.scrollTop;
        return abs(top) < 140.0;
    }

    def to_end(smooth: bool) {
        el = box.current;
        if el is not None and el is not JsNull {
            el.scrollTo({"top": 0, "behavior": "smooth" if smooth else "auto"});
        }
        missed.current = 0;
        below = 0;
    }

    def put(text: str) {
        draft = text;
        drafts[line.id] = text;
    }

    def focus {
        el = field.current;
        if el is not None and el is not JsNull {
            el.focus();
        }
    }

    can with [newest] entry {
        if entries and settled.current is not None and newest > settled.current {
            if near() {
                to_end(False);
            } elif entries[-1].author != desk.me {
                missed.current = (missed.current or 0) + 1;
                below = missed.current;
            }
        }
    }

    can with [draft] entry {
        el = field.current;
        if el is not None and el is not JsNull {
            el.style.height = "auto";
            el.style.height = f"{el.scrollHeight}px";
        }
    }

    can with entry {
        if window.matchMedia("(pointer: fine)").matches {
            focus();
        }
    }

    async def submit {
        text = draft.strip();
        if text == "" {
            return;
        }
        put("");
        to_end(False);
        held: list[str] = queue.current if queue.current is not None else [];
        if not held {
            base.current = newest;
        }
        queue.current = held + [text];
        waiting = queue.current;
        if held {
            return;
        }
        while queue.current {
            ok = await send(line.id, queue.current[0]);
            if not ok {
                put("\n".join(queue.current));
                queue.current = [];
            } else {
                queue.current = queue.current[1:];
            }
            waiting = queue.current;
        }
    }

    def name_one(who: Person) {
        put(draft[:len(draft) - len(tail)] + "@" + who.handle + " ");
        picked = 0;
        focus();
    }

    async def on_key(e: any) {
        if e.nativeEvent.isComposing {
            return;
        }
        if hits {
            if e.key == "ArrowDown" or e.key == "ArrowUp" {
                e.preventDefault();
                step = 1 if e.key == "ArrowDown" else len(hits) - 1;
                picked = (at_hit + step) % len(hits);
                return;
            }
            if e.key == "Enter" or e.key == "Tab" {
                e.preventDefault();
                name_one(hits[at_hit]);
                return;
            }
            if e.key == "Escape" {
                e.preventDefault();
                hushed = True;
                return;
            }
        }
        if e.key == "Enter" and not e.shiftKey {
            e.preventDefault();
            await submit();
        }
    }

    def on_input(e: any) {
        put(e.target.value);
        hushed = False;
        picked = 0;
        if draft != "" or e.target.value != "" {
            typing_now();
        }
    }

    async def on_scroll {
        el = box.current;
        if near() and below > 0 {
            missed.current = 0;
            below = 0;
        }
        if more or loading or not entries or desk.whole(line.id) {
            return;
        }
        room: float = el.scrollHeight - el.clientHeight - abs(el.scrollTop);
        if room < 600.0 {
            more = True;
            await earlier(line.id);
            more = False;
        }
    }

    return <section className="thread">
        <header className="bar">
            <button className="back" aria-label="Back" onClick={go_home}>
                <ChevronLeft size={24} aria-hidden="true" />
            </button>
            <button className="bar-title" title="Details" onClick={about}>
                {<Face
                    who={peer}
                    size={36}
                    badge={True}
                    left={left_of(peer.since, peer.until, now) if peer.state != "in" and peer.until > 0.0 else -1.0}
                />
                    if direct
                    else <span className="hash">
                        <Hash size={18} aria-hidden="true" />
                    </span>}
                <span>
                    <h1>{title}</h1>
                    {<small className={"tone-" + lamp_of(peer)}>
                        <em>{where_of(peer, now)}</em>
                    </small>
                        if direct
                        else <small>
                            {line.topic
                                if line.topic != ""
                                else f"{len(line.members)} "
                                    f"{'person' if len(line.members) == 1 else 'people'}"}
                        </small>}
                </span>
            </button>
            <div className="bar-acts">
                {<button
                    className={"btn btn-go" + (" btn-return" if oncall else "")}
                    onClick={lambda { call(line.id, False) }}
                >
                    <Phone size={15} aria-hidden="true" />
                    {"Return to call" if oncall else "Join"}
                    {None
                        if oncall
                        else <span className="btn-count">
                            <Users size={13} aria-hidden="true" />
                            {len(live.peers)}
                        </span>}
                </button>
                    if live is not None
                    else <div className="pair">
                        <button
                            aria-label={"Call " + title}
                            title="Call"
                            onClick={lambda { call(line.id, False) }}
                        ><Phone size={17} aria-hidden="true" /></button>
                        <button
                            aria-label={"Video call " + title}
                            title="Video call"
                            onClick={lambda { call(line.id, True) }}
                        ><Video size={19} aria-hidden="true" /></button>
                    </div>}
            </div>
        </header>
        <div className="talk" ref={box} onScroll={on_scroll} tabIndex={-1}>
            <div className="talk-in" role="log" aria-label={"Messages with " + title}>
                {<div className="bones" aria-hidden="true">
                    <i />
                    <i />
                    <i />
                    <i />
                    <i />
                </div>
                    if loading and not entries
                    else None}
                {<Opening desk={desk} line={line} now={now} />
                    if not loading and (not entries or desk.whole(line.id))
                    else None}
                {<p className="more">Loading earlier messages</p> if more else None}
                {rows_of(
                    desk,
                    entries,
                    line,
                    now,
                    fresh,
                    settled.current or 0,
                    call,
                    show_person,
                )}
                {[
                    <article
                        key={f"g{n}"}
                        className="said said-mine said-first said-last said-in said-wait"
                    >
                        <div className="said-col"><Bubble desk={desk} text={t} /></div>
                    </article>
                    for (n, t) in enumerate(ghosts)
                ]}
                {<p className="typing" aria-live="polite"><span
                        className="dots"
                        aria-hidden="true"
                    ><i /><i /><i /></span>{names_of(desk, typers)} {"is"
                        if len(typers) == 1
                        else "are"} typing
                </p>
                    if typers
                    else None}
            </div>
            <footer className="foot">
                {<button className="newer" onClick={lambda { to_end(True); }}>
                    <ArrowDown size={14} aria-hidden="true" />
                    {f"{below} new message{'' if below == 1 else 's'}"}
                </button>
                    if below > 0
                    else None}
                {<ul className="hits" role="listbox" aria-label="Mention someone">
                    {[
                        <li
                            key={p.handle}
                            role="option"
                            aria-selected={n == at_hit}
                            className={"hit" + (" is-on" if n == at_hit else "")}
                            onMouseDown={lambda (e: any) {
                                e.preventDefault();
                                name_one(p);
                            }}
                        >
                            <Face who={p} size={24} badge={True} />
                            <b>{p.name}</b>
                            <small>@{p.handle}</small>
                        </li>
                        for (n, p) in enumerate(hits)
                    ]}
                </ul>
                    if hits
                    else None}
                {<div className={"hush tone-" + peer.state}>
                    <BellOff size={15} aria-hidden="true" />
                    <p>
                        <b>{peer.name.split(" ")[0]} is {state_label(
                                peer.state
                            ).lower()}{" until " + back_at(peer.until, now)
                                if peer.until > 0.0
                                else ""}.</b>
                        {f" “{peer.note}”"
                            if peer.note != ""
                            else " Your message will wait quietly."}
                    </p>
                    {<button onClick={lambda { show_person(peer.cover) }}><UserCheck
                            size={14}
                            aria-hidden="true"
                        />
                    Ask {desk.person(peer.cover).name.split(" ")[0]} instead
                </button>
                        if peer.cover != "" and peer.cover != desk.me
                        else None}
                    {<em>You’re covering</em> if peer.cover == desk.me else None}
                </div>
                    if away
                    else None}
                <div className="say">
                    <textarea
                        ref={field}
                        value={draft}
                        rows={1}
                        maxLength={4000}
                        aria-label={"Message " + title}
                        placeholder={"Message " + (title if direct else "#" + title)}
                        enterKeyHint="send"
                        onInput={on_input}
                        onKeyDown={on_key}
                    />
                    <button
                        className="say-go"
                        aria-label="Send"
                        disabled={draft.strip() == ""}
                        onMouseDown={lambda (e: any) { e.preventDefault(); }}
                        onClick={submit}
                    ><ArrowUp size={18} strokeWidth={2.6} aria-hidden="true" /></button>
                </div>
            </footer>
        </div>
    </section>;
}
