# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Install dependencies
flutter pub get

# Run code generation (required after modifying @riverpod annotated files or Hive models)
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode for code generation during development
flutter pub run build_runner watch --delete-conflicting-outputs

# Run the app (set API_BASE_URL for non-localhost backends)
flutter run --dart-define=API_BASE_URL=http://localhost:3000

# Analyze code (also runs riverpod_lint and custom_lint)
flutter analyze

# Run all tests
flutter test

# Run a single test file
flutter test test/widget_test.dart
```

## Architecture

**Feature-based Clean Architecture** with three layers per feature:

```
lib/
├── main.dart              # App entry: initializes Hive, SharedPreferences, ProviderScope
├── app.dart               # GoRouter config + root widget (has .g.dart generated file)
├── core/                  # Infrastructure shared across all features
│   ├── constants/         # App colors, supported currencies, category icon mapping
│   ├── network/           # Dio-based ApiClient with auth interceptor + logger
│   ├── theme/             # FlexColorScheme Material 3 dark theme
│   └── utils/             # Currency formatter, date helpers
├── features/              # Business logic isolated by feature
│   ├── auth/              # FULLY IMPLEMENTED: signin, signup, Google OAuth
│   │   ├── data/          # AuthRepository (HTTP calls, token storage)
│   │   ├── domain/        # AppUser model, AuthException
│   │   └── presentation/  # AuthNotifier (Riverpod), SignIn/SignUpScreen
│   ├── dashboard/         # STUB - Sprint 2
│   ├── transactions/      # STUB - future
│   ├── wallets/           # STUB - future
│   ├── budget/            # STUB - future
│   ├── reports/           # STUB - future (fl_chart dependency already added)
│   └── settings/          # STUB - future
└── shared/
    ├── providers/         # Singleton providers: apiClientProvider, sharedPreferencesProvider, authRepositoryProvider
    └── widgets/           # MainScaffold with 5-tab bottom navigation
```

## State Management

Riverpod 2.x with **code generation**. All providers use `@riverpod` annotations; never write providers manually.

- Generated `.g.dart` files must be committed alongside their source files
- Run `build_runner build` after any change to `@riverpod`-annotated code
- Async state uses `AsyncValue` with `.guard()` pattern for error handling
- Providers needing singleton behavior use `@Riverpod(keepAlive: true)`

## Navigation

GoRouter with `ShellRoute` for persistent bottom nav. Auth guard lives in the redirect callback of `app.dart`, watching `authNotifierProvider`. Routes:
- `/auth/signin`, `/auth/signup` — no shell, no bottom nav
- `/dashboard` and sub-routes — wrapped in `MainScaffold` shell

## API Client

Base URL defaults to `http://localhost:3000`; override via `--dart-define=API_BASE_URL=...`. The auth interceptor in `core/network/api_client.dart` automatically injects the `Authorization: Bearer` header from FlutterSecureStorage.

Backend auth endpoints:
- `POST /api/auth/mobile-token` — email/password sign in
- `POST /api/auth/mobile-google` — Google OAuth
- `POST /api/auth/register` — registration

## Design System

Primary color: Money Green `#5DD62C`. Dark theme by default. Category icons in `core/constants/category_icons.dart` map backend Lucide icon names → Flutter `IconData` (60+ categories). Currency formatting in `core/utils/currency_formatter.dart` supports USD, EUR, GBP, THB, SGD, MYR, MMK.
