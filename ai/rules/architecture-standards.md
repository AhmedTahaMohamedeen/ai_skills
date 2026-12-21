---
description: Enforce this project's structure, state flow, error handling and wiring when source files are created, edited or reviewed.
paths: "{source_globs}"
---

# Architecture & standards

<!-- SETUP NOTE — delete this block when the file is filled.
This file is owned by the project. It records the structure the code has today; it prescribes nothing new.
The `project-setup` skill answers each `<fill>` prompt from the code, in this project's own names, with one short example copied from a real file and its path.
A section the project has no answer for is deleted, and the remaining sections are renumbered.
Nothing here assumes a particular architecture: write what the code does. -->

Briefing (do not duplicate here): `{architecture_brief}`. This file is the enforceable checklist. Load it when editing source files, not on every task.

Stack: `{stack}`.

---

## 1. Layers

`<fill: the layers or steps the code has, from the UI down to storage and network, as a diagram with the folder of each>`

`<fill: one line per layer: what it does, what it may call, what it never calls>`

`<fill: naming of the types and files in each layer>`

`<fill: one real example of a type calling the layer below it, with its file path>`

## 2. State flow

`<fill: how the UI reads state, how user actions reach the state holder, who may write state>`

`<fill: how one-off effects (navigation, messages) and loading are modeled>`

`<fill: the state types in use, with one example file for each shape>`

## 3. Models

`<fill: which model types exist (one per API object, or separate domain / transport types), where parsing and mapping live, with one example>`

`<fill: where a model used by one feature goes, and where a shared one goes>`

## 4. Errors

`<fill: the error type or types, whether errors are thrown or returned, where transport failures are converted, and where they are finally handled, with one example>`

## 5. Folder structure

```text
<fill: the folder tree of one feature, with the role of each folder>
```

`<fill: folders that only some features have>`

Shared plumbing: `<fill: shared folders and what each holds>`

Shared UI: `<fill: shared UI folders>`

## 6. Wiring

`<fill: how a type gets its dependencies (injection framework, constructor defaults, providers), and where app-wide and per-feature registration lives, with one example>`

`<fill: how routes or entry points are registered>`

## 7. Concurrency

`<fill: the rules the code follows for async work: lifecycle, cancellation, threads or executors, stale results, with one example>`

## 8. Keep the existing structure

The structure of this project is what the code has today. Work inside it.

- A new file goes where neighbouring files of the same kind are, with their naming.
- Do not move, rename or reorganise existing files or folders.
- Do not introduce a new layer, base class or folder convention.
- Where the code follows more than one pattern, new code in an existing feature follows that feature. A new feature follows the pattern marked **preferred** below.

A structure change happens only when the user asks for it in a brief, and then only for the files that brief names.

Patterns in use:

| Point | Patterns found (with a feature that uses each) | Preferred for new code |
|---|---|---|
| `<fill>` | `<fill>` | `<fill: the user's answer, or "not decided">` |

## 9. Review checklist

Before accepting generated or edited code:

- [ ] New files sit next to files of the same kind and follow their naming
- [ ] `<fill: one check per rule in sections 1–7, in this project's names>`
- [ ] No file was moved or renamed and no folder was reorganised, unless the brief asked for it
- [ ] Structural edits updated (or created) the unit README; user-visible behavior updated `docs/features/<name>/guide/` (see the `feature-readme` rule)
- [ ] `{build_command}` reports no issues
