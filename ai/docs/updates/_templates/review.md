# Review (template)

Copy to `docs/features/<name>/updates/<packet>/review.md` with the **release-review** skill (after implementation, before reports). Delete **Fix task** unless the verdict is Changes needed. Not collected into the product folder.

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

(Self-contained Markdown for the implementing agent, which gets it from `release-implement <version> fix` or pasted by the user: context, exact files, what to change, acceptance, how to run tests. No references to the review chat.)
