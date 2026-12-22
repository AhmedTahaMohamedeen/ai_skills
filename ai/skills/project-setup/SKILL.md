---
name: project-setup
description: >-
  Use when the shared skills and rules were just installed in a project and
  .context/project.md is empty or has empty rows, when the architecture rule
  still has <fill> slots, when the project's paths, test command or stack
  changed, or when the user names the project-setup skill.
---

# Project setup

Fill the project-owned files the other skills depend on, from what the repository actually contains. Run once after install; safe to run again.

Invoke: `project-setup`. `project-setup check` only reports what is empty or out of date.

## What it fills

| File | From | Content |
|---|---|---|
| `.context/project.md` | installed empty table | every key the skills read, with its status |
| the architecture rule (`architecture_rule`) | installed outline with `<fill>` prompts, or a preset | this project's structure, in its own names, with one real example per section |
| the testing rule (`test_rule`) | installed outline with `<fill>` prompts, or a preset | this project's test levels, tools, doubles and naming, with one real test per row |
| the other installed rules | installed with `{source_globs}` in their frontmatter | the `paths` line only |
| `.context/local.env` and its line in the root `.gitignore` | the user's answer | this machine's settings for the commands (a JDK path); only when one is needed. Add the `.gitignore` line first and check it with `git check-ignore` |
| `.context/architecture.md` | installed template | one-page briefing |
| `docs/features/README.md` | `docs/features/_templates/features-index.md` | one row per feature found in code |
| `.context/<topic>.md` | `.context/_templates/topic.md` | one briefing per cross-cutting topic the user confirms; none on most first runs |
| the topic rule, `<topic>.md` next to the architecture rule | `.context/_templates/topic-rule.md` | at most ten instructions for that topic, with a `paths` line narrower than `{source_globs}` |
| `AGENTS.md` | installed map | one row per `.context/<topic>.md` briefing other than `project.md` and `architecture.md`; unchanged if there are none |

**Placeholders.** In the body of a rule or skill, `{key}` stays as written: readers look it up in the profile. In a rule's frontmatter `paths` line the tool reads the text literally, so setup replaces `{source_globs}` there with the real globs.

**Tools.** The `tool=` line of `.context/kit.lock` lists the tools the kit was installed for. Each has its own rules folder and its own name for the frontmatter line that holds a rule's globs; wherever this skill says `paths`, use that tool's line:

| Tool | Rules folder | Globs line |
|---|---|---|
| `claude` | `.claude/rules/*.md` | `paths` |
| `cursor` | `.cursor/rules/*.mdc` | `globs`, with `alwaysApply: false` |
| `codex`, `antigravity` | `.agents/rules/*.md` | `globs`, with `trigger: glob` |

Keep the other frontmatter lines the installer wrote. Cursor's globs are written with no quotes and no space after a comma; the other two are quoted, with `, ` between globs. A preset file is written in the `claude` form: when it is copied into another tool's folder, its `paths` line becomes that tool's lines. With more than one rules folder, fill the rules in the first one in this table's order, write that path in the `architecture_rule` and `test_rule` rows, then give each other folder the same body under its own frontmatter. A new topic rule goes in every rules folder. In the report, tell the user that the kit's installer repeats this copy after a later edit: `install.sh --sync-rules`, run from the project's root with the path of the kit they installed from. The installer does this copy itself when a tool is added after setup; a rule in another folder that still has `<fill>` prompts or `{source_globs}` in its frontmatter was missed, so in `check` mode report it.

**Template headers.** Each template starts with a block that explains how to use it (a "(template)" heading or a SETUP NOTE comment). Drop that block from the filled file.

If one of the files in this table is missing, stop and tell the user the install is incomplete. Do not recreate it from memory.

## Structure: a preset, or what the code has

