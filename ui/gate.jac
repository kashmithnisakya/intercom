"""What someone sees before they are in: the name of the place, and a form to sign in or
make an account."""

import from js { JsNull }
import from "@jac/runtime" {
    RemoteError,
    forgot_password,
    sign_in_asks,
    sign_in_with,
    sign_out,
    signed_in,
}
import from "lucide-react" { Eye, EyeOff }

def invite_here -> str;

def:pub Gate(
    enter: Callable[[str, str], Coroutine[any, any, None]],
    said: str = "",
    invited: bool = False,
) -> JsxElement;
