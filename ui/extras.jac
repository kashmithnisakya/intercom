"""What turns up over the page: a ringing call, the catch-up after stepping out, and the book of lines."""

def:pub Rings(
    desk: Desk,
    answer: Callable[[str, bool], Coroutine[any, any, None]],
    decline: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement | None;

def:pub Catchup(
    desk: Desk, show_line: Callable[[str], Coroutine[any, any, None]], dismiss: Callable[[], None]
) -> JsxElement | None;

def:pub LineBook(
    desk: Desk,
    found: list[Line],
    join: Callable[[str], Coroutine[any, any, None]],
    open_new: Callable[[str, str], Coroutine[any, any, None]],
    close: Callable[[], None],
) -> JsxElement;
