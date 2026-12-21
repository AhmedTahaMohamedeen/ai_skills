---
description: Enforce this project's structure, state flow, error handling and wiring when source files are created, edited or reviewed.
paths: "src/**"
---

# Architecture & standards

Stack preset: **web** (minimal). It fixes the folder shape only; the framework, state library and error type are the project's choice. `project-setup` adds the sections this file leaves out, from the code or from the user's answers.

Briefing (do not duplicate here): `{architecture_brief}`.

## 1. Layers

```text
src/features/<name>/
├── ui/        pages and components of this feature
├── state/     state holders (store slice, hooks or services)
├── api/       calls to the backend and response mapping
└── model/     the types this feature works with
src/shared/    UI components, API client, utilities used by several features
src/app/       entry point, router, providers
```

- A component renders state and sends actions. It does not call the backend.
- `state/` calls `api/`. `api/` is the only place that knows URLs and response shapes.
- A feature does not import another feature's `ui/`, `state/` or `api/`. What two features need goes in `src/shared/`.

## 2. Errors

- `api/` turns a failed request into the project's one error type. Components show it; they never read a raw response.

## 3. Keep the existing structure

- A new file goes where neighbouring files of the same kind are, with their naming.
- Do not move, rename or reorganise existing files or folders, and do not introduce a new layer or folder convention.
- Existing code that follows another pattern stays as it is. A new feature follows this file.

A structure change happens only when the user asks for it in a brief.

## 4. Review checklist

- [ ] New files sit in `ui/`, `state/`, `api/` or `model/` of their feature
- [ ] No backend call from a component
- [ ] No import from another feature's folders
- [ ] No file was moved or renamed, unless the brief asked for it
- [ ] Structural edits updated the unit README
- [ ] `{build_command}` reports no issues
