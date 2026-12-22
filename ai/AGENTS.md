# Agent map

Start from the **one** file for the job; a skill then names the other files it needs. Do not glob `docs/`.

A value written as `{key}` is a row in the project profile, `.context/project.md`.

| Task | Read |
|---|---|
| Project paths, test command, stack | `.context/project.md` |
| Code layers / new source files | `{architecture_rule}` |
| Test levels, doubles and naming / new test files | `{test_rule}` |
| How we build (brief) | `{architecture_brief}` |
| How a feature, module or core area is built | its unit `README.md` (see **Unit READMEs**) |
| How a feature is used | `docs/features/<name>/guide/` |
| Version packets (many features per version) | `docs/updates/README.md` |

<!-- Project briefings: add one row per `.context/<topic>.md` file, for example
| Database schema | `.context/database_schema.md` |
Each briefing has a rule of the same name in the rules folder, loaded when a file under its `paths` is read. Templates: `.context/_templates/`. `project-setup` writes both. -->

`<name>` is a feature folder from `docs/features/README.md`. A nested feature is `<parent>/<child>` and keeps the same layout under `docs/features/<parent>/<child>/`.

## Skills

The release pipeline runs in this order. Each skill writes its output and stops. The user signs the brief and the plan before the next step. How far a packet got is read from the files in its folder, not from a status line. Start each step in a new session; the packet files carry everything the next step needs. `release-run` does this for steps 3 to 5 with one new subagent per step.

| Step | Skill | Writes |
|---|---|---|
| 1 | `release-brief` | `technical-brief.md` for each named feature, plus its row in the product collector |
| 2 | `release-plan` | `technical-plan.md` (work order; no source code) |
| 3 | `release-implement` | source code, unit tests, living docs |
| 4 | `release-review` | `review.md` (and a fix task if changes are needed) |
| 5 | `release-reports` | `report.md`, the feature changelog section and the Result of the packet's collector row |

Other skills:

| Task | Skill |
|---|---|
| Run steps 3 to 5 in one go after the plan is signed: implement, review, fix the findings, report; commits on a branch | `release-run` |
| A small fix in one feature, done in one session with one `fix.md` | `release-fix` |
| Fill the project profile and the architecture rule after install | `project-setup` |
| Update unit READMEs after code changed (for example after pulling another developer's work) | `unit-readme` |
| Add tests to existing code that has none, one unit at a time (for example before a refactor) | `unit-tests` |

## Unit READMEs

Code contracts live in one `README.md` per **unit**. The units are listed in `{unit_readmes}`. Template: `docs/features/_templates/unit-readme.md`. Skill: `unit-readme`. A unit README covers its whole subtree. It has a layer map or structure, then `## Contract` with Interface, Invariants, Side effects, Verification and Known gaps. Each contract line ends with an anchor, `[File.ext:symbol]`, naming the code that proves it. The repo-root README uses `## System blueprint` instead of `## Contract`. A subfolder gets a section in its unit README, not a file of its own. Update the unit README in the same change as the code. This also holds for a quick fix outside the release pipeline.

After pulling or merging another developer's changes, run `unit-readme`: it updates the README of every unit those changes touched.

## Bulk doc runs

A bulk doc run is any task that writes docs in more than one folder. Follow these steps:

1. Before writing anything, show the user the exact list of files to create or change, with the count.
2. Wait for an explicit yes to that list.
3. Write only the files on that list.

A yes to a general question ("update the docs?") is not a yes to one file per folder.

The skills are the exception: running `unit-readme` or a `release-*` skill is the yes for the files that skill's own text names.

## Do not

- Do not change the project's structure. New files follow the neighbouring files; nothing is moved, renamed or reorganised unless the user asks for it.
- Do not load `{architecture_rule}` on every task. It applies when source files are edited. `{test_rule}` applies when test files are written or reviewed.
- Do not paste architecture into guides. Formats go in `data-format.md`, HTTP in `api.md`, journeys in `guide/`.
