impl held(v: any) -> bool {
    return v is not None and v is not JsNull;
}

impl tell(mesh: Mesh) {
    changed = mesh.changed;
    if changed is not None {
        changed();
    }
}

impl note_to(mesh: Mesh, peer: str, note: dict[str, any]) {
    if mesh.line == "" {
        return;
    }
    mesh.out.append([mesh.line, peer, JSON.stringify(note)]);
    if not mesh.busy {
        asyncio.create_task(pump(mesh));
    }
}

impl pump(mesh: Mesh) {
    mesh.busy = True;
    try {
        while mesh.out {
            item = mesh.out[0];
            mesh.out = mesh.out[1:];
            try {
                await call_signal(item[0], item[1], item[2]);
            } except RemoteError as err {
                console.warn(
                    "intercom: a connection note was not passed on", err.detail
                );
            }
        }
    } finally {
        mesh.busy = False;
    }
}

impl track_of(mesh: Mesh, kind: str) -> any {
    if not held(mesh.local) {
        return JsNull;
    }
    tracks: any = mesh.local.getAudioTracks()
        if kind == "audio"
        else mesh.local.getVideoTracks();
    count: int = tracks.length;
    return tracks[0] if count > 0 else JsNull;
}

impl ring_up(mesh: Mesh, link: Link, again: bool) {
    pc: any = link.pc;
    try {
        if again {
            pc.restartIce();
        }
        await pc.setLocalDescription();
        note_to(mesh, link.peer, {"description": pc.localDescription, "cam": mesh.cam});
    } except Exception as err {
        console.warn("intercom: an offer failed", err);
    }
}

impl link_to(mesh: Mesh, peer: str) -> Link {
    had = mesh.links.get(peer);
    if had is not None {
        return had;
    }
    pc: any = new(RTCPeerConnection, {"iceServers": JSON.parse(mesh.ice)});
    link = Link(peer=peer, pc=pc, caller=mesh.me < peer);
    mesh.links[peer] = link;

    def on_candidate(e: any) {
        if held(e.candidate) {
            note_to(mesh, peer, {"candidate": e.candidate});
        }
    }

    def on_track(e: any) {
        if e.track.kind == "audio" {
            link.heard = new(MediaStream, [e.track]);
        } else {
            link.seen = new(MediaStream, [e.track]);
        }
        tell(mesh);
    }

    def on_state {
        link.state = pc.connectionState;
        if link.state == "failed" {
            if link.caller {
                asyncio.create_task(ring_up(mesh, link, True));
            } else {
                note_to(mesh, peer, {"again": True});
            }
        }
        tell(mesh);
    }

    pc.onicecandidate = on_candidate;
    pc.ontrack = on_track;
    pc.onconnectionstatechange = on_state;
    if link.caller {
        mic: any = track_of(mesh, "audio");
        cam: any = track_of(mesh, "video");
        voice: any = pc.addTransceiver(
            mic if held(mic) else "audio", {"direction": "sendrecv"}
        );
        sight: any = pc.addTransceiver(
            cam if held(cam) else "video", {"direction": "sendrecv"}
        );
        link.voice = voice.sender;
        link.sight = sight.sender;
        asyncio.create_task(ring_up(mesh, link, False));
    }
    return link;
}

impl drop(mesh: Mesh, peer: str) {
    link = mesh.links.get(peer);
    if link is not None {
        link.pc.close();
        del mesh.links[peer];
    }
}

impl claim(mesh: Mesh, peers: list[str]) {
    note_to(mesh, mesh.me, {"moved": mesh.tag});
    for p in peers {
        if p != mesh.me {
            note_to(mesh, p, {"fresh": True});
        }
    }
}

impl sync(mesh: Mesh, peers: list[str]) {
    for p in peers {
        if p != mesh.me {
            link_to(mesh, p);
        }
    }
    for p in list(mesh.links.keys()) {
        if p not in peers {
            drop(mesh, p);
        }
    }
    tell(mesh);
}

impl settle(link: Link) {
    waiting = link.early;
    link.early = [];
    for c in waiting {
        await link.pc.addIceCandidate(c);
    }
}

