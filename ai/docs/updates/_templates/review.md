# Review (template)

Copy to `docs/features/<name>/updates/<version>/review.md` with the **release-review** skill (after implementation, before reports). Delete **Fix task** unless the verdict is Changes needed. Not collected into the product folder.

# Review — <name> <version>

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

(Self-contained Markdown the user pastes to the implementing agent: context, exact files, what to change, acceptance, how to run tests. No references to the review chat.)
