"""The one page: the line itself, for whoever is signed in, and the way in for whoever is not."""

import asyncio;
import from "@jac/runtime" { RemoteError, sign_in, sign_out, signed_in }

glob desk: Desk = Desk(),
     mesh: Mesh = Mesh();

def:pub page -> JsxPage;
