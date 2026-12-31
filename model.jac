"""What crosses between the server and the page: people, lines, entries, calls, and the
signals that carry them."""

obj Person {
    has handle: str,
        name: str = "",
        hue: int = 0,
        state: str = "in",
        note: str = "",
        since: float = 0.0,
        until: float = 0.0,
        cover: str = "",
        online: bool = False,
        admin: bool = False,
        gone: bool = False;
}

obj Entry {
    has seq: int,
        line: str,
        author: str,
        text: str,
        at: float,
        kind: str = "text",
        edited: bool = False;
}

obj Line {
    has id: str,
        name: str,
        kind: str = "channel",
        topic: str = "",
        members: list[str] = [],
        total: int = 0,
        read: int = 0,
        last_at: float = 0.0,
        asked: int = 0,
        joined: bool = True;
}

obj Call {
    has line: str,
        video: bool = False,
        started: float = 0.0,
        starter: str = "",
        peers: list[str] = [],
        live: bool = True;
}

obj Signal {
    has kind: str,
        line: str = "",
        sender: str = "",
        quiet: bool = False,
        post: Entry | None = None,
        person: Person | None = None,
        view: Line | None = None,
        call: Call | None = None,
        payload: str = "";
}

obj Missed {
    has line: str,
        name: str,
        kind: str,
        unread: int = 0,
        mentions: int = 0,
        calls: int = 0,
        voices: list[str] = [],
        last: Entry | None = None;
}

obj Digest {
    has state: str,
        since: float,
        until: float,
        missed: list[Missed] = [];
}

obj Hello {
    has me: Person,
        people: list[Person] = [],
        lines: list[Line] = [],
        calls: list[Call] = [],
        digest: Digest | None = None,
        ice: str = "[]",
        invite: str = "",
        now: float = 0.0;
}