impl answer(mesh: Mesh, link: Link, desc: any) {
    pc: any = link.pc;
    await pc.setRemoteDescription(desc);
    parts: any = pc.getTransceivers();
    count: int = parts.length;
    for i in range(count) {
        part: any = parts[i];
        kind: str = part.receiver.track.kind;
        if kind == "audio" and not held(link.voice) {
            link.voice = part.sender;
            part.direction = "sendrecv";
            await part.sender.replaceTrack(track_of(mesh, "audio"));
        } elif kind == "video" and not held(link.sight) {
            link.sight = part.sender;
            part.direction = "sendrecv";
            await part.sender.replaceTrack(track_of(mesh, "video"));
        }
    }
    await settle(link);
    await pc.setLocalDescription();
    note_to(mesh, link.peer, {"description": pc.localDescription, "cam": mesh.cam});
}

impl hear(mesh: Mesh, sender: str, payload: str) {
    note: any = JSON.parse(payload);
    if sender == mesh.me {
        moved: any = getattr(note, "moved", None);
        if held(moved) and moved != mesh.tag {
            stop(mesh);
            tell(mesh);
        }
        return;
    }
    if held(getattr(note, "fresh", None)) {
        drop(mesh, sender);
        link_to(mesh, sender);
        tell(mesh);
        return;
    }
    link = link_to(mesh, sender);
    pc: any = link.pc;
    desc: any = getattr(note, "description", None);
    cand: any = getattr(note, "candidate", None);
    cam: any = getattr(note, "cam", None);
    again: any = getattr(note, "again", None);
    try {
        if cam is not None and cam is not JsNull {
            link.cam = True if cam else False;
            tell(mesh);
        }
        if held(desc) {
            if desc.type == "offer" {
                if link.caller {
                    console.warn(
                        "intercom: an offer came from the side that answers", sender
                    );
                    return;
                }
                await answer(mesh, link, desc);
            } else {
                await pc.setRemoteDescription(desc);
                await settle(link);
            }
        } elif held(cand) {
            if held(pc.remoteDescription) {
                await pc.addIceCandidate(cand);
            } else {
                link.early.append(cand);
            }
        } elif held(again) and link.caller {
            await ring_up(mesh, link, True);
        }
    } except Exception as err {
        console.warn("intercom: a connection note failed", err);
    }
}

impl release(stream: any) {
    if not held(stream) {
        return;
    }
    tracks: any = stream.getTracks();
    count: int = tracks.length;
    for i in range(count) {
        tracks[i].stop();
    }
}

impl stop(mesh: Mesh) {
    for p in list(mesh.links.keys()) {
        drop(mesh, p);
    }
    release(mesh.local);
    mesh.local = None;
    mesh.line = "";
    mesh.mic = True;
    mesh.cam = False;
    mesh.ready = False;
    mesh.out = [];
}

impl start(mesh: Mesh, line: str, me: str, ice: str, video: bool) -> str {
    stop(mesh);
    mesh.line = line;
    mesh.me = me;
    mesh.tag = str(Math.random());
    mesh.ice = ice;
    mesh.problem = "";
    try {
        both: any = await navigator.mediaDevices.getUserMedia({
            "audio": source(mesh.mic_id),
            "video": source(mesh.cam_id) if video else False,
        });
        if mesh.line != line {
            release(both);
            return "";
        }
        mesh.local = both;
        mesh.mic = True;
        mesh.cam = video;
        return "";
    } except Exception as err {
        console.debug("intercom: the first try at the microphone failed", err);
    }
    try {
        voice: any = await navigator.mediaDevices.getUserMedia({
            "audio": source(mesh.mic_id),
        });
        if mesh.line != line {
            release(voice);
            return "";
        }
        mesh.local = voice;
        mesh.mic = True;
        mesh.cam = False;
        mesh.problem = "The camera could not be opened, so this is voice only."
            if video
            else "";
    } except Exception as err {
        console.debug("intercom: no microphone", err);
        if mesh.line != line {
            return "";
        }
        mesh.local = None;
        mesh.mic = False;
        mesh.cam = False;
        mesh.problem = "You’re listening only. Allow the microphone in your browser, "
            "then try again.";
    }
    return mesh.problem;
}

