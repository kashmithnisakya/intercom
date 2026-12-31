"""The kept graph: members, the lines they sit in, and each line's posts in chapters."""

import os;
import threading;
import time;
import from stdjac { RemoteRejected, caller, jobj }

glob CHAPTER: int = 100,
     making: threading.Lock = threading.Lock();

node Member {
    has handle: str,
        name: str = "",
        hue: int = 0,
        joined: float = 0.0,
        state: str = "in",
        note: str = "",
        since: float = 0.0,
        until: float = 0.0,
        cover: str = "",
        gone_at: float = 0.0,
        sat_in: list[str] = [];
}

node Room {
    has name: str,
        kind: str = "channel",
        topic: str = "",
        key: str = "",
        made_by: str = "",
        made_at: float = 0.0,
        total: int = 0,
        last_at: float = 0.0;
}

node Chapter {
    has index: int,
        count: int = 0;
}

node Post {
    has seq: int,
        author: str,
        text: str,
        at: float,
        kind: str = "text",
        edited: bool = False;
}

edge Sits: Member --> Room {
    has since: float = 0.0,
        read: int = 0;
}

edge Has: Room --> Chapter {}

edge Holds: Chapter --> Post {}

def member_of(who: str) -> Member | None;

def lobby -> Room;

def is_admin(handle: str) -> bool;

def enroll(who: str) -> Member;

def current -> Member;

def everyone -> list[Member];

def channels -> list[Room];

def channel_named(slug: str) -> Room | None;

def open_channel(slug: str, topic: str, maker: str) -> Room;

def room_of(id: str) -> Room | None;

def room_for(me: Member, id: str) -> Room;

def rooms_of(m: Member) -> list[Room];

def members_of(r: Room) -> list[Member];

def parted(r: Room) -> bool;

def seat(m: Member, r: Room) -> Sits | None;

def sit(m: Member, r: Room) -> Sits;

def unsit(m: Member, r: Room);

def direct_between(a: Member, b: Member) -> Room;

def add_post(r: Room, author: str, text: str, kind: str = "text") -> Post;

def posts_between(r: Room, low: int, high: int) -> list[Post];

def post_at(r: Room, seq: int) -> Post | None;

def asked_of(r: Room, handle: str, read: int) -> int;

def entry_of(p: Post, line: str) -> Entry;

def person_of(m: Member, online: bool, now: float) -> Person;

def line_of(r: Room, me: Member) -> Line;
