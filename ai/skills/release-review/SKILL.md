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

**Unattended.** When `release-run` started this stage, follow `release-run/unattended.md` (next to this skill's folder): it says what to do wherever this skill says to stop or ask.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. Machine settings: when `.context/local.env` exists, load it in the same shell call as every profile command, from the repo root: `set -a; . .context/local.env; set +a; <command>`. If a key this skill needs is empty, ask the user.

**Paths.** `<name>` is a feature folder from `docs/features/README.md`, or a new feature that so far exists only as its packet folder under `docs/features/` (it joins that index when its code lands); a nested feature is `<parent>/<child>`. Feature packet: `docs/features/<name>/updates/<packet>/`, where `<packet>` is `<version>` or an increment `<version>.<n>`. Layout and freeze rules: `docs/updates/README.md`. **Finding packets.** A version's packets are the rows of its collector: read that table for the packet names, then test the files in each packet folder. Listing one feature's `updates/` folder is allowed. Take nothing else about a feature from the collector. Review a packet that has a plan, source commits after the plan's **Base**, and no `report.md`; if there are no such commits, the packet is not implemented: say so and stop.

Writes `docs/features/<name>/updates/<packet>/review.md` from `docs/updates/_templates/review.md`.

## Flow

1. **Packet.** Read `technical-brief.md` and `technical-plan.md`. The plan's **Base** is the start point. If the plan has no Base, ask the user for it.
2. **Commits.** `git log --oneline <base>..HEAD`. The implementation may be split across commits, and living docs often land in a separate one, so check every commit after the base. The commit that adds the plan is expected; a commit that changes nothing of the product (agent kit, tooling) is named and set aside. A commit that edits the signed brief or plan is a finding unless the packet records the user's approval of that change. A commit body may list decisions taken during an unattended run, and what was not delivered: check each decision against the brief, and judge an undelivered criterion as any other missing one. Note the working tree state (`git status --short`); ignore `{local_only_files}`.
3. **Diff vs work order.** For each numbered plan step: landed / partly / missing / extra. Read the diff, not the commit message. Run the step's **Done when** check yourself; a check about the state before the fix is answered by step 7, and a check about a state in the middle of the work (a count that later steps raise) is judged on the final tree: say so. Check the tests against the plan too: every row of the plan's **Testing** tables exists as a test of the case it describes. `{test_rule}` also asks for a test, or a stated reason, for every **Invariants** line of the unit README: an invariant the packet wrote that has neither is a nit. A planned test that is missing, or that asserts nothing about its case, is a **blocking** finding.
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
6. **Run tests.** Run `{build_command}` first, the way the plan's Baseline was measured (with the full recompile, if the Baseline used one; a build that reports everything up to date shows no issues): anything beyond the plan's **Baseline** is a finding. A test run counts only if the tests really ran: no result files written by this run means the tool skipped them, so force the run. Clear `{test_results}` first (unless it is `none`) so the counts are fresh, then run `{test_command}` for this feature, and every other test command a plan step uses. Count tests, failures and errors from the results, clearing them between commands. Then run `{test_command_all}`: a test of another feature that passed in the plan's **Baseline** and fails now is a **blocking** finding, named with its feature. If the Baseline has no full-run counts, say so and judge each failure by reading whether this packet's diff can cause it.
7. **Prove the tests.**
   - **A fix or a change to existing code.** Only if the changed source files are clean in the working tree: put them back to their Base content (`git show <base>:<path> > <path>`; all of them, so the code still compiles; a source file the packet added is deleted for this run and restored with the others) and run this feature's tests. Expect the tests of the fix to fail in a way that matches the bug, not with a compile error, and the tests of unchanged behavior to pass. This also answers a plan step's check about the state before the fix.
   - **New code** (the tests use a type or member that does not exist at Base, also when it was added to an existing file): there is no state before the fix, and the tests cannot compile against Base. Skip the Base run and say so; the wrong versions below are the proof.
   - Then try wrong versions, one edit at a time. For a fix: leave out each part of the fix in turn, and change a value or message it writes. For new code: one edit per behavior the plan's Testing tables and the unit README's Invariants name (flip the condition, change the value, skip the write), and one per branch the tests do not obviously reach. Wiring the plan lists as reviewed by reading is not edited. Every wrong version must fail at least one test.
   - Ranking. A behavior that can be broken with all tests passing is a **nit** when no acceptance criterion depends on it; it is **blocking** when a criterion is claimed as proved by tests that all pass with that behavior broken. A single test that no wrong version can fail proves nothing: **blocking** if it is a criterion's only proof, else a nit. Name the test that would catch each one.
   - A gap that comes from the signed plan (a behavior its Testing tables or Manual checks left out) is a finding against the plan, ranked the same way. The fix task then says what to add; the implementer followed the plan and is not at fault.
   - Restore with `git checkout -- <file>` after each try, confirm with `git status`, and rerun the suite at the end. Do not use `git stash` or `git reset`.
   - Run this yourself even when the implementer reports having seen the tests fail: that report does not reach this session.
   **Packet with no automated tests** (the brief says Required: no): skip steps 6 and 7. Run `{build_command}`. For each `AC-n`, follow its code path from entry point to effect and check it against the brief's **Manual checks**. In the acceptance table write "manual check" under Proved by, and under Result either "confirmed by reading" or "needs a run in the app". Write `**Tests:** none in this packet` and `**Proof:** not applicable` in the header. A criterion that needs a run in the app is not a finding; list those runs for the user.
8. **Things tests cannot cover.** The plan's "not unit-tested" items (real wiring, persistence, file I/O, UI). Review them by reading the code, and say so.
9. **Living docs.** Each item under the plan's **Living docs** is present and accurate. For a unit README, check that the lines and anchors about the changed code match it, including lines the plan did not list. If the plan's own wording made a doc untrue, report it as a finding against the plan. Check formatting too (broken lists, wrong links). An anchor that names a member without its type is a nit.
10. **Verdict.** Approve / Approve with nits / Changes needed. Rank findings: **blocking** (wrong behavior, missing acceptance, do-not-touch broken, a criterion whose only proof proves nothing) or **nit**.
11. **Write `review.md`.** If changes are needed, include the fix task. Give the user the verdict, test counts, proof result and findings in chat. The file is left uncommitted for the user to commit; `release-reports` reads it either way.

## review.md

```markdown
# Review — <name> <packet>

**Verdict:** Approve | Approve with nits | Changes needed
**Commits:** <sha> <subject> (…)
**Tests:** <n> passed, <f> failed (<suite / command>)
**Proof:** <test> fails without the fix (<expected vs actual>); restored, suite passes. (A packet of new code: <n> of <m> wrong versions failed a test; restored, suite passes.)

## Acceptance
| ID | Landed | Proved by | Result |
|---|---|---|---|
| AC-1 | yes / partly / no | <test name>, or "no test" + reason | pass / fail, or for a manual check: confirmed by reading / needs a run in the app. A criterion proved partly by each has both: pass (test part); needs a run in the app (the rest) |

## Matches the plan
(Step → what landed, file links. Short.)

## Findings
(Blocking first, then nits. File:line, what is wrong, why it matters.)

## Not covered by tests
(What was checked by reading instead.)

## For release-reports
(Facts the report must carry: proof result, slips, where the docs commit is, related tasks to mark resolved.)

## Fix task
(Only if Changes needed. Self-contained Markdown for the implementing agent, which gets it from `release-implement <version> fix` or pasted by the user: context, exact files, what to change, acceptance, how to run tests. No references to this chat.)
```

## Hard stops

- Do not fix the code yourself unless the user asks. Write the fix task instead. It lists every blocking finding; add a nit only if it sits in the lines the fix changes anyway.
- Leave no trace: every temporary edit from step 7 is restored, and the tree ends as it started, plus `review.md`.
- Do not commit, push, edit `{version_file}` or edit `{local_only_files}`.
- Do not rewrite `technical-brief.md` or `technical-plan.md`. If they were wrong, say so in Findings.
- Write only `review.md`. The report, the changelog and the collector row belong to `release-reports`.
- Do not glob `docs/`.
- Do not invent findings to look thorough. "No blocking findings" is a valid result.
