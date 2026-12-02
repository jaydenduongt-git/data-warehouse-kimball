---
name: system-architecture
description: Design system, data, and service architecture, evaluate structural tradeoffs, or author ADRs. Use for new systems, major refactors, or scaling/boundary decisions. Do not use for repo onboarding (project-discovery), diff reviews (change-impact-review), or direct coding/migrations.
---

# System Architecture

Design pragmatic, resilient, cost-aware architectures grounded in the project's actual constraints. Prefer the simplest structure that meets SLAs over speculative complexity.

## Workflow

1. **Discover reality:** Inspect existing entrypoints, data volumes, schemas, deployment topology, cost/ops limits, and pain points before proposing changes. Never invent missing metrics or SLAs.
2. **Frame drivers:** State the core quality attributes—consistency, latency, throughput, idempotency, failure recovery (RPO/RTO), security/PII boundaries, and FinOps cost.
3. **Compare 2–3 options:** Evaluate a minimal evolution alongside 1–2 structural alternatives across complexity, operational burden, failure modes, cost, and reversibility. Load `references/patterns.md` only when selecting or adapting modern architectural patterns.
4. **Propose creative, high-leverage design:** Recommend one option with clear component boundaries, data/control flow, explicit contracts, idempotency/backpressure strategy, and migration path (prefer expand/migrate/contract). Highlight practical opportunities tailored to the project (e.g., incremental watermarks, bronze-to-gold replayability, scale-to-zero triggers, or contract decoupling).

## Output (ADR Format)

Return: **Context & Drivers** (grounded in observed schemas/metrics) · **Options & Tradeoffs** · **Recommended Architecture** (boundaries, flow, invariants) · **Failure Modes & Rollback** · **Next Implementation Handoffs**. Flag any unverified assumptions; do not edit code or apply infrastructure changes unless separately requested.

## Handoff

Hand implementation to `safe-database-change` (DDL/migrations), `data-workflow-builder` (ETL/reports), `python-engineering`, or `sql-engineering`; hand change verification to `change-impact-review`.

## Learning

For non-routine work, search `references/lessons.md` only for a relevant edge case. Add one concise, verified architectural lesson only when it would change future decisions; keep project-specific facts in the project adapter.