Before step 2, ask one question: which structure the project uses. Offer the presets listed in `.context/_templates/stacks/README.md` (the installer puts the kit's `stacks/` folder there), marking the one that matches the build files, and **keep what the code has**. A project with no source files gets presets only.

- **Keep what the code has**: the flow below, unchanged.
- **A preset, no code yet**: copy the preset's `architecture-standards.md` and `testing-standards.md` over the installed rules (a minimal preset has no testing rule: fill the installed one from the user's answers). Start the profile from the preset's `profile.md` and ask for `product` and the names the preset leaves open (`<app>`, `<base>`). Steps 6 to 9 have no code to read: write the briefing from the preset, leave the feature index empty and write no topic files.
- **A preset, with code**: copy the preset the same way, then run step 6's survey against it. Every point where the code differs goes in **Patterns in use**, with the preset as **Preferred for new code**; the table goes in the rule's "Keep the existing structure" section. A profile row the code shows comes from the code; a row the code cannot show yet (the feature folder of an app with no features, a command no file names) comes from `profile.md`. `review_focus` is always copied from it. Do not move or rewrite existing code.

With either preset choice:

- Replace the names the preset leaves open (`<app>`, `<base>`) with the project's own, in the copied rules and in the profile rows.
- A preset rule already has real globs in its frontmatter. Keep them and write the same value in `source_globs`, unless the project has source roots they do not match; then widen both.
- A row copied unchanged from `profile.md` has status **default**: it is shown in the step-5 table and not asked about one by one.
- In the copied testing rule, keep every row. Where the project does not have a tool, a test level or a helper the rule names, add one line under section 1 that lists them as **chosen, not yet in code**.

Write the choice at the end of the profile's `stack` row, after the stack itself: `Kotlin, Jetpack Compose; preset: android`, or `…; preset: none`. On a re-run, do not ask again and do not copy a preset over a filled rule. Compare the filled rules with the preset in `.context/_templates/stacks/<stack>/` and list the preset's lines the project's rule lacks; add the ones the user picks.

## A project that already has filled files

An upgrade from an older kit, or a re-run, finds some of these files already written by the project. A filled file is the project's own: keep its content and work around it.

- **Filled architecture rule** (no `<fill>` prompts): do not rewrite its sections. Make its frontmatter valid for this tool: a `paths` line with the rule's globs, and no leftover keys from another tool. Append the **Patterns in use** table from step 6 as a last section (columns: Point, Patterns found with a feature that uses each, Preferred for new code).
- **Filled `.context/architecture.md` or `docs/features/README.md`**: compare with the code and report the differences; change lines only with the user's yes.
- **Links the install broke**: fix a link in a kept file that points at a file the install renamed or removed (an old rule or skill path). This is the one edit that needs no yes; list each one.
- **Rows the new `AGENTS.md` dropped**: compare with the previous one (`git diff HEAD -- AGENTS.md`) and list the project's own rows that are gone, so the user can say which to restore.
- **Statements the code contradicts** in any kept file go in the report, each with the file and the evidence. Do not correct them unasked.
- **A machine path inside a profile command** (`JAVA_HOME=/Users/… ./gradlew …`, from an older kit): move it to `.context/local.env` and leave the plain command in the row, with the user's yes. Replace the profile note that tells people to write it in the command, and add the note that names the needed version (below).
- **Notes that the code has overtaken**: a line marked "chosen, not yet in code", "none yet" or "not in code yet" in a rule or the briefing, a **Patterns in use** row whose code is gone, a profile row of any status that the code no longer matches (a `stack` row without a library the build files now have). Usual after the first feature lands. Show the old and new text of each together and change them on one yes.
- In the report, leave out `unit-readme all` when unit READMEs exist; suggest plain `unit-readme` or one unit instead.

## Flow

