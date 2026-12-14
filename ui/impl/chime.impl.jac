impl tone(freq: float, at: float, length: float, loud: float) {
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
        gain.gain.exponentialRampToValueAtTime(loud, begins + 0.02);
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
