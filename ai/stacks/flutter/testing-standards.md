---
description: Enforce the project's test levels, test doubles, naming and determinism rules when tests are created, edited or reviewed.
paths: "lib/**/*.dart, packages/**/*.dart, test/**/*.dart"
---

# Testing standards

Stack preset: **flutter**. Layers and their names: `{architecture_rule}`. Commands: the test rows of `.context/project.md`.

## 1. Test levels

| Level | Proves | Runs with | Folder |
|---|---|---|---|
| Unit | one Bloc, repository or mapper, with its collaborators replaced | `{test_command}` | `test/features/<name>/` |
| Widget | what one screen shows for a given state, and the event it sends | `{test_command}` | `test/features/<name>/` |
| Package unit | one package in isolation | `flutter test` in the package | `packages/<pkg>/test/` |
| Device | the app on a device or emulator | `{device_test_command}` | `integration_test/` |

Use the lowest level that can prove the behavior.

## 2. What each layer is tested with

| Layer | Test level | Collaborators replaced by | Assert on |
|---|---|---|---|
| Mapper | unit | none | the entity for a given DTO |
| Repository implementation | unit | fake `ApiClient` | the entity; the `Failure` for each network error |
| Bloc | unit | fake repository | the sequence of states |
| Screen | widget | fake repository registered in GetIt | what is shown, and the event sent |
| DI, router | not unit-tested | | reviewed by reading |

Tools: `flutter_test` only. Bloc states are collected from `bloc.stream`.

## 3. Test doubles

- Hand-written **fakes** that implement the domain interface. No mocking library.
- A fake used by one test file is private in that file (`_FakePostsRepository`). One shared by several files sits beside them as `fake_<name>.dart`.
- Assert on a call count only when the call is the behavior (a write, a send, a delete).

## 4. Naming and shape

- Test file: `<source file>_test.dart`, in `test/` under the same path the source has in `lib/`.
- One `group` per type, one behavior per `test`. The name says the condition and the expected result.
- Body in three parts: given, when, then. Compare whole `Equatable` values.
- A test from a release packet starts with the plan's ID (`ut01_…`) and names its criterion; in an increment packet the criterion carries the packet (`1.2.0.1 AC-1`). One from `release-fix` names its packet and criterion. One from `unit-tests` starts with `ct01_…`.

## 5. Determinism

- No real network, clock, randomness or `Future.delayed`. Control pending work with a `Completer` in the fake.
- A test that needs time to pass (a timeout, a debounce) runs under `testWidgets` and moves its fake clock with `tester.pump(duration)`, also in a package with no widgets.
- Widget tests: `await getIt.reset()` in `setUp`, register fakes, use `SharedPreferences.setMockInitialValues`.
- Tests pass in any order and when run alone.

## 6. What must have a test

- Every acceptance criterion of a release packet, or a stated reason under the plan's **Not tested**.
- Every line under **Invariants** in a unit README, or a line under **Verification** saying why not.
- A fixed bug: a test that fails without the fix.

## 7. Review checklist

- [ ] Lowest level that can prove the behavior
- [ ] It fails when the behavior it names is broken
- [ ] Fakes, not a mocking library
- [ ] No real network, clock, randomness or delay
- [ ] It calls the unit's interface only
- [ ] File path mirrors the source path
