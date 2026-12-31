"""How the page calls for attention: a ring, a soft note, and a desktop notice while the
person is elsewhere."""

import from js { JsNull }

obj Chime {
    has ctx: any = None,
        ringing: bool = False,
        volume: float = 1.0;
}

glob chime: Chime = Chime();

def tone(freq: float, at: float, length: float, loud: float);

def blip;

def ring_while(still: Callable[[], bool]);

def set_volume(level: str);

def notice_state -> str;

async def ask_notice -> str;

def notice(title: str, words: str, tag: str, then: Callable[[], None]);
