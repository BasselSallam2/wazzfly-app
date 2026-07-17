# Wazzfly Mobile App (Flutter — Android + iOS)

Wazzfly's freelance marketplace for clients and freelancers. The app is built
against the live Node.js backend in `Backend/wazzfly-backend/` and uses the
`postman-collection.json` as the **strict source of truth** for the API
contract.

## Quick start

```bash
# install Flutter (>= 3.24) then:
flutter pub get
# Postman `{{server}}` is `http://localhost:3000/api` — the app matches that.
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api   # Android emulator
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api  # iOS simulator
```

If `API_BASE_URL` is omitted, the app defaults to:

- `http://10.0.2.2:3000/api` on Android (host machine from the emulator; `10.0.2.2` is the special loopback alias)
- `http://localhost:3000/api` on iOS / desktop

Socket.IO still uses the same **origin** without `/api` (e.g. `http://10.0.2.2:3000`); that is derived automatically. Override with `SOCKET_URL` if needed.

Make sure the backend is running:

```bash
cd ../Backend/wazzfly-backend && bun run dev
```

## Architecture

Feature-first, three-layer (data / domain / presentation), Riverpod 2 for
state, `go_router` for navigation, `dio` for HTTP, `socket_io_client` for
realtime. See [plan.md](./plan.md) for the full architecture and roadmap.

```
lib/
├── core/                 # theme, network, storage, router, env, widgets
│   └── widgets/app_logo.dart  ← single point of branding swap
├── shared/               # cross-feature DTOs (ApiResponse, Paginated, User)
├── features/
│   ├── auth/             # splash, onboarding, login, register, reset-pw
│   ├── shells/           # role-aware bottom nav (client / freelancer / admin)
│   ├── projects/         # phase 2
│   ├── wallet/           # phase 2
│   ├── chat/             # phase 3
│   ├── notifications/    # phase 3
│   ├── tickets/          # phase 3
│   └── reviews/          # phase 3
└── main.dart
```

## Phases

- **Phase 1 — Foundation, Auth, Shells.** End-to-end registration / login
  against the live backend; lands the user in the right role shell.
- **Phase 2 — Profile, Projects, Wallet** (full client + freelancer core,
  including the MyFatoorah charge flow and milestone escrow lifecycle).
- **Phase 3 (this build) — Chat (Socket.IO), Notifications, Tickets, Reviews,
  Settings, AR i18n, native icon + splash.**

## Realtime (Socket.IO)

The app connects to the backend Socket.IO server **after login** (see
`lib/core/socket/socket_client.dart`) using the JWT bearer token in both the
`auth: { token }` payload and the `Authorization` header. The connection is
managed by `AuthController` — it connects on login / register and disconnects
on logout / unauthorized.

Events the client speaks:

- `chat:join` / `chat:leave`        — enter / leave a chat room
- `chat:message`                    — send / receive a message (REST fallback
  via `POST /chat/:id/message` when offline)
- `chat:typing`                     — typing indicator
- `chat:seen`                       — read receipts
- `notify:created`                  — server-pushed notifications, prepended
  to the in-app notification list and reflected in the home-bar badge

## Internationalization

`assets/translations/en.json` and `assets/translations/ar.json` ship a base
set of keys. The Settings → Language switch toggles between English and
Arabic and the app re-renders RTL automatically.

## Changing the logo

The brand mark is intentionally a one-file change. The current real logo
(stylized "V" / suit-lapel mark + "WAZZAFLY" wordmark) was derived from
[`ui-ux/app/logo.png`](../ui-ux/app/logo.png).

### Easy path: drop in a new master and regenerate

1. Replace `ui-ux/app/logo.png` with the new master (any size, transparent or
   light background — the script handles both).
2. Regenerate the in-app + OS assets:

   ```bash
   cd Mobile-app
   dart run tool/build_branding.dart        # rewrites assets/branding/*
   dart run flutter_launcher_icons          # iOS + Android launcher icons
   dart run flutter_native_splash:create    # iOS + Android splash screens
   ```

3. Hot restart. The `AppLogo` widget (`lib/core/widgets/app_logo.dart`) is the
   only place in the codebase that loads the brand asset, so every screen,
   the splash, the login header, the app bar, and the OS launcher icon all
   pick up the new mark automatically.

### Manual path: hand-craft the three asset files

If you'd rather skip the script, drop pre-baked PNGs directly into
`assets/branding/` (filenames must match exactly):

- `logo.png`         — full mark (icon + wordmark), transparent BG
- `logo_mark.png`    — icon-only mark, transparent BG
- `launcher_icon.png` — square 1024×1024 (any background; iOS launcher will
  flatten alpha)

Then run the same two `flutter_launcher_icons` / `flutter_native_splash:create`
commands. If `logo.png` / `logo_mark.png` are missing, `AppLogo` falls back to
a styled "Wazzfly" text mark.

## Environment variables

| Var | Default | Notes |
|---|---|---|
| `API_BASE_URL` | `http://10.0.2.2:3000/api` (Android) / `http://localhost:3000/api` (iOS) | REST base (must include `/api`) |
| `SOCKET_URL`   | same host as API, **without** `/api` | Socket.IO origin (default derived from `API_BASE_URL`) |

Pass them with `--dart-define=KEY=VALUE` to `flutter run` / `flutter build`.
