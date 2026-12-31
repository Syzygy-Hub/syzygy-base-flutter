# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [3.5.7] - 2027-01-01

The template is now a skeleton: it wires up every layer and has no feature screens. For a full app, see [syzygy-example-flutter](https://github.com/Syzygy-Hub/syzygy-example-flutter). 3.5.0 is unchanged.

### Added
- The AI layer, with the fake provider and in-memory memory
- An online/offline detector the app reports to, analytics written to the console in debug builds, and Core's router
- The app lifecycle is forwarded to Core's `AppLifecycleTracker`
- A blank start screen showing the app's name

### Changed
- Libraries are at exactly 3.5.7
- Minimum iOS 17, Android API 29 and Flutter 3.44.
- README describes the structure, start-up order, registrations and how to add a first feature
- `setup.sh` refuses names containing the template's own name and ids under `syzygy` or `syzygyhub`
- Android builds use NDK 28.2.13676358, the current Flutter default, instead of 29.0.13113456

### Fixed
- Debug builds accept `http` for `localhost` and `127.0.0.1` only; any other `http` address counts as not configured
- Token refresh is set up only for an `https` base URL, so the refresh token never goes over `http`
- `setup.sh` refuses an app name over 40 characters, and one that gives the package name of any Syzygy package, `syzygy_ai_flutter` included

### Removed
- **Breaking:** the auth, home and settings features (sign-in, demo login, `AuthRepository`, `AuthSession`, the auth redirect), with their tests

## [3.5.0] - 2026-12-26

### Added
- Real login, token refresh and logout against a configurable API base URL, with the session kept in the Keychain / Keystore and restored at launch
- Demo login for debug builds without a base URL
- `config/dev.json` and `config/prod.json`, a crash-reporting hook, Android R8 and release signing placeholders
- Home and settings screens in Syzygy UI, dark mode, matching native splash colours, placeholder app icons
- `setup.sh --name --id` with a self-test, run by a `setup-script` CI job

### Changed
- **Breaking:** requires Syzygy Foundation, Core, Services and UI 3.5.0
- **Breaking:** `setup.sh <Name>` is now `setup.sh --name "My App" --id com.example.myapp`
- **Breaking:** `appContainer` is a `SyzygyContainer`; `initDI` now restores the session
- **Breaking:** `AuthRepository` returns no user and throws `AuthFailure`; `AuthUseCase` and `AuthUser` are removed
- **Breaking:** `LoginCubit` takes an `AuthRepository`; `AppRouter.router` is replaced by `createRouter(session)`; `App` moved to `lib/app.dart`
- go_router 17

### Fixed
- Release builds have the Android `INTERNET` permission
- `MainActivity` is in the folder matching its package
- `analysis_options.yaml` now applies its severity overrides

### Removed
- **Breaking:** the AI layer, the Core `Router` registration, the unused context and string extensions, placeholder files and `equatable`
- The personal iOS team ID, the empty `RunnerTests` target and duplicate debug/profile manifests

## [3.0.0] - 2026-10-06

### Added
- All 5 Syzygy layers declared as dependencies at v3.0.0 (Foundation, Core, Services, AI, UI)
- Core DI Container wiring for Logger, HttpNetworkClient, TokenAuthProvider, InMemoryStorageProvider, EventBus, DefaultScheduler, InMemoryFeatureFlagProvider, ConfigRegistry, AppLifecycleTracker, Router
- SyzygyThemeProvider wrapping the app root via MaterialApp.builder
- Hub reusable CI workflow (flutter-ci.yml@main) with Flutter 3.35.0
- analysis_options.yaml lint configuration
- syzygy.yml layer manifest

### Changed
- Package name renamed from boilerplate to syzygy_base
- Bundle ID renamed from com.aks.boilerplate to com.syzygyhub.base
- App display name renamed from Boilerplate to SyzygyBase
- Version set to 3.0.0+1
- SDK constraints updated to >=3.9.0 <4.0.0 / Flutter >=3.35.0
- AppConstants.appName updated to 'SyzygyBase'
- LoginCubit updated to use TokenAuthProvider instead of local SecureStorage
- LoginScreen updated to resolve TokenAuthProvider from appContainer
- AppRouter.redirect updated to check TokenAuthProvider.state
- home_screen.dart and login_screen.dart updated to use AppSpacing from syzygy_ui_flutter

### Removed
- Inline CI workflow (flutter.yml) replaced by Hub reusable workflow
- Local shadow copies of NetworkClient, ApiError, SecureStorage, AppColors, AppSpacing, AppTypography
- get_it, dio, flutter_secure_storage replaced by Syzygy layer equivalents
- Hand-rolled get_it DI replaced by Core DI Container
- Unconditional debugLogDiagnostics in app_router.dart
- Incorrect *.lock rule from .gitignore

[3.5.7]: https://github.com/Syzygy-Hub/syzygy-base-flutter/compare/3.5.0...3.5.7
[3.5.0]: https://github.com/Syzygy-Hub/syzygy-base-flutter/compare/3.0.0...3.5.0
[3.0.0]: https://github.com/Syzygy-Hub/syzygy-base-flutter/releases/tag/3.0.0
