---
description: Enforce the project's test levels, test doubles, naming and determinism rules when tests are created, edited or reviewed.
paths: "**/src/**/*.kt"
---

# Testing standards

Stack preset: **android**. Layers and their names: `{architecture_rule}`. Commands: the test rows of `.context/project.md`.

## 1. Test levels

| Level | Proves | Runs with | Folder |
|---|---|---|---|
| Unit | one use case, repository, mapper or ViewModel, with its collaborators replaced | `{test_command}` | `app/src/test/…/features/<name>/` |
| Device | the app on a device or emulator | `{device_test_command}` | `app/src/androidTest/` |

Use the lowest level that can prove the behavior.

## 2. What each layer is tested with

| Layer | Collaborators replaced by | Assert on |
|---|---|---|
| Use case | fake `I*Repository` | the returned `FailureOrData` |
| Repository implementation, mapper | fake data source | the entity; the `KFailure` for each transport or storage error |
| ViewModel | fake repository behind real use cases | the whole `UiState` after each event, the states in between when a criterion names one (loading), and each `UiEffect` |
| Hilt modules, navigation | not unit-tested | reviewed by reading |

Tools: JUnit 4 and `kotlinx-coroutines-test`.

## 3. Test doubles

- Hand-written **fakes** that implement the domain interface, in the feature's test folder. A collaborator that is already plain in-memory Kotlin with no IO is used as it is; do not write a fake that copies it. A fake that returns scripted results in order is named `Scripted<Name>`.
- No mocking library unless the project already uses one.
- Assert on a call count only when the call is the behavior.

## 4. Naming and shape

- Test class: `<Type>Test`, in the same package as the type, under `src/test`.
- One behavior per test. The name says the condition and the expected result.
- Body in three parts: given, when, then. Compare whole data-class values.
- A test from a release packet starts with the plan's ID (`ut01_…`) and names its criterion; in an increment packet the criterion carries the packet (`1.2.0.1 AC-1`). One from `release-fix` names its packet and criterion. One from `unit-tests` starts with `ct01_…`.

## 5. Determinism

- No real network, clock, randomness or `delay` on a real dispatcher. Use `runTest` and replace `Dispatchers.Main` with a test dispatcher in a rule.
- Tests pass in any order and when run alone.

## 6. What must have a test

- Every acceptance criterion of a release packet, or a stated reason under the plan's **Not tested**.
- Every line under **Invariants** in a unit README, or a line under **Verification** saying why not.
- A fixed bug: a test that fails without the fix.

## 7. Review checklist

- [ ] Lowest level that can prove the behavior
- [ ] It fails when the behavior it names is broken
- [ ] Fakes, not a second mocking style
- [ ] No real network, clock, randomness or delay
- [ ] It calls the unit's interface only
