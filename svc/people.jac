"""Who is on the line: a caller's arrival, their name, and where they say they are."""

import hmac;
import os;
import time;
import from stdjac { RemoteRejected, caller }

glob ICE_DEFAULT: str = "[{\"urls\": [\"stun:stun.l.google.com:19302\"]}]";

def missed_in(me: Member, r: Room) -> Missed | None;

def come_back(me: Member, now: float) -> Digest;

def invite_code -> str;

def:pub asks_invite -> bool;

def:prot hello(invite: str = "") -> Hello;

def:prot rename(name: str) -> Person;

def:prot step_out(
    state: str, note: str = "", minutes: int = 0, until: float = 0.0, cover: str = ""
) -> Person;

def:prot step_in -> Digest;

def admin_only -> Member;

def:prot remove_person(handle: str) -> Person;

def:prot restore_person(handle: str) -> Person;
