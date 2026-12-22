---
name: unit-readme
description: >-
  Use when unit READMEs (the README.md next to a feature or module) may be out
  of date: after pulling, merging or receiving another developer's code, after
  code changed without the release skills, when a unit has no README, or when
  the user names the unit-readme skill.
---

# Unit README

Bring the `README.md` of every changed unit back in line with the code. Run it; it updates what needs updating and tells you what it changed.

**Project values.** `{key}` is a row in the project profile, `.context/project.md`. A **unit** is one entry of `{unit_readmes}` (a feature folder, a module, a shared area, the repo root). Template: `docs/features/_templates/unit-readme.md`.

## Invoke

| Invoke | Updates |
|---|---|
| `unit-readme` | every unit whose code changed since the last run |
| `unit-readme <unit>` | that one unit (creates the README if it has none) |
| `unit-readme all` | every unit (creates the missing READMEs) |

`<unit>` is a unit's folder path or a feature name from `docs/features/README.md`. If it matches no unit in `{unit_readmes}`, say so and stop.

## Steps

1. **Pick the units.**
   - `unit-readme <unit>`: that unit.
   - `unit-readme all`: every unit in `{unit_readmes}`.
   - Plain `unit-readme`: take the commit in `.context/unit-readme-checked` (the last full run). If the file is missing, ask the user for the last commit they trust, or offer `unit-readme all`. Run `git diff --name-status <commit>..HEAD` and map each changed file to its unit; add uncommitted changes (`git status --short`). A file inside nested units belongs to the deepest one. Count any file whose change can alter a README fact: source, tests, manifests, build files, bundled libraries. READMEs and `docs/` do not count. Units with no changed file are skipped.
2. **Read each unit.** Its README and what proves its contract from outside: the callers of its entry points, and the base classes and shared helpers it relies on. For `<unit>` and `all`, read all of its source files. For a plain run, read the diff, the changed files in full and their callers, and re-prove the README lines that name a changed file; the other lines are spot-checked.
3. **Update the README** so every line is true of the code now:
   - fix lines the code no longer matches, with the new exact values;
   - fix or remove anchors whose file or symbol was renamed, moved or deleted;
   - add what is new: types, entry points, storage names, network hosts, folders;
   - remove what is gone, and remove a **Known gaps** line the code has fixed;
   - leave lines that are still true exactly as they are.
   A unit with no README gets a new one from the template. An existing README keeps its own sections and its old anchors; only the lines you write follow the rules below. The exception is an anchor that names a member without its type (`[File.kt:fetch]`): rewrite it as `Type.member` when you check that line.
   **Other units.** For every symbol or file the change deleted or renamed, search the other unit READMEs and fix the lines that name it. Fix nothing else in a unit you did not check.
4. **Index.** In `docs/features/README.md`, set the unit's **Unit README** column to `yes` when you create its README.
5. **Record.** After a plain run or `unit-readme all`, write the `HEAD` commit hash to `.context/unit-readme-checked`. A one-unit run does not write it: the other units have not been checked.
6. **Report.** Per unit: for an updated README, the lines added, changed and removed, in a short list; for a new README, one line per section and the Known gaps in full. Name the units that were checked and needed no change. Group a long list by section. List separately the lines that were already untrue before this change. After a plain run, also name the units that still have no README, and the guides or other docs the diff changed (names only; this skill does not check them).

## Writing rules

- **Anchors.** A contract line ends with the code that proves it: `[File.ext:symbol]` (a member is written with its type, `[File.ext:Type.member]`). No line numbers.
  - The symbol is a top-level name (`OrderStatus`) or `Type.member` for a member (`OrderRepository.fetchOrders`).
  - Use the bare file name when it is unique in the repo; otherwise add enough of the path to make it unique (`orders/orders_module.ext`).
  - An anchor may point to a file in another unit when that is where the proof is.
  - A line that says something does **not** exist ("no storage", "no tests") has no anchor. For a file with no symbols (a manifest, a build file), name the block or attribute.
- **Counts.** A count of places in code ("five call sites") is followed by exactly that many anchors, each one opened and checked. Values such as delays and limits need one anchor.
- **Code as it is.** Describe what the code does, including where it breaks the project's own rules. Do not describe the intended design as if it were built.
- **Exact values.** Numbers, orders and names, not "handles errors properly".
- **Known gaps.** A defect seen while reading goes under Known gaps with its anchor. Do not fix it. A gap is wrong behaviour: a wrong result, lost or stale data, an unhandled failure, a crash, code nothing calls. Style, naming and redundant code are not gaps. A defect in another unit's code that breaks this unit is listed here, anchored to that file.
- **Sections** follow the template: Purpose, Layer mapping or Structure, Data flow, then Contract (Interface, Invariants, Side effects, Verification, Known gaps). Layers and the data-flow chain are the ones `{architecture_brief}` describes for this project. Delete Known gaps when there are none. The repo-root README uses System blueprint instead of Contract.
- A subfolder gets a section in its unit README, never a file of its own.

## Do not

- Edit source code.
- Edit guides, format docs or version packets; a unit README covers how the unit is built, nothing else. The one `docs/` edit is the Unit README column of the features index.
- Glob `docs/`.
