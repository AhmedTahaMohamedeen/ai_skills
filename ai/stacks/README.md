# Stack presets

A preset is a ready answer to "how should this project be built", chosen at setup. `project-setup` copies it into the project; after that the files belong to the project.

In the kit this folder is `stacks/`. In a project the installer puts it at `.context/_templates/stacks/`.

| Preset | Architecture rule | Testing rule | Status |
|---|---|---|---|
| `flutter` | feature slices, BLoC, GetIt, GoRouter, no use-case layer | `flutter_test`, hand-written fakes | full |
| `android` | Clean Architecture with use cases, Compose, Hilt, Kaiser / KFailure | JUnit 4, coroutines-test, fakes | full |
| `web` | `src/features/<name>/` with `ui`, `state`, `api`, `model` | none: the kit's outline is used | minimal |
| `backend` | `src/modules/<name>/` with `http`, `service`, `repository`, `model` | none: the kit's outline is used | minimal |

Each preset folder holds:

- `architecture-standards.md` replaces the installed architecture rule.
- `testing-standards.md` replaces the installed testing rule (full presets only).
- `profile.md` gives starting values for `.context/project.md`.

## What setup does with a preset

| Project | Result |
|---|---|
| New, no code | The preset is the structure. The first feature is built to it. |
| Has code, user picks a preset | The preset is the structure **for new features**. Existing code stays as it is and is recorded under "Patterns in use". Nothing is moved. |
| Has code, user picks "keep what the code has" | No preset. The rules are filled from the code. |

Moving existing code to a preset happens only when the user asks, one feature per brief.

## Adding or changing a preset

Edit the files here, in the kit. A project that already copied a preset keeps its own copy; an update of the kit never overwrites it.
