# Conventions

## PRD (`wlp/prds/<name>.md`)
```yaml
---
name: <feature>
status: drafted | approved
created: <datetime>
---
```

## Epic (`wlp/epics/<name>/epic.md`)
```yaml
---
name: <feature>
status: backlog | in-progress | completed
github: url
---
```

## Task (`wlp/epics/<name>/<N>.md`)
```yaml
---
name: <task>
status: open | in-progress | closed
depends_on: []
parallel: true | false
modifies:
  - src/path/to/file1.ts
  - src/path/to/file2.ts
---
```

## Verification Commands
- `wlp check-overlap <slug>` — Detect file conflicts between tasks.
- `wlp resolve-deps <slug>` — Show tasks ready to execute and blocked tasks.
- `wlp validate-tasks <slug>` — Validate task frontmatter schema.
- `wlp verify [slug]` — Run lint, typecheck, test, build.
