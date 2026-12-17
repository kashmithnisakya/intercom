"""The one page: the line itself, for whoever is signed in, and the way in for whoever is not."""

import asyncio;
import from "@jac/runtime" { RemoteError, sign_out, signed_in }
import from js { JsNull }

glob desk: Desk = Desk(),
     mesh: Mesh = Mesh(),
     opening: dict[str, bool] = {};

def depth -> int;

def address(to: str) -> str;

def:pub page -> JsxPage;
