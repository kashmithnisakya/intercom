impl Gate(
    enter: Callable[[str], Coroutine[any, any, None]], said: str = ""
) -> JsxElement {
    has making: bool = False,
        name: str = "",
        handle: str = "",
        chosen: bool = False,
        password: str = "",
        shown: bool = False,
        busy: bool = False,
        tried: bool = False,
        problem: str = "";

    wanted = handle if chosen or not making else handle_from(name);
    bad_name = making and name.strip() == "";
    bad_handle = not handle_ok(wanted) if making else wanted.strip() == "";
    bad_password = len(password) < 8 if making else password == "";

    def turn(to: bool) {
        making = to;
        problem = "";
        tried = False;
    }

    def hint -> str {
        if problem != "" {
            return problem;
        }
        if not tried {
            return said;
        }
        if bad_name {
            return "Tell your team what to call you.";
        }
        if bad_handle {
            return "A username is 3 or more small letters, digits, dots, dashes or "
                "underscores."
                if making
                else "Enter your username.";
        }
        if bad_password {
            return "Use 8 characters or more for your password."
                if making
                else "Enter your password.";
        }
        return said;
    }

    async def go(e: any) {
        e.preventDefault();
        tried = True;
        problem = "";
        if busy or bad_name or bad_handle or bad_password {
            return;
        }
        busy = True;
        try {
            asks: any = await sign_in_asks();
            if asks is not None {
                want = "register" if making else "login";
                ways: list[any] = [a for a in asks.actions if a.name == want];
                given: dict[str, str] = {
                    "username": wanted.strip(),
                    "password": password,
                };
                await sign_in_with(ways[0], given);
            }
            await enter(name.strip() if making else "");
        } except RemoteError as err {
            problem = told(err);
        }
        busy = False;
    }

    shown_hint = hint();
    return <main className="gate">
        <div className="gate-in">
            <Mark size={76} />
            <h1>Intercom</h1>
            <p className="gate-lead">Messages, calls and whereabouts for your team.</p>
            <div className={"segs gate-segs" + (" segs-second" if making else "")}>
                <button
                    type="button"
                    aria-pressed={not making}
                    className={"seg" + ("" if making else " is-on")}
                    onClick={lambda { turn(False); }}
                >Sign in</button>
                <button
                    type="button"
                    aria-pressed={making}
                    className={"seg" + (" is-on" if making else "")}
                    onClick={lambda { turn(True); }}
                >Create account</button>
            </div>
            <form onSubmit={go} noValidate>
                <div className="fields">
                    {<label>
                        <span>Name</span>
                        <input
                            value={name}
                            name="name"
                            autoComplete="name"
                            maxLength={40}
                            placeholder="Maya Chen"
                            aria-invalid={tried and bad_name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </label>
                        if making
                        else None}
                    <label>
                        <span>Username</span>
                        <input
                            value={wanted}
                            name="username"
                            autoComplete="username"
                            autoCapitalize="none"
                            autoCorrect="off"
                            spellCheck={False}
                            maxLength={32}
                            placeholder={"maya.chen" if making else ""}
                            aria-invalid={tried and bad_handle}
                            onInput={lambda (e: any) {
                                handle = e.target.value.toLowerCase();
                                chosen = making and handle != "";
                            }}
                        />
                    </label>
                    <label>
                        <span>Password</span>
                        <input
                            value={password}
                            name="password"
                            aria-label="Password"
                            type={"text" if shown else "password"}
                            autoComplete={"new-password" if making else "current-password"}
                            placeholder={"8 characters or more" if making else ""}
                            aria-invalid={tried and bad_password}
                            onInput={lambda (e: any) { password = e.target.value; }}
                        />
                        <button
                            type="button"
                            className="peek"
                            aria-label={"Hide password" if shown else "Show password"}
                            onClick={lambda { shown = not shown; }}
                        >
                            {<EyeOff size={17} aria-hidden="true" />
                                if shown
                                else <Eye size={17} aria-hidden="true" />}
                        </button>
                    </label>
                </div>
                <p
                    className={"gate-said" + (" fields-bad" if shown_hint != "" else "")}
                    role="alert"
                >{shown_hint}</p>
                <button className="btn btn-main btn-wide" type="submit" disabled={busy}>
                    {("Creating your account…" if making else "Signing in…")
                        if busy
                        else "Create account" if making else "Sign in"}
                </button>
            </form>
        </div>
    </main>;
}
