# Converge (/wlp:converge)

**Goal:** Re-assess the codebase against the active Spec/Epic and append or close tasks (Brownfield sync).

## 🚨 BEHAVIOR: STATE RECONCILIATION
Users often write code manually outside the agent loop. This command prevents the Codebase and the Epic from diverging.

## Instructions
1. Read the active `wlp/epics/<name>/epic.md`, `design.md`, and all Tasks.
2. Analyze the actual source code to see what has been implemented.
3. If a task was manually implemented by the user, update the task markdown file to `status: closed` and check the box in `epic.md`.
4. If the codebase is missing something that the design requires but there is no task for it, CREATE a new task (e.g., `005.md`) and append it to the `epic.md`.
5. Report the reconciliation summary to the user.
