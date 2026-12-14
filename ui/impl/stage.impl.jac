impl Tile(
    stream: any, sound: any, who: Person, mine: bool, video: bool, state: str = ""
) -> JsxElement {
    has screen: Ref[any] = Ref(None);
    has speaker: Ref[any] = Ref(None);

    can with [stream, video] entry {
        el = screen.current;
        if el is not None and el is not JsNull {
            if stream is None or stream is JsNull {
                el.srcObject = JsNull;
            } elif el.srcObject is not stream {
                el.srcObject = stream;
            }
        }
    }

    can with [sound] entry {
        el = speaker.current;
        if el is not None and el is not JsNull and sound is not None and sound is not JsNull {
            if el.srcObject is not sound {
                el.srcObject = sound;
            }
        }
    }

    return <figure
        className={"tile" + (" tile-video" if video else "") + (" tile-mine" if mine else "")}
    >
        <video ref={screen} autoPlay playsInline muted />
        {None if mine else <audio ref={speaker} autoPlay />}
        {None if video else <Face who={who} size={72} />}
        <figcaption>
            <b>{who.name}{" (you)" if mine else ""}</b>
            {<small>{state}</small> if state != "" else None}
        </figcaption>
    </figure>;
}

impl link_state(mesh: Mesh, peer: str) -> str {
    link = mesh.links.get(peer);
    if link is None or link.state == "new" or link.state == "connecting" {
        return "connecting…";
    }
    if link.state == "connected" {
        return "";
    }
    return link.state;
}

impl cam_of(mesh: Mesh, peer: str) -> bool {
    link = mesh.links.get(peer);
    return link is not None and link.cam;
}

impl seen_of(mesh: Mesh, peer: str) -> any {
    link = mesh.links.get(peer);
    return link.seen if link is not None else None;
}

impl heard_of(mesh: Mesh, peer: str) -> any {
    link = mesh.links.get(peer);
    return link.heard if link is not None else None;
}

impl Stage(
    desk: Desk,
    mesh: Mesh,
    now: float,
    hang_up: Callable[[], Coroutine[any, any, None]],
    mic: Callable[[], None],
    cam: Callable[[], Coroutine[any, any, None]],
    show_line: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement | None {
    line = desk.lines.get(mesh.line);
    live = desk.calls.get(mesh.line);
    if mesh.line == "" or line is None {
        return None;
    }
    peers = [p for p in live.peers if p != desk.me] if live is not None else [];
    since = span_of(now - live.started) if live is not None else "";
    alone = "Waiting for someone to pick up…";
    if line.kind == "direct" {
        other = desk.person(desk.peer(line));
        if other.state != "in" {
            alone = f"{other.name} is {state_label(other.state).lower()}, so this did not ring. "
                f"They will find the missed call in their catch-up.";
        } elif not other.online {
            alone = f"{other.name} is off the line right now, and will see that you called.";
        }
    }
    return <section className="stage">
        <header>
            <i className="row-live" />
            <button className="link" onClick={lambda { show_line(mesh.line) }}>
                {("Call with " if line.kind == "direct" else "Call on #") + desk.title(line)}
            </button>
            <span>{since}</span>
            {<em>{mesh.problem}</em> if mesh.problem != "" else None}
        </header>
        <div className={"tiles tiles-" + str(min(len(peers) + 1, 6))}>
            <Tile
                stream={mesh.local}
                sound={None}
                who={desk.myself()}
                mine={True}
                video={mesh.cam}
            />
            {[
                <Tile
                    key={p}
                    stream={seen_of(mesh, p)}
                    sound={heard_of(mesh, p)}
                    who={desk.person(p)}
                    mine={False}
                    video={cam_of(mesh, p)}
                    state={link_state(mesh, p)}
                />
                for p in peers
            ]}
            {<p className="tiles-alone">{alone}</p> if not peers else None}
        </div>
        <footer>
            <button className={"btn" + ("" if mesh.mic else " btn-off")} onClick={mic}>
                {"Mute" if mesh.mic else "Unmute"}
            </button>
            <button className={"btn" + (" btn-on" if mesh.cam else "")} onClick={cam}>
                {"Stop camera" if mesh.cam else "Start camera"}
            </button>
            <button className="btn btn-danger" onClick={hang_up}>Leave call</button>
        </footer>
    </section>;
}
