---
name: release-implement
description: >-
  Use when the user says implement the brief or the plan, names the
  release-implement skill, or asks to code against a signed technical-brief.md
  and technical-plan.md in a feature packet. Also when the user asks to apply
  the fix task of a packet's review.md.
---

# Release implement

Execute a signed plan's work order: source code, unit tests and living docs. Then stop.

Invoke: `release-implement <version>`, plus a feature name only if several briefs exist for that version and the user wants a subset. Add `fix` to apply the review's fix task instead of the work order; see **Fix task**.

**Unattended.** When `release-run` started this stage, follow `release-run/unattended.md` (next to this skill's folder): it says what to do wherever this skill says to stop or ask.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. Machine settings: when `.context/local.env` exists, load it in the same shell call as every profile command, from the repo root: `set -a; . .context/local.env; set +a; <command>`. If a key this skill needs is empty, ask the user.

**Paths.** `<name>` is a feature folder from `docs/features/README.md`, or a new feature that so far exists only as its packet folder under `docs/features/` (it joins that index when its code lands); a nested feature is `<parent>/<child>`. Feature packet: `docs/features/<name>/updates/<packet>/`, where `<packet>` is `<version>` or an increment `<version>.<n>`. Layout and freeze rules: `docs/updates/README.md`. **Finding packets.** A version's packets are the rows of its collector: read that table for the packet names, then test the files in each packet folder. Listing one feature's `updates/` folder is allowed. Take nothing else about a feature from the collector.

Infer the packet from the invoke, else the open file path, else a packet that has a `technical-plan.md` and no `report.md`. A version may already have other features reported: implement **only** the named or unreported packets. If the invoke names an increment, implement that increment only, not the frozen base packet.

## Do

1. Read each target `technical-brief.md` **and** `technical-plan.md`. If the plan is missing, **stop** and tell the user to run `release-plan` first. If the **Signed** line of the plan or of the brief has no date, **stop** and ask the user to sign it. (The older form, `**Status:** signed (<date>)`, is signed.)
2. If the plan and the brief disagree on scope or acceptance, **stop** and ask. The signed brief wins; do not pick silently. Where the plan and `{architecture_rule}` or `{test_rule}` differ, the signed plan wins.
   **Before the first edit:** check that the working tree is clean apart from `{local_only_files}` and that `HEAD` descends from the plan's **Base**; if the commits between them change source, **stop**. Run `{build_command}` and the test commands the plan's **Baseline** lists, the way it measured them, and compare. If the result differs from the Baseline, or the plan has none, **stop** and report the output: the plan's checks were written against the wrong state. Judge a command by what it prints, not by its exit code; where it prints no counts, take them from `{test_results}`, with the old result files deleted before the run.
   **Resuming a stopped run:** a tree that is not clean, where every changed or new file is one the plan lists, is an earlier run of this skill that stopped. A changed file the plan does not list is something else: stop and name it. On a resume the clean-tree check and the Baseline comparison above do not apply; the signatures and the Base ancestry still do. Find the step that stopped by matching the files in the tree against the work order, and read every file of that step against the plan before trusting it: a file cut off mid-write can compile and still be wrong. Run `{build_command}` and the feature's tests, then the Done-when check of the last finished step, and continue from the step that stopped. The report says the run was resumed, from which step, and which steps were only re-checked.
3. Execute the plan's **Work order** in order. Implement **in scope** only. Honor **out of scope** and **Do not touch**. After each step, run its **Done when** check before starting the next step. If the check fails because of this step's work, fix the step; do not move on. If it fails for another reason (an issue that was there before, a check that cannot pass as written, a planned test that cannot run), **stop**: do not fix code outside the plan, weaken or drop a test, or reword the check. Report the command and its output so the user can amend the plan. Leave the files of the finished steps in place and start no later step. Where the plan is silent on a detail (a spacing, an alignment, a wording), build the plainest form that satisfies the step and list the detail under "anything still open" in the report; do not add what the plan does not name.
4. Follow `{architecture_rule}`. Keep the project's structure: put each new file next to files of the same kind, with their naming. Do not move, rename or reorganise existing files or folders unless the plan names that change.
5. **Tests.** Build everything in the plan's **Testing** section, in the **same** change as the code: the setup if the plan adds one (install dependencies from the project's lock file; do not upgrade them), every unit test row, every other automated test row, and the test data and doubles. Put the criterion in each test's name or a comment (`AC-1`). Follow `{test_rule}` and the shape of `{test_example}` when one exists. Do not skip a planned test and do not add test levels the plan does not list. Set the test rows of `.context/project.md` that the plan's setup names (`test_command`, `feature_tests`, `test_results`, `test_example`); a `test_example` that is still `none` becomes the first real test this packet adds.
6. **Living docs, in the same change.** Follow the plan's **Living docs** list: the unit README if structure moved; `guide/`, `data-format.md` or `api.md` only if user-visible behavior or formats changed. A feature whose folder this packet creates gets its row in `docs/features/README.md` and its page `docs/features/<name>/README.md`. Tiny UI copy does not need a guide rewrite. A unit README keeps the structure of `docs/features/_templates/unit-readme.md`. Each contract line ends with its anchor; a member is written with its type, `[File.ext:Type.member]`.
7. Touch other features only as the brief allows (imports, call sites). Do not migrate them as a side effect.
8. **Verify before reporting.** Run `{build_command}` the way the plan's Baseline was measured (with the full recompile, if the Baseline used one), then `{test_command}` for this feature, then `{test_command_all}`. Read the output. The build check passes when it shows nothing beyond the plan's **Baseline**, and the full run passes when no test fails that passed in the Baseline. Fix what this change broke and run again.
   Then go through the plan's **Manual checks**: for each one, say whether you confirmed it by reading the code path or whether it needs a run in the app, which you leave to the user. If the brief's Unit tests are Required: no, run `{build_command}` only.
