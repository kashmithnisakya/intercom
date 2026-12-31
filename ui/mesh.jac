"""The call's wiring in a page: its microphone and camera, and one connection to each
other peer."""

import asyncio;
import from js { JsNull }
import from "@jac/runtime" { RemoteError }

obj Link {
    has peer: str,
        pc: any,
        caller: bool,
        heard: any = None,
        seen: any = None,
        voice: any = None,
        sight: any = None,
        early: list[any] = [],
        cam: bool = False,
        state: str = "new";
}

obj Mesh {
    has line: str = "",
        me: str = "",
        tag: str = "",
        ice: str = "[]",
        local: any = None,
        links: dict[str, Link] = {},
        mic: bool = True,
        cam: bool = False,
        problem: str = "",
        mic_id: str = "",
        cam_id: str = "",
        ready: bool = False,
        out: list[list[str]] = [],
        busy: bool = False,
        changed: Callable[[], None] | None = None;
}

def held(v: any) -> bool;

def tell(mesh: Mesh);

def note_to(mesh: Mesh, peer: str, note: dict[str, any]);

async def pump(mesh: Mesh);

def track_of(mesh: Mesh, kind: str) -> any;

async def ring_up(mesh: Mesh, link: Link, again: bool);

def link_to(mesh: Mesh, peer: str) -> Link;

def drop(mesh: Mesh, peer: str);

def claim(mesh: Mesh, peers: list[str]);

def sync(mesh: Mesh, peers: list[str]);

async def settle(link: Link);

async def answer(mesh: Mesh, link: Link, desc: any);

async def hear(mesh: Mesh, sender: str, payload: str);

def release(stream: any);

def stop(mesh: Mesh);

async def start(mesh: Mesh, line: str, me: str, ice: str, video: bool) -> str;

def source(id: str) -> any;

def has_mic(mesh: Mesh) -> bool;

async def use_mic(mesh: Mesh, id: str) -> str;

async def use_cam(mesh: Mesh, id: str) -> str;

def set_mic(mesh: Mesh, on: bool);

async def camera_on(mesh: Mesh) -> str;

def camera_off(mesh: Mesh);

def loud(mesh: Mesh, peer: str) -> float;
