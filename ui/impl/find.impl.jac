impl Find(
    desk: Desk,
    now: float,
    show_person: Callable[[str], Coroutine[any, any, None]],
    show_line: Callable[[str], Coroutine[any, any, None]],
    done: Callable[[], None],
) -> JsxElement {
    has words: str = "",
        at: int = 0,
        list_box: Ref[any] = Ref(None);

    hits = desk.find(words)[:60];
    chosen = min(at, max(0, len(hits) - 1));

    async def open_hit(h: Hit) {
        done();
        if h.kind == "person" {
            await show_person(h.id);
        } else {
            await show_line(h.id);
        }
    }

    async def on_key(e: any) {
        if e.nativeEvent.isComposing or not hits {
            return;
        }
        if e.key == "ArrowDown" {
            e.preventDefault();
            at = (chosen + 1) % len(hits);
        } elif e.key == "ArrowUp" {
            e.preventDefault();
            at = (chosen + len(hits) - 1) % len(hits);
        } elif e.key == "Enter" {
            e.preventDefault();
            await open_hit(hits[chosen]);
        }
    }

    can with [chosen, words] entry {
        box = list_box.current;
        if box is not None and box is not JsNull {
            row: any = box.querySelector(".is-on");
            if row is not None and row is not JsNull {
                row.scrollIntoView({"block": "nearest"});
            }
        }
    }

    return <div className="find">
        <label className="find-field">
            <Search size={19} aria-hidden="true" />
            <input
                value={words}
                placeholder="Find a person or a line"
                role="combobox"
                aria-label="Find a person or a line"
                aria-expanded="true"
                aria-controls="find-list"
                aria-activedescendant={f"find-{chosen}" if hits else None}
                autoComplete="off"
                spellCheck={False}
                onInput={lambda (e: any) {
                    words = e.target.value;
                    at = 0;
                }}
                onKeyDown={on_key}
            />
        </label>
        <ul id="find-list" ref={list_box} role="listbox" aria-label="Results">
            {[
                <li
                    key={h.kind + h.id}
                    id={f"find-{n}"}
                    role="option"
                    aria-selected={n == chosen}
                    className={"hit" + (" is-on" if n == chosen else "") + (" tone-" + lamp_of(desk.person(h.id)) if h.kind == "person" else "")}
                    onMouseMove={lambda {
                        if at != n {
                            at = n;
                        }
                    }}
                    onClick={lambda { open_hit(h) }}
                >
                    {<Face who={desk.person(h.id)} size={30} badge={True} />
                        if h.kind == "person"
                        else <span className="hash">
                            <Hash size={16} aria-hidden="true" />
                        </span>}
                    <b>{h.title}</b>
                    <small>
                        {where_of(desk.person(h.id), now)
                            if h.kind == "person"
                            else h.detail}
                    </small>
                    <CornerDownLeft size={14} aria-hidden="true" />
                </li>
                for (n, h) in enumerate(hits)
            ]}
        </ul>
        {<p className="find-none">No one and no line by that name.</p>
            if not hits
            else None}
    </div>;
}
