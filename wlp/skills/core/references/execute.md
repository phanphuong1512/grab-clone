# Execute (/wlp:execute)

**Goal:** The Ultimate Auto-Loop with per-task isolation (Sync -> Resolve -> Parallel Worktrees -> Merge -> Verify -> Close)

## 🚨 THE AUTOMATED LOOP
Drive the execution without interrupting the user. Each task runs in its OWN isolated worktree to prevent race conditions.

## Architecture
```
Epic branch: epic/<name>
  ├── Task 001 worktree (isolated) → commit → merge
  ├── Task 002 worktree (isolated, waits for 001) → commit → merge
  └── Task 003 worktree (isolated) → commit → merge
        └── Integration verify → PR
```

## Instructions

### Step 1: Setup
1. **Sync:** Run `wlp sync` to push the Epic and Tasks to GitHub Issues.
2. **Check commits:** Ensure the repository has at least one commit (`git rev-parse --verify HEAD`). If empty: `git commit --allow-empty -m "Initial commit"`.
3. **Create epic branch:** `git branch epic/<name>` (from current HEAD).

### Step 2: Resolve & Execute Loop
4. **Resolve:** Run `wlp resolve-deps <name>` to find tasks ready to execute.
5. **For each ready task, create an isolated worktree:**
   ```
   git worktree add ../.wlp-worktrees/<name>-<N> -b epic/<name>/<N> epic/<name>
   ```
6. **Launch parallel subagents** (one per task worktree). Each subagent:
   - Works ONLY in its own worktree: `../.wlp-worktrees/<name>-<N>/`
   - Reads `wlp/memory/learned.md` before starting.
   - Reads `wlp/epics/<name>/design.md` for architecture constraints.
   - Reads its task file `wlp/epics/<name>/<N>.md`.
   - Modifies ONLY files listed in `modifies` field.
   - Runs `wlp verify` in its worktree.
   - Commits changes: `git add . && git commit`
   - Appends ONE lesson to `wlp/memory/learned.md`.
   - Marks task as `status: closed`.
7. **Wait for all subagents in this batch to finish.**

### Step 3: Dependency Cascade
8. **Re-resolve:** Run `wlp resolve-deps <name>` again — tasks that were blocked may now be unblocked.
9. **Repeat Step 2** for newly unblocked tasks. If a task depends on a completed task, merge the dependency's branch first:
   ```
   cd ../.wlp-worktrees/<name>-<N>
   git merge epic/<name>/<dep-N> --no-edit
   ```
10. **Repeat until all tasks are closed.**

### Step 4: Integration
11. **Merge all task branches into epic branch:**
    ```
    git checkout epic/<name>
    git merge epic/<name>/001 --no-edit
    git merge epic/<name>/002 --no-edit
    git merge epic/<name>/003 --no-edit
    ```
12. **Verify:** Run `wlp verify` on the merged epic branch. If verification fails, fix and re-verify.
13. **Cleanup worktrees:**
    ```
    git worktree remove ../.wlp-worktrees/<name>-001
    git worktree remove ../.wlp-worktrees/<name>-002
    ...
    ```

### Step 5: Close
14. **Close:** Run `wlp close <name>` to push the epic branch, create a GitHub PR, and archive locally.

## Error Handling
- If a subagent fails, mark its task as `status: open` and continue with other tasks.
- If `wlp verify` fails after merge, troubleshoot the integration issues.
- If merge conflicts occur, resolve them manually and re-verify.
