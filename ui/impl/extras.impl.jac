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
            <article
                key={c.line}
                className="ring"
                role="alertdialog"
                aria-label="Incoming call"
            >
                <Face who={desk.person(c.starter)} size={48} />
                <div>
                    <b>{desk.person(c.starter).name}</b>
                    <small>
                        {"Video call" if c.video else "Call"}
                        {f" on #{desk.lines[c.line].name}"
                            if c.line in desk.lines
                                and desk.lines[c.line].kind == "channel"
                            else ""}
                    </small>
                </div>
                <button
                    className="knob knob-end"
                    aria-label="Decline"
                    title="Decline"
                    onClick={lambda { decline(c.line) }}
                ><PhoneOff size={19} aria-hidden="true" /></button>
                <button
                    className={"knob" + (" knob-go" if c.video else " knob-soft")}
                    aria-label="Accept with video"
                    title="Accept with video"
                    onClick={lambda { answer(c.line, True) }}
                ><Video size={20} aria-hidden="true" /></button>
                <button
                    className={"knob" + (" knob-soft" if c.video else " knob-go")}
                    aria-label="Accept"
                    title="Accept"
                    onClick={lambda { answer(c.line, False) }}
                ><Phone size={19} aria-hidden="true" /></button>
            </article>
            for c in desk.rings
        ]}
    </div>;
}

impl Catchup(
    desk: Desk,
    show_line: Callable[[str], Coroutine[any, any, None]],
    dismiss: Callable[[], None],
) -> JsxElement | None {
    d = desk.digest;
    if d is None {
        return None;
    }
    return <section
        className={"catchup tone-" + d.state}
        aria-label="While you were out"
    >
        <header>
            <span className="catchup-icon"><Place lamp={d.state} size={20} /></span>
            <div>
                <h2>While you were out</h2>
                <p>{state_label(d.state)} for {span_of(
                        d.until - d.since
                    )}. Nothing rang; this waited for you.</p>
            </div>
            <button
                className="round"
                aria-label="Dismiss"
                title="Dismiss"
                onClick={dismiss}
            ><X size={16} aria-hidden="true" /></button>
        </header>
        <ul>
            {[
                <li key={m.line}>
                    <button onClick={lambda { show_line(m.line) }}>
                        {<Face who={desk.person(m.name)} size={38} />
                            if m.kind == "direct"
                            else <span className="hash">
                                <Hash size={18} aria-hidden="true" />
                            </span>}
                        <span className="catchup-words">
                            <b>
                                {desk.person(m.name).name
                                    if m.kind == "direct"
                                    else m.name}
                            </b>
                            {<small>
                                {(desk.person(m.last.author).name.split(" ")[0] + ": ")
                                    if m.kind != "direct"
                                    else ""}
                                {m.last.text[:140]}
                            </small>
                                if m.last is not None
                                else None}
                        </span>
                        {<span className="chip chip-call"><PhoneMissed
                                size={13}
                                aria-hidden="true"
                            />{m.calls} missed</span>
                            if m.calls > 0
                            else None}
                        {<span className="chip chip-at">@{m.mentions}</span>
                            if m.mentions > 0 and m.kind != "direct"
                            else None}
                        {<b className="count">{m.unread}</b> if m.unread > 0 else None}
                    </button>
                </li>
                for m in d.missed
            ]}
        </ul>
    </section>;
}

