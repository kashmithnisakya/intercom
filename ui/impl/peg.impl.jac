impl spans_for(state: str) -> list[int] {
    if state == "focus" {
        return [30, 60, 120];
    }
    if state == "lunch" {
        return [30, 45, 60];
    }
    return [10, 20, 45];
}

impl Pegs(
    me: Person,
    people: list[Person],
    now: float,
    step_out: Callable[[str, str, int, float, str], Coroutine[any, any, None]],
    step_in: Callable[[], Coroutine[any, any, None]],
) -> JsxElement {
    has picked: str = "";
    has minutes: int = 0;
    has day: str = "";
    has note: str = "";
    has cover: str = "";

    def pick(state: str) {
        if picked == state {
            picked = "";
            return;
        }
        picked = state;
        minutes = default_minutes(state);
        day = day_after(now_s(), 1) if state == "leave" else "";
    }

    async def go {
        until = morning_of(day) if picked == "leave" and day != "" else 0.0;
        await step_out(picked, note, 0 if picked == "leave" else minutes, until, cover);
        picked = "";
        note = "";
        cover = "";
    }

    async def stretch {
        left = max(0, int((me.until - now) // 60.0));
        await step_out(me.state, me.note, left + 15, 0.0, me.cover);
    }

    if me.state != "in" {
        exact = back_at(me.until, now);
        return <section className={"pegs pegs-out tone-" + me.state}>
            <p className="pegs-now">
                <b>{state_label(me.state)}</b>
                <span>{back_in(me.until, now)}{f" · {exact}" if exact != "" else ""}</span>
            </p>
            {<p className="pegs-note">{me.note}</p> if me.note != "" else None}
            {<p className="pegs-note">{me.cover} is covering for you</p>
                if me.cover != ""
                else None}
            <p className="pegs-hint">Messages land quietly. Calls do not ring you.</p>
            <div className="pegs-row">
                <button className="btn btn-strong" onClick={step_in}>I am back</button>
                {<button className="btn" onClick={stretch}>+15 min</button>
                    if me.until > 0.0
                    else None}
            </div>
        </section>;
    }
    return <section className="pegs">
        <p className="pegs-title">Step out</p>
        <div className="pegs-grid">
            {[
                <button
                    key={s}
                    className={"peg tone-" + s + (" peg-on" if picked == s else "")}
                    onClick={lambda { pick(s); }}
                ><i className={"lamp lamp-" + s} />{state_label(s)}</button>
                for s in ["focus", "lunch", "away", "leave"]
            ]}
        </div>
        {<div className={"pegs-form tone-" + picked}>
            {<label className="field">
                <span>Back on</span>
                <input
                    type="date"
                    value={day}
                    min={day_after(now_s(), 0)}
                    onInput={lambda (e: any) { day = e.target.value; }}
                />
            </label>
                if picked == "leave"
                else <div className="chips">
                    {[
                        <button
                            key={m}
                            className={"chip" + (" chip-on" if minutes == m else "")}
                            onClick={lambda { minutes = m; }}
                        >{m} min
                            </button>
                        for m in spans_for(picked)
                    ]}
                    <button
                        className={"chip" + (" chip-on" if minutes == 0 else "")}
                        onClick={lambda { minutes = 0; }}
                    >
                            until I say
                        </button>
                </div>}
            <input
                className="input"
                value={note}
                maxLength={140}
                placeholder="A note, if you like"
                onInput={lambda (e: any) { note = e.target.value; }}
            />
            <label className="field">
                <span>Covering for me</span>
                <select value={cover} onChange={lambda (e: any) { cover = e.target.value; }}>
                    <option value="">no one</option>
                    {[
                        <option key={p.handle} value={p.handle}>{p.name}</option>
                        for p in people
                        if p.handle != me.handle
                    ]}
                </select>
            </label>
            <button className="btn btn-strong" onClick={go}>
                {"Go on leave" if picked == "leave" else "Step out"}
            </button>
        </div>
            if picked != ""
            else None}
    </section>;
}
