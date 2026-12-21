---
name: release-reports
description: >-
  Use when a brief has been implemented and the user says ship, asks for
  a release report or an implementation / testing report, or names the
  release-reports skill. Last step of the release pipeline.
---

# Release reports

Write one `report.md` for each implemented feature packet, then fill its row in the product collector and add its section to the feature changelog.

Invoke: `release-reports <version>`, plus a feature name only if several briefs exist for that version and the user wants a subset.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. If a key this skill needs is empty, ask the user.

**Paths.** `<name>` is a feature folder from `docs/features/README.md`; a nested feature is `<parent>/<child>`. Feature packet: `docs/features/<name>/updates/<packet>/`, where `<packet>` is `<version>` or an increment `<version>.<n>`. Product collector: `docs/updates/<version>/README.md`, always the plain product version. Layout, stages and freeze rules: `docs/updates/README.md`. Templates: `docs/updates/_templates/`.

**Which packets.** Take the packet names from the rows of the collector, and list the feature's `updates/` folder for increments. Then find the stage of each packet from the files in its folder, by testing the exact paths; do not trust a status written anywhere. Report a packet that has a `technical-brief.md`, is implemented, and has no `report.md` yet. Implemented means its `review.md` says Approve or Approve with nits; with no `review.md`, it means source commits after the plan's **Base**, and you tell the user the packet was not reviewed. A packet whose `review.md` says Changes needed is not reported: tell the user. A packet that already has `report.md` (older packets: `implementation.md`) is frozen: leave it. If the invoke names an increment, report that increment only.

Infer the base ref: a ref the user gave, else the plan's **Base**, else the merge-base with `{default_branch}`. Ask once if the version or the base is ambiguous.

If the packet has a `review.md`, carry the facts under its **For release-reports** heading into the report.

Living docs stay canonical: link them, do not paste them. Do not glob `docs/`. Do not edit source code. Do not rewrite briefs, plans or reviews, and do not edit their **Signed** line.

## First — bring living docs up to date

Do this before writing the report, for each touched feature:

1. **Unit README.** Run `unit-readme <unit>` for every unit whose source this version's change touched. It fixes the README lines the code does not match, including any the review's findings name. Behaviour the review found untested goes under the README's Verification, not Known gaps.
2. **Other living docs.** For each file in the plan's **Living docs** list (`guide/`, `data-format.md`, `api.md`, …): if the landed change affects it and the file does not yet say so, update it to match what landed. Do not touch a file the change does not affect.
3. **Record it.** In `report.md`, under **Living docs**, list each file and its status: updated during implementation, updated at report time (both when both happened), or not affected.

The report is written only after these docs match the code, so a frozen packet never points at an outdated README or guide.

## Write — each touched feature

One file, `docs/features/<name>/updates/<packet>/report.md`, from `_templates/report.md`. Do not write a packet README or a separate file per report kind.

- **Header.** Date, the goal sentence from the brief, the base ref, and **Result**: one sentence, about 30 words at most, saying what landed and then what is still open. The collector row reuses this line.
- **Landed, Slipped, Intentional deviations, Touch list, PRs / commits** — what landed against the brief. Slippage goes here.
- **Living docs** — the list from the step above.
- **Testing** — the build check and test counts from commands you run now: `{build_command}`, `{test_command}` and every other test command the plan names, counted from `{test_results}` where the tool prints no counts. The review's fail-without-the-fix proof is not re-run here; quote it as "from review.md". **Test cases** come from the plan's Testing tables with the plan's IDs (from the brief's Cover when there is no plan): ID, the `AC-n` it proves, case, description, result. Every criterion appears in at least one row; one that nothing tested is a row with result Gap. A test name is one that exists. A manual check is a row with result Manual this version only if the user confirms the run, otherwise Gap. **Gaps** are the cases whose result is Gap, plus the plan's **Not tested** items and anything the review found untested. Do not invent cases. When tests were added to the feature after this packet, give the total you ran and say how many are this packet's.
- **Performance** — only if something was measured this version: method, device, numbers. Otherwise delete the section.
- **Security** — only if a threat or a control changed: the control table and the residual risk, linking the living `security.md`. Otherwise delete the section.
- **Links** — the brief, the plan and the review that exist, the feature changelog, the collector.

Delete every section that has nothing to say. A missing Performance or Security section means it does not apply; do not write "not applicable".

## Write — the two index lines

After `report.md` exists, write each fact once:

1. **Feature changelog** `docs/features/<name>/updates/CHANGELOG.md` (from `_templates/feature-changelog.md` if missing): one section for this packet at the top of the sections (below `[Unreleased]` if the file has one), saying what changed as the user sees it, linking `report.md`. This file is also the index of the feature's packets; there is no separate `updates/README.md`.
2. **Collector row** in `docs/updates/<version>/README.md`: find the row `release-brief` added for this packet, set its Result to the report's **Result** line and replace its brief link with a link to `report.md`. If the row or the file is missing, add it from `_templates/product-readme.md`. In an older table with no Result column, put the link and the Result line in the packet's existing cell and leave the rest of the file, including lines about report files that are no longer written. Do not read or rewrite other packets' rows, and do not copy report text into the collector.

Nothing else is written under `docs/updates/`. `docs/updates/CHANGELOG.md` lists versions, not packets: leave it, unless it is missing (create it from `_templates/product-changelog.md` with one line for each version folder under `docs/updates/`), or this run closes the version and the user says so; then set the date on the version's line and **Closed** in the collector.

A collector or changelog that already exists in another shape keeps it: add your entry in that file's own style.

Do not create packets for untouched features.

## Freezing

After this run, **that feature's** packet is frozen. The collector is closed only when the version is closed. Until then another feature or increment may be added to it; already-reported packets are never rewritten.

## Skip rules

No "TBD". Do not invent numbers, QA results or controls. A fact taken from `review.md` and not re-run says so.

Drop the template's header block. A template link whose target does not exist is left out.

**Dates.** A date is the day the report is written. If `{version_file}` is still below this version, add "not released" next to it.

Change `{version_file}` only if the user asked.

## Last — report

First check that every relative link in the files you wrote or changed points at a file that exists, and fix the broken ones.

Tell the user: the files written, the living-doc lines changed, anything still open (the version not bumped, project docs the packet made false, review nits not applied), and that nothing is committed. A frozen packet should be committed together with the README lines it changed.
