---
description: Feature packets and product version collectors under docs/updates are frozen release deltas, not living specs.
paths: docs/updates/**/*.md, docs/features/**/updates/**/*.md
---

# Release packets

`docs/features/<name>/updates/<version>/` is the **feature packet**. `<name>` is a feature folder; a nested feature is `<parent>/<child>`. A later change to the same feature while the product version is open uses an **increment packet** `<version>.<n>` (`1.2.0.1`, then `1.2.0.2`). `docs/updates/<version>/README.md` is the **product collector**: one file that lists the version's packets, one row each, even when features have increment packets. A small fix made with `release-fix` is a **fix packet**: an increment folder that holds one file, `fix.md`. `_templates/` and the root changelog and README are not packets.

```text
How we build              →  AGENTS.md + {architecture_brief} + {architecture_rule}
How this feature is built →  {feature_code}README.md
How this feature is used  →  docs/features/<name>/guide/README.md
What this feature shipped →  docs/features/<name>/updates/<version>/
What this feature changed →  docs/features/<name>/updates/CHANGELOG.md
What this version shipped →  docs/updates/<version>/README.md
Which versions exist      →  docs/updates/CHANGELOG.md
```

`{key}` values come from the project profile, `.context/project.md`.

## Rules

- **One report.** A reported packet has `technical-brief.md`, `technical-plan.md`, `review.md` and `report.md`. `report.md` holds what landed, the tests, and a Performance or Security section only when something was measured or a control changed. There is no packet README and no separate file per report kind. A fix packet has only `fix.md`. No "TBD".
- **One collector file.** `docs/updates/<version>/README.md` has one row per packet: goal, a one-line result, a link. `release-brief` adds the row, `release-reports` fills its Result, `release-fix` adds a fix row. Do not rewrite other rows and do not copy report text into it. Read it to find a version's packets; take what a feature does from the packet, not from the row.
- **One changelog entry.** A packet's change is described once, as a section in `docs/features/<name>/updates/CHANGELOG.md`, which is also the index of that feature's packets. `docs/updates/CHANGELOG.md` lists product versions only, one line each, linking the collector.
- **Stage comes from the files.** A packet is briefed, planned, reviewed or reported according to the files in its folder (`docs/updates/README.md` has the table). Do not write a stage anywhere, and do not trust one you read: test the path. Whether a planned packet is implemented is read from git, from the commits after the plan's **Base**. The **Signed** line of a brief or plan records the user's approval only.
- **Freeze.** A feature packet is frozen once its `report.md` or `fix.md` is written. The collector is closed when the version is closed; work after that goes in a new version folder. A later change to the same feature while the version is still open goes in a new increment packet; do not rewrite the frozen brief. Slippage is recorded in `report.md`.
- **Older packets.** A packet reported with `implementation.md`, `testing.md` and the other separate files stays as it is and counts as reported. A collector or changelog that already exists in another shape keeps it: add your entry in that file's own style.
- Do not paste architecture or living feature READMEs into a packet. Link them.

Skills, in order: `release-brief`, `release-plan`, `release-implement`, `release-review`, `release-reports`. `release-run` carries a signed plan through the last three, with fixes in between. A small fix: `release-fix` alone.
