# Source-to-Warehouse Data Product Contract (Template)

> Template only. `TBD` is not an agreed requirement. Have data owners approve the contract before implementation.

## Ownership and purpose

- Product, source, and intended consumers:
- Business owner and technical owner:
- Decisions supported:
- Data classification and approved access groups:

## Semantics

- Business process represented:
- Fact grain (one row represents):
- Business and surrogate keys:
- Measures, units, and authoritative definitions:
- Dimensions and conformance expectations:
- Null, duplicate, late-arriving, correction, and deletion semantics:

## Source and delivery

- Authoritative source system/object:
- Extract boundary and filters:
- Incremental cursor/watermark:
- Delivery cadence and timezone:
- Freshness target and measurement:
- Retry, idempotency, checkpoint, and backfill behavior:
- Schema-change notification and compatibility policy:

## Quality and reconciliation

- Required fields and allowed value domains:
- Uniqueness and referential checks:
- Source-to-target counts and control totals:
- Thresholds/tolerances and approving owner:
- Failure behavior, alert route, and recovery owner:

## Privacy, retention, and access

- Sensitive fields and classification:
- Masking/tokenization requirements:
- Row/column access policy:
- Retention/deletion requirements:
- Audit requirements:

## Acceptance and change management

- Representative examples and expected results:
- Consumer acceptance criteria:
- Rollback/forward-recovery plan:
- Contract version and effective date:
- Approvers and approval date:
- Open questions:
