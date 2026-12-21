# <product> — architecture briefing

<!-- SETUP NOTE — delete when filled. Installed at `.context/architecture.md`; filled by the project-setup skill. -->

One page: enough to place a new file correctly. The enforceable checklist with examples is `{architecture_rule}`; do not repeat it here. Task → file map: `AGENTS.md`.

(One sentence: the architecture style of this project.)

---

## Call chain

```text
<the real chain in this project, from the UI to storage or network, one arrow per step>
```

(One line on the direction of dependencies, and where the code departs from it.)

---

## Feature folders

`<path pattern of a feature folder>`

| Folder | Role |
|---|---|
| `<name>/` | (one line) |

How a feature is built: the unit README in its folder.

---

## Shared plumbing

(App-wide folders and what each provides. One line each. Say so if the project has no injection framework.)

- 

---

## Cross-cutting (do not paste here)

| Topic | Briefing | Rule |
|---|---|---|
| (topic) | `.context/<topic>.md` | `<rules folder>/<topic>.md` |

(Replace the table with "None yet." if there are no topic briefings. Templates: `.context/_templates/topic.md` and `.context/_templates/topic-rule.md`.)

---

## Documentation

Four roles. Do not copy the same content into more than one.

```text
How we build              →  this file + {architecture_rule} (enforced)
How this feature is built →  the unit README next to its code
How this feature is used  →  docs/features/<name>/guide/README.md
Human index               →  docs/features/<name>/README.md
```

Formats → `data-format.md`. HTTP → `api.md`. Journeys → `guide/`. Structure → unit README. No empty stubs. Tandem rule: the `feature-readme` rule.
