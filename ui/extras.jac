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
    done: Callable[[], None],
) -> JsxElement;

def:pub Toast(said: str, clear: Callable[[], None]) -> JsxElement | None;

def:pub Ghost(
    title: str,
    rejoin: Callable[[], Coroutine[any, any, None]],
    drop_it: Callable[[], Coroutine[any, any, None]],
) -> JsxElement;
