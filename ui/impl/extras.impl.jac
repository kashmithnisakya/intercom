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
                role="alert"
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
                <div className="ring-acts">
                    <button
                        className="btn btn-stop"
                        onClick={lambda { decline(c.line) }}
                    ><PhoneOff size={16} aria-hidden="true" />
                        Decline
                    </button>
                    <button
                        className={"btn" + (" btn-go" if c.video else "")}
                        aria-label="Answer with video"
                        onClick={lambda { answer(c.line, True) }}
                    ><Video size={17} aria-hidden="true" />
                        Video
                    </button>
                    <button
                        className={"btn" + ("" if c.video else " btn-go")}
                        onClick={lambda { answer(c.line, False) }}
                    ><Phone size={16} aria-hidden="true" />
                        Answer
                    </button>
                </div>
                <small className="ring-keys">Alt + A answers, Alt + D declines</small>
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
        making: bool = False,
        seek: str = "";

    slug = line_slug(name);
    taken = slug in [l.name for l in found];

    q = seek.strip().lower().lstrip("#");
    shown = sorted(
        [l for l in found if q in l.name or q in l.topic.lower()],
        key=lambda (l: Line) -> float { -l.last_at },
    );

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
                >Create line</button>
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
        <p className="fields-said book-lead">Channels anyone in the team can join.</p>
        {<div className="book-seek">
            <input
                className="input"
                value={seek}
                aria-label="Find a line"
                placeholder="Find a line"
                onInput={lambda (e: any) { seek = e.target.value; }}
            />
        </div>
            if len(found) > 6
            else None}
        <ul className="book-list">
            {[
                <li key={l.id}>
                    <span className="hash"><Hash size={18} aria-hidden="true" /></span>
                    <span className="book-words">
                        <b>{l.name}</b>
                        <small>
                            {f"{len(l.members)} "
                                f"{'person' if len(l.members) == 1 else 'people'}"}
                            {f", active {short_day(l.last_at)}"
                                if l.last_at > 0.0
                                else ""}
                            {f". {l.topic}" if l.topic != "" else ""}
                        </small>
                    </span>
                    <button
                        className={"btn btn-small" + ("" if l.joined else " btn-main")}
                        onClick={lambda { join(l.id) }}
                    >{"Open" if l.joined else "Join"}</button>
                </li>
                for l in shown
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
    remove: Callable[[str], Coroutine[any, any, None]],
    restore: Callable[[str], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement {
    has sure: bool = False;

    async def let_go(handle: str) {
        done();
        await remove(handle);
    }

    async def let_in(handle: str) {
        done();
        await restore(handle);
    }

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
        first = who.name.split(" ")[0];
        may = desk.myself().admin and who.handle != desk.me and not who.admin;
        return <div className={"about tone-" + lamp_of(who)}>
            <Face
                who={who}
                size={88}
                badge={True}
                left={left_of(who.since, who.until, now) if out and who.until > 0.0 else -1.0}
            />
            <h2>{who.name}</h2>
            <p className="about-handle">@{who.handle}{", admin"
                    if who.admin
                    else ""}</p>
            <p className="about-place">
                {place_of(who)}
                {(" until " + back_at(who.until, now))
                    if out and who.until > 0.0
                    else ""}
            </p>
            {<p className="about-note">{who.note}</p> if who.note != "" else None}
            {<div className="about-acts">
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
                if not who.gone
                else None}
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
            {<button className="btn about-back" onClick={lambda { let_in(who.handle) }}>
                Let {first} back in
            </button>
                if may and who.gone
                else None}
            {<button
                className="about-leave"
                onClick={lambda { sure = True; }}
            ><UserMinus size={15} aria-hidden="true" />
                Remove from team
            </button>
                if may and not who.gone and not sure
                else None}
            {<section className="about-sure" role="alert">
                <h3>Remove {who.name}?</h3>
                <ul>
                    <li
                    >{first} is signed out of Intercom at once, and leaves any call.</li>
                    <li>Their messages stay.</li>
                    <li>You can let them back in from the board.</li>
                    <li>
                        {"They know the invite code. Change INTERCOM_INVITE to stop "
                            "them joining under another name."
                            if desk.invite != ""
                            else "Sign-up is open, so they could join under another "
                                "name. Set INTERCOM_INVITE to stop that."}
                    </li>
                </ul>
                <div>
                    <button
                        className="btn"
                        onClick={lambda { sure = False; }}
                    >Cancel</button>
                    <button
                        className="btn btn-stop"
                        onClick={lambda { let_go(who.handle) }}
                    >
                        Remove {first}</button>
                </div>
            </section>
                if may and not who.gone and sure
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

impl Toast(
    said: str,
    act: str,
    do_it: Callable[[], Coroutine[any, any, None]],
    clear: Callable[[], None],
) -> JsxElement | None {
    has timer_id: Ref[any] = Ref(None);

    can with [said] entry {
        clearTimeout(timer_id.current);
        if said != "" {
            timer_id.current = setTimeout(clear, 10000 if act != "" else 7000);
        }
    }

    can with exit {
        clearTimeout(timer_id.current);
    }

    return <div className="toasts" role="status">
        {<p key={said} className="toast">
            <span>{said}</span>
            {<button className="toast-act" onClick={do_it}>{act}</button>
                if act != ""
                else None}
            <button aria-label="Dismiss" onClick={clear}>
                <X size={14} aria-hidden="true" />
            </button>
        </p>
            if said != ""
            else None}
    </div>;
}

impl Ask(
    desk: Desk,
    line: Line,
    now: float,
    video: bool,
    call: Callable[[str, bool], Coroutine[any, any, None]],
    write_to: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement {
    who = desk.person(desk.peer(line));
    first = who.name.split(" ")[0];
    out = who.state != "in";
    cover = desk.person(who.cover);
    return <div className={"ask tone-" + lamp_of(who)}>
        <Face who={who} size={56} badge={True} />
        <h2>{first} is {place_of(who).lower()}{" until " + back_at(who.until, now)
                if out and who.until > 0.0
                else ""}</h2>
        <p>A call won’t ring. {first} will see that you called.</p>
        <div className="ask-acts">
            <button
                className="btn btn-main"
                data-first
                onClick={lambda { write_to(line.id) }}
            >Leave a message</button>
            {<button className="btn" onClick={lambda { dial(who.cover) }}>
                Call {cover.name.split(" ")[0]} instead
            </button>
                if who.cover != "" and who.cover != desk.me
                else None}
            <button
                className="btn"
                onClick={lambda { call(line.id, video) }}
            >Call anyway</button>
        </div>
    </div>;
}

impl gear_of(kind: str) -> list[list[str]] {
    out: list[list[str]] = [];
    try {
        found: any = await navigator.mediaDevices.enumerateDevices();
        count: int = found.length;
        for i in range(count) {
            if found[i].kind == kind and found[i].deviceId != "" {
                name: str = found[i].label;
                out.append([
                    str(found[i].deviceId),
                    name if name != "" else f"Device {len(out) + 1}",
                ]);
            }
        }
    } except Exception as err {
        console.debug("intercom: the devices could not be listed", err);
    }
    return out;
}

impl Gear(
    mic_id: str,
    cam_id: str,
    pick_mic: Callable[[str], Coroutine[any, any, None]],
    pick_cam: Callable[[str], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement {
    has mics: list[list[str]] = [],
        cams: list[list[str]] = [];

    async can with entry {
        mics = await gear_of("audioinput");
        cams = await gear_of("videoinput");
    }

    return <div className="gear">
        <h2>Microphone and camera</h2>
        <label className="pick">
            <span>Microphone</span>
            <select
                value={mic_id}
                data-first
                onChange={lambda (e: any) { pick_mic(e.target.value) }}
            >
                <option value="">Browser’s choice</option>
                {[<option key={d[0]} value={d[0]}>{d[1]}</option> for d in mics]}
            </select>
        </label>
        <label className="pick">
            <span>Camera</span>
            <select
                value={cam_id}
                onChange={lambda (e: any) { pick_cam(e.target.value) }}
            >
                <option value="">Browser’s choice</option>
                {[<option key={d[0]} value={d[0]}>{d[1]}</option> for d in cams]}
            </select>
        </label>
        {<p>
            Nothing to choose from. Allow the microphone and camera in your browser’s settings for this page.
        </p>
            if not mics and not cams
            else None}
        <button className="btn btn-main" onClick={done}>Done</button>
    </div>;
}

impl Steps(
    lobby: Line | None,
    invite: str,
    show_line: Callable[[str], Coroutine[any, any, None]],
    set_status: Callable[[], None],
    dismiss: Callable[[], None],
) -> JsxElement {
    has copied: bool = False;

    async def copy {
        link: str = window.location.origin + window.location.pathname;
        if invite != "" {
            link += "?invite=" + encodeURIComponent(invite);
        }
        try {
            await navigator.clipboard.writeText(link);
            copied = True;
        } except Exception as err {
            console.debug("intercom: nothing was copied", err);
        }
    }

    async def open_lobby {
        if lobby is not None {
            await show_line(lobby.id);
        }
    }

    return <section className="steps" aria-label="Getting started">
        <header>
            <div><h2>Welcome to Intercom</h2><p>Three things to try first.</p></div>
            <button
                className="round"
                aria-label="Dismiss"
                title="Dismiss"
                onClick={dismiss}
            ><X size={16} aria-hidden="true" /></button>
        </header>
        <ul>
            {<li>
                <div>
                    <b>Say hello in #{lobby.name}</b>
                    <p>Everyone in the team can read it.</p>
                </div>
                <button className="btn" onClick={open_lobby}>Open #{lobby.name}</button>
            </li>
                if lobby is not None
                else None}
            <li>
                <div><b>Bring your team</b><p>Send them the link to this page.</p></div>
                <button className="btn" onClick={copy}>
                    {"Copied" if copied else "Copy link"}
                </button>
            </li>
            <li>
                <div>
                    <b>Step out for a moment</b>
                    <p
                    >Messages wait quietly, and you get a summary when you’re back.</p>
                </div>
                <button className="btn" onClick={set_status}>Try it</button>
            </li>
        </ul>
    </section>;
}

impl Offer(
    accept: Callable[[], Coroutine[any, any, None]], dismiss: Callable[[], None]
) -> JsxElement {
    return <section className="offer" aria-label="Notifications">
        <p>Get a notification when someone calls or writes to you?</p>
        <div>
            <button className="btn btn-main btn-small" onClick={accept}>Turn on</button>
            <button className="btn btn-small" onClick={dismiss}>Not now</button>
        </div>
    </section>;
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
