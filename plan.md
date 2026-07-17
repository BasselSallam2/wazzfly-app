# Wazzfly Mobile App — Implementation Plan

> **Source of truth** for delivering the Wazzfly Flutter mobile app (Android + iOS) that consumes the Wazzfly REST + Socket.IO backend.
>
> **Stack:** Flutter (stable, ≥ 3.24), Dart (≥ 3.5), Riverpod 2 (state), `go_router` (navigation), `dio` (HTTP), `socket_io_client` (realtime), `flutter_secure_storage` (token), `freezed` + `json_serializable` (models), `easy_localization` (i18n), `intl` (formatting).
>
> **Companion sources:**
> - Backend implementation plan → `Backend/wazzfly-backend/plan.md`
> - Postman collection (live API contract) → `Backend/wazzfly-backend/postman-collection.json`
> - Feature spec → `Docs/features.md`
> - Product overview → `Docs/AI-project-overview.md`
> - Stitch UI/UX kit → `ui-ux/app/stitch_wazzfly_marketplace_app_ui_ux.zip`
> - Stitch project ID → `ui-ux/app/app-project-id-.md` (`8344840420861022289`)
> - Design system tokens → `ui-ux/app/.../elite_professionalism/DESIGN.md`

---

## 0. Goals & Non-Goals

**Goals**
- Ship a production-ready Flutter app for **Android** and **iOS** that fully implements the `client` and `freelancer` user journeys defined in `Docs/features.md`.
- 1:1 fidelity to the Stitch "Elite Professionalism" design system (tokens, components, density, micro-interactions).
- Wallet-first payment UX backed by MyFatoorah test gateway via in-app browser (`flutter_inappwebview`) for charge confirmation.
- Realtime chat over Socket.IO with persistent DB-backed history.
- Clean Architecture + feature-first folders so new modules drop in without touching others.
- Robust offline/loading/error/empty states for **every** screen.

**Non-Goals**
- No `admin` role on mobile. Admin operations live in the React dashboard (`Frontend/`).
- No Firebase Cloud Messaging push (notifications are DB-only and surfaced via in-app polling + Socket events).
- No real bank payouts (withdraw is simulated server-side; UX still goes through full bank-selection flow).
- No biometric auth in v1 (planned in v1.1).
- No app-store release pipeline in v1 (manual TestFlight + internal track only).

---

## 1. Architecture Snapshot

**Style:** Feature-first + Clean Architecture (3 layers per feature).

```
lib/
├── main.dart                       # bootstrap, env, ProviderScope, locale
├── app.dart                        # MaterialApp.router + theme + observers
├── bootstrap.dart                  # runZonedGuarded, error boundary, logger
│
├── core/                           # cross-cutting, framework-agnostic
│   ├── config/                     # env (dev/staging/prod), flavors
│   ├── theme/                      # AppColors, AppTypography, AppSpacing, AppShape, AppShadows
│   │                               # → mirrors Stitch "Elite Professionalism" tokens
│   ├── theme/components/           # AppButton, AppTextField, AppCard, AppChip, AppBadge, AppAvatar,
│   │                               #   AppSectionHeader, AppEmptyState, AppErrorState, AppLoader,
│   │                               #   AppBottomSheet, AppDialog, AppStatusChip, AppMilestoneStep
│   ├── network/                    # dio_client.dart, interceptors (auth, error, log, retry, locale)
│   ├── socket/                     # socket_client.dart (Socket.IO singleton) + room helpers
│   ├── storage/                    # secure_storage.dart, prefs.dart
│   ├── router/                     # app_router.dart (GoRouter), guards, redirects
│   ├── error/                      # Failure, ApiException, ValidationException
│   ├── result/                     # sealed Result<T> (Success | Failure)
│   ├── utils/                      # formatters (money, date, file size), validators, extensions
│   ├── widgets/                    # AppScaffold, AppAppBar, AppBottomNav (role-aware), KeyboardDismisser
│   └── constants/                  # api_paths.dart, socket_events.dart, asset_paths.dart
│
├── shared/                         # cross-feature DTOs/widgets that are NOT a feature
│   ├── models/                     # ApiResponse<T>, Paginated<T>, IdRef
│   └── widgets/                    # ProjectCard, UserAvatarTile, TransactionRow, NotificationRow,
│                                   #   ChatBubble, FileAttachmentTile, MoneyText, StatusPill
│
├── features/                       # one folder per business feature
│   ├── auth/
│   │   ├── data/   (datasources, dtos, repository_impl)
│   │   ├── domain/ (entities, repository, usecases)
│   │   └── presentation/ (controllers/notifiers, screens, widgets)
│   ├── onboarding/
│   ├── profile/                    # me + public profile
│   ├── projects/                   # list, details, create, assign, milestones
│   ├── wallet/                     # balance, charge, withdraw, transactions
│   ├── chat/                       # list, room, socket controller
│   ├── notifications/
│   ├── tickets/
│   ├── reviews/
│   ├── banks/                      # freelancer
│   ├── connects/                   # client
│   └── settings/                   # account, change password, language, logout
│
└── l10n/                           # easy_localization JSON files (en, ar)
```

**Per-feature shape:**
```
features/<name>/
├── data/
│   ├── dtos/<name>_dto.dart                # JSON serializable
│   ├── datasources/<name>_remote_ds.dart   # raw dio calls
│   └── repositories/<name>_repository_impl.dart
├── domain/
│   ├── entities/<name>.dart                # freezed, framework-free
│   ├── repositories/<name>_repository.dart # interface
│   └── usecases/                           # single-purpose, testable
└── presentation/
    ├── controllers/<name>_controller.dart  # AsyncNotifier / Notifier
    ├── screens/<name>_screen.dart
    └── widgets/                            # screen-local pieces
```

**State management:** Riverpod 2 (`AsyncNotifier`, `Notifier`, `FutureProvider.family`). One `controller` per screen; cross-feature state lives in `core/` providers (e.g. `authProvider`, `walletProvider`).

---

## 2. Design System (Elite Professionalism → Flutter)

> Source: `ui-ux/app/.../elite_professionalism/DESIGN.md` and the Stitch project (`8344840420861022289`) `designTheme`.

### 2.1 Color tokens (`core/theme/app_colors.dart`)

