---
name: task-orchestration
description: Coordinate a task that spans capabilities or when the user asks for planning or delegation. Use one clear owner, bounded supporting work, and compact handoffs.
---

# Task Orchestration

Use this skill only when the request spans capabilities, has meaningful dependencies, or the user asks for coordination. For straightforward single-domain work, select the most specific skill directly.

## Route the Work

1. State the requested outcome, constraints, and environment. Read the active project's entrypoint and only the local rules relevant to this task.
2. Choose **one primary skill** responsible for the user's outcome. Add a supporting skill only for a distinct capability the primary skill cannot cover:
   - Repo orientation → `project-discovery`; clarify fuzzy goals → `define-goal`.
   - End-to-end audit → `top-down-investigation`; architecture/tradeoffs → `system-architecture`.
   - Dimensional modeling / star schema → `kimball-data-modeling`; dbt models/macros/tests → `dbt-engineering`.
   - Data contracts / RACI / reporting eligibility → `data-governance-and-contracts`.
   - End-to-end delivery / value / ROI tracking → `delivery-and-value-tracking`.
   - Python → `python-engineering`; SQL → `sql-engineering`; DDL/migration → `safe-database-change`.
   - Pipeline discrepancy → `data-pipeline-analysis`; runtime failure → `incident-root-cause`; toil/bottleneck → `process-improvement`.
   - Backfill → `data-sync-backfill`; ETL/report build → `data-workflow-builder`.
   - Release → `deploy-and-release`; diff impact → `change-impact-review`; security/DR → `security-and-recovery`; push check → `git-push-gate`.
   - Business decision → `data-driven-decisions` + local domain skill.
3. Keep one primary owner for integration and final verification; supporting skills return bounded outputs without repeating completed steps.
4. **Live-proof gate:** Verify against acceptance criteria with **observed post-edit proof** (tests, lint, CI, query, or deploy status). Never report 100% done if any check was skipped or blocked.

## Handoff Packet & Collaboration

Transfer concise packets (<= 5 bullets): **Goal & boundary**, **Verified context**, **Done**, **Next owner/action**, **Blockers**.
When delegating to subagents for independent bounded work, assign distinct outputs, never assign two owners to the same artifact, and avoid delegation for small or tightly coupled edits.

## Speed & Continuous Learning

- Load one primary skill and only needed references; reuse collected evidence instead of rerunning commands.
- Before non-routine work, check the skill's `references/lessons.md`; add a bullet (`context -> guardrail`) only for durable, non-secret findings, and promote repeated rules into `SKILL.md` (`<= 60` lines).
