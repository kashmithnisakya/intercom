impl open_tap(handle: str) -> Tap {
    with guard {
        next_tap += 1;
        tap = Tap(id=next_tap, handle=handle, wire=queue.Queue());
        taps[handle] = taps.get(handle, []) + [tap];
        if handle in gone {
            del gone[handle];
        }
        if handle in barred {
            tap.wire.put(Signal(kind="removed", sender=handle));
        }
        return tap;
    }
}

impl close_tap(tap: Tap) -> bool {
    with guard {
        left = [t for t in taps.get(tap.handle, []) if t.id != tap.id];
        if left {
            taps[tap.handle] = left;
            return False;
        }
        if tap.handle in taps {
            del taps[tap.handle];
        }
        gone[tap.handle] = time.time();
        return True;
    }
}

impl bar(handle: str) {
    with guard {
        if handle not in barred {
            barred = barred + [handle];
        }
        for tap in taps.get(handle, []) {
            tap.wire.put(Signal(kind="removed", sender=handle));
        }
    }
}

impl unbar(handle: str) {
    with guard {
        barred = [h for h in barred if h != handle];
    }
}

impl online(handle: str) -> bool {
    return handle in taps;
}

impl push(handle: str, sig: Signal) {
    for tap in taps.get(handle, []) {
        tap.wire.put(sig);
    }
}

impl push_all(sig: Signal) {
    for handle in list(taps.keys()) {
        push(handle, sig);
    }
}

impl call_in(line: str) -> LiveCall | None {
    return live.get(line);
}

impl live_calls -> list[LiveCall] {
    return list(live.values());
}

impl begin_call(line: str, video: bool, starter: str) -> tuple[LiveCall, bool] {
    with guard {
        had = live.get(line);
        if had is not None {
            if starter not in had.peers {
                had.peers = had.peers + [starter];
            }
            return (had, False);
        }
        made = LiveCall(
            line=line,
            video=video,
            started=time.time(),
            starter=starter,
            peers=[starter],
        );
        live[line] = made;
        return (made, True);
    }
}

impl quit_call(line: str, handle: str) -> LiveCall | None {
    with guard {
        had = live.get(line);
        if had is None or handle not in had.peers {
            return None;
        }
        had.peers = [p for p in had.peers if p != handle];
        if not had.peers {
            del live[line];
        }
        return had;
    }
}

impl lost_since(cutoff: float) -> list[str] {
    with guard {
        out = [h for (h, at) in gone.items() if at <= cutoff];
        for h in out {
            del gone[h];
        }
        return out;
    }
}

impl calls_with(handle: str) -> list[str] {
    return [c.line for c in live.values() if handle in c.peers];
}

impl call_view(c: LiveCall) -> Call {
    return Call(
        line=c.line,
        video=c.video,
        started=c.started,
        starter=c.starter,
        peers=list(c.peers),
        live=len(c.peers) > 0,
    );
}
