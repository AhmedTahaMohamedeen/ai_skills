---
description: Enforce this project's structure, state flow, error handling and wiring when source files are created, edited or reviewed.
paths: "**/src/**/*.kt, **/*.gradle.kts"
---

# Architecture & standards

Stack preset: **android**. Kotlin, Jetpack Compose, Hilt, Clean Architecture with use cases, `Kaiser` / `KFailure` for errors. `<base>` is the app's base package folder.

Briefing (do not duplicate here): `{architecture_brief}`. This file is the enforceable checklist. Load it when editing source files, not on every task.

---

## 1. Layers

```text
presentation  features/<name>/presentation   screens, ViewModel, UiState, feature DI
domain        features/<name>/domain         entities, params, I*Repository, use cases (pure Kotlin)
data          features/<name>/data           models, repository implementations, data sources
core          core/                          HTTP, Room, cache, failures, Kaiser, app DI
```

- **presentation** is Compose and ViewModels. It never talks to Room, Retrofit, a DAO or a device SDK.
- **domain** has no Android, Retrofit, Room or vendor-SDK import.
- **data** implements the repository interfaces and maps DTO, Room and SDK types to domain entities.
- A ViewModel calls **use cases**. A use case calls **`I*` repository interfaces**. A ViewModel never receives a DAO, a Retrofit service or a concrete `*Repository`.
- App wiring (Application class, activity, navigation, `core/di`) holds no business logic.

Every user-facing flow has a use case, named verb + noun, with `operator fun invoke(...)`, stateless. A use case that only forwards is still the place for validation.

```kotlin
class LoginUseCase @Inject constructor(private val repository: IAuthRepository) {
    suspend operator fun invoke(params: LoginParams): FailureOrData<LoginEntity> {
        if (params.email.isNullOrBlank()) {
            return left(KFailure.BadParameters(errors = mapOf("email" to "Email is required")))
        }
        return repository.login(params)
    }
}
```

## 2. State flow

- **State down:** the UI observes an immutable `StateFlow<UiState>`. Never expose `MutableStateFlow`.
- **Events up:** the UI calls `onEvent` or a named ViewModel method. The ViewModel is the only writer of state.
- A sealed `UiState` is replaced whole. A data-class `UiState` changes with `update { it.copy(...) }`, so loading or an error never wipes data on screen.
- One-off navigation and messages: `Channel` + `receiveAsFlow()` as `UiEffect`. No sticky flags on `UiState`.
- Loading is on `UiState`, not inside `FailureOrData`.
- A stateless, previewable composable takes `state` and `onEvent`; a stateful `Route` wrapper hoists the ViewModel.

```kotlin
_state.value = loginUseCase(params).fold(
    isLeft = { LoginUiState.Failure(it) },
    isRight = { LoginUiState.Success },
)
```

## 3. Models

| Layer | Types | Folder |
|---|---|---|
| Domain | entities, params | `features/<name>/domain/entities/` |
| Data | DTOs, Room-adjacent types, SDK wrappers | `features/<name>/data/models/` |
| Presentation | `UiState`, `UiEvent`, `UiEffect` | `features/<name>/presentation/logic/<flow>/` |

- A screen takes domain entities. Never pass a Room `@Entity` or a Retrofit DTO into a composable.
- Mapping lives in `data/models` (`toDomain()`), not in composables or ViewModels.

## 4. Errors

```kotlin
typealias FailureOrData<T> = Kaiser<KFailure, T>
```

`Kaiser` is the project's own two-case result type, not a library. A project that does not have these files yet adds them with its first feature, as written here, and adds `KFailure` cases as features need them:

