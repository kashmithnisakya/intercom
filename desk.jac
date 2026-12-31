"""What a page knows of the line: its people, lines, what was said, calls and rings,
folded in signal by signal."""

obj Hit {
    has kind: str,
        id: str,
        title: str,
        detail: str = "";
}

obj Desk {
    has me: str = "",
        people: dict[str, Person] = {},
        lines: dict[str, Line] = {},
        said: dict[str, list[Entry]] = {},
        calls: dict[str, Call] = {},
        rings: list[Call] = [],
        typing: dict[str, dict[str, float]] = {},
        digest: Digest | None = None,
        ice: str = "[]",
        invite: str = "",
        skew: float = 0.0;

    def absorb(h: Hello, now: float);

    def person(handle: str) -> Person;

    def myself -> Person;

    def peer(l: Line) -> str;

    def title(l: Line) -> str;

    def unread(l: Line) -> int;

    def loud(l: Line) -> int;

    def loud_all -> int;

    def saw(l: Line, upto: int);

    def ordered(kind: str) -> list[Line];

    def direct_with(handle: str) -> Line | None;

    def keep(more: list[Entry], line: str);

    def whole(line: str) -> bool;

    def earliest(line: str) -> int;

    def typers(line: str, now: float) -> list[str];

    def in_call -> str;

    def take_post(sig: Signal, e: Entry) -> str;

    def take_call(c: Call) -> str;

    def take(sig: Signal, now: float) -> str;

    def lapse(now: float) -> bool;

    def mend(line: str, fresh: list[Entry]);

    def clear;

    def talked -> list[Person];

    def parted(l: Line) -> bool;

    def roster -> list[Person];

    def find(words: str) -> list[Hit];

    def due(now: float, within: float) -> list[Person];
}

def a_desk -> Desk;

test "a desk takes in the hello" {
    d = a_desk();
    assert d.me == "amy" and d.skew == 10.0;
    assert d.unread(d.lines["L1"]) == 2 and d.loud_all() == 0;
    assert d.title(d.lines["D1"]) == "Bob" and d.title(d.lines["L1"]) == "lobby";
    assert [l.id for l in d.ordered("channel")] == ["L1"];
    found = d.direct_with("bob");
    assert found is not None and found.id == "D1";
    assert d.person("nobody").name == "nobody";
}

test "posts count as unread, are kept in order, and say how loud they are" {
    d = a_desk();
    d.keep([Entry(seq=2, line="L1", author="bob", text="two", at=2.0)], "L1");
    said = d.take(
        Signal(
            kind="post",
            line="L1",
            post=Entry(seq=4, line="L1", author="bob", text="hi", at=5.0),
        ),
        0.0,
    );
    assert said == "post" and d.lines["L1"].total == 4 and d.unread(d.lines["L1"]) == 3;
    assert [e.seq for e in d.said["L1"]] == [2, 4];
    d.keep([Entry(seq=1, line="L1", author="amy", text="one", at=1.0)], "L1");
    assert [e.seq for e in d.said["L1"]] == [1, 2, 4]
        and d.whole("L1")
        and d.earliest("L1") == 1;
    loud = Signal(
        kind="post",
        line="L1",
        post=Entry(seq=5, line="L1", author="bob", text="@amy", at=6.0),
    );
    assert d.take(loud, 0.0) == "direct";
    assert d.loud(d.lines["L1"]) == 1 and d.unread(d.lines["L1"]) == 4;
    held = Signal(
        kind="post",
        line="D1",
        quiet=True,
        post=Entry(seq=1, line="D1", author="bob", text="x", at=7.0),
    );
    assert d.take(held, 0.0) == "quiet";
    assert d.loud(d.lines["D1"]) == 1 and d.loud_all() == 2;
    mine = Signal(
        kind="post",
        line="L1",
        post=Entry(seq=6, line="L1", author="amy", text="me", at=8.0),
    );
    assert d.take(mine, 0.0) == "mine" and d.unread(d.lines["L1"]) == 0;
    assert d.loud(d.lines["L1"]) == 0;
    d.saw(d.lines["D1"], 1);
    assert d.loud_all() == 0;
    lost = Signal(
        kind="post",
        line="ZZ",
        post=Entry(seq=1, line="ZZ", author="bob", text="?", at=9.0),
    );
    assert d.take(lost, 0.0) == "unknown";
}

test "a changed or deleted message takes the place of what was said" {
    d = a_desk();
    d.keep(
        [
            Entry(seq=1, line="L1", author="bob", text="tpyo", at=1.0),
            Entry(seq=2, line="L1", author="bob", text="oops", at=2.0),
        ],
        "L1",
    );
    fixed = Entry(seq=1, line="L1", author="bob", text="typo", at=1.0, edited=True);
    assert d.take(Signal(kind="edit", line="L1", post=fixed), 0.0) == "edit";
    taken = Entry(seq=2, line="L1", author="bob", text="", at=2.0, kind="gone");
    d.take(Signal(kind="edit", line="L1", post=taken), 0.0);
    assert [e.text for e in d.said["L1"]] == ["typo", ""];
    assert d.said["L1"][0].edited and d.said["L1"][1].kind == "gone";
    assert d.unread(d.lines["L1"]) == 2;
}

