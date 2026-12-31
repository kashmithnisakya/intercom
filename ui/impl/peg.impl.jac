impl spans_for(state: str) -> list[int] {
    if state == "focus" {
        return [30, 60, 120];
    }
    if state == "lunch" {
        return [30, 45, 60];
    }
    return [10, 20, 45];
}

impl go_words(state: str, until: float, now: float) -> str {
    does = "Step out";
    if state == "focus" {
        does = "Go heads down";
    } elif state == "lunch" {
        does = "Go to lunch";
    } elif state == "leave" {
        does = "Go on leave";
    }
    if until <= 0.0 {
        return does;
    }
    return does
        + " until "
        + (short_day(until) if state == "leave" else back_at(until, now));
}

impl Choices(
    label: str,
    picks: list[tuple[str, str]],
    value: str,
    choose: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement {
    return <div className="pick" role="group" aria-label={label}>
        <span>{label}</span>
        <div className="segs">
            {[
                <button
                    key={v}
                    type="button"
                    aria-pressed={value == v}
                    className={"seg" + (" is-on" if value == v else "")}
                    onClick={lambda { choose(v) }}
                >{words}</button>
                for (v, words) in picks
            ]}
        </div>
    </div>;
}

impl You(
    me: Person,
    people: list[Person],
    now: float,
    oncall: bool,
    step_out: Callable[[str, str, int, float, str], Coroutine[any, any, bool]],
    step_in: Callable[[], Coroutine[any, any, None]],
    rename: Callable[[str], Coroutine[any, any, None]],
    leave: Callable[[], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement {
    has picked: str = "",
        minutes: int = 0,
        day: str = "",
        note: str = "",
        cover: str = "",
        at_hm: str = "",
        editing: bool = False,
        busy: bool = False,
        leaving: bool = False,
        theme: str = recall("theme") or "system",
        volume: str = recall("volume") or "on",
        notices: str = notice_state(),
        naming: bool = False,
        draft: str = "";

    def pick(state: str) {
        if picked == state {
            picked = "";
            return;
        }
        if editing {
            note = "";
            cover = "";
        }
        editing = False;
        picked = state;
        minutes = default_minutes(state);
        day = day_after(now, 1) if state == "leave" else "";
        at_hm = "09:00" if state == "leave" else "";
    }

    def edit {
        editing = True;
        picked = me.state;
        note = me.note;
        cover = me.cover;
        minutes = TIMED if me.until > 0.0 else 0;
        at_hm = hm_of(me.until) if me.until > 0.0 else "09:00";
        day = day_after(me.until, 0) if me.until > 0.0 else "";
    }

    def ends_at -> float {
        if picked == "leave" {
            return at_time(day, at_hm or "09:00") if day != "" else 0.0;
        }
        if minutes == TIMED {
            return next_at(at_hm, now);
        }
        return now + minutes * 60.0 if minutes > 0 else 0.0;
    }

    async def go(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        busy = True;
        timed = picked == "leave" or minutes == TIMED;
        done_well = await step_out(
            picked, note, 0 if timed else minutes, ends_at() if timed else 0.0, cover
        );
        busy = False;
        if done_well {
            done();
        }
    }

    async def choose_theme(v: str) {
        theme = v;
        store_up("theme", v);
        use_theme(v);
    }

    async def choose_volume(v: str) {
        volume = v;
        store_up("volume", v);
        set_volume(v);
        blip();
    }

    async def want_notices {
        notices = await ask_notice();
    }

    async def come_in {
        done();
        await step_in();
    }

    async def sign_off {
        if oncall and not leaving {
            leaving = True;
            return;
        }
        done();
        await leave();
    }

    async def stretch {
        left = max(0, int((me.until - now) // 60.0));
        await step_out(me.state, me.note, left + 15, 0.0, me.cover);
    }

    async def save(e: any) {
        e.preventDefault();
        naming = False;
        if draft.strip() != "" and draft.strip() != me.name {
            await rename(draft.strip());
        }
    }

    out = me.state != "in";
    ends = ends_at() if picked != "" else 0.0;
    others = sorted(
        [p for p in people if p.handle != me.handle and not p.gone],
        key=lambda (p: Person) -> str { p.name.lower() },
    );
    return <div className="you">
        <header className="you-head">
            <Face
                who={me}
                size={56}
                badge={True}
                left={left_of(me.since, me.until, now) if out and me.until > 0.0 else -1.0}
            />
            {<form className="you-name" onSubmit={save}>
                <input
                    className="input"
                    value={draft}
                    maxLength={40}
                    autoFocus
                    aria-label="Your name"
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onBlur={save}
                />
            </form>
                if naming
                else <button
                    className="you-name you-rename"
                    title="Change your name"
                    onClick={lambda {
                        draft = me.name;
                        naming = True;
                    }}
                >
                    <b>{me.name}<Pencil size={13} aria-hidden="true" /></b>
                    <small>@{me.handle}</small>
                </button>}
        </header>
        {<section className={"you-out tone-" + me.state}>
            <div className="you-place">
                <Place lamp={me.state} size={20} />
                <p>
                    <b>{state_label(me.state)}</b>
                    <small>
                        {"Back at " + back_at(me.until, now)
                            if me.until > 0.0
                            else "Until you say you are back"}
                    </small>
                </p>
            </div>
            {<p className="you-note">{me.note}</p> if me.note != "" else None}
            {<p className="you-note">{"".join([
                    p.name
                    for p in people
                    if p.handle == me.cover
                ])} is covering for you.</p>
                if me.cover != ""
                else None}
            <div className="you-acts">
                <button
                    className="btn btn-main"
                    data-first
                    onClick={come_in}
                >I’m back</button>
                <button className="btn" onClick={edit}>Edit</button>
                {<button className="btn" onClick={stretch}>15 more minutes</button>
                    if me.until > 0.0
                    else None}
            </div>
        </section>
            if out
            else None}
        <form onSubmit={go}>
            <h3 className="you-ask">
                {"Edit your status" if editing else "Change to" if out else "Step out"}
            </h3>
            {<div className="tilesets">
                {[
                    <button
                        key={s}
                        type="button"
                        data-first={True if s == "focus" and not out else None}
                        aria-pressed={picked == s}
                        className={"tileset tone-" + s + (" is-on" if picked == s else "")}
                        onClick={lambda { pick(s); }}
                    ><i><Place lamp={s} size={20} /></i>{state_label(s)}</button>
                    for s in ["focus", "lunch", "away", "leave"]
                    if s != me.state
                ]}
            </div>
                if not editing
                else None}
            {<div className={"you-form tone-" + picked}>
                {<div className="you-days">
                    <div className="segs">
                        {[
                            <button
                                key={label}
                                type="button"
                                aria-pressed={day == value}
                                className={"seg" + (" is-on" if day == value else "")}
                                onClick={lambda { day = value; }}
                            >{label}</button>
                            for (label, value) in [
                                ("Tomorrow", day_after(now, 1)),
                                ("Monday", next_monday(now)),
                            ]
                        ]}
                    </div>
                    <div className="you-until">
                        <input
                            className="input"
                            type="date"
                            aria-label="Back on"
                            value={day}
                            min={day_after(now, 0 if editing else 1)}
                            onInput={lambda (e: any) { day = e.target.value; }}
                        />
                        <input
                            className="input"
                            type="time"
                            aria-label="Back at"
                            value={at_hm}
                            onInput={lambda (e: any) { at_hm = e.target.value; }}
                        />
                    </div>
                </div>
                    if picked == "leave"
                    else <div className="you-days">
                        <div className="segs segs-fit">
                            {[
                                <button
                                    key={m}
                                    type="button"
                                    aria-pressed={minutes == m}
                                    className={"seg" + (" is-on" if minutes == m else "")}
                                    onClick={lambda {
                                        minutes = m;
                                        if m == TIMED and at_hm == "" {
                                            at_hm = hm_of(now + 3600.0);
                                        }
                                    }}
                                >
                                    {"No end time"
                                        if m == 0
                                        else "Until…"
                                            if m == TIMED
                                            else f"{m} min"
                                                if m < 60
                                                else f"{m // 60} h"}
                                </button>
                                for m in spans_for(picked) + [TIMED, 0]
                            ]}
                        </div>
                        {<input
                            className="input"
                            type="time"
                            aria-label="Back at"
                            value={at_hm}
                            onInput={lambda (e: any) { at_hm = e.target.value; }}
                        />
                            if minutes == TIMED
                            else None}
                    </div>}
                <input
                    className="input"
                    value={note}
                    maxLength={140}
                    aria-label="Note"
                    placeholder="Add a note"
                    onInput={lambda (e: any) { note = e.target.value; }}
                />
                <label className="pick">
                    <span>Covering for you</span>
                    <select
                        value={cover}
                        onChange={lambda (e: any) { cover = e.target.value; }}
                    >
                        <option value="">No one</option>
                        {[
                            <option key={p.handle} value={p.handle}>{p.name}</option>
                            for p in others
                        ]}
                    </select>
                </label>
                <button className="btn btn-main" type="submit" disabled={busy}>
                    {"Save" if editing else go_words(picked, ends, now)}
                </button>
                <p
                    className="you-hint"
                >Messages will wait quietly and calls won’t ring you.</p>
            </div>
                if picked != ""
                else None}
        </form>
        <section className="you-more" aria-label="This browser">
            <Choices
                label="Theme"
                picks={[("system", "System"), ("light", "Light"), ("dark", "Dark")]}
                value={theme}
                choose={choose_theme}
            />
            <Choices
                label="Sounds"
                picks={[("off", "Off"), ("low", "Quiet"), ("on", "On")]}
                value={volume}
                choose={choose_volume}
            />
            {<div className="pick">
                <span>Notifications</span>
                {<button
                    className="btn btn-small"
                    onClick={want_notices}
                >Turn on</button>
                    if notices == "default"
                    else <small>
                        {"On"
                            if notices == "granted"
                            else "Blocked in your browser’s settings"}
                    </small>}
            </div>
                if notices != "none"
                else None}
        </section>
        <button className="you-leave" onClick={sign_off}>
            <LogOut size={15} aria-hidden="true" />
            {"Leave the call and sign out" if leaving else "Sign out"}
        </button>
    </div>;
}
