# AI kit

Rules, skills, context files and doc templates that make a coding agent work the same way in every project. The kit is stack-neutral: after install, the `project-setup` skill fills it from the project's own code.

Works with Claude Code and Cursor.

## What is in the kit

| Folder | Goes to (in the project) | What it is |
|---|---|---|
| `AGENTS.md` | `AGENTS.md` | the agent map: which file to read for which task |
| `context/` | `.context/` | the project profile, the architecture briefing and the topic templates |
| `rules/` | `.claude/rules/` or `.cursor/rules/` | architecture, testing, README and release-packet rules |
| `skills/` | `.claude/skills/` or `.cursor/skills/` | the release pipeline and the setup, README and test skills |
| `docs/` | `docs/` | templates for feature docs and version packets |
| `stacks/` | `.context/_templates/stacks/` | ready structures for android, flutter, web and backend |

`install.sh`, `VERSION` and this file stay in the kit.

## Install

You need `git` and `bash`. The project must be a git repository with no uncommitted changes, so that the install is one clean diff you can review or undo.

1. Get the kit at the version you want:

   ```bash
   git clone --depth 1 --branch v<version> <kit-repo-url> /tmp/ai-kit
   ```

2. From the project's root, run the installer:

   ```bash
   /tmp/ai-kit/ai/install.sh --tool claude
   ```

   `--tool` is `claude` (default), `cursor` or `both`. Add `--dry-run` to see the list of files without writing anything.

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

`project-setup` writes the real globs into the `paths` line of the `feature-readme` rule. That counts as a change in the project, so an update skips that file and lists it.

## Use

The release pipeline runs in this order. Each skill writes its output and stops.

| Step | Skill | Writes |
|---|---|---|
| 1 | `release-brief` | the technical brief |
| 2 | `release-plan` | the work order |
| 3 | `release-implement` | code, tests and living docs |
| 4 | `release-review` | the review |
| 5 | `release-reports` | the report and the changelog |

`release-fix` is for a small fix in one feature. The full list is in `AGENTS.md`.

## Changing the kit

Edit the files here, then raise `VERSION` and tag the commit `v<version>`. A project keeps the version it installed until someone runs the update.
