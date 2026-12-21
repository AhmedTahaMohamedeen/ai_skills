# Question bank

Fill from the user's write-up and discovery first. Ask only the gaps that change the scope or what the user sees, in one message, each with a recommended answer. Each field maps to `docs/updates/_templates/technical-brief.md`.

This skill is **brief only**. Planning is `release-plan`. Coding is `release-implement`. The report is `release-reports`.

| Field | Ask if missing | Notes |
|---|---|---|
| Version | e.g. `1.2.0`, or an increment `1.2.0.1` | Packet folder name. The product collector is the plain product version (`docs/updates/1.2.0/README.md`). If this feature already has a reported packet for that version, the new brief is an increment, not a rewrite. A new product version folder opens only when the current one is closed. |
| Features | folder names from `docs/features/README.md` (nested: `<parent>/<child>`) | **Only** these get briefs. Names only. |
| Goal | one sentence for this version of this feature | Per feature. |
| In scope | what this version will do | Concrete, this feature only. |
| Out of scope | what this version will not do | Explicit exclusions. |
| Acceptance | testable criteria | Numbered `AC-1`, `AC-2`, … One check per criterion. Not a QA matrix. |
| Unit tests | skip or cover, when unclear | Infer first. Required defaults to yes, also when the project has no tests yet. Suite is "add first" if `{feature_tests}` is empty. Propose Cover bullets from Acceptance. |
| Related features | other feature folder names | Depends on / affects. Empty is fine. |
| Constraints and risks | hard limits: hardware, security, offline, schedule | Empty only if the user says there are none. |
| Open questions | anything the notes do not settle, from the user or found in code | Record the answer, or the reading you assumed and "not answered". |

## Do not ask

- Folder trees, dependency-injection graphs or an architecture dump (link living docs).
- Test matrices, metrics or UI scenarios the user did not ask for. Cover bullets from Acceptance are required and are not invention.
- Extra features the user did not name.
- Base ref, performance numbers or security findings (those belong to the report).
