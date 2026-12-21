---
name: release-brief
description: >-
  Use when the user pastes manager notes or requirements for a feature change,
  asks for a technical brief, or names the release-brief skill. First step of
  the release pipeline, before any plan or code exists.
---

# Release brief

Interview the user, write one technical brief per named feature change, add it to the product collector. Then stop.

Invoke: `release-brief` plus notes. Include the version and feature names if known.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. If a key this skill needs is empty, ask the user.

**Paths.** `<name>` is a feature folder from `docs/features/README.md`; a nested feature is `<parent>/<child>`. Feature packet: `docs/features/<name>/updates/<packet>/`, where `<packet>` is `<version>` or an increment `<version>.<n>` (`1.2.0.1`). Product collector: `docs/updates/<version>/README.md`, always the plain product version; it is the only file in that folder. Layout and freeze rules: `docs/updates/README.md`.

Question bank: [questions.md](questions.md). Next: the user signs the brief by saying it is approved, which accepts the recommended answer of every open question they did not answer otherwise; replace `not yet` on the **Signed** line with that date then, and end every open question with "answered <date>", including those you settled yourself, which the approval accepts. **Signed** records the approval only: no skill edits it afterwards. After that `release-plan`, then `release-implement`.

## Flow

1. Take the user's requirements in their own words.
2. Resolve the feature name(s) against `docs/features/README.md`. Confirm a new name with the user if it is not in that index.
3. Discover the existing feature (named paths only; **do not glob `docs/`**). See Discovery. Read `{version_file}`: if the brief's version is older than the current one, ask.
4. Restate current behavior against the request to the user, and keep it as the **Today** line under Goal. If the code does not do what the notes say it does, say so and write what the code does. Infer every field in [questions.md](questions.md) from the write-up and the code first. Then ask, **in one message**, only the questions whose answer changes the scope or what the user sees: at most five, each with the answer you recommend, so the user can reply "ok" to take them all. Everything else you settle yourself and list under **Open questions** with your reading.
5. Number the acceptance criteria `AC-1`, `AC-2`, … One testable statement each. Later skills trace every criterion by its ID, so do not merge two checks into one criterion.
6. Write one brief per named feature **change**: `docs/features/<name>/updates/<packet>/technical-brief.md`, from `docs/updates/_templates/technical-brief.md`. If that feature already has a reported packet for this product version, do **not** rewrite it; write the next increment packet instead. Name it the way the feature's existing increment folders are named; if they do not follow `<version>.<n>`, ask which number to use. An earlier packet of the same feature that is still open (no report) is left as it is: write a separate packet, name the open one under **Constraints and risks**, and ask which lands first. Drop the template's header block (the "(template)" heading and its instructions) and delete empty sections. Link living docs; no folder trees or dependency-injection graphs. A link to a file that does not exist yet (a changelog, a guide) is written as plain text with "not written yet".
7. Add this packet to the product collector `docs/updates/<version>/README.md`: one row with the packet, the goal sentence, Result `open` and a link to the brief. If the file is new, create it from `_templates/product-readme.md` (**Opened** is the day the first brief was written) and add this version's line to `docs/updates/CHANGELOG.md`. If that file is new too, create it from `_templates/product-changelog.md` with one line for every version folder already under `docs/updates/`, and repair a feature changelog header that says it does not exist. When the collector already lists another feature, rewrite its **Goal** line to cover both. The collector is an index: do not copy the brief into it, and do not read or rewrite the other rows. Do not write a stage in the row; the files in the packet folder are the stage. A collector that already exists in another shape keeps it: add your entry in that file's own style. A second feature does not open a new product version.

## Discovery

Read only these paths. Skip one that is missing.

- Built: `{feature_code}README.md`
- Used: `docs/features/<name>/guide/README.md`
- If they exist: `docs/features/<name>/data-format.md`, `api.md`, `security.md`, `testing.md`, `permissions.md`, `troubleshooting.md`, `decisions.md`
- Prior packets: `docs/features/<name>/updates/CHANGELOG.md`, the folder names under `docs/features/<name>/updates/`, and `docs/updates/<version>/README.md`. A packet with no `report.md` (older packets: no `implementation.md`) and no `fix.md` is still open: read its brief and its review if it has one.
- Unit tests: `{feature_tests}` (empty means no suite)

New feature: confirm a folder name that matches `{feature_code}`. Do not invent source code.

Then open the source files the unit README names for the behavior this request touches, and what they call. The brief must describe what the code does today, and the cause of a bug is often one call below where the README stops. If the unit README is missing or disagrees with what you read, tell the user and suggest running `unit-readme <name>` first.

**Is the README behind the code?** `git log -1 --format=%H -- <unit README>`, then `git diff --name-only <that commit>..HEAD -- <unit folder>`. If source files changed after the README did, do not rely on it for them: read those files for the behavior this request touches, write **Today** from the code, and note "unit README behind the code" with the file names under **Constraints and risks**.

## Unit tests

After Acceptance is known, fill **Unit tests** on the brief:

- **Required** defaults to **yes**. It is **no** only if the user says the change is UI copy only, or confirms a skip.
- **Suite:** if `{feature_tests}` is missing or empty, **none exist — add first**. Otherwise **extend existing**.
- **Cover:** suggest bullets by rewriting Acceptance as behaviors, not type names. Each bullet starts with the criterion it proves (`AC-1: …`). A criterion with no Cover bullet needs a reason (for example, UI only). Ask only if skip or cover is unclear.

The brief holds Cover bullets only. Test source and full QA matrices are written later.

**Project with no tests** (`{test_command}` is `none`): Required is still **yes**, and Suite is **none exist — add first**. `release-plan` then plans the test setup. Use **Manual checks** only for a criterion no automated test can prove.

## Hard stops

- Do not edit source code or `{version_file}`.
- Write only: feature brief(s), this packet's row in the collector, and the version's line in the product changelog when the version is new. The report and the feature changelog belong to `release-reports`.
- Do not invent QA matrices, performance numbers or security findings.
- In an existing collector, change only the row you add and, when a feature joins, the version's Goal line. Check that the links you wrote point at files that exist.
- Write briefs only for features the user **named** after discovery.
- Record what discovery found beyond the notes: a risk goes under **Constraints and risks** marked "found in code"; a choice the notes do not settle goes under **Open questions** with the reading you assumed. Do not settle it silently.
- Do not rewrite another feature's brief when adding a feature to the same version. Do not rewrite a packet that already has a report; the next change is an increment. Do add the new packet's row to the collector.
