---
description: Enforce this project's structure, state flow, error handling and wiring when source files are created, edited or reviewed.
paths: "lib/**/*.dart, packages/**/*.dart"
---

# Architecture & standards

Stack preset: **flutter**. Feature slices with `domain` / `data` / `presentation`, BLoC, manual GetIt, GoRouter. `<app>` is the app package name.

Briefing (do not duplicate here): `{architecture_brief}`. This file is the enforceable checklist. Load it when editing source files, not on every task.

---

## 1. Layers

```text
presentation  lib/features/<name>/presentation   screens, widgets, Bloc, feature routes
domain        lib/features/<name>/domain         entities, repository interfaces (pure Dart)
data          lib/features/<name>/data           DTOs, mappers, repository implementations
app core      lib/core                           config, error mapper, route constants, shared widgets
app shell     lib/app                            DI, router composition, locale and theme cubits
packages      packages/*                         core (failures), design_system, network, push_notifications
```

- `domain/` imports `equatable` and `packages/core` only. No Flutter, no `network`, no `get_it`.
- `data/` imports `domain/`, `packages/network`, `packages/core` and `lib/core/error/`.
- `presentation/` imports `domain/`, `flutter_bloc`, `design_system`, `lib/core` and `lib/app/di`. It never uses `ApiClient` directly.
- A Bloc calls a repository **interface**. There is no use-case layer.
- `packages/` never import `lib/` and never hold feature logic.
- No imports between two features' `data/` or `presentation/` folders.

File names: `*_entity.dart`, `*_dto.dart`, `*_mapper.dart`, `*_repository.dart`, `*_repository_impl.dart`, `*_bloc.dart`, `*_event.dart`, `*_state.dart`, `*_routes.dart`, `*_screen.dart`.

## 2. State flow

- One Bloc per screen flow, created at the screen with `BlocProvider`. Blocs are not registered in GetIt. App-wide cubits (locale, theme) are the only exception.
- Events and states are `sealed` base classes with one `final class` per variant, all `Equatable`.
- One handler per event, registered in the constructor: `on<LoadPosts>(_onLoadPosts)`.
- A handler emits loading, calls the repository, then emits loaded or an error state that carries a `Failure`.
- The screen renders with `BlocBuilder` and a `switch` over the sealed state.
- A retry sends the event again. A widget never calls a repository.

```dart
Future<void> _onLoadPosts(LoadPosts event, Emitter<PostsState> emit) async {
  emit(const PostsLoading());
  try {
    emit(PostsLoaded(await _repository.getPosts()));
  } on Failure catch (failure) {
    emit(PostsError(failure));
  } catch (error) {
    emit(PostsError(UnexpectedFailure(error.toString())));
  }
}
```

## 3. Models

- **Entity** (`domain/entities/`): immutable, `Equatable`, what the UI and Bloc use.
- **DTO** (`data/models/`): `fromJson` written by hand. No code generation.
- **Mapper** (`data/mappers/`): DTO to entity. Mapping never happens in a Bloc or a widget.
- A type used by one feature stays in that feature. A failure type shared by all goes in `packages/core`.

## 4. Errors

- `packages/network` returns `NetworkResult<T>` from the safe calls (`apiClient.getSafe<T>()`).
- The repository implementation folds it and **throws** a domain `Failure`: `throw NetworkFailureMapper.from(error)`.
- A Bloc catches `Failure`, wraps anything else in `UnexpectedFailure`, and puts it in an error state.
- `NetworkException` never appears above `data/`. A Bloc never imports `package:network`.
- The UI shows `failure.message` with the shared error view and a localized retry.

## 5. Folder structure

```text
lib/features/<name>/
├── domain/
│   ├── entities/
│   └── repositories/        abstract interfaces
├── data/
│   ├── models/              DTOs
│   ├── mappers/
│   └── repositories/        implementations
└── presentation/
    ├── bloc/                <name>_bloc.dart, _event.dart, _state.dart
    ├── routes/              <name>_routes.dart
    └── view/
        ├── screens/
        └── widgets/
```

Shared plumbing: `lib/core/config`, `lib/core/error`, `lib/core/navigation`, `lib/app/di`, `lib/app/router`.

Shared UI: `lib/core/presentation/widgets` (loading, error and empty views, buttons, text fields) and `packages/design_system` (tokens and theme only).

## 6. Wiring

- App GetIt: `getIt` in `lib/app/di/injection.dart`. Each feature has `lib/app/di/features/<name>_di.dart` with `register<Name>Feature(getIt)`, called from `injection.dart`.
- Register the repository **interface** as a lazy singleton. No `injectable` code generation.
- Routes: path constants in `lib/core/navigation/app_routes.dart`. A feature exports `List<RouteBase> get <name>Routes`, spread into `lib/app/router/app_router.dart`.
- Navigate through `getIt<AppNavigator>()`. No `go_router` import in domain, data or Bloc files.
- User-facing strings come from the ARB files through `context.l10n`. Colors and spacing come from `design_system` tokens.

New feature, in order: domain, data, presentation, `<name>_di.dart`, route constants, routes in the router, ARB strings in every locale.

## 7. Concurrency

- Repository methods return `Future` or `Stream`. A Bloc handler awaits them and emits through its `Emitter` only.
- Nothing is emitted after the Bloc is closed. A subscription a Bloc opens is cancelled in `close()`.
- Debug-only code is wrapped in `kDebugMode`.

## 8. Keep the existing structure

- A new file goes where neighbouring files of the same kind are, with their naming.
- Do not move, rename or reorganise existing files or folders.
- Do not introduce a new layer, base class or folder convention.
- Existing code that follows another pattern stays as it is. New code in that feature follows the feature; a new feature follows this file.

A structure change happens only when the user asks for it in a brief, and then only for the files that brief names.

## 9. Review checklist

- [ ] New files sit in `domain/`, `data/` or `presentation/` of their feature, with the file names above
- [ ] `domain/` has no Flutter, `network` or `get_it` import
- [ ] The Bloc depends on repository interfaces only and is created at the screen
- [ ] Events and states are sealed, final and `Equatable`
- [ ] The repository maps network errors to `Failure`; no `NetworkException` above `data/`
- [ ] The feature is registered in `lib/app/di/features/` and its routes are in the router
- [ ] No hardcoded user-facing string, color or spacing
- [ ] No file was moved or renamed, unless the brief asked for it
- [ ] Structural edits updated the unit README; user-visible behavior updated `docs/features/<name>/guide/`
- [ ] `{build_command}` reports no issues
