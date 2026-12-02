---
name: data-workflow-builder
description: Create or modify a data pipeline job, scheduled workflow, or analytical report using the active project conventions. Use for requested ETL or reporting changes.
---

# Data Workflow Builder

Use this skill for a requested ETL/data job or report. First discover project patterns and relevant contracts; do not impose a framework, schema style, vendor, or report format from another project.

## Workflow

1. Define the input, output, owner, schedule, data meaning, expected volume, failure behavior, and acceptance criteria. Identify existing similar components and reuse them where appropriate.
2. Trace the data contract and dependencies. Confirm schemas, keys, nullability, idempotency, incremental behavior, retries, and permissions from source.
3. Implement the smallest complete change. Keep transformations deterministic where possible, errors observable, sensitive data protected, and reruns safe.
4. For reports, preserve metric definitions and provenance; make outputs readable and preview them in the target format.
5. Add or update relevant tests and operator documentation. Validate the changed behavior using project-supported checks.

## Boundaries

Do not silently change business definitions, publish/send a report, run a backfill, mutate a live dataset, or deploy. Treat these as separate actions requiring user scope and applicable authorization.

## Completion

Summarize changed interfaces, verification evidence, deployment/backfill status, and known limitations.

## Handoff

Return a compact handoff to the orchestrator when another capability is needed: goal/target, verified evidence, work/checks completed, exact next owner/action, and blockers. Do not repeat completed work. Hand off Python implementation to `python-engineering`, SQL work to `sql-engineering`, schema migrations to `safe-database-change`, and release/doc work only when in scope.

## Learning

For non-routine work, search this skill's `references/lessons.md` only for a relevant edge case. Add one concise, verified lesson only when it would change future decisions; keep project-specific facts in the project adapter. Do not record secrets, personal data, transient state, or guesses. Promote repeated lessons into this skill and prune stale or duplicate notes.