impl LineBook(
    found: list[Line],
    join: Callable[[str], Coroutine[any, any, None]],
    open_new: Callable[[str, str], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement {
    has name: str = "",
        topic: str = "",
        making: bool = False;

    slug = line_slug(name);
    taken = slug in [l.name for l in found];

    async def make(e: any) {
        e.preventDefault();
        if slug != "" and not taken {
            await open_new(name, topic);
        }
    }

    if making {
        return <form className="book" onSubmit={make}>
            <header className="sheet-head">
                <button
                    type="button"
                    className="text-btn"
                    onClick={lambda { making = False; }}
                >Back</button>
                <h2>New line</h2>
                <button
                    className="text-btn text-btn-main"
                    type="submit"
                    disabled={slug == "" or taken}
                >Open</button>
            </header>
            <div className="fields">
                <label>
                    <span>Name</span>
                    <input
                        value={name}
                        maxLength={32}
                        autoFocus
                        placeholder="design-review"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label>
                    <span>Topic</span>
                    <input
                        value={topic}
                        maxLength={120}
                        placeholder="What it’s for"
                        onInput={lambda (e: any) { topic = e.target.value; }}
                    />
                </label>
            </div>
            <p className={"fields-said" + (" fields-bad" if taken else "")}>
                {f"#{slug} is already open. Join it instead."
                    if taken
                    else f"Opens as #{slug}. Anyone in the team can join."
                        if slug != ""
                        else "Anyone in the team can join."}
            </p>
        </form>;
    }
    return <div className="book">
        <header className="sheet-head">
            <button className="text-btn" onClick={done}>Done</button>
            <h2>Lines</h2>
            <button
                className="text-btn text-btn-main"
                onClick={lambda { making = True; }}
            >New line</button>
        </header>
        <ul className="book-list">
            {[
                <li key={l.id}>
                    <span className="hash"><Hash size={18} aria-hidden="true" /></span>
                    <span className="book-words">
                        <b>{l.name}</b>
                        <small>
                            {f"{len(l.members)} "
                                f"{'person' if len(l.members) == 1 else 'people'}"}
                            {f". {l.topic}" if l.topic != "" else ""}
                        </small>
                    </span>
                    <button
                        className={"btn btn-small" + ("" if l.joined else " btn-main")}
                        onClick={lambda { join(l.id) }}
                    >{"Open" if l.joined else "Join"}</button>
                </li>
                for l in found
            ]}
        </ul>
    </div>;
}

impl About(
    desk: Desk,
    line: Line,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    call: Callable[[str, bool], Coroutine[any, any, None]],
    quit_line: Callable[[str], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement {
    async def ring(video: bool) {
        done();
        await call(line.id, video);
    }

    async def meet(handle: str) {
        done();
        await show_person(handle);
    }

    async def quit {
        done();
        await quit_line(line.id);
    }

    if line.kind == "direct" {
        who = desk.person(desk.peer(line));
        out = who.state != "in";
        return <div className={"about tone-" + lamp_of(who)}>
            <Face
                who={who}
                size={88}
                badge={True}
                left={left_of(who.since, who.until, now) if out and who.until > 0.0 else -1.0}
            />
            <h2>{who.name}</h2>
            <p className="about-handle">@{who.handle}</p>
            <p className="about-place">
                {place_of(who)}
                {(" until " + back_at(who.until, now))
                    if out and who.until > 0.0
                    else ""}
            </p>
            {<p className="about-note">{who.note}</p> if who.note != "" else None}
            <div className="about-acts">
                <button onClick={done}><MessageCircle
                        size={20}
                        aria-hidden="true"
                    />Message</button>
                <button onClick={lambda { ring(False) }}><Phone
                        size={19}
                        aria-hidden="true"
                    />Call</button>
                <button onClick={lambda { ring(True) }}><Video
                        size={21}
                        aria-hidden="true"
                    />Video</button>
            </div>
            {<button className="about-row" onClick={lambda { meet(who.cover) }}>
                <Face who={desk.person(who.cover)} size={30} badge={True} />
                <span>
                    <b>{desk.person(who.cover).name}</b>
                    <small>Covering for {who.name.split(" ")[0]}</small>
                </span>
                <UserCheck size={16} aria-hidden="true" />
            </button>
                if who.cover != ""
                else None}
        </div>;
    }
    crowd = sorted(
        [desk.person(h) for h in line.members],
        key=lambda (p: Person) -> str {
            ("0" if lamp_of(p) == "in" else "1") + p.name.lower()
        },
    );
    return <div className="about">
        <span className="hash hash-big"><Hash size={36} aria-hidden="true" /></span>
        <h2>{line.name}</h2>
        {<p className="about-topic">{line.topic}</p> if line.topic != "" else None}
        <h3>{len(crowd)} {"person" if len(crowd) == 1 else "people"}</h3>
        <div className="about-crowd">
            {[
                <button
                    key={p.handle}
                    className={"about-row tone-" + lamp_of(p)}
                    disabled={p.handle == desk.me}
                    onClick={lambda { meet(p.handle) }}
                >
                    <Face who={p} size={32} badge={True} />
                    <span>
                        <b>{p.name}{" (you)" if p.handle == desk.me else ""}</b>
                        <small>{where_of(p, now)}</small>
                    </span>
                </button>
                for p in crowd
            ]}
        </div>
        {<button className="about-leave" onClick={quit}><LogOut
                size={15}
                aria-hidden="true"
            />
            Leave this line
        </button>
            if line.name != "lobby"
            else None}
    </div>;
}

impl Toast(said: str, clear: Callable[[], None]) -> JsxElement | None {
    has timer_id: Ref[any] = Ref(None);

    can with [said] entry {
        clearTimeout(timer_id.current);
        if said != "" {
            timer_id.current = setTimeout(clear, 6000);
        }
    }

    return <div className="toasts" role="status">
        {<p key={said} className="toast">
            <span>{said}</span>
            <button aria-label="Dismiss" onClick={clear}>
                <X size={14} aria-hidden="true" />
            </button>
        </p>
            if said != ""
            else None}
    </div>;
}

impl Ghost(
    title: str,
    rejoin: Callable[[], Coroutine[any, any, None]],
    drop_it: Callable[[], Coroutine[any, any, None]],
) -> JsxElement {
    return <div
        className="callbar callbar-ghost"
        role="region"
        aria-label="Call open elsewhere"
    >
        <span><b>{title}</b><small>You’re still in this call</small></span>
        <button className="btn btn-small btn-go" onClick={rejoin}>Rejoin here</button>
        <button className="btn btn-small" onClick={drop_it}>Leave</button>
    </div>;
}
