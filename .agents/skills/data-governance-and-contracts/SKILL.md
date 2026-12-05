---
name: data-governance-and-contracts
description: Establish data asset registers, source/data-product contracts, RACI decision rights, PII/domain access roles, reporting eligibility rules, and stakeholder decision registers. Use for governance, contracts, or data ownership.
---

# Data Governance & Contracts

Use this skill to define ownership, data contracts, access boundaries, and governed business rules across warehouse domains.

## Workflow

1. **Separate domains, departments, and processes:**
   - Use an extensible data asset register (owner, purpose, grain, lineage, classification, freshness SLA, retention, caveats) without forcing unrelated domains into one mart.
2. **Require explicit source & data-product contracts:**
   - Document authoritative source, grain, keys, update/delete/backfill behavior, schema-change process, and reconciliation thresholds before implementation.
3. **Separate reporting eligibility from data quality:**
   - Route malformed/structurally invalid rows to `quarantine`, never into certified facts.
   - Govern business inclusion/exclusion via effective-dated configuration (`reportingStatus`: `included` / `excluded` / `review`) rather than hard-coded filters scattered across marts.
4. **Enforce least-privilege access & decision sign-off:**
   - Separate `dbt_runner` / ETL roles from read-only `bi_reader` roles; restrict sensitive domains (PII, HR, Payroll, Finance, Legal, Security, AI ops) to need-to-know access.
   - Log unresolved policy choices (allocation, precedence, valuation, identity matching) in a stakeholder decision register—never decide them silently.

## Hard Boundaries

- Never present unsourced legal or regulatory conclusions; route compliance questions to qualified stakeholders.
- Never silently alter certified BI definitions without reconciliation, communication, and rollback steps.
- Never assume or guess unverified state, schemas, or results; cite only observed evidence.
