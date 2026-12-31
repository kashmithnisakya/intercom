"""Small parts every view uses: the mark, a person's face and lamp, and the icon and
words for where they are."""

import from "@jac/runtime" { RemoteError, RemoteUnavailable }
import from "lucide-react" { Footprints, Headphones, Power, TreePalm, Utensils }

def told(e: RemoteError) -> str;

def lamp_of(who: Person) -> str;

def place_of(who: Person) -> str;

def where_of(who: Person, now: float) -> str;

def:pub Mark(size: int = 28) -> JsxElement;

def:pub Place(lamp: str, size: int = 16) -> JsxElement | None;

def:pub Face(
    who: Person, size: int = 32, badge: bool = False, left: float = -1.0
) -> JsxElement;
