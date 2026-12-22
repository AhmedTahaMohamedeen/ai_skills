# Release updates

Product-wide index, version list, templates and **per-version collectors**. Feature detail stays under `docs/features/<name>/updates/<version>/`. These are **not** a second architecture spec.

## Layout

```text
docs/updates/
  README.md
  CHANGELOG.md               ← one line per product version, linking its collector
  _templates/
  <version>/
    README.md                ← the collector: one row per packet. The only file here.

docs/features/<name>/updates/
  CHANGELOG.md               ← this feature's changes, one section per packet; also its packet index
  <version>/                 ← brief + plan + review + report for this feature only
  <version>.<n>/             ← later change to the same feature while the product version is open (1.2.0.1);
                               a small fix has one file here, fix.md
```

`<name>` is a feature folder from `docs/features/README.md`. A nested feature is `<parent>/<child>` and uses the same packet layout under `docs/features/<parent>/<child>/updates/`.

## Files

| File | Written by | Where |
|---|---|---|
| `technical-brief.md` | `release-brief` | feature packet, plus a row in the collector |
| `technical-plan.md` | `release-plan` | feature packet only |
| `review.md` | `release-review` | feature packet only |
| `report.md` | `release-reports` | feature packet, plus the Result of its collector row and a section in the feature changelog |
| `fix.md` | `release-fix` | fix packet only, plus a row in the collector and a section in the feature changelog |

A packet has at most four files. `report.md` is the one report: what landed, the tests, and performance or security only when there is something to say. No "TBD".

## Stage of a packet

The stage is the files in the packet folder. Nothing else records it, so it cannot go out of date. A skill finds the stage by testing these exact paths.

| Files present | Stage | Next |
|---|---|---|
| `technical-brief.md` | briefed | sign the brief, then `release-plan` |
| + `technical-plan.md` | planned | sign the plan, then `release-implement` |
| the same files, and source commits after the plan's **Base** | implemented | `release-review` |
| + `review.md`, verdict Changes needed | reviewed, not approved | `release-implement <version> fix`, then `release-review` again |
| + `review.md`, verdict Approve or Approve with nits | reviewed | `release-reports` |
| + `report.md` | reported, frozen | none |
| `fix.md` alone | fixed, frozen | none |

The files cannot say whether the code has landed: a planned packet and an implemented one hold the same files. That one stage is read from git (`git log <Base>..HEAD` on the feature's source) and then from the review, never from a status line.

The **Signed** line of a brief or a plan records the user's approval and its date. It is not a stage: it does not change after the code lands.

**Finding a version's packets.** The collector is the list: read the rows of `docs/updates/<version>/README.md` for the packet names, then test the files in each packet folder. Listing one feature's `updates/` folder (to find its increments) is allowed. Do not search `docs/` any other way.

A packet reported before this layout has `implementation.md` and other report files instead of `report.md`. It counts as reported and stays as it is. A brief or plan written before this layout says `**Status:** signed (<date>)`; that counts as signed.

## One place for each fact

| Fact | Where it is written | Who writes it |
|---|---|---|
| What a packet changed, for the user | one section in `docs/features/<name>/updates/CHANGELOG.md` | `release-reports`, `release-fix` |
| Which packets a version holds, and each one's result | one row in `docs/updates/<version>/README.md` | `release-brief` adds it, `release-reports` fills the Result |
| Which versions exist | one line in `docs/updates/CHANGELOG.md` | `release-brief`, when it opens a version; whichever skill first finds the file missing creates it |
| The detail | the packet's `report.md` | `release-reports` |

A collector row is a one-line result and a link. Use the collector to find packets, not to learn what a feature does: that is in the packet. Do not copy report text into it.

**Files that predate this layout.** They keep their shape. In an old collector table with no Result column, put the report link and the Result line in the packet's existing cell; leave its other lines and its other files (an old collector-level `technical-brief.md`) as they are, even where they describe report files that are no longer written. In an old feature changelog, add the new section at the top of the sections, below `[Unreleased]` if there is one.

## Versions and increments

A **version** is one collector for **every** feature that ships in it. Add another feature to the same `<version>/README.md` (new feature brief → plan → implement → review → report). Do not open a new product version folder only because a second feature is touched.

If the **same** feature already has a report for this version, its next change is an increment packet `<version>.<n>` (`1.2.0.1`, then `1.2.0.2`). Do not rewrite the frozen packet. The product collector folder stays the plain product version.

## How to run a task

```text
1. release-brief                    ← feature brief(s) + a row in the collector
2. You sign the new feature brief(s)
3. release-plan <version>           ← technical-plan.md (work order; no source code)
4. You read the read-back (one example per criterion), correct it, and sign the plan
5. release-implement <version>
6. Commit if the working tree is mixed
7. release-review <version>         ← review.md; fix and re-review if changes are needed
8. release-reports <version>        ← report.md + the collector row's Result + the feature changelog
9. Freeze that feature's packet. Close docs/updates/<version>/README.md only when the version is closed.
```

Steps 5 to 8 can run as one command, `release-run <version>`: it starts a new subagent for each step, repeats fix and review while that closes findings (up to four times), and commits the code on a branch. It asks nothing after it has started, so the plan must be closed when you sign it. With several signed packets, the plans' **Depends on** lines set the order, and independent packets run at the same time. `review.md` and the report are left for you to read and commit.

A small fix skips all of this: `release-fix` does it in one session and writes one file, `fix.md`. It refuses a change that is too big for it.

Run each step in a **new session** (a new subagent counts, which is how `release-run` does it). The brief and the plan are the handoff between steps, so nothing depends on what an earlier chat remembers. Run `release-review` in a different session from `release-implement`, and with a different model or agent when you can: a reviewer that did not write the code does not share its assumptions.

Acceptance criteria are numbered in the brief (`AC-1`, `AC-2`, …) and traced by ID through the plan's steps, the tests, the review table and the report.

Templates: [`_templates/`](_templates/).

## Links

- [Product changelog](CHANGELOG.md)
- [Features](../features/README.md)
