# Laqoo

Flutter application for the Laqoo Single-Seller Store SaaS platform.

Full product/technical specification lives in [`docs/`](docs/) -- read it in
the order defined by `docs/DEVELOPMENT_RULES_LAQOO_v2.0.md` SS2 before making
architectural changes. This app currently implements **Phase 1 -- Application
Foundation** only (see `docs/PRD_LAQOO_v2.0.md` SS32).

## Architecture

Feature-first modular architecture, per `docs/ARCHITECTURE_LAQOO_v2.0.md`:

```text
lib/
├── app/            # bootstrap, environment config, router, root widget
├── core/           # design system, networking, error, storage, logging
├── features/       # one folder per business feature (auth, ...)
├── data/           # cross-feature data sources (added as needed)
└── main.dart
```

Dependency direction: `Presentation -> Application -> Domain <- Data <-
Infrastructure`. Domain code never imports Flutter or a provider SDK; UI
never talks to Supabase/dio directly (`docs/ARCHITECTURE_LAQOO_v2.0.md` SS9).

## Stack

Flutter + Dart, Riverpod (state/DI), go_router (navigation), dio (HTTP),
Supabase (auth + Postgres), flutter_secure_storage (session tokens).

## Running locally

Configuration is passed via `--dart-define`, never hardcoded or committed
(`docs/SECURITY_LAQOO_v2.0.md` SS23):

```bash
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=http://localhost:8080/api/v1 \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Without `SUPABASE_URL`/`SUPABASE_ANON_KEY`, the app still boots in
non-production environments -- auth-dependent screens simply surface an
error state instead of crashing (see `lib/app/bootstrap/bootstrap.dart`).

## Quality gates

Run before every commit (also enforced in CI -- `.github/workflows/ci.yaml`):

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

## Testing

```text
test/unit          # domain/core logic, no widgets
test/widget         # design system components
test/integration    # Riverpod controllers wired to (mocked) repositories
```