| Token                          | Light hex   | Usage                                            |
|--------------------------------|-------------|--------------------------------------------------|
| `primary`                      | `#000000`   | Primary buttons (Midnight Navy fallback `#0F172A`) |
| `primaryContainer`             | `#131B2E`   | Filled chips, sticky CTAs                         |
| `onPrimary`                    | `#FFFFFF`   | Text on primary                                   |
| `secondary`                    | `#505F76`   | Secondary text, icons                             |
| `secondaryContainer`           | `#D0E1FB`   | Tag/chip background                               |
| `onSecondaryContainer`         | `#54647A`   | Chip text                                         |
| `tertiary` / `tertiaryContainer` | `#000000` / `#271901` | Premium accent (Espresso Brown)        |
| `surface` / `background`       | `#F7F9FB`   | Ghost White canvas                                |
| `surfaceContainerLowest`       | `#FFFFFF`   | Card background (Level 1)                         |
| `surfaceContainer`             | `#ECEEF0`   | Subtle section background                         |
| `surfaceContainerHigh`         | `#E6E8EA`   | Hover/pressed surface                             |
| `onSurface`                    | `#191C1E`   | Primary text                                      |
| `onSurfaceVariant`             | `#45464D`   | Secondary text                                    |
| `outline`                      | `#76777D`   | Borders                                           |
| `outlineVariant`               | `#C6C6CD`   | Dividers, ghost borders                           |
| `error` / `onError`            | `#BA1A1A` / `#FFFFFF` | Danger states                            |
| `errorContainer`               | `#FFDAD6`   | Error chip / banner                               |
| `success` (custom)             | `#138A36`   | Approved / completed status chip                  |
| `warning` (custom)             | `#A66200`   | Pending / delivered status chip                   |
| `info` (custom)                | `#1E5BB8`   | In-progress status chip                           |

> Dark mode: deferred to v1.1; tokens already mirror Material You so `ColorScheme.fromSeed` can derive a dark scheme later.

### 2.2 Typography (`core/theme/app_typography.dart`)
Single family **Inter** (loaded via `google_fonts` then bundled in `assets/fonts/` for offline). Map directly to `TextTheme`:

| Token       | Size | Weight | Line | Letter spacing |
|-------------|-----:|-------:|-----:|---------------:|
| `display`   | 48   | 700    | 1.10 | -0.02em        |
| `h1`        | 36   | 700    | 1.20 | -0.02em        |
| `h2`        | 30   | 600    | 1.30 | -0.01em        |
| `h3`        | 24   | 600    | 1.40 | -0.01em        |
| `bodyLg`    | 18   | 400    | 1.60 |  0             |
| `bodyMd`    | 16   | 400    | 1.60 |  0             |
| `bodySm`    | 14   | 400    | 1.50 |  0             |
| `labelMd`   | 14   | 600    | 1.00 |  0.02em        |
| `labelSm`   | 12   | 600    | 1.00 |  0.04em        |

### 2.3 Shape (`core/theme/app_shape.dart`)
- Buttons / inputs: `BorderRadius.circular(4)` (Material `RoundedRectangleBorder`).
- Cards: `BorderRadius.circular(8)` (default) or `12` for marketplace cards.
- Bottom sheets / modals: top `16`.
- Pills / status chips: `999` (full).

### 2.4 Spacing (`core/theme/app_spacing.dart`)
`xs=4`, `sm=8`, `md=16`, `lg=24`, `xl=40`, `xxl=64`. Expose via `const`s and a `Gap(AppSpacing.md)` helper.

### 2.5 Elevation
- Level 0 (canvas): no shadow.
- Level 1 (cards): 1px `outlineVariant` border + `BoxShadow(blurRadius: 12, offset: 0,2, color: Colors.black.withOpacity(0.06))`.
- Level 2 (modals/dropdowns): blur 24, alpha 0.10.

### 2.6 Component library (one widget per token)
All from Stitch screens; built once in `core/theme/components/`:

| Widget                    | Purpose                                                         |
|---------------------------|-----------------------------------------------------------------|
| `AppButton.primary`       | Midnight-navy filled, `labelMd` text, 48dp height               |
| `AppButton.secondary`     | Outlined, 1px outline, navy text                                |
| `AppButton.tertiary`      | Text-only, espresso color, used inline                          |
| `AppTextField`            | Label above, 1px outline, focused = navy + 2px glow             |
| `AppPasswordField`        | + show/hide toggle                                              |
| `AppCard`                 | White surface, 1px ghost border, 8 radius, slot child           |
| `AppSectionHeader`        | h3 + optional trailing action                                   |
| `AppStatusChip`           | Maps to `open/in-progress/completed/cancelled/rejected/pending/delevired/approved` |
| `AppBadge`                | Numeric (notifications) or boolean (verified)                   |
| `AppAvatar`               | Networked image + fallback initials + verified mark slot        |
| `AppMilestoneStep`        | Vertical stepper line + status node + amount                    |
| `AppMoneyText`            | `intl.NumberFormat.simpleCurrency` formatted                    |
| `AppEmptyState`           | Icon + title + body + optional CTA                              |
| `AppErrorState`           | + retry                                                         |
| `AppLoader` / `AppShimmer`| Skeletons sized to the eventual content                         |
| `AppBottomSheet.show`     | Native modal with grabber, padding `lg`                          |
| `AppDialog.confirm`       | Title + body + cancel/confirm with destructive variant          |
| `AppFilePickerTile`       | Single-file picker (used for milestone ZIP)                     |
| `ChatBubble`              | Sent/received variants with timestamp + seen tick               |
| `ChatTypingIndicator`     | 3-dot animated dots                                             |
| `TransactionRow`          | icon (charge/transfer/withdraw) + title + signed amount         |
| `NotificationRow`         | unread dot + title + relative time + optional thumbnail         |

> A **Storybook-style preview screen** (`/dev/components`) gated by `kDebugMode` renders every component for design QA.

---

## 3. Screen Map

> 14 screens are already designed in Stitch (`stitch_wazzfly_marketplace_app_ui_ux.zip`).
> Missing screens are listed and planned; each will be generated through the **`user-stitch` MCP** with `generate_screen_from_text` and persisted into the project before implementation.

### 3.1 Screens already provided by Stitch

