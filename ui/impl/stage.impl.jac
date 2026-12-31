impl Tile(
    stream: any,
    who: Person,
    mine: bool,
    video: bool,
    state: str = "",
    talking: bool = False,
    muted: bool = False,
    size: int = 96,
) -> JsxElement {
    has screen: Ref[any] = Ref(None);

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

    return <figure
        className={"tile" + (" tile-video" if video else "") + (" tile-mine" if mine else "") + (" tile-loud" if talking else "")}
        style={{"--hue": str(who.hue)}}
    >
        <video ref={screen} autoPlay playsInline muted />
        {None if video else <Face who={who} size={size} />}
        <figcaption>
            {<MicOff size={13} aria-label="Muted" /> if muted else None}
            <b>{"You" if mine else who.name}</b>
            {<small>{state}</small> if state != "" else None}
        </figcaption>
    </figure>;
}

impl Voice(sound: any) -> JsxElement {
    has speaker: Ref[any] = Ref(None);

    can with [sound] entry {
        el = speaker.current;
        if el is not None
            and el is not JsNull
            and sound is not None
            and sound is not JsNull
        {
            if el.srcObject is not sound {
                el.srcObject = sound;
            }
        }
    }

    return <audio ref={speaker} autoPlay />;
}

impl Speakers(mesh: Mesh) -> JsxElement {
    return <div hidden>
        {[<Voice key={link.peer} sound={link.heard} /> for link in mesh.links.values()]}
    </div>;
}

impl link_state(mesh: Mesh, peer: str) -> str {
    link = mesh.links.get(peer);
    if link is None or link.state == "new" or link.state == "connecting" {
        return "Connecting…";
    }
    if link.state == "connected" {
        return "";
    }
    return "Reconnecting…";
}

impl cam_of(mesh: Mesh, peer: str) -> bool {
    link = mesh.links.get(peer);
    return link is not None and link.cam;
}

impl seen_of(mesh: Mesh, peer: str) -> any {
    link = mesh.links.get(peer);
    return link.seen if link is not None else None;
}

impl alone_words(desk: Desk, line: Line) -> str {
    if line.kind != "direct" {
        return "Waiting for others to join";
    }
    other = desk.person(desk.peer(line));
    if other.state != "in" {
        return f"{other.name.split(' ')[0]} is {state_label(other.state).lower()}, so "
            f"this didn’t ring. "
            "They’ll see the missed call when they’re back.";
    }
    if not other.online {
        return f"{other.name.split(' ')[0]} is offline. They’ll see that you called.";
    }
    return "Calling…";
}

