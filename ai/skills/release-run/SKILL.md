---
name: release-run
description: >-
  Use when the user wants a signed plan carried through to the report in one
  go (implement, review, fix the findings, write the report), asks to run the
  rest of the release pipeline with subagents, or names the release-run skill.
---

# Release run

Take a signed packet from code to report, with nobody watching. This session only coordinates: each stage runs in its own new subagent, one after another.

The user may be asleep. Everything that could need them is checked **before** the first stage. After that, never ask and never wait: decide by [unattended.md](unattended.md), record it, and go on to the end.

Invoke: `release-run <version>` for every signed packet of that version, or add feature names for a subset.

Running this skill is the user's yes to local commits on a branch, as described under **Commits**. It is not a yes to push, to open a pull request, or to merge into `{default_branch}`.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. Read it first. An empty key is a line for the check below.

**Paths.** `<name>` is a feature folder; a nested feature is `<parent>/<child>`. Feature packet: `docs/features/<name>/updates/<packet>/`, where `<packet>` is `<version>` or an increment `<version>.<n>`. A version's packets are the rows of its collector, `docs/updates/<version>/README.md`; then test the files in each packet folder. Do not glob `docs/`.

**Several packets.** When more than one has no `report.md`, read [several.md](several.md) too: packets that depend on each other run in order, independent ones at the same time, each in its own worktree. A packet of the version that is not signed is left out, and named in the first message.

## Before the first stage

The only place this skill may ask. Do it at once, while the user is still there, and do every check before you say anything: whatever is missing goes to the user in **one** message, each with what to do about it.

1. **Signatures.** The **Signed** line of the packet's brief and plan each has a date (an older `**Status:** signed (<date>)` counts). You never sign for the user.
2. **The plan is closed.** No open question without an answer, and a **Ready to run** section. For a plan written before that section existed, read the plan for open choices yourself; settle those inside the code, and ask the ones that change what the user sees.
3. **Tools.** Subagents are available. Run `{build_command}` and the plan's test commands once, so that a missing tool or a permission prompt shows up now and not at night.
4. **Tree.** `git status --short`, leaving out `{local_only_files}`. This version's docs that come before code (brief, plan, collector, changelog stubs) are yours to commit, as `docs(<name>): <packet> brief and plan`. Files of a stopped run are handled by the table below. The `review.md`, `report.md` and report-stage docs of a packet whose collector row links its `report.md` were left for the user by an earlier run (the docs are the changelog, the collector and the files the report's **Living docs** lists): when a packet of this run still has to be implemented, they are yours to commit too, as `docs(<name>): <packet> review and report`, because `release-implement` starts only on a clean tree; otherwise leave them and name them in the last report. Any other changed file is a line in the message: the user commits it or puts it aside. Make the commits of this check last: after check 5 has chosen the branch, and only when every check holds.
5. **Branch.** If `HEAD` is on `{default_branch}` or detached: switch to `release/<version>` if it exists and holds this packet's commits; if it exists for something else, create `release/<version>-2`; else create `release/<version>`, from `HEAD`. On any other branch, stay there.

When all of it holds, tell the user in two lines that the run has started, on which branch, and that they can leave. Ask nothing after this line.

**Where to start.** Read it from the files and git, so that a run that was cut off can be started again. A source commit is one that changes files matching `{source_globs}`, tests or build files; one that changes only Markdown files is not.

| State | Start at |
|---|---|
| `report.md` exists, and the collector row links it | nothing to do; say so |
| `report.md` exists, and the collector row does not link it | Report: tell the subagent that this is a report that was cut off, not a frozen one, and that it finishes it |
| no source commits after the plan's **Base** | Implement (changed files that the plan lists are a stopped run; `release-implement` resumes it) |
| source commits after Base, no `review.md` | Review |
| `review.md` does not name the packet's newest source commit | Review: it was written before the last fix |
| `review.md` says Changes needed | Fix (changed source files are a stopped fix; tell the subagent) |
| `review.md` says Approve or Approve with nits | Report |

## Stages

