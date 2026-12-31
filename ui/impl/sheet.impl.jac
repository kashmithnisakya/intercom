impl Sheet(
    label: str, kind: str, close: Callable[[], None], above: any, children: any
) -> JsxElement {
    has box: Ref[any] = Ref(None),
        going: bool = False,
        opener: Ref[any] = Ref(None);

    def shut {
        if going {
            return;
        }
        going = True;
        setTimeout(close, 170);
    }

    can with entry {
        opener.current = document.activeElement;
        el = box.current;
        if el is not None and el is not JsNull and not el.open {
            el.showModal();
            wanted: any = el.querySelector("[data-first]");
            if wanted is not None and wanted is not JsNull {
                wanted.focus();
            }
        }
    }

    can with exit {
        before: any = opener.current;
        if before is not None and before is not JsNull and before.isConnected {
            before.focus();
        }
    }

    return <dialog
        ref={box}
        className={"sheet sheet-" + kind + (" sheet-going" if going else "")}
        aria-label={label}
        onCancel={lambda (e: any) {
            e.preventDefault();
            shut();
        }}
        onClick={lambda (e: any) {
            if e.target is box.current {
                shut();
            }
        }}
    ><div className="sheet-in">{children}</div>{above}</dialog>;
}
