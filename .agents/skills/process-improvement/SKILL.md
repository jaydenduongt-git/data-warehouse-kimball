---
name: process-improvement
description: Apply Lean Six Sigma (DMAIC, waste elimination, bottleneck analysis, Poka-Yoke) to reduce recurring toil, cycle time, cost, and defect/rework rates. Do not use for active incident triage (use incident-root-cause), single-metric staleness (use data-pipeline-analysis), or new system design (use system-architecture).
---

# Process Improvement (Lean Six Sigma)

Eliminate waste, variation, and manual toil systematically using measured baselines before changing code or workflows.

## DMAIC Workflow

1. **Define:** State the process, customer/downstream impact, pain point (toil, latency, cost, defects), and measurable target.
2. **Measure:** Capture the current baseline from real logs, timings, counts, or run histories (cycle time, wait time, rework/error rate, API/compute volume). Never guess baselines.
3. **Analyze:** Map the end-to-end value stream to locate the primary bottleneck (Theory of Constraints) and root sources of waste or variation. Load `references/lean-six-sigma.md` only when selecting specific Lean/Six Sigma tools.
4. **Improve:** Remove unnecessary steps first (simplification > automation), then apply **Poka-Yoke** (mistake-proofing by construction—guards, defaults, idempotency, schema checks) and batching/parallelism where measured.
5. **Control:** Lock in gains with automated checks, alerts, runbook/skill updates, and before-vs-after verification metrics.

## Output

Return **Baseline vs. Target** (observed metrics only), **Bottleneck & Waste Found**, **Prioritized Improvements (with Poka-Yoke controls)**, and **Verification / Control Plan** (with observed before/after proof for any applied change, flagging unverified gaps). Hand implementation to `system-architecture`, `python-engineering`, `sql-engineering`, `data-workflow-builder`, or `safe-database-change`.

## Learning

For non-routine work, search `references/lessons.md` only for a relevant edge case. Add one concise, verified lesson only when it would change future decisions; keep project-specific facts in the project adapter.
