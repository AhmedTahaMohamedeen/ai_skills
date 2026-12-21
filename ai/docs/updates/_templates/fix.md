# Fix (template)

Copy to `docs/features/<name>/updates/<packet>/fix.md` with the **release-fix** skill. The only file of a fix packet. Drop this header block and delete empty sections.

# Fix — <name> <packet>

**Date:** (the day it was written; add "not released" if the version file is not bumped)
**Approved by the user:** (date)

## Today

(What the code did before the fix, in one or two sentences.)

## Criteria

- **AC-1:** (one testable statement)

## Change

| File | Change |
|---|---|
| | |

## Proof

| Criterion | Test | Failed before the fix | Passes now |
|---|---|---|---|
| AC-1 | | yes (expected vs actual), or "guard" for behavior the fix must keep | yes |

- Build check: (what it printed; nothing beyond the baseline)
- Feature tests: <n> passed, <f> failed (before the fix: <n> passed)
- (Only when the fix touched another unit) <unit> tests: <n> passed, <f> failed (before the fix: <n> passed)

## Living docs

- Unit README: (the lines changed)

## Still open

- (A limit of the fix itself; other problems noticed and added to Known gaps; or "none".)
