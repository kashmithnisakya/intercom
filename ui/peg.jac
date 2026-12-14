"""Stepping out and back: the pegs a person moves their own tag to, when they are back, and who covers."""

def spans_for(state: str) -> list[int];

def:pub Pegs(
    me: Person,
    people: list[Person],
    now: float,
    step_out: Callable[[str, str, int, float, str], Coroutine[any, any, None]],
    step_in: Callable[[], Coroutine[any, any, None]],
) -> JsxElement;
