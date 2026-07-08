---
name: wlp
description: The Loop Engineer - Intent Routing and Automated Workflow (Propose -> Spec -> Execute)
version: 3.0.0
---

# WORKAHOLOOP (WLP) — The Loop Engineer

## Intent Routing

| User Intent | Phase | Reference |
|---|---|---|
| "I want to build...", "Let's brainstorm...", "Propose a feature" | **Propose** | → references/propose.md |
| "Write PRD", "Break down tasks", "Generate spec" | **Spec** | → references/spec.md |
| "Start coding", "Do it", "Execute", "Run the loop" | **Execute** | → references/execute.md |
| "Verify the codebase", "Run tests", "Validate changes", "Check for bugs" | **Verify** | → references/verify.md |
| "Auto-pilot", "Chain commands", "Run end-to-end", "Do all steps autonomously" | **Auto** | → references/auto.md |
| "Sync codebase", "I manually edited code", "Check what is missing" | **Converge** | → references/converge.md |

## Context Loading
Always load:
1. `wlp/constitution.md`
2. `wlp/config.json`
3. `wlp/memory/learned.md` (IMPORTANT: This contains past lessons to avoid repeating mistakes)
4. `wlp/epics/<current-epic>/design.md` (if executing)
