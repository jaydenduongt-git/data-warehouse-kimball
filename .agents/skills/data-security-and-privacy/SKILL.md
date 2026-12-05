---
name: data-security-and-privacy
description: Implement data classification, PII/HR/Finance masking, least-privilege warehouse RBAC, row/column isolation, retention, legal holds, and deletion propagation. Use for data security, privacy controls, or warehouse access audits.
---

# Data Security & Privacy

Use this skill to protect sensitive warehouse data across raw, staging, mart, and semantic layers.

## Workflow

1. **Classify data before exposure:** Tag PII, HR/payroll, financial, and legal fields in the data asset register; never expose raw restricted fields in BI or AI layers.
2. **Enforce layered least-privilege RBAC:**
   - Separate ETL/dbt runner roles (`dbt_runner`) from read-only BI (`bi_reader`) and AI (`ai_reader`) roles.
   - Restrict BI/AI roles strictly to masked semantic views (`sem*`), revoking/`DENY`ing raw/staging/quarantine schemas (and requiring `Encrypt=Mandatory` TLS on MS SQL Server).
3. **Apply masking, retention & deletion rules:**
   - Mask or tokenize sensitive identifiers (`********1234`) in exposure views; enforce statement timeouts to limit bulk extraction.
   - Propagate deletions and honor legal holds per approved policy; route regulatory compliance questions to qualified stakeholders.
4. **Verify with live proof:** Run RBAC/grant verification queries and PII-masking tests against `dev`/test DB after the final edit and report observed results.

## Hard Boundaries

- Never run BI dashboards or AI tools with ETL/superuser credentials.
- Never present unsourced legal or regulatory conclusions.
- Never assume or guess unverified state, schemas, or results; cite only observed evidence.
