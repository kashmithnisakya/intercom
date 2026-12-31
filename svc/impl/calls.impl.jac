impl ring_out(r: Room, c: LiveCall, caller_handle: str) -> int {
    shown = call_view(c);
    now = time.time();
    rung = 0;
    for m in members_of(r) {
        if m.handle not in c.peers
            and online(m.handle)
            and reachable(m.state, m.until, now)
        {
            push(
                m.handle,
                Signal(kind="ring", line=c.line, sender=caller_handle, call=shown),
            );
            rung += 1;
        }
    }
    return rung;
}

impl call_start(id: str, video: bool = False) -> Call {
    me = current();
    r = room_for(me, id);
    if parted(r) {
        raise RemoteRejected(detail="They are no longer on the team.");
    }
    (c, fresh) = begin_call(id, video, me.handle);
    if fresh {
        post_to(
            r,
            me.handle,
            "Started a video call." if video else "Started a call.",
            "call",
        );
        if r.kind == "direct" {
            ring_out(r, c, me.handle);
        }
    }
    return tell_call(r, c);
}

impl call_ring(id: str) -> int {
    me = current();
    r = room_for(me, id);
    c = call_in(id);
    if c is None or me.handle not in c.peers {
        raise RemoteRejected(detail="Join the call before you ring anyone.");
    }
    return ring_out(r, c, me.handle);
}

impl call_leave(id: str) -> bool {
    me = current();
    c = quit_call(id, me.handle);
    r = room_of(id);
    if c is None or r is None {
        return False;
    }
    tell_call(r, c);
    if not c.peers {
        end_of_call(r, c);
    }
    return True;
}

impl call_decline(id: str) -> bool {
    me = current();
    c = call_in(id);
    if c is None {
        return False;
    }
    for peer in c.peers {
        push(peer, Signal(kind="declined", line=id, sender=me.handle));
    }
    return True;
}

impl call_signal(id: str, target: str, payload: str) -> bool {
    me = current();
    c = call_in(id);
    if c is None
        or me.handle not in c.peers
        or target not in c.peers
        or len(payload) > 65536
    {
        return False;
    }
    push(target, Signal(kind="rtc", line=id, sender=me.handle, payload=payload));
    return True;
}
