# Working on Intercom

Notes for a coding agent (or a person) changing this repository. The README says what the app is and how to run it; this file says how to change it without breaking it.

## Commits and pull requests

- **No AI attribution.** Do not add `Co-Authored-By: Claude ...` or any other assistant trailer to a commit, and do not add "Generated with ..." lines to a pull request. Commits are authored by the person whose git identity made them, and nothing else.
- Say why in the commit message. The source carries no comments, so the message is where the reason lives.
- Keep commits small. Do not commit `.jac/`, `dist/`, `eco/jac/` or `eco/web/node_modules/`. Do commit `jac.lock`.
- Commit or push only when asked.

## Commands

```sh
exojac --version             # unless installed with --version, exojac updates itself: check before blaming a change
exojac install               # the store plugin and the page's npm packages
exojac check intercom        # the server (space: api)
exojac check --space site    # the page (space: site)
exojac test                  # rules.jac and desk.jac
exojac fmt --fix .           # format, and move bodies into impl/
exojac run intercom          # build and serve; needs DATABASE_URL (see README)
```

Run all four of `fmt --fix`, both checks and `test` before a commit. `.github/workflows/ci.yml` runs the same on every pull request, and a build, with the exojac release it names: change that version together with the one in `jac.toml`. A change to the page also needs a run in a real browser (see [Testing](#testing)): the checker does not catch everything, for example an attribute read on a value that may be `None`.

## Layout

| Path | What is there |
|---|---|
| `archwire.jac` | The layers, the two spaces (`api`, `site`), the app, and every dependency between modules |
| `model.jac`, `rules.jac`, `desk.jac` | Shared by server and page: the shapes that cross, the whereabouts rules, the page's store. Pure, and the only modules with tests |
| `core/` | The kept graph (`book`), the in-memory hub of listeners and live calls (`hub`), posting and signalling (`relay`) |
| `svc/` | The endpoints a page calls: `people`, `lines`, `calls`, `feed` |
| `pages/index.jac` | The one page: state, the feed loop, every action |
| `ui/` | The parts the page is drawn with, in two layers of `archwire.jac`: `parts` (what every view shares) and `views` (a region of the page each). `bits` holds what every view shares (faces, state icons, error words), `sheet` everything that opens over the page, `mesh` the call wiring, `shelf` what the browser remembers. Icons come from `lucide-react` |
| `styles/site.css` | All the styling. Colours are variables at the top, for light and for dark. A `tone-<state>` class sets a whereabouts colour for what is inside it |

A module `x.jac` has its bodies in `impl/x.impl.jac` beside it.

## Rules of the language that bite

- Every module opens with a docstring whose first paragraph is at most 120 characters. No comments and no other docstrings: `fmt --fix` deletes them.
- The top level of a module is declarations only. Write bodies inline if you like; `exojac fmt --fix .` moves them to the `impl/` annex.
- A level of `graph layers` holds ten boxes at most (E2380). A new `ui` module goes in `parts` or `views`, and a wire into a nested layer needs an edge rule at each level it crosses.
- **Project modules never import each other.** A dependency is a wire in `archwire.jac`: `a ++> b { Name }`. A wired name that is not used is an error, and so is an edge rule that admits no wire. Names from packages (`stdjac`, `@jac/runtime`, `js`, Python's standard library on the server) are imported normally.
- Reserved words cannot be names, even as locals or parameters: `by`, `here`, `entry`, `exit`, `root`, `default`, `flow`, `wait`, `skip`, `report`, `visit`, `test`, `from`, `type`, `set`, `any`, `init`, `edge`. After a `.` they are fine (`desc.type`).
- A local has one type. Lambdas are typed and braced. Tuple unpacking needs parentheses.
- `exojac docs <word>` and `exojac skills <name>` print the toolchain's own documentation. Use them before guessing.

## Server rules

- **Validate before changing the graph.** An endpoint that raises after it has changed the graph is rolled back, and calls in flight are run again. Raise `RemoteRejected(detail=...)` first, change things after.
- Each call runs on its own thread and globals are shared. The hub's state is guarded by its lock; keep it that way.
- **A removed member is still a `Member`** (`gone_at`), so that their messages keep a name. Every endpoint starts with `current()`, which refuses them; `hello` and `listen` check for themselves. A new endpoint must do one or the other. Keep them out of any new list of people (`Person.gone`).
- The hub (who is listening, which calls are live) is memory only. Do not add anything that assumes two instances can see each other.
- Whether a person is reachable is decided by `rules.reachable(state, until, now)`, always with the current time, because a state ends by itself. Posts to someone unreachable are sent with `quiet=True`, and they are not rung. Any new kind of notification must follow the same rule. A call on a channel rings nobody until a person in it asks (`call_ring`).
- A direct line must stay reachable only through its two members' `Sits` edges. Never connect one to the shared root.

## Page rules

- What the page knows lives in the `Desk` object (a module global), not in component state. After changing it, call `bump()` to redraw. Two `state = state + [x]` updates in one tick lose one, which is why.
- Everything the feed delivers goes through `Desk.take`, which says what happened. Put new signal handling there and test it in `desk.jac`.
- Times shown are the server's: use `clock()` (the page's time plus `desk.skew`), not `now_s()` alone.
- Where the page is lives in the address: nothing for home, `#board`, `#line=<id>`, `#call`. Move with `go(...)`, never by setting `at`, so that back, forward and reload keep working. On a phone, home is the list.
- A line is marked read only through `read_open`, which checks that someone is there: the page has the focus, the thread is at its end, and something moved in the last minute.
- One thing at a time is open over the page (`over`). Show it in a `Sheet`, which keeps the keyboard inside, closes on Escape or a click away, and gives the focus back. A sheet is a modal dialog, so what must stay usable over it (rings, the toast) is drawn in its `above`.
- A coroutine does not start until it is awaited. State that a redraw needs must be set before the `await`, not inside what is awaited.
- Colour is for people's states and for what can be pressed; everything else is grey. Text must reach 4.5:1 on its background in both themes, and a button with only an icon needs an `aria-label`.
- An error is shown with `told(e)`, not `e.detail`: a lost connection has no words a person can use.
- JavaScript values are held as `any`. JavaScript's `null` is `JsNull` (from `js`), not `None`; test for both. Read a browser class with `Reflect.get(window, "Name")`: `getattr` gives a wrapped function without its static members.

## The call wiring (`ui/mesh.jac`)

This shape was arrived at by tracing failures in Chrome. Keep these invariants:

- **One side offers.** For each pair, the person whose handle sorts first (`link.caller`) makes every offer, including ICE restarts. The other side only answers, and asks for a restart with an `again` note. Do not add `onnegotiationneeded` handling or offers from both sides: simultaneous offers left links of a three-person call stuck gathering candidates.
- **Two fixed lines per connection,** voice and picture, created with the first offer. The camera turns on and off with `replaceTrack` and a `cam` note to the peer. Nothing renegotiates.
- **No data channel.** One was used to keep peers without a microphone connected; under simultaneous offers Chrome failed to start it or rejected it, which caused endless renegotiation.
- **Sound and picture play in separate elements.** A combined stream whose picture has no frames never starts playing, so a person without a camera would be silent.
- **Rejoining replaces, it does not leave.** A page that takes up a call it was already in (`claim`) sends each peer a `fresh` note, and the peer drops its old connection and makes a new one. It also sends itself a `moved` note, so another tab of the same person lets go. Leaving first would end a direct call for the other side.
- Connection notes are sent one at a time, in order (`pump`), and candidates that arrive before the remote description are held (`link.early`).

## Testing

- Unit tests live in `rules.jac` and `desk.jac`. Add a test with any change to either.
- For the page, run the app against the compose database and drive it with `exojac browse`, one `--session` per person. Read `errors` and `console` after each step.
- Plain headless Chrome has no microphone or camera, so calls fall back to listening only. To test real media, open the sessions with `--chrome <wrapper>`, where the wrapper runs exojac's `chrome-headless-shell` with `--use-fake-device-for-media-stream --use-fake-ui-for-media-stream`.
- Test calls with three people, not two. The failures found so far only showed with three.
- Use the compose database on `127.0.0.1:54329` for tests, and nothing else on the machine. `docker compose down -v` resets it.
- Stop what you start: the server, the browser sessions, the database container.

## The store plugin

pgstore comes from [MusabMahmoodh/neojac-postgres](https://github.com/MusabMahmoodh/neojac-postgres), pinned by commit in `jac.toml` (`508ebd0`, release 0.4.0). `exojac install` puts it in `eco/jac/pgstore/`, which git ignores: do not edit it there. `[fmt]` and `[test]` leave `eco/` out, because the same repository holds plugins Intercom does not use, and `pgschedule` does not build on exojac.
