"""One line, open: who it is with and where they are, what was said, and the place to
say more."""

import from js { JsNull }
import from "lucide-react" {
    ArrowDown,
    BellOff,
    Check,
    ChevronLeft,
    Copy,
    Hash,
    Pencil,
    Phone,
    SendHorizontal,
    Trash2,
    UserCheck,
    Users,
    Video,
}

def word(desk: Desk, piece: str, n: int) -> any;

def names_of(desk: Desk, handles: list[str]) -> str;

def runs_on(a: Entry, b: Entry) -> bool;

def:pub Bubble(desk: Desk, text: str) -> JsxElement;

def inline(desk: Desk, text: str, key: str) -> any;

def:pub Said(
    desk: Desk,
    e: Entry,
    first: bool,
    tags: str,
    reword: Callable[[str, int, str], Coroutine[any, any, bool]] | None,
    unsay: Callable[[str, int], Coroutine[any, any, bool]] | None,
    show_person: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;

def rows_of(
    desk: Desk,
    entries: list[Entry],
    line: Line,
    now: float,
    fresh: int,
    settled: int,
    call: Callable[[str, bool], Coroutine[any, any, None]],
    reword: Callable[[str, int, str], Coroutine[any, any, bool]],
    unsay: Callable[[str, int], Coroutine[any, any, bool]],
    show_person: Callable[[str], Coroutine[any, any, None]],
) -> list[any];

def:pub Opening(desk: Desk, line: Line, now: float) -> JsxElement;

def:pub Thread(
    desk: Desk,
    line: Line,
    now: float,
    fresh: int,
    loading: bool,
    oncall: bool,
    send: Callable[[str, str], Coroutine[any, any, bool]],
    earlier: Callable[[str], Coroutine[any, any, None]],
    call: Callable[[str, bool], Coroutine[any, any, None]],
    show_person: Callable[[str], Coroutine[any, any, None]],
    about: Callable[[], None],
    typing_now: Callable[[], None],
    reword: Callable[[str, int, str], Coroutine[any, any, bool]],
    unsay: Callable[[str, int], Coroutine[any, any, bool]],
    at_end: Callable[[bool], None],
    go_home: Callable[[], None],
) -> JsxElement;
