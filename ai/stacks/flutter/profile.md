# Profile values: flutter

Copied into `.context/project.md` by `project-setup`. Each is a **guess** until the repository confirms it.

| Key | Value |
|---|---|
| `stack` | `Flutter, flutter_bloc, get_it, go_router` |
| `source_globs` | `lib/**/*.dart, packages/**/*.dart` |
| `feature_code` | `lib/features/<name>/` |
| `feature_tests` | `test/features/<name>/` |
| `unit_readmes` | `repo root, each package under packages/, each {feature_code}, lib/core, lib/app` |
| `build_command` | `flutter analyze` |
| `test_command` | `flutter test test/features/<name>/` |
| `test_command_all` | `flutter test` |
| `device_test_command` | `none` |
| `test_results` | `none` |
| `version_file` | `pubspec.yaml` |
| `review_focus` | `emit, setState or context used after an await with no isClosed or mounted check; a controller, subscription, timer or focus node that is not disposed or cancelled; a second event that starts while the first still runs (double tap, concurrent handlers) and overwrites newer state; a state that drops the data on screen when it turns to loading or error; a loading or error state that is never left; a null or missing API field cast without a check; an exception that leaves the repository instead of becoming the project's failure type; a bloc or cubit created in build, or provided above the route that should own it; navigation or a snackbar triggered from build instead of a listener; a form that can be submitted twice; a long list built without lazy loading` |
