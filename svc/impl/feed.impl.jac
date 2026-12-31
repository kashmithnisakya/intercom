impl listen -> Iterator[Signal] {
    who = caller();
    me = member_of(who);
    if me is None {
        yield Signal(kind="bye", sender=who);
        return;
    }
    if me.gone_at > 0.0 {
        yield Signal(kind="removed", sender=who);
        return;
    }
    was_on = online(who);
    tap = open_tap(who);
    try {
        if not was_on {
            announce(me);
        }
        yield Signal(kind="hello", sender=who);
        opened = time.time();
        while time.time() - opened < FEED_SECONDS {
            try {
                sig = tap.wire.get(timeout=QUIET_SECONDS);
                yield sig;
                if sig.kind == "removed" {
                    return;
                }
            } except queue.Empty {
                yield Signal(kind="ping");
            }
        }
        yield Signal(kind="bye", sender=who);
    } finally {
        close_tap(tap);
    }
}

impl sweep_gone {
    for who in lost_since(time.time() - GRACE_SECONDS) {
        m = member_of(who);
        if m is not None {
            announce(m);
        }
        part_calls(who);
    }
}
