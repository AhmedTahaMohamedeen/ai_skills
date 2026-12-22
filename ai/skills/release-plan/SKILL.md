---
name: release-plan
description: >-
  Use when a technical brief is signed and the user asks to plan it, names the
  release-plan skill, or points at a technical-brief.md that has no
  technical-plan.md yet. Runs after release-brief and before any code.
---

# Release plan

Turn a signed brief into a work order that `release-implement` can execute step by step. Then stop.

The signature is the last time the user is asked anything: `release-run` carries a signed plan to the report with nobody there to answer. A question left in the plan is a defect of the plan.

Invoke: `release-plan <version>`, plus a feature name only if several briefs exist for that version and the user wants a subset.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. Machine settings: when `.context/local.env` exists, load it in the same shell call as every profile command, from the repo root: `set -a; . .context/local.env; set +a; <command>`. If a key this skill needs is empty, ask the user.

**Paths.** `<name>` is a feature folder from `docs/features/README.md`, or a new feature that so far exists only as its packet folder under `docs/features/` (it joins that index when its code lands); a nested feature is `<parent>/<child>`. Feature packet: `docs/features/<name>/updates/<packet>/`, where `<packet>` is `<version>` or an increment `<version>.<n>`. Layout and freeze rules: `docs/updates/README.md`. **Finding packets.** A version's packets are the rows of its collector: read that table for the packet names, then test the files in each packet folder. Listing one feature's `updates/` folder is allowed. Take nothing else about a feature from the collector.

Writes `docs/features/<name>/updates/<packet>/technical-plan.md` from `docs/updates/_templates/technical-plan.md`. After the plan is signed (step 9): `release-implement`.

Infer the packet from the invoke (a version, a feature name or the path of a brief), else the open file path, else a packet that has a `technical-brief.md` and no `technical-plan.md`. If the invoke names an increment, plan that increment only, not the frozen base packet.

## Flow

1. Read each target `technical-brief.md`. If its **Signed** line has no date, stop and ask the user to sign the brief first. (A brief in the older form, `**Status:** signed (<date>)`, is signed.) A dated brief is signed with all its open questions: one marked "not asked" or "accepted with the approval" counts as answered. Honor **in scope**, **out of scope**, **acceptance**, **unit tests** and **constraints**. Do not change the brief, except as step 8 allows.
2. Discover the existing feature (named paths only; **do not glob `docs/`**): the Discovery list of the `release-brief` skill (the `## Discovery` section of `release-brief/SKILL.md`, next to this skill's folder), plus the source types the unit README already names. A new feature has no unit README: read the code the brief's **Today** and **Constraints and risks** name, and the build files.
3. Map the brief's bullets onto **current code**: what exists, what to add, what not to touch. Name an intended new type only when the brief requires it. Follow `{architecture_rule}` for layers and naming. If the brief needs something the rule's usual pattern would not deliver, the brief wins: plan what the brief needs and record the difference under **Open questions**.
4. Record the **Base** and the **Baseline**: the commit the work starts from. `release-review` diffs against it. If the brief, the unit README or other docs are uncommitted, tell the user: committing them before implementation keeps the review diff to this packet's work. Do not commit yourself. Then run `{build_command}` and, if the project has tests, `{test_command}` for this feature and `{test_command_all}`, and record what they print at Base (the issue count and each issue, the passed / failed counts). Measure the same way every other command a **Done when** check uses. Where the tool prints no counts, take them from `{test_results}`; where it prints issues only when it really recompiles, force a full recompile for this measurement (the tool's rerun or clean option) and write that command in the Baseline. A feature with no tests yet has nothing to run: write "no tests in the feature" and do not count the tool's "no tests found" error as a failure. These commands change no tracked file. If one cannot run (dependencies not installed), ask the user before installing; if it still cannot run, find out with the user what it needs and settle it now. Only when the user says to go on without it, write "not measured", the reason, and what the implementer does instead. Install from the project's lock file; if the lock file is not in the repository, say so in the Baseline, because another machine may resolve different versions. When the packet adds the project's first tests, or the first test of a kind (UI, integration), also check that such a test can compile: a clean static check does not prove it. Do that check, and any trial of a dependency or version the plan must name exactly, in a throwaway copy of the project outside the repository; nothing from the copy is kept, and the plan says what was seen there.
5. Write one `technical-plan.md` per named brief. Drop the template's header block and delete empty sections. Every work-order step must be something `release-implement` can execute in order.
6. **Close it.** Do the **Ready to run** check below and fix the plan until every line holds.
7. **Read back.** A closed plan can still be a plan for the wrong thing: a reader that misunderstands with confidence asks nothing. Give the brief, the plan, the plans it depends on and the project to a new subagent that has not seen this conversation, and ask it to say, from the files only and without writing anything, what it would build. What another plan delivers counts as already there, and is not part of what this packet builds. In plain language, for a reader who does not read code, in the user's language, as short as it can be:
   - **What I will build:** two or three sentences.
   - **One example per `AC-n`,** one or two lines each, with real values: the starting state, what the user does, what they see. Add the edge case where the criterion has one. The example says what the plan's steps would really do, not what the criterion hopes for.
   - **Before and after** of each screen that changes, as a small text sketch, with its real labels.
   - **What I will not do:** the nearest things someone could expect from this packet that are out of scope.
   - **Where the plan and the brief part:** each place the plan does something else than a criterion says, and each behavior the user would notice (a limit, a deletion, a default, a message) that the plan has and the brief does not. "None" if there is none.

   Compare it with the brief, and with the user's own notes if you have them. Where it differs, correct the plan, not the read-back, and ask a new reader; a behavior the brief does not have leaves the plan, or becomes an open question if the packet needs it. This finds a plan that left the brief. A brief that is itself not what the user meant only the user can see, which is why step 8 shows them the examples. Ask new readers at most three times, then show the user the difference as an open question. Each example must match a row of the plan's **Testing** section (a test or a manual check) with the same values: add the row if it is missing. Put the result in the plan's **Read-back** section only when it is final, without the list of differences, which is empty by then or is under **Open questions**, and empty that section before a new reader starts, so that it does not repeat the last one. If the tool has no subagents, write it yourself from those files alone, and tell the user so.
