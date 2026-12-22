# Technical brief (template)

Copy to `docs/features/<name>/updates/<packet>/technical-brief.md` with the **release-brief** skill (before coding). Scoped to **this feature**. Delete empty sections. No folder trees, dependency-injection graphs, or copied architecture. Link living docs instead. The product collector `docs/updates/<version>/README.md` gets one row for this packet, not a copy of this file. **Signed** records the user's approval only: it says `not yet` until the user approves, then the skill that hears the approval replaces it with the date. It is not a status and is not edited after the code lands.

# Technical brief — <name> <packet>

**Signed:** not yet

## Goal

(One sentence.)

**Today:** (what the code does now, in one or two sentences.)

## In scope

## Out of scope

## Acceptance

(Testable criteria, numbered. Each one is checked by ID in the plan, the tests, the review and the report.)

- **AC-1:** 
- **AC-2:** 

## Unit tests

- **Required:** yes | no
- **Suite:** none exist — add first | extend existing
- **Cover:** (behavior bullets, each naming the criterion it proves, e.g. "AC-1: rejects an empty file"; not class names)
- **Manual checks:** (only for a criterion no automated test can prove: the steps in the running app and the expected result)

## Related features

(Other features this work depends on or affects. Names only.)

## Constraints and risks

## Open questions

(Anything the notes do not settle. Each one: the question, the reading assumed, then "not answered" until the brief is signed. At signing each ends with `Answered <date>: <the answer>`, or `Answered <date>: reading accepted with the approval`.)

## Links

- In-code README:
- Usage guide:
- Other living docs:
- This feature’s changelog: `../CHANGELOG.md` (not written yet; make it a link once the file exists)
