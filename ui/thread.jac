"""One line, open: who it is with and where they are, what was said, and the place to say more."""

import from js { JsNull }

def word(desk: Desk, piece: str, n: int) -> any;

def rows_of(
    desk: Desk,
    entries: list[Entry],
    line: Line,
    call: Callable[[str, bool], Coroutine[any, any, None]],
) -> list[any];

def names_of(desk: Desk, handles: list[str]) -> str;

def:pub Thread(
    desk: Desk,
    line: Line,
    now: float,
    send: Callable[[str], Coroutine[any, any, None]],
    earlier: Callable[[], Coroutine[any, any, None]],
    call: Callable[[str, bool], Coroutine[any, any, None]],
    show_person: Callable[[str], Coroutine[any, any, None]],
    quit_line: Callable[[str], Coroutine[any, any, None]],
    typing_now: Callable[[], None],
) -> JsxElement;
