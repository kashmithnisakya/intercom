"""The rules of whereabouts: the states a person can be in, when one runs out, and how each is said."""

glob STATES: list[str] = ["in", "focus", "lunch", "away", "leave"];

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

test "keys, hues and slugs are stable" {
    assert direct_key("bo", "amy") == "amy|bo";
    assert direct_key("amy", "bo") == "amy|bo";
    assert hue_of("amy") == hue_of("amy");
    assert 0 <= hue_of("someone.else") < 360;
    assert line_slug("  Design Review!! ") == "design-review";
    assert line_slug("--ops__team--") == "ops-team";
}
