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

If Gradle needs a JDK other than the machine default, write it inside each command: `JAVA_HOME=<path> ./gradlew …`.
