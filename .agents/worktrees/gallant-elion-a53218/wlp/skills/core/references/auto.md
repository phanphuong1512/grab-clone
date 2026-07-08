# Auto-Pilot (/wlp:auto)

**Goal:** Run the full WLP lifecycle sequentially from Propose to Close, maintaining human validation checkpoints for specifications.

## 🚨 THE AUTOPILOT LIFECYCLE
You are driving the entire lifecycle. You must navigate from Propose -> Spec -> Execute -> Verify -> Close automatically, but you MUST respect the critical validation checkpoints with the user.

## Instructions

### Phase 1: Propose (Brainstorm & PRD)
1. **Internal Analysis:** Internally brainstorm (in your thought block) under 4 viewpoints (PM/BA, Dev, Architect, Security) to identify gaps, DB choices, tech stack, and edge cases. Do NOT roleplay or output any debate in the chat.
2. **Clarification:** Present a targeted list of questions to the user in the chat (e.g., tech stack, database choices, core business logic flows). Always confirm anything unclear. Validate the requirements completely.
3. **Draft PRD:** Write a draft PRD containing the validated requirements to `wlp/prds/<name>.md` (set `status: drafted`).
4. **USER CHECKPOINT (Validation):** Present the draft PRD to the user and ask: *"Please review this PRD. Type 'approve' to start technical design and execution, or provide feedback."*
5. **WAIT** for the user's validation/approval. Once approved, update status to `approved` and proceed to Phase 2 (Spec).

### Phase 2: Spec (Design & Tasks)
1. **Design:** Generate `wlp/epics/<name>/design.md` based on the approved PRD (for Moderate/Enterprise changes).
2. **Tasks:** Create `wlp/epics/<name>/epic.md` and tasks (`001.md`, etc.) with clear test plans.
3. **Validate:** Run `wlp check-overlap <name>` to verify no file conflicts between tasks.
4. **USER CHECKPOINT (Optional):** Inform the user of the task breakdown and design. Proceed to Phase 3.

### Phase 3: Execute (Coding & Verification)
1. **Sync:** Run `wlp sync` to push the epic/tasks to GitHub.
2. **Epic branch:** Create `git branch epic/<name>`.
3. **Resolve:** Run `wlp resolve-deps <name>` to find tasks ready to execute.
4. **Per-task worktrees:** For each ready task, create `git worktree add ../.wlp-worktrees/<name>-<N> -b epic/<name>/<N> epic/<name>`.
5. **Subagents:** Launch parallel subagents (one per worktree). Each: code → `wlp verify` → commit → mark closed.
6. **Cascade:** Re-run `wlp resolve-deps <name>` after each batch. Merge dependency branches before starting dependent tasks.
7. **Integration:** Merge all task branches into `epic/<name>`. Run `wlp verify` on merged result.

### Phase 4: Verify (Integration Testing)
1. **Verify:** Run `wlp verify` on the merged epic branch to ensure lint, typecheck, test, and build all pass.
2. **Troubleshoot:** If verification fails, fix the integration issues and re-verify.

### Phase 5: Close (PR & Archive)
1. **Cleanup:** Remove per-task worktrees: `git worktree remove ../.wlp-worktrees/<name>-<N>`.
2. **Close:** Run `wlp close <name>` to push the epic branch, create the GitHub PR, and archive locally.
3. **Report:** Report the completion summary to the user with the PR link.
