impl depth -> int {
    kept: any = window.history.state;
    if kept is None or kept is JsNull {
        return 0;
    }
    n: any = getattr(kept, "depth", 0);
    return int(n) if n else 0;
}

impl address(to: str) -> str {
    plain: str = window.location.pathname + window.location.search;
    return plain if to == "" else plain + "#" + to;
}

impl page -> JsxPage {
    has phase: str = "boot",
        rev: int = 0,
        now: float = 0.0,
        at: str = "",
        over: str = "",
        said: str = "",
        fresh: int = 0,
        linked: bool = True,
        found: list[Line] = [],
        turn: Ref[int] = Ref(0),
        typed: Ref[float] = Ref(0.0),
        recent: Ref[str] = Ref(""),
        ticker: Ref[any] = Ref(None),
        ears: Ref[any] = Ref(None),
        act: str = "",
        act_for: str = "",
        deed: Ref[any] = Ref(None),
        invited: bool = False,
        offered: bool = False,
        steps: bool = False,
        asked: str = "",
        asked_video: bool = False,
        ended: Ref[bool] = Ref(True),
        stirred: Ref[float] = Ref(0.0),
        stage_box: Ref[any] = Ref(None);

    def clock -> float {
        return now_s() + desk.skew;
    }

    def bump {
        rev = rev + 1;
        now = clock();
    }

    def close_over {
        over = "";
    }

    def open_over(what: str) {
        over = what;
    }

    def say_with(words: str, does: str, then: Callable[[], None]) {
        said = words;
        act = does;
        act_for = words;
        deed.current = then;
    }

    async def do_deed {
        said = "";
        if deed.current is not None {
            deed.current();
        }
    }

    def reading(id: str) -> bool {
        looked: bool = document.hasFocus();
        return at == id
            and id not in opening
            and looked
            and not document.hidden
            and bool(ended.current)
            and now_s() - (stirred.current or 0.0) < IDLE;
    }

    async def read_open(id: str) {
        if reading(id) {
            await read_up(id);
        }
    }

    async def read_up(id: str) {
        l = desk.lines.get(id);
        if l is None or l.read >= l.total {
            return;
        }
        upto = l.total;
        desk.saw(l, upto);
        bump();
        try {
            await mark_read(id, upto);
        } except RemoteError as e {
            console.warn("intercom: what was read was not kept", e.detail);
        }
    }

    async def open_up(id: str) {
        if id in opening {
            try {
                got: list[Entry] = await history(id, 0, 50);
                desk.keep(got, id);
            } except RemoteError as e {
                desk.said.pop(id, None);
                said = told(e);
                if at == id {
                    step_back();
                }
                asyncio.create_task(check_in());
            }
            opening.pop(id, None);
        }
        bump();
        await read_open(id);
    }

    def route {
        raw: str = decodeURIComponent(window.location.hash);
        to = raw[1:];
        if to.startswith("line=") and to[5:] in desk.lines {
            id = to[5:];
            l = desk.lines[id];
            if at != id {
                fresh = l.read if l.read < l.total else 0;
            }
            if id not in desk.said {
                desk.said[id] = [];
                opening[id] = True;
            }
            at = id;
            ended.current = True;
            recent.current = id;
            asyncio.create_task(open_up(id));
            return;
        }
        if to == "call" and mesh.line != "" {
            at = "call";
            return;
        }
        at = "board" if to == "board" else "";
    }

    def go(to: str) {
        over = "";
        if address(to) != address("") + window.location.hash {
            window.history.pushState(
                {"depth": depth() + 1, "up": at == ""}, "", address(to)
            );
        }
        route();
    }

    def step_back {
        if depth() > 0 {
            window.history.back();
            return;
        }
        window.history.replaceState({"depth": 0}, "", address(""));
        route();
    }

    def go_up {
        kept: any = window.history.state;
        if depth() > 0 and getattr(kept, "up", False) {
            window.history.back();
            return;
        }
        window.history.replaceState({"depth": depth()}, "", address(""));
        route();
    }

    async def show_line(id: str) {
        if id in desk.lines {
            go("line=" + encodeURIComponent(id));
        }
    }

    async def line_with(handle: str) -> str {
        if handle == "" or handle == desk.me {
            return "";
        }
        had = desk.direct_with(handle);
        if had is not None {
            return had.id;
        }
        try {
            made: Line = await open_direct(handle);
            desk.lines[made.id] = made;
            return made.id;
        } except RemoteError as e {
            said = told(e);
        }
        return "";
    }

