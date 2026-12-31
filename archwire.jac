graph layers {
    model | rules | desk;

    """The server: the kept graph and the live hub, and the endpoints a page calls."""
    layer server { core.* | svc.*; }

    """The page: its entry, the one route, and the parts it is drawn with."""
    layer screen {
        web | pages.index | ui.mesh;

        """What every view is drawn with: faces and icons, times, sounds and the
        sheet."""
        layer parts { ui.bits | ui.chime | ui.clock | ui.sheet | ui.shelf; }

        """What a person sees and works in: one module for each region of the page."""
        layer views {
            ui.board
                | ui.extras
                | ui.find
                | ui.gate
                | ui.peg
                | ui.rail
                | ui.stage
                | ui.thread;
        }
    }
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
    edge Based: model | rules --> parts;
    edge Filled: model | rules | desk --> views;
    edge Drawn: parts | ui.mesh --> views;
    edge Placed: parts | views --> pages.index;

    model ++> core.book { Entry, Line, Person }
    rules ++> core.book { REMOVED, direct_key, effective, hue_of, mentions, named_in }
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
        room_of,
        seat,
    }
    core.hub ++> core.relay {
        LiveCall,
        call_view,
        calls_with,
        online,
        push,
        push_all,
        quit_call,
    }

    model ++> svc.people { Digest, Hello, Missed, Person, Signal }
    rules ++> svc.people { REMOVED, effective, known_state, mentions }
    core.book ++> svc.people {
        Member,
        Room,
        current,
        enroll,
        entry_of,
        everyone,
        is_admin,
        line_of,
        member_of,
        members_of,
        person_of,
        posts_between,
        room_of,
        rooms_of,
        seat,
        sit,
        unsit,
    }
    core.hub ++> svc.people { bar, call_view, live_calls, online, unbar }
    core.relay ++> svc.people { announce, part_calls, tell_line }

    model ++> svc.lines { Entry, Line, Signal }
    rules ++> svc.lines { line_slug }
    core.book ++> svc.lines {
        Member,
        Post,
        Room,
        channels,
        current,
        direct_between,
        entry_of,
        line_of,
        member_of,
        open_channel,
        parted,
        post_at,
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
    core.book ++> svc.calls { Room, current, members_of, parted, room_for, room_of }
    core.hub ++> svc.calls {
        LiveCall,
        begin_call,
        call_in,
        call_view,
        online,
        push,
        quit_call,
    }
    core.relay ++> svc.calls { end_of_call, post_to, tell_call }

    model ++> svc.feed { Signal }
    core.book ++> svc.feed { member_of }
    core.hub ++> svc.feed { close_tap, lost_since, online, open_tap }
    core.relay ++> svc.feed { announce, part_calls }

    model ++> desk { Call, Digest, Entry, Hello, Line, Person, Signal }
    rules ++> desk { mentions }
    model ++> pages.index { Call, Digest, Entry, Hello, Line, Person, Signal }
    desk ++> pages.index { Desk }
    rules ++> pages.index { REMOVED }
    svc.people ++> pages.index {
        asks_invite,
        hello,
        remove_person,
        rename,
        restore_person,
        step_in,
        step_out,
    }
    svc.lines ++> pages.index {
        browse,
        history,
        join_line,
        leave_line,
        line_view,
        mark_read,
        open_direct,
        open_line,
        reword,
        say,
        typing,
        unsay,
    }
    svc.calls ++> pages.index { call_decline, call_leave, call_ring, call_start }
    svc.feed ++> pages.index { listen }
    rules ++> ui.gate { handle_from, handle_ok }
    ui.bits ++> ui.gate { Mark, told }
    ui.bits ++> pages.index { Mark, lamp_of, told }
    ui.gate ++> pages.index { Gate }
    ui.sheet ++> pages.index { Sheet }
    ui.rail ++> pages.index { Rail }
    ui.peg ++> pages.index { You }
    ui.find ++> pages.index { Find }
    ui.thread ++> pages.index { Thread }
    ui.board ++> pages.index { Board }
    ui.stage ++> pages.index { CallBar, Speakers, Stage }
    ui.extras ++> pages.index {
        About,
        Ask,
        Catchup,
        Gear,
        Ghost,
        LineBook,
        Offer,
        Rings,
        Steps,
        Toast,
    }
    ui.clock ++> pages.index { now_s }
    ui.chime ++> pages.index {
        ask_notice,
        blip,
        notice,
        notice_state,
        ring_while,
        set_volume,
    }
    ui.shelf ++> pages.index {
        drop_drafts,
        forget,
        load_drafts,
        recall,
        store_up,
        use_theme,
    }
    ui.shelf ++> ui.thread { draft_of, keep_draft }
    ui.shelf ++> ui.peg { recall, store_up, use_theme }
    ui.chime ++> ui.peg { ask_notice, blip, notice_state, set_volume }
    ui.mesh ++> pages.index {
        Mesh,
        camera_off,
        camera_on,
        claim,
        has_mic,
        hear,
        set_mic,
        start,
        stop,
        sync,
        use_cam,
        use_mic,
    }
    svc.calls ++> ui.mesh { call_signal }
    model ++> ui.bits { Person }
    rules ++> ui.bits { back_in, initials, state_label }
    model ++> ui.rail { Person }
    rules ++> ui.rail { left_of }
    desk ++> ui.rail { Desk }
    ui.bits ++> ui.rail { Face, Mark, lamp_of, place_of, where_of }
    ui.clock ++> ui.rail { back_at, back_brief }
    model ++> ui.thread { Entry, Line, Person }
    rules ++> ui.thread {
        blocks,
        inked,
        jumbo,
        left_of,
        link_in,
        mentions,
        pieces,
        state_label,
    }
    desk ++> ui.thread { Desk }
    ui.bits ++> ui.thread { Face, lamp_of, where_of }
    ui.clock ++> ui.thread { back_at, day_key, hhmm, stamp }
    model ++> ui.board { Person }
    desk ++> ui.board { Desk }
    ui.bits ++> ui.board { Face, Place, lamp_of, place_of }
    ui.clock ++> ui.board { back_at, day_of, hhmm, short_day, ticks }
    model ++> ui.stage { Line, Person }
    rules ++> ui.stage { state_label }
    desk ++> ui.stage { Desk }
    ui.bits ++> ui.stage { Face }
    ui.clock ++> ui.stage { now_s, timer }
    ui.mesh ++> ui.stage { Mesh, loud }
    model ++> ui.extras { Line, Person }
    rules ++> ui.extras { left_of, line_slug, state_label }
    desk ++> ui.extras { Desk }
    ui.bits ++> ui.extras { Face, Place, lamp_of, place_of, where_of }
    ui.clock ++> ui.extras { back_at, short_day, span_of }
    desk ++> ui.find { Desk, Hit }
    ui.bits ++> ui.find { Face, lamp_of, where_of }
    model ++> ui.peg { Person }
    rules ++> ui.peg { default_minutes, left_of, state_label }
    ui.bits ++> ui.peg { Face, Place }
    ui.clock ++> ui.peg {
        at_time,
        back_at,
        day_after,
        hm_of,
        next_at,
        next_monday,
        short_day,
    }
}
