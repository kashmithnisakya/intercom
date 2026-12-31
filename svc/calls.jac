"""Calls on a line: starting or joining one, leaving it, and passing peers' connection
notes between them."""

import time;
import from stdjac { RemoteRejected }

def:prot call_start(id: str, video: bool = False) -> Call;

def ring_out(r: Room, c: LiveCall, caller_handle: str) -> int;

def:prot call_ring(id: str) -> int;

def:prot call_leave(id: str) -> bool;

def:prot call_decline(id: str) -> bool;

def:prot call_signal(id: str, target: str, payload: str) -> bool;
