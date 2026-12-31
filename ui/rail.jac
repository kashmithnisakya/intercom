"""The way around: a rail with messages, the board, search and the caller, and the list
of lines and people beside it."""

import from "lucide-react" { Hash, MapPin, MessageSquare, Plus, Search }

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
    show_talk: Callable[[], None],
    open_over: Callable[[str], None],
    browse_lines: Callable[[], Coroutine[any, any, None]],
    foot: any,
) -> JsxElement;

def:pub PersonRow(
    desk: Desk,
    who: Person,
    now: float,
    at: str,
    show_person: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;