| #  | Screen                          | Stitch ID                                | Role(s)                | File path inside zip                         |
|----|---------------------------------|------------------------------------------|------------------------|----------------------------------------------|
| 1  | Splash Screen                   | `c75c562090d34fcda7532a2ff1d77dad`       | shared                 | `splash_screen/`                             |
| 2  | Onboarding                      | `bf35069354ad4c99a6658cdab12ac24b`       | shared                 | `onboarding/`                                |
| 3  | Login                           | `b6b106eb29f84d9c8d38b887ce0230b8`       | shared                 | `login/`                                     |
| 4  | Register (Role Selection)       | `aee38fc26d9d4a0db4fdf56020b0efba`       | shared                 | `register_role_selection/`                   |
| 5  | Client Dashboard                | `dd149c11d09b49dba77db879a9a2a29c`       | client                 | `client_dashboard/`                          |
| 6  | Freelancer Dashboard            | `e91551db4b7747d88842a57ab568a30d`       | freelancer             | `freelancer_dashboard/`                      |
| 7  | Create Project (Details)        | `136a87b7c37b4fadb64355aa26371354`       | client                 | `create_project_details/`                    |
| 8  | Milestone Review                | `88682e51c79a4038ba0decbcfb97bfdb`       | client                 | `milestone_review/`                          |
| 9  | Milestone Delivery              | `2195ae1ed8c74418adaa121328880911`       | freelancer             | `milestone_delivery/`                        |
| 10 | Public Profile (Freelancer)     | `ab4a29eb222345e3a6cba8f38baf8621`       | shared                 | `public_profile_freelancer/`                 |
| 11 | Chat Room                       | `7192300c7c1c40c18479184b61ba88c7`       | shared                 | `chat_room/`                                 |
| 12 | Notifications Center            | `9eb098c039b34107911032758661b35a`       | shared                 | `notifications_center/`                      |
| 13 | Support Tickets & Thread        | `571c5c75a689488dab645c195e76381c`       | shared                 | `support_tickets_thread/`                    |
| 14 | Client Wallet & Transactions    | `443f69ea22444ad3aad962cacc09dd42`       | client                 | `client_wallet_transactions/`                |
| 15 | Freelancer Withdraw (Wallet)    | `dd6a6a1dc83e41cebaa7c9c9a649a80a`       | freelancer             | `freelancer_withdraw_wallet/`                |

### 3.2 Screens to generate (Stitch MCP) before/during implementation

| #  | Screen                                    | Role(s)            | Generation prompt summary |
|----|-------------------------------------------|--------------------|---------------------------|
| 16 | Register form (after role)                | shared             | Email/password/phone/country fields; for client → toggle "I represent an organization" + 3 org fields. |
| 17 | Forgot/Reset password                     | shared             | Old password + new password (per backend `Update Password`). |
| 18 | Browse Projects (open list)               | freelancer         | Filterable list of `status=open` projects with budget chips. |
| 19 | My Projects (list + filter tabs)          | client + freelancer | Tabs: All / Open / In-Progress / Completed / Cancelled / Rejected. |
| 20 | Project Details (full)                    | shared             | Hero image, title, status, budget breakdown, milestones timeline, attachments, freelancer card, client card, action bar (role-aware). |
| 21 | Assign Freelancer                         | client             | Search/select freelancer → confirm. |
| 22 | Charge Wallet                             | client             | Amount input + tax preview (`realPaidAmount`) + "Continue to MyFatoorah". |
| 23 | Charge result screen                      | client             | Success / failure handling for in-app browser callback. |
| 24 | Bank list / Add bank                      | freelancer         | List existing banks + form for `title/cardName/cardnumber/expireDate/accountNumber`. |
| 25 | Withdraw confirmation                     | freelancer         | Amount + selected bank + confirm dialog. |
| 26 | Transaction details                       | shared             | One transaction full view (linked project, counter-party, meta). |
| 27 | Notification details / redirect bridge    | shared             | Loading screen that resolves `linkRef`+`linkId` and navigates. |
| 28 | Create Ticket                             | client + freelancer | Type chooser (refund/scam), title, description, attachments. |
| 29 | Reviews list (on a profile)               | shared             | Aggregated star + paginated reviews. |
| 30 | Write review                              | client             | 1–5 stars + title + description + optional project link. |
| 31 | Connects (client only)                    | client             | List of saved freelancers (add/remove). |
| 32 | Edit Profile (me)                         | shared             | Sectioned form: contact, country, organization (client) or skills/certificates/projects (freelancer). |
| 33 | Skills editor (freelancer)                | freelancer         | Tag input with chip suggestions. |
| 34 | Certificates editor (freelancer)          | freelancer         | List + add (image/file + title + issuer + dates). |
| 35 | Settings / Account                        | shared             | Language, change password, logout, app info. |
| 36 | Chats list                                | shared             | Last-message rows + unread counts + search. |
| 37 | Profile completeness alert (banner+modal) | freelancer         | Inline banner + first-time modal CTA. |
| 38 | Network/empty/error placeholders          | shared             | Standardized illustrations. |

> **MCP plan:** During Phase 3 (UI scaffolding) we run `user-stitch.generate_screen_from_text` on this Stitch project (`projects/8344840420861022289`) for each missing screen, then `get_screen` to fetch HTML/screenshot, save assets to `Mobile-app/design/<screen>/`, and re-implement in Flutter. If a Stitch screen needs a tweak, we use `edit_screens` (preserves the design system) before re-pulling.

### 3.3 Mandatory state variants for every screen
For each screen, we ship explicit handling of:
1. **Loading** — skeleton (preferred) or `AppLoader` overlay.
2. **Empty** — `AppEmptyState` with action.
3. **Error** — `AppErrorState` with retry.
4. **Validation** — inline field errors + form-level summary.
5. **Success** — toast/snack/inline + navigation.
6. **Confirmation** — `AppDialog.confirm` for destructive/critical.
7. **Offline banner** — when `connectivity_plus` reports no network.

---

## 4. Navigation & Role-based Routing

**Library:** `go_router` (declarative, deep-link friendly).

```
/                       → splash (decides next route)
/onboarding             → onboarding carousel (first-run only)
/auth/login
/auth/register          → role chooser
/auth/register/form     → role-specific form
/auth/forgot            → reset password

/client/                → ShellRoute with bottom nav (Home, Projects, Wallet, Chats, Profile)
   home, projects, projects/:id, projects/new, projects/:id/assign,
   projects/:id/milestones/:mid/review,
   wallet, wallet/charge, wallet/transactions/:tid,
   chats, chats/:id,
   notifications, notifications/:id,
   tickets, tickets/new, tickets/:id,
   reviews/new?target=...,
   profile, profile/edit, profile/connects,
   users/:id (public), settings, settings/password, settings/language

/freelancer/            → ShellRoute with bottom nav (Home, Projects, Wallet, Chats, Profile)
   home, projects, projects/:id,
   projects/:id/milestones/:mid/deliver,
   wallet, wallet/withdraw, wallet/transactions/:tid,
   banks, banks/new, banks/:id,
   chats, chats/:id, notifications, notifications/:id,
   tickets, tickets/new, tickets/:id,
   profile, profile/edit, profile/skills, profile/certificates,
   users/:id, settings, settings/password, settings/language
```