impl Stage(
    desk: Desk,
    mesh: Mesh,
    line: Line,
    hang_up: Callable[[], Coroutine[any, any, None]],
    mic: Callable[[], None],
    cam: Callable[[], Coroutine[any, any, None]],
    shrink: Callable[[], Coroutine[any, any, None]],
) -> JsxElement {
    has at: float = now_s(),
        talking: str = "",
        beat: Ref[any] = Ref(None);

    live = desk.calls.get(line.id);
    peers = [p for p in live.peers if p != desk.me] if live is not None else [];
    direct = line.kind == "direct";
    duo = direct and len(peers) <= 1;

    def listen_in {
        at = now_s();
        now_loud = " ".join([
            p
            for p in list(mesh.links.keys())
            if loud(mesh, p) > 0.02
        ]);
        if now_loud != talking {
            talking = now_loud;
        }
    }

    can with entry {
        beat.current = setInterval(listen_in, 300);
    }

    can with exit {
        clearInterval(beat.current);
    }

    spoken = talking.split(" ");
    ringing = direct and not peers;
    other = desk.person(peers[0] if peers else desk.peer(line));
    reachable_now = other.state == "in" and other.online;
    return <section
        className={"stage" + (" stage-duo" if duo else " stage-group")}
        aria-label="Call"
    >
        <header className="stage-top">
            <button
                className="glassy"
                aria-label="Minimize call"
                title="Minimize"
                onClick={shrink}
            ><Minimize2 size={17} aria-hidden="true" /></button>
            <div>
                <h1>{desk.title(line) if direct else "#" + line.name}</h1>
                <p>
                    {timer(at + desk.skew - live.started)
                        if live is not None and peers
                        else ("Calling" if ringing and reachable_now else "Waiting")}
                </p>
            </div>
            <i />
        </header>
        {<div className="duo">
            {<Tile
                stream={seen_of(mesh, other.handle)}
                who={other}
                mine={False}
                video={cam_of(mesh, other.handle)}
                state={link_state(mesh, other.handle)}
                talking={other.handle in spoken}
                size={148}
            />
                if peers
                else <div
                    className={"calling" + (" calling-live" if reachable_now else "")}
                    style={{"--hue": str(other.hue)}}
                >
                    <Face who={other} size={148} />
                    <h2>{other.name}</h2>
                    <p>{alone_words(desk, line)}</p>
                </div>}
            <Tile
                stream={mesh.local}
                who={desk.myself()}
                mine={True}
                video={mesh.cam}
                muted={not mesh.mic}
                size={56}
            />
        </div>
            if duo
            else <div className={"tiles tiles-" + str(min(len(peers) + 1, 9))}>
                {[
                    <Tile
                        key={p}
                        stream={seen_of(mesh, p)}
                        who={desk.person(p)}
                        mine={False}
                        video={cam_of(mesh, p)}
                        state={link_state(mesh, p)}
                        talking={p in spoken}
                    />
                    for p in peers
                ]}
                <Tile
                    stream={mesh.local}
                    who={desk.myself()}
                    mine={True}
                    video={mesh.cam}
                    muted={not mesh.mic}
                />
                {<p className="tiles-alone">{alone_words(desk, line)}</p>
                    if not peers
                    else None}
            </div>}
        <footer className="stage-foot">
            {<p className="stage-said" role="status">{mesh.problem}</p>
                if mesh.problem != ""
                else None}
            <div className="dock">
                <button
                    className={"knob" + ("" if mesh.mic else " knob-off")}
                    aria-label={"Mute" if mesh.mic else "Unmute"}
                    title={"Mute" if mesh.mic else "Unmute"}
                    onClick={mic}
                >
                    {<Mic size={22} aria-hidden="true" />
                        if mesh.mic
                        else <MicOff size={22} aria-hidden="true" />}
                </button>
                <button
                    className={"knob" + ("" if mesh.cam else " knob-off")}
                    aria-label={"Turn camera off" if mesh.cam else "Turn camera on"}
                    title={"Turn camera off" if mesh.cam else "Turn camera on"}
                    onClick={cam}
                >
                    {<Video size={23} aria-hidden="true" />
                        if mesh.cam
                        else <VideoOff size={23} aria-hidden="true" />}
                </button>
                <button
                    className="knob"
                    aria-label="Open messages"
                    title="Messages"
                    onClick={shrink}
                ><MessageCircle size={22} aria-hidden="true" /></button>
                <button
                    className="knob knob-end"
                    aria-label="Leave call"
                    title="Leave call"
                    onClick={hang_up}
                ><PhoneOff size={23} aria-hidden="true" /></button>
            </div>
        </footer>
    </section>;
}

impl CallBar(
    desk: Desk,
    mesh: Mesh,
    line: Line,
    hang_up: Callable[[], Coroutine[any, any, None]],
    mic: Callable[[], None],
    grow: Callable[[], None],
) -> JsxElement {
    has at: float = now_s(),
        beat: Ref[any] = Ref(None);

    can with entry {
        beat.current = setInterval(lambda { at = now_s(); }, 1000);
    }

    can with exit {
        clearInterval(beat.current);
    }

    live = desk.calls.get(line.id);
    alone = live is None or len(live.peers) < 2;
    return <div className="callbar" role="region" aria-label="Call in progress">
        <button className="callbar-main" title="Return to call" onClick={grow}>
            <Maximize2 size={15} aria-hidden="true" />
            <span>
                <b>{desk.title(line) if line.kind == "direct" else "#" + line.name}</b>
                <small>
                    {("Calling…" if line.kind == "direct" else "Waiting for others")
                        if alone
                        else timer(at + desk.skew - live.started)}
                </small>
            </span>
        </button>
        <button
            className={"mini" + ("" if mesh.mic else " mini-off")}
            aria-label={"Mute" if mesh.mic else "Unmute"}
            title={"Mute" if mesh.mic else "Unmute"}
            onClick={mic}
        >
            {<Mic size={16} aria-hidden="true" />
                if mesh.mic
                else <MicOff size={16} aria-hidden="true" />}
        </button>
        <button
            className="mini mini-end"
            aria-label="Leave call"
            title="Leave call"
            onClick={hang_up}
        ><PhoneOff size={16} aria-hidden="true" /></button>
    </div>;
}
