# Technical plan (template)

Copy to `docs/features/<name>/updates/<packet>/technical-plan.md` with the **release-plan** skill (after the brief is signed, before coding). Scoped to **this packet**. Delete empty sections. No dependency-injection graphs or copied architecture. Link the brief and living docs. `release-implement` executes the work order; do not implement here. **Signed** says `not yet` until the user approves, then becomes the date.

# Technical plan — <name> <packet>

**Signed:** not yet

**Brief:** [technical-brief.md](technical-brief.md)

**Base:** (commit or tag the implementation starts from; `release-review` diffs against it. Name the files that are uncommitted at Base.)

**Baseline:** (what the build check and the tests print at Base: issue count with each issue, tests passed / failed for this feature and for the full run; whether the dependency lock file is in the repository; or "not measured" and why)

## Goal

(One sentence from the brief.)

## Current vs this packet

- **Today:**
- **After this packet:**

## Work order

| # | Step | Serves | Done when |
|---|---|---|---|
| 1 | (test setup, if the project needs it) | none: needed to run tests | |
| 2 | | AC-1 | (a check anyone can run: a named test passes, a symbol exists in a file, a command prints a value, or a manual check from the brief) |
| 3 | | | |

(Every criterion in the brief is served by at least one step. A step that serves no criterion says why it is needed.)

## Reuse

(Existing types and screens to keep. Name each hook point as `[File.ext:symbol]` (a member is written with its type, `[File.ext:Type.member]`) so the implementer does not have to search for it.)

## Add or change

| Layer | Path | What |
|---|---|---|
| | | |
| tests | | (files from **Testing**) |

(Only what this packet adds or edits.)

## Testing

Everything needed to prove this packet, planned here and built by `release-implement`.

### Setup

(Only if something is missing: the test framework or dependency to add, the test folder, helper files, the command that runs the tests, and build setup the product code needs first. Write "nothing to add" if the project already has it.)

- **Add:**
- **Install with:** (and the tracked files that command rewrites, if any)
- **Run with:**
- **Profile rows:** (only the test rows that change) `feature_tests` = ; `test_command` = ; `test_results` = ; `test_example` =

### Unit tests

| ID | Proves | Test file | Case | Given / when / then |
|---|---|---|---|---|
| UT-01 | AC-1 | | (the case the criterion states) | |
| UT-02 | AC-1 | | (failure or edge case, where there is one) | |

### Other automated tests

(A criterion about what a screen shows needs a UI or widget test; a flow across units, an integration test; an endpoint, an API test. One row each, same columns, IDs `AT-01`. Write "none" with the reason: no such criterion, or the project does not have that level.)

### Test data and doubles

(Fixtures, fakes and mocks to create or reuse, with their file.)

### Manual checks

(For criteria no automated test can prove: the steps in the running app and the expected result.)

| ID | Proves | Steps | Expected |
|---|---|---|---|
| MC-01 | | | |

### Not tested

(What stays untested, and why. Reviewed by reading.)

## Living docs

- Unit README:
- Usage guide:
- Other:
- Project docs this packet makes false (not edited here unless the user says so):

## Version

`{version_file}` is not changed by this packet. (Or: the change the brief asks for.)

## Do not touch

(From the brief's out of scope — named paths.)

## Decisions

- (A choice inside the code, with one line of reason.)

## Open questions

(Every choice the brief does not settle. Each one: the question, the reading used, and the answer or "not answered". All are answered before the plan is signed.)

## Links

- [Technical brief](technical-brief.md)
- Unit README:
- Usage guide:
- Architecture briefing: (`{architecture_brief}`)
- Architecture standards: (`{architecture_rule}`)
