impl listen -> Iterator[Signal] {
    who = caller();
    me = member_of(who);
    if me is None {
        yield Signal(kind="bye", sender=who);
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
                yield tap.wire.get(timeout=QUIET_SECONDS);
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
        for line in calls_with(who) {
            c = quit_call(line, who);
            r = room_of(line);
            if c is not None and r is not None {
                tell_call(r, c);
                if not c.peers {
                    end_of_call(r, c);
                }
            }
        }
    }
}
