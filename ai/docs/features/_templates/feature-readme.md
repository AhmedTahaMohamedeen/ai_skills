# Feature index page (template)

Copy to `docs/features/<name>/README.md`. One purpose sentence and links only. List only the files that exist; delete the other rows. The `updates/` row is added by the skill that writes `updates/CHANGELOG.md` (`release-reports` or `release-fix`). This page is never a second source of truth.

# <name>

(One sentence: what this feature does for the user.)

Code: `<path of this feature's code>`

| Doc | Role |
|---|---|
| [Unit README](<relative path to the unit README>) | How it is built |
| [guide/README.md](guide/README.md) | How it is used |
| [data-format.md](data-format.md) | External format contract |
| [api.md](api.md) | HTTP this feature calls |
| [security.md](security.md) | Threats and controls |
| [decisions.md](decisions.md) | Why the design is this way |
| [testing.md](testing.md) | Manual QA matrix |
| [permissions.md](permissions.md) | Platform permissions |
| [troubleshooting.md](troubleshooting.md) | Symptom → cause → check |
| [updates/](updates/CHANGELOG.md) | Version packets |
