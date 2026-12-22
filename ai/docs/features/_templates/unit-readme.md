# Unit README (template)

Copy to the unit's folder as `README.md` with the **unit-readme** skill. A unit is one entry of `{unit_readmes}` in `.context/project.md`. This file is the only place that says how the unit is built. Every line must be true of the code today.

**Anchors.** A contract line ends with the place that proves it, written `[File.ext:symbol]` (a member is written with its type, `[File.ext:Type.member]`): the file name and the function, type or constant. Use a symbol, not a line number, so the anchor survives edits. Several anchors may follow one line. A line about a non-code file names the element or key: `[AndroidManifest.xml:application]`, `[strings.xml:app_name]`. A line that states an absence ("Network: none") has no anchor.

Delete a section that has nothing to say. Usage journeys go in the guide; formats go in `data-format.md`; history goes in version packets.

Three shapes follow. Use the one that fits the unit.

---

## Shape 1 — feature unit

# <Name> feature

(One sentence: what this unit is responsible for.)

Package: `<package or folder of this unit>`

(If the unit has no layer of its own, say so here and link the units it reuses.)

---

## Purpose

- (What the unit does, one behavior per bullet.)
- (Who is supposed to call into this unit and how; then each caller that goes around that, named with its file.)

---

## Layer mapping

```text
<unit folder>/
├── <layer>/
│   ├── <folder>/        # the types in it
│   └── <folder>/        # …
└── <layer>/
    └── <folder>/        # …
```

### <layer>

| Type | Role |
|---|---|
| `<Type>` | (what it does, in one line) |

(One `### <layer>` table per layer the unit has.)

### Dependencies

(Types owned by other units that this unit's behaviour depends on. Group shared UI and theme by folder; do not list every widget.)

| Type | From |
|---|---|

---

## Data flow

```text
<entry point>
  → <next type>.<member>
    → …
      → <data source> (what it holds)
```

(Use the chain this project has, as `.context/architecture.md` describes it. Do not add steps the project does not have.)

(A diagram of the same flow is optional.)

Other entry points:

- `<caller>` → `<type>.<member>` → … (why it exists)

---

## Contract

### Interface

| Symbol | Notes |
|---|---|
| `<symbol>` | (signature, parameters, defaults, what callers rely on) [File.ext:symbol] |

### Invariants

- (A rule the code enforces, stated with its exact values.) [File.ext:symbol]

### Side effects

- (Storage: names and keys.) [File.ext:symbol]
- (Network: hosts, timeouts, when it is called.) [File.ext:symbol]
- (Devices, files, threads, UI prompts, logs.) [File.ext:symbol]
- (Shared resources this unit adds to: translation keys, route names, permissions.) [File.ext:symbol]

### Verification

- `<the command that runs this unit's tests>`, or "No automated tests" and the check that does exist (for example the analyzer command).
- (What those tests cover, and what has no test at all.)

### Known gaps

- (A defect or missing behavior seen in the code while documenting it, stated as fact.) [File.ext:symbol]

---

## Shape 2 — module, shared area or tool unit

# <unit name>

(One sentence: what this unit is responsible for.)

Module: `<module id, namespace, build constraints>`

Dependencies: (other units and external artifacts this unit depends on, and where they resolve from.)

(In the Contract, **Interface** is what other units or the system start from: exported types and functions, or for an app module its entry points, such as the application class and the launcher activity.)

## Structure

```text
<unit folder>/
├── <file or folder>     # role
└── <file or folder>     # role
```

### <subfolder>

(Only for a subfolder that needs its own explanation. A subfolder gets a section here, never a README of its own.)

## Contract

(Same parts as Shape 1: Interface, Invariants, Side effects, Verification, Known gaps. A part with nothing to say is deleted, here as in Shape 1.)

---

## Shape 3 — repo root

# <product>

(Product summary and current version.)

## System blueprint

(How the build is split, which rules hold across units, and what the app touches outside its own process. Each unit's README holds its own contract.)

### Module graph

```text
<unit> ──► <units it depends on>
```

### Modules

- [<unit>](<unit>/README.md): (role in one or two sentences.)

### Global invariants

- (A rule that holds across units, and where it is enforced.) [File.ext:symbol]
- (Where the code does not hold to the intended layering, listed case by case.) [File.ext:symbol]

### Global side effects

- (Databases, preferences, public files, network, hardware, system roles.) [File.ext:symbol]

### Verification

- (The command for all units, the command for one unit, and any boundary-check scripts.)