1. **State.** Read `.context/project.md`. List the rows that are empty. In `check` mode, also compare filled rows with the repository (does the path exist, does the task a command names still exist in the build files), check that each anchor in a `.context/<topic>.md` briefing and its rule still names existing code, and stop after reporting.
2. **Discover, read-only.** Find the evidence for each row. Read existing agent and project docs (`CLAUDE.md`, an existing `AGENTS.md`, the root `README.md`) as leads, then confirm each fact in the code; these files are often out of date.
   - `product` — the app name the user sees (app config or manifest label). If the package name, the app name and the docs disagree, it is a **guess**: ask.
   - `stack`, `version_file` — build and dependency files at the repo root and in each module.
   - `source_globs`, `feature_code` — every source root that a unit README covers (all modules, all languages), and the folder that holds one subfolder per feature. Read two or three feature folders to confirm the pattern. If the architecture rule applies to part of that code only (one app module), its own `paths` line is that narrower glob.
   - `build_command` — the command that checks the code without running tests: a compile task, or the analyzer or linter the project is configured for. Look in build files, CI config and analyzer config. If no file pins the runtime the build tool needs (a JDK, a Node version), compare the machine default (`java -version`, `node --version`) with what the build tool supports, and ask the user when it is outside that or you are not sure; this skill does not run the build to find out. A path the user gives goes in `.context/local.env` as `NAME="value"`, not in the command. Then add one line to the profile's Notes with the version and no path ("The build needs JDK 17; set `JAVA_HOME` in `.context/local.env` if the machine default differs"), so a fresh clone knows.
   - `feature_tests`, `test_command`, `test_results`, `test_example` — the test source root, the test task, where results are written, and one existing test of business logic. Take the per-feature form of the test command from CI config, build files or the previous kit's skills (`git show HEAD:<path>`); leave out machine-local paths; one the command cannot run without goes in `.context/local.env`. A project with no tests gets `none` in all four. A placeholder test from the project template (one that asserts `2 + 2`) is not a test of business logic: `test_example` is `none` and the other three rows are filled. `test_results` is also `none` when the test tool writes no results folder.
   - `test_command_all`, `device_test_command` — the task that runs every test with no device, and the task that runs device or end-to-end tests. Take both from CI config or build files. `none` when the project has no such tests.
   - `unit_readmes` — the repo root, each build module, each feature folder, and each top-level shared folder that other code depends on, written as full paths. A shared folder the preset names is listed before it exists. Every folder that already has a unit README is a unit. Otherwise use the coarse level (one per top-level shared folder); the user can split one later.
   - `default_branch` — the remote's default branch (`origin/HEAD`). If it is not set, or CI and the branch list show another flow (release branches, a promotion chain), it is a **guess**: ask which branch releases are compared against.
   - `local_only_files` — entries in the ignore files (root and per platform) that are machine-local configuration or secrets. Leave out build output and caches. If such a file, or a keystore, is tracked in git, tell the user; do not open it.
   - `architecture_rule`, `test_rule`, `architecture_brief` — where the installed files are.
3. **Propose the profile.** Show the filled table with the evidence for each row (the file it came from). Mark each row **found**, **guess** or **unknown** (an unknown row is written empty with status `unknown`).
4. **Ask** only about **guess** and **unknown** rows, 1–2 at a time. `review_focus` is never a question: copy the `review_focus` row of the stack that matches the build files, from `.context/_templates/stacks/<stack>/profile.md`, with status **default**. This holds with a preset and with "keep what the code has". When no stack matches, use the general list in `.context/_templates/stacks/README.md`. Drop an item only when it names something the project's stack will never use; an item about code the project does not have yet stays. On a re-run, leave a filled `review_focus` row as it is.
5. **Write `.context/project.md`** after the user confirms the table, with the **Status** column filled (found, guess, default, or confirmed once the user answers). On a re-run, fill empty rows and change a filled row only with the user's yes.
6. **Architecture rule.** In the frontmatter of each installed rule, replace `{source_globs}` with the value from the profile. Then answer each `<fill>` prompt of the architecture rule from the code: folder names, type naming, and one short example copied from a real file, with its path. Delete a section the project has no answer for and renumber the rest.
   **Survey for variance.** Two or three features do not show how consistent the code is. For each point you write down (state naming, model factories, imports between features, where dependencies are created), search all features for the other ways it is done. Record every pattern with the code that uses it (a feature, or a file when the project has no features yet) in the **Patterns in use** table. Then ask the user, for each point, which pattern new code should prefer, and write the answer in the last column ("not decided" if they do not say). Recording a pattern is not approving it, and a preference is for new code only: do not propose moving existing code.
   **Testing rule.** Answer each `<fill>` prompt of the testing rule from the existing tests: the test framework and helpers in the dependency files, where tests sit, how they are named, fakes or mocks, how async work and time are controlled, and the path of one real test per level and per layer. Read tests from several features, not one. Its `paths` line must match the test folders too: add their globs when `{source_globs}` does not cover them. Delete the rows and sections the project has no tests for. Where tests follow more than one style (two mocking libraries, two naming forms), record each with a test that uses it and ask the user which one new tests should prefer.
   A project with no tests has nothing to record. Offer the usual choices for the stack, each as a **guess**, ask the user, and write each answer marked **chosen, not yet in code**. Do not add a dependency or a test folder; the first plan or `unit-tests` does that.
