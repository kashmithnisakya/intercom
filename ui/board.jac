"""The whereabouts board: who is back next on a track of the hours ahead, and everyone under where they are."""

import from "lucide-react" { ChevronLeft, MessageCircle, Phone, UserCheck }

glob AHEAD: float = 43200.0;

def crowd(desk: Desk, group: str) -> list[Person];

def until_words(who: Person, now: float) -> str;

def:pub Track(
    desk: Desk, now: float, show_person: Callable[[str], Coroutine[any, any, None]]
) -> JsxElement | None;

def:pub Board(
    desk: Desk,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
    go_home: Callable[[], None],
    children: any,
) -> JsxElement;

def:pub Card(
    desk: Desk,
    who: Person,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;
