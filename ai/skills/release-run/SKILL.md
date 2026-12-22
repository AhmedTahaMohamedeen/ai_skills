---
name: release-run
description: >-
  Use when the user wants a signed plan carried through to the report in one
  go (implement, review, fix the findings, write the report), asks to run the
  rest of the release pipeline with subagents, or names the release-run skill.
---

# Release run

Take a signed packet from code to report. This session only coordinates: each stage runs in its own new subagent, one after another. Then stop.

Invoke: `release-run <version>`, plus a feature name when several packets exist for that version and the user wants a subset.

Running this skill is the user's yes to local commits on a branch, as described under **Commits**. It is not a yes to push, merge or open a pull request.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. If a key this skill needs is empty, ask the user.

**Paths.** `<name>` is a feature folder; a nested feature is `<parent>/<child>`. Feature packet: `docs/features/<name>/updates/<packet>/`, where `<packet>` is `<version>` or an increment `<version>.<n>`. A version's packets are the rows of its collector, `docs/updates/<version>/README.md`; then test the files in each packet folder. Do not glob `docs/`.

With several packets, take one through every stage before starting the next.

## Before the first stage

1. **Signatures.** The **Signed** line of the packet's brief and plan each has a date (an older `**Status:** signed (<date>)` counts). If not, stop and ask the user to sign.
2. **Branch.** If `HEAD` is on `{default_branch}` or detached, create `release/<version>` from `HEAD` and switch to it; if that branch already exists, ask. On any other branch, stay there. Tell the user the branch.
3. **Tree.** `git status --short`, leaving out `{local_only_files}`. If the only changes are this version's docs that come before code (brief, plan, collector, changelog stubs), commit them as `docs(<name>): <packet> brief and plan`. Handle a stopped run as in the table below. Anything else: stop and name the files.
4. **Where to start.** Read it from the files and git, so that a run that stopped can be started again:

| State | Start at |
|---|---|
| `report.md` exists | nothing to do; say so |
| no source commits after the plan's **Base** | Implement (changed files that the plan lists are a stopped run; `release-implement` resumes it) |
| source commits after Base, no `review.md` | Review |
| `review.md` does not name the packet's newest source commit | Review: it was written before the last fix |
| `review.md` says Changes needed | Fix (changed source files are a stopped fix; tell the subagent) |
| `review.md` says Approve or Approve with nits | Report |

## Stages

| Stage | The subagent runs | Finished when you have checked |
|---|---|---|
| Implement | `release-implement <version> <name>` | it reports every step done and the final checks passed; then commit |
| Review | `release-review <version> <name>` | `review.md` has a verdict, and the tree holds nothing else new |
| Fix | `release-implement <version> <name> fix` | it reports every item of the Fix task closed and the final checks passed; then commit |
| Report | `release-reports <version> <name>` | `report.md` exists, and the collector row links it |

Order: Implement → Review → Report. When the verdict is Changes needed: Fix → Review again, in a new subagent. After two fix rounds that still end in Changes needed, stop and show the user the open findings. Count the rounds from the commits, so that a restarted run does not start over.

With Approve with nits, go on to Report. The nits are recorded there, not fixed.

## Starting a subagent

- Always a new one, with no copy of this conversation: a reviewer that knows what the implementer thought does not review independently. Never let one subagent do two stages, and never run two at once; the review edits source files while it proves the tests.
- Use a general agent that can edit files and run commands. Give it: the project root, the skill to run with its arguments (if it cannot call skills, the path of that skill's `SKILL.md` to read and follow), the exact packet, and "Do not commit, push or switch branch. You cannot ask the user: if the skill tells you to ask or stop, stop and return the question with the evidence."
- Do not pass your own opinion of the code, or the implementer's report, to the reviewer. For a review after a fix, add only: "This is a review after a fix. Check that each finding in the existing `review.md` is closed, review the packet in full, then replace the file. Under **For release-reports**, list the findings that were fixed."
- If the user gave results of manual checks, pass them to the Report stage word for word.

**If the tool has no subagents,** do not run the stages in this session. Do the next stage only, commit if it is one that commits, and tell the user to run `release-run <version>` in a new session; the table above finds the place.

## Commits

You commit, not the subagents: after Implement, and after each Fix.

- Compare `git status --short` with the plan's file list (for a fix, the Fix task's) and the subagent's report. A file that neither explains: stop and name it.
- Add files by path, never `git add -A`. Leave out `{local_only_files}` and `review.md`.
- Messages: `feat(<name>): <packet> <goal in a few words>`, and `fix(<name>): <packet> review round <n>`. If the project's history uses another form, follow it, but keep the packet and `review round <n>`.
- If a commit hook fails, stop and report its output. Do not bypass it.
- `review.md`, `report.md` and the docs the Report stage changed stay uncommitted for the user to read.

## When a stage stops

Do not finish a subagent's work in this session, and do not take "done" from it without the check in the table.

- **It returns a question:** ask the user, then start a new subagent for the same stage with the answer.
- **It needs a signed brief or plan changed, a file under Do not touch, or work outside the scope:** stop. The user decides and signs again.
- **A check fails for a reason outside the packet:** stop with the command and its output.

Never answer for the user, sign for them, or lower a check to keep the run going.

## Last — report

Tell the user, in this order:

- the verdict, and the result in one line;
- one line per criterion: `AC-n`, its proof, its state;
- test counts and the build result, from `report.md`;
- the manual checks that still need a run in the app;
- the fix rounds, with what each one fixed, and the nits left open;
- the branch, its commits, and the files left uncommitted.

If the run stopped early, say at which stage and why, and what the user has to decide. `release-run <version>` then continues from there.
