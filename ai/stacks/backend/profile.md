# Profile values: backend

Copied into `.context/project.md` by `project-setup`. Each is a **guess**. Commands depend on the language and framework: `project-setup` reads them from the build files, or asks.

| Key | Value |
|---|---|
| `source_globs` | `src/**` |
| `feature_code` | `src/modules/<name>/` |
| `unit_readmes` | `repo root, each {feature_code}, src/shared` |
| `local_only_files` | `.env` |
| `review_focus` | `an endpoint with no authentication, or with no check that the caller owns the record; input used before it is validated at the edge; a query built by joining strings; several writes that belong together but run outside one transaction; a query inside a loop (N+1), or a list endpoint with no limit or pagination; a create or pay endpoint that runs twice when the client retries (no idempotency key or conditional update); a read-then-write with no lock or version check, so two requests overwrite each other; an error that is swallowed, or returned to the client with internal detail; a secret, a token or personal data in a log or a response; a schema change with no migration, or an edit to a migration that already ran; a call to an outside service with no timeout or no failure handling; a status code chosen inside a service instead of the error handler` |
