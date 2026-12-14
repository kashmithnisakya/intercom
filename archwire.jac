graph layers {
    model | rules | desk;

    """The server: the kept graph and the live hub, and the endpoints a page calls."""
    layer server { core.* | svc.*; }

    """The page: its entry, the one route, and the parts it is drawn with."""
    layer screen { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { core.* | svc.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app intercom { run api; serve site; }
}

graph import {
    edge Shared: model | rules --> server;
    edge Shown: model | rules | desk --> screen;
    edge Called: server --> screen;

    model ++> core.book { Entry, Line, Person }
    rules ++> core.book { direct_key, effective, hue_of }
    model ++> core.hub { Call, Signal }
    model ++> core.relay { Call, Entry, Person, Signal }
    rules ++> core.relay { reachable }
    core.book ++> core.relay {
        Member,
        Room,
        add_post,
        entry_of,
        member_of,
        members_of,
        person_of,
        seat,
    }
    core.hub ++> core.relay { LiveCall, call_view, online, push, push_all }

    model ++> svc.people { Digest, Hello, Missed, Person }
    rules ++> svc.people { effective, known_state, mentions }
    core.book ++> svc.people {
        Member,
        Room,
        current,
        enroll,
        entry_of,
        everyone,
        line_of,
        member_of,
        members_of,
        person_of,
        posts_between,
        rooms_of,
        seat,
    }
    core.hub ++> svc.people { call_view, live_calls, online }
    core.relay ++> svc.people { announce }

    model ++> svc.lines { Entry, Line, Signal }
    rules ++> svc.lines { line_slug }
    core.book ++> svc.lines {
        channels,
        current,
        direct_between,
        entry_of,
        line_of,
        member_of,
        open_channel,
        posts_between,
        room_for,
        room_of,
        seat,
        sit,
        unsit,
    }
    core.hub ++> svc.lines { push }
    core.relay ++> svc.lines { post_to, tell_line }

    model ++> svc.calls { Call, Signal }
    rules ++> svc.calls { reachable }
    core.book ++> svc.calls { current, members_of, room_for, room_of }
    core.hub ++> svc.calls { begin_call, call_in, call_view, push, quit_call }
    core.relay ++> svc.calls { end_of_call, post_to, tell_call }

    model ++> svc.feed { Signal }
    core.book ++> svc.feed { member_of, room_of }
    core.hub ++> svc.feed { calls_with, close_tap, lost_since, online, open_tap, quit_call }
    core.relay ++> svc.feed { announce, end_of_call, tell_call }

    model ++> desk { Call, Digest, Entry, Hello, Line, Person, Signal }
    rules ++> desk { mentions }
    model ++> pages.index { Call, Digest, Entry, Hello, Line, Person, Signal }
    desk ++> pages.index { Desk }
    svc.people ++> pages.index { hello, rename, step_in, step_out }
    svc.lines ++> pages.index {
        browse,
        history,
        join_line,
        leave_line,
        line_view,
        mark_read,
        open_direct,
        open_line,
        say,
        typing,
    }
    svc.calls ++> pages.index { call_decline, call_leave, call_start }
    svc.feed ++> pages.index { listen }
    ui.gate ++> pages.index { Gate }
    ui.rail ++> pages.index { Rail }
    ui.peg ++> pages.index { Pegs }
    ui.thread ++> pages.index { Thread }
    ui.board ++> pages.index { Board }
    ui.stage ++> pages.index { Stage }
    ui.extras ++> pages.index { Catchup, LineBook, Rings }
    ui.clock ++> pages.index { now_s }
    ui.chime ++> pages.index { blip, ring_while }
    ui.mesh ++> pages.index { Mesh, camera_off, camera_on, hear, set_mic, start, stop, sync }
    svc.calls ++> ui.mesh { call_signal }
    model ++> ui.bits { Person }
    rules ++> ui.bits { back_in, state_label }
    model ++> ui.rail { Person }
    desk ++> ui.rail { Desk }
    ui.bits ++> ui.rail { Face, Lamp, lamp_of, where_of }
    model ++> ui.thread { Entry, Line }
    rules ++> ui.thread { back_in, mentions, pieces, state_label }
    desk ++> ui.thread { Desk }
    ui.bits ++> ui.thread { Face, Tag }
    ui.clock ++> ui.thread { back_at, day_key, day_of, hhmm }
    model ++> ui.board { Person }
    rules ++> ui.board { back_in, state_label }
    desk ++> ui.board { Desk }
    ui.bits ++> ui.board { Face, Lamp, lamp_of }
    ui.clock ++> ui.board { back_at }
    model ++> ui.stage { Person }
    rules ++> ui.stage { state_label }
    desk ++> ui.stage { Desk }
    ui.bits ++> ui.stage { Face }
    ui.clock ++> ui.stage { span_of }
    ui.mesh ++> ui.stage { Mesh }
    model ++> ui.extras { Line }
    rules ++> ui.extras { line_slug, state_label }
    desk ++> ui.extras { Desk }
    ui.bits ++> ui.extras { Face }
    ui.clock ++> ui.extras { span_of }
    model ++> ui.peg { Person }
    rules ++> ui.peg { back_in, default_minutes, state_label }
    ui.clock ++> ui.peg { back_at, day_after, morning_of, now_s }
}
