# AI Skills: Description

## Overview

A set of 10 skills that make an AI coding agent work the same way in every project, from requirements to final report. A skill is a set of written instructions the agent follows for one type of task.

- **Tools:** Claude Code, Cursor, Codex and Antigravity.
- **Stacks:** any stack. Ready structures are included for Android, Flutter, web and backend.
- **Project-aware:** each project's paths, commands and conventions are kept in one profile file, which the skills read.

## Skills at a glance

| Skill | Purpose | Output |
|---|---|---|
| `project-setup` | Prepare a project to use the skills | Project profile, rules and architecture briefing |
| `release-brief` | Turn requirements into a clear scope | `technical-brief.md` |
| `release-plan` | Turn the signed brief into a work order | `technical-plan.md` |
| `release-implement` | Execute the signed plan | Code, tests and updated docs |
| `release-review` | Check the result against the brief and plan | `review.md` |
| `release-reports` | Document what was delivered | `report.md` and changelog |
| `release-run` | Run implement, review, fixes and report in one go | All of the above, with commits on a branch |
| `release-fix` | Make a small fix without the full pipeline | Fix, tests and `fix.md` |
| `unit-readme` | Keep technical READMEs in line with the code | Unit `README.md` files |
| `unit-tests` | Add missing tests to existing code | Tests, and a list of behavior left untested |

## Setup

### project-setup

Run once after installation; safe to run again. It reads the build files and code, shows what it found with the evidence, and asks only about what it could not confirm. It then fills the project profile, the architecture and testing rules, the architecture briefing and the feature list. It does not edit source code.

`project-setup check` only reports what is empty or out of date.

## Release pipeline

`release-brief` → sign → `release-plan` → sign → `release-implement` → `release-review` → `release-reports`

Each step writes its output and stops. The user approves the brief and the plan before work continues.

### 1. release-brief

Takes the requirements in the user's own words, compares them with what the code does today, and asks up to five key questions. It writes a brief with the scope, numbered acceptance criteria (`AC-1`, `AC-2`, …) and testing needs. No code is written.

### 2. release-plan

Turns the signed brief into numbered steps, each with the files involved, the criteria it serves and a check that shows it is done. It also designs the tests, lists what must not be touched, and records the build and test results before work starts. Before asking for the signature it closes every open question, has a fresh reader look for gaps, and says what to do if something goes wrong, so that nothing is left to ask later. A fresh reader then says in plain words what it would build, with one example per criterion, and the user corrects it before signing.

### 3. release-implement

Executes the plan in order, checking each step before the next. Code, tests and documentation change together. It stops and reports if a check fails for a reason outside the plan, and ends with build results, test counts and the status of each criterion.

### 4. release-review

Reviews the work in a separate session from the one that wrote it. It compares the changes with the plan, runs the tests, and breaks the code on purpose to confirm the tests catch it. The verdict is Approve, Approve with nits or Changes needed; the last includes a ready-to-use fix task.

### 5. release-reports

Brings the documentation up to date, then writes the final report: what was delivered, what slipped, test results and remaining gaps. It also updates the feature changelog and the version's summary page.

### release-run: steps 3 to 5 in one go

Starts once the plan is signed. Each step runs in its own new subagent, so the reviewer is never the one that wrote the code. If the review asks for changes, a subagent applies the fix task and another reviews again, for as long as each round closes something, up to four. It commits the code on a branch and never pushes.

It can run while the user is away: it checks everything that could need them before it starts, and asks nothing after that. When something goes wrong it decides by the brief and the plan, records the decision, and finishes the rest. What it could not deliver is reported as open, never as done.

With several signed plans it works out the order: a plan that needs another waits for it, and independent plans run at the same time, two at most, each on its own branch. Finished ones are merged into a local release branch.

## Supporting skills

### release-fix

A short path for a small fix in one feature, up to three source files. It agrees the fix with the user, writes the test first, fixes the code, and records the change. Larger work goes to `release-brief`.

### unit-readme

Updates the README of each feature or module whose code changed, so that it describes what the code does now. Useful after merging other developers' work. It does not edit source code.

### unit-tests

Adds tests that capture how existing code behaves today, which makes later refactoring safer. It shows the list of test cases for approval first, then proves each test can fail. Source code is left unchanged.

`unit-tests check` only lists behavior that has no test.

## Working principles

- **User approval:** the brief, the plan, small fixes and new test cases all need a yes from the user.
- **Traceability:** each acceptance criterion is followed from the brief to the plan, the test and the report.
- **Evidence:** results come from commands that were run; anything not verified is reported as open.
- **Controlled scope:** the agent does not restructure the project or add work that was not requested.
- **No automatic commits:** only `release-run` commits, on a branch and never pushed; the plan, review, report, fix and test skills leave committing to the user.
