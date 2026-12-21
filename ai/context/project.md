# Project profile

Installed at `.context/project.md`. The shared skills and rules read their project values from here. A skill writes a value as `{key}`.

The `project-setup` skill fills every row from the repository. Write `none` when a key does not apply. Do not put secrets here.

**Status** is `unknown` (not filled yet), `found` (a file in the repository shows it), `guess` (typical for the stack, not confirmed), `confirmed` (the user said so) or `default` (the kit's own value for this stack). A skill that needs a `guess` row asks the user before relying on it. A `default` row is used without asking; the user may edit it at any time.

## Core

| Key | Value | Status | Example |
|---|---|---|---|
| `product` | | | `Acme Mobile` |
| `stack` | | | `Kotlin, Jetpack Compose, Hilt` |
| `source_globs` | | | `app/src/**/*.kt, **/*.gradle.kts` |
| `feature_code` | | | `app/src/main/java/com/acme/app/features/<name>/` |
| `feature_tests` | | | `app/src/test/java/com/acme/app/features/<name>/` |
| `unit_readmes` | | | `repo root, each build module, each {feature_code}` |
| `build_command` | | | `./gradlew :app:compileDebugSources` |
| `test_command` | | | `./gradlew :app:testDebugUnitTest --tests "com.acme.app.features.<name>.*"` |
| `test_command_all` | | | `./gradlew testDebugUnitTest` |
| `device_test_command` | | | `./gradlew :app:connectedDebugAndroidTest` |
| `test_results` | | | `app/build/test-results/testDebugUnitTest/` |
| `test_example` | | | `app/src/test/java/com/acme/app/features/license/domain/LicensePolicyTest.kt` |
| `architecture_rule` | | | `.claude/rules/architecture-standards.md` |
| `test_rule` | | | `.claude/rules/testing-standards.md` |
| `architecture_brief` | | | `.context/architecture.md` |
| `default_branch` | | | `main` |
| `version_file` | | | `app/build.gradle.kts` |
| `local_only_files` | | | `local.properties` |
| `review_focus` | | | `threads and dispatchers; nullability; early returns that skip a write` |

Notes:

- `feature_code` and `feature_tests` are path patterns. `<name>` is the feature folder. A nested feature is `<parent>/<child>`.
- `unit_readmes` lists every place that owns a unit `README.md` (see the `feature-readme` rule).
- `build_command` compiles the project without running tests. `release-implement` runs it before it reports done.
- `build_command` may be a static check (an analyzer or linter) when that is how the project verifies code without running it.
- `test_command` is `none` when the project has no automated tests yet. `feature_tests`, `test_results` and `test_example` are `none` too. The first plan then includes the test setup, and `release-implement` fills these four rows once the setup lands.
- `test_command` runs the unit tests of one feature. Write any environment it needs as part of the command (`JAVA_HOME=<path> ./gradlew …`), not as a remark; the same goes for `build_command`. In a package name a nested `<name>` uses the language's separator (`parent.child`).
- `test_command_all` runs every automated test that needs no device, emulator or running backend, across all features and modules. `release-review` and `unit-tests` run it to catch a change that breaks another feature. `none` when the project has no tests.
- `device_test_command` runs the tests that need a device, an emulator or a running backend (instrumented, end-to-end). `none` when the project has none. No skill runs it unasked.
- `test_example` is one existing test whose shape new tests should follow.
- `architecture_rule` and `test_rule` sit in the rules folder of the tool the kit was installed for: `.claude/rules/`, `.cursor/rules/` (`.mdc` files) or `.agents/rules/` (Codex and Antigravity).
- `test_rule` is the installed testing rule: test levels, doubles, naming. Skills read it when they plan, write or review tests.
- `local_only_files` are machine-local files that reviews ignore and never edit.
- `review_focus` lists the mistakes this stack makes most often, separated by semicolons. `release-review` checks them in every review. `project-setup` copies it from the stack's preset and does not ask about it. Add a line when the same mistake shows up in the project more than once; remove one that does not apply.
