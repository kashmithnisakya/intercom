"""The whereabouts board: one list of everyone, with a bar for each person who is out
that ends when they are back."""

import from "lucide-react" { ChevronLeft, MessageSquare, Phone }

glob AHEAD: float = 43200.0;

def crowd(desk: Desk, group: str) -> list[Person];

def reach_of(desk: Desk, now: float) -> float;

def:pub Axis(now: float, span: float) -> JsxElement;

def:pub Back(who: Person, now: float, span: float) -> JsxElement;

def:pub Board(
    desk: Desk,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
    go_home: Callable[[], None],
    set_status: Callable[[], None],
    restore: Callable[[str], Coroutine[any, any, None]],
    children: any,
) -> JsxElement;

def:pub Row(
    desk: Desk,
    who: Person,
    now: float,
    span: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
    restore: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;
