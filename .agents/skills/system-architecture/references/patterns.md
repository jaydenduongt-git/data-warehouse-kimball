# Modern System Architecture Patterns (Reference)

Load this file only when designing or refactoring systems that need concrete structural patterns.

## 1. Data Platforms & Ingestion (ELT / Medallion)
- **Replayable Bronze → Silver → Gold:** Archive raw API/file payloads (`Bronze`) before parsing/merging so schema or logic fixes can replay locally without re-hitting rate-limited upstream APIs.
- **Dual-Pass Watermarking:** Pair business-date windows (for completeness/hard-delete detection) with bounded `modifiedSince` / audit-trail passes (for late-arriving edits) and cap lookback windows to prevent full-history scans.
- **Incremental Facts + Thin Semantic Views:** Maintain incremental fact tables keyed by deterministic `rowKey` and expose stable compatibility views for BI/reports so underlying storage can evolve without breaking consumers.

## 2. Services, Modules & Boundaries
- **Modular Monolith First:** Keep clear internal module boundaries, typed contracts, and separate schemas/tables before splitting into network services. Split only for independent scaling, fault isolation, or team ownership.
- **Contract-First Evolution (Expand / Migrate / Contract):** Add new fields/endpoints/tables compatibly, dual-write or backfill, migrate consumers, then retire legacy contracts.
- **Idempotency & Outbox:** Require idempotency keys on retries/webhooks and use transactional outbox or atomic commits so state updates and downstream notifications never drift.

## 3. Cloud, Hybrid & FinOps
- **Scale-to-Zero & Event-Driven Compute:** Use scheduled/event-triggered serverless jobs for bursty batch workloads; auto-pause or right-size stateful databases (`ALWAYS` only during active windows) when latency budgets allow.
- **Local-Cloud Parity:** Parameterize schemas/targets and keep deterministic dry-run/local fixtures so architecture changes are verified locally before touching cloud environments.
- **Observability by Design:** Emit structured run IDs, row-level reconciliation counts, watermarks, and dead-letter/audit records as first-class outputs of every pipeline or service boundary.
