---
name: incident-root-cause
description: Diagnose a failed service, job, or process; identify the cause and propose durable prevention. Use after an incident or recurring failure. Do not use for metric staleness without failure (use data-pipeline-analysis) or preventive readiness sweeps (use top-down-investigation).
---

# Incident Diagnosis and Root Cause

Start with evidence and containment. Avoid speculative fixes and preserve relevant logs/state. Follow the project incident process when present.

## Workflow

1. Establish symptoms, start time, affected users/data, recent changes, and whether the issue is active. Separate impact reduction from root-cause investigation.
2. Inspect the execution chain and correlate logs, metrics, traces, state, and configuration by timestamp/run ID. Check dependency availability, retries, timeouts, resource limits, and input changes.
3. Build competing hypotheses and test the smallest safe observation that distinguishes them. Mark unknowns and confidence.
4. Identify the causal mechanism and contributing control gap; avoid stopping at a surface symptom. Recommend a fix proportional to impact and a rollback/containment path.
5. Define a durable prevention: test, alert, validation, automation, runbook, or ownership change. Verify the fix in a safe environment before rollout.

## Output

Provide impact, timeline, evidence, root cause (or remaining hypotheses), mitigation, corrective action, verification, and follow-up owner. Do not modify a live system unless the user requested and authorized that action.

## Handoff

Return a compact handoff to the orchestrator when another capability is needed: goal/target, verified evidence, work/checks completed, exact next owner/action, and blockers. Do not repeat completed work. Return a bounded, evidence-backed fix to the owning capability (Python, SQL, database, security, or release); keep incident ownership with one lead.

## Learning

For non-routine work, search this skill's `references/lessons.md` only for a relevant edge case. Add one concise, verified lesson only when it would change future decisions; keep project-specific facts in the project adapter. Do not record secrets, personal data, transient state, or guesses. Promote repeated lessons into this skill and prune stale or duplicate notes.

