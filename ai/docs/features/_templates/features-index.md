# Features index (template)

Copy to `docs/features/README.md` with the **project-setup** skill. One row per feature folder. This index is where skills resolve feature names, so the folder names must match the code (`{feature_code}`). Add a row when a feature is created; do not add rows for planned features. Drop everything above `# Features` in the filled file.

# Features

Index of product features. Folder names match the feature folders in code.

```text
How this feature is built →  the unit README next to its code
How this feature is used  →  docs/features/<name>/guide/README.md
Human index               →  docs/features/<name>/README.md
```

A nested feature lives under its parent, `docs/features/<parent>/<child>/`, with the same layout. It is not a top-level feature.

## Files per feature (add only with real content)

```text
docs/features/<name>/
├── README.md           # one purpose sentence + links
├── guide/README.md     # how it is used
├── data-format.md      # external file / payload / config contracts
├── api.md              # HTTP this feature actually calls
├── security.md         # threat model for this feature
├── decisions.md        # why, evidenced in code
├── testing.md          # manual QA
├── permissions.md      # platform permissions
├── troubleshooting.md  # symptom → cause → check
├── assets/             # screenshots for the guide
└── updates/            # CHANGELOG; <version>/ when this feature ships
```

Do not copy folder trees or dependency-injection wiring into these files. Do not add empty stubs.

## Features

| Feature | Nested | Unit README | Guide |
|---|---|---|---|
| `<name>` | — | yes / no | yes / no |

The name is plain code until `docs/features/<name>/README.md` exists; then it is a link. **Nested** lists child features built like a feature of their own, or `—`. A project with no features yet has no rows.
