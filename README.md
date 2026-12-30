[![Flutter](https://img.shields.io/badge/Flutter-Dart-7F77DD?style=flat)](https://flutter.dev/) [![Dart](https://img.shields.io/badge/Dart-3.9-1D9E75?logo=dart&logoColor=white&style=flat)](https://dart.dev) [![CI](https://img.shields.io/github/actions/workflow/status/Syzygy-Hub/syzygy-base-flutter/ci.yml?label=ci&style=flat)](https://github.com/Syzygy-Hub/syzygy-base-flutter/actions/workflows/ci.yml) [![Version](https://img.shields.io/badge/version-3.5.7-D85A30?style=flat)](https://github.com/Syzygy-Hub/syzygy-base-flutter/releases) [![License](https://img.shields.io/badge/License-MIT-green?style=flat)](LICENSE)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-dark-1200.png">
  <img src="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-light-1200.png" alt="Syzygy" width="600">
</picture>

# syzygy-base-flutter

A Flutter app skeleton on the five Syzygy layers: Foundation, Core, Services, UI and AI.

## About

It is where a new app starts. Configuration, crash reporting, navigation, theming and dependency injection are wired up; there are no feature screens. It launches to a blank start screen showing the app's name, needs no configuration and sends nothing. For a full app grown from this skeleton (sign-in, home, settings, AI chat and a demo mode), see [syzygy-example-flutter](https://github.com/Syzygy-Hub/syzygy-example-flutter).

## Platforms

| Platform | Min Version | Package Manager | Status |
|---|---|---|---|
| Flutter (iOS and Android) | 3.35+ | pub | ✅ Supported |

## Requirements

- Flutter 3.35.0+ (Dart 3.9+)
- iOS 15.0+ with Xcode 16+
- Android 7.0+ (API 24) with Android Studio

## Installation

```sh
git clone https://github.com/Syzygy-Hub/syzygy-base-flutter.git
cd syzygy-base-flutter
./setup.sh --name "My App" --id com.example.myapp
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

`setup.sh` sets the display name, Dart package name, Android application id and iOS bundle id, and moves the Kotlin package folder. `--name` takes letters, digits and spaces; `--id` takes lowercase letters and digits separated by dots. The name has at most 40 characters. It refuses names containing the template's own name or giving a Syzygy package name, and ids under `syzygy` or `syzygyhub`. It runs once. `./setup.sh --self-test` checks it on a temporary copy.

This is 3.5.7, which needs the 3.5.7 Syzygy libraries. `pubspec.yaml` still names 3.5.0 until they are published. Until then, build against local checkouts of the libraries with an uncommitted `pubspec_overrides.yaml`:

```yaml
dependency_overrides:
  syzygy_foundation_flutter:
    path: ../syzygy-foundation-flutter
  syzygy_core_flutter:
    path: ../syzygy-core-flutter
  syzygy_services_flutter:
    path: ../syzygy-services-flutter
  syzygy_ui_flutter:
    path: ../syzygy-ui-flutter
  syzygy_ai_flutter:
    path: ../syzygy-ai-flutter
```

## Architecture

```
config/                  dev and prod values
lib/
├── main.dart            start-up
├── app.dart             MaterialApp, Syzygy theme, lifecycle forwarding
├── config/              AppConfig
├── core/                constants, crash reporting, secure store, analytics
├── di/app_module.dart   every registration, in one place
├── features/start/      the blank start screen
└── navigation/          go_router routes
test/                    start screen, DI and configuration tests
```

A feature is a folder under `lib/features/`. It gets its dependencies from `appContainer`, shows state with UI components and adds its route in `lib/navigation/`. UI depends on Foundation only, so screens pass Foundation types (`LoadState`, `SyzygyError`, `ConnectivityProvider`) between the layers.

### Start-up order

1. `WidgetsFlutterBinding.ensureInitialized()`.
2. `initDI()` reads `AppConfig` from the build, registers everything and restores a saved token. Instances are created when first resolved; `App` resolves the lifecycle tracker at start-up.
3. `installCrashHandlers` sends uncaught framework and Dart errors to the `CrashReporter`. Native crashes and errors in other isolates do not reach it.
4. `runApp(const App())` creates the router, forwards the app lifecycle to Core and applies the light or dark theme.

## Contents

All are singletons; resolve them with `appContainer.resolve<Type>()`.

| Type | Purpose |
|---|---|
| `Logger` | Logs to the console in debug builds; silent in release |
| `AppConfig` | Environment and API base URL |
| `CrashReporter` | `NoOpCrashReporter` until you add yours |
| `SecureStoreAdapter` | Keychain / Keystore through `flutter_secure_storage` |
| `StorageProvider` | Secure storage over that adapter |
| `HttpNetworkClient` | Plain HTTP requests |
| `TokenAuthProvider` | Keeps and restores the token; refreshes it at `{base}/auth/refresh` only when an `https` base URL is set |
| `AuthenticatedNetworkClient` | Adds the bearer token for the base URL's host. Use it for signed-in calls |
| `ReportedConnectivityProvider`, `ConnectivityProvider` | Online/offline. `unknown` until your detector calls `report` |
| `AnalyticsProvider` | Writes events to the console in debug builds; sends nothing |
| `EventBus` | Events between features |
| `ConfigRegistry` | Typed settings per environment |
| `InMemoryFeatureFlagProvider` | Feature flags |
| `DefaultScheduler` | Delayed work |
| `AppLifecycleTracker` | Foreground and background changes |
| `SyzygyRouter` | A navigation stack with guards, free of Flutter |
| `LLMProvider` | `FakeLLMProvider`: replies on the device, no key or network |
| `NamespacedMemoryManager` | Memory for AI, kept until the app closes |

To go online, call `report` from a detector such as `connectivity_plus`, or register Services' `PollingConnectivityProvider` with a URL of yours. To use a real model, register `ClaudeProvider` or `OpenAICompatibleProvider` in place of the fake. Get the key from your own server: a key stored in an app can be extracted.

## Usage

### Core pieces

Events (delivered asynchronously):

```dart
final bus = appContainer.resolve<EventBus>();
final subscription = bus.subscribe<String>((message) => debugPrint(message));
bus.publish('saved');
// Cancel when done; this one runs after the delivery above.
Future.microtask(subscription.cancel);
```

Configuration:

```dart
const pageSize = ConfigKey<int>('page_size', defaultValue: 20);
final config = appContainer.resolve<ConfigRegistry>();
config.setForEnvironment(pageSize, 5, SyzygyEnvironment.debug);
debugPrint('${config.get(pageSize)}'); // 5 in a debug build
```

Feature flags:

```dart
const newHome = FeatureFlag<bool>(key: 'new_home', defaultValue: false);
final flags = appContainer.resolve<InMemoryFeatureFlagProvider>();
flags.setOverride(newHome, true);
debugPrint('${flags.value(newHome)}'); // true
```

Scheduling:

```dart
final task = appContainer.resolve<DefaultScheduler>().schedule(
  const Duration(seconds: 2),
  () => debugPrint('two seconds later'),
);
task.cancel();
```

Lifecycle (the app already feeds the tracker):

```dart
class SaveOnBackground implements AppLifecycleObserver {
  @override
  void onLifecycleChange(SyzygyAppLifecycleState state) {
    if (state == SyzygyAppLifecycleState.background) debugPrint('save now');
  }
}

void watchLifecycle() {
  appContainer.resolve<AppLifecycleTracker>().addObserver(SaveOnBackground());
}
```

Router (screens use go_router; this one holds navigation state your logic can guard and test):

```dart
class NoteRoute extends SyzygyRoute {
  @override
  String get path => '/note';

  @override
  Map<String, String> get parameters => const {'id': '42'};
}

void openNote() {
  final router = appContainer.resolve<SyzygyRouter>();
  if (router.push(NoteRoute())) debugPrint(router.currentRoute?.path);
}
```

### Configuration

Set `APP_ENV` and `API_BASE_URL` in `config/dev.json` and `config/prod.json`, then pass the matching file:

```sh
flutter run --dart-define-from-file=config/dev.json
flutter build appbundle --dart-define-from-file=config/prod.json
```

`API_BASE_URL` may stay empty. Release builds accept `https` only; debug builds also accept `http` to `localhost` and `127.0.0.1`. Any other `http` address counts as not configured, so nothing is sent to it. Tokens are only ever sent over `https`: with an `http` address, token refresh is off and requests go out without the token. To reach a server on your computer from an Android emulator or device, run `adb reverse tcp:8080 tcp:8080` and use `http://localhost:8080`.

### Add your first feature

A list of notes, in five steps. In your renamed app, replace `syzygy_base` in the imports with your package name.

**1. State**

`lib/features/notes/notes_cubit.dart`:

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

abstract class NotesRepository {
  Future<List<String>> load();
}

class InMemoryNotesRepository implements NotesRepository {
  @override
  Future<List<String>> load() async => const ['First note'];
}

class NotesCubit extends Cubit<LoadState<List<String>>> {
  NotesCubit(this._repository) : super(const LoadState());

  final NotesRepository _repository;

  Future<void> load() async {
    emit(state.startLoading());
    try {
      final notes = await _repository.load();
      if (!isClosed) emit(state.succeed(notes, isEmpty: notes.isEmpty));
    } on SyzygyError catch (error) {
      if (!isClosed) emit(state.fail(error));
    }
  }
}
```

**2. Screen**

`lib/features/notes/notes_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:syzygy_ui_flutter/syzygy_ui_flutter.dart';

import '../../di/app_module.dart';
import 'notes_cubit.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotesCubit(appContainer.resolve())..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Notes')),
        body: BlocBuilder<NotesCubit, LoadState<List<String>>>(
          builder: (context, state) => LoadStateView<List<String>>(
            state: state,
            retry: context.read<NotesCubit>().load,
            content: (context, notes) => ListView(
              children: [for (final note in notes) ListRow(title: note)],
            ),
          ),
        ),
      ),
    );
  }
}
```

**3. Registration**

In `lib/di/app_module.dart`, import `../features/notes/notes_cubit.dart` and add before the token restore:

```dart
register<NotesRepository>((_) => InMemoryNotesRepository());
```

Then raise the count in `test/di/di_graph_test.dart` to 20.

**4. Route**

In `lib/navigation/app_router.dart`, import `../features/notes/notes_screen.dart`, add the path to `AppRoutes`:

```dart
static const notes = '/notes';
```

and the route to `routes`:

```dart
GoRoute(
  path: AppRoutes.notes,
  builder: (context, state) => const NotesScreen(),
),
```

Open it with `context.push(AppRoutes.notes)`.

**5. Test**

`test/notes_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:syzygy_base/app.dart';
import 'package:syzygy_base/config/app_config.dart';
import 'package:syzygy_base/core/constants/app_constants.dart';
import 'package:syzygy_base/di/app_module.dart';
import 'package:syzygy_base/navigation/app_router.dart';