8. **Ask once.** Give the user the plan's path and, in one message, the read-back in full, with the request to correct any example that is not what they meant, and every open question, each with the answer you recommend, so that "ok" takes them all. The plan is already written with the recommended answers. If an answer changes the plan, change it and repeat steps 6 and 7 for the part that changed, then show the user the new examples. If a correction means that the brief itself is wrong, show the user the new text of the lines it changes; when they approve it, change only those lines in the brief and put that date on its **Signed** line. A correction that adds a new feature or a new goal is a new brief: `release-brief`.
9. **Sign.** An "ok" to the questions or the examples of step 8 is not the signature. When the user says the plan is approved, replace `not yet` on the **Signed** line with that date. The approval confirms the read-back and accepts the recommended answer of every question the user did not answer otherwise: end each with `Answered <date>: <the answer>`. Do not sign a plan that has no read-back the user has seen, a question without an answer or a **Ready to run** line that does not hold. Then stop, and name the two ways on: `release-run <version>` for everything up to the report, or `release-implement <version>` for the next step only.

## Ready to run

Check each line by doing it, not from memory. Write the result in the plan's **Ready to run** section.

- **No open choice.** Search the plan for "or", "if needed", "TBD", "to confirm", "probably" and "not answered". Each one is a decision to make now.
- **A reader with fresh eyes.** Give the brief, the plan, the plans it depends on and the project to a new subagent that has not seen this conversation. Ask it to read them as the implementer, open every file the plan names, and list each thing it would have to ask or guess, without writing anything. Answer every item in the plan: settle what is inside the code yourself, and take the rest to the user in step 8. Repeat until a new reader has nothing that changes the result; at most three times, then take what is left to the user. If the tool has no subagents, do this reading yourself, step by step.
- **Commands work.** Every command the plan uses ran on this machine in this session, without a prompt, a password or a device. List them all: the user allows them once, before the run.
- **The profile is complete.** Every `{key}` the later skills use has a value, and none is a `guess`.
- **Dependencies are here.** What the plan adds was tried in the throwaway copy, with its exact version, and the install command is in the plan.
- **What can go wrong has an answer.** For each risk of this packet (an API that may behave differently, a test level that may not run, a file another branch is changing), the plan's **If something goes wrong** table says what the implementer does. Write only risks you have a reason to expect.
- **The brief and the plan agree**, criterion by criterion.

## Plan must include