    async def show_person(handle: str) {
        if handle == desk.me {
            over = "you";
            return;
        }
        id = await line_with(handle);
        if id != "" {
            await show_line(id);
        }
    }

    def show_board {
        go("board");
    }

    def on_phone -> bool {
        narrow: bool = window.matchMedia("(max-width: 760px)").matches;
        return narrow;
    }

    def show_talk {
        lines = desk.ordered("channel");
        id = recent.current or "";
        if id not in desk.lines {
            id = lines[0].id if lines else "";
        }
        go("" if on_phone() or id == "" else "line=" + encodeURIComponent(id));
    }

    async def earlier(id: str) {
        first = desk.earliest(id);
        if first <= 1 {
            return;
        }
        try {
            more: list[Entry] = await history(id, first, 50);
            desk.keep(more, id);
            bump();
        } except RemoteError as e {
            said = told(e);
        }
    }

    async def send(id: str, text: str) -> bool {
        try {
            made: Entry = await say(id, text);
            desk.take(Signal(kind="post", line=id, sender=desk.me, post=made), clock());
            bump();
            return True;
        } except RemoteError as e {
            said = "That message wasn’t sent. " + told(e);
            asyncio.create_task(check_in());
        }
        return False;
    }

    async def reword_it(id: str, seq: int, text: str) -> bool {
        try {
            made: Entry = await reword(id, seq, text);
            desk.take(Signal(kind="edit", line=id, sender=desk.me, post=made), clock());
            bump();
            return True;
        } except RemoteError as e {
            said = "Your change wasn’t saved. " + told(e);
        }
        return False;
    }

    async def unsay_it(id: str, seq: int) -> bool {
        try {
            made: Entry = await unsay(id, seq);
            desk.take(Signal(kind="edit", line=id, sender=desk.me, post=made), clock());
            bump();
            return True;
        } except RemoteError as e {
            said = "That message wasn’t deleted. " + told(e);
        }
        return False;
    }

