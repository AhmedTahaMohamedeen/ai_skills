# Several packets in one run

Read this when the run has more than one packet without a `report.md`. It adds to `SKILL.md`; what it does not mention stays as written there.

The **release branch** is the branch chosen under "Before the first stage". The project folder stays on it. Each packet is built on its own branch in its own worktree, and reaches the release branch only when its review approves it. So an unfinished packet never gets under another one.

## Order

Work this out before the first stage, with the other checks.

1. **Dependencies.** Read the **Depends on** line of each plan. For a plan without that line, look for what it reuses and another packet adds.
2. **Overlap.** Compare the files the plans add or change, with their unit READMEs, build files and lock files. Two packets that share one are not independent, whatever the plans say. The collector and `docs/features/README.md` do not count.
3. **Shared machine.** Packets whose tests need the same port, database or device do not run at the same time.
4. A packet starts when every packet it depends on is merged into the release branch. Packets that overlap run one after another, in the collector's order. When you cannot tell whether two are independent, they are not.
5. At most **two** packets run at the same time.

A circle of dependencies, or a dependency on a packet that is neither in this run nor landed, is a line in the one message to the user. Show the order in the message that says the run has started, for example: `pricing, then checkout; at the same time: search`.

## Starting a packet

1. **Check what it expects.** Each symbol under **Depends on** exists on the release branch. If one has another name and it is plain which one it is, tell the implementer. If one is missing, the packet is **not started**: say so in the last report and go on.
2. **Worktree.** Add `.worktrees/` to `.git/info/exclude` if it is not there. Then, from the project root: `git worktree add .worktrees/<version>-<name> -b release/<version>-<name> <release branch>`. In a nested name, write `-` for `/`; for an increment, use the packet in place of the version.
3. **Make it build.** Copy `.context/local.env` and the `{local_only_files}` that exist to the same paths in the worktree, without printing them. Install dependencies from the lock file. Run `{build_command}` and `{test_command_all}` there.
4. **Start commit.** The release branch's commit the worktree was made from. It takes the place of the plan's **Base**: give it to every subagent of this packet, and write `Start: <sha>` in the body of the packet's first commit.

If the project cannot be built in a worktree, remove it and run the packets one at a time in the project folder, each on its own branch, by the same rules.

## Running the stages

- The stages and their order are those of `SKILL.md`, up to an approved review. **Report waits** until every packet has ended.
- The project root you give a subagent is the packet's worktree. "Never two at once" holds inside one worktree; two packets in two worktrees may each have one subagent working.
- Do not wait for the slower one: when a subagent returns, start the next stage of its packet, or the next packet that is free to start.
- When a packet's reviews are over, commit its `review.md` on its branch as `docs(<name>): <packet> review`, so that it travels with the merge.

## Merging a packet

One at a time, when its review approves it.

1. If the release branch has moved since the packet's start commit, bring it into the packet's branch first, in the worktree: `git merge --no-commit <release branch>`.
   - **A conflict only in a docs index** (`docs/features/README.md`, `{architecture_brief}`, the collector) where each side added its own lines: keep both sides' lines yourself. This does not make the approval out of date.
   - **Any other conflict:** start a subagent to resolve it, keeping what both packets do. It follows `unattended.md` and does not commit.
   - Then run `{build_command}` and `{test_command_all}`. A failure that neither side had alone goes to a subagent in the same way.
   - Before committing, `git diff --check HEAD` shows no conflict marker: a marker left in a doc fails no test.
   - Commit the merge. The release branch's commit is now the packet's start commit: write `Start: <sha>` in the merge's body.
   - If a subagent changed anything here, the approval is out of date: run Review again, with fix rounds as usual.
2. In the project folder: `git merge --no-ff release/<version>-<name>`. It cannot conflict, and the result is the tree that was just tested.

This is the only merge the run may do. Never merge into `{default_branch}`.

## A packet that ends unfinished

It is not merged. Its commits and `review.md` stay on its branch. Every packet that depends on it is not started; the others go on.

## Reports

1. When every packet has ended, delete the machine-local files you copied into the worktrees (the copies only), then remove the worktrees with `git worktree remove`, without `--force`. If git refuses, leave that one and name the files in it. Leave the branches.
2. In the project folder, on the release branch, run the Report stage for each merged packet, one after another, in the order they were merged. Give the subagent the packet's start commit and the list of its own commits, because the branch holds other packets too.

## Starting again after a cut-off run

Read the state of each packet from git, then go on from there:

| State | Go on with |
|---|---|
| no branch `release/<version>-<name>` | starting the packet, when it is free to start |
| the branch exists and is not merged | the table in `SKILL.md`, read in that branch; the start commit is the newest `Start:` line in its commits, else the merge base with the release branch. Make the worktree again if it is gone |
| merged, and the collector row links no `report.md` | Report, when every packet has ended |

## Last report

Start with one table: packet, finished / unfinished / not started, and why. Then the report of `SKILL.md` for each packet, kept short. Name the release branch, and each branch that was not merged.