**Guards (`router/guards.dart`):**
- `authGuard` → if no token, redirect to `/auth/login` (preserve target via `?next=`).
- `roleGuard(role)` → redirect to the user's own role shell if mismatched.
- `walletGuard(minBalance)` → on `projects/new` blocks if `wallet < total` and pushes `wallet/charge`.
- `onboardingGuard` → first-run only via `prefs`.

**Deep links:**
- `wazzfly://users/<id>` → public profile (used by "Share profile" rule §1.8 of features).
- `wazzfly://projects/<id>` → project details.
- Notifications use `linkRef` + `linkId` to compose target route.

---

## 5. API Layer (Dio)

**Config (`core/network/dio_client.dart`):**
- `baseUrl` from env: `dev=http://10.0.2.2:3000` (Android emu) / `http://localhost:3000` (iOS sim) / `staging=https://api-stg.wazzfly...` / `prod=https://api.wazzfly...`.
- Default timeout 20s, response type JSON.
- Headers: `Content-Type: application/json`, `Accept-Language: <locale>`.

**Interceptors (in order):**
1. `AuthInterceptor` — adds `Authorization: Bearer <token>` when present (skipped for `auth/*` and the MyFatoorah confirm callback).
2. `LocaleInterceptor` — sets `Accept-Language`.
3. `LoggingInterceptor` — only in `kDebugMode`, redacts auth header and password fields.
4. `ErrorInterceptor` — maps non-2xx to `ApiException(code, message, fieldErrors?)`. On `401` triggers `authProvider.logout()`.
5. `RetryInterceptor` — 1 retry with backoff for `GET`s on `connection`/`5xx` errors.

**Response envelope:** every backend route follows `ApiResponse<T> = { status, message, data }`. Modeled in `shared/models/api_response.dart`. Pagination uses `Paginated<T> = { items, page, limit, total, totalPages }` (mapped from backend `apiFeatures` output).

**API surface (mirrors `postman-collection.json` 1:1):**

```
core/constants/api_paths.dart
─────────────────────────────────────────────────────
AUTH        POST  /auth/register
            POST  /auth/login
            POST  /auth/logout
            POST  /auth/reset-password   (alias of update password)

USER        GET   /user                 (list)
            GET   /user/me              (current profile)         ← convenience alias
            GET   /user/:id             (public)
            POST  /user                 (admin only — not used in mobile)
            PUT   /user/:id             (edit profile)
            DELETE /user/:id            (delete me)

PROJECT     GET   /project              (list, supports query system)
            GET   /project/:id
            POST  /project              (client only)
            PUT   /project/:id
            DELETE /project/:id
            POST  /project/assign-freelancer
            POST  /project/accept-assignment
            POST  /project/reject-assignment
            POST  /project/deliver-milestone
            POST  /project/approve-milestone
            POST  /project/reject-milestone

CHAT        GET   /chat
            GET   /chat/:id
            POST  /chat                (open or return existing)
            POST  /chat/:id/message    (REST fallback when socket offline)
            PUT   /chat/:id
            DELETE /chat/:id

NOTIFY      GET   /notification
            GET   /notification/:id
            PUT   /notification/:id
            DELETE /notification/:id
            POST  /notification/mark-all-read
            POST  /notification/:id/read

TICKETS     GET   /tickets
            GET   /tickets/:id
            POST  /tickets
            PUT   /tickets/:id
            DELETE /tickets/:id
            POST  /tickets/add-message

TRANSACT    GET   /transactions
            GET   /transactions/:id

BANK        GET   /bank
            GET   /bank/:id
            POST  /bank
            PUT   /bank/:id
            DELETE /bank/:id

PAYMENT     POST  /payment/charge-wallet
            GET   /payment/charge-wallet/confirm?paymentId=...   (callback url for WebView)
            GET   /payment, /payment/:id
            POST  /payment/withdraw

REVIEWS     GET   /reviews
            GET   /reviews/:id
            POST  /reviews
            PUT   /reviews/:id
            DELETE /reviews/:id

SETTINGS    GET   /settings              (read clientTax/freelancerTax for previews)
DASHBOARD   POST  /settings/dashboard-metrics  (admin only — NOT used in mobile)

UPLOAD      POST  /upload                (multipart/form-data)
            POST  /upload/many
```

> Each module gets a `<name>RemoteDS` that exposes typed methods returning `Result<Entity>` after parsing. Repositories convert DTOs ↔ Entities.

### 5.1 Built-in query helpers
Wrap the backend's query system once in `core/network/query_builder.dart`:

```dart
Q().limit(10).page(1)
   .populate([Pop('freelancer','name email')])
   .fields(['title','status'])
   .searchBy('title','design')
   .where('status','open')
   .gt('Budget', 100)
   .sort('-createdAt')
   .toMap();   // → query map for Dio
```

### 5.2 File uploads
- Single endpoint: `POST /upload` (multipart). Returns `{ url }`.
- For milestone delivery (ZIP only): `file_picker` (`type: FileType.custom, allowedExtensions: ['zip']`) → upload → call `/project/deliver-milestone` with returned URL.
- For project images: `image_picker` (multiple) → loop `/upload/many` → set `images[]` on create.
- Progress UI via `dio` `onSendProgress`.

---

## 6. Realtime — Socket.IO

**Library:** `socket_io_client: ^2.0.3+1` (matches backend `socket.io ^4.x`).

**Singleton (`core/socket/socket_client.dart`):**
- Connect after login: `io(baseUrl, OptionBuilder().setTransports(['websocket']).setAuth({'token': token}).build())`.
- Path from env: `SOCKET_PATH=/socket.io`.
- Auto-reconnect with exponential backoff.
- Lifecycle: connect on `authProvider` token present; disconnect on logout / app kill.

**Events** (mirror backend `plan.md` §7):

