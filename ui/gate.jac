"""What someone sees before they are in: the name of the place, and a form to sign in or
make an account."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }
import from "lucide-react" { Eye, EyeOff }

def:pub Gate(
    enter: Callable[[str], Coroutine[any, any, None]], said: str = ""
) -> JsxElement;
