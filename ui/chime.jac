"""The sounds the page makes: a ring while someone is calling, and a soft note for what is meant for you."""

obj Chime {
    has ctx: any = None,
        ringing: bool = False;
}

glob chime: Chime = Chime();

def tone(freq: float, at: float, length: float, loud: float);

def blip;

def ring_while(still: Callable[[], bool]);
