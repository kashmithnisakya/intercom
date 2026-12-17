"""The sidebar: the caller and where they are, the way to find anything, the board, their lines and people."""

import from "lucide-react" { ChevronsUpDown, Hash, MapPin, Plus, Search }

glob SHOWN: int = 14;

def keys_for_find -> str;

def:pub Rail(
    desk: Desk,
    now: float,
    at: str,
    linked: bool,
    show_line: Callable[[str], Coroutine[any, any, None]],
    show_person: Callable[[str], Coroutine[any, any, None]],
    show_board: Callable[[], None],
    open_over: Callable[[str], None],
    browse_lines: Callable[[], Coroutine[any, any, None]],
) -> JsxElement;

def:pub PersonRow(
    desk: Desk,
    who: Person,
    now: float,
    at: str,
    show_person: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;
