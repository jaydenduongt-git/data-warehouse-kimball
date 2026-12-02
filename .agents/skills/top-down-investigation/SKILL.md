---
name: top-down-investigation
description: Perform a thorough top-down investigation across environments, sibling sources, transforms, and live state. Use for end-to-end audits or readiness checks. Do not use for single-metric staleness (use data-pipeline-analysis) or single-service crashes (use incident-root-cause).
---

# Top-Down Investigation

Inspect top-down across every layer using read-only checks first. Do not stop at the first symptom or single file; verify sibling components and environment parity before concluding.

## 6-Layer Top-Down Sweep

1. **Goal & Failure Mode:** State what must be true (zero data loss, accuracy, SLA, or safety) and what failure looks like.
2. **Environments & Drift:** Compare local vs. cloud/CI (`git status`, uncommitted/unpushed code, `.env*`, `deploy.env`, pending DB migrations, scheduler/workflow configs).
3. **All Upstream Sources (Sibling Parity):** Check every sibling ingestion path—not only the one named (e.g., API + Web Excel + GSheets/Drive)—verifying filters, lookback windows, and account/branch permissions.
4. **Transforms, Thresholds & Downstream:** Trace raw $\rightarrow$ audit/staging $\rightarrow$ facts/MVs $\rightarrow$ BI views $\rightarrow$ reports/emails, checking window caps, timeouts, and memory limits.
5. **Live Read-Only Evidence:** Run focused non-destructive checks (tests, dry-runs, row/drift counts in DB) rather than inferring live state from docs.
6. **Prioritized Suggestions:** Conclude with concrete, ranked recommendations (**Critical Blockers** $\rightarrow$ **Silent Data-Loss Risks** $\rightarrow$ **Optimizations**) and ask before mutating external state.

## Deliverable

Report **Verified State**, **Gaps Found (by severity)**, **Unverified/Blocked**, and **Recommended Next Actions** with file/line or command-output evidence.
