---
name: delivery-and-value-tracking
description: Track and analyze end-to-end data/software delivery from stakeholder value brief and decision sign-offs through build, QA parity, adoption, and realized business ROI. Use for delivery tracking, bottleneck analysis, or leadership value scorecards.
---

# Delivery & Value Tracking

Use this skill to connect business leadership intake, policy sign-offs, engineering flow, and realized business value into one measurable loop.

## Workflow

1. **Require a Value Brief before build:** Confirm each initiative names the business decision supported, accountable owner, baseline metric, target KPI impact, and Phase/WIP priority.
2. **Track the 6 end-to-end stages:** Record status and timestamps in the project delivery ledger (`Intake` -> `Policy Sign-off (DEC-*)` -> `Source Contract` -> `Build & CI` -> `Parity & Cutover` -> `30-Day Value Review`).
3. **Measure flow, rework, and risk:**
   - Compute stage cycle times and flag aged `DEC-*` blockers or WIP limit breaches (`> 2` active initiatives).
   - Track CI failure rate, quarantine spike rate, and post-release metric restatements as rework signals.
4. **Verify realized business value:** After cutover, verify BI/semantic adoption, manual spreadsheet hours eliminated, decision latency reduced, and legacy view deprecation—never count `dbt run` alone as business value.
5. **Produce a Weekly Scorecard:** Report shipped value, top flow bottleneck, and exact `DEC-*` decisions needing leadership action.

## Hard Boundaries

- Never mark an initiative `Realized` without observed adoption or measured KPI/toil evidence.
- Never silently resolve `Open` business-policy decisions; escalate them with owner and impact.