```kotlin
// core/helpers/Kaiser.kt
sealed class Kaiser<out L, out R> {
    data class Left<L>(val value: L) : Kaiser<L, Nothing>()
    data class Right<R>(val value: R) : Kaiser<Nothing, R>()

    fun <B> fold(isLeft: (L) -> B, isRight: (R) -> B): B = when (this) {
        is Left -> isLeft(value)
        is Right -> isRight(value)
    }
}

fun <L, R> left(error: L): Kaiser<L, R> = Kaiser.Left(error)
fun <L, R> right(data: R): Kaiser<L, R> = Kaiser.Right(data)

// core/failures/KFailure.kt
sealed class KFailure {
    data class BadParameters(val errors: Map<String, String>) : KFailure()
    data class Error(val error: String) : KFailure()
}

// core/helpers/TypeDef.kt
typealias FailureOrData<T> = Kaiser<KFailure, T>
```

- `left(KFailure.…)` is a failure, `right(data)` a success. The ViewModel folds the result into `UiState`.
- `KFailure` is one sealed type in `core/failures/`. Add cases there; no second error type per feature.
- No `Result<T>` and no exceptions as control flow across the ViewModel, use-case or repository boundary.
- In data sources, rethrow `CancellationException`, then map IO and timeouts to a `KFailure`. No `runCatching` on a suspend boundary.

## 5. Folder structure

```text
features/<name>/
├── data/
│   ├── models/
│   ├── dataSource/        optional: local, remote or device sources
│   └── repository/        FooRepository : IFooRepository
├── domain/
│   ├── entities/
│   ├── repository/        IFooRepository
│   └── usecase/
└── presentation/
    ├── di/                @Binds IFooRepository
    ├── logic/<flow>/      FooViewModel, FooUiState, FooUiEvent, FooUiEffect
    └── screens/           Compose screens and components/
```

A nested feature uses the same three layers under `features/<parent>/<child>/`.

Shared plumbing: `core/failures`, `core/helpers` (Kaiser), `core/api`, `core/cache`, `core/auth`, `core/data/local`, `core/data/remote`, `core/di`.

Shared UI: `shared/composables`, `shared/theme`, `shared/router` (route constants), `shared/endpoints` (URL constants).

## 6. Wiring

- Dagger Hilt only. App-wide modules in `core/di`; per feature in `features/<name>/presentation/di`, binding the interface to its implementation with `@Binds`.
- Implementations carry `@Inject constructor`. Screens get a ViewModel with `hiltViewModel()`.
- The `@HiltAndroidApp` Application class and the activity sit in the base package. A feature's `@Binds` module installs in `SingletonComponent` unless the binding needs a narrower scope.
- UI is Compose only: no new XML layout, Fragment or `View` subclass for product UI.

## 7. Concurrency

- Never `GlobalScope`. Use `viewModelScope`, `coroutineScope` or an injected scope.
- Repository and data-source methods are `suspend` or `Flow`, and switch to IO inside the data layer with an injected dispatcher (`@IoDispatcher`). No hardcoded `Dispatchers.*` in a ViewModel.
- A repository that only holds data in memory does no IO: it needs no data source, no `data/models` and no dispatcher.
- Derive state from a cold flow with `stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), initial)`.

## 8. Keep the existing structure

- A new file goes where neighbouring files of the same kind are, with their naming.
- Do not move, rename or reorganise existing files or folders.
- Do not introduce a new layer, base class or folder convention.
- Existing code that follows another pattern stays as it is. New code in that feature follows the feature; a new feature follows this file.

A structure change happens only when the user asks for it in a brief, and then only for the files that brief names.

## 9. Review checklist

- [ ] New types sit in `data/`, `domain/` or `presentation/` of their feature
- [ ] The ViewModel depends on use cases, not on DAOs, Retrofit or repository implementations
- [ ] Screens take domain entities, not Room entities or DTOs
- [ ] State is an immutable `StateFlow`; one-off effects use a `Channel`
- [ ] Use cases own validation and return `FailureOrData<T>`
- [ ] Failures are `KFailure` through `Kaiser`; no `Result`, nothing thrown as control flow
- [ ] The feature Hilt module binds the repository
- [ ] IO uses an injected dispatcher in the data layer; no `GlobalScope`
- [ ] No file was moved or renamed, unless the brief asked for it
- [ ] Structural edits updated the unit README; user-visible behavior updated `docs/features/<name>/guide/`
- [ ] `{build_command}` reports no issues
