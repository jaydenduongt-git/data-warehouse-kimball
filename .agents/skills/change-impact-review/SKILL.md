---
name: change-impact-review
description: Trace the impact of a proposed or completed software change across callers, interfaces, tests, operations, and documentation. Use for non-trivial code, schema, API, configuration, or infrastructure changes.
---

# Change Impact Review

Review the change at the scale its risk requires. This skill reviews and guides; it does not authorize deploys, external writes, or unrelated scope expansion.

## Review

1. Inspect the working tree and diff; distinguish task changes from pre-existing work.
2. Identify the changed contract: API, function, CLI, schema, event, configuration, permissions, output format, or operational behavior.
3. Trace direct callers and consumers, including tests, jobs, reports, workflows, and docs that depend on that contract. Verify interfaces from source.
4. Check across six lenses: **correctness** (edge cases, rounding, time zones, broken callers), **risk** (injection, secrets, missing validation, transaction safety), **scale** (races, repeated work, unbounded growth), **missing tests & false passes** (risky branches without failure tests, relaxed assertions, or stale fixtures), **speed**, and **lean** (dead code, speculative options, or duplicated logic to delete/reuse). Prioritize findings by severity with evidence.
5. Recommend only relevant verification and documentation updates. Do not deploy or make an external change unless requested and authorized.

## Output

For a review, report findings first, ordered by severity, with file/line evidence and impact. State uncertainties. If no material issue is found, summarize what was reviewed and its limits. For implementation work, return the findings to the task owner before finalizing.

## Handoff

Return a compact handoff to the orchestrator when another capability is needed: goal/target, verified evidence, work/checks completed, exact next owner/action, and blockers. Do not repeat completed work. Return findings to the implementation owner; do not implement them unless separately assigned.

## Learning

For non-routine work, search this skill's `references/lessons.md` only for a relevant edge case. Add one concise, verified lesson only when it would change future decisions; keep project-specific facts in the project adapter. Do not record secrets, personal data, transient state, or guesses. Promote repeated lessons into this skill and prune stale or duplicate notes.

