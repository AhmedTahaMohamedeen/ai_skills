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
- `build_command` compiles the project without running tests. `release-implement` runs it before it reports done. A tool that skips work it considers up to date prints no issues then: the plan's Baseline names the option that forces a full recompile, and later skills measure the same way.
- `build_command` may be a static check (an analyzer or linter) when that is how the project verifies code without running it.
- `test_command` is `none` when the project cannot run automated tests yet (no test tool set up). `feature_tests`, `test_results` and `test_example` are `none` too. The first plan then includes the test setup, and `release-implement` fills these four rows once the setup lands.
- `test_command` runs the unit tests of one feature. An environment setting that is the same on every machine is part of the command (`CI=true npm test`), not a remark; the same goes for `build_command`. A setting that differs per machine (a JDK path) goes in `.context/local.env`, never in this file. In a package name a nested `<name>` uses the language's separator (`parent.child`).
- `test_command_all` runs every automated test that needs no device, emulator or running backend, across all features and modules. `release-review` and `unit-tests` run it to catch a change that breaks another feature. `none` when the project has no tests.
- `device_test_command` runs the tests that need a device, an emulator or a running backend (instrumented, end-to-end). `none` when the project has none. No skill runs it unasked.
- `test_example` is one existing test whose shape new tests should follow. It alone may be `none` while tests can run but no real test exists yet; skills then follow `{test_rule}` only, and the first skill that writes a test fills the row.
- `architecture_rule` and `test_rule` sit in the rules folder of the tool the kit was installed for: `.claude/rules/`, `.cursor/rules/` (`.mdc` files) or `.agents/rules/` (Codex and Antigravity).
- `test_rule` is the installed testing rule: test levels, doubles, naming. Skills read it when they plan, write or review tests.
- `local_only_files` are machine-local files that reviews ignore and never edit.
- `.context/local.env` holds this machine's settings for the commands above, one `NAME="value"` per line (`JAVA_HOME="/path/to/jdk"`). It is git-ignored and optional: with no such file the commands run as written. No passwords or tokens. A note here names the version the build needs. When a command fails because of the runtime version, ask the user for the right path and write it there.
- `review_focus` lists the mistakes this stack makes most often, separated by semicolons. `release-review` checks them in every review. `project-setup` copies it from the stack's preset and does not ask about it. Add a line when the same mistake shows up in the project more than once; remove one that does not apply.
