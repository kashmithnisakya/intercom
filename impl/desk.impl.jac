impl Desk.absorb(h: Hello, now: float) {
    self.me = h.me.handle;
    self.people = {p.handle: p for p in h.people};
    self.people[h.me.handle] = h.me;
    self.lines = {l.id: l for l in h.lines};
    self.calls = {c.line: c for c in h.calls};
    self.rings = [r for r in self.rings if r.line in self.calls];
    self.ice = h.ice;
    self.invite = h.invite;
    self.skew = h.now - now;
    if h.digest is not None and h.digest.missed {
        self.digest = h.digest;
    }
}

impl Desk.person(handle: str) -> Person {
    found = self.people.get(handle);
    if found is not None {
        return found;
    }
    return Person(handle=handle, name=handle);
}

impl Desk.myself -> Person {
    return self.person(self.me);
}

impl Desk.peer(l: Line) -> str {
    for h in l.members {
        if h != self.me {
            return h;
        }
    }
    return self.me;
}

impl Desk.title(l: Line) -> str {
    if l.kind == "direct" {
        who = self.person(self.peer(l));
        return who.name if who.name != "" else who.handle;
    }
    return l.name;
}

impl Desk.unread(l: Line) -> int {
    return max(0, l.total - l.read) if l.joined else 0;
}

impl Desk.loud(l: Line) -> int {
    waiting = self.unread(l);
    return waiting if l.kind == "direct" else min(l.asked, waiting);
}

impl Desk.loud_all -> int {
    total = 0;
    for l in self.lines.values() {
        total += self.loud(l);
    }
    return total;
}

impl Desk.saw(l: Line, upto: int) {
    l.read = max(l.read, upto);
    if l.read >= l.total {
        l.asked = 0;
    }
}

impl Desk.ordered(kind: str) -> list[Line] {
    found = [l for l in self.lines.values() if l.kind == kind and l.joined];
    if kind == "direct" {
        found.sort(key=lambda (l: Line) -> float { -l.last_at });
    } else {
        found.sort(key=lambda (l: Line) -> str { l.name });
    }
    return found;
}

impl Desk.direct_with(handle: str) -> Line | None {
    for l in self.lines.values() {
        if l.kind == "direct" and self.peer(l) == handle {
            return l;
        }
    }
    return None;
}

impl Desk.keep(more: list[Entry], line: str) {
    had = self.said.get(line, []);
    seen = {e.seq for e in had};
    merged = had + [e for e in more if e.seq not in seen];
    merged.sort(key=lambda (e: Entry) -> int { e.seq });
    self.said[line] = merged;
}

impl Desk.whole(line: str) -> bool {
    had = self.said.get(line, []);
    return len(had) > 0 and had[0].seq <= 1;
}

impl Desk.earliest(line: str) -> int {
    had = self.said.get(line, []);
    return had[0].seq if had else 0;
}

impl Desk.typers(line: str, now: float) -> list[str] {
    return [
        h
        for (h, at) in self.typing.get(line, {}).items()
        if now - at < 4.0 and h != self.me
    ];
}

impl Desk.in_call -> str {
    for c in self.calls.values() {
        if self.me in c.peers {
            return c.line;
        }
    }
    return "";
}

impl Desk.take_post(sig: Signal, e: Entry) -> str {
    l = self.lines.get(e.line);
    if l is None {
        return "unknown";
    }
    if e.seq > l.total {
        l.total = e.seq;
    }
    if e.at > l.last_at {
        l.last_at = e.at;
    }
    if e.line in self.said {
        self.keep([e], e.line);
    }
    if e.line in self.typing and e.author in self.typing[e.line] {
        del self.typing[e.line][e.author];
    }
    if e.author == self.me {
        self.saw(l, e.seq);
        return "mine";
    }
    if l.kind != "direct" and mentions(e.text, self.me) {
        l.asked += 1;
    }
    if e.kind == "callend" and l.read >= e.seq - 1 {
        l.read = max(l.read, e.seq);
        return "quiet";
    }
    if sig.quiet {
        return "quiet";
    }
    if l.kind == "direct" or mentions(e.text, self.me) {
        return "direct";
    }
    return "post";
}

impl Desk.take_call(c: Call) -> str {
    if not c.live or self.me in c.peers {
        self.rings = [r for r in self.rings if r.line != c.line];
    }
    if not c.live {
        if c.line in self.calls {
            del self.calls[c.line];
        }
        return "call";
    }
    self.calls[c.line] = c;
    return "call";
}

