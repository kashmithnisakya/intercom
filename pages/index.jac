"""The one page: the line itself, for whoever is signed in, and the way in for whoever
is not."""

import asyncio;
import from "@jac/runtime" { RemoteError, RemoteRejected, sign_out, signed_in }
import from js { JsNull }

glob desk: Desk = Desk(),
     mesh: Mesh = Mesh(),
     opening: dict[str, bool] = {};

def depth -> int;

def address(to: str) -> str;

glob IDLE: float = 60.0,
     STIRS: list[str] = [
         "focus",
         "pointerdown",
         "pointermove",
         "wheel",
         "touchstart",
         "visibilitychange",
     ];

def:pub page -> JsxPage;
