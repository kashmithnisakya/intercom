impl invite_here -> str {
    asked: any = new(URLSearchParams, window.location.search);
    code: any = asked.get("invite");
    return "" if code is None or code is JsNull else str(code);
}

impl Gate(
    enter: Callable[[str, str], Coroutine[any, any, None]],
    said: str = "",
    invited: bool = False,
) -> JsxElement {
    has making: bool = invite_here() != "",
        code: str = invite_here(),
        email: str = "",
        mails: bool = False,
        closed: bool = False,
        recovers: bool = False,
        told_so: str = "",
        made: bool = False,
        name: str = "",
        handle: str = "",
        chosen: bool = False,
        password: str = "",
        shown: bool = False,
        busy: bool = False,
        tried: bool = False,
        problem: str = "";

    wanted = handle if chosen or not making else handle_from(name);
    newcomer = made and invited;
    bad_name = (making or newcomer) and name.strip() == "";
    bad_handle = not handle_ok(wanted) if making else wanted.strip() == "";
    bad_password = len(password) < 8 if making else password == "";

    bad_email = making and mails and "@" not in email;
    bad_code = (making or made) and invited and code.strip() == "";

    async def start_over {
        await sign_out();
        made = False;
        making = False;
        tried = False;
    }

    async can with entry {
        made = await signed_in();
        try {
            asks: any = await sign_in_asks();
            if asks is None or asks is JsNull {
                return;
            }
            closed = not [a for a in asks.actions if a.name == "register"];
            mails = len([
                f
                for f in asks.fields
                if f.name == "email" and not f.optional
            ])
                > 0;
            recovers = asks.forgot != "";
            if closed {
                making = False;
            }
        } except RemoteError as err {
            problem = told(err);
        }
    }

    async def recover {
        problem = "";
        told_so = "";
        if wanted.strip() == "" {
            problem = "Enter your username first.";
            return;
        }
        try {
            await forgot_password(wanted.strip());
            told_so = "If that account has an email address, a link to set a new "
                "password is on its way.";
        } except RemoteError as err {
            problem = told(err);
        }
    }

    def turn(to: bool) {
        making = to;
        told_so = "";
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
        if made {
            return "Enter the invite code your team gave you."
                if bad_code
                else "Tell your team what to call you."
                    if newcomer and bad_name
                    else said;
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
        if bad_email {
            return "Enter your email address, so you can get back in if you forget "
                "your password.";
        }
        if bad_code {
            return "Enter the invite code your team gave you.";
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
        if busy or bad_code or (newcomer and bad_name) {
            return;
        }
        if not made and (bad_name or bad_handle or bad_password or bad_email) {
            return;
        }
        busy = True;
        try {
            asks: any = await sign_in_asks();
            if asks is not None and not made {
                want = "register" if making else "login";
                ways: list[any] = [a for a in asks.actions if a.name == want];
                given: dict[str, str] = {
                    "username": wanted.strip(),
                    "password": password,
                };
                if making and mails {
                    given["email"] = email.strip();
                }
                await sign_in_with(ways[0], given);
                made = True;
            }
            await enter(name.strip() if making or newcomer else "", code.strip());
            made = await signed_in();
        } except RemoteError as err {
            problem = told(err);
            if "too many attempts" in problem.lower() {
                problem = "Too many sign-ups from this network. Try again in 15 "
                    "minutes."
                    if making
                    else "Too many tries. Try again in 15 minutes.";
            }
        }
        busy = False;
    }

    shown_hint = hint();
    return <main className="gate">
        <div className="gate-art" aria-hidden="true"><Mark size={320} /></div>
        <div className="gate-in">
            <h1>
                {"Join your team"
                    if made
                    else "Create your account" if making else "Sign in to Intercom"}
            </h1>
            <p className="gate-lead">Messages, calls and whereabouts for your team.</p>
            <form onSubmit={go} noValidate>
                <div className="fields">
                    {<label>
                        <span>Invite code</span>
                        <input
                            value={code}
                            name="invite"
                            autoComplete="off"
                            aria-invalid={tried and bad_code}
                            onInput={lambda (e: any) { code = e.target.value; }}
                        />
                    </label>
                        if invited and (making or made)
                        else None}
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
                        if making or newcomer
                        else None}
                    {<>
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
                            {<small
                                className="fields-said"
                            >You can’t change this later.</small>
                                if making
                                else None}
                        </label>
                        {<label>
                            <span>Email</span>
                            <input
                                value={email}
                                name="email"
                                type="email"
                                autoComplete="email"
                                aria-invalid={tried and bad_email}
                                onInput={lambda (e: any) { email = e.target.value; }}
                            />
                        </label>
                            if making and mails
                            else None}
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
                    </>
                        if not made
                        else None}
                </div>
                <p
                    className={"gate-said" + (" fields-bad" if shown_hint != "" else "")}
                    role="alert"
                >{shown_hint}</p>
                <button className="btn btn-main btn-wide" type="submit" disabled={busy}>
                    {(
                        "One moment…"
                            if made
                            else "Creating your account…" if making else "Signing in…"
                    )
                        if busy
                        else "Continue"
                            if made
                            else "Create account" if making else "Sign in"}
                </button>
            </form>
            {<p className="fields-said" role="status">{told_so}</p>
                if told_so != ""
                else None}
            {<p className="gate-turn">
                <button type="button" className="text-btn" onClick={recover}>
                    Forgot your password?
                </button>
            </p>
                if recovers and not making and not made
                else None}
            {<p className="gate-turn">
                <button type="button" className="text-btn" onClick={start_over}>
                    Use another account
                </button>
            </p>
                if made and not busy
                else None}
            {<p className="gate-turn">
                {"Already have an account?" if making else "New here?"}
                <button
                    type="button"
                    className="text-btn"
                    onClick={lambda { turn(not making); }}
                >{"Sign in" if making else "Create an account"}</button>
            </p>
                if not closed and not made
                else None}
        </div>
    </main>;
}