impl source(id: str) -> any {
    return {"deviceId": id} if id != "" else True;
}

impl has_mic(mesh: Mesh) -> bool {
    return held(track_of(mesh, "audio"));
}

impl use_mic(mesh: Mesh, id: str) -> str {
    line = mesh.line;
    mesh.mic_id = id;
    if line == "" {
        return "";
    }
    try {
        got: any = await navigator.mediaDevices.getUserMedia({"audio": source(id)});
        if mesh.line != line {
            release(got);
            return "";
        }
        track: any = got.getAudioTracks()[0];
        if not held(mesh.local) {
            mesh.local = new(MediaStream);
        }
        old: any = track_of(mesh, "audio");
        on = mesh.mic or not held(old);
        if held(old) {
            old.stop();
            mesh.local.removeTrack(old);
        }
        track.enabled = on;
        mesh.local.addTrack(track);
        mesh.mic = on;
        mesh.problem = "";
        for link in mesh.links.values() {
            if held(link.voice) {
                await link.voice.replaceTrack(track);
            }
        }
    } except Exception as err {
        console.debug("intercom: no microphone", err);
        if not has_mic(mesh) {
            mesh.problem = "You’re listening only. Allow the microphone in your "
                "browser, then try again.";
        }
        tell(mesh);
        return "The microphone could not be opened.";
    }
    tell(mesh);
    return "";
}

impl use_cam(mesh: Mesh, id: str) -> str {
    mesh.cam_id = id;
    if not mesh.cam {
        return "";
    }
    camera_off(mesh);
    return await camera_on(mesh);
}

impl set_mic(mesh: Mesh, on: bool) {
    if held(mesh.local) {
        tracks: any = mesh.local.getAudioTracks();
        count: int = tracks.length;
        for i in range(count) {
            tracks[i].enabled = on;
        }
        mesh.mic = on and count > 0;
    }
    tell(mesh);
}

impl camera_on(mesh: Mesh) -> str {
    try {
        line = mesh.line;
        got: any = await navigator.mediaDevices.getUserMedia({
            "video": source(mesh.cam_id),
        });
        if mesh.line != line {
            release(got);
            return "";
        }
        track: any = got.getVideoTracks()[0];
        if not held(mesh.local) {
            mesh.local = new(MediaStream);
        }
        mesh.local.addTrack(track);
        mesh.cam = True;
        for link in mesh.links.values() {
            if held(link.sight) {
                link.sight.replaceTrack(track);
            }
            note_to(mesh, link.peer, {"cam": True});
        }
    } except Exception as err {
        console.debug("intercom: no camera", err);
        tell(mesh);
        return "The camera could not be opened.";
    }
    tell(mesh);
    return "";
}

impl camera_off(mesh: Mesh) {
    if held(mesh.local) {
        tracks: any = mesh.local.getVideoTracks();
        count: int = tracks.length;
        for i in range(count) {
            t: any = tracks[i];
            t.stop();
            mesh.local.removeTrack(t);
        }
    }
    mesh.cam = False;
    for link in mesh.links.values() {
        if held(link.sight) {
            link.sight.replaceTrack(JsNull);
        }
        note_to(mesh, link.peer, {"cam": False});
    }
    tell(mesh);
}

impl loud(mesh: Mesh, peer: str) -> float {
    link = mesh.links.get(peer);
    if link is None {
        return 0.0;
    }
    top = 0.0;
    parts: any = link.pc.getReceivers();
    count: int = parts.length;
    for i in range(count) {
        if parts[i].track.kind != "audio" {
            continue;
        }
        heard: any = parts[i].getSynchronizationSources();
        many: int = heard.length;
        for n in range(many) {
            level: any = heard[n].audioLevel;
            if level {
                top = max(top, float(level));
            }
        }
    }
    return top;
}