impl Desk.take(sig: Signal, now: float) -> str {
    if sig.kind == "post" and sig.post is not None {
        return self.take_post(sig, sig.post);
    }
    if sig.kind == "edit" and sig.post is not None {
        changed = sig.post;
        had = self.said.get(sig.line, []);
        self.said[sig.line] = [changed if e.seq == changed.seq else e for e in had];
        return "edit";
    }
    if sig.kind == "person" and sig.person is not None {
        self.people[sig.person.handle] = sig.person;
        return "person";
    }
    if sig.kind == "join" or sig.kind == "leave" {
        l = self.lines.get(sig.line);
        if l is None {
            return "";
        }
        if sig.kind == "leave" and sig.sender == self.me {
            del self.lines[sig.line];
            return "left";
        }
        others = [h for h in l.members if h != sig.sender];
        l.members = others + [sig.sender] if sig.kind == "join" else others;
        return "members";
    }
    if sig.kind == "typing" {
        marks = self.typing.get(sig.line, {});
        marks[sig.sender] = now;
        self.typing[sig.line] = marks;
        return "typing";
    }
    if sig.kind == "call" and sig.call is not None {
        return self.take_call(sig.call);
    }
    if sig.kind == "ring" and sig.call is not None {
        if self.me not in sig.call.peers
            and not [r for r in self.rings if r.line == sig.line]
        {
            self.rings = self.rings + [sig.call];
        }
        return "ring";
    }
    if sig.kind == "declined" {
        return "declined";
    }
    if sig.kind == "removed" {
        return "removed";
    }
    if sig.kind == "rtc" {
        return "rtc";
    }
    return "";
}

impl Desk.lapse(now: float) -> bool {
    mine = False;
    for p in self.people.values() {
        if p.state != "in" and p.until > 0.0 and now >= p.until {
            if p.handle == self.me {
                mine = True;
            } else {
                p.state = "in";
                p.note = "";
                p.cover = "";
                p.until = 0.0;
            }
        }
    }
    return mine;
}

impl Desk.mend(line: str, fresh: list[Entry]) {
    had = self.said.get(line, []);
    if had and fresh and fresh[0].seq > had[-1].seq + 1 {
        self.said[line] = fresh;
        return;
    }
    self.keep(fresh, line);
}

impl Desk.clear {
    self.me = "";
    self.people = {};
    self.lines = {};
    self.said = {};
    self.calls = {};
    self.rings = [];
    self.typing = {};
    self.digest = None;
    self.ice = "[]";
    self.invite = "";
    self.skew = 0.0;
}

impl Desk.talked -> list[Person] {
    found: list[Person] = [];
    for l in self.ordered("direct") {
        who = self.person(self.peer(l));
        if l.last_at > 0.0 and who.handle != self.me {
            found.append(who);
        }
    }
    return found;
}

impl Desk.parted(l: Line) -> bool {
    return l.kind == "direct" and self.person(self.peer(l)).gone;
}

impl Desk.roster -> list[Person] {
    talked = self.talked();
    known = {p.handle for p in talked};
    rest = [
        p
        for p in self.people.values()
        if p.handle != self.me and p.handle not in known and not p.gone
    ];
    rest.sort(
        key=lambda (p: Person) -> str {
            ("0" if p.online and p.state == "in" else "1" if p.state != "in" else "2")
                + p.name.lower()
        },
    );
    return talked + rest;
}

impl Desk.find(words: str) -> list[Hit] {
    q = words.strip().lower().lstrip("#@");
    first: list[Hit] = [];
    others: list[Hit] = [];
    for p in self.roster() {
        name = p.name.lower();
        hit = Hit(kind="person", id=p.handle, title=p.name, detail="@" + p.handle);
        if name.startswith(q) or p.handle.startswith(q) {
            first.append(hit);
        } elif q in name or q in p.handle {
            others.append(hit);
        }
    }
    for l in self.ordered("channel") {
        hit = Hit(kind="line", id=l.id, title=l.name, detail=l.topic);
        if l.name.startswith(q) {
            first.append(hit);
        } elif q in l.name or q in l.topic.lower() {
            others.append(hit);
        }
    }
    if q != "" {
        others.sort(key=lambda (h: Hit) -> str { h.title.lower() });
    }
    return first + others;
}

impl Desk.due(now: float, within: float) -> list[Person] {
    out = [
        p
        for p in self.people.values()
        if p.state != "in" and p.until > now and p.until - now <= within
    ];
    out.sort(key=lambda (p: Person) -> float { p.until });
    return out;
}

impl a_desk -> Desk {
    d = Desk();
    d.absorb(
        Hello(
            me=Person(handle="amy", name="Amy"),
            people=[Person(handle="amy", name="Amy"), Person(handle="bob", name="Bob")],
            lines=[
                Line(id="L1", name="lobby", members=["amy", "bob"], total=3, read=1),
                Line(
                    id="D1",
                    name="",
                    kind="direct",
                    members=["amy", "bob"],
                    total=0,
                    read=0,
                ),
            ],
            now=1000.0,
        ),
        990.0,
    );
    return d;
}
