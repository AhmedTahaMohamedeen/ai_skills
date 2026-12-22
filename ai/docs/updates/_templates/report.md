# Report (template)

Copy to `docs/features/<name>/updates/<packet>/report.md` with the **release-reports** skill. The one report file of a packet: what landed, the proof, and the links. Compare the git delta with this feature's brief and record slippage here; do not rewrite the brief. Delete every section that has nothing to say. **Performance** and **Security** are written only when something was measured or a control changed; a missing section means it does not apply. Do not invent numbers, cases or controls. Link living docs; do not paste them. Drop this header block in the filled file.

# Report — <name> <packet>

**Date:** (the day it was written; add "not released" if the version file is not bumped)
**Goal:** (one sentence, from the brief)
**Result:** (one sentence, about 30 words at most: what landed, then what is still open. The same line goes in the product collector row.)
**Base ref:** (tag or commit the work started from)

## Landed

(Delta vs the brief, by criterion where it helps.)

## Slipped / not done

## Intentional deviations

## Decided during the run

(Only after `release-run`. Choices made without the user.)

| Question | Chosen | Why | To change it |
|---|---|---|---|

## Touch list

(Areas in this feature, not a file dump.)

## Living docs

| File | Status |
|---|---|
| (unit README, guide, …) | updated during implementation / updated at report time / checked at report time, no change / not affected |

## PRs / commits

## Testing

- Build check: (what it printed)
- Tests: <n> passed, <f> failed (<suite / command>)
- Proof: (from `review.md`, not re-run: the test that fails without the fix)

### Test cases

| ID | Criterion | Case | Description | Result |
|---|---|---|---|---|
| UT-01, AT-01 or MC-01 (the plan's IDs) | AC-1 | | What is set up, what runs, what is expected. | Automated: `TestName` / Manual this version / Gap |

(Every `AC-n` from the brief appears in at least one row. A criterion nothing tested is a row with Result = Gap. Test names exist under `{feature_tests}`.)

### Gaps

(Cases with Result = Gap, plus the plan's **Not tested** items and anything the review found untested.)

## Performance

(Only if something was measured.)

**Method / device:**

| Metric | Before | After | Notes |
|---|---|---|---|

## Security

(Only if a threat or a control changed. Link the living `security.md`; do not recopy its tables.)

| Threat | Control added or changed |
|---|---|

**Residual risk:**

## Links

- [Technical brief](technical-brief.md) · [Technical plan](technical-plan.md) · [Review](review.md) (those that exist)
- [This feature's changelog](../CHANGELOG.md)
- [Product collector](../../../../updates/<version>/README.md) (a nested feature needs one more `../`)
- Unit README:
- Living feature testing docs: (only if `docs/features/<name>/testing.md` exists)
