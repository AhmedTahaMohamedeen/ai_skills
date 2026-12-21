# Profile values: web

Copied into `.context/project.md` by `project-setup`. Each is a **guess**. Commands depend on the framework and the package manager: `project-setup` reads them from `package.json`, or asks.

| Key | Value |
|---|---|
| `source_globs` | `src/**` |
| `feature_code` | `src/features/<name>/` |
| `feature_tests` | `src/features/<name>/` (test files beside the source) |
| `unit_readmes` | `repo root, each {feature_code}, src/shared` |
| `version_file` | `package.json` |
| `local_only_files` | `.env, .env.local` |
| `review_focus` | `an effect with a missing or wrong dependency, so it reads stale values; a request with no cancellation or stale-response guard, so an older response overwrites a newer one; a subscription, listener or timer with no cleanup; a missing loading, empty or error state; state copied from props or other state and kept in sync by hand; a list rendered with an index or an unstable key; a response field used without a null check, or a response shape assumed without validation; user input rendered as HTML; a secret or token in client code, storage or the URL; a component that calls the backend directly instead of through api/; a form that can be submitted twice; window, document or storage read during server rendering; a control with no label or no keyboard path` |
