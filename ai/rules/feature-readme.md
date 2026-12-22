---
description: Unit READMEs are how a feature is built; docs/features/*/guide is how it is used; each optional docs file has a single owner.
paths: "{source_globs}, docs/features/**/*.md"
---

# Feature README and usage guide

```text
How we build              →  AGENTS.md (map) + {architecture_brief} (brief) + {architecture_rule} (enforce)
How this feature is built →  {feature_code}README.md
How this feature is used  →  docs/features/<name>/guide/README.md
Formats / HTTP / perms    →  data-format.md / api.md / permissions.md (if those files exist)
Human index               →  docs/features/<name>/README.md
```

`{key}` values come from the project profile, `.context/project.md`. `<name>` is a feature folder; a nested feature is `<parent>/<child>`.

## Unit README (how it is built)

The unit README next to the code is the **only** place for layers, entry points, data sources and data flow. Units are listed in `{unit_readmes}`.

Structure: a layer map or structure, then `## Contract` with Interface, Invariants, Side effects, Verification and Known gaps. Each contract line ends with an anchor, `[File.ext:symbol]` (a member is written with its type, `[File.ext:Type.member]`), naming the code that proves it. The repo-root README uses `## System blueprint` instead of `## Contract`. A subfolder gets a section in its unit README, not a file of its own.

Template: `docs/features/_templates/unit-readme.md`. To write or update one outside a release packet, use the `unit-readme` skill; `release-implement` and `release-fix` write theirs directly from the template.

A unit without a README gets one when the user runs the `unit-readme` skill for it, or the first time the unit is structurally touched: a source file is added, moved or removed in it, or its interface changes. An edit to a build file alone does not count. Do not create READMEs for untouched units as a side effect of another task.

## Guide (how it is used)

`docs/features/<name>/guide/README.md` covers screens, journeys and statuses. Template: `docs/features/_templates/guide.md`.

Guides are **usage**, not layer maps. Do not copy folder trees, type names or dependency-injection wiring into a guide.

## Optional docs (no empty stubs)

| File | Update when |
|---|---|
| `data-format.md` | A file format, signed payload or config schema changes |
| `api.md` | Endpoints this feature actually calls change |
| `security.md` | Threats or controls for this feature change |
| `decisions.md` | A design choice needs its reason recorded (evidenced in code) |
| `testing.md` | The manual QA matrix changes |
| `permissions.md` | Platform permissions or fallbacks change |
| `troubleshooting.md` | A new symptom → cause → check is known |

## Index

Each `docs/features/<name>/README.md` is **one purpose sentence + links**. It is never a second source of truth. Template: `docs/features/_templates/feature-readme.md`.

## Tandem rule

- **Folders, entry points, data flow:** unit README, in the same change as the code.
- **User-visible behavior:** `guide/README.md`.
- **Formats → `data-format.md`. HTTP → `api.md`.** Do not paste the same paragraph into two files.
- Do not create empty optional files.

A tiny UI copy change does not require a README or guide rewrite.

## Source edits outside a release packet

When you edit a unit's source without a `technical-plan.md` (a quick fix, a refactor), update that unit's README in the same change: fix the lines and anchors about the code you changed, add what is new, remove what is gone. Tell the user which lines you changed.

Code that arrives from someone else is not covered by this rule. Run the `unit-readme` skill after pulling or merging it.
