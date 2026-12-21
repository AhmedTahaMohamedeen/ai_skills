# Product version README (template)

Copy to `docs/updates/<version>/README.md`. The whole product collector is this one file: one row per packet. Do not paste briefs or reports into it. Drop this header block in the filled file; keep everything below the `# <version>` heading, with one real row in place of the sample row.

A row changes over time, in place:

- briefed: Result `open`, Files `[brief](…/technical-brief.md)`
- reported: Result is the report's Result line, Files `[report](…/report.md)` (replaces the brief link)
- fix: Result `fix: <one line>`, Files `[fix](…/fix.md)`

# <version>

- **Opened:** (the day the first brief of this version was written)
- **Closed:** open (or the date the version was closed)
- **Goal:** (one sentence for the whole version; `release-brief` rewrites it when another feature joins)

## Packets

One version lists many features. `release-brief` adds a packet's row, `release-reports` fills its Result, `release-fix` adds a fix row. No other skill writes here.

| Packet | Goal | Result | Files |
|---|---|---|---|
| `<name>` `<packet>` | (one sentence) | open | [brief](../../features/<name>/updates/<packet>/technical-brief.md) |

A row that says "open" does not track how far the packet got. The stage of a packet is the files in its folder; see [Release updates](../README.md).

## Links

- [Product changelog](../CHANGELOG.md)
