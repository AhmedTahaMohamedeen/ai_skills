# Profile values: android

Copied into `.context/project.md` by `project-setup`. Each is a **guess** until the repository confirms it. `<base>` is the app's base package path, for example `com/acme/app`.

| Key | Value |
|---|---|
| `stack` | `Kotlin, Jetpack Compose, Hilt, Coroutines` |
| `source_globs` | `**/src/**/*.kt, **/*.gradle.kts` |
| `feature_code` | `app/src/main/java/<base>/features/<name>/` |
| `feature_tests` | `app/src/test/java/<base>/features/<name>/` |
| `unit_readmes` | `repo root, each Gradle module, each {feature_code}, core/, shared/` |
| `build_command` | `./gradlew :app:compileDebugSources --console=plain` |
| `test_command` | `./gradlew :app:testDebugUnitTest --tests "<base package>.features.<name>.*" --console=plain` |
| `test_command_all` | `./gradlew testDebugUnitTest --console=plain` |
| `device_test_command` | `./gradlew :app:connectedDebugAndroidTest` |
| `test_results` | `app/build/test-results/testDebugUnitTest/` |
| `version_file` | `app/build.gradle.kts` |
| `local_only_files` | `local.properties` |
| `review_focus` | `state written off the main thread from a callback or a background dispatcher; work started in GlobalScope or outside viewModelScope; CancellationException swallowed by a broad catch or runCatching; a hardcoded Dispatchers.* where a dispatcher is injected; MutableStateFlow exposed, or state changed from a composable; a flow collected without the lifecycle (collectAsState where collectAsStateWithLifecycle is used elsewhere); LaunchedEffect or remember with a wrong or missing key; a stale result written after the screen or the session changed; an early return that skips a write, a cleanup or a state reset; a loading or error state that is never left; a one-off event kept in state, so it fires again after rotation; a nullable value or !! on data from an SDK, the database or the API; a storage schema change with no migration; a listener, sensor or other resource opened and not released` |

If Gradle needs a JDK other than the machine default, write it inside each command: `JAVA_HOME=<path> ./gradlew …`.
