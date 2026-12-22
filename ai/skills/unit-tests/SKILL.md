---
name: unit-tests
description: >-
  Use when existing code has no tests or too few: before a feature is
  refactored, migrated or restructured, when the user asks to add tests to a
  feature, a module or all features, asks which behavior has no test, or names
  the unit-tests skill. Not for the tests of a new change; those belong to
  the release-plan, release-implement and release-fix skills.
---

# Unit tests

Write tests that pin down what a unit's code does **today**, so a later change that alters the behavior fails a test. The unit README's contract is the list of behaviors. These tests do not judge whether the behavior is right, and they change no source code. Then stop.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. Machine settings: when `.context/local.env` exists, load it in the same shell call as every profile command, from the repo root: `set -a; . .context/local.env; set +a; <command>`. A **unit** is one entry of `{unit_readmes}`. Test conventions: `{test_rule}`.

| Invoke | Does |
|---|---|
| `unit-tests <unit>` | writes the missing tests of that one unit |
| `unit-tests all` | proposes an order (no tests first, then most invariants), then does one unit at a time, asking before each |
| `unit-tests check` | reports which contract lines have no test; writes nothing |

## Steps

1. **Before starting.**
   - The unit has a README with a `## Contract`; if not, stop and suggest `unit-readme <unit>`.
   - `git status --short`: no source file is changed, in the unit or outside it. A change may be a leftover of an interrupted run of this skill (step 6 edits source for a moment): show the diff and ask whether to restore it. Do not go on over it.
   - `{test_command}` is not `none`. If the project has no test setup, propose one from `{test_rule}` and wait for a yes; the dependency file is the only non-test file this skill may edit. Then fill the test rows of the profile.
   - Run `{build_command}`, the unit's tests and `{test_command_all}`, and record the results as the **Baseline**. Tests that fail now are reported and left alone.
2. **Read the unit.** Its README, source, existing tests, and the callers of its entry points. Open the anchor of each **Interface**, **Invariants** and **Side effects** line. A line the code does not match is set aside, not tested: list it for `unit-readme` and carry on with the rest. Do not correct the README here.
3. **Case table.** One row per behavior: `ID | contract line | case | level | test file | given / when / then`.
   - Every **Invariants** line: the case it states, plus a failure or edge case where it has one. An **Interface** or **Side effects** line when callers rely on a result, or the effect shows through a fake.
   - A line an existing test proves gets no row. A behavior under **Known gaps**, or one that looks wrong, gets no row either: a test would make the defect the expected result. (A gap that only says nothing calls the code is not about its behavior.) Add a new defect to **Known gaps**; it gets a row only if the user says it is intended.
   - Level: the lowest that proves it, per `{test_rule}`. Nothing that needs a device or a backend unless the user asks.
   - IDs `CT-01`, continuing from the unit's highest; each test's name starts with its ID (`ct01_…`).
   - List what gets no test and why: set aside (stale line), known gap, cannot be tested as written, left to reading.
4. **Confirm.** Show the table, the no-test list and the files to create or change, with the count. Wait for a yes. `check` stops here and writes nothing.
5. **Write the tests,** from the layer nearest the data outward, following `{test_rule}` and `{test_example}`, reusing existing fakes. A test that fails against unchanged code means the test or the case is wrong: read the code again, and drop the row if the contract line is untrue. Never change source or weaken an assertion to pass. Run the unit's tests three times; a test that passes only sometimes is fixed or removed.
6. **Prove the tests.** Group the rows by the function they cover. For each function make **one** wrong edit that still compiles (flip the condition, change the value, skip the write), run the test files that cover it, and note which tests failed. Restore at once with `git checkout -- <file>` and check `git status` before the next edit: one file edited at a time, never two. Edit a file outside the unit only when the row's anchor points there.
   - A test is proved when an edit to the behavior it names makes it fail on its assertion. A failure from a compile error, a thrown error or an unrelated edit does not count.
   - An edit that also fails an older test shows the line was already proved: remove the new test and its row, unless it asserts something the older one does not.
   - A test not yet proved gets another edit, in the code its row covers. Only a test that no such edit can fail is tightened or removed.
   - At the end run the unit's tests, `{test_command_all}` and `{build_command}`: nothing beyond the Baseline.
7. **Unit README,** two sections only: **Verification** (the command, the tests added, each contract line with no test and why) and **Known gaps** (the defects found).
8. **Report.** Baseline and final counts; per row: `CT-n` → contract line → test → the edit that made it fail; lines set aside for `unit-readme`; the no-test list; files changed, naming any that were not on the confirmed list. Say it is done only if step 6 ran in this session. Suggest one commit for the unit.

Before a refactor, run this first. Afterwards the same tests pass unedited, apart from renamed imports and paths; a test that needed a new assertion means the behavior changed.

## Do not

- Leave a source edit behind, or change code to make it testable: report code that cannot be tested as written.
- Test private members. Tests call what the README lists under **Interface**.
- Add a test level, library or mocking style `{test_rule}` does not list.
- Edit the README outside Verification and Known gaps, or guides and version packets. Do not glob `docs/`.
- Commit, push, or edit `{version_file}` or `{local_only_files}`.