| Event              | Direction | Payload                                      | Handler |
|--------------------|-----------|----------------------------------------------|---------|
| `chat:join`        | C → S     | `{ chatId }`                                 | join `chat:<id>` room when entering room screen |
| `chat:leave`       | C → S     | `{ chatId }`                                 | leave on dispose |
| `chat:message`     | C ↔ S     | `{ chatId, text?, attachments? }` ↔ `MessageOBJ` | append to local cache + scroll |
| `chat:typing`      | C ↔ S     | `{ chatId, isTyping }`                       | toggle `ChatTypingIndicator` |
| `chat:seen`        | C ↔ S     | `{ chatId, messageId }`                      | update `seenAt` |
| `notify:created`   | S → C     | `Notification`                               | bump unread count + toast (foreground) |

**Optimistic UI:** outgoing messages are added with `pending` state, then reconciled on server ack (`tempId` echoed back).

---

## 7. Authentication & Session

**Storage:** token + cached `me` blob in `flutter_secure_storage` (Android: `EncryptedSharedPreferences`; iOS: Keychain).

**Flow:**
1. Splash → read token → if present, hit `GET /user/me`. If 200 → route to `/<role>/home`. If 401 → wipe and `/auth/login`.
2. Login (`POST /auth/login`) → save token + user → connect socket → route by `user.type`.
3. Register: 2-step flow.
   - Step 1: choose role → push `register/form?role=client|freelancer`.
   - Step 2: submit form. For client, conditional fields `isOrganization` + `organizationName/Address/Mail`.
4. Logout: `POST /auth/logout` (best-effort) → clear storage → disconnect socket → reset providers → `/auth/login`.
5. Reset password: from Settings → "Change password" → `POST /auth/reset-password` body `{ oldPassword, newPassword }`.

> Token has **no expiration** (per backend rules). The only invalidation paths are 401 from server and explicit logout.

---

## 8. Wallet & Payments UX

### 8.1 Charge wallet (client)
1. Wallet screen header card shows current balance (`AppMoneyText`).
2. Tap **Charge** → `wallet/charge` screen.
3. Enter `amount` → live preview computes `realPaidAmount = amount + amount * clientTax / 100` (clientTax pulled once from `GET /settings`).
4. Tap **Continue** → `POST /payment/charge-wallet` → backend returns `{ paymentUrl, paymentId, realPaidAmount }`.
5. Open `paymentUrl` in `flutter_inappwebview` (in-app browser; we own the navigation).
6. Listen for redirect to `/payment/charge-wallet/confirm?paymentId=...` → close webview → call `GET /payment/charge-wallet/confirm?paymentId=...` to confirm → refresh wallet & transactions.
7. Show success/failure screen.

### 8.2 Withdraw (freelancer)
1. Wallet screen → **Withdraw**.
2. Choose source bank (saved list from `GET /bank`) or **Add bank** (push `banks/new`).
3. Enter amount (validate ≤ wallet).
4. Confirm dialog → `POST /payment/withdraw` `{ amount, bankId }`.
5. Refresh wallet + transactions; show success.

### 8.3 Wallet enforcement on project create
- `walletGuard` on `projects/new` → if `wallet < computedTotal` (Budget for fixed; `totalHours * hourlyRate` for hourly) show modal: "Insufficient balance — Charge wallet" → push `wallet/charge` with prefilled `amount = total - wallet`.

### 8.4 Project lifecycle (client view)
- Create draft (status defaulted server-side to `open`) → on freelancer assignment client gets notification.
- On milestone delivered → `Milestone Review` screen offers **Approve** (transfers funds) / **Reject** (requires reason via bottom sheet).
- All wallet effects refresh `walletProvider` and `transactionsProvider`.

### 8.5 Project lifecycle (freelancer view)
- Browse open projects → open Project Details → `Accept` / `Reject` bottom sheet (confirm).
- Accept → status `in-progress`, deposit credits visible immediately.
- Per milestone → **Deliver** screen → pick single ZIP (validated by extension + size ≤ 200MB) → upload → `POST /project/deliver-milestone`.

### 8.6 Money formatting
`AppMoneyText` uses `intl.NumberFormat.simpleCurrency(locale: ..., name: 'USD')` (canonical currency from `settings.currency` if present, default USD).

---

## 9. Chat UX

- `chats` list pulls `GET /chat` paginated with `populate=[{path:'participants', select:'name avatar type'}]`. Sort by `messages[-1].createdAt` (server side via `sort=-updatedAt`).
- Opening a chat:
  1. Push `/<role>/chats/:id`.
  2. Fetch `GET /chat/:id?populate=[{path:'messages.sender',select:'name'}]`.
  3. Emit `chat:join`.
  4. Subscribe to `chat:message` and `chat:typing`.
- Sending:
  1. Optimistic `MessageOBJ` with `tempId` and `status: pending`.
  2. Emit `chat:message`. On ack, replace tempId with server `_id`.
  3. If socket disconnected → fall back to `POST /chat/:id/message` (REST).
- Typing: throttle `chat:typing` to 1 emit / 2s while text changes; cancel after 3s of inactivity.
- Attachments: file picker → upload → emit `chat:message` with `attachments: [{url, name, mime, size}]`.
- Block: backend rule says blocking does **not** prevent chat — surface a "Blocked user" badge but keep chat usable.

---

## 10. Notifications UX

- `notifications` list: `GET /notification?sort=-createdAt&limit=20&page=...` infinite scroll.
- Unread badge in app bar uses `GET /notification?isRead=false&limit=1` count from response meta.
- Realtime: `notify:created` Socket event prepends to list and bumps badge.
- Tap behavior:
  - Mark read: `POST /notification/:id/read` (optimistic).
  - Resolve `linkRef` → route map:
    - `project` → `/<role>/projects/<linkId>`.
    - `ticket` → `/<role>/tickets/<linkId>`.
    - `chat` → `/<role>/chats/<linkId>`.
    - `transaction` → `/<role>/wallet/transactions/<linkId>`.
- Bulk: "Mark all read" → `POST /notification/mark-all-read`.
- Swipe-to-delete → `DELETE /notification/:id`.

---

## 11. Tickets UX

- List: tabs `All` / `Pending` / `Closed`. Filter by `type` (`refund` for clients, `scam` for freelancers; auto-set on create).
- Create: bottom sheet form → `POST /tickets`. Validates `title`, `description`, optional `project`, attachments (uploaded first).
- Thread (Stitch screen 13): chronological messages between user + admin, with `isNewMessage` indicator.
- Send reply: `POST /tickets/add-message` `{ text, attachments? }`.
- Status: `pending` / `closed`. Closed tickets are read-only.

---

## 12. Reviews UX