    def at_end(yes: bool) {
        ended.current = yes;
        if yes and at in desk.lines {
            asyncio.create_task(read_open(at));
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
        if at in desk.lines and (last is None or t - last > 3.0) {
            typed.current = t;
            asyncio.create_task(tell_typing(at));
        }
    }

    async def quit_call(line: str) {
        try {
            await call_leave(line);
        } except RemoteError as e {
            console.warn("intercom: leaving the call was not told", e.detail);
        }
    }

    async def hang_up {
        line = mesh.line;
        if line == "" {
            return;
        }
        stop(mesh);
        bump();
        await quit_call(line);
    }

    async def clear_calls(id: str) {
        l = desk.lines.get(id);
        if l is None or l.read >= l.total {
            return;
        }
        try {
            got: list[Entry] = await history(id, 0, 50);
            waiting = [
                e
                for e in got
                if e.seq > l.read and e.kind == "text" and e.author != desk.me
            ];
            if not waiting and (not got or got[0].seq <= l.read + 1) {
                await read_up(id);
            }
        } except RemoteError as e {
            console.debug("intercom: call notes were not cleared", e.detail);
        }
    }

    async def take_part(id: str, video: bool, again: bool) {
        if id not in desk.lines {
            return;
        }
        if mesh.line == id {
            go("call");
            return;
        }
        old = mesh.line;
        desk.rings = [r for r in desk.rings if r.line != id];
        stop(mesh);
        mesh.line = id;
        go("call");
        bump();
        await start(mesh, id, desk.me, desk.ice, video);
        if old != "" {
            await quit_call(old);
        }
        if mesh.line != id {
            return;
        }
        bump();
        try {
            c: Call = await call_start(id, video);
            desk.take_call(c);
            mesh.ready = True;
            if again {
                claim(mesh, c.peers);
            }
            sync(mesh, c.peers);
            asyncio.create_task(clear_calls(id));
        } except RemoteError as e {
            stop(mesh);
            said = told(e);
        }
        bump();
    }

    async def start_call(id: str, video: bool) {
        over = "";
        await take_part(id, video, False);
    }

    async def place_call(id: str, video: bool) {
        l = desk.lines.get(id);
        if l is None {
            return;
        }
        who = desk.person(desk.peer(l));
        if l.kind == "direct"
            and id not in desk.calls
            and (who.state != "in" or not who.online)
        {
            asked = id;
            asked_video = video;
            over = "ask";
            return;
        }
        await start_call(id, video);
    }

    async def ring_line {
        try {
            count: int = await call_ring(mesh.line);
            if count == 0 {
                said = "No one could be rung just now.";
            }
        } except RemoteError as e {
            said = told(e);
        }
    }

    async def pick_mic(id: str) {
        store_up("mic", id);
        said = await use_mic(mesh, id);
    }

    async def pick_cam(id: str) {
        store_up("cam", id);
        said = await use_cam(mesh, id);
    }

    async def retry_mic {
        await use_mic(mesh, mesh.mic_id);
    }

    async def take_offer {
        await ask_notice();
        store_up("notices", "asked");
        offered = False;
    }

    def drop_offer {
        store_up("notices", "asked");
        offered = False;
    }

    def drop_steps {
        forget("steps");
        steps = False;
    }

    async def dial(handle: str) {
        id = await line_with(handle);
        if id != "" {
            await place_call(id, False);
        }
    }

    async def rejoin(id: str) {
        await take_part(id, False, True);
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
        if not has_mic(mesh) {
            asyncio.create_task(retry_mic());
            return;
        }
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

    async def out(
        state: str, note: str, minutes: int, until: float, cover: str
    ) -> bool {
        try {
            p: Person = await step_out(state, note, minutes, until, cover);
            desk.people[p.handle] = p;
            bump();
            return True;
        } except RemoteError as e {
            said = told(e);
        }
        return False;
    }

    async def come_back(show: bool) {
        try {
            d: Digest = await step_in();
            me = desk.myself();
            me.state = "in";
            me.note = "";
            me.cover = "";
            me.until = 0.0;
            if d.missed {
                desk.digest = d;
                if show {
                    go("board");
                } else {
                    waited = sum([m.unread for m in d.missed]);
                    say_with(
                        f"You’re back. {waited} "
                        f"{'message' if waited == 1 else 'messages'} waited for you."
                            if waited > 0
                            else "You’re back. Some calls came while you were out.",
                        "Show",
                        show_board,
                    );
                }
            }
            bump();
        } except RemoteError as e {
            said = told(e);
        }
    }

    async def back {
        await come_back(True);
    }

    async def rename_me(name: str) {
        try {
            p: Person = await rename(name);
            desk.people[p.handle] = p;
            bump();
        } except RemoteError as e {
            said = told(e);
        }
    }

    async def restore(handle: str) {
        try {
            p: Person = await restore_person(handle);
            desk.people[p.handle] = p;
            bump();
            said = f"{p.name} can sign in again.";
        } except RemoteError as e {
            said = told(e);
        }
    }

    async def remove(handle: str) {
        try {
            p: Person = await remove_person(handle);
            desk.people[p.handle] = p;
            bump();
            say_with(
                f"{p.name} was removed from the team.",
                "Undo",
                lambda { asyncio.create_task(restore(handle)); },
            );
        } except RemoteError as e {
            said = told(e);
        }
    }

    async def browse_lines {
        try {
            found = await browse();
            over = "book";
        } except RemoteError as e {
            said = told(e);
        }
    }

    async def join(id: str) {
        try {
            l: Line = await join_line(id);
            desk.lines[l.id] = l;
            await show_line(l.id);
        } except RemoteError as e {
            said = told(e);
        }
    }

    async def open_new(name: str, topic: str) {
        try {
            l: Line = await open_line(name, topic);
            desk.lines[l.id] = l;
            await show_line(l.id);
        } except RemoteError as e {
            said = told(e);
        }
    }

    async def quit_line(id: str) {
        l = desk.lines.get(id);
        named = l.name if l is not None else "";
        try {
            await leave_line(id);
            if id in desk.lines {
                del desk.lines[id];
            }
            if at == id {
                step_back();
            }
            bump();
            say_with(
                f"You left #{named}.", "Undo", lambda { asyncio.create_task(join(id)); }
            );
        } except RemoteError as e {
            said = told(e);
        }
    }

    def dismiss {
        desk.digest = None;
        bump();
    }

    async def sync_up(invite: str = "") {
        h: Hello = await hello(invite);
        desk.absorb(h, now_s());
        for id in list(desk.said.keys()) {
            l = desk.lines.get(id);
            if l is None {
                del desk.said[id];
                continue;
            }
            had = desk.said[id];
            if id not in opening and (not had or had[-1].seq < l.total) {
                latest: list[Entry] = await history(id, 0, 50);
                desk.mend(id, latest);
            }
        }
        if mesh.ready and desk.in_call() != mesh.line {
            stop(mesh);
            said = "The call dropped while you were disconnected.";
        }
        if phase == "in"
            and at != ""
            and at != "board"
            and at != "call"
            and at not in desk.lines
        {
            step_back();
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
        before = desk.lines[s.line].read if s.line in desk.lines else 0;
        got = desk.take(s, clock());
        if got == "removed" {
            turn.current = (turn.current or 0) + 1;
            stop(mesh);
            drop_drafts(desk.me);
            await sign_out();
            await go_out(REMOVED);
            return;
        }
        if got == "rtc" {
            if mesh.line != "" and mesh.line == s.line {
                await hear(mesh, s.sender, s.payload);
            }
            return;
        }
        if got == "call" {
            settle_call(s.line);
        }
        if got == "left" and at == s.line {
            step_back();
        }
        if got == "declined" and mesh.line == s.line {
            said = f"{desk.person(s.sender).name} can’t pick up right now.";
        }
        if got == "typing" {
            setTimeout(bump, 4100);
        }
        if got == "ring" {
            ring_while(lambda -> bool { return len(desk.rings) > 0; });
            notice(
                f"{desk.person(s.sender).name} is calling",
                "Open Intercom to answer.",
                "ring-" + s.line,
                bump,
            );
        }
        watching = reading(s.line);
        if (got == "direct" or got == "ring")
            and notice_state() == "default"
            and recall("notices") == ""
        {
            offered = True;
        }
        if got == "direct" and not watching {
            blip();
            l = desk.lines.get(s.line);
            if l is not None and s.post is not None {
                who = desk.person(s.post.author).name;
                notice(
                    who if l.kind == "direct" else f"{who} in #{l.name}",
                    s.post.text,
                    "line-" + s.line,
                    lambda { asyncio.create_task(show_line(s.line)); },
                );
            }
        }
        if s.kind == "post" and at == s.line {
            if watching {
                await read_up(s.line);
            } elif before > 0
                and s.post is not None
                and s.post.author != desk.me
                and s.post.seq == before + 1
            {
                fresh = before;
            }
        }
        bump();
    }

    async def follow(mine: int) {
        while turn.current == mine {
            parted = False;
            try {
                async for sig in listen() {
                    s: Signal = sig;
                    if turn.current != mine {
                        break;
                    }
                    parted = s.kind == "bye";
                    try {
                        await on_signal(s);
                    } except Exception as err {
                        console.warn("intercom: a signal could not be taken in", err);
                    }
                    if s.kind == "hello" {
                        linked = True;
                    }
                }
            } except RemoteRejected as e {
                console.debug("intercom: the feed was refused", e.detail);
                await check_in();
            } except RemoteError as e {
                console.debug("intercom: the feed dropped", e.detail);
            }
            if turn.current == mine {
                if not parted {
                    linked = False;
                }
                await asyncio.sleep(0.2 if parted else 2.0);
            }
        }
    }

    async def arrive(name: str, invite: str) {
        try {
            await sync_up(invite);
            if name != "" {
                store_up("steps", "show");
                await rename_me(name);
            }
            load_drafts(desk.me);
            steps = recall("steps") != "";
            mesh.mic_id = recall("mic");
            mesh.cam_id = recall("cam");
            if window.location.search != "" {
                window.history.replaceState(
                    window.history.state,
                    "",
                    window.location.pathname + window.location.hash,
                );
            }
            mesh.changed = bump;
            mine = (turn.current or 0) + 1;
            turn.current = mine;
            said = "";
            linked = True;
            phase = "in";
            route();
            asyncio.create_task(follow(mine));
        } except RemoteError as e {
            said = told(e);
            if e.detail == REMOVED {
                await sign_out();
            }
            await ask_invite();
            phase = "out";
        }
    }

    async def check_in {
        mine = turn.current;
        still: bool = await signed_in();
        if still or phase != "in" or turn.current != mine {
            return;
        }
        turn.current = (turn.current or 0) + 1;
        stop(mesh);
        await go_out("You were signed out. Please sign in again.");
    }

    async def go_out(words: str) {
        desk.clear();
        opening.clear();
        window.history.replaceState({"depth": 0}, "", address(""));
        at = "";
        over = "";
        offered = False;
        said = words;
        phase = "out";
        await ask_invite();
    }

    async def ask_invite {
        try {
            invited = await asks_invite();
        } except RemoteError as e {
            console.debug("intercom: the sign-up rule was not told", e.detail);
        }
    }

    async def leave {
        turn.current = (turn.current or 0) + 1;
        await hang_up();
        await sign_out();
        drop_drafts(desk.me);
        await go_out("");
    }

    async def beat {
        if phase != "in" {
            return;
        }
        if desk.lapse(clock()) {
            await come_back(False);
        }
        bump();
    }

    def stir {
        stirred.current = now_s();
        if phase == "in" and at in desk.lines {
            l = desk.lines[at];
            if l.read < l.total {
                asyncio.create_task(read_open(at));
            }
        }
    }

    def on_key(e: any) {
        stir();
        if phase != "in" {
            return;
        }
        if (e.metaKey or e.ctrlKey) and e.key == "k" {
            e.preventDefault();
            over = "" if over == "find" else "find";
            return;
        }
        if e.altKey and not e.ctrlKey and not e.metaKey and desk.rings {
            ring = desk.rings[0];
            if e.code == "KeyA" {
                e.preventDefault();
                asyncio.create_task(start_call(ring.line, ring.video));
            } elif e.code == "KeyD" {
                e.preventDefault();
                asyncio.create_task(decline(ring.line));
            }
        }
    }

    def on_pop {
        if phase == "in" {
            over = "";
            route();
        }
    }

    async can with entry {
        ticker.current = setInterval(lambda { asyncio.create_task(beat()); }, 5000);
        use_theme(recall("theme"));
        set_volume(recall("volume"));
        stirred.current = now_s();
        ears.current = {"seen": stir, "key": on_key, "pop": on_pop};
        for what in STIRS {
            window.addEventListener(what, ears.current["seen"], {"passive": True});
        }
        document.addEventListener("keydown", ears.current["key"]);
        window.addEventListener("popstate", ears.current["pop"]);
        if await signed_in() {
            await arrive("", "");
        } else {
            await ask_invite();
            phase = "out";
        }
    }

    can with exit {
        turn.current = (turn.current or 0) + 1;
        clearInterval(ticker.current);
        for what in STIRS {
            window.removeEventListener(what, ears.current["seen"]);
        }
        document.removeEventListener("keydown", ears.current["key"]);
        window.removeEventListener("popstate", ears.current["pop"]);
        stop(mesh);
    }

    can with [rev, at] entry {
        if at == "call" and mesh.line == "" {
            step_back();
        }
    }

    can with [rev, phase] entry {
        waiting = desk.loud_all() if phase == "in" else 0;
        if phase == "in" and desk.rings {
            document.title = f"{desk.person(desk.rings[0].starter).name} is calling";
        } else {
            document.title = f"({waiting}) Intercom" if waiting > 0 else "Intercom";
        }
    }

    if phase == "boot" {
        return <p className="boot"><Mark size={64} /></p>;
    }
    if phase == "out" {
        return <Gate enter={arrive} said={said} invited={invited} />;
    }
    line = desk.lines.get(at);
    talk = desk.lines.get(mesh.line);
    halls = desk.ordered("channel");
    lobby = halls[0] if halls else None;
    held = desk.in_call();
    ghost = desk.lines.get(held) if held != "" and mesh.line == "" else None;
    onstage = at == "call" and talk is not None;
    wanted = desk.lines.get(asked);
    sheeted = over in ["you", "find", "book", "gear"]
        or (over == "about" and line is not None)
        or (over == "ask" and wanted is not None);
    above = <>
        <Rings desk={desk} answer={start_call} decline={decline} />
        <Toast
            said={said}
            act={act if act_for == said else ""}
            do_it={do_deed}
            clear={lambda { said = ""; }}
        />
    </>;
    bar = (talk is not None and not onstage) or ghost is not None;
    return <div
        className={"shell tone-" + lamp_of(desk.myself()) + (" shell-home" if at == "" else "") + (" shell-board" if at == "board" else "") + (" shell-bar" if bar else "") + (" shell-stage" if onstage else "")}
    >
        <button
            className="skip"
            onClick={lambda {
                el: any = stage_box.current;
                if el is not None and el is not JsNull {
                    el.focus();
                }
            }}
        >Skip to content</button>
        <Rail
            desk={desk}
            now={now}
            at={"board" if at == "" and not on_phone() else at}
            linked={linked}
            show_line={show_line}
            show_person={show_person}
            show_board={show_board}
            show_talk={show_talk}
            open_over={open_over}
            browse_lines={browse_lines}
            foot={<Offer accept={take_offer} dismiss={drop_offer} /> if offered else None}
        />
        <main className="main" ref={stage_box} tabIndex={-1}>
            {<Stage
                desk={desk}
                mesh={mesh}
                line={talk}
                hang_up={hang_up}
                mic={toggle_mic}
                cam={toggle_cam}
                shrink={lambda { show_line(mesh.line) }}
                ring_all={ring_line}
                gear={lambda { open_over("gear"); }}
                retry={retry_mic}
            />
                if onstage and talk is not None
                else <Thread
                    key={line.id}
                    desk={desk}
                    line={line}
                    now={now}
                    fresh={fresh}
                    loading={line.id in opening}
                    oncall={mesh.line == line.id}
                    send={send}
                    earlier={earlier}
                    call={place_call}
                    show_person={show_person}
                    reword={reword_it}
                    unsay={unsay_it}
                    at_end={at_end}
                    about={lambda { over = "about"; }}
                    typing_now={typing_now}
                    go_home={go_up}
                />
                    if line is not None
                    else <Board
                        desk={desk}
                        now={now}
                        show_person={show_person}
                        dial={dial}
                        go_home={go_up}
                        set_status={lambda { open_over("you"); }}
                        restore={restore}
                    >
                        {<Steps
                            lobby={lobby}
                            invite={desk.invite}
                            show_line={show_line}
                            set_status={lambda { open_over("you"); }}
                            dismiss={drop_steps}
                        />
                            if steps
                            else None}
                        <Catchup desk={desk} show_line={show_line} dismiss={dismiss} />
                    </Board>}
        </main>
        <Speakers mesh={mesh} />
        {<CallBar
            desk={desk}
            mesh={mesh}
            line={talk}
            hang_up={hang_up}
            mic={toggle_mic}
            grow={lambda { go("call"); }}
        />
            if talk is not None and not onstage
            else None}
        {<Ghost
            title={desk.title(ghost) if ghost.kind == "direct" else "#" + ghost.name}
            rejoin={lambda { rejoin(ghost.id) }}
            drop_it={lambda { quit_call(ghost.id) }}
        />
            if ghost is not None
            else None}
        {<p className="cut" role="status">You’re offline. Reconnecting…</p>
            if not linked
            else None}
        {above if not sheeted else None}
        {<Sheet label="You" kind="you" close={close_over} above={above}>
            <You
                me={desk.myself()}
                people={list(desk.people.values())}
                now={now}
                oncall={mesh.line != ""}
                step_out={out}
                step_in={back}
                rename={rename_me}
                leave={leave}
                done={close_over}
            />
        </Sheet>
            if over == "you"
            else None}
        {<Sheet label="Call" kind="ask" close={close_over} above={above}>
            <Ask
                desk={desk}
                line={wanted}
                now={now}
                video={asked_video}
                call={start_call}
                write_to={show_line}
                dial={dial}
            />
        </Sheet>
            if over == "ask" and wanted is not None
            else None}
        {<Sheet
            label="Microphone and camera"
            kind="gear"
            close={close_over}
            above={above}
        >
            <Gear
                mic_id={mesh.mic_id}
                cam_id={mesh.cam_id}
                pick_mic={pick_mic}
                pick_cam={pick_cam}
                done={close_over}
            />
        </Sheet>
            if over == "gear"
            else None}
        {<Sheet label="Find" kind="find" close={close_over} above={above}>
            <Find
                desk={desk}
                now={now}
                show_person={show_person}
                show_line={show_line}
                done={close_over}
            />
        </Sheet>
            if over == "find"
            else None}
        {<Sheet label="Lines" kind="book" close={close_over} above={above}>
            <LineBook found={found} join={join} open_new={open_new} done={close_over} />
        </Sheet>
            if over == "book"
            else None}
        {<Sheet label="Details" kind="about" close={close_over} above={above}>
            <About
                desk={desk}
                line={line}
                now={now}
                show_person={show_person}
                call={place_call}
                quit_line={quit_line}
                remove={remove}
                restore={restore}
                done={close_over}
            />
        </Sheet>
            if over == "about" and line is not None
            else None}
    </div>;
}
