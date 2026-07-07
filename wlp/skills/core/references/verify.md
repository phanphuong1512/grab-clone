# Verify (/wlp:verify)

**Goal:** Run the full validation suite (lint, typecheck, test, build) to verify correctness and prevent errors.

## Instructions
1. Run `wlp verify` in the current directory, or `wlp verify <epic-slug>` to run checks on a specific epic worktree.
2. Observe output. If any step (lint, typecheck, test, build) fails:
   - Identify the cause of the failure from the log.
   - Fix the code or configuration.
   - Re-run `wlp verify` until everything passes cleanly.
