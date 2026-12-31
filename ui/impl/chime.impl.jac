impl tone(freq: float, at: float, length: float, loud: float) {
    if chime.volume <= 0.0 {
        return;
    }
    try {
        if chime.ctx is None {
            chime.ctx = new(AudioContext);
        }
        ctx: any = chime.ctx;
        if ctx.state == "suspended" {
            ctx.resume();
        }
        osc: any = ctx.createOscillator();
        gain: any = ctx.createGain();
        osc.frequency.value = freq;
        begins: float = ctx.currentTime + at;
        gain.gain.setValueAtTime(0.0001, begins);
        gain.gain.exponentialRampToValueAtTime(loud * chime.volume, begins + 0.02);
        gain.gain.exponentialRampToValueAtTime(0.0001, begins + length);
        osc.connect(gain);
        gain.connect(ctx.destination);
        osc.start(begins);
        osc.stop(begins + length + 0.05);
    } except Exception as err {
        console.debug("intercom: no sound", err);
    }
}

impl blip {
    tone(880.0, 0.0, 0.18, 0.05);
    tone(1174.0, 0.12, 0.24, 0.04);
}

impl ring_while(still: Callable[[], bool]) {
    if chime.ringing {
        return;
    }
    chime.ringing = True;

    def again {
        if not still() {
            chime.ringing = False;
            return;
        }
        tone(660.0, 0.0, 0.35, 0.1);
        tone(830.0, 0.4, 0.35, 0.1);
        setTimeout(again, 2200);
    }

    again();
}

impl set_volume(level: str) {
    chime.volume = 0.0 if level == "off" else 0.4 if level == "low" else 1.0;
}

impl notice_state -> str {
    maker: any = Reflect.get(window, "Notification");
    if maker is None or maker is JsNull {
        return "none";
    }
    return str(Reflect.get(maker, "permission"));
}

impl ask_notice -> str {
    if notice_state() != "default" {
        return notice_state();
    }
    maker: any = Reflect.get(window, "Notification");
    try {
        await Reflect.apply(Reflect.get(maker, "requestPermission"), maker, []);
    } except Exception as err {
        console.debug("intercom: notices could not be asked for", err);
    }
    return notice_state();
}

impl notice(title: str, words: str, tag: str, then: Callable[[], None]) {
    if notice_state() != "granted" or (not document.hidden and document.hasFocus()) {
        return;
    }
    maker: any = Reflect.get(window, "Notification");
    try {
        shown: any = new(maker, title, {"body": words[:140], "tag": tag});

        def opened {
            window.focus();
            shown.close();
            then();
        }

        shown.onclick = opened;
    } except Exception as err {
        console.debug("intercom: a notice could not be shown", err);
    }
}
