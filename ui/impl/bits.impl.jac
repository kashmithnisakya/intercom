impl lamp_of(who: Person) -> str {
    if who.state != "in" {
        return who.state;
    }
    return "in" if who.online else "off";
}

impl where_of(who: Person, now: float) -> str {
    if who.state == "in" {
        return "On the line" if who.online else "Off the line";
    }
    left = back_in(who.until, now);
    return state_label(who.state) if left == "" else state_label(who.state) + " · " + left;
}

impl Face(who: Person, size: int = 32) -> JsxElement {
    shown = who.name if who.name != "" else who.handle;
    return <span
        className="face"
        style={{"width": f"{size}px", "height": f"{size}px", "fontSize": f"{int(size * 0.4)}px", "background": f"hsl({who.hue} 42% 38%)"}}
    >{shown[:2].upper()}</span>;
}

impl Lamp(who: Person) -> JsxElement {
    return <i className={"lamp lamp-" + lamp_of(who)} />;
}

impl Tag(who: Person, now: float) -> JsxElement {
    return <span className={"tag tag-" + lamp_of(who)}>
        <Lamp who={who} />
        {where_of(who, now)}
    </span>;
}
