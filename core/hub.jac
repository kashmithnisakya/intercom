"""What is live and never kept: who is listening, the signals on their way, and the
calls in progress."""

import queue;
import threading;
import time;

obj Tap {
    has id: int,
        handle: str,
        wire: queue.Queue[Signal];
}

obj LiveCall {
    has line: str,
        video: bool,
        started: float,
        starter: str,
        peers: list[str] = [];
}

glob taps: dict[str, list[Tap]] = {},
     gone: dict[str, float] = {},
     live: dict[str, LiveCall] = {},
     barred: list[str] = [],
     next_tap: int = 0,
     guard: threading.Lock = threading.Lock();

def open_tap(handle: str) -> Tap;

def close_tap(tap: Tap) -> bool;

def bar(handle: str);

def unbar(handle: str);

def online(handle: str) -> bool;

def push(handle: str, sig: Signal);

def push_all(sig: Signal);

def call_in(line: str) -> LiveCall | None;

def live_calls -> list[LiveCall];

def begin_call(line: str, video: bool, starter: str) -> tuple[LiveCall, bool];

def quit_call(line: str, handle: str) -> LiveCall | None;

def lost_since(cutoff: float) -> list[str];

def calls_with(handle: str) -> list[str];

def call_view(c: LiveCall) -> Call;
