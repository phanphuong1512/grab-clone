# Spec (/wlp:spec)

**Goal:** Translate the PRD into a Technical Design and Epic with Adaptive Depth and Anti-Conflict Task splitting.

## 🚨 BEHAVIOR: ADAPTIVE DEPTH & ANTI-CONFLICT LOGIC
1. **Adaptive Depth Analysis:** Assess the complexity of the feature.
   - **Trivial** (e.g., typos, CSS tweaks, simple UI copy): Skip `design.md`. Generate a single task `001.md` with `parallel: false`.
   - **Moderate/Enterprise**: MUST generate `design.md` (Architecture, Schema, API contracts) first.
2. **Anti-Conflict Splitting:** When creating multiple tasks (`001.md`, `002.md`), analyze file overlap.
   - If Task A and Task B touch the same file or share logic, set `parallel: false` and use `depends_on`.
   - Only set `parallel: true` for strictly orthogonal tasks.

## Instructions
1. Read the PRD (`wlp/prds/<name>.md`).
2. Generate `design.md` (if Moderate/Enterprise).
3. Create `wlp/epics/<name>/epic.md` (Epic tracking file).
4. Create Task files (`wlp/epics/<name>/001.md`, etc.) with strict anti-conflict metadata. **CRITICAL:** For each task, you MUST define clear **Test Plan / Verification Criteria** (e.g., which tests to run, what test file to create or update, what cases to cover).
5. **Verify no file conflicts:** Run `wlp check-overlap <name>` to detect overlapping file scopes. Fix any conflicts before proceeding.
