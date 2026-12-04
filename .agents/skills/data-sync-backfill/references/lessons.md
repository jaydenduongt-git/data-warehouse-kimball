# data-sync-backfill Lessons

Search this file only when the current task matches a known edge case. Add concise, verified, transferable findings that change future decisions. Keep project-specific information in the local project adapter. Never record secrets, personal data, transient state, or unverified assumptions. Promote repeated lessons into `SKILL.md` and prune obsolete or duplicate entries.

- **Count-check skip + detail skip for fast re-backfills:** Compare source `total` (`pageSize=1`) vs DB `COUNT(*)` per historical chunk before re-fetching, and skip unchanged `/detail/{id}` calls when `modifiedDate` already matches DB; pair with an end-of-run `lastModifiedFrom` sweep so late edits are never missed.
- **Single-writer schema lock:** Never run two backfill/orchestrator processes against the same target schema simultaneously; inspect active locks/sessions before launching a resumed run.
