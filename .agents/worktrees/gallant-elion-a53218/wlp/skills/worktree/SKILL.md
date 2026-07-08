---
name: wlp-worktree
description: Parallel execution skill using per-task git worktrees
version: 2.0.0
---

# WORKAHOLOOP (WLP) — Worktree Skill

## When to Activate
Activate this skill when the user wants to execute a change in an isolated environment, run multiple changes in parallel, or specifically mentions "worktree".

## Per-Task Isolation Architecture
Each task gets its own worktree to prevent race conditions:
```
../.wlp-worktrees/<epic>-001/   ← task 001 isolated worktree
../.wlp-worktrees/<epic>-002/   ← task 002 isolated worktree
../.wlp-worktrees/<epic>-003/   ← task 003 isolated worktree
```

## Instructions
1. Create an epic branch: `git branch epic/<slug>`
2. For each task, create a per-task worktree:
   `git worktree add ../.wlp-worktrees/<slug>-<N> -b epic/<slug>/<N> epic/<slug>`
3. Each subagent works in its own worktree, commits changes, then reports done.
4. After all tasks complete, merge task branches into the epic branch:
   `git checkout epic/<slug> && git merge epic/<slug>/<N> --no-edit`
5. Run `wlp verify` on the merged epic branch.
6. When closing (`wlp close <slug>`), cleanup worktrees:
   - `git worktree remove ../.wlp-worktrees/<slug>-<N>` for each task.
   - `git branch -d epic/<slug>/<N>` for each task branch (after merge).