import 'support/fakes.dart';

void main() {
  tearDown(resetDI);

  testWidgets('the notes route lists the notes', (tester) async {
    await initDI(config: AppConfig(), secureStore: FakeSecureStore());
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    tester.element(find.text(AppConstants.appName)).go(AppRoutes.notes);
    await tester.pumpAndSettle();

    expect(find.text('First note'), findsOneWidget);
  });
}
```

### Before you release

- **Android signing:** copy `android/key.properties.example` to `android/key.properties` and fill it in. Without it, release builds are debug-signed and cannot be published.
- **iOS signing:** choose your team in Xcode (none is set).
- **Crash reporting:** replace `NoOpCrashReporter` in `lib/di/app_module.dart` with your `CrashReporter`.
- **Icons:** replace the placeholder app icons.
- **R8:** add keep rules to `android/app/proguard-rules.pro` if your native code needs them.

The app adds no log destination in release builds.

### Checks

```sh
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Contributing

Contributions are welcome. Please follow the [Syzygy engineering standards](https://github.com/Syzygy-Hub/.github/tree/main/engineering/standards) when submitting pull requests.

## Releases

Releases follow a tag-based flow:

1. Create branch `release/X.X.X`
2. Bump version in `pubspec.yaml` and `syzygy.yml`
3. Update `CHANGELOG.md`
4. Open PR → `main`, get approval and merge
5. Push the version tag: `git tag X.X.X && git push origin X.X.X`
6. CI validates the tag and creates the GitHub Release automatically.

See the [Syzygy Release Standard](https://github.com/Syzygy-Hub/.github/blob/main/engineering/standards/release-standard.md) for full details.

## License

MIT, [Ayush Kumar Sethi](https://github.com/aks5686). See [LICENSE](LICENSE).
