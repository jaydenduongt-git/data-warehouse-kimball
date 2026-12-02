---
name: task-orchestration
description: Coordinate a task that spans capabilities or when the user asks for planning or delegation. Use one clear owner, bounded supporting work, and compact handoffs.
---

# Task Orchestration

Use this skill only when the request spans capabilities, has meaningful dependencies, or the user asks for coordination. For a straightforward task, select the most specific skill and proceed without loading this router.

## Route the Work

1. State the requested outcome, constraints, and environment. Read the active project's entrypoint and only the local rules relevant to this task.
2. Choose **one primary skill** responsible for the user's outcome. Add a supporting skill only for a distinct capability the primary skill cannot cover. Typical routes:
   - Understand an unfamiliar repo → `project-discovery`; clarify fuzzy objectives → `define-goal`.
   - Thorough end-to-end investigation or readiness audit → `top-down-investigation`.
   - Python implementation → `python-engineering`.
   - SQL query work → `sql-engineering`; schema/data migration → `safe-database-change`.
   - Pipeline/data discrepancy → `data-pipeline-analysis`; failed runtime/service → `incident-root-cause`.
   - Recurring toil, waste, or cycle-time bottleneck → `process-improvement`.
   - Backfill/transfer → `data-sync-backfill`; then `data-pipeline-analysis` for reconciliation.
   - ETL/report build → `data-workflow-builder`; add Python, SQL, migration, or documentation skills only as needed.
   - Release → `deploy-and-release`; use `change-impact-review` for material changes and `incident-root-cause` if verification fails.
   - Security/recovery → `security-and-recovery`; use `incident-root-cause` for an active incident.
   - Business recommendation → `data-driven-decisions`, with the local domain skill for formulas or policy.
3. Define ownership and order. The primary skill owns the final answer and verifies the combined result. Supporting skills return findings or a bounded work product; they do not repeat completed steps.
4. **Live-proof gate:** Verify the outcome against the user's acceptance criteria with **observed live proof after the final edit** (tests, lint, CI, query, or deploy status). Never report 100% completion or accuracy if any check was skipped, blocked, or unrun; distinguish completed work from recommendations or blocked actions.

## Handoff Packet

Use this compact packet when transferring between skills or agents; include only relevant fields:

- **Goal and boundary:** requested result, scope, target/environment.
- **Verified context:** key facts with file paths, command output, or source links.
- **Done:** decisions, edits, and checks already completed.
- **Next owner/action:** one named capability and a concrete next step.
- **Blockers:** uncertainty, risk, or authorization still required.

Keep handoffs concise (normally five bullets or fewer). Do not pass the full conversation, ask the next skill to rediscover confirmed facts, or assign two owners to the same work. If context is uncertain, label it rather than promoting it to fact.

## Agent Collaboration

Skill handoffs can be sequential within one agent. When the user asks for collaboration/delegation and subagents are available, use them for independent bounded work; otherwise use sequential skill handoffs. Follow any higher-priority limits. When authorized, parallelize independent bounded tasks, give each one a distinct output, and keep one primary owner for integration and verification. Avoid delegation for small, tightly coupled, or context-heavy tasks.

## Speed and Token Budget

- Load one primary skill and only the supporting references needed for the current decision.
- Search for relevant files and known lessons; do not read every skill or project document by default.
- Prefer one focused diagnostic or verification step that answers the question over broad repeated scans.
- For performance or context bottlenecks, pin an independent correctness check first and eliminate the earliest unnecessary work.
- Reuse evidence already collected; cite it in the handoff instead of rerunning commands.
- Ask only for missing information that blocks a safe or correct next step. Continue independent work where possible.

## Continuous Learning

A skill should improve from verified, reusable findings, not accumulate a diary after every task.

- Before a non-routine task, search that skill's `references/lessons.md` for a relevant edge case; do not load unrelated lesson files.
- Add a note only when a verified discovery, user correction, or repeated failure would change a future decision. Keep it to one concise bullet: context → lesson/guardrail.
- Put project-specific facts in that project's adapter or lessons, not in a universal skill. Put broadly transferable behavior in the relevant universal skill's lessons.
- Never store secrets, personal data, transient environment state, or unverified assumptions.
- Promote a repeated, durable rule into `SKILL.md`; remove duplicate, stale, or overly narrow notes. Keep each lessons file short (target: 20 useful entries or fewer).
