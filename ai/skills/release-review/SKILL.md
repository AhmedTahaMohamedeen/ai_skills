---
name: release-review
description: >-
  Use when an implementation of a signed technical-plan.md has landed and the
  user asks to review the implementation or the commit, names the
  release-review skill, or says another agent finished release-implement.
  Runs before release-reports.
---

# Release review

Review **what landed** against the signed brief and plan. Write `review.md`. Then stop.

Run this in a session that did not do the implementation. If this session wrote the code under review, tell the user and suggest a new session before continuing.

Invoke: `release-review <version>` (a feature name only if several packets exist for that version). Optional commit or range; otherwise infer.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. If a key this skill needs is empty, ask the user.

**Paths.** `<name>` is a feature folder from `docs/features/README.md`; a nested feature is `<parent>/<child>`. Feature packet: `docs/features/<name>/updates/<packet>/`, where `<packet>` is `<version>` or an increment `<version>.<n>`. Layout and freeze rules: `docs/updates/README.md`. **Finding packets.** A version's packets are the rows of its collector: read that table for the packet names, then test the files in each packet folder. Listing one feature's `updates/` folder is allowed. Take nothing else about a feature from the collector. Review a packet that has a plan, source commits after the plan's **Base**, and no `report.md`; if there are no such commits, the packet is not implemented: say so and stop.

Writes `docs/features/<name>/updates/<packet>/review.md` from `docs/updates/_templates/review.md`.

## Flow

1. **Packet.** Read `technical-brief.md` and `technical-plan.md`. The plan's **Base** is the start point. If the plan has no Base, ask the user for it.
2. **Commits.** `git log --oneline <base>..HEAD`. The implementation may be split across commits, and living docs often land in a separate one, so check every commit after the base. The commit that adds the plan is expected; a commit that changes nothing of the product (agent kit, tooling) is named and set aside. A commit that edits the signed brief or plan is a finding unless the packet records the user's approval of that change. Note the working tree state (`git status --short`); ignore `{local_only_files}`.
3. **Diff vs work order.** For each numbered plan step: landed / partly / missing / extra. Read the diff, not the commit message. Run the step's **Done when** check yourself; a check about the state before the fix is answered by step 7. Check the tests against the plan too: every row of the plan's **Testing** tables exists as a test of the case it describes. A planned test that is missing, or that asserts nothing about its case, is a **blocking** finding.
   Then fill the acceptance table: for each `AC-n` in the brief, did it land, which test proves it, and that test's result. A criterion with no step, or with no test and no stated reason, is a **blocking** finding.
4. **Do not touch.** `git diff --stat <base>..HEAD -- <paths>` for each path in the plan's **Do not touch**; for an entry that keeps part of a file, read that file's hunks. Any change is a finding unless the plan allows it.
5. **Correctness beyond the plan.** Read the changed source in full context:
   - every item in `{review_focus}`;
   - early returns and error paths that skip a write or a cleanup;
   - missing, empty and null inputs;
   - layer rules in `{architecture_rule}`;
   - the new and edited tests against `{test_rule}`: the right level, the project's doubles, no real network, clock or sleep, calls through the unit's interface only;
   - anything the brief's **Constraints and risks** names.
   Check every claim against the code. Do not trust the plan or the implementer's notes.
6. **Run tests.** Run `{build_command}` first: anything beyond the plan's **Baseline** is a finding. Clear `{test_results}` first (unless it is `none`) so the counts are fresh, then run `{test_command}` for this feature, and every other test command a plan step uses. Count tests, failures and errors from the results, clearing them between commands. Then run `{test_command_all}`: a test of another feature that passed in the plan's **Baseline** and fails now is a **blocking** finding, named with its feature. If the Baseline has no full-run counts, say so and judge each failure by reading whether this packet's diff can cause it.
7. **Prove the tests.**
   - Only if the changed source files are clean in the working tree: put them back to their Base content (`git show <base>:<path> > <path>`; all of them, so the code still compiles) and run this feature's tests.
   - Expect the tests of the fix to fail in a way that matches the bug, not with a compile error, and the tests of unchanged behavior to pass. This also answers a plan step's check about the state before the fix.
   - Then try wrong versions of the fix, one edit at a time: leave out each part of the fix in turn, and change a value or message it writes. Every wrong version must fail at least one test. A part that can be removed with all tests passing is a **nit**: name the test that would catch it.
   - A test that passes without the fix proves something only if a wrong version makes it fail. If none does, that is a **finding**: the test proves nothing.
   - Restore with `git checkout -- <file>` after each try, confirm with `git status`, and rerun the suite at the end. Do not use `git stash` or `git reset`.
   - Run this yourself even when the implementer reports having seen the tests fail: that report does not reach this session.
   **Packet with no automated tests** (the brief says Required: no): skip steps 6 and 7. Run `{build_command}`. For each `AC-n`, follow its code path from entry point to effect and check it against the brief's **Manual checks**. In the acceptance table write "manual check" under Proved by, and under Result either "confirmed by reading" or "needs a run in the app". Write `**Tests:** none in this packet` and `**Proof:** not applicable` in the header. A criterion that needs a run in the app is not a finding; list those runs for the user.
8. **Things tests cannot cover.** The plan's "not unit-tested" items (real wiring, persistence, file I/O, UI). Review them by reading the code, and say so.
9. **Living docs.** Each item under the plan's **Living docs** is present and accurate. For a unit README, check that the lines and anchors about the changed code match it, including lines the plan did not list. If the plan's own wording made a doc untrue, report it as a finding against the plan. Check formatting too (broken lists, wrong links).
10. **Verdict.** Approve / Approve with nits / Changes needed. Rank findings: **blocking** (wrong behavior, missing acceptance, do-not-touch broken, test proves nothing) or **nit**.
11. **Write `review.md`.** If changes are needed, include the fix task. Give the user the verdict, test counts, proof result and findings in chat.

## review.md

```markdown
# Review — <name> <packet>

**Verdict:** Approve | Approve with nits | Changes needed
**Commits:** <sha> <subject> (…)
**Tests:** <n> passed, <f> failed (<suite / command>)
**Proof:** <test> fails without the fix (<expected vs actual>); restored, suite passes.

## Acceptance
| ID | Landed | Proved by | Result |
|---|---|---|---|
| AC-1 | yes / partly / no | <test name>, or "no test" + reason | pass / fail |

## Matches the plan
(Step → what landed, file links. Short.)

## Findings
(Blocking first, then nits. File:line, what is wrong, why it matters.)

## Not covered by tests
(What was checked by reading instead.)

## For release-reports
(Facts the report must carry: proof result, slips, where the docs commit is, related tasks to mark resolved.)

## Fix task
(Only if Changes needed. Self-contained Markdown the user pastes to the implementing agent: context, exact files, what to change, acceptance, how to run tests. No references to this chat.)
```

## Hard stops

- Do not fix the code yourself unless the user asks. Write the fix task instead.
- Leave no trace: every temporary edit from step 7 is restored, and the tree ends as it started, plus `review.md`.
- Do not commit, push, edit `{version_file}` or edit `{local_only_files}`.
- Do not rewrite `technical-brief.md` or `technical-plan.md`. If they were wrong, say so in Findings.
- Write only `review.md`. The report, the changelog and the collector row belong to `release-reports`.
- Do not glob `docs/`.
- Do not invent findings to look thorough. "No blocking findings" is a valid result.
