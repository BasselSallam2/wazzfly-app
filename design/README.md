# Design references

The full "Elite Professionalism" Stitch UI/UX export lives in
`../../ui-ux/app/stitch_wazzfly_marketplace_app_ui_ux.zip` and includes the
following screens (mapped 1:1 to Flutter screens during builds):

| Stitch screen | Flutter screen |
|---|---|
| `splash_screen` | `lib/features/auth/presentation/screens/splash_screen.dart` |
| `onboarding`    | `lib/features/auth/presentation/screens/onboarding_screen.dart` |
| `login`         | `lib/features/auth/presentation/screens/login_screen.dart` |
| `register_role_selection` | `lib/features/auth/presentation/screens/register_role_screen.dart` |
| `client_dashboard` | `lib/features/shells/placeholder_tab.dart` (HomeTab role=client) |
| `freelancer_dashboard` | `lib/features/shells/placeholder_tab.dart` (HomeTab role=freelancer) |
| `create_project_details` | `lib/features/projects/presentation/screens/create_project_screen.dart` |
| `milestone_review` | `lib/features/projects/presentation/screens/milestone_review_screen.dart` |
| `milestone_delivery` | `lib/features/projects/presentation/screens/milestone_delivery_screen.dart` |
| `freelancer_withdraw_wallet` | `lib/features/wallet/presentation/screens/withdraw_screen.dart` |
| `public_profile_freelancer` | `lib/features/profile/presentation/screens/public_profile_screen.dart` |
| `chat_room` | `lib/features/chat/presentation/screens/chat_room_screen.dart` |
| `notifications_center` | `lib/features/notifications/presentation/screens/notifications_screen.dart` |
| `support_tickets_thread` | `lib/features/tickets/presentation/screens/ticket_thread_screen.dart` |
| `client_wallet_transactions` | `lib/features/wallet/presentation/screens/transactions_screen.dart` |

## Critical screens not in the zip

The plan called out 6 screens missing from the original Stitch generation. Per
the risks section, the Stitch generation tool is slow/flaky, so these are
implemented directly in Flutter following the **same** design tokens
(`lib/core/theme/`) used elsewhere — colors, typography, spacing, shape — for
visual consistency with the generated screens.

| Missing screen | Flutter file |
|---|---|
| Charge Wallet | `lib/features/wallet/presentation/screens/charge_wallet_screen.dart` |
| My Projects list | `lib/features/projects/presentation/screens/my_projects_screen.dart` |
| Browse Open Projects | `lib/features/projects/presentation/screens/browse_projects_screen.dart` |
| Project Details | `lib/features/projects/presentation/screens/project_details_screen.dart` |
| Add Bank | `lib/features/wallet/presentation/screens/bank_form_screen.dart` |
| Create Ticket | `lib/features/tickets/presentation/screens/ticket_create_screen.dart` (phase 3) |

These can be regenerated later via `user-stitch.generate_screen_from_text` by
running:

```jsonc
{
  "projectId": "8344840420861022289",
  "deviceType": "MOBILE",
  "prompt": "<see plan.md §3.1 for prompts>"
}
```

…and the output HTML can be saved here under `design/<name>/` for visual
reference. The Flutter implementation does not depend on those generations;
the API contract from `Backend/wazzfly-backend/postman-collection.json` is
the source of truth for behavior.
