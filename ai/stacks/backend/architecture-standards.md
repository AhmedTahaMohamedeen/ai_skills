---
description: Enforce this project's structure, state flow, error handling and wiring when source files are created, edited or reviewed.
paths: "src/**"
---

# Architecture & standards

Stack preset: **backend** (minimal). It fixes the folder shape only; the language, framework and database are the project's choice. `project-setup` adds the sections this file leaves out, from the code or from the user's answers.

Briefing (do not duplicate here): `{architecture_brief}`.

## 1. Layers

```text
src/modules/<name>/
├── http/          routes, controllers, request and response shapes
├── service/       business rules of this module
├── repository/    database and external-service access
└── model/         the types this module works with
src/shared/        database client, auth, errors, utilities
src/app/           entry point, configuration, wiring
```

- A controller reads the request, calls one service method and writes the response. It holds no business rule.
- A service calls repositories. It does not know HTTP and does not build queries.
- A repository is the only place that touches the database or an outside service.
- A module calls another module through its service, not its repository.

## 2. Errors

- A service fails with the project's one error type. One handler in `src/shared/` turns it into an HTTP status. No status code is chosen inside a service.
- Input is validated at the edge, in `http/`.

## 3. Data

- A schema change is a migration file. Never edit a migration that has already run.
- Secrets come from the environment. None in source.

## 4. Keep the existing structure

- A new file goes where neighbouring files of the same kind are, with their naming.
- Do not move, rename or reorganise existing files or folders, and do not introduce a new layer or folder convention.
- Existing code that follows another pattern stays as it is. A new module follows this file.

A structure change happens only when the user asks for it in a brief.

## 5. Review checklist

- [ ] New files sit in `http/`, `service/`, `repository/` or `model/` of their module
- [ ] No business rule in a controller; no database call outside a repository
- [ ] Errors use the shared type and the shared handler
- [ ] A schema change has its own migration
- [ ] No file was moved or renamed, unless the brief asked for it
- [ ] Structural edits updated the unit README
- [ ] `{build_command}` reports no issues
