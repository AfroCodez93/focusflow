# focusflow

A new Flutter project.

## Setup

1. Copy `env.example.json` to `env.json` and fill in your Supabase project's URL and anon key.
2. Apply the SQL in `supabase/migrations/` to your Supabase project (SQL editor), in order.
3. Run with: `flutter run --dart-define-from-file=env.json`

When you change the schema in the Supabase dashboard, add a new file under
`supabase/migrations/` describing the change so the repo stays in sync with
the live database.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
