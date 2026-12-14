"""The rail down the side: the way to the board, the caller's own pegs, their lines and the people to talk to."""

def by_presence(people: list[Person], me: str) -> list[Person];

def:pub Rail(
    desk: Desk,
    now: float,
    open_id: str,
    pane: str,
    show_line: Callable[[str], Coroutine[any, any, None]],
    show_person: Callable[[str], Coroutine[any, any, None]],
    show_board: Callable[[], None],
    browse_lines: Callable[[], Coroutine[any, any, None]],
    leave: Callable[[], Coroutine[any, any, None]],
    rename: Callable[[str], Coroutine[any, any, None]],
    children: any,
) -> JsxElement;

def:pub PersonRow(
    desk: Desk,
    who: Person,
    now: float,
    open_id: str,
    show_person: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;
