"""Find anyone or any line from the keyboard: type a few letters, move with the arrows, open with Return."""

import from js { JsNull }
import from "lucide-react" { CornerDownLeft, Hash, Search }

def:pub Find(
    desk: Desk,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    show_line: Callable[[str], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement;