- Display: in `Public Profile` → "Reviews" section pulls `GET /reviews?user=<id>&populate=[{path:'reviewer','name'}]` with star aggregate computed locally (or via backend if exposed).
- Write (client only): from a completed project's footer → `reviews/new?target=<userId>&project=<projectId>`. Fields: stars (1–5), title, description.
- Edit/Delete own reviews via `PUT/DELETE /reviews/:id`.

---

## 13. Profile & Connects

- `profile` (me): role-aware sections.
  - **All:** avatar, name, email, phone, country, wallet card, change password, language, logout.
  - **Client:** organization block (`isOrganization` toggle + 3 fields), `connects` shortcut.
  - **Freelancer:** completeness banner if `skills.length == 0 || projects.length == 0 || certificates.length == 0`. Sections: Skills, Projects (portfolio entries — embedded `projectOBJ`, not project collection), Certificates.
- `users/:id` (public): hides password and any field server marks sensitive. Hosts a "Message" CTA → `POST /chat` then push room. "Add to connects" CTA for clients → `PUT /user/<myId>` to push id into `connects[]`.
- Share profile: `share_plus` → `wazzfly://users/<id>` with web fallback URL once a landing page exists.

---

## 14. Internationalization (i18n)

- `easy_localization` with `assets/translations/{en,ar}.json`.
- RTL handling: `Directionality` auto from locale; mirror layouts where needed (chat bubbles, milestone steppers).
- Backend already exposes `Accept-Language` based content via `translation/`; we forward the device locale through `LocaleInterceptor`.
- Currency/date formatting via `intl` keyed off `context.locale`.

---

## 15. Accessibility

- All interactive widgets wrapped with `Semantics` labels; min hit area 48dp.
- Color-contrast verified ≥ 4.5:1 (the navy palette already passes).
- Dynamic type honored by using `TextTheme` everywhere (no hard-coded font sizes).
- Focus order in forms top-to-bottom; `TextInputAction.next` chains.
- VoiceOver / TalkBack QA pass before each release.

---

## 16. Error & Offline Strategy

- Global error boundary in `bootstrap.dart` catches unhandled exceptions → log + crash banner.
- `connectivity_plus` exposes a stream → `connectivityProvider` → red banner on app shell when offline.
- Each `AsyncNotifier` exposes `Result<T>`; UI renders skeleton → data | error.
- Retry policy: GETs auto-retry once; mutations show explicit retry button.
- Snackbars for transient errors; bottom sheets for actionable errors.

---

## 17. Security

- Token in Keychain/EncryptedSharedPrefs only; never in logs.
- Strip auth header from log interceptor.
- HTTP only on `dev`; staging/prod enforce HTTPS via `dio` and `network_security_config`.
- Certificate pinning planned for v1.1 (using `dio_certificate_pinning`).
- Don't accept untrusted in-app webview URLs except known MyFatoorah hosts and our backend callback.
- No PII in analytics until consent screen exists.

---

## 18. Telemetry & Logging

- `logger` package for dev console output.
- Optional crash + analytics: Sentry (`sentry_flutter`) gated by env. **No** PII payloads (only `userId`).
- Network breadcrumbs from Dio interceptor.

---

## 19. Testing Strategy

| Layer            | Tool                      | Target coverage |
|------------------|---------------------------|-----------------|
| Pure Dart utils  | `test`                    | 90%             |
| Repositories     | `test` + `mocktail`       | 80%             |
| Notifiers        | `riverpod_test`           | 70%             |
| Widgets/screens  | `flutter_test` + `golden_toolkit` | critical screens (auth, dashboards, charge wallet, milestone review, milestone deliver) |
| E2E              | `patrol` or `integration_test` | Login → create project → assign → accept → deliver → approve flow |

CI runs `flutter analyze`, `dart format --set-exit-if-changed`, `flutter test`, and golden comparisons on every PR.

---

## 20. Tooling, Lint, CI

- `flutter_lints` + custom rules (no print, prefer single quotes, sort imports).
- Pre-commit hook (`lefthook` or `husky` via `melos`): format, analyze.
- GitHub Actions workflow:
  1. `flutter pub get`
  2. `dart format --set-exit-if-changed .`
  3. `flutter analyze`
  4. `flutter test --coverage`
  5. Build APK (debug) artifact for PRs; AAB + IPA for release tags (Fastlane in v1.1).

---

## 21. Environments & Build Flavors

`flutter_flavorizr` (or manual `--dart-define`):

| Flavor   | App ID                           | API base                   | Display name |
|----------|----------------------------------|----------------------------|--------------|
| dev      | `fly.wazz.app.dev`               | `http://10.0.2.2:3000`     | Wazzfly Dev  |
| staging  | `fly.wazz.app.staging`           | `https://api-stg.wazzfly`  | Wazzfly Stg  |
| prod     | `fly.wazz.app`                   | `https://api.wazzfly`      | Wazzfly      |

Run examples:
```
flutter run --flavor dev    -t lib/main_dev.dart
flutter run --flavor stg    -t lib/main_stg.dart
flutter run --flavor prod   -t lib/main_prod.dart
```

---

## 22. Dependencies (target versions, pin in pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter
  # state
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.3.5
  # routing
  go_router: ^14.6.2
  # network
  dio: ^5.7.0
  pretty_dio_logger: ^1.4.0
  connectivity_plus: ^6.1.0
  # realtime
  socket_io_client: ^2.0.3+1
  # storage
  flutter_secure_storage: ^9.2.2
  shared_preferences: ^2.3.3
  # models
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0
  # ui
  google_fonts: ^6.2.1
  cached_network_image: ^3.4.1
  shimmer: ^3.0.0
  flutter_svg: ^2.0.10+1
  share_plus: ^10.1.2
  # forms / files
  reactive_forms: ^17.0.1
  file_picker: ^8.1.4
  image_picker: ^1.1.2
  # webview (MyFatoorah)
  flutter_inappwebview: ^6.1.5
  # i18n / dates / money
  easy_localization: ^3.0.7
  intl: ^0.19.0
  # logging
  logger: ^2.4.0
  sentry_flutter: ^8.10.1   # optional
dev_dependencies:
  build_runner: ^2.4.13
  freezed: ^2.5.7
  json_serializable: ^6.8.0
  riverpod_generator: ^2.6.3
  flutter_lints: ^5.0.0
  mocktail: ^1.0.4
  golden_toolkit: ^0.15.0
  patrol: ^3.13.0           # optional
  flutter_flavorizr: ^2.2.3 # optional
