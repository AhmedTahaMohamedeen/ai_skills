---
name: release-fix
description: >-
  Use when the user asks for a small fix or correction in one feature (a bug,
  a wrong value, a missed case) and does not need the full release pipeline,
  or names the release-fix skill. Not for new features, redesigns or changes
  across features; those start with the release-brief skill.
---

# Release fix

The light path: one small fix, one session, one file. Agree the fix with the user, write the test, fix the code, update the unit README, write `fix.md`. Then stop.

Invoke: `release-fix` plus what is wrong. Name the feature if known.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. Machine settings: when `.context/local.env` exists, load it in the same shell call as every profile command, from the repo root: `set -a; . .context/local.env; set +a; <command>`. Packet layout: `docs/updates/README.md`.

## When it fits

All of these hold, or the change goes to `release-brief`:

- One feature, and at most three source files (tests and test doubles do not count). A file may sit in a shared unit the feature calls (a package, a core folder) when the fix changes nothing another feature relies on; the packet still belongs to the feature whose behavior the user sees change.
- No new screen, no new public type, and no change to an interface another unit calls.
- No change to structure, dependencies, stored data, an API or `{version_file}`.
- The user needs nothing new explained: at most one line of a guide changes.

If the work outgrows these limits part-way, stop, say which limit, and offer `release-brief`. Do not finish it here.

## Do

1. **Find it.** Read the unit README (`{feature_code}README.md`) and open the source it names for this behavior, and what that calls. When the code to change is in another unit, read that unit's README too. Do not glob `docs/`.
2. **Agree.** Show the user, in a few lines: what the code does today, the fix as one to three criteria (`AC-1`, …), the files you will touch, the tests you will add, and any limit the fix itself will have. If the code does not do what the user described, say so. Wait for a yes. This is the only stop.
3. **Baseline.** Check that the tree is clean apart from `{local_only_files}`; if it is not, stop and name the files. Run `{build_command}` and `{test_command}` for the feature and note what they print (counts from `{test_results}` where the tool prints none). When the fix touches another unit, run that unit's tests too, with the command under its README's Verification.
4. **Test first.** Write the tests following `{test_rule}` and `{test_example}`; each name carries the packet and its criterion (`1.2.0.3 AC-1`) in the project's test-name form. Run them: each test of the fix must fail on its assertion, in the way the bug shows. A test that guards behavior the fix must keep passes already; `fix.md` marks it "guard". A test that cannot compile before the fix is written with the fix, and `fix.md` says it was never seen failing. If `{test_command}` is `none`, this fix needs the test setup: go to `release-brief`.
5. **Fix.** Follow `{architecture_rule}`. Keep the structure: no moved, renamed or new files beyond the tests.
6. **Check.** Run the feature's tests, the tests of each other unit the fix touched, `{test_command_all}` and `{build_command}`: all tests pass, no issue that was not in the Baseline. If a check fails for a reason outside this fix, stop and report it; do not fix other code or weaken a test.
7. **Unit README.** Update every line the fix made untrue, in the same change, wherever it sits, in the README of each unit the fix touched; add the tests to Verification; remove the Known gaps line the fix closes, and add one for a limit the fix has.
8. **Write `fix.md`** from `docs/updates/_templates/fix.md` in a new packet `docs/features/<name>/updates/<packet>/`. List `docs/updates/` and the feature's `updates/` folder: the open version is the newest one under `docs/updates/` (none: ask the user for the version), and `<packet>` is the next number after the feature's existing packets of that version, in their naming (`1.2.0.1` when there is none). Add one section to the feature `CHANGELOG.md` (from `_templates/feature-changelog.md` if missing; then also add the `updates/` row to the feature's page `docs/features/<name>/README.md` if it lacks it), linking `fix.md`, and one row to the collector `docs/updates/<version>/README.md` with Result `fix: <one line>`, in the table's own shape, if the file exists. Write nothing else under `docs/`.
9. **Report.** The criteria and the test that proves each, the counts from step 6, the files changed, what is still open. Nothing is committed.

## Do not

- Commit, push, or edit `{version_file}` or `{local_only_files}`.
- Write a brief, a plan or a report. A fix packet is `fix.md` only.
- Fix a second problem you noticed on the way. Add it to the unit README's Known gaps and name it in the report.
