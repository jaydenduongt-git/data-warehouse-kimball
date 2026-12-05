---
name: observability-and-sre
description: Design structured runId telemetry, freshness/anomaly SLAs, alert routing, timeout/capacity guardrails, and FinOps cost controls for batch and cloud jobs. Use for monitoring, SLAs, or cloud cost/reliability engineering.
---

# Observability & SRE

Use this skill to make pipelines and services observable, cost-predictable, and fast to triage before incidents happen.

## Workflow

1. **Instrument end-to-end correlation:** Propagate a unique `runId` across orchestrators, ELT jobs, dbt runs, and audit tables with structured JSON/key-value logs.
2. **Define actionable SLAs & anomaly gates:**
   - Set explicit freshness (`warn_after` / `error_after`), row-volume anomaly, and quarantine-rate thresholds.
   - Route alerts with severity, blast radius, and exact recovery owner; eliminate noisy false-positive alerts.
3. **Enforce resource & FinOps guardrails:**
   - Set explicit `lock_timeout`, `statement_timeout`, bounded batch sizes, rate-limit caps, and auto-stop/cleanup policies for non-prod cloud resources.
4. **Verify with live proof:** Inspect observed telemetry, alert payloads, or dry-run health checks after the final edit and cite exact output.

## Hard Boundaries

- Never log secrets, tokens, or raw PII in telemetry or alert messages.
- Never leave non-prod cloud databases or compute instances running unguarded without auto-stop/budget controls.
