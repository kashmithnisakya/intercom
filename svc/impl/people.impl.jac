impl missed_in(me: Member, r: Room) -> Missed | None {
    mine = seat(me, r);
    read = mine.read if mine is not None else r.total;
    if r.total <= read {
        return None;
    }
    fresh = posts_between(r, max(read + 1, r.total - 299), r.total);
    theirs = [p for p in fresh if p.author != me.handle and p.at >= me.since];
    if not theirs {
        return None;
    }
    words = [p for p in theirs if p.kind == "text"];
    voices: list[str] = [];
    for p in theirs {
        if p.author not in voices and len(voices) < 6 {
            voices.append(p.author);
        }
    }
    name = r.name;
    if r.kind == "direct" {
        others = [m.handle for m in members_of(r) if m.handle != me.handle];
        name = others[0] if others else me.handle;
    }
    return Missed(
        line=jid(r),
        name=name,
        kind=r.kind,
        unread=len(words),
        mentions=len([p for p in theirs if mentions(p.text, me.handle)]),
        calls=len([p for p in theirs if p.kind == "call"]),
        voices=voices,
        last=entry_of(words[-1] if words else theirs[-1], jid(r)),
    );
}

impl come_back(me: Member, now: float) -> Digest {
    out = Digest(state=me.state, since=me.since, until=now);
    for r in rooms_of(me) {
        found = missed_in(me, r);
        if found is not None {
            out.missed.append(found);
        }
    }
    me.state = "in";
    me.note = "";
    me.until = 0.0;
    me.cover = "";
    me.since = now;
    return out;
}

impl invite_code -> str {
    return os.environ.get("INTERCOM_INVITE", "").strip();
}

impl asks_invite -> bool {
    return invite_code() != "";
}

impl hello(invite: str = "") -> Hello {
    code = invite_code();
    known = member_of(caller());
    if known is not None and known.gone_at > 0.0 {
        raise RemoteRejected(detail=REMOVED);
    }
    if code != "" and known is None {
        if not hmac.compare_digest(invite.strip().encode(), code.encode()) {
            raise RemoteRejected(
                detail="That invite code is not right. Ask your team for theirs."
                    if invite.strip() != ""
                    else "You need an invite code to join this team.",
            );
        }
    }
    me = enroll(caller());
    now = time.time();
    digest: Digest | None = None;
    if me.state != "in" and me.until > 0.0 and now >= me.until {
        digest = come_back(me, now);
    }
    mine = rooms_of(me);
    ids = [jid(r) for r in mine];
    return Hello(
        me=person_of(me, True, now),
        people=[person_of(m, online(m.handle), now) for m in everyone()],
        lines=[line_of(r, me) for r in mine],
        calls=[call_view(c) for c in live_calls() if c.line in ids],
        digest=digest,
        ice=os.environ.get("INTERCOM_ICE", ICE_DEFAULT),
        invite=code,
        now=now,
    );
}

impl rename(name: str) -> Person {
    me = current();
    wanted = name.strip()[:40];
    if wanted == "" {
        raise RemoteRejected(detail="A name has at least one letter.");
    }
    me.name = wanted;
    return announce(me);
}

impl step_out(
    state: str, note: str = "", minutes: int = 0, until: float = 0.0, cover: str = ""
) -> Person {
    me = current();
    if state == "in" or not known_state(state) {
        raise RemoteRejected(detail="Step out as focus, lunch, away or leave.");
    }
    now = time.time();
    ends = 0.0;
    if minutes > 0 {
        ends = now + minutes * 60.0;
    } elif until > now {
        ends = until;
    }
    stand_in = "";
    if cover != "" and cover != me.handle {
        helper = member_of(cover);
        if helper is not None and helper.gone_at <= 0.0 {
            stand_in = cover;
        }
    }
    if effective(me.state, me.until, now) == "in" {
        me.since = now;
    }
    me.state = state;
    me.note = note.strip()[:140];
    me.until = ends;
    me.cover = stand_in;
    return announce(me);
}

impl step_in -> Digest {
    me = current();
    now = time.time();
    if me.state == "in" {
        return Digest(state="in", since=now, until=now);
    }
    out = come_back(me, now);
    announce(me);
    return out;
}

impl admin_only -> Member {
    me = current();
    if not is_admin(me.handle) {
        raise RemoteRejected(detail="Only an admin can do that.");
    }
    return me;
}

impl remove_person(handle: str) -> Person {
    me = admin_only();
    who = member_of(handle);
    if who is None {
        raise RemoteRejected(detail="No one here goes by that handle.");
    }
    if who.handle == me.handle {
        raise RemoteRejected(detail="You can’t remove yourself.");
    }
    if is_admin(who.handle) {
        raise RemoteRejected(
            detail="An admin can’t be removed. Take them out of INTERCOM_ADMINS first."
        );
    }
    if who.gone_at > 0.0 {
        return person_of(who, False, time.time());
    }
    who.gone_at = time.time();
    who.state = "in";
    who.note = "";
    who.until = 0.0;
    who.cover = "";
    part_calls(who.handle);
    left: list[str] = [];
    for r in rooms_of(who) {
        if r.kind == "channel" {
            id = jid(r);
            left.append(id);
            unsit(who, r);
            tell_line(r, Signal(kind="leave", line=id, sender=who.handle));
        }
    }
    who.sat_in = left;
    for m in everyone() {
        if m.cover == who.handle {
            m.cover = "";
            announce(m);
        }
    }
    bar(who.handle);
    return announce(who);
}

impl restore_person(handle: str) -> Person {
    admin_only();
    who = member_of(handle);
    if who is None {
        raise RemoteRejected(detail="No one here goes by that handle.");
    }
    if who.gone_at > 0.0 {
        who.gone_at = 0.0;
        for id in who.sat_in {
            r = room_of(id);
            if r is not None {
                sit(who, r);
                tell_line(r, Signal(kind="join", line=id, sender=who.handle));
            }
        }
        who.sat_in = [];
        unbar(who.handle);
    }
    return announce(who);
}
