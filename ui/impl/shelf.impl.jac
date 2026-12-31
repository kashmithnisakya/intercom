impl recall(key: str) -> str {
    try {
        found: any = window.localStorage.getItem("intercom." + key);
        return "" if found is None or found is JsNull else str(found);
    } except Exception as err {
        console.debug("intercom: this browser keeps nothing", err);
    }
    return "";
}

impl store_up(key: str, value: str) {
    try {
        window.localStorage.setItem("intercom." + key, value);
    } except Exception as err {
        console.debug("intercom: this browser keeps nothing", err);
    }
}

impl forget(key: str) {
    try {
        window.localStorage.removeItem("intercom." + key);
    } except Exception as err {
        console.debug("intercom: this browser keeps nothing", err);
    }
}

impl draft_of(line: str) -> str {
    return drafts.get(line, "");
}

impl keep_draft(me: str, line: str, text: str) {
    if text == "" {
        drafts.pop(line, None);
    } else {
        drafts[line] = text;
    }
    rows = [[id, words] for (id, words) in drafts.items()];
    store_up("drafts." + me, JSON.stringify(rows));
}

impl load_drafts(me: str) {
    drafts.clear();
    kept = recall("drafts." + me);
    if kept == "" {
        return;
    }
    try {
        rows: any = JSON.parse(kept);
        count: int = rows.length;
        for i in range(count) {
            drafts[str(rows[i][0])] = str(rows[i][1]);
        }
    } except Exception as err {
        console.debug("intercom: the drafts could not be read", err);
    }
}

impl drop_drafts(me: str) {
    drafts.clear();
    forget("drafts." + me);
}

impl use_theme(theme: str) {
    if theme == "light" or theme == "dark" {
        document.documentElement.setAttribute("data-theme", theme);
    } else {
        document.documentElement.removeAttribute("data-theme");
    }
}
