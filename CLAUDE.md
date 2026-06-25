# FocusFlow

Flutter app backed by Supabase. Users sign up, complete onboarding, and keep
a daily journal to track focus/habits (streaks, reminders, "biggest
challenge" / "focus areas" fields on the profile).

## Setup

1. Copy `env.example.json` to `env.json` and fill in the Supabase project's
   URL and anon key.
2. Apply the SQL in `supabase/migrations/` to the Supabase project (SQL
   editor), in order.
3. Run with: `flutter run --dart-define-from-file=env.json`

When the schema changes in the Supabase dashboard, add a new file under
`supabase/migrations/` describing the change so this repo stays in sync with
the live database.

## Architecture

Feature-first layout under `lib/features/<feature>/{data,providers,presentation}`:

- `auth/` — login, signup, onboarding screens; `auth_repository.dart` (data);
  `auth_providers.dart` (Riverpod)
- `home/` — `home_screen.dart`
- `journal/` — `journal_repository.dart`, `journal_providers.dart`
- `profile/` — `user_model.dart`, `user_repository.dart`, `user_providers.dart`
- `splash/` — `splash_screen.dart`
- `core/` — `supabase/supabase_client_provider.dart`, `theme/app_theme.dart`,
  `router/app_router.dart`

State management: `flutter_riverpod`. Navigation: `go_router`
(`lib/core/router/app_router.dart`), currently flat (no auth guards yet):
`/splash`, `/login`, `/signup`, `/onboarding`, `/home`.

## Supabase schema (`supabase/migrations/0001_init.sql`)

- `public.users` — id (FK to `auth.users`), name, role, reminder_time,
  streak_count, has_completed_onboarding, notifications_enabled,
  last_notif_date, is_pro, focus_areas, biggest_challenge. RLS: row owner
  only (`auth.uid() = id`).
- `public.journal_entries` — id, user_id (FK), created_at, highlight. RLS:
  full CRUD scoped to `auth.uid() = user_id`.

## Status

As of 2026-06-25, the repo only has one commit ("Initial commit: FocusFlow
Flutter app with Supabase auth/onboarding/journal") on `main`; no other
branches or PRs exist on GitHub. No tests or CI are set up yet. If you were
working on this locally in VS Code and don't see that work here, it likely
wasn't pushed — check the laptop's local working tree for uncommitted or
unpushed commits.
