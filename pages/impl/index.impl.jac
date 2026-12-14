impl page -> JsxPage {
    has phase: str = "boot";
    has rev: int = 0;
    has now: float = 0.0;
    has open_id: str = "";
    has pane: str = "board";
    has said: str = "";
    has browsing: bool = False;
    has found: list[Line] = [];
    has menu: bool = False;
    has turn: Ref[int] = Ref(0);
    has typed: Ref[float] = Ref(0.0);
    has ticker: Ref[any] = Ref(None);
    has watcher: Ref[any] = Ref(None);

    def clock -> float {
        return now_s() + desk.skew;
    }

    def bump {
        rev = rev + 1;
        now = clock();
    }

    async def read_up(id: str) {
        l = desk.lines.get(id);
        if l is None or l.read >= l.total {
            return;
        }
        upto = l.total;
        l.read = upto;
        bump();
        try {
            await mark_read(id, upto);
        } except RemoteError as e {
            console.warn("intercom: what was read was not kept", e.detail);
        }
    }

    async def show_line(id: str) {
        if id not in desk.lines {
            return;
        }
        open_id = id;
        pane = "line";
        menu = False;
        if id not in desk.said {
            desk.said[id] = [];
            try {
                got: list[Entry] = await history(id, 0, 50);
                desk.keep(got, id);
            } except RemoteError as e {
                del desk.said[id];
                said = e.detail;
            }
        }
        await read_up(id);
        bump();
    }

    async def show_person(handle: str) {
        if handle == "" or handle == desk.me {
            return;
        }
        had = desk.direct_with(handle);
        if had is not None {
            await show_line(had.id);
            return;
        }
        try {
            made: Line = await open_direct(handle);
            desk.lines[made.id] = made;
            await show_line(made.id);
        } except RemoteError as e {
            said = e.detail;
        }
    }

    def show_board {
        pane = "board";
        menu = False;
    }

    async def earlier {
        id = open_id;
        first = desk.earliest(id);
        if first <= 1 {
            return;
        }
        try {
            more: list[Entry] = await history(id, first, 50);
            desk.keep(more, id);
            bump();
        } except RemoteError as e {
            said = e.detail;
        }
    }

    async def send(text: str) {
        id = open_id;
        try {
            made: Entry = await say(id, text);
            desk.take(Signal(kind="post", line=id, sender=desk.me, post=made), clock());
            bump();
        } except RemoteError as e {
            said = e.detail;
        }
    }

    async def tell_typing(id: str) {
        try {
            await typing(id);
        } except RemoteError as e {
            console.debug("intercom: typing was not told", e.detail);
        }
    }

    def typing_now {
        t = now_s();
        last = typed.current;
        if open_id != "" and (last is None or t - last > 3.0) {
            typed.current = t;
            asyncio.create_task(tell_typing(open_id));
        }
    }

    async def hang_up {
        line = mesh.line;
        if line == "" {
            return;
        }
        stop(mesh);
        bump();
        try {
            await call_leave(line);
        } except RemoteError as e {
            console.warn("intercom: leaving the call was not told", e.detail);
        }
    }

    async def start_call(id: str, video: bool) {
        if id not in desk.lines or mesh.line == id {
            return;
        }
        if mesh.line != "" {
            await hang_up();
        }
        desk.rings = [r for r in desk.rings if r.line != id];
        await start(mesh, id, desk.me, desk.ice, video);
        bump();
        try {
            c: Call = await call_start(id, video);
            desk.take_call(c);
            mesh.ready = True;
            sync(mesh, c.peers);
        } except RemoteError as e {
            stop(mesh);
            said = e.detail;
        }
        bump();
    }

    async def dial(handle: str) {
        await show_person(handle);
        l = desk.direct_with(handle);
        if l is not None {
            await start_call(l.id, False);
        }
    }

    async def leave_ghost(id: str) {
        try {
            await call_leave(id);
        } except RemoteError as e {
            said = e.detail;
        }
    }

    async def rejoin(id: str) {
        await leave_ghost(id);
        await start_call(id, False);
    }

    async def decline(id: str) {
        desk.rings = [r for r in desk.rings if r.line != id];
        bump();
        try {
            await call_decline(id);
        } except RemoteError as e {
            console.debug("intercom: declining was not told", e.detail);
        }
    }

    def toggle_mic {
        set_mic(mesh, not mesh.mic);
    }

    async def toggle_cam {
        if mesh.cam {
            camera_off(mesh);
        } else {
            said = await camera_on(mesh);
        }
    }

    def settle_call(line: str) {
        if not mesh.ready or mesh.line != line {
            return;
        }
        c = desk.calls.get(line);
        if c is None or desk.me not in c.peers {
            stop(mesh);
            return;
        }
        had = len(mesh.links) > 0;
        sync(mesh, c.peers);
        l = desk.lines.get(line);
        if had and len(c.peers) == 1 and l is not None and l.kind == "direct" {
            said = f"{desk.title(l)} left the call.";
            asyncio.create_task(hang_up());
        }
    }

    async def out(state: str, note: str, minutes: int, until: float, cover: str) {
        try {
            p: Person = await step_out(state, note, minutes, until, cover);
            desk.people[p.handle] = p;
            bump();
        } except RemoteError as e {
            said = e.detail;
        }
    }

    async def back {
        try {
            d: Digest = await step_in();
            me = desk.myself();
            me.state = "in";
            me.note = "";
            me.cover = "";
            me.until = 0.0;
            if d.missed {
                desk.digest = d;
            }
            bump();
        } except RemoteError as e {
            said = e.detail;
        }
    }

    async def rename_me(name: str) {
        try {
            p: Person = await rename(name);
            desk.people[p.handle] = p;
            bump();
        } except RemoteError as e {
            said = e.detail;
        }
    }

    async def browse_lines {
        try {
            found = await browse();
            browsing = True;
            menu = False;
        } except RemoteError as e {
            said = e.detail;
        }
    }

    async def join(id: str) {
        try {
            l: Line = await join_line(id);
            desk.lines[l.id] = l;
            browsing = False;
            await show_line(l.id);
        } except RemoteError as e {
            said = e.detail;
        }
    }

    async def open_new(name: str, topic: str) {
        try {
            l: Line = await open_line(name, topic);
            desk.lines[l.id] = l;
            browsing = False;
            await show_line(l.id);
        } except RemoteError as e {
            said = e.detail;
        }
    }

    async def quit_line(id: str) {
        try {
            await leave_line(id);
            if id in desk.lines {
                del desk.lines[id];
            }
            if open_id == id {
                pane = "board";
                open_id = "";
            }
            bump();
        } except RemoteError as e {
            said = e.detail;
        }
    }

    def dismiss {
        desk.digest = None;
        bump();
    }

    async def sync_up {
        h: Hello = await hello();
        desk.absorb(h, now_s());
        for id in list(desk.said.keys()) {
            l = desk.lines.get(id);
            if l is None {
                del desk.said[id];
                continue;
            }
            had = desk.said[id];
            if not had or had[-1].seq < l.total {
                fresh: list[Entry] = await history(id, 0, 50);
                desk.mend(id, fresh);
            }
        }
        if mesh.ready and desk.in_call() != mesh.line {
            stop(mesh);
            said = "The call dropped while the line was away.";
        }
        if pane == "line" and open_id not in desk.lines {
            pane = "board";
            open_id = "";
        }
        bump();
    }

    async def on_signal(s: Signal) {
        if s.kind == "ping" or s.kind == "bye" {
            return;
        }
        if s.kind == "hello" {
            await sync_up();
            return;
        }
        if (s.kind == "post" or s.kind == "ring") and s.line not in desk.lines {
            try {
                seen: Line = await line_view(s.line);
                desk.lines[seen.id] = seen;
            } except RemoteError as e {
                console.debug("intercom: a line could not be looked up", e.detail);
                return;
            }
        }
        got = desk.take(s, clock());
        if got == "rtc" {
            if mesh.line != "" and mesh.line == s.line {
                await hear(mesh, s.sender, s.payload);
            }
            return;
        }
        if got == "call" {
            settle_call(s.line);
        }
        if got == "left" and open_id == s.line {
            pane = "board";
            open_id = "";
        }
        if got == "declined" and mesh.line == s.line {
            said = f"{desk.person(s.sender).name} cannot pick up right now.";
        }
        if got == "typing" {
            setTimeout(bump, 4100);
        }
        if got == "ring" {
            ring_while(lambda -> bool { return len(desk.rings) > 0; });
        }
        watching = pane == "line" and open_id == s.line and not document.hidden;
        if got == "direct" and not watching {
            blip();
        }
        if s.kind == "post" and watching {
            await read_up(s.line);
        }
        bump();
    }

    async def follow(mine: int) {
        while turn.current == mine {
            try {
                async for sig in listen() {
                    s: Signal = sig;
                    if turn.current != mine {
                        break;
                    }
                    try {
                        await on_signal(s);
                    } except Exception as err {
                        console.warn("intercom: a signal could not be taken in", err);
                    }
                }
            } except RemoteError as e {
                console.debug("intercom: the feed dropped", e.detail);
            }
            if turn.current == mine {
                await asyncio.sleep(2.0);
            }
        }
    }

    async def arrive {
        try {
            await sync_up();
            mesh.changed = bump;
            mine = (turn.current or 0) + 1;
            turn.current = mine;
            said = "";
            phase = "in";
            asyncio.create_task(follow(mine));
        } except RemoteError as e {
            said = e.detail;
            phase = "out";
        }
    }

    async def enter {
        if await sign_in() {
            await arrive();
        }
    }

    async def leave {
        turn.current = (turn.current or 0) + 1;
        await hang_up();
        await sign_out();
        desk.clear();
        open_id = "";
        pane = "board";
        said = "";
        phase = "out";
    }

    async def beat {
        if phase != "in" {
            return;
        }
        if desk.lapse(clock()) {
            await back();
        }
        bump();
    }

    def seen_again {
        if phase == "in" and pane == "line" and open_id != "" and not document.hidden {
            asyncio.create_task(read_up(open_id));
        }
    }

    async can with entry {
        ticker.current = setInterval(lambda { asyncio.create_task(beat()); }, 5000);
        watcher.current = seen_again;
        document.addEventListener("visibilitychange", watcher.current);
        if await signed_in() {
            await arrive();
        } else {
            phase = "out";
        }
    }

    can with exit {
        turn.current = (turn.current or 0) + 1;
        clearInterval(ticker.current);
        document.removeEventListener("visibilitychange", watcher.current);
        stop(mesh);
    }

    can with [rev, phase] entry {
        waiting = desk.unread_all() if phase == "in" else 0;
        document.title = f"({waiting}) Intercom" if waiting > 0 else "Intercom";
    }

    if phase == "boot" {
        return <p className="boot"><span className="brand-mark"><i /><i /><i /></span></p>;
    }
    if phase == "out" {
        return <Gate enter={enter} said={said} />;
    }
    line = desk.lines.get(open_id) if pane == "line" else None;
    held = desk.in_call();
    ghost = desk.lines.get(held) if held != "" and mesh.line != held else None;
    return <div className={"shell" + (" shell-menu" if menu else "")}>
        <Rail
            desk={desk}
            now={now}
            open_id={open_id}
            pane={pane}
            show_line={show_line}
            show_person={show_person}
            show_board={show_board}
            browse_lines={browse_lines}
            leave={leave}
            rename={rename_me}
        >
            <Pegs
                me={desk.myself()}
                people={list(desk.people.values())}
                now={now}
                step_out={out}
                step_in={back}
            />
        </Rail>
        <main className="main">
            <button className="menu-btn" onClick={lambda { menu = not menu; }}>
                <span className="brand-mark"><i /><i /><i /></span>
                {"Close" if menu else "Lines and people"}
                {<b className="count">{desk.unread_all()}</b> if desk.unread_all() > 0 else None}
            </button>
            {<p className="notice">
                <span>{said}</span>
                <button className="link" onClick={lambda { said = ""; }}>dismiss</button>
            </p>
                if said != ""
                else None}
            {<p className="notice notice-call">
                <span>
                    You are still in a call {("with " if ghost.kind == "direct" else "on #")
                        + desk.title(ghost)} from another tab or an earlier page.
                </span>
                <button
                    className="btn btn-small btn-strong"
                    onClick={lambda { rejoin(ghost.id) }}
                >Rejoin here</button>
                <button
                    className="btn btn-small"
                    onClick={lambda { leave_ghost(ghost.id) }}
                >Leave it</button>
            </p>
                if ghost is not None
                else None}
            <Stage
                desk={desk}
                mesh={mesh}
                now={now}
                hang_up={hang_up}
                mic={toggle_mic}
                cam={toggle_cam}
                show_line={show_line}
            />
            <Catchup desk={desk} show_line={show_line} dismiss={dismiss} />
            {<Thread
                key={line.id}
                desk={desk}
                line={line}
                now={now}
                send={send}
                earlier={earlier}
                call={start_call}
                show_person={show_person}
                quit_line={quit_line}
                typing_now={typing_now}
            />
                if line is not None
                else <Board desk={desk} now={now} show_person={show_person} dial={dial} />}
        </main>
        <Rings desk={desk} answer={start_call} decline={decline} />
        {<LineBook
            desk={desk}
            found={found}
            join={join}
            open_new={open_new}
            close={lambda { browsing = False; }}
        />
            if browsing
            else None}
    </div>;
}
