# Lean Six Sigma Reference (Software & Data Operations)

Load this reference only when conducting a structured process-improvement analysis.

## 1. The 8 Wastes in Engineering & Data Pipelines
1. **Defects / Rework:** Failed runs, bad joins, unmapped keys, manual data fixes.
2. **Over-processing:** Full-history scans when an incremental window suffices; redundant MV refreshes.
3. **Over-production:** Unused columns (`SELECT *`), unread reports, speculative abstractions.
4. **Waiting:** Unbounded timeouts, manual approvals for safe dev checks, serialized independent jobs.
5. **Transport / Handoffs:** Lossy context transfers, re-fetching already-captured data.
6. **Inventory / Backlog:** Unmerged branches, stale checkpoints, unpruned lesson logs.
7. **Motion:** Manual CLI flag assembly, switching tools to check basic status.
8. **Underutilized Automation:** Relying on human memory instead of code/CI guardrails.

## 2. Core Controls
- **Theory of Constraints:** Optimizing any step other than the active bottleneck yields minimal end-to-end gain.
- **Poka-Yoke (Mistake-Proofing):** Make invalid states unrepresentable or auto-guarded (e.g., schema allow-lists, age caps on unbounded APIs, pre-commit/CI gates).
- **Standard Work + Control Charting:** Track run duration, row counts, and failure rate over time so regressions are caught early.
