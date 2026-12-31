# Intercom

One line for the whole team: messages, one-to-one and group calls, and a board that says where everyone is.

Intercom is a small, self-hosted alternative to Slack and Discord for talking inside one organization. It is written in [Jac](https://github.com/exojac/exojac) (the `exojac` toolchain, which was called neojac before 0.8.5), keeps its data in PostgreSQL, and builds into a single program that serves both the API and the web page.

![Intercom: the board, a conversation, an incoming call, a three-person call, and the catch-up after stepping out](docs/demo.gif)

## What it does

| | |
|---|---|
| **Whereabouts** | Step out as *Heads down*, *At lunch*, *Stepped out* or *On leave*. Each has a time you are back, an optional note, and an optional person who covers for you. You can edit it while you are out. A state ends by itself when its time is up, and the ring around a face shows how much of it is left. |
| **The board** | Who is out, available and offline, in one list. Each person who is out has a bar that ends when they are back. It is the page you land on. |
| **Quiet delivery** | While you are out, messages still arrive but make no sound, and calls do not ring you. The sender is told so, and is pointed at whoever covers. Calling someone who is out asks first: leave a message, call their cover, or call anyway. |
| **Catch-up** | When you come back you get one summary: per line, how many messages waited, how many were for you, which calls you missed, who spoke, and the last thing said. |
| **Lines** | Open channels anyone can browse and join (`#lobby` is there from the start), and direct lines between two people. Mentions (type `@` for suggestions), links, unread counts, a marker where you left off, typing, history that loads as you scroll. `**bold**`, `` `code` ``, code blocks and lists. You can edit or delete what you wrote. A message counts as read only while you are at the page, and a half-written one is still there after a reload. |
| **Calls** | Voice or video, one-to-one on a direct line or as a group on a channel. A direct call rings; a call on a channel is quiet until someone in it chooses to ring the others. Join from the ring (`Alt A` answers, `Alt D` declines), the line's header, or the note in the conversation. Pick your microphone and camera from the call. Camera and microphone toggle mid-call, whoever is talking is outlined, and the call shrinks to a small bar while you read or write elsewhere. |
| **Removing someone** | An admin can remove a member from their details. They are signed out at once and leave their channels and calls; what they wrote stays. An admin can let them back in from the board. |
| **Notifications** | Desktop notifications for calls, direct messages and mentions, once you turn them on. Sounds can be off, quiet or on. |
| **Find** | `⌘K` or `Ctrl K` opens a search over people and lines. Arrows move, Return opens. |
| **Anywhere** | Light and dark follow the system, or your own choice. On a phone the list and a conversation each take the whole screen, and the browser's back button works. Motion and transparency are reduced when the system asks for it. |

![The whereabouts board](docs/screens/board.png)

| A line | Stepping out |
|---|---|
| ![A conversation on a line, in dark mode](docs/screens/line.png) | ![Choosing lunch, a time back and someone to cover](docs/screens/status.png) |

| Quiet delivery | Catch-up |
|---|---|
| ![Writing to someone at lunch](docs/screens/quiet.png) | ![The catch-up after stepping out](docs/screens/catchup.png) |

| An incoming call | In a call |
|---|---|
| ![A ring](docs/screens/ring.png) | ![A three-person call on a line](docs/screens/call.png) |

![Intercom at phone size: the list, the board, a line and stepping out](docs/screens/phones.png)

## Run it

You need:

- `exojac` 0.8.11 or newer (`exojac --version`). Its [install page](https://github.com/exojac/exojac#download) has the downloads.
- Docker, for PostgreSQL 17 (or any PostgreSQL 17+ you already have)
- A current browser

```sh
docker compose up -d --wait          # PostgreSQL 17 on 127.0.0.1:54329
exojac install                       # the PostgreSQL store plugin and the page's npm packages

export DATABASE_URL='postgresql://intercom:intercom@127.0.0.1:54329/intercom?sslmode=disable'
export JAC_STORE_TLS=off             # only for a local database without TLS

exojac run intercom                  # builds, then serves http://127.0.0.1:8000/
```

Open the address and choose **Create an account** (a username of 3 to 32 characters from `a-z 0-9 . _ -`, and a password of 8 or more). Open a second browser profile and create another account to talk to.

`exojac dev intercom` does the same and rebuilds as you edit. `exojac build intercom` writes the program to `dist/`, which you can copy to a server and run by itself.

### Settings

| Variable | What it is | Default |
|---|---|---|
| `DATABASE_URL` | Where PostgreSQL is. Required. | none |
| `JAC_STORE_TLS` | `off` to talk to a database without TLS. Leave unset in production. | TLS on |
| `JAC_INTERCOM_LISTEN` | Address the app listens on | `127.0.0.1:8000` |
| `JAC_INTERCOM_DATA` | Directory for the app's own files (`accounts.db` lives here) | `.jac/data/intercom` |
| `INTERCOM_ICE` | JSON list of ICE servers for calls, in the shape `RTCPeerConnection` takes | `[{"urls": ["stun:stun.l.google.com:19302"]}]` |
| `INTERCOM_INVITE` | A code newcomers must enter to join. The "Copy link" button gives members a link that carries it. **Set it on any address strangers can reach.** Accounts that have already joined are not asked again. | none: anyone can join |
| `INTERCOM_ADMINS` | Usernames of the admins, separated by commas. **Create those accounts before you name them here,** because whoever signs up with a named username is an admin. | none: nobody can remove a member |
| `JAC_AUTH_REGISTER_PER_CLIENT` | Sign-ups allowed from one network address in 15 minutes | `100` (`jac.toml`) |
| `JAC_AUTH_LOGIN_PER_CLIENT` | Sign-ins allowed from one network address in 15 minutes | `300` (`jac.toml`) |
| `JAC_TRANSPORT_CLIENT_HEADER` | The header your proxy puts the caller's address in, such as `x-forwarded-for`. Without it, everyone behind the proxy counts as one address. | none |
| `JAC_MAIL_HOST`, `JAC_MAIL_SENDER`, `JAC_MAIL_USER`, `SMTP_PASSWORD`, `JAC_AUTH_ORIGIN` | A mail server, and the app's public address. With them, sign-up asks for an email address and the sign-in page offers "Forgot your password?". | none: a lost password cannot be reset |

The graph is kept in the schema named in `jac.toml` under `[store.pgstore]` (`intercom`).

### Running it for a real team

- **Serve it over HTTPS.** Browsers only allow the microphone and camera on `localhost` or HTTPS. Put the app behind a reverse proxy that terminates TLS and does not buffer responses (the live feed is a long-lived streamed response).
- **Set `INTERCOM_INVITE`,** so that only your team can join, and `JAC_TRANSPORT_CLIENT_HEADER`, so that the sign-in limits count people and not your proxy.
- **Name an admin** in `INTERCOM_ADMINS`, so that someone can remove a person who leaves.
- **Set up mail,** so that people can get back in after losing a password.
- **Add a TURN server** to `INTERCOM_ICE` if people are on networks that block direct connections. The default is a public STUN server only, which is enough on most home and office networks and not enough behind strict firewalls.
- **Run one instance.** Who is online and which calls are live are held in the program's memory. See [Limits](#limits).
- **Back up two things:** the PostgreSQL database, and `accounts.db` in the data directory.

## How it is put together

```mermaid
flowchart LR
    subgraph page["Browser (space: site)"]
        P[pages.index] --> U[ui.* parts]
        P --> D[desk: the page's store]
        U --> M[ui.mesh: WebRTC]
    end
    subgraph app["One program (space: api)"]
        S[svc.* endpoints] --> C[core.book: the graph]
        S --> H[core.hub: who is listening, live calls]
        S --> R[core.relay: posts and signals]
    end
    P -- "calls (POST)" --> S
    S -- "live feed (stream)" --> P
    M <-. "media, peer to peer" .-> M2[other pages]
    C --> PG[(PostgreSQL)]
    S --> A[(accounts.db)]
```

| Part | Files | What it holds |
|---|---|---|
| Shared | `model.jac`, `rules.jac`, `desk.jac` | The shapes that cross between server and page; the whereabouts rules (when a state ends, who is reachable); the page's store, which folds signals into what the page shows. All three are pure and tested. |
| The graph | `core/book.jac` | `Member`, `Room`, `Chapter`, `Post` nodes. Channels hang off the shared root; a direct line is reachable only through its two members' `Sits` edges. Posts are kept in chapters of 100. Unread is `Room.total - Sits.read`. |
| Live state | `core/hub.jac`, `core/relay.jac` | One queue per open page; pushing signals to a person, a line or everyone; the calls that are live right now. In memory. |
| Endpoints | `svc/people.jac`, `svc/lines.jac`, `svc/calls.jac`, `svc/feed.jac` | What a page can call. `listen` is the stream each page reads; a sweep every 4 seconds notices pages that went away. |
| The page | `pages/index.jac`, `ui/*.jac`, `styles/site.css` | One route. `ui/mesh.jac` is the call wiring, `ui/stage.jac` a call as it is shown, `ui/peg.jac` your own status panel, `ui/board.jac` the board, `ui/thread.jac` a conversation, `ui/find.jac` the search, `ui/shelf.jac` what the browser remembers (drafts, theme, sound). |
| Wiring | `archwire.jac` | Which module may use which, the two spaces, and the app. Modules never import each other; every dependency is a wire here. |
| Store plugin | `[packages]` in `jac.toml` | The PostgreSQL store: [pgstore](https://github.com/MusabMahmoodh/neojac-postgres) 0.4.0, pinned by commit. `exojac install` puts it in `eco/jac/`. |

### How a call connects

Calls are a mesh: every person in a call holds one direct connection to every other. The server only passes the connection notes along.

- For each pair, the person whose handle sorts first makes the offer; the other answers. There is never a second offer racing the first.
- Every connection has a voice line and a picture line from the start. Turning the camera on or off swaps the track on the picture line and tells the other side, without renegotiating.
- Someone with no microphone still joins, listening only.
- A direct call ends for both when one side leaves. A group call goes on until the last person leaves.
- If the page is reloaded mid-call, it shows that you are still in the call and offers to rejoin or leave. Rejoining does not hang up on the others: they are told to make a new connection to you, and any other tab of yours lets the call go.

## Working on it

```sh
exojac check intercom        # the server
exojac check --space site    # the page
exojac test                  # rules.jac and desk.jac
exojac fmt --fix .           # format, and move bodies into impl/
```

Bodies live in `impl/<module>.impl.jac` next to each module; `exojac fmt --fix .` puts them there.

What was tested by hand, in headless Chrome with two and three signed-in people, in light and dark and at desktop and phone sizes: sign-up and sign-in with and without an invite code, a session that ends, removing a member and letting them back in, presence, posting, editing, deleting and unread counts, notifications, mentions, search, opening and leaving lines, direct lines, whereabouts with quiet delivery and the catch-up, rings, one-to-one and three-person calls with voice and video, camera and mute mid-call, declining, hanging up, rejoining after a reload, and losing the server and getting it back. Firefox, Safari and real phones have not been tried yet, and nor has password reset with a real mail server.

## Limits

- **One instance.** Presence and live calls are in memory, so two instances behind a load balancer would not see each other's people.
- **Small calls.** A mesh call costs each person one upload per other person. It is comfortable up to about six.
- **One tab per call.** A second tab of the same account sees the "still in a call" notice instead of the call.
- **An invite code is shared.** Changing it stops new people from joining with the old one. It does not remove anyone who has joined, and someone who was removed can join under another username with a code they still know. Change it, and restart, when you remove a person.
- **Accounts** are the standard accounts plugin's, in a SQLite file beside the app, not in PostgreSQL.
- **Not there yet:** file sharing, threads, reactions, searching what was said, screen sharing, private channels, single sign-on, other admin rights than removing a member. Nobody can delete another person's message from the page.

## License

MIT. See [LICENSE](LICENSE). The store plugin, [pgstore](https://github.com/MusabMahmoodh/neojac-postgres), is MIT too, by its own author.