9. **Report.** Give the user:
   - the build result and the test counts (passed / failed), copied from step 8's output or result files;
   - one line per criterion: `AC-n` → the step that delivered it → the test that proves it, or "no test" with the reason; for a manual check, whether it still needs a run in the app;
   - anything still open;
   - every file a tool changed that the plan does not list (lock files, generated files).

   Say the work is done only if step 8 passed in this session. If you could not run a command, say which one and why; do not report success. If you stopped part-way, say at which step, give the output, and mark every criterion after it "not delivered".

## Fix task

With `fix`, the work is the **Fix task** in the packet's `review.md`, not the plan's work order. If there is no `review.md`, or its verdict is not Changes needed, stop and say so.

1. Read the brief, the plan and `review.md`. The **Signed** check of step 1 applies. The Baseline comparison of step 2 does not, because the packet's code has landed; the plan's Baseline is still what step 8 compares with. The tree is clean apart from `{local_only_files}` and the packet's `review.md`; if source files are changed, stop and name them, unless the user says they are a stopped fix.
2. Check each item against the code before changing anything. If an item is wrong, do not apply it: report it with the code that shows why.
3. Do every item of the Fix task, and nothing else. For wrong behavior, write or correct the test first and see it fail the way the finding describes, then fix the code. A test the Fix task asks for is added even though the plan does not list it; for behavior that is already right, break the code once to see that the test fails, then restore it.
4. If an item needs a change to the signed scope or acceptance, or to a path under **Do not touch**, stop and ask.
5. Steps 4 to 8 apply to the files you change: structure, test rules, living docs and the final checks.
6. Report one line per item: what changed, the test that proves it, and whether you saw that test fail. Then the build result and test counts from step 8, and the files changed.

Do not edit `review.md`. The next `release-review` replaces it.

## Do not

- Write `report.md` or the changelog (`release-reports` does that).
- Rewrite the brief or the plan, or edit their **Signed** line. Slippage is recorded later, in the report.
- Create or edit `docs/updates/<version>/`.
- Glob `docs/`.
