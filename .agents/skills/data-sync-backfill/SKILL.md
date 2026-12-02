---
name: data-sync-backfill
description: Plan or execute a historical data backfill or cross-environment transfer with resumability and reconciliation. Use when data must be copied or replayed safely.
---

# Data Sync and Backfill

Discover the project transfer scripts, source/target roles, checkpoint model, retention rules, and safety locks before acting. A data copy can overwrite or expose data; clarify the direction and range from the request.

## Plan

- State source, destination, dataset, date/key range, expected volume, overwrite/merge semantics, and excluded tables.
- Inspect dry-run or plan output and determine checkpoint/resume and retry behavior. Preserve existing data unless overwrite is explicitly intended.
- Confirm privacy/access constraints and verify credentials are not exposed.

## Execute and Verify

Run only the authorized operation against the verified target. Monitor progress and preserve checkpoints. On failure, stop at the tool's safe boundary; resume only when the script's documented idempotency semantics support it.

Reconcile counts and key totals by relevant partition, check duplicates/missing ranges, run downstream quality checks, and verify source/destination state. Do not report success based only on process exit if data checks are available.

## Completion

Report exact direction, scope, run evidence, reconciliation results, omissions, and whether the destination changed.

## Handoff

Return a compact handoff to the orchestrator when another capability is needed: goal/target, verified evidence, work/checks completed, exact next owner/action, and blockers. Do not repeat completed work. After a transfer, hand off reconciliation to `data-pipeline-analysis`; for a failed transfer, use `incident-root-cause`.

## Learning

For non-routine work, search this skill's `references/lessons.md` only for a relevant edge case. Add one concise, verified lesson only when it would change future decisions; keep project-specific facts in the project adapter. Do not record secrets, personal data, transient state, or guesses. Promote repeated lessons into this skill and prune stale or duplicate notes.