| Stage | The subagent runs | Finished when you have checked |
|---|---|---|
| Implement | `release-implement <version> <name>` | it reports each step done or not delivered, and the project builds; then commit |
| Review | `release-review <version> <name>` | `review.md` has a verdict, and the tree holds nothing else new |
| Fix | `release-implement <version> <name> fix` | it reports each item closed or not, and the project builds; then commit |
| Report | `release-reports <version> <name>` | `report.md` exists, and the collector row links it |

Order: Implement → Review → Report. When the verdict is Changes needed: Fix → Review again, in a new subagent. Go on with fix rounds while each one closes at least one blocking finding, up to four; count them from the commits, so that a restarted run does not start over. When a round closes none, after the fourth, or as soon as every blocking finding left needs the user (a change to the signed brief or plan, or to a path under **Do not touch**), this packet ends **unfinished**: keep its commits and its `review.md`, and do not run Report. A report freezes the packet, and this one still has work in it.

With Approve with nits, go on to Report. The nits are recorded there, not fixed.

## Starting a subagent

- Always a new one, with no copy of this conversation: a reviewer that knows what the implementer thought does not review independently. Never let one subagent do two stages, and never run two at once in one folder; the review edits source files while it proves the tests.
- Use a general agent that can edit files and run commands. Give it: the project root, the skill to run with its arguments (if it cannot call skills, the path of that skill's `SKILL.md` to read and follow), the exact packet, and "Do not commit, push or switch branch. Nobody can answer you: follow `release-run/unattended.md` wherever the skill says to stop or ask, and end with its two lists."
- Do not pass your own opinion of the code, or the implementer's report, to the reviewer. For a review after a fix, add only: "This is a review after a fix. Check that each finding in the existing `review.md` is closed, review the packet in full, then replace the file. Under **For release-reports**, list the findings that were fixed."
- Give the Report stage every **Decided** and **Not delivered or not verified** line of the run, and the results of manual checks if the user gave any, word for word.

**If the tool has no subagents,** an unattended run is not possible: say so in the first message. Then do the next stage only, commit if it is one that commits, and tell the user to run `release-run <version>` in a new session; the table above finds the place.

## Commits

You commit, not the subagents: after Implement, and after each Fix.

- Compare `git status --short` with the plan's file list (for a fix, the Fix task's) and the subagent's report. A file that neither explains stays uncommitted and goes in the last report.
- Add files by path, never `git add -A`. Leave out `{local_only_files}` and `review.md`.
- Messages: `feat(<name>): <packet> <goal in a few words>`, and `fix(<name>): <packet> review round <n>`. If the project's history uses another form, follow it, but keep the packet and `review round <n>`.
- The body lists the stage's **Decided** and **Not delivered or not verified** lines, so that they outlive this session.
- If a commit hook fails on this packet's files (format, lint), start a subagent to fix that, and commit again. If it fails for another reason, do not bypass it: leave the work uncommitted, tell the next stages to compare the working tree with **Base** and to skip the wrong-version proof, and put it first in the last report.
- `review.md`, `report.md` and the docs the Report stage changed stay uncommitted for the user to read. A later run that has to implement another packet commits them first (**Tree**, above).

## When a stage goes wrong

Do not finish a subagent's work in this session, and do not take "done" from it without the check in the table.

- **It returns a question:** answer it from [unattended.md](unattended.md) and start a new subagent for the same stage with that answer.
- **It ends without a result, or fails its check:** start a new one, which resumes from the files. After three tries, go on with what is there: Implement → commit what builds, then Review; Review or Report → the packet ends unfinished; Fix → counts as a round that closed nothing.
- **Nothing of the packet could be built:** there is nothing to review. The packet ends unfinished, with the reason.

Going on never means lowering a check, signing for the user, or calling something done that is not. What could not be done is written down, and the rest is finished.

## Last — report

Written for someone who has just woken up. Tell the user, in this order:

- **finished** or **unfinished**, and the result in one line;
- **needs you:** what only the user can do, each with your recommendation: undelivered criteria, decisions worth a second look, manual checks to run in the app. "Nothing" if there is nothing;
- one line per criterion: `AC-n`, its proof, its state;
- test counts and the build result;
- the decisions taken during the run, and the nits left open;
- the fix rounds, with what each one fixed;
- the branch, its commits, and the files left uncommitted.

For an unfinished packet, say what is missing and what would unblock it. After that, `release-run <version>` continues from there.