test "calls, rings and members follow their signals" {
    d = a_desk();
    ring = Call(line="D1", starter="bob", peers=["bob"]);
    assert d.take(Signal(kind="ring", line="D1", sender="bob", call=ring), 0.0)
        == "ring";
    assert len(d.rings) == 1 and d.in_call() == "";
    d.take(Signal(kind="call", line="D1", call=ring), 0.0);
    assert len(d.rings) == 1 and "D1" in d.calls;
    d.take(
        Signal(
            kind="call",
            line="D1",
            call=Call(line="D1", starter="bob", peers=["bob", "amy"]),
        ),
        0.0,
    );
    assert d.in_call() == "D1" and d.rings == [];
    d.take(
        Signal(kind="call", line="D1", call=Call(line="D1", peers=[], live=False)), 0.0
    );
    assert d.in_call() == "" and "D1" not in d.calls;
    over = Entry(
        seq=1, line="D1", author="bob", text="The call ended.", at=9.0, kind="callend"
    );
    assert d.take(Signal(kind="post", line="D1", post=over), 0.0) == "quiet";
    assert d.unread(d.lines["D1"]) == 0;
    d.take(Signal(kind="join", line="L1", sender="cy"), 0.0);
    assert d.lines["L1"].members == ["amy", "bob", "cy"];
    d.take(Signal(kind="leave", line="L1", sender="cy"), 0.0);
    assert d.lines["L1"].members == ["amy", "bob"];
    d.take(Signal(kind="typing", line="L1", sender="bob"), 100.0);
    assert d.typers("L1", 101.0) == ["bob"] and d.typers("L1", 105.0) == [];
    assert d.take(Signal(kind="leave", line="L1", sender="amy"), 0.0) == "left"
        and "L1" not in d.lines;
}

test "states run out on the page too, a gap in what was kept is mended, and a desk can "
    "be cleared" {
    d = a_desk();
    d.people["bob"].state = "lunch";
    d.people["bob"].until = 50.0;
    assert not d.lapse(40.0) and d.people["bob"].state == "lunch";
    assert not d.lapse(60.0)
        and d.people["bob"].state == "in"
        and d.people["bob"].until == 0.0;
    d.people["amy"].state = "focus";
    d.people["amy"].until = 50.0;
    assert d.lapse(60.0) and d.people["amy"].state == "focus";
    d.keep(
        [
            Entry(seq=1, line="L1", author="bob", text="one", at=1.0),
            Entry(seq=2, line="L1", author="bob", text="two", at=2.0),
        ],
        "L1",
    );
    d.mend(
        "L1",
        [
            Entry(seq=2, line="L1", author="bob", text="two", at=2.0),
            Entry(seq=3, line="L1", author="bob", text="three", at=3.0),
        ],
    );
    assert [e.seq for e in d.said["L1"]] == [1, 2, 3];
    d.mend(
        "L1",
        [
            Entry(seq=9, line="L1", author="bob", text="nine", at=9.0),
            Entry(seq=10, line="L1", author="bob", text="ten", at=10.0),
        ],
    );
    assert [e.seq for e in d.said["L1"]] == [9, 10];
    d.clear();
    assert d.me == "" and d.lines == {} and d.said == {} and d.digest is None;
}

test "people you talk to come first, then who is around, and the rest by name" {
    d = a_desk();
    d.people["cy"] = Person(handle="cy", name="Cy", online=True);
    d.people["al"] = Person(handle="al", name="Al");
    d.people["di"] = Person(
        handle="di", name="Di", online=True, state="lunch", until=500.0
    );
    assert [p.handle for p in d.roster()] == ["cy", "di", "al", "bob"];
    assert d.talked() == [];
    d.lines["D1"].last_at = 5.0;
    assert [p.handle for p in d.talked()] == ["bob"];
    assert [p.handle for p in d.roster()] == ["bob", "cy", "di", "al"];
}

test "finding looks at names and handles, and a name's start comes first" {
    d = a_desk();
    d.people["rob"] = Person(handle="rob", name="Rob Amy");
    assert [h.id for h in d.find("bo")] == ["bob"];
    assert [h.title for h in d.find("LOB")] == ["lobby"];
    assert [h.title for h in d.find("b")] == ["Bob", "lobby", "Rob Amy"];
    assert d.find("zzz") == [] and "amy" not in [h.id for h in d.find("amy")];
    assert len(d.find("")) == 3;
}

test "who is due back is said soonest first, and only those with a time" {
    d = a_desk();
    d.people["bob"].state = "leave";
    d.people["bob"].until = 900.0;
    d.people["cy"] = Person(handle="cy", name="Cy", state="lunch", until=200.0);
    d.people["di"] = Person(handle="di", name="Di", state="away");
    assert [p.handle for p in d.due(100.0, 10000.0)] == ["cy", "bob"];
    assert [p.handle for p in d.due(100.0, 300.0)] == ["cy"];
}

test "someone removed leaves the lists, but not a conversation they were in" {
    d = a_desk();
    d.lines["D1"].last_at = 5.0;
    away = Person(handle="bob", name="Bob", gone=True);
    assert not d.parted(d.lines["D1"]);
    assert d.take(Signal(kind="person", sender="bob", person=away), 0.0) == "person";
    assert d.parted(d.lines["D1"]) and not d.parted(d.lines["L1"]);
    assert [p.handle for p in d.talked()] == ["bob"];
    d.lines["D1"].last_at = 0.0;
    assert d.roster() == [] and d.find("bob") == [];
    assert d.person("bob").name == "Bob" and d.title(d.lines["D1"]) == "Bob";
    assert d.take(Signal(kind="removed", sender="amy"), 0.0) == "removed";
}
