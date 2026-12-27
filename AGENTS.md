# AGENTS.md

Guidance for AI agents working in this repository.

## Project Overview

**Yetti Client** — a desktop API client (similar to Postman/Insomnia) built with Flutter for macOS and Windows.

- Flutter SDK: 3.47.6 (managed via FVM, see `.fvmrc`)
- Dart SDK: ^3.9.2
- Targets: macOS and Windows desktop (no Android/iOS folders)
- Single commit history; no CI configured

## Build & Run

Always use FVM for Flutter commands:

```sh
fvm flutter pub get
fvm flutter run -d macos        # or -d windows
fvm flutter analyze
fvm flutter test
```

### Code generation

DI and routing use code generators. After changing any `@injectable`/`@module`/`@AutoRouterConfig` annotated code, regenerate:

```sh
fvm dart run build_runner build --delete-conflicting-outputs
```

Generated files (do NOT edit manually):
- `lib/di/injectable.config.dart`
- `lib/presentation/routing/app_router.gr.dart`

## Architecture

Clean-architecture style layering under `lib/`:

```
lib/
  data/           # Data sources + repository implementations
    data_sources/       # In-memory storage (persistence not yet implemented)
    repository_impls/   # Implements domain repository interfaces
  di/             # Dependency injection (injectable + get_it)
    modules/            # DI modules (network, external APIs)
  domain/         # Pure Dart: models, enums, repository interfaces
    models/
    repositories/
    enums/
  presentation/   # UI layer
    routing/            # auto_route (AppRouter + generated .gr.dart)
    ui/screens/         # One folder per screen
  utils/          # Shared helpers
  main.dart       # Entry point: window setup, DI init, runApp
```

### Conventions

- **State management:** `flutter_bloc` (Cubits). Each screen folder contains `bloc/<screen>_cubit.dart`, `bloc/<screen>_state.dart`, and optionally `dependencies/` + `components/` subfolders.
- **Screen structure:** `<screen>_screen.dart` (entry), `components/` (widgets), `bloc/` (cubit + state), `dependencies/` (a `BlocProvider` wrapper that pulls the cubit from `locator`, e.g. `HomeScreenDependencies`).
- **DI:** `injectable` annotations on repositories (`@Injectable(as: Interface)`), data sources (`@singleton`), and cubits (`@injectable`). External libs are exposed via `@module` classes in `lib/di/modules/`. Access services through `locator` (see `lib/di/injectable.dart`).
- **Routing:** auto_route; add pages to `AppRouter.routes` and rerun build_runner. Initial route is `RequestRoute`.
- **Domain boundary:** repositories are declared as interfaces in `lib/domain/repositories/`; implementations live in `lib/data/repository_impls/`. Domain models/enums must stay pure (no Flutter/Dio imports).
- **HTTP:** `dio` via `NetworkModule`; logging via `talker_dio_logger` only in debug mode.

## Lint Rules (analysis_options.yaml)

Enforced by CI-less local `fvm flutter analyze` — respect these:
- `always_use_package_imports: true` — always import via `package:yetti_client/...`, never relative paths
- `prefer_single_quotes: true`
- `always_declare_return_types: true`
- `prefer_const_constructors: true`
- Max line width: 120; trailing commas are preserved

## Notes

- `RequestDataSource` persistence is stubbed (`UnimplementedError` with commented-out Hive-style code); an in-memory list is used instead.
- `dio`'s `Response` clashes with the domain `Response`; repo impl uses `import 'package:dio/dio.dart' hide Response;`.
- Window manager is used for desktop window sizing (`lib/main.dart`).
