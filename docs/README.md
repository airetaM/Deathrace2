# Portfolio Content Guidelines

How to write and maintain project READMEs, metadata, and skill tags in this portfolio site.

## Project README Structure

1. **Calls to action** first — `<github>`, `<website>`, or download buttons.
2. **Highlight box** with `<highlight title="…" shadow>` — one or two sentences of personal/project context, with key `<skill>` tags inline.
3. **Plain-language summary** of what the project does.
4. **Tech stack** — prefer grouped sections over long prose for technically rich projects.
5. **Screenshots/videos** — place near the relevant explanation; use relative paths (`./screenshot.jpg`).

Keep READMEs portfolio-oriented, not exhaustive product manuals. Deep architecture docs belong in dedicated doc folders.

## projects.json

- `description` — short and card-friendly; describe the real project.
- `skills` — around 12–18 tags covering the major layers: language, framework, persistence, messaging, platform, observability. Don't dump every transitive dependency.

## skills.json

- Every skill used in a project must exist verbatim in `skills.json`.
- Prefer existing canonical labels; don't create near-duplicates (use `EF Core`, not `Entity Framework Core`).
- Group language/framework skills under the matching language or frontend group; cloud/container/messaging/observability under DevOps.

## Synchronization

When revising a project, update all three surfaces together:

1. Project README (`src/data/projects/<Name>/README.md`)
2. `src/data/projects.json` entry
3. `src/data/skills.json` (if new skills were introduced)

Badge styling and filter ordering depend on exact string matches — validate after edits.
