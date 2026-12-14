"""The whereabouts board: everyone's tag under where they are, who is back next, and who covers."""

def column_title(lamp: str) -> str;

def column_hint(lamp: str) -> str;

def:pub Board(
    desk: Desk,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;

def:pub Card(
    desk: Desk,
    who: Person,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    dial: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;
