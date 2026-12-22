# Usage guide (template)

Copy to `docs/features/<name>/guide/README.md`. Product behavior for the people who use or support the feature. No folder trees, type lists or dependency-injection wiring; link the unit README for those. Write what the user sees, in the words on the screen. Delete a section that has nothing to say.

# <Feature> — how it works

For users and developers who need the **product behavior**, not the code layout.

How it is built: [unit README](<relative path to the unit README>).

---

## What it does

(Two or three sentences: what the feature is for and when the user meets it.)

---

## Journey

1. **<Step>** — what the user does and what happens.
2. 

---

## Statuses the user sees

| Status | Meaning |
|---|---|

---

## Rules and limits

(Behavior a user or tester must know: timeouts, offline behavior, what is kept across a restart, what is lost.)

---

## Testing and support

(Keep this section only if at least one of the two files exists; list only those that do.)

- Manual QA matrix: [testing.md](../testing.md)
- Symptoms and recovery checks: [troubleshooting.md](../troubleshooting.md)
