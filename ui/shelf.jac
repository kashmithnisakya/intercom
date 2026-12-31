"""What this browser remembers by itself: half-written messages, the theme, the volume,
and which hints were put away."""

import from js { JsNull }

glob drafts: dict[str, str] = {};

def recall(key: str) -> str;

def store_up(key: str, value: str);

def forget(key: str);

def draft_of(line: str) -> str;

def keep_draft(me: str, line: str, text: str);

def load_drafts(me: str);

def drop_drafts(me: str);

def use_theme(theme: str);
