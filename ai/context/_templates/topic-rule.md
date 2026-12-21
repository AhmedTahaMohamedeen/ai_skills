---
description: <one line: what must stay true, and in which code>
paths: "<the globs of the files where this can be broken>"
---

# <Topic>

<!-- SETUP NOTE — delete this block when the file is filled.
Installed at `.context/_templates/topic-rule.md`. It is kept outside the rules folder because every file in that folder is loaded as a rule.
Copy it to the rules folder (next to `{architecture_rule}`) as `<topic>.md`, the same name as its briefing `.context/<topic>.md`, with hyphens in place of underscores.
`paths` names only the folders where this topic can be broken. It is narrower than `{source_globs}`. The tool reads the line literally, so write real globs, not a `{key}`.
Keep the file short: it is loaded whenever one of those files is read. At most ten rules. Explanations stay in the briefing. -->

Background (do not duplicate here): `.context/<topic>.md`.

## Why

(One or two sentences: what breaks, and why a build or a quick read does not show it.)

## Rules

(One instruction per line, in this project's names. Each can be checked by reading the change. Each ends with the anchor of the code that shows it today, `[File.ext:symbol]`.)

- 

## In the same change

(What else must be updated when this code changes. Delete the lines that do not apply.)

- The matching line in `.context/<topic>.md`, with its "Checked against the code" date.
- The Invariants or Side effects line of the unit README that names this behavior.
- A test for each rule above that a unit test can prove (see `{test_rule}`).
