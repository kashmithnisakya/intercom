"""The lines people talk on: opening and joining them, what was said, and what each has
read."""

import from stdjac { RemoteRejected }

def own_post(me: Member, r: Room, seq: int) -> Post;

def:prot browse -> list[Line];

def:prot line_view(id: str) -> Line;

def:prot open_line(name: str, topic: str = "") -> Line;

def:prot join_line(id: str) -> Line;

def:prot leave_line(id: str) -> bool;

def talk_in(me: Member, id: str) -> Room;

def:prot open_direct(handle: str) -> Line;

def:prot history(id: str, before: int = 0, limit: int = 50) -> list[Entry];

def:prot say(id: str, text: str) -> Entry;

def:prot reword(id: str, seq: int, text: str) -> Entry;

def:prot unsay(id: str, seq: int) -> Entry;

def:prot mark_read(id: str, seq: int) -> int;

def:prot typing(id: str) -> bool;
