[![Flutter](https://img.shields.io/badge/Flutter-Dart-7F77DD?style=flat)](https://flutter.dev/) [![Dart](https://img.shields.io/badge/Dart-3.9-1D9E75?logo=dart&logoColor=white&style=flat)](https://dart.dev) [![CI](https://img.shields.io/github/actions/workflow/status/Syzygy-Hub/syzygy-base-flutter/ci.yml?label=ci&style=flat)](https://github.com/Syzygy-Hub/syzygy-base-flutter/actions/workflows/ci.yml) [![Version](https://img.shields.io/badge/version-3.5.0-D85A30?style=flat)](https://github.com/Syzygy-Hub/syzygy-base-flutter/releases) [![License](https://img.shields.io/badge/License-MIT-green?style=flat)](LICENSE)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-dark-1200.png">
  <img src="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-light-1200.png" alt="Syzygy" width="600">
</picture>

# syzygy-base-flutter

A starter Flutter app with login, session handling, navigation and light/dark theming, built on the Syzygy Foundation, Core, Services and UI libraries (3.5.0).

## Requirements

- Flutter 3.35.0+ (Dart 3.9+)
- iOS 15.0+ with Xcode 16+
- Android 7.0+ (API 24) with Android Studio

## Get started

```sh
git clone https://github.com/Syzygy-Hub/syzygy-base-flutter.git
cd syzygy-base-flutter
./setup.sh --name "My App" --id com.example.myapp
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

`setup.sh` sets the display name, Dart package name, Android application id and iOS bundle id, and moves the Kotlin package folder. `--name` takes letters, digits and spaces; `--id` takes lowercase letters and digits separated by dots. It runs once.

### Demo login

In a debug build with no API base URL, the login screen says "Demo mode" and accepts `demo@syzygy.dev` / `demo1234`. No server is contacted. Release builds do not have a demo login.

## Point it at your server

Set `API_BASE_URL` in `config/dev.json` and `config/prod.json`, then pass the matching file:

```sh
flutter run --dart-define-from-file=config/dev.json
flutter build appbundle --dart-define-from-file=config/prod.json
```

The URL must use `https` (debug builds also accept `http` for a local server). A release build with no usable URL refuses login with "API base URL not configured".

| Request | Body | Response |
|---|---|---|
| `POST {base}/auth/login` | JSON `{"email", "password"}` | `{"access_token", "refresh_token", "expires_in"}` |
| `POST {base}/auth/refresh` | form `grant_type=refresh_token&refresh_token=...` | same as login |
| `POST {base}/auth/logout` | JSON `{"refresh_token"}`, bearer access token | ignored |

A 400, 401 or 403 from login is shown as wrong credentials. Only a 400 or 401 from refresh signs the user out; offline and 5xx errors keep the session. Logout always succeeds locally, even offline.

For your own API calls, resolve `AuthenticatedNetworkClient`: it adds the bearer token for the base URL's host over https and refreshes it once on a 401.

## Structure

```
config/              dev and prod values
lib/
├── main.dart        startup: DI, session restore, crash handlers
├── app.dart         MaterialApp and Syzygy theme
├── config/          AppConfig
├── core/            constants and the crash-reporting hook
├── di/              all registrations, in order
├── features/        auth, home, settings
└── navigation/      go_router routes and the auth redirect
test/                auth, DI and widget tests
```

## Before you release

- **Android signing:** copy `android/key.properties.example` to `android/key.properties` and fill it in. Without it, release builds are debug-signed and cannot be published.
- **iOS signing:** choose your team in Xcode (none is set).
- **Crash reporting:** replace `NoOpCrashReporter` in `lib/di/app_module.dart` with your `CrashReporter`.
- **Icons:** replace the placeholder app icons.
- **R8:** add keep rules to `android/app/proguard-rules.pro` if your native code needs them.

The app adds no log destination in release builds.

## Checks

```sh
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Releases

See [CHANGELOG.md](CHANGELOG.md).

## License

MIT. Copyright (c) 2026 [Ayush Kumar Sethi](https://github.com/aks5686). See [LICENSE](LICENSE).
