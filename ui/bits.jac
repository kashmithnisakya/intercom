"""Small parts every view uses: a person's face, their lamp, and the words for where they are."""

def lamp_of(who: Person) -> str;

def where_of(who: Person, now: float) -> str;

def:pub Face(who: Person, size: int = 32) -> JsxElement;

def:pub Lamp(who: Person) -> JsxElement;

def:pub Tag(who: Person, now: float) -> JsxElement;
