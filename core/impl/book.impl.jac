impl member_of(who: str) -> Member | None {
    found = [root.shared --> [?:Member, handle == who]];
    return found[0] if found else None;
}

impl lobby -> Room {
    found = [root.shared --> [?:Room, key == "lobby"]];
    if found {
        return found[0];
    }
    return root.shared ++> Room(
        name="lobby",
        kind="channel",
        topic="Where everyone lands first.",
        key="lobby",
        made_at=time.time(),
    );
}

impl is_admin(handle: str) -> bool {
    return named_in(os.environ.get("INTERCOM_ADMINS", ""), handle);
}

impl enroll(who: str) -> Member {
    with making {
        known = member_of(who);
        if known is not None {
            if known.hue != hue_of(who) {
                known.hue = hue_of(who);
            }
            return known;
        }
        now = time.time();
        fresh = root.shared ++> Member(
            handle=who, name=who, hue=hue_of(who), joined=now, since=now
        );
        sit(fresh, lobby());
        return fresh;
    }
}

impl current -> Member {
    who = caller();
    known = member_of(who) if who != "" else None;
    if known is None {
        raise RemoteRejected(
            detail="Say hello first: this caller is not on the line yet."
        );
    }
    if known.gone_at > 0.0 {
        raise RemoteRejected(detail=REMOVED);
    }
    return known;
}

impl everyone -> list[Member] {
    return [root.shared --> [?:Member]];
}

impl channels -> list[Room] {
    return [root.shared --> [?:Room]];
}

impl channel_named(slug: str) -> Room | None {
    found = [root.shared --> [?:Room, key == slug]];
    return found[0] if found else None;
}

impl open_channel(slug: str, topic: str, maker: str) -> Room {
    with making {
        known = channel_named(slug);
        if known is not None {
            return known;
        }
        return root.shared ++> Room(
            name=slug,
            kind="channel",
            topic=topic,
            key=slug,
            made_by=maker,
            made_at=time.time(),
        );
    }
}

impl room_of(id: str) -> Room | None {
    found = jobj(id);
    if isinstance(found, Room) {
        return found;
    }
    return None;
}

impl room_for(me: Member, id: str) -> Room {
    found = room_of(id);
    if found is None {
        raise RemoteRejected(detail="There is no such line.");
    }
    if seat(me, found) is None {
        raise RemoteRejected(detail="Join the line first.");
    }
    return found;
}

impl rooms_of(m: Member) -> list[Room] {
    return [m ->:Sits:->];
}

impl members_of(r: Room) -> list[Member] {
    return [r <-:Sits:<-];
}

impl parted(r: Room) -> bool {
    return r.kind == "direct"
        and len([m for m in members_of(r) if m.gone_at > 0.0]) > 0;
}

impl seat(m: Member, r: Room) -> Sits | None {
    found = [edge m ->:Sits:-> r];
    return found[0] if found else None;
}

impl sit(m: Member, r: Room) -> Sits {
    had = seat(m, r);
    if had is not None {
        return had;
    }
    m +>:Sits(since=time.time(), read=r.total):+> r;
    return [edge m ->:Sits:-> r][0];
}

impl unsit(m: Member, r: Room) {
    m del ->:Sits:-> r;
}

impl direct_between(a: Member, b: Member) -> Room {
    want = direct_key(a.handle, b.handle);
    with making {
        found = [a ->:Sits:->][?key == want];
        if found {
            return found[0];
        }
        now = time.time();
        made = Room(name="", kind="direct", key=want, made_by=a.handle, made_at=now);
        a +>:Sits(since=now):+> made;
        if b.handle != a.handle {
            b +>:Sits(since=now):+> made;
        }
        return made;
    }
}

impl add_post(r: Room, author: str, text: str, kind: str = "text") -> Post {
    with making {
        now = time.time();
        r.total += 1;
        r.last_at = now;
        at_index = (r.total - 1) // CHAPTER;
        found = [r ->:Has:->][?index == at_index];
        chapter = found[0] if found else r +>:Has:+> Chapter(index=at_index);
        chapter.count += 1;
        return chapter +>:Holds:+> Post(
            seq=r.total, author=author, text=text, at=now, kind=kind
        );
    }
}

impl posts_between(r: Room, low: int, high: int) -> list[Post] {
    first = max(1, low);
    last = min(high, r.total);
    out: list[Post] = [];
    if last < first {
        return out;
    }
    wanted = list(range((first - 1) // CHAPTER, (last - 1) // CHAPTER + 1));
    for chapter in [r ->:Has:->][?index in wanted] {
        for p in [chapter ->:Holds:->] {
            if p.seq >= first and p.seq <= last {
                out.append(p);
            }
        }
    }
    out.sort(key=lambda (p: Post) -> int { p.seq });
    return out;
}

impl post_at(r: Room, seq: int) -> Post | None {
    found = posts_between(r, seq, seq);
    return found[0] if found else None;
}

impl asked_of(r: Room, handle: str, read: int) -> int {
    if r.kind == "direct" or r.total <= read {
        return 0;
    }
    fresh = posts_between(r, max(read + 1, r.total - 299), r.total);
    return len([p for p in fresh if p.author != handle and mentions(p.text, handle)]);
}

impl entry_of(p: Post, line: str) -> Entry {
    return Entry(
        seq=p.seq,
        line=line,
        author=p.author,
        text=p.text,
        at=p.at,
        kind=p.kind,
        edited=p.edited,
    );
}

impl person_of(m: Member, online: bool, now: float) -> Person {
    state = effective(m.state, m.until, now);
    away = state != "in";
    return Person(
        handle=m.handle,
        name=m.name,
        hue=m.hue,
        state=state,
        note=m.note if away else "",
        since=m.since,
        until=m.until if away else 0.0,
        cover=m.cover if away else "",
        online=online and m.gone_at <= 0.0,
        admin=is_admin(m.handle) and m.gone_at <= 0.0,
        gone=m.gone_at > 0.0,
    );
}

impl line_of(r: Room, me: Member) -> Line {
    mine = seat(me, r);
    return Line(
        id=jid(r),
        name=r.name,
        kind=r.kind,
        topic=r.topic,
        members=[m.handle for m in members_of(r)],
        total=r.total,
        read=mine.read if mine is not None else 0,
        last_at=r.last_at,
        asked=asked_of(r, me.handle, mine.read) if mine is not None else 0,
        joined=mine is not None,
    );
}
