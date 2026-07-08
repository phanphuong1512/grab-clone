# CLAUDE.md — Workaholoop (WLP)

## Project Workflow
This project uses WLP (Workaholoop) for spec-driven development.
Always read `wlp/constitution.md` before writing code.

## Available Skills
- `/wlp:propose` — Brainstorm & PRD creation
- `/wlp:spec` — Technical design & anti-conflict task splitting
- `/wlp:execute` — Auto-loop: sync, worktree, subagents, verify, close
- `/wlp:verify` — Run validation suite (lint, typecheck, test, build)
- `/wlp:converge` — Brownfield sync (reconcile codebase with epic)
- `/wlp:auto` — Full lifecycle from Propose to Close

## Available Agents
- `wlp-executor` — Runs a single task in an isolated worktree
- `wlp-architect` — Designs solutions and splits work into anti-conflict tasks

## Deterministic Commands
- `wlp verify [slug]` — Run lint, typecheck, test, build
- `wlp check-overlap <slug>` — Detect file conflicts between tasks
- `wlp resolve-deps <slug>` — Show tasks ready to execute
- `wlp validate-tasks <slug>` — Validate task frontmatter
- `wlp sync` — Sync epics with GitHub Issues
- `wlp close <slug>` — Archive epic and create PR

## Rules
- NEVER write code unless it is defined in a specification (`wlp/prds/` or `wlp/epics/`).
- ALWAYS run `wlp verify` after code changes.
- ALWAYS read `wlp/memory/learned.md` before starting a task.
- Respect task `depends_on` and `parallel` metadata.
