"""What is told to whom: a post to its line, a person's change to everyone, a call to
its line."""

import time;

def tell_line(r: Room, sig: Signal, but: str = "");

def post_to(r: Room, author: str, text: str, kind: str = "text") -> Entry;

def announce(m: Member) -> Person;

def tell_call(r: Room, c: LiveCall) -> Call;

def end_of_call(r: Room, c: LiveCall);

def part_calls(who: str);
