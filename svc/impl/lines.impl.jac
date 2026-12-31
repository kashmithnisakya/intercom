impl browse -> list[Line] {
    me = current();
    return [line_of(r, me) for r in channels()];
}

impl line_view(id: str) -> Line {
    me = current();
    return line_of(room_for(me, id), me);
}

impl open_line(name: str, topic: str = "") -> Line {
    me = current();
    slug = line_slug(name);
    if slug == "" {
        raise RemoteRejected(detail="A line's name has letters or digits.");
    }
    r = open_channel(slug, topic.strip()[:120], me.handle);
    if seat(me, r) is None {
        sit(me, r);
        tell_line(r, Signal(kind="join", line=jid(r), sender=me.handle), me.handle);
    }
    return line_of(r, me);
}

impl join_line(id: str) -> Line {
    me = current();
    r = room_of(id);
    if r is None or r.kind != "channel" {
        raise RemoteRejected(detail="There is no such line to join.");
    }
    if seat(me, r) is None {
        sit(me, r);
        tell_line(r, Signal(kind="join", line=id, sender=me.handle), me.handle);
    }
    return line_of(r, me);
}

impl leave_line(id: str) -> bool {
    me = current();
    r = room_for(me, id);
    if r.kind != "channel" or r.key == "lobby" {
        raise RemoteRejected(detail="This line is not one to leave.");
    }
    unsit(me, r);
    tell_line(r, Signal(kind="leave", line=id, sender=me.handle));
    push(me.handle, Signal(kind="leave", line=id, sender=me.handle));
    return True;
}

impl talk_in(me: Member, id: str) -> Room {
    r = room_for(me, id);
    if parted(r) {
        raise RemoteRejected(detail="They are no longer on the team.");
    }
    return r;
}

impl open_direct(handle: str) -> Line {
    me = current();
    other = member_of(handle);
    if other is None {
        raise RemoteRejected(detail="No one here goes by that handle.");
    }
    if other.gone_at > 0.0 {
        raise RemoteRejected(detail="They are no longer on the team.");
    }
    return line_of(direct_between(me, other), me);
}

impl history(id: str, before: int = 0, limit: int = 50) -> list[Entry] {
    me = current();
    r = room_for(me, id);
    span = max(1, min(limit, 200));
    high = r.total if before <= 0 else before - 1;
    return [entry_of(p, id) for p in posts_between(r, high - span + 1, high)];
}

impl say(id: str, text: str) -> Entry {
    me = current();
    r = talk_in(me, id);
    words = text.strip()[:4000];
    if words == "" {
        raise RemoteRejected(detail="Say something first.");
    }
    made = post_to(r, me.handle, words);
    mine = seat(me, r);
    if mine is not None {
        mine.read = made.seq;
    }
    return made;
}

impl own_post(me: Member, r: Room, seq: int) -> Post {
    found = post_at(r, seq);
    if found is None or found.kind != "text" or found.author != me.handle {
        raise RemoteRejected(detail="Only your own messages can be changed.");
    }
    return found;
}

impl reword(id: str, seq: int, text: str) -> Entry {
    me = current();
    r = room_for(me, id);
    words = text.strip()[:4000];
    if words == "" {
        raise RemoteRejected(detail="Say something, or delete the message.");
    }
    p = own_post(me, r, seq);
    if p.text != words {
        p.text = words;
        p.edited = True;
    }
    made = entry_of(p, id);
    tell_line(r, Signal(kind="edit", line=id, sender=me.handle, post=made));
    return made;
}

impl unsay(id: str, seq: int) -> Entry {
    me = current();
    r = room_for(me, id);
    p = own_post(me, r, seq);
    p.text = "";
    p.kind = "gone";
    made = entry_of(p, id);
    tell_line(r, Signal(kind="edit", line=id, sender=me.handle, post=made));
    return made;
}

impl mark_read(id: str, seq: int) -> int {
    me = current();
    r = room_for(me, id);
    mine = sit(me, r);
    upto = min(seq, r.total);
    if upto > mine.read {
        mine.read = upto;
    }
    return mine.read;
}

impl typing(id: str) -> bool {
    me = current();
    r = room_for(me, id);
    tell_line(r, Signal(kind="typing", line=id, sender=me.handle), me.handle);
    return True;
}
