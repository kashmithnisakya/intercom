"""What opens over the page: a sheet in the middle, or a panel beside what opened it,
closed by Escape or a click away."""

import from js { JsNull }

def:pub Sheet(
    label: str, kind: str, close: Callable[[], None], above: any, children: any
) -> JsxElement;
