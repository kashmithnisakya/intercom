"""One line, open: who it is with and where they are, what was said, and the place to
say more."""

import from js { JsNull }
import from "lucide-react" {
    ArrowDown,
    BellOff,
    ChevronLeft,
    Hash,
    Phone,
    SendHorizontal,
    UserCheck,
    Users,
    Video,
}

glob drafts: dict[str, str] = {};

def word(desk: Desk, piece: str, n: int) -> any;

def names_of(desk: Desk, handles: list[str]) -> str;

def runs_on(a: Entry, b: Entry) -> bool;

def:pub Bubble(desk: Desk, text: str) -> JsxElement;

def:pub Said(
    desk: Desk,
    who: Person,
    text: str,
    at: float,
    first: bool,
    tags: str,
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
    go_home: Callable[[], None],
) -> JsxElement;
