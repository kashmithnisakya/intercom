"""The caller's own panel: who they are, stepping out with a time back and someone to cover, and coming back."""

import from "lucide-react" { Check, LogOut, Pencil }

def spans_for(state: str) -> list[int];

def go_words(state: str, until: float, now: float) -> str;

def:pub You(
    me: Person,
    people: list[Person],
    now: float,
    step_out: Callable[[str, str, int, float, str], Coroutine[any, any, None]],
    step_in: Callable[[], Coroutine[any, any, None]],
    rename: Callable[[str], Coroutine[any, any, None]],
    leave: Callable[[], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement;
