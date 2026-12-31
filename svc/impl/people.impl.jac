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
    if code != "" and member_of(caller()) is None {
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
    if cover != "" and cover != me.handle and member_of(cover) is not None {
        stand_in = cover;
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
