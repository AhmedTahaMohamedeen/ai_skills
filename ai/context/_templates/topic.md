# <product> — <topic> briefing

<!-- SETUP NOTE — delete when filled.
Installed at `.context/_templates/topic.md`. Copy it to `.context/<topic>.md`, one file per topic, named in lower case with underscores (`session_lifecycle.md`).
A topic is one thing that cuts across features and that a correct-looking change can break: a threading rule, a data lifecycle, a storage schema, a module boundary.
A topic that belongs to one feature goes in that feature's unit README instead.
Each topic also gets a short rule with the same name, from `.context/_templates/topic-rule.md`. This file explains; the rule enforces. Do not repeat one in the other.
Write what the code does today. Every fact ends with an anchor, `[File.ext:symbol]`, naming the code that shows it. -->

(One or two sentences: what this topic is, and what goes wrong when it is broken.)

Rule (enforced): `<rules folder>/<topic>.md`. Task → file map: `AGENTS.md`.

---

## Where it lives

| Part | Role | Code |
|---|---|---|
| (name) | (one line) | `[File.ext:symbol]` |

---

## How it works

(The mechanism in the order it happens. Short paragraphs or a numbered list. One code excerpt copied from a real file, with its path, if the shape is hard to describe in words.)

---

## What must stay true

(The invariants, one line each, each with its anchor. These are the lines the rule turns into instructions.)

- 

---

## Known exceptions

(Places where the code departs from the lines above today, each with its anchor. "None." if there are none. Recording an exception does not approve it.)

---

Checked against the code: <date>.