```

> Always pin and check Pub for the latest stable when running `flutter pub upgrade`.

---

## 23. Phased Delivery

> Each phase ends with a runnable build + smoke-tested flows + updated screenshots in `Mobile-app/docs/`.

### Phase 0 — Bootstrap (1 day)
- [ ] `flutter create` with `--org fly.wazz`, set min iOS 13, min Android SDK 23.
- [ ] Add dependencies (§22). Run `build_runner`.
- [ ] Add `flutter_flavorizr` flavors + `main_dev/stg/prod.dart`.
- [ ] Set up theme (`AppColors/Typography/Shape/Spacing`) from §2.
- [ ] Add Inter via `google_fonts` (and bundle for offline).
- [ ] Add `core/` skeleton: `dio_client`, `secure_storage`, `app_router`, `socket_client` stubs.
- [ ] CI: format + analyze + test.

### Phase 1 — Design system + Storybook (2 days)
- [ ] Implement every component in §2.6.
- [ ] Build `/dev/components` showcase (kDebugMode only).
- [ ] Golden tests for primary buttons, status chips, cards, milestone step.

### Phase 2 — Auth + onboarding (2 days)
- [ ] Splash routing logic.
- [ ] Onboarding (3 slides, persisted dismiss).
- [ ] Login screen + form validation.
- [ ] Register (role chooser → form). Conditional client organization fields.
- [ ] Reset password screen.
- [ ] `authController` + secure storage + auto-login on cold start.
- [ ] Connect socket on login.

### Phase 3 — Shells + missing-screen generation (2 days)
- [ ] ShellRoute with bottom nav for client and freelancer (5 tabs each).
- [ ] App bar with notifications badge.
- [ ] Run **`user-stitch.generate_screen_from_text`** for screens listed in §3.2 against project `8344840420861022289`. Save HTML+screenshot to `Mobile-app/design/`.
- [ ] Wire empty placeholder routes for every screen in §3 so navigation graph compiles.

### Phase 4 — Profile & Connects (2 days)
- [ ] Public profile (Stitch screen 10 implementation).
- [ ] Profile (me) screen + edit form.
- [ ] Skills + Certificates editors (freelancer).
- [ ] Organization editor (client).
- [ ] Connects list + add/remove.
- [ ] Profile completeness banner + CTAs.
- [ ] Share profile via `share_plus`.

### Phase 5 — Projects: list, details, create (3 days)
- [ ] My Projects list with status tabs (client + freelancer share UI but different filters).
- [ ] Browse open projects (freelancer only).
- [ ] Project Details screen with role-aware actions: client (assign, edit, delete, milestone review) vs freelancer (accept/reject, deliver milestone).
- [ ] Multi-step Create Project flow (Stitch screen 7 implementation): Basics → Type/Budget → Milestones → Review → Submit.
  - Wallet guard before submit.
- [ ] Assign Freelancer screen (search/select + confirm).

### Phase 6 — Milestones (2 days)
- [ ] Milestone Review screen (client) — approve/reject with reason.
- [ ] Milestone Delivery screen (freelancer) — single ZIP picker + upload + submit.
- [ ] Status chips for every milestone state (`pending`, `delevired`, `approved`, `completed`, `rejected`).
- [ ] Notifications fired by backend reflected in app via `notify:created`.

### Phase 7 — Wallet, charge, withdraw, transactions (3 days)
- [ ] Wallet screen (client): balance card, charge CTA, transactions list (filterable by `type`).
- [ ] Wallet screen (freelancer): balance card, withdraw CTA, transactions.
- [ ] Charge wallet flow with tax preview + MyFatoorah WebView + confirm.
- [ ] Bank list + add/edit/delete (freelancer).
- [ ] Withdraw flow with confirmation dialog.
- [ ] Transaction details screen.

### Phase 8 — Chat (2 days)
- [ ] Chats list (REST + relative timestamps + unread).
- [ ] Chat Room (Stitch screen 11) with Socket.IO integration.
- [ ] Typing indicator + seen receipts.
- [ ] Attachment send (image/file).
- [ ] REST fallback when socket offline.

### Phase 9 — Notifications + Tickets (2 days)
- [ ] Notifications Center (Stitch screen 12) — infinite scroll, mark read, redirect.
- [ ] Realtime new-notification handling.
- [ ] Tickets list + create + thread (Stitch screen 13).
- [ ] Reply via `add-message`.

### Phase 10 — Reviews (1 day)
- [ ] Reviews list on profile + aggregate stars.
- [ ] Write review screen (client only).
- [ ] Edit / delete own reviews.

### Phase 11 — Polish, accessibility, i18n, telemetry (2 days)
- [ ] Audit all screens for the 7 mandatory states (§3.3).
- [ ] Accessibility pass (TalkBack/VoiceOver).
- [ ] AR translation pass + RTL QA.
- [ ] Sentry integration (opt-in).
- [ ] Empty/error illustration assets.

### Phase 12 — Hardening & build prep (2 days)
- [ ] App icons + splash assets per flavor (`flutter_native_splash`, `flutter_launcher_icons`).
- [ ] Permissions copy (camera, photos, files) for iOS Info.plist + Android manifest.
- [ ] App store metadata (screenshots from `golden_toolkit` runs).
- [ ] Build flavored release APK + AAB + IPA. Sign + upload to Play Internal / TestFlight.

---

## 24. Definition of Done (per screen / feature)

A screen is DONE only when ALL apply:
- [ ] Matches Stitch design at component, color, spacing, typography level.
- [ ] All 7 states implemented (loading, empty, error, validation, success, confirmation, offline).
- [ ] Wired to the correct API endpoint(s) from `postman-collection.json`.
- [ ] Role-guarded if applicable.
- [ ] Realtime updates wired where backend emits Socket events.
- [ ] Unit + widget tests for the controller and the critical UI states.
- [ ] Strings localized (en + ar).
- [ ] Accessibility labels in place.
- [ ] No analyzer warnings; coverage ≥ feature target (§19).
- [ ] Manual smoke run on iPhone simulator + Android emulator.
- [ ] Screenshot added to `Mobile-app/docs/screens/<name>.png`.

---

## 25. Mapping — Backend endpoint → Mobile screen / use-case

| Backend endpoint                         | Used by mobile screen / action                      |
|------------------------------------------|-----------------------------------------------------|
| `POST /auth/register`                    | Register form                                       |
| `POST /auth/login`                       | Login                                               |
| `POST /auth/logout`                      | Settings → Logout                                   |
| `POST /auth/reset-password`              | Settings → Change password                          |
| `GET /user/me`                           | Splash, Profile (me), every refresh                 |
| `GET /user/:id`                          | Public Profile                                      |
| `PUT /user/:id`                          | Edit Profile, Connects add/remove                   |
| `GET /project`                           | My Projects, Browse Projects                        |
| `GET /project/:id`                       | Project Details                                     |
| `POST /project`                          | Create Project flow                                 |
| `PUT /project/:id`                       | Edit Project                                        |
| `DELETE /project/:id`                    | Project Details → delete                            |
| `POST /project/assign-freelancer`        | Assign Freelancer                                   |
| `POST /project/accept-assignment`        | Project Details (freelancer) → Accept               |
| `POST /project/reject-assignment`        | Project Details (freelancer) → Reject               |
| `POST /project/deliver-milestone`        | Milestone Delivery                                  |
| `POST /project/approve-milestone`        | Milestone Review → Approve                          |
| `POST /project/reject-milestone`         | Milestone Review → Reject (with reason)             |
| `GET /chat`                              | Chats list                                          |
| `GET /chat/:id`                          | Chat Room (initial fetch)                           |
| `POST /chat`                             | "Message" CTA on Public Profile                     |
| `POST /chat/:id/message`                 | Chat Room (REST fallback)                           |
| `GET /notification`                      | Notifications Center                                |
| `POST /notification/:id/read`            | Tap row                                             |
| `POST /notification/mark-all-read`       | Header "Mark all read"                              |
| `DELETE /notification/:id`               | Swipe to delete                                     |
| `POST /tickets`                          | Create Ticket                                       |
| `GET /tickets`, `GET /tickets/:id`       | Tickets list, Ticket Thread                         |
| `POST /tickets/add-message`              | Ticket Thread reply                                 |
| `GET /transactions`, `/transactions/:id` | Transactions list, Transaction Details              |
| `GET /bank` and CRUD                     | Bank Management (freelancer)                        |
| `POST /payment/charge-wallet`            | Charge Wallet                                       |
| `GET /payment/charge-wallet/confirm`     | WebView callback handler                            |
| `POST /payment/withdraw`                 | Withdraw Confirmation                               |
| `GET /reviews`                           | Reviews list on profile                             |
| `POST /reviews`                          | Write Review                                        |
| `PUT/DELETE /reviews/:id`                | Edit/Delete own review                              |
| `GET /settings`                          | Tax preview on Charge Wallet, currency formatting    |
| `POST /upload`, `POST /upload/many`      | Project images, milestone ZIP, attachments          |

---

## 26. Stitch MCP Workflow (during build)

We use the `user-stitch` MCP server (project `8344840420861022289`) as the design source of truth.

| Step | MCP tool                       | When                                                   |
|------|--------------------------------|--------------------------------------------------------|
| 1    | `get_project`                  | Read latest design tokens before each Phase            |
| 2    | `list_screens`                 | Confirm available screens before implementing          |
| 3    | `get_screen`                   | Pull HTML + screenshot for a screen we are about to build |
| 4    | `generate_screen_from_text`    | Create a missing screen (see list §3.2)                |
| 5    | `edit_screens`                 | Adjust an existing screen (e.g. tweak field set, copy) |
| 6    | `generate_variants`            | Produce empty/error/loading variants for a screen      |
| 7    | `update_design_system` / `apply_design_system` | If brand tweaks happen, sync tokens back |

**Output handling:** for every fetched screen we save:
- `Mobile-app/design/<screen>/screen.png` — screenshot reference.
- `Mobile-app/design/<screen>/code.html` — the Tailwind reference (used only as a measurement aid; we do **not** ship HTML).
- `Mobile-app/design/<screen>/notes.md` — Flutter implementation notes (component map, paddings, edge cases).

---

## 27. Repository Layout

```
Mobile-app/
├── plan.md                       # this file
├── README.md                     # quickstart (run, flavors, env)
├── pubspec.yaml
├── analysis_options.yaml
├── android/                      # native shells
├── ios/
├── lib/                          # see §1
├── test/
├── integration_test/
├── assets/
│   ├── fonts/Inter/              # offline fallback
│   ├── translations/{en,ar}.json
│   ├── images/                   # icons, illustrations
│   └── illustrations/            # empty/error/success
└── design/                       # Stitch references (per §26)
```

---

## 28. Open Questions / Assumptions

- **Currency:** assume single base currency (USD) until backend exposes per-user/multi-currency. Format via `intl`.
- **Token storage:** the spec says "tokens saved in cookies in frontend"; on mobile we use **secure storage** instead and send the bearer header. No cookie store.
- **Profile completeness rule:** trigger when ANY of `skills/projects/certificates` is empty — matches `Docs/AI-project-overview.md` §Profile rule 1.
- **Chat blocking:** UI shows "blocked" badge but never disables sending (per backend rule).
- **Milestone status spelling:** backend uses `"delevired"` (typo) — keep as-is in DTO mappers; expose human-readable label "Delivered".
- **Realtime authoritative source:** server is source of truth; client treats Socket events as cache invalidation cues + optimistic helpers.
- **Push notifications:** intentionally OUT OF SCOPE (DB-only).
- **Admin actions:** never exposed on mobile, even for admin tokens. If an admin logs in we route to a "Use the web dashboard" placeholder.
- **MyFatoorah callback URL:** must whitelist a known host or scheme so the WebView can intercept the redirect without leaving our app.
- **iOS minimum:** 13. **Android minimum:** SDK 23.

> Update this section whenever product clarifies a behavior.

---

## 29. Quick Commands

```bash
# Bootstrap
flutter create --org fly.wazz --platforms=android,ios .
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# Daily dev
flutter run --flavor dev -t lib/main_dev.dart
flutter test
flutter analyze
dart format .

# Code generation
dart run build_runner watch --delete-conflicting-outputs

# i18n
flutter pub run easy_localization:generate -S assets/translations -O lib/l10n
flutter pub run easy_localization:generate -S assets/translations -f keys -O lib/l10n -o locale_keys.g.dart

# Release builds
flutter build apk --release --flavor prod -t lib/main_prod.dart
flutter build appbundle --release --flavor prod -t lib/main_prod.dart
flutter build ipa --release --flavor prod -t lib/main_prod.dart
```

---

**Always:** match Stitch first, then Flutter implementation. Keep this plan in lockstep with `Backend/wazzfly-backend/plan.md` and `postman-collection.json`. Never invent endpoints — extend the backend plan first.
