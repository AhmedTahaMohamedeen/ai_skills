# Unattended rules

For a stage started by `release-run`. Nobody is there to answer. Where the stage's skill says **stop** or **ask the user**, do this instead: decide, record it, go on. Everything else in the skill holds.

**Start commit.** If you were given one, it takes the place of the plan's **Base** everywhere: the diff starts there, and the Baseline is what the build and tests print there. The branch may hold other packets from before it; they are not part of this one.

## How to decide

Take the first of these that settles the question: the signed brief; the signed plan, with its **If something goes wrong** table; the project's rules; the way the neighbouring code does it; the plainest form that is easy to change later.

| Situation | Do |
|---|---|
| The plan and the brief disagree | The brief wins. |
| The build or tests at the start differ from the plan's **Baseline** | Measure again at `HEAD` and use that as the Baseline. Record both. |
| Source changed between **Base** and `HEAD` before this packet | Open the plan's hook points. Use them where they still exist, or their renamed form if it is plain which one it is. |
| A **Done when** check fails | Find the cause and try again, up to three different ways inside the plan's files. Then treat the step as not delivered. |
| A step cannot be delivered | Put its files back to the state before the step, so that the project builds. Go on with every step that does not depend on it. |
| A planned test cannot run here (a device, a service, a missing tool) | Keep the test if it compiles, and record it as not run. If it breaks the run of the other tests, use the test tool's own skip with the reason. A test that runs and fails is never skipped. |
| A check cannot pass as written, though the behavior is right | Prove the behavior another way, and record both the check and the proof. |
| A dependency is missing | Install from the lock file. Add none that the plan does not name. |
| A command is refused, needs a password, or has no network | Do not work around it. Do what does not need it, and record what was not verified. |
| The work needs a change to the signed scope or to **Do not touch** | Do not make it. That criterion is not delivered. |
| A changed file nobody can explain | Leave it as it is, uncommitted, and name it. |

## Never, whatever happens

- Push, merge, or open a pull request. (`release-run` itself merges finished packets into its release branch; a stage never does.)
- Sign, or edit the signed brief or plan.
- Change a path under **Do not touch**, or delete or overwrite work that is not this packet's.
- Weaken, delete or skip a failing test, or reword a check so that it passes.
- Bypass a commit hook or a refused permission.
- Say something is done or verified when it is not. An honest "not delivered" is a good result; a false "done" is the one failure that cannot be repaired in the morning.

## Record

End the stage's report with two lists, or "none":

- **Decided:** the question, what you chose, why, and how to change it.
- **Not delivered or not verified:** the criterion or check, what you tried, the output that shows why, and what it needs.
