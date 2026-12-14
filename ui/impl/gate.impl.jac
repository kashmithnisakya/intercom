impl Gate(enter: Callable[[], Coroutine[any, any, None]], said: str = "") -> JsxElement {
    return <section className="gate">
        <div className="gate-card">
            <span className="brand-mark brand-mark-big"><i /><i /><i /></span>
            <h1>Intercom</h1>
            <p
                className="gate-lead"
            >One line for the whole team: messages, calls, and a board that says where everyone is.</p>
            <ul className="gate-points">
                <li>
                    <i className="lamp lamp-lunch" />
                    <span><b
                        >Step out, honestly.</b> Lunch, heads down, on leave: each with when you are back.</span>
                </li>
                <li>
                    <i className="lamp lamp-focus" />
                    <span><b
                        >Nothing rings while you are out.</b> It waits in a catch-up for your return.</span>
                </li>
                <li>
                    <i className="lamp lamp-in" />
                    <span><b
                        >Talk when it matters.</b> One-to-one and group calls, right on the line.</span>
                </li>
            </ul>
            <button className="btn btn-strong btn-big" onClick={enter}>Pick up the line</button>
            {<p className="gate-said">{said}</p> if said != "" else None}
        </div>
    </section>;
}
