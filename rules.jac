"""The rules of whereabouts: the states a person can be in, when one runs out, and how
each is said."""

glob STATES: list[str] = ["in", "focus", "lunch", "away", "leave"],
     REMOVED: str = "You were removed from this team. Ask an admin if that is a "
         "mistake.";

def known_state(state: str) -> bool;

def effective(state: str, until: float, now: float) -> str;

def reachable(state: str, until: float, now: float) -> bool;

def default_minutes(state: str) -> int;

def state_label(state: str) -> str;

def back_in(until: float, now: float) -> str;

def mentions(text: str, handle: str) -> bool;

def direct_key(a: str, b: str) -> str;

def hue_of(handle: str) -> int;

def line_slug(name: str) -> str;

def pieces(text: str) -> list[str];

def link_in(piece: str) -> str;

def inked(text: str) -> list[list[str]];

def blocks(text: str) -> list[list[str]];

def left_of(since: float, until: float, now: float) -> float;

def jumbo(text: str) -> bool;

def handle_from(name: str) -> str;

def named_in(names: str, handle: str) -> bool;

def handle_ok(handle: str) -> bool;

def initials(name: str) -> str;

test "a state runs out at its time" {
    assert effective("lunch", 100.0, 50.0) == "lunch";
    assert effective("lunch", 100.0, 100.0) == "in";
    assert effective("leave", 0.0, 9999.0) == "leave";
    assert effective("nonsense", 0.0, 1.0) == "in";
    assert reachable("in", 0.0, 1.0);
    assert not reachable("focus", 0.0, 1.0);
}

test "back_in says how long is left" {
    assert back_in(0.0, 10.0) == "";
    assert back_in(10.0, 20.0) == "due back now";
    assert back_in(70.0, 10.0) == "back any moment";
    assert back_in(1510.0, 10.0) == "back in 25 min";
    assert back_in(3600.0 * 5.0, 0.0) == "back in 5 h";
    assert back_in(86400.0 * 4.0, 0.0) == "back in 4 days";
}

test "mentions are whole handles" {
    assert mentions("ping @amy about it", "amy");
    assert mentions("@Amy, thoughts?", "amy");
    assert not mentions("ping @amyl about it", "amy");
    assert not mentions("mail amy@example.com", "bo");
    assert not mentions("nothing here", "amy");
}

test "pieces keeps words and the gaps between them" {
    assert pieces("hi  @amy\nsee http://x.y") == [
        "hi",
        "  ",
        "@amy",
        "\n",
        "see",
        " ",
        "http://x.y",
    ];
    assert pieces("") == [] and pieces(" a") == [" ", "a"];
}

test "a link leaves out the punctuation that ends its sentence" {
    assert link_in("https://example.com/notes.") == "https://example.com/notes";
    assert link_in("https://example.com/a?b=c") == "https://example.com/a?b=c";
    assert link_in("https://x.y/z),") == "https://x.y/z";
    assert link_in("https://x.y/a_(b)") == "https://x.y/a_(b)";
}

test "bold and code are found only where they are closed" {
    assert inked("a **b c** `d*` e") == [
        ["text", "a "],
        ["bold", "b c"],
        ["text", " "],
        ["code", "d*"],
        ["text", " e"],
    ];
    assert inked("2 ** 3 and `open") == [["text", "2 ** 3 and `open"]];
    assert inked("") == [];
}

test "code blocks and lists are taken apart from the words around them" {
    assert blocks("hi\n- a\n- b\nbye") == [
        ["text", "hi"],
        ["list", "a\nb"],
        ["text", "bye"],
    ];
    assert blocks("```\nx = 1\n- y\n```") == [["pre", "x = 1\n- y"]];
    assert blocks("see ```a``` ok") == [
        ["text", "see "],
        ["pre", "a"],
        ["text", " ok"],
    ];
    assert blocks("``` never closed") == [["text", "``` never closed"]];
    assert blocks("one\n\ntwo") == [["text", "one\n\ntwo"]];
}

test "keys, hues and slugs are stable" {
    assert direct_key("bo", "amy") == "amy|bo";
    assert direct_key("amy", "bo") == "amy|bo";
    assert hue_of("amy") == hue_of("amy");
    assert 0 <= hue_of("someone.else") < 360;
    assert len({hue_of(h) for h in ["maya", "ravi", "lena", "ines", "omar", "priya"]})
        == 6;
    assert line_slug("  Design Review!! ") == "design-review";
    assert line_slug("--ops__team--") == "ops-team";
}

test "what is left of a state runs from one to nothing" {
    assert left_of(0.0, 100.0, 25.0) == 0.75;
    assert left_of(0.0, 100.0, 200.0) == 0.0;
    assert left_of(50.0, 100.0, 10.0) == 1.0;
    assert left_of(0.0, 0.0, 10.0) == 0.0;
}

test "a message of a few emoji is shown large, and words are not" {
    assert jumbo("\U0001F389") and jumbo(" \U0001F44D\U0001F3FD ");
    assert not jumbo("ok") and not jumbo("\U0001F389 done") and not jumbo("");
    assert not jumbo(
        "\U0001F389\U0001F389\U0001F389\U0001F389\U0001F389\U0001F389\U0001F389"
    );
}

test "a handle is offered from a name, and checked" {
    assert handle_from("Maya Chen") == "maya.chen";
    assert handle_from("  Zoe  O'Neil ") == "zoe.oneil";
    assert handle_from("!!") == "";
    assert handle_ok("maya.chen") and not handle_ok("bo") and not handle_ok("Maya");
    assert not handle_ok("a b c");
}

test "initials are the first and last names'" {
    assert initials("Maya Chen") == "MC" and initials("ravi") == "R";
    assert initials("Ana de la Cruz") == "AC" and initials("") == "?";
}

test "an admin is named whole, whatever the case and the gaps" {
    assert named_in("maya.chen, Priya", "priya") and named_in("maya.chen", "maya.chen");
    assert not named_in("maya.chen", "maya") and not named_in("", "maya");
    assert not named_in(" , ", "");
}
