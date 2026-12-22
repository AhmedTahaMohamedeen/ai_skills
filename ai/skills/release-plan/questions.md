# Question bank (plan)

Fill from the brief and discovery first. Ask only gaps that block the **how**, all in one message (step 8), each with the answer you recommend. None may be left for the implementer. The brief already owns goal, in / out, acceptance.

This skill is **plan only**. The brief is `release-brief`. Coding is `release-implement`. Reports are `release-reports`.

| Field | Ask if missing | Notes |
|---|---|---|
| Packet | which `technical-brief.md` | Infer from the invoke, the open path, or the packet with no plan yet. |
| Base | commit or tag the work starts from | Default: current `HEAD` of the working branch. |
| Hook | which existing type or screen the change attaches to | Infer from the unit README. Ask only if two hooks fit the brief. |
| New vs extend | add a new type or extend an existing one | Follow how `{architecture_rule}` and the neighbouring code handle a new flow. Ask only if both fit. |
| Living docs | unit README, guide, or skip | Infer: structure → unit README; user-visible → guide. Name the file even for tiny copy. |
| Tests | which test levels and files | Unit tests always. A criterion about a screen, a flow across units or an endpoint gets a UI, integration or API test when `{test_rule}` lists that level. If the project has no test setup, plan it; ask only which framework when the stack has more than one common choice. |

## Do not ask

- Folder trees, dependency-injection graphs or an architecture dump.
- Extra features or UX the brief did not name.
- Performance numbers or security findings (those belong to reports).
- Anything already decided on the signed brief (goal, in / out, acceptance, Cover).