7. **Architecture briefing.** Fill `.context/architecture.md` from the same reading: call chain, one line per feature folder, shared plumbing. Link the rule; do not repeat it.
8. **Feature index.** Fill `docs/features/README.md` with one row per feature folder found in code. A **nested** feature is a subfolder that is itself built like a feature (its own entry point and layers); list it in its parent's Nested column. A plain subfolder of a feature is not one. Mark whether a unit README and a guide exist.
9. **Topics.** A topic is one thing that cuts across features and that a correct-looking change can break: a threading rule, a data lifecycle, a storage schema, a module boundary. Candidates come from what you already read: section 7 of the architecture rule, the `review_focus` row, and warnings in existing docs that the code confirms. Show the candidates, each with the code that shows it, and ask the user which to write. No candidates, or no yes, means no topic files; a project with no code has none.
   For each topic the user confirms, write two files with the same name:
   - `.context/<topic>.md` from `.context/_templates/topic.md`: where it lives, how it works, what must stay true. Every fact carries its anchor.
   - `<topic>.md` in the rules folder from `.context/_templates/topic-rule.md`: the same invariants as instructions, at most ten. Its `paths` line lists only the folders where the topic can be broken.
   Then add the topic's row to the **Cross-cutting** table of `.context/architecture.md`. A topic that belongs to one feature is not a topic: it goes in that feature's unit README. An existing `.context/<topic>.md` with no rule gets the rule only; do not rewrite the briefing.
10. **Agent map.** In `AGENTS.md`, add one row per `.context/<topic>.md` briefing other than `project.md` and `architecture.md`. On a fresh install there are none; leave the file unchanged.
11. **Report.** List every file written and every row still `none`, guess or unknown. List what you found in existing docs (`CLAUDE.md`, `README.md`) that the code contradicts, so the user can fix those files; do not edit them. Then the next steps: `unit-readme all` to write or refresh the unit READMEs, `unit-tests check` to see which existing behavior has no test, and `release-brief` for the first task.

Steps 6–10 write docs in more than one folder, so they are a bulk doc run: before step 6, show the exact list of files those steps will create or change, with the count, and wait for an explicit yes. Topic files are not known yet at that point: show their list again in step 9, after the user picks the topics. `.context/project.md` is approved separately in step 5.

## Rules

- **Evidence over convention.** A row is **found** only if a file in the repository shows it. A value that is only typical for the stack is a **guess** and goes to the user.
- **Describe, do not design.** The architecture rule records the structure the code has today, and the testing rule records how the existing tests are written. Do not introduce layers, types or folders the project does not use, and do not suggest restructuring. The user changes the structure only by asking for it.
- **No empty stubs.** Do not create per-feature READMEs, guides, changelogs or version folders. Those appear when a feature is documented or shipped. Do not create a topic briefing or a topic rule the user did not confirm.
- **No secrets.** Never copy keys, passwords or tokens into the profile, even if a build file shows them. `local_only_files` holds file names only.

## Hard stops

- Do not edit source code or build files. The only edit to the root `.gitignore` is the `.context/local.env` line.
- Do not run the build or the tests to discover the test command. Read the build files; ask if unsure.
- Do not overwrite a filled profile row, a filled rule section, a filled `.context/architecture.md` or an existing `docs/features/README.md` without the user's yes.
- Do not glob `docs/`. To see whether a feature has a guide, test the exact path `docs/features/<name>/guide/README.md`. Listing `docs/features/` one level deep is allowed, to find doc folders with no feature in code.
