# linkchat

**Live interactive demo:** [link2004tw.github.io/projects/chat-platform/](https://link2004tw.github.io/projects/chat-platform/) — tour of the eight app screens, the encrypted code-word dictionary and the message-transform demo.

A Flutter chat client for the [chat-system](https://github.com/Link2004tw/chat-system)
backend — real-time messaging over WebSockets, friends & DMs, groups with a
full role/permission model, media sharing, an end-to-end encrypted per-chat
code-word dictionary, and a local-first storage foundation.

Runs on Android, Linux desktop and the web. Built with Riverpod, the official
Clerk Flutter SDK, `web_socket_channel`, Drift and Hive.

## Features

| Area | What it does |
|---|---|
| **Auth** | Clerk sign-in (email + password; Google OAuth via the system browser on desktop); session JWTs feed REST (`Authorization: Bearer`) and WebSockets (subprotocol header) |
| **Chat list** | Live list over `/ws/chat-list` — new-message and unread-count updates, unread & mention badges, last-message preview, mute state, pull-to-refresh |
| **Chat room** | Message bubbles (own/other, avatars, timestamps), edits, deletes, replies, read receipts, mentions (`@user` / `@all`), markdown rendering, link launching, message search, forwarding, typing indicator, presence (online dots, live member count), optimistic sends with retry, infinite-scroll history via cursor pagination |
| **Groups & rooms** | Create / search / join public rooms; protected rooms with join requests; private rooms; invite links and deep links (`https://<host>/join/<code>`, `chatapp://join/<code>`); room settings (name, picture, description, access, send policy); roles (owner / admin / member); kick, leave, self-mute |
| **Friends & DMs** | User search, send / accept / decline / cancel friend requests, remove friends, block / unblock users; DMs open in one tap from the friends list (friend-gated, server-enforced) |
| **Media** | Images, files, video and audio picked and uploaded over the chat WebSocket (start → chunks → complete) with progress UI; inline image/video bubbles, file cards, captions, full-screen image viewer; share / save |
| **Encrypted dictionary** | Per-chat code-word dictionary, end-to-end encrypted client-side (X25519 device keypairs + AES chat key wrapped per member; optional passphrase-locked mode). The server stores opaque blobs only |
| **Local storage** | Hive KV cache encrypted at rest (AES-256, key in platform secure storage) — offline chat pages; Drift/SQLite local-first foundation for chat list + message history (`lib/db/local_db.dart`) |
| **Notifications** | FCM push wiring (`firebase_messaging`; enabled once Firebase is configured) with tap-to-open routing, plus local notifications on Linux desktop; Android battery-optimisation prompt |
| **UI** | Material 3, light / dark / system theme with selectable seed colour |

## Screenshots

<table>
  <tr>
    <td><img src="screenshots/01_chat_list.png" width="220" alt="Chat list" /></td>
    <td><img src="screenshots/02_chat_room.png" width="220" alt="Group chat room" /></td>
    <td><img src="screenshots/03_direct_chat_dark.png" width="220" alt="Direct chat in dark mode" /></td>
  </tr>
  <tr>
    <td><img src="screenshots/04_friends.png" width="220" alt="Friends" /></td>
    <td><img src="screenshots/05_requests.png" width="220" alt="Friend requests" /></td>
    <td><img src="screenshots/06_room_settings.png" width="220" alt="Room settings" /></td>
  </tr>
  <tr>
    <td><img src="screenshots/07_room_members.png" width="220" alt="Room members and roles" /></td>
    <td><img src="screenshots/08_code_words.png" width="220" alt="Encrypted code-word dictionary" /></td>
    <td></td>
  </tr>
</table>

Rendered from the real screens with mocked providers (no network) by
`tool/screenshots_test.dart`. Regenerate them with:

```bash
flutter test tool/screenshots_test.dart   # writes screenshots/*.png
```

The generator lives in `tool/`, not `test/`, so it does not run as part of
`flutter test`.

## How it talks to the backend

- **REST**: `https://host/api/...` with `Authorization: Bearer <Clerk JWT>`
- **WebSockets**: `/ws/chat?chatId=...` (one connection per open room — messages,
  edits, deletes, typing, presence, media upload) and `/ws/chat-list`
  (list updates, unread counts). The JWT rides in the WebSocket subprotocol
  header, not the URL.
- **Messages are sent over the WebSocket only** (REST `POST .../messages` does
  not broadcast); the chat history is fetched through REST pages with a
  `before` cursor.

`lib/` is layered: `core/` (config, REST + WS clients, reconnect policy, deep
links) → `models/` → `repositories/` (JSON → models, REST calls) →
`providers/` (Riverpod state per screen area) → `screens/` + `widgets/` →
`services/` (crypto, notifications, platform glue) and `db/` (local-first
storage).

## Run it

Requirements: Flutter SDK, a running
[chat-system](https://github.com/Link2004tw/chat-system) backend, and a Clerk
instance (with the **Native** platform enabled for mobile).

```bash
cd flutter-app
flutter pub get
flutter run -d linux \
  --dart-define=API_HOST=localhost:3001 \
  --dart-define=CLERK_PUBLISHABLE_KEY=pk_test_...
```

`API_HOST` accepts a bare host (`192.168.1.20`), `host:port` or a full
`https://...` URL (TLS WebSockets included). Defaults to `localhost` on
`http://localhost:3001`.

| Target | `API_HOST` |
|---|---|
| Linux desktop | `localhost:3001` (default) |
| Android emulator | `10.0.2.2:3001` |
| Physical device | `<your machine's LAN IP>:3001` |
| Web (Chrome) | `http://localhost:3001` — the backend must be reachable without a browser-warning interstitial; use the `run_web.sh` helper (it verifies reachability first) |
| Deployed backend | `https://api.example.com` |

Helper scripts:

- `./run_linux.sh` — Linux desktop, reads `CLERK_PUBLISHABLE_KEY` from `./env`,
  `../backend/.env` or `~/.chat_app.env`
- `./run_web.sh` — Chrome, defaults `API_HOST` to `http://localhost:3001`

Environment for optional features: FCM push needs a Firebase project
(`flutterfire configure`); it stays disabled and harmless until configured —
see `lib/services/push_wiring.dart` and `chat-system/SECURITY-NOTES.md`.

## Tests

```bash
flutter analyze          # clean
flutter test             # 426 tests, 40 test files
```

Tests cover the data layer (JSON normalisation, repositories, Drift DAOs),
WebSocket protocol handling and reconnect policy, chat-room and chat-list
providers, the E2E dictionary crypto, cache encryption, notifications routing,
and widget tests for the main screens.

> On Linux the Drift/SQLite tests (`test/local_db_test.dart`) need the system
> SQLite library: `sudo apt install libsqlite3-dev` (the sqlite3 Dart package
> loads `libsqlite3.so`).

## Docs & project notes

- `PLAN.md` — the backend API contract this app plugs into and the phased plan
  behind it
- `tasks.md` — the full task log (chat, media, presence, friends & DMs,
  hardening, push, local-first)
- `lib/db/local_db.dart` — local-first storage foundation (Drift/SQLite mirror
  of the chat list and message history), with its DAO tests in
  `test/local_db_test.dart`
- `tool/screenshots_test.dart` — renders the README screenshots from the real
  screens with mocked providers
- The backend side — endpoints, permission model, E2E dictionary storage and
  accepted risks — is documented in the
  [chat-system](https://github.com/Link2004tw/chat-system) repo
