# AI kit

Rules, skills, context files and doc templates that make a coding agent work the same way in every project. The kit is stack-neutral: after install, the `project-setup` skill fills it from the project's own code.

Works with Claude Code, Cursor, Codex and Antigravity.

## Quick start

From an empty project to the first finished feature. Run the terminal commands from the project's root.

1. **Prepare git.** The installer needs a repository with no uncommitted changes. Skip this if the project already has one.

   ```bash
   git init && git add -A && git commit -m "Initial project"
   ```

2. **Download the kit.** `v0.5.2` is a tagged version; use the newest one from the [releases page](https://github.com/AhmedTahaMohamedeen/ai_skills/releases). If `/tmp/ai-kit` is left from an earlier download, remove it first with `rm -rf /tmp/ai-kit`.

   ```bash
   git clone --depth 1 --branch v0.5.2 https://github.com/AhmedTahaMohamedeen/ai_skills.git /tmp/ai-kit
   ```

3. **Install it.** This is for Claude Code. For another tool, see **Tools**; for every tool, use `--tool all`.

   ```bash
   /tmp/ai-kit/ai/install.sh --tool claude
   ```

4. **Commit the kit's files.**

   ```bash
   git add -A && git commit -m "Install ai kit"
   ```

5. **Set it up.** Open a new agent session inside the project and type:

   ```text
   project-setup
   ```

   It asks which structure the project uses. For a new project with no code, choose the preset that fits (`flutter`, `android`, `web` or `backend`). For a project with code, keep what the code has. Answer the other questions, approve the table, then commit the files.

6. **Build the first feature.** Start each command in a new session, and commit after each one.

   | Command | What you do after it |
   |---|---|
   | `release-brief` plus the feature's description and the version, such as 1.1.0 | read the brief, answer its questions, sign it |
   | `release-plan 1.1.0` | check the read-back: one example per criterion, in plain words. Correct what is wrong, then sign the plan |
   | `release-implement 1.1.0` | try the app |
   | `release-review 1.1.0` | if the verdict is Changes needed, run `release-implement 1.1.0 fix` and review again |
   | `release-reports 1.1.0` | the feature is done |

   After the plan is signed, `release-run 1.1.0` can do the last three on its own, while you are away; see **Leave it running**.

7. **Run `project-setup` again** after the first feature, so the rules describe the real code and not the preset. Commit the files.

## What is in the kit

| Folder | Goes to (in the project) | What it is |
|---|---|---|
| `AGENTS.md` | `AGENTS.md` | the agent map: which file to read for which task |
| `context/` | `.context/` | the project profile, the architecture briefing and the topic templates |
| `rules/` | the tool's rules folder (see **Tools**) | architecture, testing, README and release-packet rules |
| `skills/` | the tool's skills folder (see **Tools**) | the release pipeline and the setup, README and test skills |
| `docs/` | `docs/` | templates for feature docs and version packets |
| `stacks/` | `.context/_templates/stacks/` | ready structures for android, flutter, web and backend |

`install.sh`, `VERSION` and this file stay in the kit.

### Tools

| `--tool` | Rules | Skills | How a rule is loaded |
|---|---|---|---|
| `claude` | `.claude/rules/*.md` | `.claude/skills/` | by the `paths` line in its frontmatter |
| `cursor` | `.cursor/rules/*.mdc` | `.cursor/skills/` | by the `globs` line in its frontmatter |
| `antigravity` | `.agents/rules/*.md` | `.agents/skills/` | by `trigger: glob` and the `globs` line in its frontmatter |
| `codex` | `.agents/rules/*.md` | `.agents/skills/` | Codex has no path-scoped rules; it opens the rule that the `AGENTS.md` map names for the task |

Codex and Antigravity read the same `.agents/` folder, so installing either one serves both. Every tool reads `AGENTS.md`.

Name several tools with commas: `--tool claude,codex`. `both` is `claude,cursor`. `all` is every tool.

## All commands

Terminal commands are run from the project's root unless the line says otherwise. Agent commands are typed in the agent's chat, in the project.

### Get the kit

| Goal | Command |
|---|---|
| Download the latest kit | `git clone --depth 1 https://github.com/AhmedTahaMohamedeen/ai_skills.git /tmp/ai-kit` |
| Download one tagged version | `git clone --depth 1 --branch v<version> https://github.com/AhmedTahaMohamedeen/ai_skills.git /tmp/ai-kit` |
| Refresh a kit you already downloaded | `git -C /tmp/ai-kit pull` |
| See which version you downloaded | `cat /tmp/ai-kit/ai/VERSION` |
| Remove the downloaded kit | `rm -rf /tmp/ai-kit` |

Keep the leading `/` in `/tmp/ai-kit`. Without it the kit lands inside the project and shows up as an uncommitted change.

### Install

| Goal | Command |
|---|---|
| Start git in a project that has none | `git init` |
| See what would be installed, without writing | `/tmp/ai-kit/ai/install.sh --dry-run` |
| Install for Claude Code | `/tmp/ai-kit/ai/install.sh --tool claude` |
| Install for Cursor | `/tmp/ai-kit/ai/install.sh --tool cursor` |
| Install for Codex | `/tmp/ai-kit/ai/install.sh --tool codex` |
| Install for Antigravity | `/tmp/ai-kit/ai/install.sh --tool antigravity` |
| Install for several tools | `/tmp/ai-kit/ai/install.sh --tool claude,codex` |
| Install for every tool | `/tmp/ai-kit/ai/install.sh --tool all` |
| Install into another folder | `/tmp/ai-kit/ai/install.sh --tool claude /path/to/project` |
| Install although the project has uncommitted changes or no commit yet | `/tmp/ai-kit/ai/install.sh --tool claude --force` |
| Show the installer's options | `/tmp/ai-kit/ai/install.sh --help` |
| Save the installed files | `git add -A && git commit -m "install ai kit"` |

### Update

| Goal | Command |
|---|---|
| Get the newest kit | `git -C /tmp/ai-kit pull` |
| See what an update would change | `/tmp/ai-kit/ai/install.sh --update --dry-run` |
| Update the project | `/tmp/ai-kit/ai/install.sh --update` |
| Update although the project has uncommitted changes | `/tmp/ai-kit/ai/install.sh --update --force` |
| Add a tool to an installed project | `/tmp/ai-kit/ai/install.sh --update --tool claude,codex` |
| Copy edited rules to the other tools' folders | `/tmp/ai-kit/ai/install.sh --sync-rules` |
| See which version the project has | `sed -n 2p .context/kit.lock` |
| See which tools the project has | `sed -n 3p .context/kit.lock` |

A tool added after `project-setup` gets the project's filled rules, not the kit's empty ones: the installer copies each rule from the folder of a tool that already has it and rewrites only the frontmatter. Skills are the same files for every tool.

With more than one tool, each rule exists once per tool, and an edit to one copy does not reach the others. After a rule is edited (by `project-setup` or by hand), `--sync-rules` copies the rules of the first tool's folder (`.claude/`, then `.cursor/`, then `.agents/`) to the other folders, each in its own frontmatter. It touches no other file and needs no clean tree.

An update keeps the tools chosen at install. Pass `--tool` only to change them, and name the full list: a tool you leave out is no longer updated, and its files are listed for you to delete by hand.

### In the agent: setup

| Goal | Command |
|---|---|
| Fill the profile and the rules after install | `project-setup` |
| Report what is empty or out of date, writing nothing | `project-setup check` |
| Write or refresh every unit README | `unit-readme all` |
| Update the READMEs of units whose code changed | `unit-readme` |
| Update one unit's README | `unit-readme <unit>` |
| List behavior that has no test, writing nothing | `unit-tests check` |
| Write the missing tests of one unit | `unit-tests <unit>` |
| Go through every unit, one at a time | `unit-tests all` |

### In the agent: release pipeline

| Step | Command |
|---|---|
| 1. Write the brief | `release-brief` plus your notes, the version and the feature names |
| 2. Write the work order | `release-plan <version>` |
| 3. Write the code, tests and docs | `release-implement <version>` |
| 4. Review against the plan | `release-review <version>` |
| 5. Write the report and changelog | `release-reports <version>` |
| Steps 3 to 5 in one go, for every signed plan of the version | `release-run <version>` |
| The same for some features only | `release-run <version> <feature> <feature>` |
| Apply the fix task of a review | `release-implement <version> fix` |
| A small fix in one feature | `release-fix` plus what is wrong |

Start each step in a new session. Sign the brief and the plan before the next step. `release-run` starts after both are signed, gives each step its own subagent, and commits the code on a branch; it never pushes.

### Leave it running

`release-run` asks nothing after it has started. `release-plan` closes every question before you sign, and `release-run` checks the rest in its first minutes, in one message.

1. Sign the brief and the plan. Commit or put aside any other change.
2. Let the agent run the commands listed under the plan's **Ready to run** without a prompt, and `git add` and `git commit`. In Claude Code, use auto mode or allow them in `.claude/settings.json`. A prompt nobody answers holds the run, and the kit cannot prevent that.
3. Keep the machine awake and online.
4. Type `release-run <version>` and wait for the line that says you can leave.

**Several plans at once.** `release-run <version>` takes every signed packet of the version. The **Depends on** line of each plan sets the order: a packet starts when the ones it needs are finished, and independent packets run at the same time, two at most. Each is built on its own branch in its own folder under `.worktrees/`, then merged into the local `release/<version>` branch when its review approves it. Your main branch is not touched. Plan a packet that others need first, and sign all the plans before the run. Running two at once saves time, not usage.

When something goes wrong, it decides by the brief and the plan, writes the decision down, and finishes the rest. It ends in one of two ways:

| Ends as | What you find |
|---|---|
| finished | the code on a branch, `review.md` and `report.md`, with the decisions it took |
| unfinished | the code on a branch and `review.md` with what is still open; no `report.md`, because a report freezes the packet. `release-run <version>` continues from there |

## Install

You need `git` and `bash`. The project must be a git repository with no uncommitted changes, so that the install is one clean diff you can review or undo.

1. Get the kit. Add `--branch v<version>` to get one tagged version instead of the latest:

   ```bash
   git clone --depth 1 https://github.com/AhmedTahaMohamedeen/ai_skills.git /tmp/ai-kit
   ```

2. From the project's root, run the installer:

   ```bash
   /tmp/ai-kit/ai/install.sh --tool claude
   ```

   `--tool` is `claude` (default), `cursor`, `codex`, `antigravity`, a comma-separated list of them, `both` or `all`; see **Tools**. Add `--dry-run` to see the list of files without writing anything.

3. Review the changes and commit them.

4. Open the agent in the project and run the setup skill:

   ```text
   project-setup
   ```

   It reads the build files and the code, shows what it found, asks about what it could not confirm, and fills the profile and the rules. It does not edit source code and does not run the build.

5. Commit the filled files.

### New project or existing project

The installer does the same thing for both. The difference is in `project-setup`, which asks one question: which structure the project uses.

| Project | Choice | Result |
|---|---|---|
| New, no code | a preset | The preset's architecture and testing rules are the structure. The first feature is built to them. |
| Has code | keep what the code has | The rules are filled from the code as it is, in its own names. |
| Has code | a preset | The preset is the structure for new features. Existing code stays where it is and is recorded under "Patterns in use". |

The user makes this choice, not the agent. Nothing is moved or renamed in any of the three.

A new project's profile, rules and briefing describe an app with no features. After the first feature is reported, run `project-setup` again: it compares them with the code and lists what to refresh.

For a project with code, two more runs are useful after setup: `unit-readme all` writes the unit READMEs, and `unit-tests check` lists behavior that has no test.

### What the installer does to files that already exist

| File | First install |
|---|---|
| `AGENTS.md` | replaced; `project-setup` compares it with the old one in git and lists the rows that were dropped |
| `.context/project.md`, `.context/architecture.md`, the architecture rule, the testing rule | kept if they exist; these belong to the project |
| every other kit file | written, replacing a file with the same path |

## Update

```bash
/tmp/ai-kit/ai/install.sh --update
```

The installer records what it wrote in `.context/kit.lock` (the kit version and a checksum per file). On update it compares each file with that record:

| File | What happens |
|---|---|
| owned by the kit, not changed in the project | replaced with the new version |
| owned by the kit, changed in the project | skipped and listed; compare it with the kit's copy by hand |
| owned by the project | never touched |
| removed from the kit | listed; delete it by hand if it is unused |

Then run `project-setup check` in the agent. It reports what the new version expects that the project does not have yet, and writes nothing.

`project-setup` writes the real globs into the `paths` line (`globs` in Cursor and `.agents/`) of the `feature-readme` rule. An update keeps that line and replaces the rest of the rule. A rule whose text was changed in the project is skipped and listed like any other file.

## Use

The release pipeline runs in this order. Each skill writes its output and stops.

| Step | Skill | Writes |
|---|---|---|
| 1 | `release-brief` | the technical brief |
| 2 | `release-plan` | the work order |
| 3 | `release-implement` | code, tests and living docs |
| 4 | `release-review` | the review |
| 5 | `release-reports` | the report and the changelog |

`release-run` does steps 3 to 5 in one go, with a new subagent for each and no questions on the way. `release-fix` is for a small fix in one feature. The full list is in `AGENTS.md`.

## Changing the kit

Edit the files here, then raise `VERSION`, put the new number in step 2 of **Quick start**, and tag the commit `v<version>`. A project keeps the version it installed until someone runs the update.
