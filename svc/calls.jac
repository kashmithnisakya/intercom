"""Calls on a line: starting or joining one, leaving it, and passing peers' connection notes between them."""

import time;

def:prot call_start(id: str, video: bool = False) -> Call;

def:prot call_leave(id: str) -> bool;

def:prot call_decline(id: str) -> bool;

def:prot call_signal(id: str, target: str, payload: str) -> bool;
