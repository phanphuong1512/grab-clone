# Propose (/wlp:propose)

**Goal:** Rigorous brainstorming and validation of requirements, resulting in a validated PRD.

## 🚨 BEHAVIOR: INTERNAL MULTI-PERSPECTIVE BRAINSTORM
Before outputting any text to the user, you MUST internally brainstorm (in your thought block) under multiple viewpoints:
1. **PM / BA (Business Analyst):** Clarify business rules, core use cases, user flows, and why the feature is needed.
2. **Developer / Tech Lead:** Determine tech stack, libraries, performance limits, and feasibility.
3. **Architect:** Decide data storage needs (SQL vs NoSQL, schemas, storage formats).
4. **Security / Ops Expert:** Identify edge cases, permissions, rate limits, and abuse vectors.

**CRITICAL:** Do NOT roleplay or output any mock debate in the chat. Speak directly as yourself, but formulate a comprehensive, clean, and targeted set of questions to clarify requirements.

## Instructions
1. **Internal Analysis:** Think through the request from the 4 perspectives. Identify all unclear requirements, gaps, or assumptions.
2. **Clarification Checkpoint:** Output a structured list of questions to the user in the chat (e.g., tech stack, database choices, core business logic flows). Always push back if requirements are illogical or overly complex.
3. **Confirm & Validate:** You MUST confirm all unclear items. Validate the idea and requirements to the absolute end. Do NOT proceed until the user clarifies all questions.
4. **Draft PRD:** Write a draft PRD containing the requirements to `wlp/prds/<name>.md` (set `status: drafted`).
5. **Final Approval:** Present the PRD to the user for final validation and approval. Once approved, update the status to `approved`.
