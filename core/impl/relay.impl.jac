impl tell_line(r: Room, sig: Signal, but: str = "") {
    for m in members_of(r) {
        if m.handle != but {
            push(m.handle, sig);
        }
    }
}

impl post_to(r: Room, author: str, text: str, kind: str = "text") -> Entry {
    made = entry_of(add_post(r, author, text, kind), jid(r));
    now = time.time();
    writer = member_of(author);
    theirs = seat(writer, r) if writer is not None else None;
    if theirs is not None and theirs.read == made.seq - 1 {
        theirs.read = made.seq;
    }
    for m in members_of(r) {
        quiet = m.handle != author and not reachable(m.state, m.until, now);
        push(
            m.handle,
            Signal(kind="post", line=made.line, sender=author, quiet=quiet, post=made),
        );
    }
    return made;
}

impl announce(m: Member) -> Person {
    shown = person_of(m, online(m.handle), time.time());
    push_all(Signal(kind="person", sender=m.handle, person=shown));
    return shown;
}

impl tell_call(r: Room, c: LiveCall) -> Call {
    shown = call_view(c);
    tell_line(r, Signal(kind="call", line=shown.line, call=shown));
    return shown;
}

impl end_of_call(r: Room, c: LiveCall) {
    took = time.time() - c.started;
    length = "less than a minute"
        if took < 60.0
        else f"{int((took + 30.0) // 60.0)} min";
    made = post_to(r, c.starter, f"The call lasted {length}.", "callend");
    for m in members_of(r) {
        mine = seat(m, r);
        if mine is not None and mine.read == made.seq - 1 {
            mine.read = made.seq;
        }
    }
}

impl part_calls(who: str) {
    for line in calls_with(who) {
        c = quit_call(line, who);
        r = room_of(line);
        if c is not None and r is not None {
            tell_call(r, c);
            if not c.peers {
                end_of_call(r, c);
            }
        }
    }
}