- **Base** — commit or tag the implementation starts from.
- **Depends on** — `none`, or each packet that must land first, with exactly what this one uses from it. To find out, read the **Add or change** part of the version's other plans that have no `report.md` (the collector's rows name them). A symbol that does not exist yet is written as the other plan writes it: `[File.ext:Type.member]`, from `<name> <packet>`. That is the one case where a hook point is named without having been seen in the code; if the other plan is not written or does not name it, plan that packet first. Name under it also each file that another open plan changes too: those packets cannot run at the same time.
- **Baseline** — what `{build_command}` and the tests print at Base. A **Done when** check never asks for a cleaner result than the Baseline: write "no issues beyond the Baseline", or scope the command to the files this packet touches.
- **Work order** — numbered steps: test setup first if the project needs it, then each code change with the tests that prove it, starting from the layer nearest the data, then living docs. For a bug fix, the tests that prove the fix come before the fix and are run once to fail; the step says which tests must fail and how. Write those tests so they compile before the fix (compare whole values, not a member the fix adds); a test that cannot compile before the fix goes in the step that makes it compile, and the plan says it was never seen failing. A step that leaves tests failing on purpose names them in its **Done when**. Each step names the files it creates or edits, and has **Serves** (the `AC-n` it delivers) and **Done when** (a check anyone can run: a named test passes, a symbol exists in a file, a command prints a value). Every criterion in the brief is served by at least one step and proved by at least one test, or by a **Manual check** when no test level the project has can prove it.
- **Reuse** — existing types and screens to keep, each hook point written as `[File.ext:symbol]` (a member is written with its type, `[File.ext:Type.member]`) after you have opened the file and seen the symbol.
- **Add or change** — the files and types this packet adds or edits, one row each. Leave out layers that do not change.
- **Testing** — the whole test design for this packet, so the implementer writes tests from the plan and decides nothing. Levels, doubles and naming follow `{test_rule}`:
  - **Setup:** if the project lacks a test framework, a test dependency, a test folder or a run command, the plan adds them as the first work-order step, including the command that installs dependencies, and names the new value of each test row of the profile that is empty or `none` (`test_command`, `feature_tests`, `test_results`, `test_example`). Build setup the product code needs before the feature (a plugin, a dependency the architecture rule names) is part of that same first step.
  - **Unit tests:** for every `AC-n`, the case the criterion states, plus a failure or edge case where it has one. Each row has its test file and given / when / then. IDs are two digits (`UT-01`), and each test's name starts with its ID in a form the language allows (`ut01_…`), so a name filter matches one test. In an increment packet (`1.2.0.1`) continue after the feature's highest existing number of each kind (`UT-18` after `UT-17`; the same for `AT` and `MC`). Criteria restart at `AC-1` in every brief, so a test of an increment names its criterion with the packet: `1.2.0.1 AC-1`.
  - **Other automated tests**, IDs `AT-01`. The criterion decides the level: what a screen shows or sends needs a UI or widget test; a flow that crosses units needs an integration test; an endpoint needs an API test. Plan that test whenever `{test_rule}` lists the level for this project. If the project does not have the level, or the test would need a device, write the criterion under **Manual checks** or **Not tested** with that reason; do not leave the section empty without one.
  - **Test data and doubles:** fixtures, fakes and mocks to create or reuse.
  - **Manual checks** (IDs `MC-01`) for criteria no automated test can prove, and **Not tested** with the reason. A manual check must be able to fail: if the app would look the same with the behavior broken, pick other steps.
  - Each test is a work-order step placed with the code it proves, not a single step at the end.
- **Living docs** — unit README if structure changes; `guide/` only if user-visible; `data-format.md` / `api.md` only if formats or HTTP change. A feature this packet creates gets its row in `docs/features/README.md`, its page `docs/features/<name>/README.md` and its line in `{architecture_brief}`; shared plumbing this packet adds gets its line there too. These are living docs: list them, no question needed. Name any other project doc this packet makes false (a rule's note about what is in the code, an agent instruction file, the root README) so the user can decide who updates it; a rule exists once per tool folder, so name each copy.
- **Version** — `{version_file}` is not changed by this packet unless the brief says so.
- **Do not touch** — the brief's out of scope as named paths; for a file that must be edited, the named parts of it that stay as they are.
- **If something goes wrong** — for each risk of this packet, what the implementer does without asking.
- **Ready to run** — the result of the check above, with the list of commands the run uses.
- **Read-back** — the result of step 7, as the user saw it.
- **Open questions** — every choice the brief does not settle that changes what the user sees or what the brief says: the question, the reading used, and "not answered". All are answered before the plan is signed. The user sees the questions once, together (step 8). A choice inside the code (a file name, the shape of a fake) is yours: list it under **Decisions** with one line of reason. The plan leaves the implementer no decision: write the exact form, not "or X if the tool rejects it".

Link the brief. Do not paste architecture, dependency-injection graphs or living READMEs.

## Hard stops

- Do not implement. Do not create source files.
- Do not write a check you assumed would pass. A **Done when** check is either run now and seen, or names the test that will be written. A check on a doc quotes the text that must appear or be gone, not its position; a docs step has one such check per file, not only "the file exists".
- Do not rewrite `technical-brief.md`; the one exception is a correction the user approved in step 8. If the brief and the code disagree, record it under **Open questions** and still plan from the brief.
- Write only `technical-plan.md`, and in the brief only the correction of step 8. The report and the changelog belong to `release-reports`. The product collector is unchanged: a plan does not change the packet's row.
- Plan only what the brief named. No extra features or UX.
- Keep the project's structure. New files go next to files of the same kind. Do not plan to move, rename or reorganise files or folders, or to add a layer, unless the brief asks for exactly that.
- Do not glob `docs/`.
- If an unresolved brief **Open question** changes the how: write the plan with the answer you recommend, and put the question with the others in step 8. Ask earlier only if another answer would mean a different plan.

Question bank for gaps that block the how: [questions.md](questions.md).
