# Flutter Riverpod Template

A production-ready Flutter starter template built with **Feature-First MVVM + Repository Architecture**, **Riverpod 3** (`@riverpod` code generation), **GoRouter**, **Dio**, and **FlutterSecureStorage**.

Designed for **Flutter 3.50+ / Dart 3.14+** (using `package:material_ui/material_ui.dart` and strict analyzer rules).

## Stack

| Layer | Package | Constraint |
| --- | --- | --- |
| State Management | `flutter_riverpod` | `^3.5.0` |
| Code Generation | `riverpod_annotation` / `riverpod_generator` | `^4.0.8` / `^4.0.10` |
| Build Runner | `build_runner` | `^2.17.1` |
| Routing | `go_router` | `^18.2.0` |
| Networking | `dio` | `^5.11.1` |
| Secure Storage | `flutter_secure_storage` | `^11.2.0` |
| Linting | `flutter_lints` | `^6.0.0` |

## Architecture

Each feature is isolated into three layers inside `lib/features/<feature>/`:

- **`domain/`** — Immutable data models (`fromJson`, `toJson`, `copyWith`, value equality).
- **`data/`** — Repositories that talk to `Dio` / storage and translate `DioException` into `ApiException`.
- **`presentation/`** — Riverpod `@riverpod` ViewModels/controllers (`AsyncNotifier`) and `ConsumerWidget` / `ConsumerStatefulWidget` screens.

Shared infrastructure lives in `lib/core/`.

```text
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart      # API base URL, timeouts, storage keys
│   ├── network/
│   │   ├── api_client.dart         # Dio instance with Bearer auth & 401 handler
│   │   └── api_exception.dart      # DioException -> user-friendly ApiException
│   ├── router/
│   │   └── app_router.dart         # Reactive GoRouter driven by auth state
│   ├── storage/
│   │   └── token_storage.dart      # FlutterSecureStorage wrapper
│   └── theme/
│       └── app_theme.dart          # Material 3 light & dark themes
├── features/
│   ├── auth/                       # Session restore, login, logout
│   │   ├── data/auth_repository.dart
│   │   ├── domain/auth_user.dart
│   │   └── presentation/
│   │       ├── auth_state_provider.dart
│   │       └── login_screen.dart
│   └── home/                       # Reference CRUD & optimistic update pattern
│       ├── data/home_repository.dart
│       ├── domain/item_model.dart
│       └── presentation/
│           ├── home_viewmodel.dart
│           └── home_screen.dart
└── main.dart                       # ProviderScope + MaterialApp.router
scripts/
└── create_feature.sh               # Feature boilerplate generator
test/
└── features/auth/auth_flow_test.dart
```

## Getting Started

### Prerequisites

- Flutter **3.50.0+** / Dart **3.14.0+**

### Setup & Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate Riverpod provider files
dart run build_runner build

# 3. Run the app (override API base URL as needed)
flutter run --dart-define=API_BASE_URL=https://api.example.com/v1
```

> **Tip:** In `build_runner` 2.17+, `--delete-conflicting-outputs` is no longer required. For active development, use:
> ```bash
> dart run build_runner watch
> ```

### Demo Login

The template ships with mocked repositories so it runs out of the box:

- Enter any valid email (e.g. `dev@example.com`) and any password with **6+ characters**.
- Signing in stores a mock token in `FlutterSecureStorage` and redirects to `/home`.
- Tapping the logout icon clears the token and redirects back to `/login`.

## Key Features

### Reactive Auth Routing
`appRouterProvider` listens to `authControllerProvider` via a `ValueNotifier` passed to `GoRouter.refreshListenable`:

- While restoring the session (`authState.isLoading`), routing stays paused.
- Unauthenticated users are redirected to `/login`.
- Authenticated users visiting `/login` are redirected to `/home`.

### Networking & Error Handling
- `apiClientProvider` injects `Authorization: Bearer <token>` on every outgoing request when a token is stored.
- A `401` response automatically clears the stored token via `TokenStorage.clearToken()`.
- `ApiException.fromDio` maps timeouts (including `transformTimeout`), connectivity issues, and HTTP error responses (reading `response.data['message']` when present) into clean messages.

### Optimistic Updates
`HomeViewModel.toggleComplete` updates the UI state immediately, calls the repository, checks `if (!ref.mounted) return;` after the `await`, and surfaces errors cleanly if the request fails.

## Connecting a Live Backend

1. Pass your API base URL at build/run time via `--dart-define=API_BASE_URL=...` (configured in `lib/core/constants/app_constants.dart`).
2. Replace the `// TODO` blocks in:
   - `lib/features/auth/data/auth_repository.dart` (`/me` and `/auth/login`)
   - `lib/features/home/data/home_repository.dart` (`/items` and `/items/:id/toggle`)
3. Update `AuthUser.fromJson` / `ItemModel.fromJson` if your API payload shape differs.

## Generating a New Feature

Use the included generator script with a `snake_case` feature name:

```bash
./scripts/create_feature.sh user_profile
dart run build_runner build
```

This creates:

```text
lib/features/user_profile/
├── data/user_profile_repository.dart
├── domain/user_profile_model.dart
└── presentation/
    ├── user_profile_viewmodel.dart
    └── user_profile_screen.dart
```

Then register the new screen's route in `lib/core/router/app_router.dart`.

## Verification

`analysis_options.yaml` enforces strict type checks (`strict-casts`, `strict-inference`, `strict-raw-types`) on top of `package:flutter_lints/flutter.yaml`.

```bash
# Static analysis
flutter analyze

# Run unit & widget tests
flutter test
```

## Testing Pattern

See `test/features/auth/auth_flow_test.dart` for an example using `ProviderContainer` and `UncontrolledProviderScope` to override repositories with fakes and test the full redirect → login → home → logout flow.
