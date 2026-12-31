"""What turns up over the page: a ringing call, the catch-up, the book of lines, details
and short notices."""

import from "lucide-react" {
    Hash,
    LogOut,
    MessageCircle,
    Phone,
    PhoneMissed,
    PhoneOff,
    UserCheck,
    UserMinus,
    Video,
    X,
}

def:pub Rings(
    desk: Desk,
    answer: Callable[[str, bool], Coroutine[any, any, None]],
    decline: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement | None;

def:pub Catchup(
    desk: Desk,
    show_line: Callable[[str], Coroutine[any, any, None]],
    dismiss: Callable[[], None],
) -> JsxElement | None;

def:pub LineBook(
    found: list[Line],
    join: Callable[[str], Coroutine[any, any, None]],
    open_new: Callable[[str, str], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement;

def:pub About(
    desk: Desk,
    line: Line,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    call: Callable[[str, bool], Coroutine[any, any, None]],
    quit_line: Callable[[str], Coroutine[any, any, None]],
    remove: Callable[[str], Coroutine[any, any, None]],
    restore: Callable[[str], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement;

def:pub Toast(
    said: str,
    act: str,
    do_it: Callable[[], Coroutine[any, any, None]],
    clear: Callable[[], None],
) -> JsxElement | None;

def:pub Ask(
    desk: Desk,
    line: Line,
    now: float,
    video: bool,
    call: Callable[[str, bool], Coroutine[any, any, None]],
    write_to: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;

async def gear_of(kind: str) -> list[list[str]];

def:pub Gear(
    mic_id: str,
    cam_id: str,
    pick_mic: Callable[[str], Coroutine[any, any, None]],
    pick_cam: Callable[[str], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement;

def:pub Steps(
    lobby: Line | None,
    invite: str,
    show_line: Callable[[str], Coroutine[any, any, None]],
    set_status: Callable[[], None],
    dismiss: Callable[[], None],
) -> JsxElement;

def:pub Offer(
    accept: Callable[[], Coroutine[any, any, None]], dismiss: Callable[[], None]
) -> JsxElement;

def:pub Ghost(
    title: str,
    rejoin: Callable[[], Coroutine[any, any, None]],
    drop_it: Callable[[], Coroutine[any, any, None]],
) -> JsxElement;
