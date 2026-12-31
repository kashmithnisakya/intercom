"""The call, while the caller is in one: its full stage, the small bar it shrinks to,
and everyone's sound."""

import from js { JsNull }
import from "lucide-react" {
    Maximize2,
    MessageSquare,
    Mic,
    MicOff,
    Minimize2,
    PhoneOff,
    Settings,
    Video,
    VideoOff,
}

def:pub Tile(
    stream: any,
    who: Person,
    mine: bool,
    video: bool,
    state: str = "",
    talking: bool = False,
    muted: bool = False,
    size: int = 96,
) -> JsxElement;

def:pub Voice(sound: any) -> JsxElement;

def:pub Speakers(mesh: Mesh) -> JsxElement;

def link_state(mesh: Mesh, peer: str) -> str;

def cam_of(mesh: Mesh, peer: str) -> bool;

def seen_of(mesh: Mesh, peer: str) -> any;

def alone_words(desk: Desk, line: Line) -> str;

def:pub Stage(
    desk: Desk,
    mesh: Mesh,
    line: Line,
    hang_up: Callable[[], Coroutine[any, any, None]],
    mic: Callable[[], None],
    cam: Callable[[], Coroutine[any, any, None]],
    shrink: Callable[[], Coroutine[any, any, None]],
    ring_all: Callable[[], Coroutine[any, any, None]],
    gear: Callable[[], None],
    retry: Callable[[], Coroutine[any, any, None]],
) -> JsxElement;

def:pub CallBar(
    desk: Desk,
    mesh: Mesh,
    line: Line,
    hang_up: Callable[[], Coroutine[any, any, None]],
    mic: Callable[[], None],
    grow: Callable[[], None],
) -> JsxElement;
