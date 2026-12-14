"""The call, while the caller is in one: a tile for each peer, and the microphone, camera and way out."""

import from js { JsNull }

def:pub Tile(
    stream: any, sound: any, who: Person, mine: bool, video: bool, state: str = ""
) -> JsxElement;

def link_state(mesh: Mesh, peer: str) -> str;

def cam_of(mesh: Mesh, peer: str) -> bool;

def seen_of(mesh: Mesh, peer: str) -> any;

def heard_of(mesh: Mesh, peer: str) -> any;

def:pub Stage(
    desk: Desk,
    mesh: Mesh,
    now: float,
    hang_up: Callable[[], Coroutine[any, any, None]],
    mic: Callable[[], None],
    cam: Callable[[], Coroutine[any, any, None]],
    show_line: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement | None;
